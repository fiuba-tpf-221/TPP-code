# EDH-92 — Retiro irreversible y moderación compartida

**I10-R09-P0-I — CANDIDATO CONTRACTUAL CONTROLADO PARA REVISIÓN. No publicado en Jira ni GitHub; congelamiento FINAL y P1–P6 no autorizados.**

**Fuente funcional:** EDH-59 / US-14; diseño EDH-82; decisiones técnicas I10 aprobadas hasta R09-P0-H (393 acumuladas); 11 aprobaciones editoriales R09-B contabilizadas por separado. **Propietario:** EDH-92. **Tipo de entrega:** diseño documental de especificación para implementación, no certificación operativa.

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

## Retiro de versiones y aceptación durable

- Retirar exclusivamente PUBLICADA, transición irreversible PUBLICADA→RETIRADA con confirmación. Owner requiere `models.manage` y propiedad; moderación administrativa requiere `models.moderate` y motivo conforme EDH-151/154, sin heredar permisos de gestión propia ni duplicar endpoint administrativo.
- Si se retira recomendada y quedan otras PUBLICADAS, reemplazo obligatorio por versión PUBLICADA del mismo modelo y distinta de la retirada. Si era la única PUBLICADA, recomendada null. Moderación puede dejarla null. No mover modelo a BORRADOR por ausencia de PUBLICADAS; no autorecomendar en publicación posterior.
- EDH-112: `RESERVATION` no constituye aceptación; `CONFIRMED` durable en Catálogo es el punto de precedencia frente al retiro. CONFIRMED anterior puede materializarse/ejecutarse tras retiro con snapshot de contratos, manifiesto, artefacto y SHA preservados; confirmación posterior se rechaza. Ambigüedad de confirmación se resuelve por requestId (503 RESOLVING), sin transacción distribuida.
- Locks EDH-71 en categoría/modelo/versión y dependencias, revalidación bajo locks; outbox según EDH-93; no tocar artefactos ni contratos protegidos, y no crear Block nuevo al relacionar EDH-154.

## Especificación histórica recuperada y conciliada

Los apartados siguientes provienen de la especificación histórica F5-P09-A y fueron contrastados con las decisiones I10 aprobadas. Las rutas internas históricas o protocolos de sesión se mantienen solo cuando están identificados como antecedentes; las incompatibilidades no quedan subsanadas por la presencia de un prefacio. **Este documento es un candidato auditado, no un texto autorizado para publicación en Jira.**

## Objetivo

Implementar la transición de dominio PUBLICADA → RETIRADA, reutilizable por retiro del propietario y moderación administrativa, sin duplicar endpoints administrativos ni afectar ejecuciones formalmente aceptadas.

## Operaciones y autorización

* `POST /api/v1/models/{modelId}/versions/{versionId}/retire` corresponde al flujo del propietario: access token Keycloak válido, permiso `models.manage`, propiedad del modelo y versión PUBLICADA. Si se retira la recomendada y quedan otras PUBLICADAS, el request exige `replacementVersionId` perteneciente al mismo modelo, PUBLICADA y diferente de la retirada. Si era la única PUBLICADA, la recomendada puede pasar a null. Retiro irreversible con fecha y motivo cuando el contrato lo requiera.
* La moderación del administrador sigue los endpoints y permisos de EDH-151/154: `models.moderate`, motivo obligatorio normalizado con trim, sin obligación de propiedad y posibilidad de dejar `recommended_version_id=null`. Esta tarea implementa la **transición de dominio compartida RetireVersion**, no nuevos endpoints de moderación.

Retirar una versión no elimina artefactos ni contratos publicados, ni convierte el modelo a BORRADOR; el modelo PUBLICADO puede quedar sin versiones PUBLICADAS o sin recomendada. Publicaciones posteriores no asignan recomendación automática. El retiro integral del modelo se coordina con EDH-79, que retira sus versiones publicadas y elimina borradores según contrato de modelos.

## Integridad, inferencias y auditoría

Bloquear categoría/modelo/versión/dependencias según EDH-71, revalidando estado y recomendación. Serializar retiro/cambio recomendada/publicación/retiro de modelo. EDH-112 define la precedencia de aceptación durable: una inferencia aceptada antes del retiro continúa con referencia inmutable al artefacto y contrato; una nueva aceptación posterior se rechaza. Nunca revocar el acceso histórico autorizado ni eliminar `ever_published`. Admitir clave de idempotencia opcional en el retiro propio según OpenAPI EDH-82; el resultado confirmado no debe generar segundo retiro/evento.

Persistir estado, nueva recomendación cuando corresponda, auditoría diferenciada por origen y actor, motivo administrativo, `correlationId` y outbox en el mismo commit. EDH-93 publica posteriormente; las obligaciones de auditoría y dominio requeridas se registran independientemente y se conserva el journal de elegibilidad cuando aplica. No duplicar eventos al reutilizar la transición desde EDH-154.

## Dependencias y orden

EDH-83 persistencia; EDH-88 publicación/recomendación; EDH-71 bloqueos; EDH-79 retiro integral de modelos; EDH-112 integración de inferencias; EDH-151 diseño de moderación. EDH-92 entrega la transición reutilizable que habilita el servicio de integración EDH-154; el frontend/historial de moderación puede prepararse en paralelo. EDH-92 precede al cierre de EDH-91.

## Criterios de aceptación y pruebas

1. Retiro propio de recomendada exige sustituta si existen otras PUBLICADAS; sin otras, permite null.
2. Retiro administrativo válido con `models.moderate` y motivo trim no exige propiedad ni reemplazo; audita origen/actor/motivo correctamente.
3. RETIRADA no retorna a PUBLICADA y no puede recomendarse; repetición no duplica outbox/auditoría.
4. Concurrencia recomendación/retiro y publicación/retiro de modelo mantiene invariantes.
5. Inferencias aceptadas anteriormente continúan y pueden obtener artefacto autorizado tras retiro; las nuevas no se aceptan.
6. Tests integrados con PostgreSQL real, EDH-112 y transición compartida EDH-154, sin dos implementaciones de dominio.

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

**Anexos I10 candidatos relacionados:** A03, A06. **Complementos referenciados:** CT-03, CT-05, CT-06. Son referencias editoriales, no adjuntos ya publicados.

**Principal salvedad de EDH-92:** Retiro irreversible, sustituta PUBLICADA; confirmación durable de inferencias antes del retiro.

**Validaciones que impiden certificar implementación:** G01–G07 siguen abiertos; los 382 registros de control son brutos y 322 requieren normalización individual; QA-P09A-09 permanece BLOQUEADO_CLIENTE_AUDIENCIA. Las tablas y migraciones históricas no se consideran ejecutables por aprobación documental.

**Regla de liberación:** no actualizar Jira/GitHub ni distribuir adjuntos como normativos hasta autorizar el lote y comprobar referencias, consumidores de A01, contratos propietarios, y bloqueos aplicables; los hallazgos CR-01–CR-14 de R09-C y R09-D continúan trazados en el registro de auditoría. Los vínculos nuevos a proponer serán `Relates`, nunca `Blocks` por defecto.
