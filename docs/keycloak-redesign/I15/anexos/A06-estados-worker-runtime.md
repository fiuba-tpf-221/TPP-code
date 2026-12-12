# A06 — Estados, worker y runtime aislado
**Propietario EDH-117**; EDH-115/113/114/116/118/122. I15-D45–62, D25–28. Candidato R3 (PR05, PR06, PR08); gates G05/G07/G08 abiertos. [A02](A02-inferences-internal.openapi.yaml), [A04](A04-persistencia-migraciones.md), [A07](A07-almacenamiento-privado.md), [I10 A05](../../I10/anexos/A05-manifiestos-compatibilidad.md).

## Máquina funcional (no confundir intención y lease)
| Origen | Destino | Dueño, condición |
|---|---|---|
| Sin ejecución | RECHAZADA | Backend autorizado procesó INPUT formalmente inválido; REJECTED_LOCAL + errores + input y eventos; sin reserva/confirmación/predict. |
| Sin ejecución | PENDIENTE | CONFIRMED durable + materialización atómica con outbox y snapshots. |
| PENDIENTE | EN_EJECUCION | CAS reclamo ganador, attemptId, fencing, worker autorizado/instancia, lease, deadline y timestamps. |
| EN_EJECUCION | EXITOSA | Attempt/fence vigente, output lógico válido, encode e integridad verificados, referencia final y transición en mismo commit. |
| EN_EJECUCION | FALLIDA | Error o timeout, o recuperación segura del supervisor después de impedir efectos del intento vencido. OUTPUT_PARTIAL privado si se pudo conservar. |

Terminales EXITOSA/FALLIDA/RECHAZADA inmutables, no cancelación ni retry ML. No transición desde PENDIENTE a FALLIDA por mera caída de broker/saturación; alertar tiempo de cola, recuperar comando. Cualquier transición adicional es fuera del contrato. Aceptación previa preservada aunque versión retirada. `REJECTED_LOCAL`, `PREPARED`, `CONFIRMED`, `MATERIALIZED`, `DENIED` pertenecen a intenciones; cuarentena operativa no es sexto estado.

```mermaid
stateDiagram-v2
 [*] --> RECHAZADA: input formal invalido
 [*] --> PENDIENTE: CONFIRMED + commit local
 PENDIENTE --> EN_EJECUCION: CAS claim unico
 EN_EJECUCION --> EXITOSA: output valido y durable
 EN_EJECUCION --> FALLIDA: fallo o recuperacion segura
 RECHAZADA --> [*]
 EXITOSA --> [*]
 FALLIDA --> [*]
```

## Reclamo, lease y fencing
EDH-116 entrega comando EXECUTION_REQUESTED con eventId, executionId; worker presenta perfil técnico autorizado e instancia. `POST /internal/v1/inferences/{id}/claim` sólo si frontera real certificada, o llamada local propietaria. Validar existencia, command eventId y pertenencia del caller/rol lógico; CAS `status=PENDIENTE` bajo transacción corta: set EN_EJECUCION, attemptId UUID nuevo, fence monotónico inicial >0, claimed_at/started_at, worker principal/instance, lease_expires_at y deadline. Evento de estado y auditoría en mismo commit (cursor primero A12). Claim winner recibe snapshot, autorización, acceso INPUT temporal, capacidad de staging OUTPUT y acceso temporal al artefacto ML (PR08/PR16). Inferencias obtiene la capacidad ML de Catálogo después del commit de claim, fuera de locks, y revalida lease/fence antes de entregar la concesión. Si falla la obtención o ya no está vigente, no devolver concesión ni iniciar predict; 503 técnico y recuperación supervisada sin segundo claim. Ningún perdedor recibe concesión de predict; 409 sin datos de runtime. Si se pierde respuesta del claim, **no** llamar predict con datos supuestos ni emitir segundo claim ganador; supervisor resuelve con lease. ACK sólo al confirmar claim o verificar de forma durable que duplicado no es reclamable; si dependencia/claim inciertos, no ACK hasta decisión segura, redelivery puede ser inocua. No escribir DB desde worker.

Heartbeat `POST .../heartbeat` request attemptId, fencing, workerInstanceId. Validar perfil técnico e instancia vinculada, ejecución EN_EJECUCION, attempt/fence iguales y `lease_expires_at > clock_timestamp()` y deadline vigente. Extender lease hasta min(configurable, deadline), no tocar requested_at/status_occurred_at ni emitir cambio de negocio. 204 sólo confirmado. Deadline no se prorroga indefinidamente. Payload y logs sin datos de entrada/resultado. Complete `POST .../complete` con misma tupla, status EXITOSA/FALLIDA, receipt de staging y código controlado. Validar antes de IO, comprobar artefacto privado fuera de locks A07, luego revalidar CAS bajo cursor/filas y tiempo DB al commit; ninguna operación tardía promueve referencia final de dominio. Output parcial sólo kind OUTPUT_PARTIAL, jamás EXITOSA; output inválido, encode, storage o timeout produce FALLIDA cuando attempt aún autorizado o supervisor recupera. Si respuesta se pierde, releer estado propietario, no repetir predict ni nuevo evento; 409 de complete duplicado no implica rollback anterior. Error técnico antes de aceptación no produce FALLIDA falsa.

