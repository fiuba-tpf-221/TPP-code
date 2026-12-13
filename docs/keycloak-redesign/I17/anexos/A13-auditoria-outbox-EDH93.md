# EDH-93 — Integración de auditoría y outbox común

## Alcance, titularidad y fuentes

Aplicar I17-D10, D18–D24, D29, D42–D43 y I06/I07. Catálogo genera obligaciones; EDH-35 publica; EDH-36 consume; EDH-33/34 consultan; EDH-91 prueba la cadena. EDH-93 integra los productores del contexto con los componentes comunes. No crear una segunda tabla, worker obligatorio, consumidor, API HTTP, acceso directo auditdb, trigger o transacción distribuida. A12 es el esquema estructural V3 candidato; A14 conserva los 30 CA y A15 conserva las 51 declaraciones de P03, no 51 variantes activadas. Prevalecen los propietarios I06/03, /04, /05, /08, /16–18, /21, I07, I08, I09, I10 CT-06, I15 A11/PR10 e I16.

## Contrato y ciclo de vida

Los productores EDH-70, 78/79, 85/86/87/88/89/92/97 crean una obligación por transición auditable efectiva, en la misma transacción del cambio funcional, sin I/O RabbitMQ bajo locks. EDH-154 transmite actor y motivo a EDH-79/92; no duplica eventos. No-op, replay, GET, rechazo o rollback no originan un evento de éxito. Contratos: sólo guardado efectivo, sin definición completa ni datos sensibles. Clone/delete subsidiario no produce un segundo guardado de contrato. El retiro global preserva las referencias a versiones retiradas y borradores eliminados; el retiro individual no duplica la operación de modelo. El cambio de recomendación sólo corresponde a la transición propietaria efectiva. A15 contiene condiciones por evento y owner.

El envelope tiene eventId, eventType, schemaVersion, occurredAt, producer, operationId, traceId y payload; producer model-catalog-api para A12. eventId UUID, trace W3C de 32 hex minúsculas no cero o null cuando permitido, operationId UUID o null. Conservar valores originales, orden de arrays y hash del envelope completo. A12 deriva las condiciones de la variante histórica V2, preservada por separado, sin aplicarle el schemaVersion=1 literal de I06/03. Las 11 denominaciones V3 cubren 12 ramas de origen (VERSION_RETIRED OWNER/ADMINISTRATIVE); MODEL_RETIRED OWNER V1 permanece intacto. El actor USER usa issuer/sub opacos, display histórico o null. No inferir identidad ni enriquecer el evento después de su emisión. Origen ADMINISTRATIVE exige administrativeReason no blanco de 1 a 2000 caracteres, acceso protegido; reason queda null en V3 y no se usa para truncar el motivo. No incluir JWT, secretos, URL firmada, rutas físicas, contenido de artefactos ni inputs/outputs. La validación de forma no acredita semántica de transición: comprobar identidad de entidades/referencias, before/after, revisión, ownership, valores efectivos, minimización y redacción antes de persistir. En V3 se conserva el actor humano para estas mutaciones; un publicador técnico no lo sustituye.

## B-R3-01 — Resolución documental candidata

I06/21 conserva TPP-CANON-v1 y TPP-EVENT-v1. En todos los snapshots V3, metrics[].value es string decimal finito, base diez sin exponente, signo positivo, ceros iniciales ni ceros fraccionarios finales; cero se representa `0`, incluido -0. Ejemplos: `0.125`, `-0.125`, `120`, `0`. Convertir desde el valor decimal exacto del propietario, nunca desde una aproximación binaria ni redondear/truncar. Mantener límites funcionales del propietario EDH-86; si no se puede acreditar representación exacta o tamaño seguro, rechazar la obligación antes del commit y escalar al propietario. API funcional sigue JSON number; V1/V2 y sus bytes no se transforman. Otros enteros de A12 quedan limitados al rango seguro de I06/21. La compatibilidad real, límites de recursos y vectores interoperables siguen pendientes de certificación. No activar V3 por aprobar el documento.

## Persistencia, reclamación y confirmación

