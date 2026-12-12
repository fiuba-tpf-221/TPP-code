# EDH-90 — Frontend React y experiencia de versiones

**I10-R09-P0-I — CANDIDATO CONTRACTUAL CONTROLADO PARA REVISIÓN. No publicado en Jira ni GitHub; congelamiento FINAL y P1–P6 no autorizados.**

**Fuente funcional:** EDH-59 / US-14; diseño EDH-82; decisiones técnicas I10 aprobadas hasta R09-P0-H (393 acumuladas); 11 aprobaciones editoriales R09-B contabilizadas por separado. **Propietario:** EDH-90. **Tipo de entrega:** diseño documental de especificación para implementación, no certificación operativa.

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

## Experiencia frontend normativa R07

- Integrar `Modelos → Mis modelos → Detalle de modelo → Versiones`, sin navegación global duplicada, conservando contexto modelId/versionId. Wireframe de EDH-59 recuperado (PNG 1536×1024, 12 vistas). Asistente de siete pasos: Información técnica; Dataset; Métricas; Uso/limitaciones; Contratos; Procesamiento; Artefacto. El asistente no es una transacción SQL global y debe informar guardados por sección; BORRADOR incompleto es válido.
- Crear solo con SemVer; posteriores PATCH, PUT métricas, PUT contratos EDH-99 y multipart EDH-87. Eliminar campos visuales sin DTO propio: nombre de versión, descripción exclusiva de versión, fuente, área, período y tamaño de dataset; mostrar nombre del **modelo** como contexto.
- Lista: `status` filtro, `page=1`, `pageSize=20`, `sortBy=semver`, `sortDirection=DESC`, desempate UUID ascendente; formato y defaults pendientes de actualizar en OpenAPI. UI de recomendación independiente; retirar recomendada exige sustituta PUBLICADA cuando quedan otras, nunca BORRADOR; clone solicita nuevo SemVer.
- KeycloakAuthProvider + EDH-158 `httpClient` compartidos, sin BFF, Session API, X-Internal-Context ni duplicar EDH-99. Mostrar estados PENDING/AVAILABLE/FAILED y estados UX de respuesta confirmada, conflictiva o incierta; no reintentar mutaciones ciegamente; `expectedRevision` contrato 409 y validaciones 422 por owner EDH-94.
- El wireframe incluye extensiones `.pkl/.joblib/.onnx/.zip`; no anunciarlas como admitidas sin certificación de R06. Las 12 vistas se conciliaron documentalmente, pero equivalencia visual y accesibilidad React todavía no certificadas.

## Especificación histórica recuperada y conciliada

Los apartados siguientes provienen de la especificación histórica F5-P09-A y fueron contrastados con las decisiones I10 aprobadas. Las rutas internas históricas o protocolos de sesión se mantienen solo cuando están identificados como antecedentes; las incompatibilidades no quedan subsanadas por la presencia de un prefacio. **Este documento es un candidato auditado, no un texto autorizado para publicación en Jira.**

## Objetivo

Implementar la experiencia React de administración de versiones conforme al wireframe de EDH-59, consumiendo exclusivamente `/api/v1` mediante `httpClient` compartido I05/EDH-158, respetando EDH-82/I10 y EDH-94. No duplicar editores de contratos ni implementar reglas del dominio en React.

## Funcionalidades de pantalla y endpoints

Listar y consultar versiones y artefactos; crear y editar BORRADOR; administrar métricas; cargar/reemplazar artefacto con una operación pública multipart; publicar con confirmación; cambiar recomendada; retirar; clonar indicando nuevo SemVer; eliminar BORRADOR con confirmación e impacto visible. El frontend muestra acciones según estado y propiedad, pero el backend es autoridad final. Una versión PUBLICADA o RETIRADA se ve en modo lectura; SemVer no es editable desde la creación. La primera recomendada se comunica visualmente y el usuario puede elegir versión publicada cuando no hay recomendada.

Los endpoints de contratos JSON (GET, PUT INPUT, PUT OUTPUT) y sus formularios dinámicos son los canónicos de EDH-94, implementados por EDH-98 y EDH-99. EDH-90 integra la navegación y el flujo sin construir un segundo editor o DTO genérico. Las 13 operaciones propias de versiones se toman de los dos OpenAPI de EDH-82.

## Seguridad, resiliencia y experiencia

React nunca invoca interfaces internas, Redis, PostgreSQL o S3 directamente. El backend público valida JWT Keycloak mediante `tpp_security`, `models.manage`, DTO y errores; el módulo Catálogo vuelve a verificar autorización de dominio y propiedad. React utiliza el transporte autenticado compartido, sin tokens en almacenamiento persistente ni fallback a mocks en runtime. Crear y clonar generan/propagan `Idempotency-Key` estable durante el mismo intento de usuario y los reintentos técnicos; un clic nuevo consciente genera clave nueva. Publicación y retiro pueden enviarla y no deben hacer reintentos ciegos. La renovación de credenciales corresponde a Keycloak y al proveedor de autenticación React; no hay touch de sesión. Un fallo posterior de renovación no convierte un resultado de negocio ya confirmado en 503 ni habilita reintentar a ciegas una mutación.

