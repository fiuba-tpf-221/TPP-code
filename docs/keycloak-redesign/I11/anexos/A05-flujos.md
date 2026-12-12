# A05 — Flujos del catálogo

Diagramas Mermaid independientes. Representan diseño, no ejecución. Router y servicios son módulos del mismo backend FastAPI. Las llamadas a propietarios son interfaces de aplicación locales o HTTP técnico autorizado según A03. No hay BFF autónomo, rutas HTTP internas duplicadas ni SQL durante IO remoto.

## 1. Componentes

```mermaid
flowchart TD
    U[Consumidor autenticado] --> FE[React CatalogPage y detalle]
    FE --> NG[Nginx API v1]
    NG --> R[Router FastAPI EDH-107]
    R --> SEC[tpp_security I02]
    R --> S[Servicios catálogo EDH-106]
    S --> Q[Repositorio EDH-104]
    Q --> DB[(appdb model_catalog)]
    Q --> F[Consulta local EDH-133]
    F --> DB
    S --> A[Adaptadores EDH-105]
    A --> RAT[Rating EDH-141]
    A --> MET[Metrics EDH-148]
    S --> ID[Adaptador restringido de identidad]
    ID --> KC[Keycloak Admin REST autorizado]
    FE -. Navegación con permiso .-> INF[EDH-62 y EDH-112]
```

## 2. Ranking externo y revalidación

```mermaid
sequenceDiagram
    actor U as Consumidor
    participant FE as React
    participant R as Router FastAPI
    participant S as EDH-106
    participant DB as EDH-104/PostgreSQL
    participant M as EDH-105/propietario
    participant K as Adaptador identidad
    U->>FE: Buscar y ordenar
    FE->>R: GET catálogo Bearer
    R->>R: Autenticar I02 y validar query
    R->>S: searchCatalogModels(Principal,query)
    loop Máximo dos cálculos incluyendo uno inicial
      S->>DB: Snapshot READ ONLY RR, universo completo
      DB-->>S: IDs y hechos; cerrar transacción
      S->>M: Agregados requeridos en lotes
      alt Métrica indispensable incompleta
        M-->>S: Dependencia fallida
        S-->>R: 503 CATALOG_METRICS_UNAVAILABLE
      else Cobertura completa
        M-->>S: Agregados confirmados
        S->>S: Orden global y página 20
        S->>DB: Leer proyección local de página; cerrar
        S->>M: Métricas informativas faltantes de página
        S->>K: Resolver propietarios únicos de página
        S->>DB: Nuevo snapshot breve: revalidar universo y datos
        DB-->>S: Estado y hechos; cerrar
        alt Primer cambio relevante
          S->>S: Descartar y recalcular todo una vez
        else Segundo cambio detectado
          S->>S: Suprimir ítems no certificables; conservar metadata
        else Estable en snapshot final
          S->>S: Conservar proyección final
        end
      end
    end
    S-->>R: DTO o error tipificado
    R-->>FE: HTTP y X-Trace-Id W3C
```

El loop termina al estabilizarse, al segundo cálculo o ante error. No ejecutar el segundo cálculo si el primero fue suficiente. Para orden local reemplazar universo/ranking remoto por snapshot de total y página SQL (favoritos incluidos), consultar sólo agregados de visualización de la página y realizar la misma revalidación final. No devolver ranking parcial si falla métrica requerida. No prometer snapshot global con servicios.

## 3. Detalle y selección

```mermaid
sequenceDiagram
    actor U as Usuario
    participant FE as React
    participant R as Router
    participant S as Servicios catálogo
    participant DB as PostgreSQL
    U->>FE: Abrir detalle
    FE->>R: GET modelo
    R->>S: Principal y modelId
    S->>DB: Snapshot de modelo y versiones publicadas
    DB-->>S: Datos; cerrar
    S->>S: Enriquecer fuera SQL y revalidar
    alt Modelo no visible
      S-->>R: 404
      R-->>FE: Error sin existencia revelada
    else Modelo visible
      S-->>R: ModelDetail
      R-->>FE: 200
      alt Recomendada publicada
        FE->>FE: Selección inicial recomendada
      else Sin recomendada
        U->>FE: Elegir versión publicada explícitamente
      end
      FE->>R: GET versión por UUID exacto
      R->>S: Principal, modelId, versionId
      S->>DB: Par de contratos y metadata; revalidar
      alt Versión no visible o ajena
        S-->>R: 404
        R-->>FE: Limpiar selección y releer detalle
      else Versión publicada
        S-->>R: VersionDetail
        R-->>FE: 200
      end
    end
```

## 4. Estado UI y retiro concurrente

```mermaid
stateDiagram-v2
    [*] --> Carga
    Carga --> Lista: 200 con items
    Carga --> Vacio: 200 sin items
    Carga --> Error: 400/500/503
    Lista --> Carga: filtros o página o refresh
    Vacio --> Carga: limpiar filtros
    Error --> Carga: reintento explícito
    Lista --> Detalle: seleccionar modelo
    Detalle --> Seleccion: recomendada válida o elección
    Detalle --> SinSeleccion: sin recomendada
    SinSeleccion --> Seleccion: elección explícita
    Seleccion --> SinSeleccion: 404 versión o retiro
    Seleccion --> FlujoInferencia: permiso predictions.use vigente
    Detalle --> Lista: volver
    Carga --> SesionInvalida: 401 según I05
    Lista --> SesionInvalida: cambio actor/sesión
    Detalle --> SesionInvalida: cambio actor/sesión
    SesionInvalida --> Carga: nueva autenticación
```

Al cambiar actor, cancelar y descartar todas las respuestas; `FlujoInferencia` sólo navega. EDH-112 revalida y es propietario de CONFIRMED. Ningún GET crea evento o autorización durable. 403/503 no logout automático.

## 5. Enriquecimiento y estado de propietario

```mermaid
flowchart TD
    P[DTO finales de página o detalle] --> D[Deduplicar owner_id exactos]
    D --> K[Adaptador autorizado fuera de SQL]
    K --> C{Resultado inequívoco}
    C -->|Nombre confirmado| N[Mostrar nombre actual]
    C -->|Ausencia histórica confirmada| H[Propietario no disponible]
    C -->|Fallo técnico o ambigüedad| E[503 SERVICE_UNAVAILABLE]
    N --> V[Revalidación local final]
    H --> V
    V --> R[DTO seguro]
```

## 6. Integraciones propietarias tras mutación confirmada

```mermaid
sequenceDiagram
    participant FE as React catálogo
    participant O as Módulo propietario favorito/rating
    participant C as Catálogo GET
    FE->>O: Acción explícita según contrato propietario
    alt Éxito confirmado
      O-->>FE: Resultado confirmado
      FE->>C: Releer estado y ranking global si aplica
      alt Recarga fallida
        C-->>FE: Error recuperable
        FE->>FE: Conservar éxito confirmado; no replay
      else Lectura disponible
        C-->>FE: DTO actualizado y paginación
      end
    else Fallo o resultado incierto
      O-->>FE: Error/estado propietario
      FE->>FE: No asumir éxito, seguir recuperación del dueño
    end
```

Los diagramas no incorporan cambios de esquema ni certifican Mermaid/render, PostgreSQL o servicios reales.
