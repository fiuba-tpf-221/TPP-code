# A15 — Dependencias, distribución y gates I15

Propietario EDH-112. R3, sujeto a aprobación R4. Base I14 3f1a722dd3c78c4b25c512e51e2f19f61b4c2853. I15 adapta US-17/18 y sus 18 tareas; no modifica incrementos cerrados.

## Anexos normativos (adjunto único por propietario)

| Anexo | Propietario |
|---|---|
| [A01-inferences-public.openapi.yaml](A01-inferences-public.openapi.yaml) | EDH-119 |
| [A02-inferences-internal.openapi.yaml](A02-inferences-internal.openapi.yaml) | EDH-115 |
| [A03-catalog-acceptance-integration.openapi.yaml](A03-catalog-acceptance-integration.openapi.yaml) | EDH-118 |
| [A04-persistencia-migraciones.md](A04-persistencia-migraciones.md) | EDH-113 |
| [A05-aceptacion-idempotencia-recuperacion.md](A05-aceptacion-idempotencia-recuperacion.md) | EDH-118 |
| [A06-estados-worker-runtime.md](A06-estados-worker-runtime.md) | EDH-117 |
| [A07-almacenamiento-privado.md](A07-almacenamiento-privado.md) | EDH-114 |
| [A08-outbox-rabbitmq.md](A08-outbox-rabbitmq.md) | EDH-116 |
| [A09-historial-repeticion.md](A09-historial-repeticion.md) | EDH-123 |
| [A10-frontend-inferencias.md](A10-frontend-inferencias.md) | EDH-120 |
| [A11-eventos-metricas.schema.json](A11-eventos-metricas.schema.json) | EDH-121 |
| [A12-exportacion-backfill-metricas.md](A12-exportacion-backfill-metricas.md) | EDH-121 |
| [A13-auditoria-observabilidad.md](A13-auditoria-observabilidad.md) | EDH-112 |
| [A14-aceptacion-trazabilidad.csv](A14-aceptacion-trazabilidad.csv) | EDH-122 |
| [A15-dependencias-gates.md](A15-dependencias-gates.md) | EDH-112 |
| [A16-persistencia-referencia.sql](A16-persistencia-referencia.sql) | EDH-113 |
| [A17-inference-audit.schema.json](A17-inference-audit.schema.json) | EDH-112 |

## Relaciones
Se preservan 70 relaciones históricas únicas (37 Relates y 33 Blocks). Los diez pares siguientes fueron consultados en ambos extremos y estaban ausentes; sólo crear Relates en P4 tras revalidación. No nuevos Blocks ni eliminación de relaciones.

- EDH-113 ↔ EDH-163
- EDH-114 ↔ EDH-166
- EDH-116 ↔ EDH-166
- EDH-116 ↔ EDH-93
- EDH-112 ↔ EDH-36
- EDH-119 ↔ EDH-25
- EDH-120 ↔ EDH-158
- EDH-128 ↔ EDH-158
- EDH-121 ↔ EDH-144
- EDH-122 ↔ EDH-111

