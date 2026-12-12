# EDH-137 — Flujos y diagramas de Rating

Propietario EDH-137. Sustituye los cuatro diagramas históricos de 04_diagramas.md; especificaciones A01–A08 prevalecen. Mermaid candidato, sin ejecución ni certificación de render. Sin servicios nuevos.

## Arquitectura lógica
```mermaid
flowchart LR
  U[React EDH-158] --> N[Nginx API pública]
  U --> K[Keycloak]
  N --> S[tpp_security / router EDH-142]
  S --> R[Rating API EDH-137]
  R --> C[Model Catalog API propietario]
  R --> E[Execution API propietario]
  C --> R
  R --> D[(appdb rating e integration.outbox_event)]
  D --> P[Publisher canónico EDH-93/35]
  P --> Q[RabbitMQ auditoría]
  Q --> A[EDH-36 / auditdb]
```

## Escritura
```mermaid
sequenceDiagram
  participant U as React EDH-158
  participant R as Rating API
  participant C as Model Catalog API
  participant E as Execution API
  participant D as appdb
  U->>R: PUT rating/mine + Bearer + value
  R->>R: Principal humano / validación estricta
  R->>D: Prelectura propia
  R->>C: Consulta autorizada de existencia, owner y disponibilidad
  C-->>R: Resultado confirmado o indisponible
  alt Inexistente, no disponible o propietario
    R-->>U: 404/409/403 según A01
  else Disponible, no propietario
    opt Alta según prelectura
      R->>E: Intento habilitante histórico del par exacto
      E-->>R: Existencia confirmada o indisponible
    end
    alt Falta intento requerido o dependencia necesaria no disponible
      R-->>U: 403/503 sin escritura
    else Precondiciones suficientes
      R->>D: BEGIN READ COMMITTED, advisory xact lock, relectura
      alt Falta precondición tras relectura
        R->>D: ROLLBACK y liberar locks
        Note over R,E: Reevaluar fuera de tx dentro del presupuesto
      else Cambio efectivo
        R->>D: INSERT/UPDATE + Outbox canónico atómico
        R->>D: COMMIT
        D-->>R: Confirmación
        R-->>U: 200 outcome CREATED/UPDATED
      else No-op
        R->>D: COMMIT sin UPDATE ni evento
        D-->>R: Confirmación
        R-->>U: 200 outcome UNCHANGED
      end
    end
  end
  Note over R,D: Si COMMIT incierto, no replay; lectura autorizada para reconciliar
  Note over C,D: Ventana TOCTOU entre servicios; sin atomicidad distribuida
```

## Ranking global
```mermaid
sequenceDiagram
  participant U as React
  participant C as Catálogo EDH-105/106
  participant R as Rating EDH-141
  U->>C: GET catálogo sort=RATING_ASC/DESC
  C->>C: Universo elegible filtrado completo antes de página
  loop Hasta 100 UUID por lote, 3 concurrentes, 2s inicial
    C->>R: Interfaz autorizada o batch HTTP certificado
    R-->>C: Exactamente un agregado por ID
  end
  alt Falta agregado indispensable
    C-->>U: 503 CATALOG_METRICS_UNAVAILABLE
  else Completo
    C->>C: Ordenar promedio, count, nombre CI, UUID; null último
    C->>C: Paginar 20 y revalidar según I11
    C-->>U: Página y total
  end
```

## Entrega de auditoría
```mermaid
sequenceDiagram
  participant D as integration.outbox_event
  participant P as Publisher canónico
  participant Q as RabbitMQ
  participant A as EDH-36
  participant B as auditdb
  P->>D: Claim corto durable, lease y claim_version
  D-->>P: Envelope completo inmutable
  P->>Q: mandatory, eventId estable
  alt Confirm positivo y sin basic.return, lease vigente
    P->>D: Marcar publicado condicionado a claim vigente
  else Sin confirm, retorno o claim vencido
    Note over P,D: Mantener obligación; retry según I06 y fencing
  end
  Q->>A: Entrega o reentrega
  A->>B: Validar y persistir/dedup eventId + hash
  B-->>A: Commit o dedup confirmado
  A-->>Q: ACK
  Note over P,A: At-least-once, no exactly-once
```
