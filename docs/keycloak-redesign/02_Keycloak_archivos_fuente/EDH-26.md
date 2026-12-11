# API — Consulta y detalle administrativo de usuarios

## Objetivo y alcance

Implementar consulta paginada, detalle administrativo y lookup de roles funcionales sobre Keycloak. Referencias funcionales EDH-5 y EDH-3; arquitectura EDH-21, configuración EDH-22, seguridad EDH-25 y contratos EDH-38.

## Endpoints

- GET /api/v1/users: UserPage.
- GET /api/v1/users/{id}: UserDetail; se permite consultar al propio usuario; 404 USER_NOT_FOUND si no existe.
- GET /api/v1/roles/options: lista de RoleOption (id, name) sin active; compartido con EDH-30, no exige roles.manage.

## Consulta

Filtros email (máximo 254), firstName y lastName (máximo 100), coincidencia parcial case-insensitive; active y credentialBlocked booleanos; roleIds repetidos en query (form/explode), OR entre roles y AND entre filtros. Sin roleIds no se filtra por roles. Permitir únicamente parámetros reconocidos y roles funcionales. Ordenables email, firstName, lastName, active, credentialBlocked; por defecto email ASC, desempate id ASC, sortDirection ASC/DESC. No ordenar por roles. page base 1 default 1, pageSize 1..100 default 20. Filtrar y ordenar antes de paginar, totalPages=ceil(totalItems/pageSize), página fuera de rango o sin coincidencias 200 items=[].

Recuperar candidatos de Keycloak por páginas; comprobar el límite configurable inicial 1000 mediante detección de un candidato adicional, antes de devolver resultados. Usar filtros nativos solo si no excluyen coincidencias válidas. Excluir cuentas de servicio técnicas del conjunto funcional; completar roles directos y estados Attack Detection; no inventar valores ni truncar resultados. Si supera límite, 400 QUERY_SCOPE_TOO_BROAD; si no se obtiene información requerida, 503. No mantener proyección local de usuarios. El rendimiento, consistencia frente a cambios concurrentes y límites se prueban en EDH-45.

## DTOs

UserListItem: id, firstName, lastName, email, active (enabled), credentialBlocked (bloqueo temporal), roles (id,name). UserDetail agrega failedLoginAttempts no negativo y passwordChangeRequired (UPDATE_PASSWORD explícito, no inferir por vencimiento). UserPage: items y pagination(page,pageSize,totalItems,totalPages). RoleOption comparte UserRole. Los roles son funcionales directos, no composites efectivos ni roles técnicos. Si el proveedor devuelve estado incoherente, no inventar valores.

Las lecturas no modifican datos ni generan auditoría funcional u Outbox.
## Seguridad y arquitectura

Backend modular FastAPI detrás de Nginx. Todas las operaciones requieren un access token de Keycloak validado por `tpp_security` (RS256, issuer y audience, cliente y vigencia conforme EDH-25) y el permiso `users.manage`. El actor se obtiene de `Principal.subject`, nunca del cuerpo. Los IDs son strings opacos no vacíos. React consume únicamente las APIs funcionales y los endpoints OIDC/cuenta autorizados. No existen endpoints internos HTTP duplicados, repositorio local de usuarios, Session API, cookies propias ni cálculo local de asignaciones.

`KeycloakAdminClient` es el cliente HTTP asíncrono común. Usa Client Credentials de `tpp-admin`, token técnico en memoria, timeouts configurables y reintentos acotados de lecturas. No reintenta escrituras inciertas; no registra cuerpos sensibles ni Authorization. Distingue autorización funcional de errores de la cuenta técnica. No accede a las tablas de Keycloak. `UserService` aplica las reglas funcionales y DTOs explícitos. Los errores de proveedor no se trasladan directamente al cliente. Los privilegios mínimos se certifican en EDH-22 antes de habilitar operaciones.

Errores transversales de EDH-38: 400 INVALID_REQUEST; 401 AUTHENTICATION_REQUIRED/INVALID_ACCESS_TOKEN con WWW-Authenticate; 403 INSUFFICIENT_PERMISSIONS/ACCESS_DENIED; 429 RATE_LIMIT_EXCEEDED cuando aplique; 500 INTERNAL_ERROR; 503 AUTH_SERVICE_UNAVAILABLE/SERVICE_UNAVAILABLE. `ErrorResponse` contiene code, message y traceId; encabezado X-Trace-Id coincide con el traceId hexadecimal no nulo. No exponer ORM, secretos, excepciones ni datos sensibles de validación.

## Criterios de aceptación

Filtros y estados correctos; paginación completa sin truncamiento; detalle propio permitido; opciones funcionales; errores 400/404/503; sin mutaciones ni auditoría funcional. Ejecutar pruebas de EDH-45 y matriz USR correspondiente, con evidencia de versión y resultado.

## Anexos

01-users-common.openapi.yaml, 02-users-query.openapi.yaml y 06-users-query-sequence.mmd. Reutilizar P03 (EDH-25/38) y los componentes comunes EDH-26 sin duplicarlos.
