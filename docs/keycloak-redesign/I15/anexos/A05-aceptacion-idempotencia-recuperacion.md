# A05 — Aceptación durable, idempotencia y reconciliación
**Propietario EDH-118**; EDH-115/113/82/88/92/71/94/96/101. I15-D19–44, D46–48, D81–85; PR01–PR06. Candidato R3; no certificación. [A01 API pública](A01-inferences-public.openapi.yaml), [A03 integración](A03-catalog-acceptance-integration.openapi.yaml), [I10 CT-05](../../I10/complementos/CT-05-inferencias-confirmed.md), [I10 A03](../../I10/anexos/A03-estados-bloqueos-idempotencia.md).

## Fuente de verdad y precondiciones
El humano presenta JWT Bearer válido, permiso `predictions.use` y selección exacta. EDH-158/Keycloak no concede por sí solo ownership ni aceptación. `GET /api/v1/inferences/prepare?modelId=...&versionId=...` (PR01, GET histórico) sólo observa elegibilidad y contratos. PR14 preserva GET sin versionId: devuelve opciones elegibles y recomendada informativa, con versionId/inputContract/outputContract nulos; nunca selecciona ni reserva. Con versionId explícito devuelve los contratos exactos, o error si no elegible. Modelo PUBLICADO y versión PUBLICADA, contratos completos y manifiesto/artefacto compatible según dueño Catálogo; recomendada opcional. Sin recomendada, selección explícita antes de GET exacto. No reservar ni ejecutar desde navegación. El POST vuelve a autorizar; para repetición validar origen propio, estado EXITOSA/FALLIDA, mismo modelo/versión y token cuando corresponda. Preparación/lectura de contratos autorizada puede usar interfaces de Catálogo antes de rechazo formal; **no invocar reserva/confirmación** si input inválido. No reemplazar versión por recomendada.

Contrato histórico EDH-94: `id,logicalType,schemaVersion,revision,definition`; A03 conserva proyección tipada histórica, roles INPUT/OUTPUT en AuthorizationRecord y versión exacta del envelope. A01 proyecta contrato público con versionId/contractType conforme I11, no entrega manifiesto/artefactos internos. EDH-96/101 es única autoridad de `validateInstance`. Verificar contrato y completitud publicada por dueño, parser/validador/adaptador exactos y snapshot recibido. `executionManifest`: manifestSchemaVersion, runtimeId/runtimeVersion, artifactFormat/artifactRef/artifactSha256, inputAdapterId/Version, outputAdapterId/Version; no resolver artifactRef como storage_key. Verificar registro de combinaciones y digest, sin introducir soporte no certificado. `artifact` legacy sólo adaptador explícito expand/migrate/restrict, equivalencia exacta; inconsistencia técnica falla cerrada, sin rechazo formal ficticio ni segundo intento. No usar Contract provisional I10. Preservar I10 CT-04 y G05/G07, SDK y registro físico pendientes.

## Entradas y fingerprint (PR02–PR03)
Se conserva POST `/inferences` y representación histórica JSON `inputArtifactToken`; como el OpenAPI original no describe emisión para carga inicial, añadir en **esa misma operación** JSON `input` (objeto SINGLE_RECORD o string TEXT) y multipart `file` (CSV/IMAGE), mutuamente exclusivos, metadata modelId/versionId/originExecutionId opcional. Sin endpoint nuevo, sin token ficticio, sin usar GET para subir. Las rutas legacy siguen desactivadas si su emisor no está certificado. Reutilización de archivo sólo token de origen emitido por rerun-context, con originExecutionId obligatorio en la rama canónica JSON_TOKEN (PR15); nuevas entradas directamente POST. Validar estructura estricta, duplicados y Content-Type, límites de streaming, UTF-8 y parser decimal exacto. No persistir intento funcional por errores de transporte que impiden identificar y recibir formalmente la solicitud. 413/415 antes de aceptación, no inventar ejecución.

Clave UUIDv4 parseada según I02 (hexadecimal en ambas cajas en el transporte), normalizada a representación canónica minúscula en persistencia y comparación; ámbito (issuer exacto, sub opaco, operación CREATE_INFERENCE). No confundir clave, requestId (servidor UUID estable) ni Execution.id. Huella propuesta `TPP-FP-v1` según I06/21 sobre objeto canónico de enteros/strings sin valores ML decimales: `{operationType:"CREATE_INFERENCE",targetId:versionId,data:{modelId,versionId,originExecutionId:null|UUID,representation:"JSON_VALUE"|"JSON_TOKEN"|"FILE",contentSha256:<hash>}}`. UUID normalizados; para JSON_VALUE y JSON_TOKEN hash SHA-256 de bytes UTF-8 exactos del body recibido, sin BOM, rechazar duplicados al parsear; token nunca en log ni persistido en claro. UI conserva cuerpo serializado de intención en memoria para recuperación explícita. JSON equivalente con bytes diferentes se considera huella diferente (PR03, decisión conservadora; no prometer igualdad semántica de valores decimales). Para multipart hash de bytes exactos del archivo sin boundary, y metadata canónica (IDs) más media type normalizado en `data.mediaType` para FILE; rechazo si partes extras/duplicadas. No incluir nombre de archivo, timestamps, token humano, traceId ni datos de resultado. Validación formal y persistencia de input completo por A07; hash puede computarse por streaming. Si cambiar input, versión u origen, generar una nueva clave sólo tras decisión explícita y resolución de anterior. Validar permiso humano antes de buscar clave; replay propio autorizado compara huella antes de revalidar condiciones mutables de publicación/token. En pérdida de permiso no permitir nuevo POST, historial sigue accesible; reconciliador técnico independiente recupera aceptación confirmada. Una clave antigua de formato/huella legacy no se convierte por suposición: conservar evidencia y verificar adaptador antes de replay.

