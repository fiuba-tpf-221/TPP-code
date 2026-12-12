# A09 — Historial, detalle y repetición de inferencias
**Propietario EDH-123**; EDH-124–129/115/119/121/114/118. US-18 y reglas cruzadas T-3/T-18/T-19, D05–07, D74–86, PR01–03/05/09. Candidato R3. [A01](A01-inferences-public.openapi.yaml), [A04](A04-persistencia-migraciones.md), [A05](A05-aceptacion-idempotencia-recuperacion.md), [A07](A07-almacenamiento-privado.md).

## 1. Autorización y operaciones
Mis inferencias disponible a todo principal humano autenticado propietario, sin models.manage ni predictions.use para consultar. Revocar predictions.use impide preparar/crear/repetir; no borra historial, no cancela aceptada. Actor issuer/sub exactos de JWT verificado, no userId del cliente. El permiso models.moderate no convierte a un moderador en propietario ni le permite descargar archivos ajenos. Un moderador consulta sólo metadata por interfaz propietaria EDH-67. Reusar GET search, GET detail/input/download, GET prepare, POST create y GET rerun-context (única extensión histórica EDH-123), prefijo público `/api/v1`; no GET `/inferences` alternativo, `/output`, `sourceInferenceId`, BFF autónomo ni contrato HTTP interno duplicado para humanos. Nginx sólo rutas públicas explícitas. Errores I02 401/403/404/409/503, X-Trace-Id W3C no nulo; ajeno = inexistente 404 sin fuga. 409 no elegible conocido y 503 no comprobable. Revalidar propiedad en cada acceso, nunca confiar sólo en UI.

## 2. Consulta global, filtros y paginación
Listado de los cinco estados propios (incluidos retirados) con ID, fecha requested_at, modelo, versión exacta, estado, acceso a detalle. Nombre referenciado e inmutable desde primera publicación (T-18); sin réplica o snapshot de nombre en Inferencias. Obtener metadata de Catálogo propietario en lote por IDs según capacidades existentes; no buscar sólo modelos elegibles actualmente en catálogo público, pues excluye retirados. Ante falla no indispensable de enriquecimiento, conservar IDs y valores históricos comprobados (version exacta ID, modelName/version null explícitos si no verificables), no inventar nombre ni ocultar historia; la vista puede mostrar ID y «Nombre no disponible». Si se requiere nombre para q, la falla es indispensable -> 503 sin página parcial. No N+1 masivo, no transacciones SQL mientras IO remoto.

`GET /inferences/search` q opcional trim (espacios periféricos), comparación insensible a mayúsculas para ID textual UUID canónico y nombre; vacío tras trim equivale a sin q. No normalizar identidad. OR entre UUID parcial y nombre; AND con status, modelId, fechas from/to incluyentes sobre requested_at. Parsear UUID recursos y RFC3339 con offset; from<=to; no truncar a fecha sin horario. Si la UI ofrece fechas calendario, convertir inicio/fin a instantes de su zona con límite inclusivo definido (mostrar zona), sin desfasajes; pruebas en cambios de offset. Parámetros desconocidos/duplicados donde contrato único -> 400. Estado enum cerrado. Orden default desc, inversible asc, `(requested_at,id)` misma dirección para desempate estable. Base 1, pageSize const20. `totalItems` COUNT del universo exacto, `totalPages=ceil(totalItems/20)`, 0 si vacío; 200 con items=[] cuando page fuera de rango, sin mentir metadata. `total` legacy sólo durante adaptador explícito acordado; contrato canónico emite totalItems/totalPages, sin campos adicionales contradictorios. No snapshot global entre páginas: concurrentes pueden mover páginas, orden determinista para observación local.

Algoritmo: autenticar y normalizar parámetros; si q no vacío resolver **todos** los IDs de modelo candidatos por nombre con Catálogo (`/models/resolve-for-inference-search` histórico local preferido) siguiendo cursor hasta `hasMore=false`; validar lista UUID, cursor monotónico/opaco no repetido, consistencia, deduplicar por ID y evitar bucle/timeout; incompleto -> 503. Cerrar transacción local antes de IO remoto. Usar predicado `user_issuer = issuer AND user_sub = sub AND (...)` más filtros. q = `id_text ILIKE '%' || escaped_q || '%' OR model_id IN (candidatos completos)`, escapar comodines `%/_` y parámetros SQL, no wildcard de usuario ni concatenación SQL; comparación Unicode/CI según propietario y PG/ICU certificados. Count e items de misma observación local (una consulta o snapshot breve), filtro global antes de LIMIT/OFFSET; aritmética page sin overflow, no scans sin límites ni truncado silencioso. Ordenar, paginar, resolver metadata de página por interfaz autorizada, no consultas DB ajena. No dependencia de resolución nominal si q ausente. G03/G09 EXPLAIN ANALYZE con 21,100/1000/10000 filas y fechas iguales, índices por actor/fecha/estado/modelo; añadir índices sólo justificados. 

