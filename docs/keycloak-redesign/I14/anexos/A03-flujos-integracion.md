# A03 — Flujos transversales
**Propietario:** EDH-110. I14-D01–D05, D06–D10, D16–D35. Diagramas lógicos, sin certificar render ni topología física. Contratos y reglas detallados en [A01](A01-contratos-integracion.md), [A02](A02-frontend-coordinacion-estado.md).

## 1. Consulta de catálogo
```mermaid
sequenceDiagram
 participant U as React EDH-108/109
 participant C as Catalog EDH-107/106
 participant L as SQL local EDH-104/133
 participant B as EDH-105 adaptador
 participant P as Proveedor EDH-141/148
 U->>C: GET autenticado, filtros y page
 C->>L: Universo elegible, favoritos locales
 L-->>C: Candidatos y snapshot local
 Note over C,L: Cerrar transacción antes de IO remoto
 alt Métrica requerida para ranking y candidatos no vacíos
 C->>B: Todos los IDs filtrados
 B->>P: Lotes autorizados, local preferido
 P-->>B: Cobertura exacta y valores confirmados
 B-->>C: Métrica o falla
 else Métrica informativa
 Note over C: Orden y página global antes de enriquecer
 C->>B: IDs de página, si no vacía
 B->>P: Métricas informativas autorizadas
 P-->>B: Resultados o falla
 B-->>C: Confirmados o degradación explícita
 end
 alt Ranking indispensable no confiable
 C-->>U: 503 CATALOG_METRICS_UNAVAILABLE
 else DTO base construible
 C->>L: Revalidar elegibilidad y cambios relevantes
 Note over C,L: Una recomputación, luego supresión sin loop
 C-->>U: Página y metadata confirmadas, degradación informativa
 end
```
La métrica informativa sólo se consulta para página y se degrada según A01. Cero candidatos no llama proveedor; no locks/tx durante HTTP, no ranking parcial. No snapshot distribuido.

## 2. Mutaciones cruzadas y respuestas tardías
```mermaid
sequenceDiagram
 participant R as React EDH-110
 participant F as Favoritos EDH-134
 participant V as Rating EDH-142
 participant C as Catálogo EDH-107
 R->>C: GET L1 captura generación e invalidación
 par Favorito
 R->>F: PUT o DELETE
 F-->>R: 200 FavoriteState
 and Rating
 R->>V: PUT value
 V-->>R: 200 ConfirmedRating
 end
 Note over R: Aplicar sólo campos propios; invalidar consultas afectadas
 C-->>R: L1 tardío
 Note over R: Descartar L1 obsoleto; consolidar invalidaciones
 R->>C: GET vigente L2
 alt Recarga válida y vigente
 C-->>R: Estado actualizado
 else Falla o invalidación posterior
 C-->>R: Error o respuesta obsoleta
 Note over R: Conservar éxito confirmado; relectura vigente o manual
 end
```
Si un resultado de escritura es incierto, no emitir segundo PUT/DELETE; reconciliar por dueño. Si cambia sesión, limpiar estado y descartar respuestas previas; una cancelación de espera no revierte commit. No lock compartido entre dominios.

## 3. Estado de consulta y sesión
```mermaid
flowchart TD
 A[Consulta con actor sesión secuencia y versión] --> B{Identidad generación parámetros y secuencia vigentes?}
 B -->|No| C[Descartar sin modificar UI]
 B -->|Sí| G{Invalidación posterior a la captura?}
 G -->|Sí| H[Descartar y consultar si vista activa]
 G -->|No| D{Respuesta válida?}
 D -->|No| E[Error o dato desactualizado]
 D -->|Sí| F[Aplicar datos confirmados]
 F --> I[Estado actualizado]
 H --> A
 E -->|Reintento manual GET| A
 J[Cambio de identidad o sesión] --> K[Limpiar estado y abortar esperas]
 K --> C
```
PR01: una respuesta invalidada no modifica datos ni errores vigentes. El ciclo de recarga se activa sólo por nueva invalidación o reintento explícito, no por fallas ni polling. Cambio de permisos no equivale a nueva sesión.

## 4. Inferencias y retiro
```mermaid
sequenceDiagram
 participant R as React
 participant C as Catalog
 participant E as Execution EDH-112
 R->>C: GET versión elegible
 C-->>R: VersionDetail
 Note over R: predictions.use vigente y selección elegible
 Note over R: Recomendada válida inicial o elección explícita
 R->>E: Navegar con modelId y versionId
 Note over E: Preparación y autorización propietaria I15
 E->>C: Coordinar aceptación durable según protocolo propietario
 alt Retiro precede CONFIRMED
 C-->>E: No elegible
 E-->>R: Rechazo propietario
 else CONFIRMED precede retiro
 C-->>E: CONFIRMED durable
 Note over E: Preservar aceptación y recuperación
 end
```
El primer mensaje hacia E representa navegación, no una llamada HTTP de ejecución desde catálogo. No nuevo contrato de reserva/confirmación. CONFIRMED no equivale a ejecución contabilizable ni intento terminal de rating. I15 deberá conciliar seguridad y contratos históricos.

## 5. Flujo de página correctiva
```mermaid
flowchart TD
 A[Mutación confirmada] --> B[Releer página con mismos filtros]
 B --> C{Página válida según backend?}
 C -->|Sí| D[Renderizar respuesta]
 C -->|No y totalPages cero| E[Estado vacío page 1]
 C -->|No y existen páginas| F[Una consulta a página válida]
 F --> G{Respuesta vigente válida?}
 G -->|Sí| D
 G -->|No| H[Estado recuperable sin loop]
```
No calcular total/orden mediante tamaño de items ni borrar filas como sustituto de ranking global. No sustituir versión retirada automáticamente.