Utilizar `page` y `pageSize` conforme EDH-38 y leer totales desde `pagination`; usar `sortDirection` ASC/DESC, manejar errores `{code,message,traceId}` sin filtrar detalles técnicos, e informar upload fallido y estado disponible. Mostrar confirmación irreversible de retiro y eliminación, advertencia de recomendada sustituta cuando corresponda, y no ofrecer acciones ilegales.

## Dependencias y paralelización

I02 y OpenAPI canónicos de EDH-82/94 son previos a la integración React. EDH-84 a EDH-89, EDH-92 y EDH-98/99 proveen capacidades para integración progresiva; pantallas y adaptadores pueden desarrollarse en paralelo con mocks exclusivamente en tests o entornos aislados de desarrollo, nunca como fallback de runtime; E2E requiere endpoints y Keycloak reales. EDH-90 habilita cierre E2E EDH-91.

## Criterios de aceptación y pruebas

1. Todas las acciones de gestión presentes y habilitadas únicamente en estados permitidos, con confirmaciones correspondientes.
2. Crear/clonar con doble clic o respuesta perdida no provoca recursos adicionales; SemVer permanece no editable en BORRADOR.
3. Ninguna invocación directa React→API interna/S3/DB; allowlist, JWT y autorización se validan por método; no se expone la exportación técnica de snapshots al navegador.
4. Integración de editor de contratos canónico EDH-99/98 sin rutas ni DTO duplicados.
5. Upload, retiro de recomendada, clonado y eliminación muestran errores seguros y resultados correctos.
6. Tests de UI/API pública y contract tests con OpenAPI y trazabilidad; un fallo de renovación posterior a éxito mantiene el resultado funcional confirmado y no causa reintento ciego.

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

**Anexos I10 candidatos relacionados:** A01, A08. **Complementos referenciados:** CT-01, CT-02, CT-04. Son referencias editoriales, no adjuntos ya publicados.

**Principal salvedad de EDH-90:** Wireframe 12 vistas, 7 pasos; equivalencia React/Keycloak no ejecutada; editores EDH-99 propietario.

**Validaciones que impiden certificar implementación:** G01–G07 siguen abiertos; los 382 registros de control son brutos y 322 requieren normalización individual; QA-P09A-09 permanece BLOQUEADO_CLIENTE_AUDIENCIA. Las tablas y migraciones históricas no se consideran ejecutables por aprobación documental.

**Regla de liberación:** no actualizar Jira/GitHub ni distribuir adjuntos como normativos hasta autorizar el lote y comprobar referencias, consumidores de A01, contratos propietarios, y bloqueos aplicables; los hallazgos CR-01–CR-14 de R09-C y R09-D continúan trazados en el registro de auditoría. Los vínculos nuevos a proponer serán `Relates`, nunca `Blocks` por defecto.

### Aclaración P0-D — composición del asistente y contratos

Las trece operaciones de A01 pertenecen a gestión de versiones; los endpoints de INPUT/OUTPUT pertenecen a EDH-94/97 y el editor tipado a EDH-99. La proyección `Contract` de A01 es provisional y no autoriza un segundo DTO propietario. La interfaz React reutiliza `httpClient` I05/EDH-158, sin reintentos ciegos. La equivalencia final de consumidores sigue pendiente.


## Contratos EDH-94 recuperados — integración específica de frontend

El asistente de versiones llama las 13 operaciones propias de versiones de A01, más las 3 operaciones lógicas propietarias de EDH-94 (GET de snapshot INPUT/OUTPUT, PUT INPUT, PUT OUTPUT) **sin contarlas dentro de las 13 operaciones de versiones**. Su payload canónico histórico incluye `ContractSaveRequest {expectedRevision, logicalType, definition}`; los `Contract` leídos exponen `id`, `logicalType`, `schemaVersion`, `revision`, `definition`; snapshot permite `input:null` y/o `output:null`. PUT obsoleto: 409 `CONTRACT_MODIFIED`; validación semántica: 422; no-op vigente: 200 y misma revisión. Conservar edición local ante 409.

Los OpenAPI entregados por EDH-94 se mantienen como evidencias **históricas de esquema/dominio**: `SessionCookie`, `X-Internal-Context` y `traceId` UUID no son compatibles como transporte con el rediseño Keycloak I02/I05. Una adaptación del contrato público de EDH-94 debe confirmar seguridad Bearer y esquema ErrorResponse W3C del frontend; EDH-90 no sustituye silenciosamente los anexos de su propietario. Los 55 casos de prueba EDH-94 permanecen sin evidencia de ejecución CI.