## Algoritmo, transacciones cortas y orden de precedencia
1. Autenticar/autorizar, validar transporte y construir huella. Leer intención por actor/clave. Si existe, bajo control local verificar huella: diferente -> 409 IDEMPOTENCY_CONFLICT; igual -> recuperar resultado durable o resolución, no nueva reserva/predict. Evitar IO remoto bajo lock. Si no existe, consultar precondiciones propietarias y decodificar/validar INPUT con EDH-96; no llamar predict. Almacenar input completo recibido privadamente, hash real y referencia durable según A07. Doble solicitud concurrente sólo una intención gana UNIQUE. Huellas iguales recuperan ganadora, no crear segunda; staging sobrante no referenciado sólo limpiable con exclusión durable. Si validación de entrada formal falla (y precondiciones de seguridad/contrato comprobadas), commit local REJECTED_LOCAL + RECHAZADA + input/errores + auditoría + métrica ExecutionCreated. 422 RejectionResponse; no reserva/confirmación/EXECUTION_REQUESTED. Dependencia indispensable indisponible, input no interpretable por fallo técnico, error de auth o retiro observado -> no convertir en RECHAZADA ficticia.
2. Si input válido y precondiciones, commit PREPARED con requestId, actor, huella, origen inmediato, input íntegro, referencias y versiones de contrato/validador; confirmar commit antes de efectos externos. Timestamp de solicitud de intención se conserva al materializar. Asegurar obligación recuperable; claim local corto del reconciliador (owner, lease, versión) para evitar trabajo redundante; exactitud depende de idempotencia de proveedor, no sólo lease. Si commit incierto, releer primero. No reservar con requestId nuevo.
3. Catálogo recibe actor validado vía interfaz local autorizada o caller técnico certificado (no confiar en query/browser), requestId, fingerprint y modelo/versión; crea reserva idempotente identificador/token/expiración (PR04 token explícito). Replay misma tupla recupera registro; distinta huella/actor/versión 409. Confirmación con authorizationId/requestId/token revalida condiciones bajo orden EDH-71: categoría(s) UUID asc., modelo, versión(es) UUID asc., dependencias. Commit de `CONFIRMED` es punto de linealización. Las locks viven sólo dentro de transacción propietaria, ningún HTTP/MinIO/Rabbit bajo ellas. Confirmar compara snapshot validado con el obtenido al reservar/confirmar; contratos/manifiesto inmutables para versión publicada; contradicción técnica no iniciar ML. Si retirada antes de CONFIRMED, 409, DENIED sin ejecución; expirada sin confirmación no aceptación. Si CONFIRMED antes de retiro, conserva permiso, contratos, manifiesto y artefacto históricos, incluso si la materialización es tardía; replay no revalida publicación vigente para cancelar una aceptación anterior.
4. Con registro CONFIRMED autoritativo, transacción appdb de Inferencias: cursor de métricas primero según A12, lock intención, revalidar requestId/actor/huella/snapshot/estado, si existe ejecución comparar y recuperar; si no, crear PENDIENTE único, referencia INPUT, snapshots y `origin_execution_id`, intención MATERIALIZED, comando EXECUTION_REQUESTED, evento métricas ExecutionCreated y auditoría canónica. Confirmar todo o rollback completo. 202 sólo id real (`Execution.id`, PR05); replay 202 mismo id, estado confirmado actual puede haber avanzado. 422 replay de RECHAZADA; 409 replay de DENIED confirmado. No publicar Rabbit directamente antes de commit. Validación formal OUTPUT posterior al predict.
5. Ante timeout/corte después de PREPARED o reserva/confirmación, no inferir denegación: consultar registro propietario por requestId. Si CONFIRMED, materializar exactamente una ejecución. Si RESERVED vigente, resolver según protocolo propietario con mismo requestId/authorizationId, sin nuevo permiso humano artificial ni reintentar ML; si reserva no confirmada y actor ya no está autorizado antes de aceptación, no confirmar por sustitución técnica: tratar nueva autorización según política propietaria; toda duda permanece recuperable. Si DENIED/EXPIRED/no aceptación confirmable autoritativamente, finalizar intención según regla propietaria, no estado RECHAZADA. 404 de lookup sólo ausencia si caller autorizado y fuente consistente, no prueba de que no haya una confirmación concurrente: revalidar barrera/idempotencia del dueño; en incertidumbre mantener PREPARED/CONFIRMED recuperable. 503 `AcceptanceResolution` state RESOLVING/requestId/retryWithSameIdempotencyKey=true/traceId no nulo + Retry-After entero positivo; no `executionId` ni PENDIENTE ficticios. Si caída antes de intención durable, ErrorResponse 503; no inventar requestId. Reconciliador actúa sin cliente, sin usar token de usuario caducado. Registrar duración/backlog e incidencia, no hacer purge de intenciones pendientes ni clave susceptible de replay. Ningún retry ciego de escrituras, nunca generar nueva clave por timeout.

