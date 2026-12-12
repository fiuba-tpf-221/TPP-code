# A10 — Snapshot, backfill, reconciliación y recuperación
**Propietario EDH-150.** D87–114, D106, PR02–05; G04/G06/G07/G12. Fuentes [I15 A02](../../I15/anexos/A02-inferences-internal.openapi.yaml), [I15 A12](../../I15/anexos/A12-exportacion-backfill-metricas.md), EDH-82 e I10, paquetes históricos `EDH-82_attachments (1).zip` y `F5-P09-A_Versiones_descripciones_y_anexos.zip`. No cambiar sus contratos ni declarar READY operativo.

## 1. Contratos consumidos
| Aspecto | Inferencias I15 | Catálogo EDH-82/I10 |
|---|---|---|
| GET interno histórico | /internal/v1/metrics-export/executions-snapshot | /internal/v1/metrics-export/catalog-snapshot |
| Params | snapshotId UUID opcional primera; requerido si cursor; cursor opaco; limit 1..1000 default500 | iguales, según OpenAPI histórico verificado |
| Envelope | schemaVersion=2, snapshotId, watermark decimal canónico >=0 int64, items, complete, nextCursor | snapshotId, watermark string no vacío, items, complete, nextCursor; no imponer schemaVersion2 |
| Ítem | executionId, modelId, modelVersionId, actor{issuer,sub}, requestedAt,status,statusOccurredAt,sequence | modelId, modelStatus, sequence, publicEligible obligatorios; versionId UUID/null opcional y versionStatus BORRADOR/PUBLICADA/RETIRADA/null opcional |
| Productor | commit cursor primero, luego locks dominio I15 | locks dominio EDH-71 primero, cursor después I10 |
| Respuesta | 200 página estable; 400 inválido; 401/403 técnico; 410 expirado; 503 fuente no verificable | mismos códigos; watermark tipo texto, no asumir decimal por schema |

El `complete` y `nextCursor` deben ser coherentes (null si complete; no null si restante), snapshotId y watermark constantes; validar además invariantes semánticas. Para Catálogo: determinar de forma certificada modelo vs versión, correspondencia de estado, publicEligible y secuencia por agregado (no asignar sequence de versión al modelo); si representación de modelo repetido o campo opcional no permite determinar secuencia propia, G04 exige aclaración/proveedor exacto, no inventar valores. Validar cobertura de cambios que afectan elegibilidad, incluidas publicaciones/retiros y cambios propietarios de contratos relevantes, sin implementar moderación EDH-67. I10 prevalece sobre protocolo histórico original de lock cursor primero/Flyway. Los endpoints son antecedentes propietarios y no se activan sin perfiles técnicos; interfaz local preferida. No consultar tablas/journal por SQL directo. No crear un GET de watermark o replay alternativo unilateralmente; obtener evidencia de corte mediante interfaz propietaria/capacidad autorizada existente (snapshot o medio de reconciliación acordado y certificado). Si falta medio verificable, mantener INCOMPLETE/UNAVAILABLE y gate abierto.

