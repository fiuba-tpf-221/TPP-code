# EDH-86 — Métricas declaradas por versión

**I10-R09-P0-I — CANDIDATO CONTRACTUAL CONTROLADO PARA REVISIÓN. No publicado en Jira ni GitHub; congelamiento FINAL y P1–P6 no autorizados.**

**Fuente funcional:** EDH-59 / US-14; diseño EDH-82; decisiones técnicas I10 aprobadas hasta R09-P0-H (393 acumuladas); 11 aprobaciones editoriales R09-B contabilizadas por separado. **Propietario:** EDH-86. **Tipo de entrega:** diseño documental de especificación para implementación, no certificación operativa.

## Conciliación normativa puntual I10-R09-P0-I (candidata, no publicada)

- **Errores:** el DTO propietario es `ErrorResponse` de I02; `traceId` W3C obligatorio/no nulo y `X-Trace-Id` obligatorio. La matriz de 13 operaciones P0-I identifica HTTP declarados, pero los códigos funcionales y su alcanzabilidad permanecen pendientes de aprobación y pruebas de consumidores. No agregar `code` por inferencia.
- **Métricas EDH-86:** 400 para transporte/estructura, 409 para estado/concurrencia, 422 para invariantes semánticas sobre solicitud estructuralmente válida, con reemplazo atómico y sin outbox de éxito ante error. La matriz exhaustiva de códigos funcionales y criterios finales por propietario sigue pendiente.
- **Contratos INPUT/OUTPUT:** A01 mantiene temporalmente `Contract` como esquema provisional no referenciado; retirada pendiente del inventario de SDK/consumidores y validación EDH-94/99. No crear segundo DTO ni rutas adicionales. El editor EDH-90 consulta los endpoints propietarios EDH-94, con `expectedRevision`, 409 `CONTRACT_MODIFIED` y no-op según su contrato.
- **Inferencias EDH-112:** `artifact → executionManifest` sigue siendo evolución incompatible. Expandir, migrar con adaptación certificada, verificar versiones mixtas/históricos y restringir solo tras autorización del propietario. No asumir que un `artifactRef` coincide con `storageKey`, ni inventar hashes, runtime o adaptadores. Conservar inferencias CONFIRMED anteriores al retiro.
- **Bloqueos:** validación OpenAPI 3.1 independiente, matriz de códigos revisada, contratos de consumidores, estrategia física de transición, equivalencia final de once descripciones y G01–G07 pendientes. 322 registros sin normalización, `QA-P09A-09` bloqueado. No autorizar P1–P6.

## Marco canónico del rediseño I10 (aprobado; prevalece sobre referencias históricas)

- **Flujo público:** React → Nginx `/api/v1` → backend FastAPI modular → módulo de Catálogo → PostgreSQL `appdb.model_catalog` de propiedad exclusiva. La interfaz lógica interna entre módulos no introduce un BFF autónomo, una Session API, ni un segundo servidor HTTP. No publicar `/internal/v1` en Nginx. Otras bases se consultan solo por contratos de propietarios y nunca por SQL cruzado.
- **Seguridad I02/I05:** `Authorization: Bearer` JWT de Keycloak validado por `tpp_security` (firma/JWKS, emisor, audiencia, cliente, vigencia y claims), con principal inmutable y `models.manage` más propiedad del modelo para operaciones propias. `models.moderate` y credenciales técnicas son ámbitos separados. `sub` es identidad opaca, no UUID. React utiliza `KeycloakAuthProvider` y `httpClient` de EDH-158; sin cookies de sesión propia, touch de sesión, `X-Internal-Context` ni tokens persistidos. Revalidar propiedad y estado bajo los locks cuando corresponda. Nombres y permisos son los congelados en I02/I09; no inventar nuevos.
- **API y observabilidad:** 13 operaciones de versiones del contrato público I10-R04; códigos y DTO `ErrorResponse` / `X-Trace-Id` W3C de I02, paginación `{items,pagination:{page,pageSize,totalItems,totalPages}}` donde proceda; ajeno e inexistente se tratan conforme a la convención de no revelación. Contratos INPUT/OUTPUT pertenecen a EDH-94/98/99 y no cuentan como operaciones nuevas del módulo de versiones. `traceId` y `X-Trace-Id` son obligatorios y no nulos conforme I02 y A01 corregido en P0; la equivalencia integral de códigos/errores y consumidores permanece pendiente. No crear un segundo esquema de error.
- **Transacciones:** protocolo EDH-71, `READ COMMITTED`, locks categorías (UUID asc.) → modelo → versiones (UUID asc.) → dependientes, revalidación bajo bloqueo; hasta tres intentos totales solo para errores SQL transitorios aprobados (40P01, 40001, 55P03), `409 RESOURCE_BUSY` ante agotamiento, sin reintentar conflictos funcionales/commits inciertos. Sin HTTP, MinIO ni RabbitMQ mientras se poseen locks PostgreSQL. Outbox y obligaciones por destino se escriben con la mutación en la transacción local, delivery asíncrono por EDH-93.
- **Estados:** BORRADOR → PUBLICADA → RETIRADA; nunca regresar, republicar RETIRADA ni alterar históricas. Eliminar solo BORRADOR jamás publicado; SemVer `MAJOR.MINOR.PATCH` manual, reservado para siempre después de publicar. La primera publicación histórica recomienda; publicaciones siguientes no recomiendan automáticamente. Una sola recomendada PUBLICADA o null. El retiro puede dejar cero PUBLICADAS; las inferencias CONFIRMED previas sobreviven conforme EDH-112.
- **Idempotencia:** `Idempotency-Key` UUIDv4 obligatoria para CREATE/CLONE; opcional para PUBLISH/RETIRE. Registro durable de Catálogo, retención inicial configurable 24 h, misma clave+huella recupera resultado; distinta huella da conflicto. No aplicar globalmente a PATCH, métricas o DELETE. Ninguna mutación incierta se reintenta ciegamente.
- **Certificación:** R08 mantiene 382 registros documentales brutos (60 históricos, de ellos 57 con campo `Prueba` y tres precisiones, más 322 adicionales pendientes de normalización individual). **G01–G07 siguen abiertos; ninguna prueba runtime/CI se considera ejecutada por aprobar esta descripción.**


