# EDH-82 — Diseño técnico integral — Gestión y publicación de versiones

**I10-R09-P0-I — CANDIDATO CONTRACTUAL CONTROLADO PARA REVISIÓN. No publicado en Jira ni GitHub; congelamiento FINAL y P1–P6 no autorizados.**

**Fuente funcional:** EDH-59 / US-14; diseño EDH-82; decisiones técnicas I10 aprobadas hasta R09-P0-H (393 acumuladas); 11 aprobaciones editoriales R09-B contabilizadas por separado. **Propietario:** EDH-82. **Tipo de entrega:** diseño documental de especificación para implementación, no certificación operativa.

## Conciliación normativa puntual I10-R09-P0-I (candidata, no publicada)

- **Errores:** el DTO propietario es `ErrorResponse` de I02; `traceId` W3C obligatorio/no nulo y `X-Trace-Id` obligatorio. La matriz de 13 operaciones P0-I identifica HTTP declarados, pero los códigos funcionales y su alcanzabilidad permanecen pendientes de aprobación y pruebas de consumidores. No agregar `code` por inferencia.
- **Métricas EDH-86:** 400 para transporte/estructura, 409 para estado/concurrencia, 422 para invariantes semánticas sobre solicitud estructuralmente válida, con reemplazo atómico y sin outbox de éxito ante error. La matriz exhaustiva de códigos funcionales y criterios finales por propietario sigue pendiente.
- **Contratos INPUT/OUTPUT:** A01 mantiene temporalmente `Contract` como esquema provisional no referenciado; retirada pendiente del inventario de SDK/consumidores y validación EDH-94/99. No crear segundo DTO ni rutas adicionales. El editor EDH-90 consulta los endpoints propietarios EDH-94, con `expectedRevision`, 409 `CONTRACT_MODIFIED` y no-op según su contrato.
- **Inferencias EDH-112:** `artifact → executionManifest` sigue siendo evolución incompatible. Expandir, migrar con adaptación certificada, verificar versiones mixtas/históricos y restringir solo tras autorización del propietario. No asumir que un `artifactRef` coincide con `storageKey`, ni inventar hashes, runtime o adaptadores. Conservar inferencias CONFIRMED anteriores al retiro.
- **Bloqueos:** validación OpenAPI 3.1 independiente, matriz de códigos revisada, contratos de consumidores, estrategia física de transición, equivalencia final de once descripciones y G01–G07 pendientes. 322 registros sin normalización, `QA-P09A-09` bloqueado. No autorizar P1–P6.

## Marco canónico del rediseño I10 (aprobado; prevalece sobre referencias históricas)

- **Flujo público:** React → Nginx `/api/v1` → backend FastAPI modular → módulo de Catálogo → PostgreSQL `appdb.model_catalog` de propiedad exclusiva. La interfaz lógica interna entre módulos no introduce un BFF autónomo, una Session API, ni un segundo servidor HTTP. No publicar `/internal/v1` en Nginx. Otras bases se consultan solo por contratos de propietarios y nunca por SQL cruzado.
- **Seguridad I02/I05:** `Authorization: Bearer` JWT de Keycloak validado por `tpp_security` (firma/JWKS, emisor, audiencia, cliente, vigencia y claims), con principal inmutable y `models.manage` más propiedad del modelo para operaciones propias. `models.moderate` y credenciales técnicas son ámbitos separados. `sub` es identidad opaca, no UUID. React utiliza `KeycloakAuthProvider` y `httpClient` de EDH-158; sin cookies de sesión propia, touch de sesión, `X-Internal-Context` ni tokens persistidos. Revalidar propiedad y estado bajo los locks cuando corresponda. Nombres y permisos son los congelados en I02/I09; no inventar nuevos.
- **API y observabilidad:** 13 operaciones de versiones del contrato público I10-R04; códigos y DTO `ErrorResponse` / `X-Trace-Id` W3C de I02, paginación `{items,pagination:{page,pageSize,totalItems,totalPages}}` donde proceda; ajeno e inexistente se tratan conforme a la convención de no revelación. Contratos INPUT/OUTPUT pertenecen a EDH-94/98/99 y no cuentan como operaciones nuevas del módulo de versiones. La nulabilidad de `traceId` en A01 fue corregida en el candidato P0 según I02: `traceId` W3C requerido y no nulo, con `X-Trace-Id` obligatorio. La equivalencia integral de códigos HTTP, ErrorResponse y consumidores continúa pendiente; no crear un segundo contrato de error.
- **Transacciones:** protocolo EDH-71, `READ COMMITTED`, locks categorías (UUID asc.) → modelo → versiones (UUID asc.) → dependientes, revalidación bajo bloqueo; hasta tres intentos totales solo para errores SQL transitorios aprobados (40P01, 40001, 55P03), `409 RESOURCE_BUSY` ante agotamiento, sin reintentar conflictos funcionales/commits inciertos. Sin HTTP, MinIO ni RabbitMQ mientras se poseen locks PostgreSQL. Outbox y obligaciones por destino se escriben con la mutación en la transacción local, delivery asíncrono por EDH-93.
- **Estados:** BORRADOR → PUBLICADA → RETIRADA; nunca regresar, republicar RETIRADA ni alterar históricas. Eliminar solo BORRADOR jamás publicado; SemVer `MAJOR.MINOR.PATCH` manual, reservado para siempre después de publicar. La primera publicación histórica recomienda; publicaciones siguientes no recomiendan automáticamente. Una sola recomendada PUBLICADA o null. El retiro puede dejar cero PUBLICADAS; las inferencias CONFIRMED previas sobreviven conforme EDH-112.
- **Idempotencia:** `Idempotency-Key` UUIDv4 obligatoria para CREATE/CLONE; opcional para PUBLISH/RETIRE. Registro durable de Catálogo, retención inicial configurable 24 h, misma clave+huella recupera resultado; distinta huella da conflicto. No aplicar globalmente a PATCH, métricas o DELETE. Ninguna mutación incierta se reintenta ciegamente.
- **Certificación:** R08 mantiene 382 registros documentales brutos (60 históricos, de ellos 57 con campo `Prueba` y tres precisiones, más 322 adicionales pendientes de normalización individual). **G01–G07 siguen abiertos; ninguna prueba runtime/CI se considera ejecutada por aprobar esta descripción.**