Reusar appdb.integration.outbox_event I06/08, no crear DDL paralelo. La columna payload contiene envelope completo; metadata de fila coincide con envelope y no se modifica por el publisher. Hash reproducible según I06/21: SHA-256 de UTF-8 TPP-EVENT-v1 + NUL + JSON canónico; persistencia/comparación durable conforme EDH-36. Evolución aditiva candidata B-R3-02: EDH-35/163 agrega `content_hash varchar(64)` con CHECK de 64 hex minúsculas, inicialmente nullable para preservar históricos. Productor calcula y persiste hash del envelope validado en la misma transacción; publisher sólo lee y compara antes de publicar, no lo modifica. Durante transición, desplegar lectores compatibles antes de exigir hash a escritores; backfill sólo por migrator, bajo exclusión de publicación y con evidencia del envelope original canonicalizable, sin reconstruir ni alterar payload. Filas históricas no demostrables permanecen intactas, con incidente y publicación bloqueada si pendientes; no borrar ni imputar hash. Tras verificar productores y resolver históricos, imponer obligatoriedad para nuevas filas mediante restricción validada y política de despliegue; no imponer NOT NULL global mientras existan históricos sin resolución. Revisar grants por columna y rollback compatible. No ejecutar migración en R3/R4.  Productor valida registro de par eventType/schemaVersion, forma, seguridad y canonicalizabilidad antes de commit. Registro inválido no se publica ni se borra; incidente y diagnóstico protegido.

1. En transacción breve elegir pendientes con fecha_publicacion null, next_attempt_at elegible y claim ausente/vencido; lote configurable y orden estable fecha_creacion/id_evento conforme CA07. FOR UPDATE SKIP LOCKED; asignar claim_owner, claim_until e incrementar claim_version. Commit. Renovar o reducir lote antes de I/O si lease insuficiente.
2. Publicar persistente application/json mandatory al vhost /tpp-audit, exchange audit.events, routing audit.event.v1 conforme I06/18 e I07. Correlacionar confirm y return por publicación. No confundir ACK de broker con recepción durable del consumidor.
3. Sólo confirm positivo sin return y CAS por id_evento, claim_owner, claim_version, lease vigente y pendiente marca fecha_publicacion y libera claim; si UPDATE no afecta fila, no declarar éxito. Ningún lock SQL durante espera de RabbitMQ.
4. Ante NACK, return, timeout, desconexión o fallo SQL mantener obligación; actualizar intentos/error sanitizado/next_attempt_at y liberar claim únicamente con fence vigente. Si SQL falla, dejar expirar lease. Caída después de confirm permite redelivery del mismo eventId y envelope. No reescribir contenido, ni eliminar pendientes por número de fallas. No asumir confirm previo al reconectar.

Parámetros iniciales de I06/16: lote 50, polling 1s, lease 60s, confirm 10s, backoff máximo 5min; configurables, validar relaciones y renovar lease según latencia/lote. Prevalece I07/07-app-grants.sql e I07/09-migration-layout.md: purga restringida por tpp_migrator, sólo publicados con fecha_publicacion anterior a now()-interval de 24 horas y claim_owner/claim_until nulos; revalidar bajo lock y no borrar pendientes. No hay DELETE runtime, plazo máximo de permanencia ni purga de auditdb. Certificación del mantenimiento pendiente. Detener reclamación en shutdown; cerrar intentos o dejar vencer reserva. Logs eventId/traceId/instancia/intento/latencia y resultado, sin payload, motivos o secretos. Métricas de backlog, antigüedad, reintentos, confirmaciones, no enrutables, claims vencidos y salud de dependencias. TLS y grants mínimos según I07; verificar instalación limpia/upgrade sin recrear tablas.

## Consumo y separación de destinos

EDH-36 valida registro, forma y seguridad, calcula hash del envelope original válido, persiste en auditdb y confirma transacción antes de ACK. Mismo eventId/hash: duplicado equivalente sin segunda fila; mismo ID/hash distinto: incidente/cuarentena, sin sobrescritura. Retry/DLQ sanitizada bajo I06/17: ACK original sólo después de transferencia confirmada y enrutada; caso transitorio 5s/30s/2m/10m/30m, inválido directo a DLQ. No usar retry del consumidor como retry del publisher. Entrega al menos una vez, no exactly-once de transporte. No reconstruir envelope desde columnas de consulta.

EXECUTION_REQUESTED PR10 V1 (EDH-112/116) es comando ML sólo para materialización PENDIENTE, no mera aceptación CONFIRMED ni RECHAZADA. /tpp-ml pendiente de certificación. ExecutionCreated/ExecutionStatusChanged V2 I15 A11 son journal de métricas (EDH-112/121 → EDH-146), con sequence/position y snapshot; no reutilizan envelope de auditoría. V1 snake/camel queda histórico, sin fabricar posiciones. ModelPublicationChanged/VersionPublicationChanged son expectativas consumidoras, no productores certificados. CAT-04 no habilitado; cobertura incompleta no equivale a cero. Keycloak nativo se federa por EDH-33/34, no se replica como outbox; no fabricar timeout ni eventos ML genéricos. Confirmación en un destino no acredita otro.