## Estados de intención (no estados funcionales de ejecución)
PREPARED → CONFIRMED (evidencia durable del dueño) → MATERIALIZED, o PREPARED → DENIED (sin CONFIRMED, decisión autoritativa). REJECTED_LOCAL se crea localmente sin reserva. El registro local CONFIRMED puede ser transitorio o estar ausente durante crash; autoridad es el registro Catálogo. `CONFIRMED` sin MATERIALIZED no aparece en historial, no evento de métricas ni rating. Estados funcionales A06.

```mermaid
sequenceDiagram
 participant R as React EDH-158
 participant I as Inferencias
 participant S as MinIO privado
 participant C as Catálogo
 participant P as PostgreSQL propietario
 R->>I: GET prepare con IDs exactos y permiso
 I->>C: Consultar versión y contratos autorizados
 C-->>I: Snapshot observado
 I-->>R: Preparación (sin reserva)
 R->>I: POST con clave y entrada
 I->>I: Auth + huella + decode/validate INPUT
 I->>S: Staging, verificar y preservar bytes
 alt Input formal inválido
 I->>P: REJECTED_LOCAL + RECHAZADA + errores/eventos
 P-->>I: Commit confirmado
 I-->>R: 422 RejectionResponse
 else Entrada válida
 I->>P: PREPARED durable
 P-->>I: Commit confirmado
 I->>C: Reserva idempotente por requestId
 C-->>I: RESERVED/token/expiración
 I->>C: Confirmación por misma tupla
 alt Retiro anterior
 C-->>I: DENIED/409 autoritativo
 I->>P: DENIED sin ejecución
 I-->>R: 409
 else CONFIRMED anterior a retiro
 C-->>I: Confirmación durable y snapshot
 I->>P: MATERIALIZED + PENDIENTE + comando + eventos
 P-->>I: Commit único
 I-->>R: 202 id real
 else Respuesta perdida
 I-->>R: 503 RESOLVING + Retry-After
 I->>C: Reconciliar por requestId sin cliente
 C-->>I: Estado autoritativo
 I->>P: Materializar sólo CONFIRMED, CAS/UNIQUE
 end
 end
```

## Fallos y oráculos
| Punto de corte | Resultado requerido |
|---|---|
| Staging antes de intención | Objeto potencial huérfano recuperable; no aceptación; limpieza sólo demostrada. |
| PREPARED antes de reserva | Reconciliar identidad/estado del dueño por requestId; no nueva intención. |
| Reserva sin confirmación | Puede expirar/ser denegada; no contador, no ejecución. |
| CONFIRMED antes de materializar | Aceptación preservada aun con retiro; materialización única sin cliente. |
| Commit de PENDIENTE antes de respuesta | Misma clave recupera mismo id; Outbox no se pierde. |
| Worker ACK, lease o salida tardíos | A06/A08: no segundo predict, CAS/fencing, resultado obsoleto no cambia estado. |
| Cambio de sesión/permiso post-confirmación | No cancelar aceptación; recuperación técnica. |

## Límites de certificación
G01/G04/G05: perfiles S2S/ACL, contrato EDH-94, versión/artefacto, rollback y commit ambiguo, carreras PG reales con retiro propietario/administrativo, reconciliador sin cliente y pruebas de identidad. I15 no reabre I10; discrepancias de dueño impiden habilitación. No transacción distribuida, no locks externos ficticios, no nuevos permisos. A14 contiene casos históricos y controles de precisión.

## Secuencia de preparación sin aceptación (SEC-01)
```mermaid
sequenceDiagram
 participant R as React
 participant I as Inferencias
 participant C as Catálogo
 R->>I: GET prepare(modelId) con JWT
 I->>C: Consultar opciones publicadas
 C-->>I: Versiones y recomendada elegible
 I-->>R: Opciones sin contratos ni versión elegida
 R->>I: GET prepare(modelId,versionId exactos)
 I->>C: Consultar snapshot vigente
 alt Publicada y compatible
 C-->>I: Contratos y manifiesto
 I-->>R: Preparación exacta sin reserva
 else No elegible o dependencia indispensable falla
 I-->>R: Error tipado, sin fallback
 end
```
La secuencia principal precedente cubre SEC-02/03/06/07/11/12; la reserva y confirmación no son efectos de preparación.