## Alcance editorial de EDH-82 y contratos canónicos

1. Mantener a EDH-82 como owner del diseño integral de las trece operaciones públicas, semántica de transiciones, errores, idempotencia, pruebas, dependencias y secuencias; las interfaces históricas BFF e internas son evidencia de origen y requieren sustitución por contrato público canónico I10-A01, no son endpoints adicionales.
2. El contrato SQL histórico `edh59-model-versions.sql` y la migración de referencia de manifiestos no son migraciones listas para desplegar. Reconciliar con EDH-83, I07, EDH-94 y EDH-112; prohibidas migraciones destructivas y defaults de manifiestos ficticios.
3. En publicación exigir artefacto AVAILABLE con hash verificable, métrica, contratos INPUT/OUTPUT completos, manifiesto coherente y combinación runtime/adapter admitida por allowlist versionada; la imagen runtime referenciada por digest permanece pendiente de implementación y pruebas. ONNX Runtime CPU es candidato, no soporte universal.
4. Idempotencia de CREATE/CLONE y de PUBLISH/RETIRE cuando se aporte clave; locks EDH-71; contrato CONFIRMED de EDH-112 serializado frente al retiro. Outbox multi-destino EDH-93 independiente de exportación métrica; `QA-P09A-09` continúa `BLOQUEADO_CLIENTE_AUDIENCIA`.
5. `sortBy=semver`, `sortDirection=DESC` predeterminada, orden numérico y desempate UUID ASC son precisión I10-R07-C que deberá incorporarse al OpenAPI canónico en fase autorizada; no atribuirlos al YAML histórico.
6. Conservar CA-01–CA-28 y relaciones `Relates` nuevas (nunca generar Blocks por defecto); no confundir aprobación documental con definición de terminado de implementación.

## Especificación histórica recuperada y conciliada

Los apartados siguientes provienen de la especificación histórica F5-P09-A y fueron contrastados con las decisiones I10 aprobadas. Las rutas internas históricas o protocolos de sesión se mantienen solo cuando están identificados como antecedentes; las incompatibilidades no quedan subsanadas por la presencia de un prefacio. **Este documento es un candidato auditado, no un texto autorizado para publicación en Jira.**

**Historia funcional:** EDH-59 (US-14). **Épica:** EDH-56. **Naturaleza de esta tarea:** diseño técnico integral; no incluye desarrollo de código productivo.

## 1. Objetivo y resultado esperado

Especificar la implementación completa de la gestión de versiones de modelos de machine learning: creación y edición de borradores, métricas, carga y conservación de artefactos, publicación, selección de versión recomendada, retiro, clonado, eliminación de borradores y consultas. El diseño debe permitir que las tareas de implementación EDH-83 a EDH-92 se ejecuten sin recurrir a conversaciones externas.

El resultado debe incluir un esquema relacional de referencia, contrato OpenAPI 3.1 público canónico e interfaces lógicas propietarias, especificación de reglas de negocio y seguridad, diagramas de secuencia de operaciones normales y de falla, y una matriz que vincule cada regla con el componente responsable, la tarea de implementación y su prueba. Los anexos técnicos forman parte de la definición de esta tarea; ante superposición con servicios propietarios de otras capacidades se debe respetar el contrato canónico indicado en la sección de dependencias.

## 2. Arquitectura y límites de responsabilidad

La administración se realiza mediante **React → Nginx `/api/v1` → backend FastAPI modular → Catálogo**. El backend FastAPI modular conserva límites de responsabilidad: únicamente Catálogo administra sus objetos de persistencia en `appdb`; ni React ni la capa de transporte BFF acceden directamente a ellos. No se comparten tablas ni SQL entre dominios ni se emplean triggers para implementar reglas de negocio. Las interfaces locales reciben Principal validado; si existe comunicación HTTP entre procesos, utilizar el JWT original para el receptor autorizado y validarlo independientemente. No se publica `/internal/v1` (referencia lógica histórica, no ruta desplegada) por Nginx.

