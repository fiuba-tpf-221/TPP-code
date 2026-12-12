# A03 — Concurrencia, transacciones, idempotencia y auditoría efectiva

**Propietario:** EDH-132. D12–D19, D24–D28. Depende de EDH-71, EDH-131, EDH-79/88/92, EDH-93/35/36. Reutilizar [I09 concurrencia](../../I09/05-models-concurrency-sequence.mmd), [I10 estados y locks](../../I10/anexos/A03-estados-bloqueos-idempotencia.md), [I06 canonicalización](../../I06/21-convenciones-integracion.md), [I11 consultas](../../I11/anexos/A02-consultas-consistencia.md) y A02/A04. No servicio independiente, no llamada HTTP interna, no migración ejecutada.

## 1. Frontera y reglas

`addModelFavorite(Principal, modelId, traceContext)` / `removeModelFavorite(...)` son servicios locales de aplicación; Principal humano validado por tpp_security antes de consultar DB, issuer exacto, subject opaco, sin identidad de cliente. `FavoriteState` propietario A01. Elegible significa modelo PUBLICADO y al menos una versión PUBLICADA elegible de I11, par INPUT/OUTPUT completo según EDH-94; recomendada opcional. Aplicar misma definición de elegibilidad que catálogo, no crear otro validador. Modelo inexistente 404 MODEL_NOT_FOUND; BORRADOR, RETIRADO o sin versión elegible 409 MODEL_NOT_AVAILABLE tanto para PUT como DELETE incluso si serían no-op. Cero cambios ante esas respuestas. No revelar estado a quien no supera autenticación; no exigir models.manage/predictions.use ni excluir propietario. No consultar Keycloak para resolver nombres durante locks. No disparar inferencias ni alterar precedencia durable CONFIRMED I10/EDH-112.

## 2. Orden transaccional compartido

- BEGIN READ COMMITTED, misma conexión y transacción para locks, relecturas, cambio, validación de evento, Outbox y resultado. Sin commits auxiliares. Antes de locks obtener preliminar de category_id. Si no hay modelo, revalidar ausencia con lectura autorizada; 404 si confirmada, si aparece recurso volver al protocolo sin adquirir categorías después del modelo.
- EDH-71: deduplicar categorías, bloquear secuencialmente por UUID ascendente con SELECT FOR UPDATE, luego modelo. Releer asociación, status, existencia y demás condiciones; si cambia conjunto requerido, rollback completo y nuevo intento con prelectura, nunca incorporar nueva categoría bajo lock de modelo. No alterar categoría por favorito. La lectura de versiones/contratos publicados se hace bajo lock común del modelo, que TODOS los escritores de elegibilidad/publicación/retiro deben respetar. Si una ruta propietaria requiere locks de versiones/dependencias, adquirir en orden global I10 antes del lock específico de favorito; nunca al revés. Certificar rutas reales EDH-79/88/92/94/95, no basta fixture; impedir habilitación si existe bypass. Releer elegibilidad bajo locks en sentencia posterior; si no elegible terminar sin escritura.
- Después, lock transaccional del par (`pg_advisory_xact_lock(bigint)`); no lock de sesión ni barrera durable I06 administrativa. Calcular clave determinista con `TPP-LOCK-v1` sobre array JSON canónico exacto `["model-favorite", issuer, sub, modelId]`. `modelId` UUID canónico minúsculo con guiones, `issuer`/`sub` exactos, no trim/normalización. TPP-CANON-v1 UTF-8, JSON compacto, sin BOM o newline; domain ASCII `TPP-LOCK-v1` + NUL + bytes JSON. SHA-256, primeros 8 bytes signed int64 big-endian. Misma familia bigint, no dos int32; no utilizar hash como identidad ni persistirlo en lugar de subject. Toda instancia usa la misma función compartida. Colisión entre pares sólo añade exclusión; consultas siempre por subject/model UUID exactos. Ver vectores en control de validación, no código productivo.
- Leer relación vigente del par y aplicar operación. PUT sin vigente: nuevo UUID de ciclo y ts, INSERT. PUT vigente: no cambio. DELETE vigente: UPDATE por id y par y `deleted_at IS NULL`, rowcount 1; DELETE sin vigente: no cambio. Capturar before/after de la fila real, no del frontend. Si rowcount o unicidad contradice el protocolo, rollback y defecto de integridad; 23505 funcional no se reintenta. No usar UPSERT que reabra un ciclo ni reescriba timestamps en no-op. DDL parcial garantiza una vigente aun frente a error concurrente; no sustituye locks.
- Cambio efectivo: construir evento A04, validar estructural y semánticamente, sanitizar por construcción, insertar Outbox atómico. Si evento, respuesta o escritura no se pueden construir coherentemente, rollback de todo. No-op no genera evento, no modifica fila ni tiempos.
- Antes de COMMIT, calcular en una sola sentencia `isFavorite` y `favoritesCount` con EXISTS/COUNT sobre relaciones vigentes y `model_id` exacto, incluyendo cambios de propia tx. Validar modelo, tipo boolean, entero no negativo y coherencia (`isFavorite=true` implica count >=1). No datos remotos. Mantener locks hasta commit. Retornar 200 sólo tras commit confirmado, con estado y conteo de esa lectura; otro usuario puede cambiar el contador después de commit y antes de recibir la respuesta. No prometer snapshot permanente. Si hay respuesta previa al commit incierto, descartarla; no replay. No IO HTTP/Keycloak/MinIO/RabbitMQ bajo locks ni consultas remotas para completar evento/DTO.

