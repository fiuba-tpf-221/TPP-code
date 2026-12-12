# EDH-88 — Publicación y recomendación de versiones

**I10-R09-P0-I — CANDIDATO CONTRACTUAL CONTROLADO PARA REVISIÓN. No publicado en Jira ni GitHub; congelamiento FINAL y P1–P6 no autorizados.**

**Fuente funcional:** EDH-59 / US-14; diseño EDH-82; decisiones técnicas I10 aprobadas hasta R09-P0-H (393 acumuladas); 11 aprobaciones editoriales R09-B contabilizadas por separado. **Propietario:** EDH-88. **Tipo de entrega:** diseño documental de especificación para implementación, no certificación operativa.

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

## Publicación, manifiesto y recomendación consolidados

- POST de publicar requiere `{confirm:true}`, BORRADOR elegible, metadatos completos, al menos una métrica, INPUT/OUTPUT completos y validados por EDH-94/96/100, artefacto AVAILABLE con SHA-256 real, manifiesto completo coincidente y registro versionado de runtime/adaptadores/formatos admitidos. Sin ejecutar inferencia bajo locks.
- ONNX Runtime CPU sigue como baseline candidato, sin matriz de versiones/formato/opset certificada. El manifiesto publicado es inmutable; vincular su combinación con imagen runtime por digest sin inventar columnas. `artifact_ref` requiere reconciliación física. El campo legacy `artifact` frente a `executionManifest` constituye cambio incompatible EDH-112.
- Primera publicación histórica del modelo recomienda automáticamente una única vez, en commit con `first_published_at` y recomendación. Las siguientes publicaciones jamás hacen autorecomendación, ni siquiera cuando recomendada es null. Recomendación propia: solo otra versión PUBLICADA del mismo modelo; ya seleccionada produce no-op.
- Bajo EDH-71 serializar publicación frente a inactivación de categoría, retiro de modelo/versión, cambio de recomendada, upload y primera publicación concurrente. Sin retorno exitoso ni evento ante rollback; outbox en commit local. Publicación/Retiro admiten clave idempotente opcional.

## Especificación histórica recuperada y conciliada

Los apartados siguientes provienen de la especificación histórica F5-P09-A y fueron contrastados con las decisiones I10 aprobadas. Las rutas internas históricas o protocolos de sesión se mantienen solo cuando están identificados como antecedentes; las incompatibilidades no quedan subsanadas por la presencia de un prefacio. **Este documento es un candidato auditado, no un texto autorizado para publicación en Jira.**

## Objetivo

Implementar la transición BORRADOR → PUBLICADA y el cambio atómico de versión recomendada, asegurando metadatos completos, métricas, contratos, artefactos, propiedad y categoría activa. No implementar tablas ni validador de contratos de EDH-94.

## Endpoints y reglas

* `POST /api/v1/models/{modelId}/versions/{versionId}/publish`: admitir `Idempotency-Key` cuando se envíe, registrar resultado durable según componente EDH-83 y efectuar una única publicación funcional.
* `PUT /api/v1/models/{modelId}/recommended-version`: seleccionar exclusivamente una versión PUBLICADA perteneciente al mismo modelo, con propiedad y permiso, cambio atómico y sin evento si ya estaba seleccionada.

Antes de publicar, dentro de transacción, verificar modelo no RETIRADO; versión BORRADOR; categoría activa; algoritmo/familia, framework, fecha de entrenamiento, descripción del dataset, uso esperado y limitaciones; al menos una métrica; INPUT y OUTPUT completos y consistentes mediante `validateDefinitionForPublish` (biblioteca EDH-96 integrada por EDH-100); artefacto de esa versión con estado AVAILABLE. Pre/postprocesamiento son opcionales. Un BORRADOR puede ser incompleto, pero no se publica parcialmente.

Si es la **primera publicación histórica**: cambiar modelo a PUBLICADO, fijar `first_published_at` una sola vez y asignar la primera recomendada en la misma transacción. Publicaciones posteriores no asignan recomendada automáticamente, aunque actualmente sea null. Marcar versión PUBLICADA, fecha y artefacto `ever_published`, persistir outbox y resultado idempotente en el mismo commit. Nunca reutilizar SemVer publicado.

## Concurrencia e integraciones