* **React:** presenta las versiones y formularios, recoge confirmaciones explícitas, realiza validaciones de experiencia de usuario y muestra resultados y errores.
* **Transporte público FastAPI:** reutiliza `tpp_security`, valida Bearer JWT, DTO y autorización por operación; no constituye BFF autónomo.
* **Módulo Catálogo:** recibe `Principal` validado en llamadas internas locales; verifica permiso, propiedad, estados y restricciones; coordina bloqueos, transacciones, persistencia y registro de eventos outbox.
* **PostgreSQL Catálogo:** almacena versiones, métricas, referencias a artefactos, vínculos con modelos, claves de idempotencia y eventos outbox. Las restricciones SQL complementan —pero no reemplazan— validaciones entre tablas de la API.
* **S3 compatible:** conserva los binarios de modelos fuera de PostgreSQL, mediante identificadores opacos. La API gestiona su ciclo de vida.
* **Publisher de Catálogo:** EDH-93 lee el outbox confirmado y publica en RabbitMQ con Publisher Confirms y mandatory return; los consumidores deduplican eventos por identificador. Auditoría y eventos de dominio se encaminan respectivamente a `/tpp-audit` y `/tpp-ml` con obligaciones de entrega independientes por destino cuando corresponda; no se confirma un destino por el éxito del otro.

No invocar servicios HTTP ni transferir archivos S3 mientras estén retenidos bloqueos de una transacción de dominio.

## 3. Modelo de persistencia e invariantes

### Versiones

`model_versions` debe contener identificador UUID, `model_id`, SemVer textual y partes numéricas `major/minor/patch`, estado `BORRADOR`, `PUBLICADA` o `RETIRADA`, metadatos, identificadores de actor, fechas y referencia al artefacto seleccionado. El SemVer se introduce manualmente con formato `MAJOR.MINOR.PATCH`, con enteros no negativos sin ceros iniciales, y debe ser único dentro del modelo. El texto y las partes numéricas deben coincidir, mediante CHECK y validación de dominio.

Los identificadores de actor `created_by`, `updated_by` y `actor_id` del registro de idempotencia representan el subject opaco de Keycloak (`TEXT COLLATE "C"`); el namespace es el issuer exacto configurado. No convertir estos identificadores a UUID ni derivarlos de correo electrónico. Los UUID de modelos, versiones, artefactos, métricas, claves funcionales y eventos se conservan. Antes de migrar datos existentes, inventariar referencias históricas y resolver su conservación o descarte aprobado; no reasignar identidades automáticamente.

Los SemVer correspondientes a versiones publicadas quedan reservados para siempre. Una versión BORRADOR nunca publicada puede eliminarse físicamente y liberar su SemVer. Una versión PUBLICADA o RETIRADA no admite eliminación física ni edición de sus datos; la transición PUBLICADA → RETIRADA es irreversible.

### Métricas y artefactos

`model_version_metrics` guarda pares de nombre y valor numérico, sin catálogo de métricas precargado. El nombre se normaliza con trim y es único sin distinción de mayúsculas dentro de cada versión. Un BORRADOR puede existir sin métricas; publicar exige al menos una.

`model_version_artifacts` registra versión propietaria, nombre original, MIME, tamaño, SHA-256, clave física opaca, estado `PENDING`/`AVAILABLE`/`FAILED` y el indicador irreversible `ever_published`. Los objetos binarios no se guardan en la base. La FK compuesta entre versión y artefacto debe impedir asociar un objeto de otra versión. El tamaño máximo inicial es **500 MB configurable en la aplicación**; el DDL no debe fijarlo como constante que contradiga dicha configuración.

`models.recommended_version_id` debe referenciar una versión del mismo modelo mediante FK compuesta; Model Catalog API debe garantizar adicionalmente que esa versión esté PUBLICADA. `models.first_published_at` conserva si ya existió una primera publicación histórica; su definición pertenece a la persistencia de modelos de EDH-75 y no debe duplicarse.

### Contratos de entrada y salida

La tabla `model_version_contracts`, sus migraciones, schemas y reglas de validación pertenecen exclusivamente a EDH-94/EDH-95. EDH-82 no crea otra tabla ni implementa validadores paralelos. La publicación exige exactamente un contrato INPUT y uno OUTPUT completos y consistentes, según la biblioteca de EDH-96. Durante BORRADOR pueden ser incompletos, pero no contradictorios. Los tipos lógicos del MVP son `TABULAR`, `TEXT` e `IMAGE`; los formatos físicos LAS y CSV no son tipos lógicos de contrato.

### Eliminaciones y migraciones

Para eliminar un BORRADOR, la API debe bloquear la versión, confirmar que nunca fue publicada, liberar su referencia al artefacto, eliminar métricas y contratos mediante sus componentes propietarios y eliminar dependencias permitidas y la versión dentro de una transacción. La limpieza física de S3 es diferida y verifica que el objeto no tenga referencias ni `ever_published=true`.

El archivo SQL adjunto es un **esquema de referencia**, no una migración evolutiva terminada. Las implementaciones deben generar migraciones versionadas y reproducibles en este orden: persistencia de categorías (EDH-74), modelos (EDH-75), versiones y artefactos (EDH-83), contratos (EDH-95), integración de restricciones finales. Probar instalación desde cero y evolución del esquema sobre PostgreSQL real.

## 4. Comportamiento de las operaciones

### Consultar versiones

El propietario con permiso Gestión de modelos debe poder listar y consultar versiones BORRADOR, PUBLICADA y RETIRADA de sus modelos, con sus metadatos y estado. Los DTO deben ser explícitos; nunca exponer entidades ORM, rutas físicas de almacenamiento, claves S3 ni campos internos de seguridad. Las consultas públicas para descubrimiento y ejecución pertenecen a sus respectivos contratos de catálogo e inferencias y no deben exigir permiso administrativo por defecto.

### Crear versión

