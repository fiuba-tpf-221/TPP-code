# EDH-84 — Consultas y DTO de versiones

**I10-R09-P0-I — CANDIDATO CONTRACTUAL CONTROLADO PARA REVISIÓN. No publicado en Jira ni GitHub; congelamiento FINAL y P1–P6 no autorizados.**

**Fuente funcional:** EDH-59 / US-14; diseño EDH-82; decisiones técnicas I10 aprobadas hasta R09-P0-H (393 acumuladas); 11 aprobaciones editoriales R09-B contabilizadas por separado. **Propietario:** EDH-84. **Tipo de entrega:** diseño documental de especificación para implementación, no certificación operativa.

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

## Contrato de consultas de I10

- Público: `GET /api/v1/models/{modelId}/versions`, `GET /api/v1/models/{modelId}/versions/{versionId}` y metadatos de artefacto `GET /api/v1/models/{modelId}/versions/{versionId}/artifact`, sujeto a la enumeración exacta de I10-R04-A. El prefijo `/internal/v1` de la referencia es una interfaz lógica histórica, no un endpoint adicional que deba exponerse.
- Listado exclusivamente del modelo propio; incluye BORRADOR/PUBLICADA/RETIRADA, filtro `status`, `page>=1` default 1, `pageSize` 1–100 default 20. Página fuera de rango: 200 con `items` vacíos. Paginación anidada `{items,pagination}`.
- R07-C aprobó `sortBy=semver`, `sortDirection=DESC` default, SemVer comparado por partes numéricas major/minor/patch y desempate `id ASC`, sin agrupación implícita por estado. Debe reflejarse formalmente en OpenAPI definitivo y probarse, no presuponer que ya consta en el YAML histórico.
- DTO de detalle y artefacto exclusivamente metadatos seguros: nunca `storage_key`, URI privada, credenciales o acceso de descarga de inferencias. Errores de propiedad/no visibilidad sin filtración de existencia; evitar N+1; consulta no modifica last activity.

## Especificación histórica recuperada y conciliada

Los apartados siguientes provienen de la especificación histórica F5-P09-A y fueron contrastados con las decisiones I10 aprobadas. Las rutas internas históricas o protocolos de sesión se mantienen solo cuando están identificados como antecedentes; las incompatibilidades no quedan subsanadas por la presencia de un prefacio. **Este documento es un candidato auditado, no un texto autorizado para publicación en Jira.**

## Objetivo

Implementar consultas de listado y detalle de versiones de modelos propios, y la lectura de metadatos del artefacto asociado; entregar DTO estables sin exponer persistencia ni almacenamiento físico.

## Endpoints y comportamiento

* `GET /api/v1/models/{modelId}/versions`: para el propietario con permiso de gestión, enumera BORRADOR, PUBLICADA y RETIRADA. Aplica solo filtros permitidos (`status` BORRADOR/PUBLICADA/RETIRADA), `sortDirection` ASC/DESC y orden determinista; aplicar la decisión I10-R07-C: `sortBy=semver`, `sortDirection=DESC` por defecto y desempate UUID ASC, pendiente de reflejar en OpenAPI; paginación `page` base 1, default 1; `pageSize` default 20, rango 1–100. Responder con `{items,pagination:{page,pageSize,totalItems,totalPages}}`; página más allá del total devuelve 200 con items vacíos.
* `GET /api/v1/models/{modelId}/versions/{versionId}`: informa estado, SemVer, metadatos visibles, fechas y referencias lógicas; no entrega clave S3 ni rutas internas.
* `GET /api/v1/models/{modelId}/versions/{versionId}/artifact`: devuelve solo metadatos seguros; no concede descargas arbitrarias, ni acceso al artefacto de inferencias, que pertenece a EDH-112.

El orden de SemVer es numérico por major/minor/patch: `1.10.0` debe ordenarse después de `1.9.0`; añadir criterio secundario estable por UUID. No atribuir a estas consultas permisos de catálogo público/inferencias; esas rutas dependen de EDH-61/62 y sus contratos específicos. GET de contratos INPUT/OUTPUT es propiedad EDH-94, no se duplica.

## Reglas de seguridad y errores

Validar Principal o JWT de acuerdo con EDH-25 y propiedad; resolver 400 por filtro o paginación inválidos, 403 por falta de autorización y 404 para recurso inexistente/no visible según convención transversal, sin filtrar existencia de modelos ajenos. No revelar `storage_key`, URI privada, ORM, hash sensible ni actor interno no previsto por DTO. Usar índices de EDH-83 y evitar N+1 en listas.

## Dependencias

EDH-83 habilita persistencia. EDH-25/38 definen autenticación, errores y paginación; EDH-82 contiene OpenAPI normativos. La integración pública y React se implementan mediante EDH-90 y el transporte compartido I05.

## Criterios de aceptación y pruebas

1. Listado paginado completo con filtros autorizados, estados históricos y total consistente en la respuesta.
2. `page=0`, `pageSize=0/101` y orden/filtro no permitidos devuelven 400 seguro; página fuera de rango devuelve 200 e items vacíos.
3. El orden numérico sitúa `1.10.0` después de `1.9.0` y resulta estable frente a valores repetidos de ordenación.
4. Usuario sin permiso, propietario diferente y UUID desconocido no permiten fuga de información.
5. Consulta de versión retirada es de solo lectura; respuestas excluyen campos físicos y secretos S3.
6. Pruebas de integración sobre PostgreSQL real y contrato OpenAPI de EDH-82.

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

**Anexos I10 candidatos relacionados:** A01, A08. **Complementos referenciados:** CT-01, CT-02. Son referencias editoriales, no adjuntos ya publicados.

**Principal salvedad de EDH-84:** sortBy=semver y default DESC documentales, pendiente contrato publicado, prueba numérica y estabilidad de página.

**Validaciones que impiden certificar implementación:** G01–G07 siguen abiertos; los 382 registros de control son brutos y 322 requieren normalización individual; QA-P09A-09 permanece BLOQUEADO_CLIENTE_AUDIENCIA. Las tablas y migraciones históricas no se consideran ejecutables por aprobación documental.

**Regla de liberación:** no actualizar Jira/GitHub ni distribuir adjuntos como normativos hasta autorizar el lote y comprobar referencias, consumidores de A01, contratos propietarios, y bloqueos aplicables; los hallazgos CR-01–CR-14 de R09-C y R09-D continúan trazados en el registro de auditoría. Los vínculos nuevos a proponer serán `Relates`, nunca `Blocks` por defecto.