Pérdida lease/deadline: invalidar capacidad lógica con CAS/fence de supervisor, revocar/aislar escritura efectiva hacia objetos finales, detener runtime o demostrar que ya no puede escribir/usar recursos. Si no se demuestra exclusión, persistir cuarentena (`quarantined_at`) y alerta, no dar otra concesión ni declarar resolución segura. Tras comprobar detención/aislamiento, supervisor finaliza FALLIDA bajo su fence actual, preservando intento original, errores seguros y eventos. El runtime nunca tiene credencial de UPDATE de ejecución ni escritura de objeto final; URL staging ligada a intento y clave única; un upload tardío no cambia fila terminal. No equiparar pérdida de lock SQL con fencing del proceso externo; probar kill, redelivery, heartbeat tardío, expiración, red, cleanup y aislamiento real.

```mermaid
sequenceDiagram
 participant B as RabbitMQ
 participant W as Worker supervisor
 participant I as Inference API
 participant P as PostgreSQL
 participant S as MinIO
 B->>W: EXECUTION_REQUESTED
 W->>I: claim(eventId, instance)
 I->>P: CAS + lease + fence + eventos
 alt Ganador durable
 P-->>I: Commit
 I->>I: Obtener capacidad ML del Catálogo fuera de locks; revalidar lease/fence
 alt Capacidad y lease vigentes
 I-->>W: attempt + capacidades acotadas
 W-->>B: ACK
 W->>W: load y predict una vez
 loop Mientras vigente
 W->>I: heartbeat(attempt,fence)
 I->>P: CAS renew (sin evento estado)
 I-->>W: 204
 end
 W->>S: staging output validado
 W->>I: complete(receipt,attempt,fence)
 I->>S: verificar/promover a objeto final
 I->>P: CAS terminal + referencia + eventos
 I-->>W: 204
 else Capacidad fallida o lease vencido
 I-->>W: 503 sin concesión
 Note over W: Sin predict; recuperación supervisada
 end
 else Duplicado no reclamable confirmado
 I-->>W: 409
 W-->>B: ACK sin load/predict
 else Claim incierto
 I-->>W: error/timeout
 Note over W: No predict; redelivery/reconciliacion segura
 end
```

## Runtime y validación
Contrato `load(model_artifact,runtime_config) → predict(input_data) → cleanup()`. INPUT decodificado y validado antes de CONFIRMED por EDH-96/101 con versión de validador y parser; worker verifica integridad y correspondencia del input autorizado, no lo registra como otro intento formal ni cambia semántica. Resuelve EXACTAMENTE manifestSchemaVersion, runtimeId/version, artifactFormat, artifactRef/SHA-256, adaptadores de INPUT/OUTPUT (id/version) y digest de imagen de allowlist propietario. Catálogo da acceso a artefacto para CONFIRMED incluso RETIRADA mediante Inferencias como propietario mediador (PR16); worker no recibe credenciales Catálogo ni invoca directamente su API; no concatenar artifactRef como storage key; descargar privadamente y verificar SHA antes de load. Rechazar formato/operadores/opset no admitidos, sin deserialización de código arbitrario ni instalación de paquetes. ONNX Runtime CPU es candidato no certificado; no fijar versión ni prometer soporte general. Restricción CPU/memoria/disco/tiempo, red deny-by-default salvo capacidades autorizadas de supervisor, usuario no privilegiado, filesystem limitado, sin Docker socket, host mounts sensibles ni credenciales generales. Sandbox no accede a Keycloak/PG/Rabbit directamente; supervisor maneja credenciales técnicas mínimas. Registrar digest, versiones reales, tiempos y códigos seguros.

Después de predict: validar OUTPUT lógico con EDH-96, encode mediante adaptador exacto, conservar output completo si válido o parcial/inválido si se pudo persistir; nunca coerción científica. TABULAR CSV, TEXT TXT, IMAGE compatible. Si output no cumple contrato o no se puede codificar/almacenar íntegro, no EXITOSA. Cleanup obligatorio incluso error; supervisor externo controla recursos, kill y recuperación. Fallo de cleanup se considera seguro sólo con prueba de aislamiento/liberación; en incertidumbre cuarentena, no segunda invocación. No llamar predict otra vez si se perdió resultado. Configurar y certificar independientemente preparación, cola, runtime, heartbeat, lease, almacenamiento y cleanup; no SLA ni valores arbitrarios. Reloj DB para lease/CAS, reloj monotónico para timeouts locales, no confiar en hora reportada por worker. G08 exige matriz real de runtimes/artefactos, formatos, esquemas/adaptadores, hash adulterado, CPU/mem/timeout, seguridad deserialización, input/output por modalidad, fences y cleanup.

## Secuencia de compatibilidad de manifiesto (P1–P3)
```mermaid
sequenceDiagram
 participant C as Catálogo propietario I10
 participant I as Inferencias
 participant W as Worker
 C->>C: Validar publicación y manifiesto completo, preservar inmutabilidad
 I->>C: Obtener autorización por requestId
 C-->>I: Snapshot canónico CONFIRMED
 opt Consumidor transitorio certificado
 I->>I: Comparar artifact legacy con executionManifest por equivalencia
 end
 alt Equivalencia y runtime permitidos
 I->>I: Materializar con snapshot inmutable
 W->>I: Claim y acceso mediado
 W->>W: Verificar hash y runtime exacto, predict una vez
 else Discrepancia o incompatibilidad
 I->>I: Bloquear ejecución incompatible, resolver estado según A05/A06
 end
```
Publicación sigue siendo responsabilidad de I10; este diagrama no introduce una API ni modifica Catálogo.