Solo el propietario autorizado puede crear una versión dentro de un modelo administrable. Se exige SemVer válido y disponible; se crea una versión BORRADOR. El SemVer es **inmutable desde la creación, incluso mientras la versión siga en BORRADOR**. La base debe proteger la unicidad frente a dos altas concurrentes; una colisión devuelve conflicto sin crear un segundo registro.

### Editar borrador y métricas

Solo BORRADOR admite cambios en los campos editables, métricas, contratos y artefacto. Antes de confirmar cada mutación, Model Catalog API vuelve a validar propiedad y estado bajo el protocolo transaccional. No exigir metadatos completos al guardar un borrador: las precondiciones completas se aplican al publicar. El PATCH de metadatos no admite modificar SemVer ni estado.

### Cargar o reemplazar artefacto

La API pública expone **una operación pública de upload multipart**. Internamente se registra la intención como PENDING, se transfiere/verifica el archivo sin locks prolongados y se marca AVAILABLE o FAILED. Se comprueba tamaño, SHA-256, versión propietaria y elegibilidad BORRADOR antes de asociarlo. Si la versión ya fue publicada, el upload tardío no puede modificarla. Un reemplazo debe actualizar la referencia solamente cuando el nuevo artefacto esté disponible. Los PENDING/FAILED huérfanos y objetos sin referencias se reconcilian y limpian con reintentos seguros. Jamás se limpia automáticamente un artefacto históricamente publicado.

### Publicar versión

Solo el propietario autorizado puede publicar una versión BORRADOR de un modelo no RETIRADO. Debe comprobarse dentro de una transacción que la categoría principal esté activa y que la versión incluya algoritmo/familia, framework, fecha de entrenamiento, descripción del dataset, uso esperado, limitaciones conocidas, al menos una métrica, INPUT y OUTPUT completos y consistentes, y artefacto AVAILABLE. Preprocesamiento y postprocesamiento son opcionales.

La publicación cambia la versión a PUBLICADA, fija la fecha, conserva su artefacto, registra outbox y, **solo si se trata de la primera publicación histórica**, cambia el modelo a PUBLICADO, fija `first_published_at` y asigna esa versión como recomendada. Una publicación posterior no cambia automáticamente la recomendación, incluso si actualmente no existe. Todo debe confirmarse atómicamente; ante una validación fallida, no hay publicación parcial ni evento funcional de publicación.

### Cambiar versión recomendada

El propietario autorizado puede seleccionar únicamente una versión PUBLICADA del mismo modelo. El cambio es atómico y no pueden coexistir dos recomendadas. Seleccionar la versión que ya está recomendada es una operación sin modificación efectiva y no crea un nuevo evento de cambio.

### Retirar versión

Una versión PUBLICADA puede pasar irreversiblemente a RETIRADA. Si la retira el propietario y es la recomendada, debe seleccionar otra versión PUBLICADA cuando existan alternativas; si era la única publicada, la recomendación pasa a null. La moderación administrativa de EDH-67 puede retirar una recomendada sin asignar sustituta. Publicaciones futuras no restablecen automáticamente una recomendada. El retiro integral del modelo corresponde a EDH-79 y debe coordinarse con estas reglas. No se borran artefactos publicados ni datos necesarios para inferencias ya aceptadas.

### Clonar versión

Puede clonarse una versión PUBLICADA o RETIRADA de un modelo PUBLICADO; nunca BORRADOR. El usuario indica un **nuevo SemVer válido y disponible**. La clonación crea una nueva versión BORRADOR y copia metadatos, métricas, contratos mediante la integración de EDH-100, dataset declarado, uso esperado, limitaciones y configuración opcional de pre/postprocesamiento. No copia artefacto, estado, SemVer anterior, recomendación, fechas, ejecuciones ni auditoría histórica. La creación del clon y sus datos dependientes debe ser atómica; ante error se revierte el conjunto.

### Eliminar borrador

Solo una versión BORRADOR nunca publicada puede eliminarse físicamente, con confirmación explícita en el frontend. Se eliminan sus datos dependientes y se libera el SemVer; la limpieza física del artefacto se realiza fuera de la transacción y únicamente si es segura. No se permite eliminar versiones que hayan sido publicadas.

## 5. Contratos HTTP y ownership de APIs

El contrato público I10 A01 definirá las trece operaciones propias de versiones; los dos YAML históricos son fuentes para conciliación y no agregan por sí solos rutas BFF ni `/internal/v1` (referencia lógica histórica, no ruta desplegada) desplegadas. Los DTO, errores y autorizaciones se ajustarán al contrato canónico I02/I10.

**Los endpoints de contratos JSON no se redefinen en esos YAML.** El OpenAPI canónico de EDH-94 es responsable de GET `.../contracts`, PUT `.../contracts/input` y PUT `.../contracts/output`, utilizando `ContractSaveRequest` con `expectedRevision`, `logicalType` y `definition`, y respuestas con `schemaVersion` y `revision`. El versionado optimista de contratos y sus reglas TABULAR/TEXT/IMAGE son los de EDH-94. La publicación consume su validador `validateDefinitionForPublish` y no crea un segundo DTO de contratos.

Los endpoints de autorización y acceso a artefactos de inferencias tampoco se redefinen aquí: el contrato de integración de EDH-112 incluye reserva POST `.../inference-authorizations`, confirmación POST `.../inference-authorizations/{authorizationId}/confirm`, consulta por `requestId` y acceso POST `.../inference-artifacts/{authorizationId}/access` en su montaje interno canónico.