## 3. Detalle y recuperación
Detalle propio cualquier estado, ID, modelId/nombre, versionId/versión, originExecutionId nullable, requestedAt, startedAt/finishedAt si existen, duración ms sólo con inicio/fin comprobados (no negativos), outputType y errorSummary seguros. No contenido íntegro en resumen. Nombre/versión metadata null si enriquecimiento no disponible, ID no se pierde. `rerunEligible` true sólo si origen EXITOSA/FALLIDA, permiso vigente y Catálogo confirma modelo/versión exactos elegibles; false si no cumple condición confirmada, null si dependencia no comprobable; no token ni autorización durable en esa proyección (PR05). No afirmar false por outage. UI no ofrece acción ejecutable si unknown. Input original privado recuperable incluso retirado; archivos CSV/imagen identificados y descargados con descriptor y header seguro A07. OUTPUT sólo EXITOSA; FALLIDA/RECHAZADA muestran errores comprensibles, parcial jamás resultado exitoso. Falla/corrupción posterior es incidente 503 y estado histórico intacto. Origen inmediato sólo si pertenece al actor exacto; nunca filtrar ajeno, si datos legacy no permiten verificar propiedad -> null y alerta, sin mutar DB. Cadenas admitidas, no árbol MVP.

## 4. Repetición
1. Usuario con predictions.use pide GET rerun-context de origen propio. Autorizar, verificar estado EXITOSA/FALLIDA y modelo PUBLICADO/versión exacta PUBLICADA y contratos disponibles. 404 ajeno/inexistente, 409 inelegible confirmado, 503 dependencia indispensable/archivo esperado no íntegro, 200 sólo eligible=true. GET no reserva ni ejecuta. Verificar input original y hash. A01 `RerunContext`: IDs exactos, logicalInputType, tabularMode sólo TABULAR, physicalInputFormat FORM/CSV/TEXT/IMAGE; input objeto FORM o string TEXT, null CSV/IMAGE + originalFile y token. Contratos publicados para precarga; no manifiesto ni claves de storage. Token sólo para archivo íntegro, no permite repetir por sí mismo.
2. Abrir el formulario EDH-62 con versión original fija, entrada editable; si cambia versión, ya no es la repetición histórica del mismo origen: abandonar contexto y crear intención normal explícita, confirmación antes de descartar datos. Conservar o reemplazar CSV/imagen; nueva referencia independiente por defecto, original inmutable. No autoejecutar.
3. Confirmación explícita Ejecutar usa POST existente, `originExecutionId`, nueva UUIDv4 y representación entrada (JSON valor, token histórico o multipart reemplazo según A05). Backend vuelve a autorizar y comprobar origen, versión exacta, contrato, token y publicación, persistir origen en intención, seguir protocolo EDH-118. Si retiro antes de CONFIRMED 409 sin nueva aceptación; si input formal inválido aplican reglas de RECHAZADA de EDH-62, no predict ni aceptación. No mutar original. Si aceptación durable anterior a retiro, materializar nueva ejecución con su nuevo ID y procesamiento único; nunca reutilizar output. Replay misma clave/huella recupera misma nueva ejecución, no crear otra; clave distinta sólo nueva intención deliberada. `origin_execution_id` FK inmediata y actor mismo; no columna alternativa, no triggers. G09 cubre CA22–35, tokens caducados/manipulados/otro usuario, cambio de versión/retirada, archivos, E2E real.

```mermaid
sequenceDiagram
 participant R as React
 participant I as Inferencias
 participant C as Catalogo
 participant P as PostgreSQL
 R->>I: GET search con filtros
 opt q no vacio
 I->>C: Resolver todos IDs por cursor
 C-->>I: Universo completo o error
 end
 I->>P: Actor + filtros globales + total + orden + pagina
 P-->>I: Items propios y metadata
 I-->>R: Pagina o 503 si nombre indispensable
 R->>I: GET detalle / input / download autorizado
 I-->>R: Resumen o streaming permitido
 R->>I: GET rerun-context (sin efectos)
 I->>C: Revalidar version exacta y elegibilidad
 C-->>I: Contratos y estado
 I-->>R: Contexto propio y token si archivo integro
 Note over R: Edicion; no autoejecucion
 R->>I: POST explicitamente con nueva clave/origen
 I->>C: Protocolo durable EDH-118
 I-->>R: 202 real, 422 formal, 409 o 503 RESOLVING
```

## 5. Responsabilidades
EDH-124 reusa DDL EDH-113, verifica FK/índices/ACL y EXPLAIN sin tablas extra; EDH-125 consulta/paginación/errores; EDH-126 detalle/streaming; EDH-127 contexto/revalidación/origen; EDH-128 React y router público con EDH-119, EDH-158; EDH-129 cobertura de los 35 CA, T01–T12, F1–F8 y regresiones aplicables en A14. No declarar implementación ni SLO. I15-G01/G03/G04/G05/G06/G09/G10/G12 OPEN.

**PR15 — Coherencia de DTO:** la rama canónica POST con inputArtifactToken requiere originExecutionId. El contexto de repetición no emite token vacío; el listado no devuelve más de 20 elementos. EN_EJECUCION tiene startedAt no nulo, finishedAt y durationMs nulos; cuando falta inicio o fin, durationMs es nulo. Fechas históricas no se inventan; si una fila legacy no cumple invariantes canónicas, reconciliar conforme G02/G03 antes de certificar el consumidor.

## Secuencia de búsqueda global (SEC-13; EDH-123 historial)
```mermaid
sequenceDiagram
 participant R as React
 participant I as Inferencias
 participant C as Catálogo
 participant P as Persistencia propietaria
 R->>I: GET search con filtros y actor
 opt q requiere nombre
 loop Hasta cursor agotado
 I->>C: Resolver IDs de modelos candidatos
 C-->>I: IDs y cursor
 end
 end
 alt Resolución indispensable completa
 I->>P: Filtrar actor y q OR, otros filtros AND, ordenar y paginar
 P-->>I: Total global e items
 I-->>R: Página canónica
 else Resolución incompleta
 I-->>R: 503 sin página parcial
 end
```

