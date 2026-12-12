# A12 — Observabilidad, operación y gestión de incidentes
**Propietario EDH-150.** D156–168, D71–86, D100–114; G05/G07/G11/G12. [I02](../../I02/01-security-common.openapi.yaml), [I06](../../I06/21-convenciones-integracion.md), [I07](../../I07/19-deployment-recovery-runbook.md), [I15 A08](../../I15/anexos/A08-outbox-rabbitmq.md), [I15 A13](../../I15/anexos/A13-auditoria-observabilidad.md). No implementar nuevas plataformas ni introducir auditoría funcional por lectura.

## Telemetría
Reutilizar tpp_observability/propagación W3C y Monitoring I06/I07. TraceId hexadecimal no nulo, coincidente encabezado X-Trace-Id/error; incluso exportación deshabilitada. Nginx establece contexto de ingreso confiable, propaga traceparent interno, no acepta identidad de headers. Correlacionar productor/consumer por traceId/eventId autorizado en logs restringidos (no labels); logs sanitizados sin issuer/sub, identidad personal, token, payload ML, URL firmada, SQL crudo, credencial/cursor secreto, ni datos inválidos copiados. Alta cardinalidad prohibida para labels: actor, modelId, executionId, eventId, requestId, traceId. Labels de bajo cardinalidad: fuente, resultado/categoría de incidente, estado de cobertura, operación, status HTTP. Telemetría técnica no es métrica funcional ni auditoría de negocio. No crear auditoría por GET, ACK, replay, carga o reconciliación salvo requisito propietario; registro durable de incidentes operacional separado, actor técnico autorizado y evidencia, no sustituye I06. No cambiar resultado confirmado por fallo exportador de telemetría.

| Señal lógica (nombres físicos a certificar) | Unidad/evidencia y uso |
|---|---|
| Backlog/lag por fuente | mensajes pendientes, diferencia de posición si verificable, edad evento más antiguo; token opaco no restar |
| Eventos procesados/duplicados/obsoletos/conflictos/invalid schema | contadores monotónicos por fuente/resultado, tasas y alertas |
| Gaps/incident/DLQ | cantidad abierta, edad, estado de transferencia confirmada, alcance desconocido -> fuente completa |
| Health proyección | READY/INCOMPLETE/UNAVAILABLE y última verificación/reconciliación, baseline y corte certificado (posición/token en registro restringido, no label) |
| Snapshot/backfill/replay | páginas/ítems, duración, reinicios 410, divergencias, switchover/rollback, progreso durable |
| HTTP/SQL | histogramas latencia p95/p99, error 503 (distinguir AUTH_SERVICE_UNAVAILABLE / SERVICE_UNAVAILABLE / CATALOG_METRICS_UNAVAILABLE consumidor), pool, plan e índices, contención |
| Broker | confirm/return productor, reentregas, ACK tras commit, reintentos/backoff, consumo y prefetch/backpressure |
| Infra/recuperación | readiness/liveness, disponibilidad dependencias, backup/restore, ACL, capacity |

Alertar ante DLQ no vacía, gap/contradicción, proyección incompleta sostenida, lag creciente, divergencias de fuente, fallos repetidos y recuperación fallida. Umbrales, cadencia, retención, timeout operativo y RPO/RTO a fijar con datos reales en G05/G07/G11, no inventar SLA. Liveness no depende de READY funcional; readiness de ruta/dependencia no certifica cobertura. Métricas API caída no bloquea ML ni su Outbox. Separar colas/consumidores y recursos; límites de prefetch/backpressure/reintentos a probar, sin política de auditoría automáticamente. No Redis como checkpoint durable.

## Runbook
1. Detección: localizar fuente/agregado/posición si segura; registrar incidente durable con tipo y alcance, invalidar cobertura en tx A07 antes de ACK/lecturas certificadas nuevas. Sin alcance, invalidar fuente. Alertar y preservar evidencia sanitizada; no modificar productor ni reejecutar ML.
2. Contención: mantener ingestión durable si viable; en caída SQL NACK/reentrega acotada; evitar bucle de poison. Mensaje inválido -> transferencia a cuarentena/DLQ confirmada; conservar eventId/hash/referencia, no perder obligación. No purgar cola ni declarar READY por cola vacía. Consultas obligatorias -> 503, públicas informativas -> degradación I11.
3. Diagnóstico: verificar contratos/esquemas, actor, posiciones, checkpoint, journal/snapshot autorizados, historial retenido, logs, versión/entorno. Diferenciar duplicado idéntico y conflicto. Reconciliar vía A10; no consultar tablas ajenas ni fabricar V2/historia. Replay controlado, preservar bytes/eventId; resolver sólo con evidencia de cobertura, no por tiempo.
4. Recuperación: restaurar/crear shadow, validar datos y continuidad, switchover atómico con rollback; mantener incidentes abiertos hasta evidencia. Verificar p95/p99 y lag, reanudar sólo tras certificación. Registrar causa, fecha, versión/commit, evidencia y responsable. No declarar operativo G11 por existencia de dashboard.
5. Retención/restore: coordinar productores/consumidores/snapshots/rollback; no purge ciego, no TRUNCATE/DROP CASCADE. RPO/RTO y ACL reales; confirmar recuperación PostgreSQL+RabbitMQ y proyecciones antes de cerrar.

## Aceptación
Testcontainers/entorno PostgreSQL >=15 y RabbitMQ reales, falla broker, SQL rollback, crash tras commit/pre-ACK, replay, conflicto, pérdida cobertura, restore, respuesta 503 y degradación, 100/1000/10000 candidatos, latencias, trace y logs sin secretos, independencia ML. Inyectar falla de telemetría sin alterar ejecución confirmada; capturar resultados CI, no sólo screenshots. G11/G12 OPEN, no evidencia ejecutada aquí.
