# EDH-30 — API de gestión administrativa de roles mediante Keycloak

## Objetivo
Implementar las operaciones de consulta, detalle, alta, modificación, eliminación y consulta del catálogo de permisos de US-07 en el backend modular FastAPI. Keycloak es fuente de verdad; no se implementan endpoints internos equivalentes, sesiones propias, tablas de roles ni mocks operativos.

## Seguridad y contrato común
Todas las seis operaciones propias requieren Bearer JWT válido y roles.manage mediante tpp_security. Aplicar EDH-25 y EDH-38; no confiar en el frontend ni en nombres de Realm Roles. Los tres métodos de escritura requieren Idempotency-Key UUID v4. X-Trace-Id se devuelve en todas las respuestas; 401 incluye WWW-Authenticate. Los errores no exponen representaciones internas de Keycloak. GET /api/v1/roles/options pertenece a EDH-26, exige users.manage y reutiliza RoleOption (id, name); no duplicar el endpoint ni exigir roles.manage adicional. El servicio compartido que obtiene opciones solo devuelve roles funcionales completos y disponibles.

## Endpoints y DTOs
| Método | Ruta | Éxito |
|---|---|---|
| GET | /api/v1/roles | 200 RolePage |
| GET | /api/v1/roles/{id} | 200 RoleDetail |
| GET | /api/v1/permissions | 200 array PermissionModuleOption |
| POST | /api/v1/roles | 201 RoleDetail; replay 200 |
| PUT | /api/v1/roles/{id} | 200 RoleDetail o confirmación de replay |
| DELETE | /api/v1/roles/{id} | 204 sin cuerpo, incluso replay confirmado |

RoleListItem: id, name, description, protected, userCount, permissionCount. RoleDetail: mismos campos más permissions. Permission: id, code, description, module (código). PermissionModuleOption: code, name, description, displayOrder, permissions (colección Permission). RolePage: items y pagination (page, pageSize, totalItems, totalPages). Los DTOs son cerrados; ids nativos no vacíos y opacos; contadores no negativos; permissionCount coincide con permisos funcionales distintos. No se expone active de roles, permisos o módulos. Los ids de permisos deben resolverse dinámicamente contra tpp-api. No entregar entidades ORM ni datos técnicos del proveedor.

## Consulta y detalle
GET roles: filtros name y description parciales, case-insensitive, trim, AND; longitud máxima 100. page base 1, default 1; pageSize 1–100, default 20. sortBy permitido: name, description, userCount, permissionCount; sortDirection ASC/DESC; default name ASC y desempate id ASC. Consultar roles candidatos, identificar funcionales completos, filtrar y calcular contadores, ordenar y paginar. No usar paginado previo del proveedor como paginado funcional final. Límite configurable inicial 1000 candidatos, devolver 400 QUERY_SCOPE_TOO_BROAD si no puede procesarse conjunto completo; no truncar silenciosamente. Las páginas fuera de rango y consultas vacías devuelven 200 con items vacío. El límite se certifica mediante pruebas de rendimiento. userCount incluye usuarios inactivos y solo asignaciones directas; permissionCount cuenta composiciones funcionales directas. GET detalle: rol protegido consultable; rol no funcional o inexistente 404. Composiciones inesperadas, conteos no certificables o catálogo incoherente deben informarse como error técnico, no ocultarse. No mantener proyección local.

## Catálogo
GET permissions: devolver tres módulos del catálogo EDH-22, ordenados por displayOrder, con sus ocho permisos, resolviendo ids de Keycloak. Incluir descripciones de módulo a partir del catálogo canónico (completar metadatos antes de habilitar). No devolver una respuesta parcial si faltan permisos o metadatos; 500 por configuración inválida o 503 por dependencia no disponible. El catálogo no es ABM. Las consultas no generan auditoría funcional.