Pseudocódigo de intención (no implementación):

```text
assert validated_human_principal, trace_id_nonzero
for attempt in 1..3:
    BEGIN READ COMMITTED; SET LOCAL lock_timeout = config_EDH71
    preliminary categories; lock category UUID ASC; lock model; re-read
    if category set changed: rollback; retry only under budget
    if absent: rollback; 404
    if not eligible: rollback; 409 MODEL_NOT_AVAILABLE
    acquire xact advisory lock(TPP-LOCK-v1([namespace, issuer, sub, modelId]))
    current = select current pair
    if PUT and current absent: insert new relation; before=null; after=actual row
    elif DELETE and current present: close exact row; before/after=actual rows
    else: effective=false
    if effective: validate envelope + semantic invariants; INSERT shared outbox
    state = one SQL statement EXISTS + COUNT; validate response
    COMMIT confirmed; return 200 FavoriteState
```

## 3. Reintentos y resultados

EDH-71: máximo 3 intentos totales (incluida prelectura/cambio de conjunto), sólo SQLSTATE 40P01, 40001, cambio de conjunto y 55P03 tras rollback confirmado. lock_timeout local candidato 5 s por adquisición, backoff candidato 50/100 ms + jitter acotado/configurable fuera de tx; no convertir a SLA ni a deadline I06 de locks de sesión. Agotamiento de contención conocida 409 RESOURCE_BUSY; otros SQL no clasificados / invariantes inesperadas con rollback confirmado 500 INTERNAL_ERROR, dependencia indispensable indisponible 503 SERVICE_UNAVAILABLE. No retry por 4xx, 23505 funcional, error de esquema, pérdida de conexión en COMMIT, timeout/resultado ambiguo después de envío; el cliente tampoco reenvía automáticamente. Si commit no se puede determinar y aún hay transporte, 503 SERVICE_UNAVAILABLE con mensaje seguro de incertidumbre (no garantizar ausencia de efecto); si conexión de cliente se perdió quizá no exista respuesta. Reconsultar GET I11, no nuevo journal, Idempotency-Key o consulta de operación. La lectura recupera estado actual, no atribuye un evento ni demuestra si la solicitud particular tuvo efecto cuando hubo cambios intermedios. Una intención nueva manual sólo desde estado actualizado y elegible. No-op idem bajo elegibilidad, no exactly-once de peticiones tardías: PUT A, DELETE B, replay viejo de PUT puede crear otro ciclo. Fallo del transporte post-commit no revierte hecho confirmado. 200 confirmado no se degrada por publicación RabbitMQ posterior ni fallo de lectura frontend.

```mermaid
sequenceDiagram
    participant UI as React/I05
    participant API as Router EDH-134
    participant S as EDH-132
    participant DB as appdb
    participant O as EDH-93/35
    UI->>API: PUT/DELETE + Bearer
    API->>API: tpp_security y contrato
    API->>S: Principal, modelId, trace
    S->>DB: BEGIN y locks EDH-71
    S->>DB: Releer elegibilidad; lock xact par
    alt cambio efectivo
        S->>DB: INSERT ciclo o cierre de vigente
        S->>DB: INSERT outbox validado A04
    else no-op
        Note over S,DB: Sin mutación ni Outbox
    end
    S->>DB: EXISTS + COUNT; COMMIT
    DB-->>S: Commit confirmado
    S-->>API: FavoriteState
    API-->>UI: HTTP 200 + X-Trace-Id
    O->>DB: Claim posterior al commit
    Note over O: Publicación y reentrega I06/EDH-93
```

