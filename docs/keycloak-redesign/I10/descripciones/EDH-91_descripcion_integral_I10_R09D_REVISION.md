# EDH-91 — Pruebas, aceptación y certificación

**I10-R09-P0-I — CANDIDATO CONTRACTUAL CONTROLADO PARA REVISIÓN. No publicado en Jira ni GitHub; congelamiento FINAL y P1–P6 no autorizados.**

**Fuente funcional:** EDH-59 / US-14; diseño EDH-82; decisiones técnicas I10 aprobadas hasta R09-P0-H (393 acumuladas); 11 aprobaciones editoriales R09-B contabilizadas por separado. **Propietario:** EDH-91. **Tipo de entrega:** diseño documental de especificación para implementación, no certificación operativa.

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

## Programa de certificación R08 y estado real

- Mantener los 28 CA de EDH-59, 10 áreas históricas EDH-91 más T11 UX y T12 compatibilidad, y gates G01–G07 (todos PENDIENTES). Registro de evidencias con commit, entorno, migraciones, fixtures, estímulo, aserciones, estados SQL/S3/Outbox, resultado CI, fecha y revisor.
- Inventario bruto 382 registros: 60 filas históricas con 57 campo `Prueba` y 3 precisiones sin caso, más 322 registros I10 aún pendientes de normalización individual. **No presentar 382 como pruebas únicas ni ejecutadas.** Casos canónicos definitivos aún desconocidos.
- Ejecutar plan P00–P13 aprobado en R08-D. P00/P01 normalización y dedup; P02–P05 seguridad, persistencia, concurrencia, idempotencia; P06–P09 artefactos, limpieza, contratos y runtime; P10–P12 inferencias, Outbox y React E2E; P13 evaluación de gates. CR-01–CR-20 son índice transversal, no 20 casos adicionales.
- Certificar G01 Keycloak/propiedad; G02 PostgreSQL/migraciones; G03 carreras EDH-71; G04 idempotencia; G05 MinIO/artefactos/contratos/runtime; G06 RabbitMQ/Outbox; G07 integración E2E/accesibilidad. Mock y documento no sustituyen evidencia real. QA-P09A-09 `BLOQUEADO_CLIENTE_AUDIENCIA` permanece.
- Las matrices XLSX locales R08-B/C/D son borradores editoriales; no afirmar que ya están publicadas ni que las pruebas CI corrieron.

## Especificación histórica recuperada y conciliada

Los apartados siguientes provienen de la especificación histórica F5-P09-A y fueron contrastados con las decisiones I10 aprobadas. Las rutas internas históricas o protocolos de sesión se mantienen solo cuando están identificados como antecedentes; las incompatibilidades no quedan subsanadas por la presencia de un prefacio. **Este documento es un candidato auditado, no un texto autorizado para publicación en Jira.**

## Objetivo

Construir una batería de pruebas repetible y con evidencia CI que demuestre el comportamiento de EDH-59 implementado por EDH-83 a EDH-92 y las integraciones con categorías/modelos, contratos, inferencias, moderación, seguridad y auditoría. No usar referencias históricas a números de decisiones como único criterio de cobertura.

## Matriz obligatoria de pruebas