## 6. Seguridad, autorización y errores

La gestión de versiones exige **access token válido de Keycloak, permiso `models.manage` y propiedad del modelo**. React consume exclusivamente la API pública a través del transporte autenticado compartido. EDH-25 y `tpp_security` validan firma RS256 y `kid`, issuer exacto configurado, audiencia `tpp-api`, cliente autorizado `frontend-client`, `sub`, `iat`, `exp`, vigencia y claims. La vida del access token se limita a 300 segundos según EDH-25; aplicar sus tolerancias y política JWKS. Los permisos se extraen de `resource_access.tpp-api.roles`. No aceptar tokens de identidad, refresh tokens ni tokens técnicos en endpoints de usuarios. Catálogo recibe un Principal inmutable ya validado en el backend modular; la autorización y propiedad se revalidan en la operación propietaria. No se crea un transporte HTTP interno adicional en I10. El permiso no sustituye propiedad: se compara el subject opaco del issuer controlado con `owner_id` y se revalida propiedad/estado bajo locks al mutar. No aceptar identidad de campos arbitrarios del cliente ni habilitar bypass por rol administrador. Para recursos de otro propietario usar 404 conforme al contrato de modelos propios. La moderación administrativa EDH-151/154 utiliza `models.moderate` y su propio endpoint, motivo y reglas de autorización, no los endpoints de propietario.

Los errores siguen EDH-38 y el formato seguro `{code, message, traceId}` con `field`, `operationId` o `violations` solo cuando corresponda. Credencial ausente: 401 `AUTHENTICATION_REQUIRED`; inválida: 401 `INVALID_ACCESS_TOKEN`, con `WWW-Authenticate: Bearer` según el caso. Permiso faltante: 403 `INSUFFICIENT_PERMISSIONS`; acceso denegado distinto de la convención 404: 403 `ACCESS_DENIED`. Validación sintáctica y funcional utiliza 400 (sin perder códigos específicos del dominio), recurso inexistente/no visible 404, conflicto de estado o SemVer 409, errores internos 500 y dependencias indisponibles 503 (`AUTH_SERVICE_UNAVAILABLE` cuando no es posible validar la credencial por falta de claves confiables, `SERVICE_UNAVAILABLE` para otras dependencias). No exponer SQL, stack traces, secretos ni credenciales S3. La exportación técnica conserva adicionalmente HTTP 410 para snapshot expirado.

La paginación transversal utiliza `page` desde 1 (predeterminado 1), `pageSize` predeterminado 20, máximo 100; las respuestas paginadas contienen `items` y `pagination:{page,pageSize,totalItems,totalPages}`. `sortDirection` admite `ASC`/`DESC`; preservar el orden numérico SemVer y desempate estable por UUID. I10-R07-C aprobó `sortBy=semver`, `sortDirection=DESC` como dirección por defecto y desempate `id ASC`; actualizar el OpenAPI definitivo: el YAML histórico no contenía estos valores. Trace ID W3C hexadecimal de 32 caracteres no todo cero, propagado por `traceparent` interno y `X-Trace-Id` cuando disponible. No confiar headers externos como identidad. Mantener la nulabilidad del campo de error pendiente de conciliación transversal EDH-38; el candidato permite null cuando no existe traza confiable, nunca una UUID ficticia. No hay sesión propia ni touch; la renovación de credenciales se realiza por el proveedor de autenticación React/Keycloak y un fallo posterior no altera el resultado funcional ya confirmado.

## 7. Idempotencia y concurrencia

Crear y clonar versiones requieren el encabezado `Idempotency-Key` (UUID v4). Publicar y retirar lo admiten y recomiendan. La clave se conserva para reintentos de la misma intención; no se utiliza para omitir la autenticación y autorización vigentes. El registro de Catálogo no se sustituye por el registro de operaciones administrativas de usuarios/roles. Model Catalog API debe conservar de manera durable la clave asociada al actor, operación, recurso, hash canónico de request y resultado, en su propia base PostgreSQL. Repetir la misma solicitud con igual clave durante el período de retención devuelve el resultado ya confirmado, sin nuevas mutaciones, auditoría ni eventos; reutilizar la clave con payload distinto devuelve 409. Una ejecución concurrente con clave idéntica se serializa o responde conflicto de operación en progreso según un protocolo determinista. La retención inicial es 24 horas, configurable; su vencimiento no elimina las invariantes funcionales de SemVer y estados. El registro final de idempotencia, la mutación y el outbox se confirman en el mismo commit. No usar `traceId` como clave de idempotencia.

Todas las mutaciones usan el protocolo transaccional reutilizable de EDH-71, aislamiento READ COMMITTED y locks en el orden: categorías involucradas por UUID ascendente → modelo → versión(es) → dependencias. Si cambió el conjunto de categorías, se revierte y reinicia con nuevas referencias; errores SQL transitorios autorizados admiten **máximo tres intentos totales**. Conflictos de negocio no deben reintentarse automáticamente. No mantener locks SQL durante llamadas HTTP o S3.

Garantías de carreras obligatorias: publicar y desactivar categoría nunca deja un modelo PUBLICADO en categoría inactiva; publicar y retirar modelo se serializan (si se retira primero, publicar falla; si se publica primero, el retiro incluye la versión); editar/publicar no altera versión publicada; retirar/cambiar recomendada no deja una recomendada RETIRADA; dos primeras publicaciones no asignan dos recomendadas; clonar/eliminar y upload/publicar no producen referencias inválidas.