## 2. Procedimiento reproducible
1. Inventariar versión de contratos/productores, identidad técnica, datos antiguos, posiciones, secuencias, retención, colas, escritor/consumidor y gates. Respaldos, restore probado, ventana y actor técnico autorizado. Abrir generación shadow BUILDING, checkpoints de ambas fuentes INCOMPLETE. Activo anterior no se borra; si cobertura actual afectada, marcarla INCOMPLETE antes de ofrecer lecturas. Acordar captura durable de mensajes desde antes del corte; consumidor y journal local validados A06/A07. No parar ML por fallo de Métricas.
2. Obtener snapshot de Inferencias y de Catálogo (cortes independientes). Fuente materializa set y ordinal estable bajo barrera/tx propietaria, no MVCC abierto entre HTTP. No inferir READY de productor ni de primer resultado 200. Validar schema, identidad, status, UUID, sequence/position y asociaciones. Capturar snapshotId/watermark, cursor y perfil de fuente; no reutilizar cursor de otro snapshot/alcance. No sostener transacción local durante IO.
3. Páginas: verificar request cursor, respuesta, limit, snapshotId, watermark, continuidad, no ciclo/repetición de cursor, complete/nextCursor, ordinal/orden conforme contrato propietario; persistir página y progreso atómicamente con carga en shadow, hash página/cursor para replay seguro. Si se reintenta exactamente misma página por incertidumbre local, recuperar ledger, no duplicar. Mismo ID en distintas páginas (salvo repetición de modelo en filas de versiones expresamente documentada) o datos contradictorios -> incidente; no silencioso UPSERT. Validar que cada executionId es único, actor exacto y vínculo modelo-versión coherente; si falta referencia, resolver o no certificar. No comparar sequence entre agregados. 410 -> invalidar progreso fuente, reiniciar nuevo snapshot/corte en nueva carga controlada, no mezclar páginas, preservar inbox y activo. 400 -> diagnosticar parámetros/contrato; 401/403 técnico -> detener hasta autorización; 503 -> reintento técnico acotado o reprogramación, mantener incompleto.
4. Verificar conjunto completo, conteos totales/por estado/modelo/versión/fecha y usuarios únicos, ausencia de duplicados, exactitud de identidad, prueba de que fuente acredita membresía/cobertura del corte. El envelope no promete `totalItems`: no inventar campo ni considerar `complete=true` suficiente por sí solo. Productor debe acreditar construcción completa/ordinal/conteos mediante evidencia autorizada. Cutoff 0 y snapshot vacío certificado puede ser válido; cola vacía sin baseline nunca READY.
5. Reproducir cambios posteriores a cada corte, a partir de captura durable/retención de productor y posiciones confirmadas; dedupe eventId/hash por generación. Para evento <= cutoff sólo marcar baseline cubierto si evidencia del corte; para > cutoff aplicar A07, detectar gaps de posición/secuencia, no retroceso, no inventar historia. Para Catálogo token opaco: comparación/orden sólo por mapeo certificado de journal; no asumir igualdad decimal de ambos streams. Si falta historia V1, baseline explícita, no reemitir evento ficticio. Si se pierde retención, reiniciar snapshot completo. No usar sólo max observed. Confirmar cut actual de cada fuente y correspondencia con estado en shadow; si aparecen cambios posteriores, continuar hasta convergencia demostrable, sin certificar proyección adelantada no cubierta. Si no converge dentro de ventana operativa, mantener INCOMPLETE y alertar; límites de ventana/lag se certifican G07/G11, no SLA inventado.
6. Resolver incidentes sólo con evidencia referenciada; validar comparaciones y cobertura. Switchover: bajo lock local fijo sobre puntero/captura y checkpoints (sin IO remoto), comprobar que no entró cambio sin aplicar y que la generación shadow está certificada para sus cortes; transacción local cambia puntero/estado, conserva anterior para rollback. Si cambio entró antes de lock, aplicar/reconciliar o abortar; si después, consumidor procesa en nueva generación por ledger. Nunca vaciar activo antes del cut. Lectores REPEATABLE READ observan una generación completa, no mitad de dos. Registrar corte, actor, resultados, evidencia y fecha. `READY` sólo por G04/G06/G07 según A07, no por promoción declarativa del snapshot.
7. Reconciliación periódica/técnica (cadencia y umbrales a certificar, no refresco automático UI): incidente, gap, DLQ, cambios de visibilidad, recuperación, restauración o lag; reconstrucción parcial sólo si ámbito completo demostrable, en otro caso reconstrucción global shadow. Capturar diferencias, estado autoritativo y corte, corregir monotónicamente en nueva generación; nunca borrar histórico funcional por ausencia ambigua. Validar antes de recertificar. No lectura por ejecución a productor para consultas de negocio normales.

```mermaid
sequenceDiagram
 participant Q as RabbitMQ
 participant M as Métricas
 participant I as Inferencias
 participant C as Catálogo
 participant P as appdb Métricas
 M->>P: Shadow BUILDING e inbox durable
 par Snapshots independientes
  M->>I: Exportación autorizada
  I-->>M: snapshotId/cutoff/items
 and
  M->>C: Exportación autorizada
  C-->>M: snapshotId/token/items
 end
 loop Páginas estables
  M->>P: TX página + cursor + hash/progreso
 end
 Q-->>M: Eventos concurrentes
 M->>P: Ledger durable, replay posteriores al corte
 M->>M: Comprobar continuidad y referencias
 alt Falta cobertura/410/conflicto
  M->>P: INCOMPLETE, incidente/reinicio
 else Cobertura demostrada
  M->>P: TX lock puntero + switchover certificado
 end
```

## 3. Rollback, restore y retención
Ante fallo previo cut conservar puntero anterior (si afectado, INCOMPLETE); posterior cut invalidar health y revertir puntero sólo a generación anterior compatible y reconciliable, no declarar READY viejo. Tras backup restore invalidar certificados, comprobar journal/retención/posiciones con productores y reconciliar antes de leer. No borrar outbox/journal productor, no DROP CASCADE, no reejecución ML. Retención coordinada: mínimo watermark de consumidores activos y snapshots/rollback/obligaciones pendientes es condición necesaria, no suficiente. Inventariar alcance, evidencia de replay/backfill y exclusión durable antes de compactar, conservar FK internas y dedupe; sin TTL ciego ni 24h de auditoría, sin purge en este diseño. RPO/RTO, plazos, capacidad, ventanas, backpressure y proceso de incidentes pendientes de certificación por responsables.

## 4. Pruebas
Dos productores y cambios mientras se paginan; snapshot repetido/cursor mal ligado; 410; duplicado, desorden, hueco, pérdida de retención; schema V1 incompleto; actor no UUID; carrera retiro tras éxito; crash antes/durante/después switchover y restore; usuario modelo con dos versiones; error 503 vs cero. Reconciliar evidencia de ambos productores con PostgreSQL/RabbitMQ real. I15-G11/G12 e I16-G04/G06/G07/G12 abiertos; contrato Catálogo de eventos físicos/mapeo de watermark no certificado.