1. **Persistencia y migraciones:** base limpia/evolutiva, CHECK y FK compuesta de versión/artefacto, orden numérico de SemVer, protección histórica, idempotencia durable y ausencia de triggers.
2. **Borradores y métricas:** alta/edit con propiedad y permisos, SemVer inmutable, unicidad concurrente, métricas vacías admitidas en BORRADOR, nombres case-insensitive, reemplazo atómico y no-op.
3. **Publicación y recomendación:** precondiciones completas, primera publicación histórica, posteriores sin autoselección, cambios manuales y recomendada null cuando corresponda, idempotencia y auditoría efectiva.
4. **Clonado y eliminación:** orígenes elegibles, copia de metadatos/métricas/contratos con rollback, exclusión de artefacto e historia, borrado de BORRADOR, FK circulares y limpieza segura.
5. **Artefactos:** upload 500 MB configurable, SHA-256, PENDING/AVAILABLE/FAILED, S3 exitoso con SQL fallido, fallas de transferencia, reemplazo, reconciliación e `ever_published`.
6. **Contratos INPUT/OUTPUT:** uso de biblioteca EDH-96 y APIs EDH-97; guardar parcial no contradictorio, exigir completitud en publicar, copia/eliminación vía EDH-100 sin duplicaciones.
7. **Autorización y errores:** EDH-25/38; Keycloak real en integración, JWT ausente/inválido/expirado, issuer/audiencia/cliente incorrectos, permisos, propiedad y subject opaco no UUID, Principal local vs JWT HTTP original validado, acceso público vs interfaz local interna, status 400/401/403/404/409/500/503, sin fuga de secretos, `traceId` W3C y renovación no disruptiva. Validar 401 vs 503 ante fallas JWKS; comprobar paginación anidada y sortDirection ASC/DESC. Un token de usuario, incluso administrador, no autoriza exportación técnica `metrics:bootstrap`.
8. **Concurrencia real:** publicar/inactivar categoría, editar/publicar, publicar/retirar modelo, recomendación/retiro, doble primera publicación, DELETE/upload y clonado/retiro; orden EDH-71, máximo tres intentos SQL y no llamadas externas bajo locks.
9. **Outbox y reintentos:** atomicidad evento+dominio; publisher EDH-93 con RabbitMQ Publisher Confirm y mandatory return, obligaciones independientes por destino audit/ML, duplicados al menos una vez e idempotencia del consumidor EDH-36; retry HTTP no duplica evento funcional. Probar confirm parcial entre destinos, rollback, journal y secuencia de commit, recuperación de snapshots según EDH-144.
10. **Inferencias y moderación:** aceptar inferencia antes/después de retiro siguiendo reserva/confirmación de EDH-112, acceso a artefacto histórico, retiro administrativo EDH-67/151/154 sin reemplazo, retiro propietario con reemplazo obligatorio cuando corresponde.

## Entorno y evidencias

Ejecutar tests de restricciones y carreras con PostgreSQL real y conexiones independientes, integración de artefactos con S3 compatible, outbox con RabbitMQ real y autenticación con Keycloak real. Mocks pueden complementar unit tests, pero no sustituir evidencia de las invariantes anteriores. Usar fixtures repetibles, inyección de fallas, aislamiento de pruebas, aserciones sobre registros y eventos, y publicar en CI reporte de escenarios y resultados.

## Dependencias

Debe integrar implementaciones EDH-83 a EDH-90 y EDH-92; EDH-93 para publisher; EDH-94/96/97/100/101 para contratos, EDH-71 para locks, EDH-112 para aceptación de inferencias y EDH-151/154 para moderación. La escritura de pruebas puede empezar en paralelo, pero no cerrar E2E hasta tener capacidades completas.

## Criterios de aceptación y pruebas

1. Cada regla y caso borde de EDH-82 está mapeado a un test ejecutable con resultado y evidencia de CI.
2. Todas las carreras críticas se reproducen con dos o más transacciones PostgreSQL reales y resultados invariantes.
3. Fallas antes/después de commits y de transferencias no dejan operaciones parciales; reintentos no duplican negocio ni auditoría.
4. Se prueban autorización y acceso a artefactos de inferencias aceptadas previamente al retiro, continuidad ante expiración/logout/baja/cambio de permisos y rechazo de nuevas aceptaciones sin autorización vigente o tras retiro.
5. El suite automatizado no depende de un orden accidental entre casos y reporta fallos de forma accionable.
6. Se adjuntan resultados, versiones de dependencias y pasos para reproducir CI localmente.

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

**Anexos I10 candidatos relacionados:** A07, A10. **Complementos referenciados:** CT-08, CT-09. Son referencias editoriales, no adjuntos ya publicados.

**Principal salvedad de EDH-91:** 382 registros brutos; 322 sin normalizar, gates G01–G07 abiertos; QA-P09A-09 bloqueado.

**Validaciones que impiden certificar implementación:** G01–G07 siguen abiertos; los 382 registros de control son brutos y 322 requieren normalización individual; QA-P09A-09 permanece BLOQUEADO_CLIENTE_AUDIENCIA. Las tablas y migraciones históricas no se consideran ejecutables por aprobación documental.

**Regla de liberación:** no actualizar Jira/GitHub ni distribuir adjuntos como normativos hasta autorizar el lote y comprobar referencias, consumidores de A01, contratos propietarios, y bloqueos aplicables; los hallazgos CR-01–CR-14 de R09-C y R09-D continúan trazados en el registro de auditoría. Los vínculos nuevos a proponer serán `Relates`, nunca `Blocks` por defecto.