## 8. Inferencias aceptadas y conservación histórica

Una inferencia nueva solo puede aceptarse cuando el modelo y la versión están PUBLICADOS. La aceptación y el acceso a artefactos siguen el protocolo de EDH-112, **sin transacción distribuida ni acceso cruzado a bases**. Inference API solicita reserva a Catálogo, confirma la aceptación mediante el contrato canónico, materializa de forma recuperable la inferencia y conserva referencias inmutables a versión, contratos y artefacto. La confirmación durable determina la precedencia respecto de un retiro: si el retiro ocurre antes, no se acepta una nueva inferencia; si la aceptación se confirmó primero, la ejecución puede continuar. Una ejecución aceptada no se cancela por expiración de credenciales, logout, baja de usuario, modificación posterior de permisos o cambio de contraseña; los nuevos comandos y nuevas consultas aplican autorización vigente según EDH-112/123.

El worker autorizado por identidad técnica restringida puede solicitar acceso temporal renovable al artefacto exacto de una inferencia aceptada, incluso después del retiro. No conservar el JWT del usuario en mensajes o registros de ejecución; persistir exclusivamente la identidad funcional y las referencias autorizadas necesarias. No se exponen credenciales S3 permanentes ni se borran artefactos históricamente publicados. Reservas vencidas, fallas posteriores a confirmación y recuperación por `requestId` deben comportarse según EDH-112. El identificador `requestId` de inferencias no se confunde con `Idempotency-Key` de comandos de versiones.

## 9. Auditoría y publicación de eventos

Altas y ediciones efectivas de borradores, cambios de métricas o contratos, publicación, cambios efectivos de recomendación, retiros, clonados y eliminación física generan sus correspondientes registros de auditoría funcional. Las operaciones rechazadas y los no-op no generan cambios funcionales auditables. Guardar un contrato y publicar una versión son hechos distintos: la publicación no vuelve a auditar como edición un contrato que no cambió.

Model Catalog API persiste cambio funcional y outbox en la misma transacción. El actor se obtiene del Principal funcional; no se sustituye por la identidad del publisher. Para las mutaciones que requieren tanto auditoría como eventos de dominio, registrar obligaciones independientes por destino en el mismo commit y preservar sus respectivos contratos y eventId. El publisher propio del Catálogo (EDH-93) publica mensajes persistentes con confirmación de RabbitMQ y mandatory return, y marca cada obligación publicada solo tras confirmación satisfactoria de ese destino. Se admite entrega al menos una vez y deduplicación por identificador de evento en consumidor. No se pretende una transacción distribuida. Los envelopes físicos, ruteo y recuperación se concilian con EDH-93, EDH-35/36 y EDH-144; no usar la confirmación de broker para avanzar el journal de métricas.

## 10. Pruebas y entregables obligatorios

Se deben diseñar y trazabilizar pruebas para: unicidad y reserva histórica de SemVer; CHECK y FK de versión/artefacto; migraciones; permisos/propiedad; transiciones e inmutabilidad; precondiciones de publicación; primera recomendada y publicaciones posteriores; retiro propietario y administrativo; clonado y eliminación atómica; fallas de S3 y reconciliación; repetición de requests y outbox; autorización de inferencias frente a retiro; conflictos concurrentes sobre categorías, modelos, versiones y artefactos. Las pruebas de integridad y concurrencia deben usar PostgreSQL real, no solo mocks; integración con S3 compatible y RabbitMQ real cuando corresponda. La tarea de pruebas integradas es EDH-91.

La presente descripción conserva la especificación integral de EDH-82. **El siguiente inventario de diez archivos pertenece al paquete F5-P09-A histórico; se preserva para trazabilidad, NO se declara vigente ni desplegable.** Los anexos I10 candidatos A01–A10 y los CT-01–CT-09 constituyen un inventario editorial distinto, aún sujeto a auditoría final y autorización de publicación:

1. `edh59-model-versions.sql` — esquema PostgreSQL de referencia, incluyendo idempotencia, sin triggers.
2. `I10-A01` — contrato público canónico de las 13 operaciones de versiones; `edh59-bff.openapi.yaml` es fuente histórica no desplegable.
3. `edh59-model-catalog-internal.openapi.yaml` — contrato de las 13 operaciones de versiones y la exportación técnica de Catálogo.
4. `edh59-diagramas-secuencia.md` — secuencias de creación/edición, publicación, recomendación, retiro, clonado, eliminación, upload, métricas/integraciones, carreras, outbox e inferencias.
5. `edh59-matriz-trazabilidad.csv` — regla y caso borde relacionado con componente, endpoint, tarea, prueba y dependencia.
6. `edh59-execution-manifests-migracion-referencia.sql` — esquema de referencia del manifiesto de ejecución.
7. `V001_metrics_export_base.sql` — journal y snapshot de Catálogo.
8. `V002_metrics_export_integrity.sql` — integridad adicional de la exportación de Catálogo.
9. `PROTOCOLO_Y_BACKFILL.md` — protocolo transaccional, recuperación y backfill de Catálogo.
10. `PRUEBAS_MIGRACION.sql` — verificaciones de esquema y protocolo de exportación.

Los cuatro archivos de exportación se identifican por dominio Catálogo, no solo por nombre; no sustituir sus versiones homónimas de Inferencias. No mantener un segundo anexo de especificación narrativa.