## Alta
POST body cerrado: name, description, permissionIds, todos obligatorios. name trim y colapso de espacios internos, no vacío tras normalizar y máximo 100; description trim, no vacía, máximo 100; permissionIds lista sin duplicados de cero o más ids permitidos. [] válido; ausencia/null inválidos. Validar nombre contra todos los roles existentes y reservados sin distinguir mayúsculas/minúsculas. Validar selección contra catálogo y cliente tpp-api, sin grupos ni jerarquías. Registrar intención durable antes de efectos externos, coordinar nombre normalizado, crear Realm Role inicialmente no asignable, registrar id, asociar composiciones, verificar y hacer disponible solo cuando configuración y registro local estén completos. El rol sin permisos sigue siendo funcional. Confirmar registro y Outbox ROL_ALTA en transacción local. 201 RoleDetail; Location /api/v1/roles/{id}. Si hay efectos parciales, conservar estado observado e impedir asignación hasta resolución; compensación solo si identidad, propiedad de la creación y ausencia de dependencias son verificables. No eliminar recursos ajenos.

## Modificación
PUT body cerrado: description y permissionIds obligatorios, conjunto final deseado; nombre inmutable, no aceptar active, protected, contadores ni otros atributos. Adquirir coordinación por id, revalidar existencia, protección, catálogo y estado actual. Registrar snapshot anterior e intención; retirar composiciones sobrantes primero, agregar nuevas después, actualizar descripción y verificar composición y estado final. Confirmar registro y ROL_MODIFICACION en Outbox local. 200 RoleDetail. No modificar administrador protegido ni relaciones técnicas externas. Ante fallo parcial o incierto registrar pasos y estado real; no restaurar privilegios automáticamente sin autorización clara. Los tokens vigentes no cambian retroactivamente; cambios se reflejan en el próximo token.

## Eliminación
DELETE sin cuerpo; autenticar y autorizar, resolver replay antes de comprobar existencia; coordinar id y revalidar rol funcional, protección, usuarios directamente asignados (incluidos inactivos), grupos y composiciones entrantes. No confiar en el contador de la grilla ni asumir inexistencia de dependencias si no se puede comprobar. Capturar valores y composición para auditoría, registrar intención, eliminar por id, verificar ausencia y confirmar registro + ROL_ELIMINACION local. 204 sin cuerpo. Si se repite con la misma clave y solicitud equivalente tras confirmación, 204 sin repetir efectos. Otra clave sobre id inexistente: 404. Un resultado incierto requiere reconciliación, no repetición ciega.

## Idempotencia y concurrencia
Reutilizar registro durable de EDH-21/38 y la infraestructura administrativa de usuarios. Alcance por actor y operación; huella de solicitud normalizada; misma clave incompatible 409 IDEMPOTENCY_CONFLICT; en curso 409 OPERATION_IN_PROGRESS. Cada replay revalida JWT y permiso. POST repetido 200 y PUT repetido 200 con resultado original seguro o confirmación durable OperationReplayResponse si no puede reconstruirse; no presentar estado posterior como resultado original. El schema candidato reutiliza el DTO de EDH-26, incluido temporaryPasswordAvailable=false sin semántica para roles; se generalizará en el contrato de operaciones durables antes de congelar consumidores. DELETE replay confirmado 204. El registro no es un repositorio de roles. La coordinación usa claves comunes de nombre normalizado de rol e id de rol con UserService; asignación y eliminación del mismo rol deben excluirse; adquirir recursos en orden global determinista. Las operaciones deben consultar y revalidar dentro de la exclusión. Los detalles físicos, recuperación y retención se establecen en el contrato transversal de operaciones administrativas. No garantizar aislamiento respecto de cambios directos en consola técnica Keycloak.

## KeycloakAdminClient
Ampliar cliente compartido de usuarios, con Client Credentials de tpp-admin, secreto protegido, token en memoria, timeouts configurables, lecturas con reintentos acotados y escrituras sin repetición ciega. Interfaces lógicas: list_realm_roles, get_role_by_id, create_realm_role, update_role, get_role_composites, add_role_composites, remove_role_composites, list_role_users, get_client_roles, check_role_dependencies, delete_role. Resolver UUID interno del cliente por clientId tpp-api. Certificar endpoints y paginación del proveedor, usuarios directos/inactivos, grupos y composiciones entrantes, permisos mínimos técnicos y comportamiento ante fallos en versión efectiva de Keycloak. No conceder automáticamente realm-admin o manage-realm. Si no se puede verificar una dependencia, rechazar eliminación sin efectos. Errores técnicos de cuenta de servicio no equivalen a falta de permiso funcional del actor.