Usar bloqueos EDH-71: categorías ordenadas → modelo → versión → dependencias; revalidar al tomar locks, máximo 3 intentos totales por error SQL transitorio, sin reintentar 4xx. Publicación/cambio de categoría/inactivación, publicación/retiro del modelo, publicación/edición y dos primeras publicaciones simultáneas deben serializar correctamente. Ninguna llamada externa bajo locks. EDH-100 integra el validador y lectura transaccional de contratos; EDH-93 publica outbox posteriormente. Si la publicación modifica elegibilidad pública, el registro ordenado para Metrics API y sus obligaciones de publicación independientes se persisten en el mismo commit según EDH-82 y su protocolo de backfill; el confirm de RabbitMQ no determina el cursor de cambios. Evitar bloquear circularmente EDH-88↔EDH-100: coordinar interfaz estable y pruebas conjuntas.

## Dependencias

EDH-83 (persistencia/idempotencia), EDH-86 (métricas), EDH-87 (artefactos), EDH-71, EDH-75, EDH-97 (API canónica contratos), EDH-96/100 (validador e integración). EDH-88 habilita retiro EDH-92 y pruebas E2E EDH-91.

## Criterios de aceptación y pruebas

1. Publicación con todos los datos válidos confirma de modo atómico versión, primera recomendación cuando aplica, protección de artefacto, auditoría y outbox.
2. Cualquier requisito faltante o categoría inactiva deja versión BORRADOR sin evento de publicación.
3. La segunda publicación no modifica recomendada y tampoco restaura automáticamente null.
4. Cambio manual solo acepta versión PUBLICADA del mismo modelo; repetición sin cambio no audita.
5. Carreras publicación/inactivación, publicación/retiro y dos primeras publicaciones garantizan invariantes con PostgreSQL real.
6. Solicitud repetida con la misma clave y payload no duplica efectos; error recuperable respeta máximo de reintentos.

## Entregables y definición de terminado

Código de la capacidad delimitada, migraciones si aplica, pruebas unitarias/integradas automatizadas, evidencia de CI y documentación de configuración y uso interno. Los OpenAPI de EDH-82 y la matriz de trazabilidad deben permanecer coherentes con la implementación; cualquier incompatibilidad se eleva para revisar el contrato canónico y no se resuelve creando otro endpoint o propiedad duplicada. La tarea se considera finalizada únicamente cuando todos sus criterios son verificables y las pruebas asociadas están ejecutadas.

## Validación obligatoria de manifiesto al publicar

Antes del commit de publicación, validar que el artefacto disponible cuenta con SHA-256 comprobable y un manifiesto de ejecución completo asociado a la versión y respaldado por el registro de compatibilidad. Comprobar formato, runtime y versión exactos, identificadores/versiones de adaptadores y compatibilidad con ambos contratos INPUT/OUTPUT completos de EDH-94. Una combinación no admitida se rechaza transaccionalmente sin publicar ni emitir evento exitoso. No ejecutar ML ni transferir archivos mientras se mantienen locks SQL. Publicada la versión, tanto contratos como manifiesto quedan inmutables y accesibles para inferencias aceptadas antes de retiro. ONNX Runtime CPU es baseline candidato sujeto a certificación; no inventar versiones/opsets compatibles.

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

**Anexos I10 candidatos relacionados:** A01, A03, A05, A06. **Complementos referenciados:** CT-03, CT-04. Son referencias editoriales, no adjuntos ya publicados.

**Principal salvedad de EDH-88:** Manifiesto y allowlist runtime aún no certificados; primera publicación/recomendación y snapshot CONFIRMED.

**Validaciones que impiden certificar implementación:** G01–G07 siguen abiertos; los 382 registros de control son brutos y 322 requieren normalización individual; QA-P09A-09 permanece BLOQUEADO_CLIENTE_AUDIENCIA. Las tablas y migraciones históricas no se consideran ejecutables por aprobación documental.

**Regla de liberación:** no actualizar Jira/GitHub ni distribuir adjuntos como normativos hasta autorizar el lote y comprobar referencias, consumidores de A01, contratos propietarios, y bloqueos aplicables; los hallazgos CR-01–CR-14 de R09-C y R09-D continúan trazados en el registro de auditoría. Los vínculos nuevos a proponer serán `Relates`, nunca `Blocks` por defecto.
