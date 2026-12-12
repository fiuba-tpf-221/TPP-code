# EDH-83 — Persistencia PostgreSQL, idempotencia y manifiestos

**I10-R09-P0-I — CANDIDATO CONTRACTUAL CONTROLADO PARA REVISIÓN. No publicado en Jira ni GitHub; congelamiento FINAL y P1–P6 no autorizados.**

**Fuente funcional:** EDH-59 / US-14; diseño EDH-82; decisiones técnicas I10 aprobadas hasta R09-P0-H (393 acumuladas); 11 aprobaciones editoriales R09-B contabilizadas por separado. **Propietario:** EDH-83. **Tipo de entrega:** diseño documental de especificación para implementación, no certificación operativa.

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

## Persistencia física y garantías de I10

- Mantener `model_versions`, `model_version_metrics`, `model_version_artifacts`, referencias compuestas propias del modelo, registro de idempotencia y outbox con grants mínimos en `appdb.model_catalog`; `tpp_migrator` para DDL, sin triggers ni FKs cruzadas entre esquemas propietarios.
- Artefactos con `storage_status=PENDING|AVAILABLE|FAILED`, `ever_published` irreversible, `storage_key` única y SHA-256 hexadecimal minúsculo canónico propuesto; la migración de manifiestos histórica admite también hex mayúscula: inventariar/backfill sin modificar hashes a ciegas. FK compuesta versión/artefacto evita asociaciones entre versiones. El significado exacto de `artifact_ref` sigue abierto: no crear FK no conciliada.
- El catálogo de combinaciones runtime-version/adaptadores/formatos e imagen por digest requiere un mecanismo versionado reproducible; no inventar columnas antes de reconciliación con EDH-88/112.
- La eliminación de BORRADOR debe conservar la obligación durable de limpieza antes de perder referencias; el DDL histórico no implementa tombstone/claim/exclusión. **DELETE MinIO automático deshabilitado** hasta diseñar y probar garantía de no nuevas referencias concurrentes y recuperación. Sin locks SQL durante S3.
- Migraciones sobre limpio y existente; backup, inventario, grants, rollback, manifiestos publicados sin valores ficticios, métricas-export V001/V002 solo con protocolo de cursor y pruebas; no ejecutar scripts heredados automáticamente.

## Especificación histórica recuperada y conciliada

Los apartados siguientes provienen de la especificación histórica F5-P09-A y fueron contrastados con las decisiones I10 aprobadas. Las rutas internas históricas o protocolos de sesión se mantienen solo cuando están identificados como antecedentes; las incompatibilidades no quedan subsanadas por la presencia de un prefacio. **Este documento es un candidato auditado, no un texto autorizado para publicación en Jira.**

## Objetivo

Implementar la estructura de datos PostgreSQL de las versiones del Catálogo mediante migraciones versionadas, reproducibles y ejecutables sobre una base limpia y una base preexistente. No desarrollar endpoints ni lógica de contratos INPUT/OUTPUT.

## Objetos, restricciones y procedimientos

1. `model_versions`: UUID, `model_id` referencial, SemVer textual y columnas numéricas major/minor/patch, estado BORRADOR/PUBLICADA/RETIRADA, metadatos, fechas, actor y referencia opcional de artefacto. CHECK de consistencia de SemVer con partes numéricas; UNIQUE `(model_id, semver)` e índices de consulta. El SemVer publicado nunca se libera salvo eliminación lícita del borrador que nunca se publicó.
2. `model_version_metrics`: nombres con trim y unicidad case-insensitive por versión, valor numérico finito, referencias e índices. No exigir métrica al crear BORRADOR; su existencia se valida en publicación.
3. `model_version_artifacts`: UUID, referencia a versión, clave opaca de S3, nombre, MIME, bytes, SHA-256, `PENDING/AVAILABLE/FAILED`, `ever_published` irreversible y fechas. FK compuesta entre `(model_versions.id, artifact_id)` y `(model_version_artifacts.version_id,id)` con UNIQUE de soporte; nunca permitir asociar artefactos de otra versión. Tamaño inicial 500 MB **configurable por aplicación**, no CHECK rígido de 500 MB.
4. Integrar las columnas de `models` ya definidas en EDH-75: `recommended_version_id` referencia una versión del propio modelo mediante FK compuesta; `first_published_at` conserva la primera publicación histórica. No recrear columnas ni redefinir propiedad de modelos. PostgreSQL protege referencias, y la API verifica que una recomendada se encuentre PUBLICADA.
5. `model_catalog_idempotency`: clave durable única por actor+operación+ámbito, hash canónico de solicitud, resultado y estado, marcas de tiempo y vencimiento; retención inicial configurable de 24 horas. El cierre COMPLETED participa del mismo commit que operación funcional y outbox. `actor_id`, `created_by` y `updated_by` conservan el subject opaco (`TEXT COLLATE "C"`); no convertir a UUID ni modificar los UUID de entidades, referencias o eventos. La identidad semántica incluye el issuer configurado; no reasignar propietarios históricos por coincidencia de correo ni cambiar el namespace sin plan de transición. Antes de adaptar datos preexistentes, inventariar referencias y aplicar la política de transición de identidades aprobada. El registro de idempotencia de Catálogo permanece independiente de las operaciones administrativas. No confundir con `traceId` ni con `requestId` de inferencias. No confirmar estados IN_PROGRESS separados de la mutación: ante rollback se libera la reserva; si el resultado es incierto, consultar el registro durable y comparar el hash antes de repetir. Probar concurrencia y ausencia de mutaciones parciales.
6. Documentar el orden SQL para eliminar un BORRADOR con referencia circular artefacto↔versión: liberar la referencia seleccionada, eliminar dependencias autorizadas y finalmente versión, sin eliminar el objeto remoto dentro de la transacción. Las restricciones impiden borrar PUBLICADA/RETIRADA y conservar integridad histórica.