## 11. Distribución de implementación y dependencias

| Tarea | Entrega principal |
| --- | --- |
| EDH-83 | Migraciones de versiones, métricas, artefactos e idempotencia |
| EDH-84 | Consultas y DTO de versiones |
| EDH-85 | Creación y edición de borradores |
| EDH-86 | Gestión de métricas declaradas |
| EDH-87 | Upload, integridad, reconciliación y ciclo de artefactos |
| EDH-88 | Publicación y recomendación |
| EDH-89 | Clonado y eliminación de borradores |
| EDH-90 | Frontend y transporte compartido de gestión de versiones |
| EDH-91 | Pruebas integradas, concurrencia y regresión |
| EDH-92 | Retiro de versiones y coordinación con moderación |

**Dependencias normativas:** EDH-74/75 (categorías y modelos), EDH-71 (concurrencia), EDH-25 (seguridad), EDH-38 (errores/paginación/trazabilidad), EDH-94/95/96/97/100/101 (contratos), EDH-79 (retiro de modelo), EDH-67 (moderación), EDH-93 (outbox publisher) y EDH-112 (aceptación/acceso de inferencias). La responsabilidad sobre contratos y aceptación de inferencias permanece en sus diseños canónicos: se integran, no se duplican.

## 12. Criterios de aceptación de esta tarea de diseño

1. Se dispone de la descripción integral y los diez anexos técnicos, completos y coherentes entre sí, sin referencias a discusiones externas como sustituto de reglas implementables.
2. El diseño distingue formalmente restricciones PostgreSQL de invariantes transaccionales que debe garantizar la API, e incluye orden de migraciones y tratamiento de eliminación segura.
3. Los OpenAPI 3.1 público e interno especifican operaciones, DTO, autorización, códigos de error, idempotencia y referencias correctas a los contratos canónicos de EDH-94 y EDH-112, sin duplicarlos.
4. Los diagramas cubren flujos exitosos y fallidos, bloqueos, carreras, reintentos, limpieza de artefactos y publicación de eventos.
5. La matriz de trazabilidad relaciona cada regla con responsable, operación, tarea derivada y casos de prueba, incluyendo escenarios negativos y concurrencia.
6. Quedan identificadas dependencias y límites de propiedad entre módulo Catálogo, transporte público, contratos, inferencias, almacenamiento, seguridad y auditoría.
7. Se documentan las pruebas que deberán ejecutar las tareas de implementación con PostgreSQL, S3 compatible y RabbitMQ reales donde corresponda. La ejecución de esas pruebas no se presume completada por aprobar el diseño.
8. El cierre de EDH-82 exige revisión y aprobación de los archivos técnicos adjuntos. No exige código productivo; ese trabajo corresponde a las tareas de implementación.

## Persistencia y ciclo de vida del manifiesto de ejecución

La tabla `model_version_execution_manifests` pertenece exclusivamente al PostgreSQL de Model Catalog API, relacionada por `version_id` con `model_versions(id)` y bajo la titularidad de EDH-83. Contiene esquema versionado, runtime exacto, formato, referencia y SHA-256 del artefacto, identificadores y versiones de adaptadores. Se admite modificación únicamente mientras la versión permanece BORRADOR; una versión PUBLICADA o RETIRADA conserva un manifiesto inmutable. Publicación (EDH-88) revalida integridad y combinación registrada de runtime/artefacto/adaptadores en la transacción propia de Catálogo, sin llamadas HTTP o transferencias de archivos bajo locks. La migración `edh59-execution-manifests-migracion-referencia.sql` es aditiva y no inventa manifiestos históricos; cualquier backfill requiere evidencia. El contrato de aceptación de Inferencias exporta `executionManifest` tipado; `artifact` es transitorio y requiere equivalencia demostrada hasta su retiro coordinado. ONNX Runtime CPU es candidato sujeto a certificación real de formatos, adaptadores y opsets. Las pruebas sobre PostgreSQL real, migración, recuperación y publicación son obligatorias antes de dar la implementación por terminada.

**Anexos técnicos vigentes:** los diez de la sección 10. La descripción es la fuente normativa narrativa; los anexos complementan con contratos, diagramas y referencias de esquema y migración. Los DDL de referencia no sustituyen las migraciones versionadas ejecutables.

## Integración normativa con Metrics API — exportación y recuperación

Se conservan íntegramente todas las reglas precedentes de SemVer, borradores, publicación, retiro, manifiestos, concurrencia y seguridad. Model Catalog API es fuente de verdad de modelos y versiones, no Metrics API. Se reutiliza el outbox propietario de Catálogo publicado por EDH-93; no se crea un segundo outbox para búsqueda. Las obligaciones independientes por destino se conservan dentro del diseño de publicación de Catálogo, sin confundir el journal de exportación con la entrega de auditoría.

**Registro ordenado y atomicidad:** cada modificación efectiva de elegibilidad pública registra cambio de dominio, secuencia monotónica por agregado, posición confirmada y evento outbox en una misma transacción PostgreSQL. El protocolo de serialización de asignación de posiciones debe respetar el orden de commits y rollback; una columna IDENTITY o MAX(position) no certifica ese orden. Ninguna ruta productora puede omitir el protocolo. Conserva prioridad el orden de locks de dominio ya definido: adquirir todos los locks de dominio EDH-71 necesarios, revalidar, luego adquirir el cursor global antes de asignar secuencia/posición y confirmar las escrituras. No adquirir nuevos locks de dominio después de tomar el cursor; si cambia el conjunto, revertir y reiniciar. Todos los productores y backfills compatibles deben respetar este orden; no invertirlo.