### Conciliación puntual P0-D — validación de métricas

El OpenAPI A01 candidato incorpora **HTTP 422 para el PUT de reemplazo completo de métricas** conforme a la posibilidad de validación semántica prevista por EDH-86. HTTP 400 permanece para solicitud/estructura inválida, 409 para conflictos de estado o concurrencia; la asignación definitiva de códigos funcionales, `violations` y límites 400/422 sigue pendiente de revisión del propietario. Un error 422 no debe generar reemplazo parcial ni evento funcional de éxito. Esta precisión es **candidata no publicada**, no una certificación de implementación.

## Alcance de métricas declaradas

- Operación propietaria de versión BORRADOR: `PUT /api/v1/models/{modelId}/versions/{versionId}/metrics`, reemplazo atómico de todo el conjunto, con nombre libre tras trim, unicidad case-insensitive y valor numérico finito; sin lista predefinida. Guardar cero métricas en BORRADOR es válido; publicar requiere al menos una.
- No mezclar `model_version_metrics` (declaraciones) con métricas de uso, métricas de inferencia ni con la exportación técnica a Metrics API; esta última pertenece a interfaz técnica propia y exige identidad/audiencia/permiso `metrics:bootstrap` pendientes en `QA-P09A-09`.
- Purgar no-op y asegurar que error de cualquier fila no deje conjunto parcialmente actualizado. Outbox/eventos solo conforme a contrato propietario; sin duplicar eventos de dominio por actualización idéntica.
- Validar serialización numérica en frontend JavaScript para valores extremos, JSON no finito, `NaN`/`Infinity` o strings; conservar precisión del contrato de métricas sin inventar un DECIMAL(15,6) para métricas declarado por EDH-94.

## Especificación histórica recuperada y conciliada

Los apartados siguientes provienen de la especificación histórica F5-P09-A y fueron contrastados con las decisiones I10 aprobadas. Las rutas internas históricas o protocolos de sesión se mantienen solo cuando están identificados como antecedentes; las incompatibilidades no quedan subsanadas por la presencia de un prefacio. **Este documento es un candidato auditado, no un texto autorizado para publicación en Jira.**

## Objetivo

Implementar lectura y reemplazo transaccional del conjunto completo de métricas numéricas de una versión. Los nombres son libres; no existe catálogo de métricas precargadas.

## Endpoints y validación

* `GET /api/v1/models/{modelId}/versions/{versionId}/metrics`: consultar métricas de versiones de propiedad autorizada en cualquier estado, solo lectura.
* `PUT /api/v1/models/{modelId}/versions/{versionId}/metrics`: sustituir **atómicamente** todas las métricas del BORRADOR, sin operaciones incrementales parciales. Validar cada nombre obligatorio tras trim, unicidad case-insensitive dentro de la versión y valor numérico finito; rechazar NaN, infinitos, strings donde se exige número y duplicados como `MAE` / `mae`.

Un BORRADOR puede conservar cero métricas. Publicar exige al menos una: EDH-88 verifica esta condición en la misma transacción de publicación. El nombre y el valor se mantienen inmutables cuando la versión ya está PUBLICADA o RETIRADA. No guardar categorías ni contratos en esta tabla.

## Consistencia, errores y auditoría