## Gates
- I15-G01 OPEN: Autenticación/autorización Keycloak, identidad y perfiles técnicos; EDH-119/25/38. Evidencia real CI/ambiente/commit, fixture, acción y aserción; no certificación por diseño.
- I15-G02 OPEN: Migración de identidad inequívoca y crosswalk; EDH-113/124. Evidencia real CI/ambiente/commit, fixture, acción y aserción; no certificación por diseño.
- I15-G03 OPEN: PostgreSQL/Alembic/ACL/restore, locks e índices; EDH-113/163. Evidencia real CI/ambiente/commit, fixture, acción y aserción; no certificación por diseño.
- I15-G04 OPEN: Contratos OpenAPI/schema, EDH-94/96, SDK y manifiestos; EDH-115/118/119. Evidencia real CI/ambiente/commit, fixture, acción y aserción; no certificación por diseño.
- I15-G05 OPEN: Aceptación durable, retiro, idempotencia y recuperación; EDH-118/115/122. Evidencia real CI/ambiente/commit, fixture, acción y aserción; no certificación por diseño.
- I15-G06 OPEN: MinIO, integridad, privacidad y limpieza; EDH-114. Evidencia real CI/ambiente/commit, fixture, acción y aserción; no certificación por diseño.
- I15-G07 OPEN: Outbox/RabbitMQ/claim/fencing; EDH-116/117. Evidencia real CI/ambiente/commit, fixture, acción y aserción; no certificación por diseño.
- I15-G08 OPEN: Runtime aislado, compatibilidad y outputs; EDH-117/122. Evidencia real CI/ambiente/commit, fixture, acción y aserción; no certificación por diseño.
- I15-G09 OPEN: Historial/repetición, filtros y ownership; EDH-124–129. Evidencia real CI/ambiente/commit, fixture, acción y aserción; no certificación por diseño.
- I15-G10 OPEN: Frontend/session/late response; EDH-120/128/158. Evidencia real CI/ambiente/commit, fixture, acción y aserción; no certificación por diseño.
- I15-G11 OPEN: Rating, auditoría, eventos, exportación y cursor; EDH-121/140/144/36. Evidencia real CI/ambiente/commit, fixture, acción y aserción; no certificación por diseño.
- I15-G12 OPEN: Pruebas CI, seguridad, rendimiento y regresión; EDH-122/129. Evidencia real CI/ambiente/commit, fixture, acción y aserción; no certificación por diseño.

## Precisiones para revisión R4
- I15-PR01: GET prepare según fuente, no POST de tabla R2.
- I15-PR02: POST existente admite JSON estructurado, token histórico o multipart, sin nueva ruta de subida.
- I15-PR03: UUIDv4 idempotencia, huella de contenido y metadatos normalizados; perfil de transición explícito.
- I15-PR04: Reserva/confirmación con identidad exacta, token, huella, estado y snapshot tipado del propietario; campos contextuales en envelope, no redefinir Contract.
- I15-PR05: DTO público con metadata de preparación/detalle, paginación y 422 formal/503 resolución; origen y discriminador físico para repetición.
- I15-PR06: Anexo A16 DDL de referencia, constraints y adaptaciones V001/V002, no ejecutable como migración.
- I15-PR07: Evento métricas V2 con actor exacto, statusOccurredAt y posición decimal string; snapshot V2, transición V1 explícita.
- I15-PR08: Completar contratos de claim/heartbeat/complete con attempt/fence y acceso staging controlado.
- I15-PR09: Streaming protegido, contenido original inválido, token opaco y no-store.
- I15-PR10: Separar comando ML, evento métricas y auditoría I06; persistencia atómica, perfiles y rutas físicas a certificar.
- I15-PR11: Ruta histórica de agregados /inferences/metrics en cuarentena; no habilitada ni sustituida por duplicado en I15.
- I15-PR12: A17 extensión explícita de auditoría I06–I13 con dos variantes candidatas; registro y consumidor pendientes de certificación.
- I15-PR13: Rating: issuer/sub exactos y modelId en interfaz autorizada; eligible obligatorio; errores no equivalen a false.

- I15-PR14: Consulta histórica GET prepare sin versionId devuelve opciones con selección y contratos nulos; GET con versión exacta no hace fallback.
- I15-PR15: Coherencia de representaciones y DTO: token canónico exige origen; UUIDv4 normalizada conforme I02; ejecución en curso sin fin/duración; página máximo 20.
- I15-PR16: Acceso al artefacto ML mediado por Inferencias para claim ganador, sin credenciales Catálogo en worker; no-store técnico.

## Traspasos y límites
I01–I14 conservan propiedad y salvedades. I13 consume elegibilidad formal, sin nuevo permiso; I16 consume eventos/snapshots y es propietario de agregados/READY/cobertura/lag; EDH-67 consume sólo metadata de moderación. I11-G06/CAT-04 siguen abiertos. No CT externos nuevos: cualquier modificación de propietario requiere aprobación independiente. Mantener 19 adjuntos históricos, estados, etiquetas, prioridades y responsables. EDH-119/128 cambian títulos para eliminar BFF. P1 publicación de bytes congelados sólo en rama redisenio-keycloak; P2 verificación independiente; P3 Jira descripciones; P4 Relates; P5 adjuntos manuales; P6 CONTROL.md. No publicar este candidato sin R4.