**Antecedente de exportación técnica, NO ruta pública I10 ni endpoint autorizado por este documento:** el contrato histórico registra `GET /internal/v1/metrics-export/catalog-snapshot`; snapshotId y cursor opaco para páginas posteriores; limit predeterminado 500, máximo 1000. Entrega modelo, versión, estados canónicos, elegibilidad pública, secuencia, watermark y nextCursor. El snapshot materializado permanece estable entre páginas, incorpora versiones retiradas, no retiene transacciones abiertas durante descargas, expira explícitamente con HTTP 410 y exige identidad técnica de Metrics validada y autorización `metrics:bootstrap`, independiente de los permisos funcionales y de la identidad `tpp-admin`. No habilitar esta ruta hasta definir y probar cliente, audiencia y allowlist técnica exactos con EDH-144. Rechazar tokens de usuarios aunque posean `models.manage` o `models.moderate`. Los parámetros y DTO finales son normativos en el OpenAPI interno.

**Bootstrap y recuperación:** capturar punto de corte confirmado, materializar snapshot íntegro, descargarlo por páginas, reproducir cambios posteriores, verificar cobertura y secuencias, y certificar READY solo con evidencia de continuidad. Las estructuras se agregan mediante migraciones incrementales versionadas, backfill verificable de datos existentes y retención que proteja snapshots activos y consumidores atrasados. Validar en PostgreSQL real concurrencia, rollback, expiración, backfill e invariantes referenciales.

**Separación de métricas:** GET /api/v1/models/{modelId}/versions/{versionId}/metrics queda reservado a métricas declaradas de evaluación; las métricas operativas EDH-144 usan /usage-metrics. Los contratos de exportación no cambian los requisitos actuales de publicación ni de aceptación de inferencias.

**Entregables complementarios:** conservar esquema de referencia, OpenAPI y diagramas vigentes; añadir migraciones de journal/snapshot, procedimiento de backfill y pruebas, sin convertir anexos en segunda especificación narrativa.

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

**Anexos I10 candidatos relacionados:** A01, A03, A06, A10. **Complementos referenciados:** CT-01, CT-03, CT-05, CT-06. Son referencias editoriales, no adjuntos ya publicados.

**Principal salvedad de EDH-82:** Publicación A01 contra I02/I09/EDH-94/EDH-112; exportación técnica y QA-P09A-09 bloqueados; historial de diez anexos no normativos.

**Validaciones que impiden certificar implementación:** G01–G07 siguen abiertos; los 382 registros de control son brutos y 322 requieren normalización individual; QA-P09A-09 permanece BLOQUEADO_CLIENTE_AUDIENCIA. Las tablas y migraciones históricas no se consideran ejecutables por aprobación documental.

**Regla de liberación:** no actualizar Jira/GitHub ni distribuir adjuntos como normativos hasta autorizar el lote y comprobar referencias, consumidores de A01, contratos propietarios, y bloqueos aplicables; los hallazgos CR-01–CR-14 de R09-C y R09-D continúan trazados en el registro de auditoría. Los vínculos nuevos a proponer serán `Relates`, nunca `Blocks` por defecto.


## Conciliación final de fuentes EDH-94 — revisión para cierre I10

Se cotejaron los cinco adjuntos históricos de EDH-94 aportados para este cierre: SQL de referencia, OpenAPI de BFF, OpenAPI interno de Catálogo, diagramas y matriz de 55 pruebas. **Reglas de dominio propietarias que se mantienen:** contratos INPUT/OUTPUT independientes; `Contract` con `id`, `logicalType`, `schemaVersion`, `revision` y `definition`; `ContractSaveRequest` con `expectedRevision` (0 crear, >=1 actualizar); `ContractsResponse` con `input` y `output` nulos cuando faltan; PUT de reemplazo íntegro, no PATCH; `409 CONTRACT_MODIFIED` para revisión obsoleta; 422 validación semántica; no-op sin nueva revisión ni outbox; publicación exige ambos contratos válidos y clonación conserva versión de schema. EDH-94/96/97/98/99/100 siguen siendo propietarios de estos contratos y sus pruebas.

**Precedencia de arquitectura:** ambos OpenAPI adjuntos de EDH-94 son históricos respecto de transporte y seguridad: el público declara `SessionCookie`; el interno `X-Internal-Context`; y sus `ErrorResponse.traceId` se describen como UUID. Estos elementos no se adoptan en I10: I02/I05/I09/I10 exigen JWT Bearer validado por `tpp_security`, `models.manage` y propiedad, React `httpClient`, un FastAPI modular sin BFF/Session API autónomos y `traceId` W3C hexadecimal no nulo. No se habilitan rutas `/internal/v1` externas. **Los cinco adjuntos EDH-94 no se modifican ni se certifican compatibles como OpenAPI desplegables bajo Keycloak.** Una adaptación de contratos públicos EDH-94 requerirá decisión de su propietario.

Las 55 filas de `edh94-matriz-pruebas.csv` mantienen evidencia CI PENDIENTE; no se suman como 55 pruebas únicas ni se incluyen automáticamente en los 322 registros I10 pendientes de normalización sin conciliación individual. Esta sección no autoriza migraciones ni publicación.