## Errores
| HTTP | Códigos |
|---|---|
| 400 | INVALID_REQUEST; QUERY_SCOPE_TOO_BROAD (listado) |
| 401 | AUTHENTICATION_REQUIRED, INVALID_ACCESS_TOKEN |
| 403 | INSUFFICIENT_PERMISSIONS, ACCESS_DENIED |
| 404 | ROLE_NOT_FOUND |
| 409 | ROLE_NAME_ALREADY_EXISTS, PROTECTED_ROLE, ROLE_HAS_ASSIGNED_USERS, PERMISSION_NOT_ASSIGNABLE, ROLE_HAS_DEPENDENCIES, IDEMPOTENCY_CONFLICT, OPERATION_IN_PROGRESS según operación |
| 429 | RATE_LIMIT_EXCEEDED |
| 500 | INTERNAL_ERROR, OPERATION_PARTIALLY_COMPLETED (incluye operationId cuando hay efectos parciales/inciertos) |
| 503 | AUTH_SERVICE_UNAVAILABLE, SERVICE_UNAVAILABLE antes de efectos |

## Auditoría y resiliencia
Registrar actor sub, id del rol afectado, snapshots anterior/posterior según caso, permisos, operationId, traceId y resultado. Los eventos propios ROL_ALTA, ROL_MODIFICACION y ROL_ELIMINACION se publican mediante Outbox confirmado junto con registro durable en transacción PostgreSQL local; no afirmar atomicidad con Keycloak. Consultas y rechazos previos a efectos no generan evento funcional; resultados parciales/inciertos sí según contrato de auditoría. No duplicar eventos administrativos nativos como auditoría funcional. Reconciliar efectos observables sin repetir acciones sensibles ni conceder privilegios sin autorización clara. No exponer secretos ni tokens en logs, trazas, eventos o respuestas.

## Criterios de aceptación
1. Seis operaciones documentadas y protegidas; options reutiliza EDH-26 con users.manage.
2. Roles técnicos e incompletos no son asignables; roles vacíos válidos.
3. DTOs, filtros, orden y paginación cumplen el contrato; límites sin truncado.
4. Catálogo único completo con ids dinámicos y metadatos de módulos.
5. Alta valida unicidad, campos obligatorios y permisos; roles iniciales no protegidos pueden cambiar.
6. PUT modifica descripción y conjunto final sin cambiar nombre ni conceder permisos técnicos.
7. Administrador protegido consultable y no modificable/eliminable.
8. DELETE verifica dependencias reales e incluye usuarios inactivos.
9. Exclusión compartida entre asignación y eliminación; sin depender de bloqueos de proceso local.
10. Replays autorizados no duplican efectos ni auditoría; 204 no tiene cuerpo.
11. Operaciones parciales trazables y reconciliables; no atomicidad distribuida ficticia.
12. Cambios de permisos efectivos en nuevos tokens; pruebas reales de Keycloak.
13. Errores y trazabilidad cumplen EDH-38; sin secretos.
14. EDH-48 ejecutado con evidencia y límites/capacidades del proveedor certificados.

## Referencias y anexos
EDH-7, EDH-8, EDH-14, EDH-16, EDH-17, EDH-21, EDH-22, EDH-25, EDH-26 a EDH-29, EDH-38 y EDH-48. Anexos 02-roles.openapi.yaml, 03-roles-query-sequence.mmd, 04-roles-create-sequence.mmd, 05-roles-update-sequence.mmd, 06-roles-delete-sequence.mmd, 07-role-concurrency-sequence.mmd. El OpenAPI es candidato hasta conciliar metadatos, replay y coordinación y validar integración real.
