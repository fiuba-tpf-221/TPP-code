# A08 — Outbox, RabbitMQ y entrega confiable
**Propietario EDH-116**; EDH-113/115/117/93/35/36/166/121. I15-D36, D53–58, D103–109, D111–121. Candidato R3. [I07 infraestructura](../../I07/15-rabbitmq-audit-definitions.json), [I06 convenciones](../../I06/21-convenciones-integracion.md), [A12](A12-exportacion-backfill-metricas.md), [A13](A13-auditoria-observabilidad.md).

## Separación de obligaciones
`inference_outbox` propietario preserva comandos de ejecución y eventos de métricas históricos; `integration.outbox_event` I06 para auditoría canónica, reutilizar EDH-93/35 y EDH-36, no otro publisher de auditoría ni otro envelope. Las tres finalidades se comprometen junto al cambio de dominio que corresponda en appdb. Comando EXECUTION_REQUESTED sólo materialización PENDIENTE, una vez lógicamente por executionId; nunca RECHAZADA, PREPARED, CONFIRMED sin materializar ni heartbeat. Payload de comando candidato PR10 (schemaVersion 1): `eventId` UUID, `eventType` const EXECUTION_REQUESTED, `schemaVersion` const 1, `executionId` UUID, `requestId` UUID, `occurredAt` timestamp RFC3339, `traceId` W3C; additionalProperties=false, todos requeridos, IDs coinciden con fila y ejecución. No input/outputs, actor, credenciales, manifest, URLs, claves físicas. El worker recupera snapshot vía claim autorizado. Eventos de métricas A11 V2 no son comandos ni auditoría, posición/secuencia en misma transacción A12. EventId estable, no cambiar envelope en redelivery.

## Topología
Reutilizar RabbitMQ existente, vhost `/tpp-ml` inventariado en I07; nombres físicos de exchange, queue, routing keys, DLQ, policies y roles de ML todavía pendientes de certificación, no crear automáticamente. Definir separación lógica de comandos y eventos de métricas, ruteo exclusivo, persistencia y ACL mínimas; no usar colas/auditoría `/tpp-audit` para trabajos. Auditoría usa `/tpp-audit`, `audit.events`, `audit.event.v1` según I06/07. Publisher ML sólo identidad técnica permitida para sus rutas; worker consume comando, no acceso de publish arbitrario ni a DB. EDH-166 verifica colas durable/quorum si el propietario lo certifica, prefetch/backpressure, mandatory, confirms, ruteabilidad, credenciales, reinicio y aislamiento. Redis no fuente crítica, ni lock durable, ni cola alternativa.

## Algoritmo publisher
1. En transacción breve, leer pendientes `published_at IS NULL`, `next_attempt_at <= DB now`, claim libre/vencido, orden estable por next_attempt_at, created_at,id; `FOR UPDATE SKIP LOCKED` por lote acotado. Asignar claim_owner/until y aumentar claim_version, commit. Conservar payload inmutable; id único y eventId coherente. No publish dentro de tx.
2. Publicar fuera de locks con persistent delivery mode, mandatory, publisher confirm; positivo **y** sin retorno unroutable. Fallo, NACK, return o confirm perdida -> conservar obligación, backoff/jitter acotado persistido, no fabricar published_at. Registrar código controlado, attempts y backlog sin payload. Fallas permanentes se alertan/cuarentena de entrega según política propietaria, no borrar obligación ni cambiar automáticamente ejecución PENDIENTE a FALLIDA.
3. UPDATE de marca de publicación sólo CAS por id, claim_owner, claim_version y lease vigente; si no coincide, no declarar publicado por claim viejo. Caída tras publish antes de marca causa redelivery; consumer debe tolerarlo. No cambiar payload/eventId, no garantizar exactly-once del broker. Retención sólo publicados elegibles y no referenciados por cambio/snapshot/consumidor A12, no purgar pendientes ni romper FK. No aplicar purga 24h de I07 audit a outbox ML sin política específica certificada.
4. Worker consume con identidad técnica, validar envelope/schema y eventId/requestId/ejecución, claim propietario A02/A06. ACK después de claim durable o verificación durable de estado no reclamable duplicado. Si timeout o SQL indisponible sin certeza, no ACK prematuro, redelivery con backoff; no iniciar predict sin concesión ganadora. Mensaje inválido: ruta de cuarentena/DLQ certificada, sólo IDs/códigos seguros, ACK original después de transferencia confirmada y ruteada; no reenviar payload inválido íntegro. Worker supervisa lease; Rabbit ACK no sustituye recuperación. No relanzar ML por reentrega, pérdida de heartbeat, kill o fallo de resultado.

```mermaid
sequenceDiagram
 participant D as Dominio
 participant P as PostgreSQL
 participant O as Publisher
 participant B as RabbitMQ
 participant W as Worker
 D->>P: PENDIENTE + comando + eventos
 P-->>D: Commit
 O->>P: claim corto SKIP LOCKED
 P-->>O: payload inmutable + version
 O->>B: publish mandatory/persistent
 alt confirm positivo sin return
 B-->>O: confirm
 O->>P: CAS published_at por fence
 else NACK o timeout
 O->>P: conservar pendiente y backoff
 end
 B->>W: entrega/reentrega
 W->>D: claim CAS
 D-->>W: ganador o no reclamable durable
 W-->>B: ACK seguro
```

G07 exige pruebas broker real, pérdida de confirm, return, dos publishers, duplicados, ACK/redelivery, backlog/backpressure, lease, grants, aislamiento y recuperación sin cliente. No se certifica infraestructura por documentación. I06 canonicalización TPP-EVENT-v1 y dedup/auditoría se preservan A13; métricas V2 usa su secuencia/posición y hash/integridad, I16 dedup y reconstrucción.