## Aceptación y evidencia

Los 30 CA siguientes se ejecutan individualmente, no se fusionan. EDH-91 conserva fixtures, configuración, CI y evidencias de PostgreSQL/RabbitMQ reales; no se certifica con validación estática. Gates I08-04, I10-G06, I15-G11 y propietarios I17 permanecen abiertos. No activar productores antes de registrar variantes y verificar consumidores, seguridad y recuperación. 

- **CA01** — Cada cambio auditable confirmado por su propietario y su obligación de auditoría en appdb.integration.outbox_event se confirman en la misma transacción; rollback no publica.
- **CA02** — Persistir los ocho campos eventId,eventType,schemaVersion,occurredAt,producer,operationId,traceId,payload y hash TPP-EVENT-v1 del envelope completo; reintento conserva identidad y representación canónica.
- **CA03** — Migración evolutiva EDH-35 sobre outbox_event existente, sin recrearla ni interferir con tablas EDH-83.
- **CA04** — Validar UUID eventId y restricciones del esquema registrado, traceId W3C 32 hex minúsculas no cero cuando presente; permitir null sólo donde I06 lo admite, no inventar traza histórica.
- **CA05** — Instalación limpia y migración evolutiva verificadas en PostgreSQL real; índices soportan selección elegible.
- **CA06** — Sin triggers, escrituras directas auditdb, accesos Profile/Auth ni envío antes de commit en la transacción de Catálogo.
- **CA07** — Publicador común EDH-35 selecciona filas pendientes confirmadas, elegibles, en lote y orden deterministas.
- **CA08** — Dos instancias no reclaman simultáneamente fila con lease vigente: FOR UPDATE SKIP LOCKED y claim_version creciente.
- **CA09** — Confirmar claim antes de RabbitMQ; no mantener locks SQL durante I/O.
- **CA10** — Lease vencido recuperable automáticamente por nuevo claim con versión incrementada.
- **CA11** — UPDATE por CAS claim_owner y claim_version con lease vigente; claim obsoleto no altera fila ni published_at.
- **CA12** — Caída abrupta permite recuperación tras vencimiento de lease, sin intervención manual.
- **CA13** — Auditoría usa /tpp-audit, audit.events y audit.event.v1 conforme I06/I07; no transportar comandos ML allí; certificar topología.
- **CA14** — Mensaje persistente, content-type JSON y schemaVersion registrado; compatibilidad comprobada con EDH-36.
- **CA15** — Envelope de ocho campos conforme CA02, preservando UUID y occurredAt originales; operationId/traceId nullable según variante registrada.
- **CA16** — Publisher Confirms habilitados y comprobados por publicación.
- **CA17** — Sólo confirm positivo sin basic.return en publicación mandatory y CAS con fence/lease vigente marca publicado.
- **CA18** — Un basic.return impide marcar publicado aun si hay ACK del broker; conservar pendiente y error.
- **CA19** — NACK conserva pendiente y registra intento/error sin perder payload.
- **CA20** — Timeout o conexión cerrada antes de confirm conserva pendiente y permite reintento seguro.
- **CA21** — Caída después del confirm antes del UPDATE permite republicar mismo eventId y envelope.
- **CA22** — Fallo SQL al marcar publicado no pierde obligación ni genera falso publicado; reintentar.
- **CA23** — Backoff configurable evita bucle sin espera; jamás descartar pendiente por cantidad de fallas.
- **CA24** — Reintento y publicación tardía conservan envelope y hash completos; EDH-36 deduplica mismo eventId/hash.
- **CA25** — Métricas/logs/alertas documentados de backlog, antigüedad y errores, sin secretos ni payload sensible.
- **CA26** — Configuración externa validada al inicio: lote, intervalo, lease, timeout, concurrencia, conexiones y backoff.
- **CA27** — Limpieza independiente sólo de publicados elegibles según retención vigente; nunca pendientes.
- **CA28** — EDH-36 persiste una fila por eventId/hash; mismo ID y distinto hash es incidente/cuarentena, nunca sobrescritura; ACK sólo tras efecto durable.
- **CA29** — Pruebas reales PostgreSQL/RabbitMQ: éxito, NACK, return, carreras, corte de proceso y recuperación; no certificar desde documentos.
- **CA30** — CI conserva reporte reproducible, fixtures, configuración y evidencia EDH-91 con publicador común, sin duplicarlo.
