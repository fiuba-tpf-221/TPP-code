# EDH-14 — Modelo lógico de roles, permisos y módulos en Keycloak

## Objetivo y alcance
Definir el modelo lógico de identidad y autorización funcional de US-06 y US-07. Keycloak es la única fuente de verdad de roles, asignaciones y composiciones. No implementar tablas propias `rol`, `usuario_rol`, `modulo`, `permiso` o `rol_permiso`, ni proyecciones persistentes para consulta. La coordinación y auditoría de escrituras se mantienen en PostgreSQL según EDH-17, EDH-21 y el contrato de operaciones administrativas.

## Entidades y relaciones
| Entidad | Representación | Identidad y propiedades |
|---|---|---|
| Usuario | Usuario nativo Keycloak | sub estable; enabled es estado del usuario, no del rol |
| Rol funcional | Realm Role | id nativo opaco, name normalizado único e inmutable (máx. 100), description obligatoria (máx. 100), atributos tpp.functional=["true"], tpp.protected cuando corresponda |
| Permiso | Client Role del cliente tpp-api | id nativo opaco, code estable, description, module |
| Módulo | Metadatos versionados del catálogo | code estable, name, description, displayOrder; sin UUID de persistencia |

- Usuario: uno o más roles funcionales asignados directamente; cada rol puede tener cero o más usuarios, incluyendo inactivos.
- Rol: cero o más Client Roles de tpp-api directamente asociados; un permiso puede integrar múltiples roles. Un rol vacío puede no ser composite.
- Cada permiso pertenece a exactamente un módulo. No hay estados de activación para roles, permisos ni módulos.
- No se permiten grupos como mecanismo de asignación funcional, composiciones Realm Role a Realm Role, permisos técnicos en composiciones funcionales ni asignaciones directas de Client Roles funcionales a usuarios.
- Los ids nativos no se normalizan ni se exige formato UUID. Los códigos y nombres no reemplazan los ids para operar sobre recursos.

## Catálogo
Fuente única: EDH-22, 02-permissions-catalog.json. Módulos ADMINISTRACION (users.manage, roles.manage, audit.view, system.view), MODELOS (categories.manage, models.manage, models.moderate), PREDICCION (predictions.use). Los metadatos descriptivos de módulo deben completarse en esa fuente antes de publicar el catálogo; no duplicarlos en React ni en RoleService. Los identificadores de permisos se resuelven contra el cliente tpp-api de cada instalación. Sin ABM de permisos o módulos.

## Roles iniciales y protección
administrador contiene todos los permisos y se identifica también por nombre reservado; no se modifica ni elimina desde la aplicación. analista inicia con models.manage y predictions.use; operador con predictions.use; consulta sin permisos. Las composiciones de los tres roles no protegidos son iniciales y no deben restaurarse en actualizaciones posteriores. El administrador funcional no es administrador técnico de Keycloak. No agregar reglas de conservación de un usuario administrador activo no previstas en US-07.

## Reglas de consistencia
La aplicación valida unicidad de nombre tras trim y colapso de espacios internos, sin distinguir mayúsculas/minúsculas, contra roles funcionales y técnicos reservados/existentes. El nombre no puede editarse. Se preservan asignaciones técnicas ajenas al modelo. Los roles creados parcialmente no son asignables ni se ofrecen como opciones hasta verificar composición y completar registro durable. Si se observa una composición no admitida o catálogo incoherente, reportar error y no corregir silenciosamente. Los contadores son derivados, nunca persistidos como fuente de verdad. userCount cuenta usuarios directamente asignados activos e inactivos; permissionCount cuenta permisos funcionales directamente asociados, sin duplicados. La eliminación solo se permite para un rol no protegido, sin usuarios, grupos ni composiciones entrantes dependientes, con coordinación concurrente respecto de EDH-26 a EDH-29.

## Autorización efectiva
Keycloak emite los permisos efectivos como unión de composiciones de roles asignados; la API usa resource_access.tpp-api.roles según EDH-25. El token anterior conserva sus permisos hasta renovación/vencimiento conforme a la vigencia y tolerancia configuradas. No se calcula un snapshot local ni se requiere nuevo login para reflejar cambios. Roles sin permisos pueden acceder a funciones autenticadas sin permiso específico.

## Criterios de aceptación
1. No existen repositorios funcionales propios de roles o permisos.
2. Roles funcionales se distinguen de técnicos incluso sin composiciones.
3. Catálogo versionado y permisos nativos coinciden; módulos solo agrupan.
4. Usuarios funcionales tienen al menos un rol y las asignaciones respetan el modelo.
5. No se admiten permisos directos, grupos ni jerarquías funcionales.
6. Administrador protegido tiene todos los permisos y no puede modificarse/eliminarse.
7. Conteos y composiciones son consistentes y los permisos se actualizan con nuevos tokens.
8. Las dependencias y operaciones incompletas impiden asignaciones/eliminaciones no autorizadas.
9. Pruebas de EDH-48 y EDH-22 aportan evidencia de integración real.

## Referencias y anexo
EDH-7, EDH-8, EDH-21, EDH-22, EDH-25, EDH-26 a EDH-30, EDH-48. Anexo: 01-role-permission-model.mmd (modelo lógico, no esquema físico). La especificación de operaciones durables y auditoría es transversal; no crear un segundo mecanismo.
