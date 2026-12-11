# API — Modificación administrativa de usuario

## Objetivo y alcance

Implementar EDH-3 mediante PUT /api/v1/users/{id}. UpdateUserRequest contiene firstName,lastName,roleIds obligatorios; representa conjunto final de atributos editables, no reemplazo del objeto Keycloak. Rechazar email, active, credenciales, IDs y otras propiedades. El email puede cambiarse por el usuario en consola nativa, no desde esta API.

## Secuencia

1. Validar identidad y permiso; rechazar Principal.subject == id (403 SELF_MODIFICATION_NOT_ALLOWED).
2. Obtener usuario y asignaciones funcionales directas; 404 USER_NOT_FOUND si no existe. Validar conjunto final y roles asignables; 400 INVALID_ROLE_SELECTION si inválidos.
3. Registrar intención y coordinar usuario/roles, revalidar precondiciones antes de escribir.
4. Actualizar nombre/apellido y calcular diferencias: retirar roles funcionales sobrantes e incorporar faltantes; preservar roles técnicos preexistentes y demás atributos. Retiro antes de alta para evitar privilegios adicionales durante una modificación parcial. Verificar conjunto final no vacío y exacto. No usar reemplazo indiscriminado de mappings.
5. Confirmar resultado con USUARIO_MODIFICACION y responder 200 UserDetail. Replay devuelve resultado confirmado sin nuevos efectos. Si el cambio queda parcial, registrar estado real y reconciliar sin conceder permisos automáticamente.

Los cambios de roles se reflejan al emitir nuevo access token; no se cierran sesiones por modificación de roles. Referencias EDH-3, EDH-26, EDH-30, EDH-46.
## Seguridad y arquitectura

Backend modular FastAPI detrás de Nginx. Todas las operaciones requieren un access token de Keycloak validado por `tpp_security` (RS256, issuer y audience, cliente y vigencia conforme EDH-25) y el permiso `users.manage`. El actor se obtiene de `Principal.subject`, nunca del cuerpo. Los IDs son strings opacos no vacíos. React consume únicamente las APIs funcionales y los endpoints OIDC/cuenta autorizados. No existen endpoints internos HTTP duplicados, repositorio local de usuarios, Session API, cookies propias ni cálculo local de asignaciones.

`KeycloakAdminClient` es el cliente HTTP asíncrono común. Usa Client Credentials de `tpp-admin`, token técnico en memoria, timeouts configurables y reintentos acotados de lecturas. No reintenta escrituras inciertas; no registra cuerpos sensibles ni Authorization. Distingue autorización funcional de errores de la cuenta técnica. No accede a las tablas de Keycloak. `UserService` aplica las reglas funcionales y DTOs explícitos. Los errores de proveedor no se trasladan directamente al cliente. Los privilegios mínimos se certifican en EDH-22 antes de habilitar operaciones.

Errores transversales de EDH-38: 400 INVALID_REQUEST; 401 AUTHENTICATION_REQUIRED/INVALID_ACCESS_TOKEN con WWW-Authenticate; 403 INSUFFICIENT_PERMISSIONS/ACCESS_DENIED; 429 RATE_LIMIT_EXCEEDED cuando aplique; 500 INTERNAL_ERROR; 503 AUTH_SERVICE_UNAVAILABLE/SERVICE_UNAVAILABLE. `ErrorResponse` contiene code, message y traceId; encabezado X-Trace-Id coincide con el traceId hexadecimal no nulo. No exponer ORM, secretos, excepciones ni datos sensibles de validación.
## Validaciones de escritura

Nombre y apellido obligatorios, trim y colapso de espacios internos antes de validar no vacío y máximo 100 caracteres. Email de alta: trim y lowercase, formato válido y máximo 254 caracteres, único; no se valida dominio. `active` de alta es booleano obligatorio (true o false). `roleIds`: al menos un identificador, sin duplicados; todos deben ser Realm Roles funcionales existentes y asignables, sin estado activo/inactivo. Rechazar roles técnicos e incompletos. No aceptar propiedades adicionales. La verificación previa de email no reemplaza la unicidad definitiva de Keycloak.
## Consistencia, idempotencia y auditoría

Exigir Idempotency-Key UUID v4; verificar identidad y permiso en cada repetición. Alcance actor y operación, fingerprint de solicitud normalizada sin secretos. Consultar registro previo antes de validar transición del usuario; clave incompatible: 409 IDEMPOTENCY_CONFLICT; ejecución en curso: 409 OPERATION_IN_PROGRESS. No repetir efectos confirmados. Resultados confirmados de modificación y baja pueden reconstruirse de registro seguro; alta/reactivación/temporal repetidas devuelven HTTP 200 con OperationReplayResponse (operationId UUID, targetId, status=COMPLETED, replayed=true, temporaryPasswordAvailable=false), nunca la contraseña ni una nueva escritura.

Coordinar concurrencia mediante PostgreSQL para los recursos afectados (email normalizado en alta; usuario en modificación/ciclo de vida; roles en alta y modificación, compartidos con eliminación de roles). El orden global y mecanismo definitivo se concilian con el diseño de operaciones administrativas y Outbox (EDH-17, paquete P07). La consola nativa no participa de estos locks; no prometer aislamiento frente a cambios externos.

Validar precondiciones antes de efectos; persistir intención durable antes de invocar escrituras externas; registrar cada paso confirmado, targetId y estado observado, sin secretos. Estados PENDING, IN_PROGRESS, COMPLETED, FAILED, PARTIAL y RECONCILIATION_REQUIRED. Confirmar resultado local y evento Outbox en una misma transacción PostgreSQL. No hay transacción distribuida con Keycloak; no prometer rollback de credenciales o cambios externos. Ante fallo previo a efectos: 503 si dependencia indisponible o error funcional según causa; si existen efectos parciales o incertidumbre: 500 OPERATION_PARTIALLY_COMPLETED con operationId. Reconciliar únicamente pasos seguros; no regenerar contraseñas, conceder privilegios ni habilitar cuentas automáticamente ante incertidumbre. Una operación cuyo resultado fue confirmado no se repite por fallos posteriores de observabilidad.

Auditoría propia: actor funcional sub, usuario afectado, operación, estado anterior/posterior cuando exista, roles pertinentes, resultado, operationId y traceId. Un evento funcional por acción confirmada; parciales/inciertos según EDH-16/17. Rechazos sin efectos no generan eventos funcionales de modificación. Nunca incluir contraseña, token, hash ni secreto. Las representaciones de Admin Events de Keycloak no duplican la auditoría funcional.

## Criterios de aceptación

PUT completo; restricciones de autooperación y campos; conjunto final válido; roles técnicos preservados; concurrencia; idempotencia y parcial; auditoría sin secretos. Ejecutar pruebas de EDH-46 y matriz USR correspondiente, con evidencia de versión y resultado.

## Anexos

04-users-update.openapi.yaml y 08-users-update-sequence.mmd. Reutilizar P03 (EDH-25/38) y los componentes comunes EDH-26 sin duplicarlos.