```mermaid
sequenceDiagram
    participant F as Favorito
    participant R as Retiro/publicación
    participant DB as appdb
    F->>DB: Lock categoría, modelo
    R->>DB: Solicitar mismo orden (espera)
    F->>DB: Verificar elegible, lock par, cambio+Outbox, COMMIT
    R->>DB: Releer, transición propietaria, COMMIT
    Note over F,R: Si retiro gana primero, favorito devuelve 409; si favorito gana, queda histórico oculto
```

## 4. Carreras y límites

Probar dos PUT del mismo par (1 ciclo, 1 evento), dos DELETE (1 cierre), PUT/DELETE en ambos órdenes, distintos usuarios mismo modelo, colisiones forzadas de lock distintos pares, cambio de categoría durante prelectura, deadlock/timeout, rollback Outbox, pérdida de conexión y commit incierto, retirada de última versión/publicación posterior y retiro total de modelo (irreversible según I09/I10). Si favorito gana antes de retiro, éxito válido en ese orden; retiro no cancela ni borra favorito. Si retiro gana, 409 sin cambio. Si vuelve elegibilidad mediante publicación válida de modelo que no está RETIRADO, reaparece el ciclo vigente sin evento nuevo. No reactivar un modelo RETIRADO fuera de reglas existentes. Invariante FK protege histórico; no permitir cascadas al eliminar borrador ni suprimir ciclos para hacer pasar FK. Pruebas SQL con conexiones/barreras reales, no prometer serialización con escritores que no cumplen EDH-71.

## 5. Emisión y consumo de auditoría

A04 define contrato cerrado de las dos variantes y puntos de extensión del registro I09. `eventId` UUID estable por transición, `producer=model-catalog`, `schemaVersion=1`, `operationId=null`, `traceId` W3C no nulo, `occurredAt` instante de cambio efectivo UTC (mismo ts del ciclo nuevo/cerrado). Payload canónico I06/I09: actor USER (`id=sub` exacto), affectedUser=null, entity MODEL_FAVORITE (`id` UUID del ciclo), action=eventType, result=SUCCESS, reason=null, before/after y references.models con exactamente un modelo. Snapshots mínimos `id,userId,modelId,isFavorite`; el ID de usuario debe igualar actor, el ciclo entity, el modelo referencia, y en baja before/after mismo ciclo. Alta before=null/after true; baja before true/after false. No copiar email, claims completos, headers o texto de errores. Para actor se usa `display=null,displayOrigin=UNAVAILABLE` cuando no se dispone de nombre autorizado seguro sin IO; no inventar display; entidad puede usar null/UNAVAILABLE siempre (UUID explícito), referencia de modelo display histórico seguro desde fila bloqueada o null/UNAVAILABLE, no reconstruir desde estado actual. Validar coherencia antes de sanitizar y no redactar identificadores obligatorios hasta romper semántica: si no es seguro emitir, rollback. Consumidor verifica también invariantes observables, no sustituir valores con directorio actual; cualquier campo inseguro fuera de allowlist invalida evento. `occurredAt` debe corresponder al ts de transición, verificación de productor con fila; consumidor no lee appdb. TPP-EVENT-v1 sobre envelope completo exacto, no transport metadata, no reserializar para modificar contenido. Copiar `eventId,tipo_evento,schema_version,producer,operation_id,trace_id,fecha_evento` a columnas I06 coherentes con envelope JSONB completo.

Reutilizar EDH-93/35 (único publisher, `/tpp-audit`, `audit.events`, `audit.event.v1`, claim_version, lease, confirmación positiva y sin return, backoff/retención I06). EDH-36 valida y persiste antes de ACK, deduplica por eventId y hash; igual hash = reentrega, distinto hash = diagnóstico/DLQ según I06, no sobrescribir ni persistir segundo hecho. No duplicar Outbox, publisher, consumidor o broker. No evento de dominio de métricas, journal, GET, no-op, fallo de negocio, migración, retiro o reaparición. Incorporar catálogo de acciones/entidades y read projection con audit.view en EDH-11/33/34/36 y otros propietarios I06; registro de variantes extensible sin reemplazar I10 ni futuros dominios. Gate G05 antes de mutaciones. Logs técnicos trazas y códigos controlados, no tokens/subject en métrica de alta cardinalidad, no payloads sensibles. Mantener salvedades I09 de equivalencia semántica previa EDH-36/11/154; no modificar esas descripciones en R3.