Verificar propiedad y permiso; adquirir locks del protocolo EDH-71 en orden y revalidar estado BORRADOR. Si hay un elemento inválido, no persistir ninguna parte del reemplazo. No-op si el conjunto final equivale al actual, sin evento funcional. Cambios efectivos más outbox se confirman juntos; responder 400/401/403/404/409/422/500/503 según A01 candidato e I02, distinguiendo 400 para solicitudes JSON/DTO estructuralmente inválidas y 422 para métricas cuya estructura es válida pero incumple invariantes semánticas de EDH-86 (por ejemplo, nombre vacío tras trim o nombres duplicados sin distinguir mayúsculas). Ninguna validación fallida produce reemplazo parcial ni evento de éxito. Los códigos funcionales exactos y su matriz completa por operación siguen pendientes de conciliación propietaria; esta regla candidata no certifica consumidores.

## Dependencias

EDH-83 crea tabla e índices; EDH-85 habilita BORRADOR y modelo administrable. EDH-86 debe estar integrado antes de dar por completa la publicación EDH-88.

## Criterios de aceptación y pruebas

1. GET devuelve métricas declaradas también en versiones históricas, sin permitir su edición.
2. PUT válido reemplaza todo el conjunto de forma atómica y audita modificación efectiva una sola vez.
3. Nombres duplicados por casing/espacios, valores no finitos o inválidos producen rechazo y rollback total.
4. Un BORRADOR admite conjunto vacío; EDH-88 impide publicación sin al menos una métrica.
5. Versión PUBLICADA/RETIRADA rechaza escritura.
6. Prueba concurrente PUT/publicación y prueba PostgreSQL con UNIQUE garantizan consistencia.

## Entregables y definición de terminado

Código de la capacidad delimitada, migraciones si aplica, pruebas unitarias/integradas automatizadas, evidencia de CI y documentación de configuración y uso interno. Los OpenAPI de EDH-82 y la matriz de trazabilidad deben permanecer coherentes con la implementación; cualquier incompatibilidad se eleva para revisar el contrato canónico y no se resuelve creando otro endpoint o propiedad duplicada. La tarea se considera finalizada únicamente cuando todos sus criterios son verificables y las pruebas asociadas están ejecutadas.

## Salvedades y condiciones no certificadas (obligatorias para R09)

1. Mantener las incompatibilidades de R01–R08, en particular R06-A/B/C/D-INC-01–10, R07-A/B/C/D-INC-01–10 y R08-A/B/C/D-INC-01–10; conservar además las salvedades I09 de equivalencia EDH-36, EDH-11 y EDH-154. No afirmar que el cierre documental resolvió pruebas o arquitectura física.
2. G01–G07 ABIERTOS. No se ejecutaron migraciones definitivas, integración real Keycloak/PostgreSQL/MinIO/RabbitMQ ni runtime certificado en el presente diseño editorial.
3. `QA-P09A-09` continúa `BLOQUEADO_CLIENTE_AUDIENCIA`; la exportación de métricas y su autorización técnica no pueden derivarse de un usuario con `models.manage`.
4. Las referencias históricas de la fuente F5-P09-A a un BFF autónomo, sesión propia y endpoints internos siguen siendo **solo antecedentes**. Este borrador de descripción aplica decisiones I10 aprobadas; las diferencias deben conciliarse contra los anexos normativos antes de publicar.
5. No modificar tarjetas Jira ni GitHub, ni crear links `Blocks`. En una etapa posterior proponer únicamente nuevos `Relates` cuando estén justificados y aprobados.

## Entregables y verificación de implementación

- Documentación de contrato público y propietario, persistencia/migraciones candidatas, pruebas unitarias, de contrato e integradas según responsabilidades de esta tarjeta y matriz EDH-91.
- Probar en PostgreSQL y servicios reales cuando aplique, registrar evidencia CI, efectos durables, errores, recuperación y autorización; nunca marcar terminada la implementación por esta aprobación documental.
- Toda incompatibilidad de contrato o dato detectada se eleva al propietario antes de implementar; prohibido crear endpoints, tablas, permisos o defaults que no estén aprobados.


## Auditoría editorial I10-R09-D — correspondencia y salvedades

**Anexos I10 candidatos relacionados:** A01, A07. **Complementos referenciados:** CT-04, CT-06. Son referencias editoriales, no adjuntos ya publicados.

**Principal salvedad de EDH-86:** Métricas declaradas distintas de exportación técnica; QA-P09A-09 continúa bloqueada.

**Validaciones que impiden certificar implementación:** G01–G07 siguen abiertos; los 382 registros de control son brutos y 322 requieren normalización individual; QA-P09A-09 permanece BLOQUEADO_CLIENTE_AUDIENCIA. Las tablas y migraciones históricas no se consideran ejecutables por aprobación documental.

**Regla de liberación:** no actualizar Jira/GitHub ni distribuir adjuntos como normativos hasta autorizar el lote y comprobar referencias, consumidores de A01, contratos propietarios, y bloqueos aplicables; los hallazgos CR-01–CR-14 de R09-C y R09-D continúan trazados en el registro de auditoría. Los vínculos nuevos a proponer serán `Relates`, nunca `Blocks` por defecto.