## Límites y dependencias

EDH-74 debe aportar categorías; EDH-75 debe aportar modelos. Después de EDH-83, EDH-95 crea `model_version_contracts` y sus migraciones, exclusivamente bajo el diseño EDH-94. No crear tablas de contratos en esta tarea. EDH-83 habilita EDH-84, EDH-85, EDH-86, EDH-87 y EDH-95. El componente de idempotencia operativo es utilizado por EDH-85, EDH-88, EDH-89 y EDH-92, con una sola implementación.

## Criterios de aceptación y pruebas

1. Migración inicial y evolutiva exitosas sobre PostgreSQL real; ejecución repetida y rollback documentados según herramienta seleccionada.
2. UNIQUE resiste dos transacciones concurrentes que intentan insertar el mismo SemVer en un modelo.
3. CHECK rechaza incoherencias texto/partes numéricas, estados inválidos y metadatos incompatibles con PUBLICADA/RETIRADA según DDL de referencia.
4. FK impide asociar un artefacto de versión ajena; se prueba inserción, actualización y eliminación de borrador con referencias circulares.
5. Una recomendada no puede referenciar versión de otro modelo; la validación adicional de estado PUBLICADA queda como responsabilidad transaccional de la API.
6. Idempotencia impide duplicar claves del mismo ámbito, mantiene resultado confirmable con commit funcional, rechaza reuse con hash diferente y permite limpieza segura de claves vencidas.
7. Ningún trigger ni acceso directo desde otras APIs; pruebas reproducibles en CI.

## Entregables y definición de terminado

Código de la capacidad delimitada, migraciones si aplica, pruebas unitarias/integradas automatizadas, evidencia de CI y documentación de configuración y uso interno. Los OpenAPI de EDH-82 y la matriz de trazabilidad deben permanecer coherentes con la implementación; cualquier incompatibilidad se eleva para revisar el contrato canónico y no se resuelve creando otro endpoint o propiedad duplicada. La tarea se considera finalizada únicamente cuando todos sus criterios son verificables y las pruebas asociadas están ejecutadas.

## Implementación de manifiestos de ejecución

Agregar mediante migraciones versionadas la tabla `model_version_execution_manifests` de propiedad exclusiva de Catálogo según EDH-82 y `edh59-execution-manifests-migracion-referencia.sql`. Verificar FK `version_id` contra `model_versions(id)`, unicidad por versión, integridad de referencias al artefacto y versiones exactas de runtime y adaptadores. Permitir edición en BORRADOR y preservar inmutabilidad de PUBLICADA/RETIRADA mediante operaciones transaccionales propietarias, sin triggers. Evolucionar bases preexistentes sin generar valores ficticios para versiones históricas; inventariar faltantes, backfill sólo con evidencia y un plan de recuperación. Coordinar reglas de publicación con EDH-88 sin implementar duplicadamente sus endpoints. Ejecutar pruebas de instalación limpia, migración incremental, rollback operativo y concurrencia en PostgreSQL real.

## Integración de exportación de métricas

Conservar `V001_metrics_export_base.sql`, `V002_metrics_export_integrity.sql`, `PROTOCOLO_Y_BACKFILL.md` y `PRUEBAS_MIGRACION.sql` de EDH-82 como referencia de migraciones y recuperación. Aplicar migraciones versionadas sin reutilizar las del dominio Inferencias de igual nombre. El protocolo adquiere locks de dominio EDH-71 primero y cursor global al final de ese conjunto de locks; no adquirir nuevos locks de dominio después del cursor. Registro de cambios, posición, obligaciones de publicación y estado de negocio se confirman en una transacción local. La exportación HTTP de snapshots exige identidad técnica específica y `metrics:bootstrap`; no admitir usuarios funcionales ni `tpp-admin`. Configuración de cliente/audiencia y titularidad operativa del endpoint deben cerrarse con EDH-144/EDH-93 antes de habilitarlo. No implementar el consumidor de métricas en EDH-83.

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

**Anexos I10 candidatos relacionados:** A02, A04, A09. **Complementos referenciados:** CT-03, CT-07. Son referencias editoriales, no adjuntos ya publicados.

**Principal salvedad de EDH-83:** DDL/migraciones candidatas, identidad de artifact_ref, integridad SHA-256 y retención durable/cleanup sin estructura física aprobada.

**Validaciones que impiden certificar implementación:** G01–G07 siguen abiertos; los 382 registros de control son brutos y 322 requieren normalización individual; QA-P09A-09 permanece BLOQUEADO_CLIENTE_AUDIENCIA. Las tablas y migraciones históricas no se consideran ejecutables por aprobación documental.

**Regla de liberación:** no actualizar Jira/GitHub ni distribuir adjuntos como normativos hasta autorizar el lote y comprobar referencias, consumidores de A01, contratos propietarios, y bloqueos aplicables; los hallazgos CR-01–CR-14 de R09-C y R09-D continúan trazados en el registro de auditoría. Los vínculos nuevos a proponer serán `Relates`, nunca `Blocks` por defecto.
