# API — Baja, reactivación y contraseña temporal mediante Keycloak

## Objetivo y alcance

Implementar EDH-4 y EDH-9 mediante tres operaciones POST sin cuerpo; todas exigen id opaco e Idempotency-Key. Rechazar autooperación (403 SELF_MODIFICATION_NOT_ALLOWED) y usuario inexistente (404 USER_NOT_FOUND). La baja preserva identidad, roles, datos, historial y trabajos ML previamente aceptados. No eliminar físicamente usuarios.

## Baja — POST /api/v1/users/{id}/deactivate

Para nueva intención exigir usuario activo; de lo contrario 409 USER_ALREADY_INACTIVE. Registrar intención, establecer enabled=false, cerrar todas las sesiones mediante Admin API, verificar y confirmar USUARIO_BAJA. 200 UserStatusResponse {id,active:false}. Si falla cierre de sesiones no rehabilitar; registrar parcial. JWT ya emitidos pueden seguir válidos hasta exp más cinco segundos de tolerancia; no prometer revocación instantánea.

## Reactivación — POST /api/v1/users/{id}/reactivate

Para nueva intención exigir usuario inactivo; de lo contrario 409 USER_ALREADY_ACTIVE. Registrar intención; generar y establecer credencial temporal; limpiar Attack Detection; cerrar todas las sesiones; habilitar al final solo con pasos previos confirmados; verificar estado final. 200 TemporaryPasswordResponse con active=true, credentialBlocked=false, failedLoginAttempts=0, passwordChangeRequired=true y temporaryPassword. Un único evento USUARIO_REACTIVACION (no emitir USUARIO_PASSWORD_TEMPORAL adicional). Ante fallo previo a habilitar, mantener deshabilitado cuando sea confirmable; ante resultado incierto reconciliar.

## Restablecimiento — POST /api/v1/users/{id}/temporary-password

Admite activo o inactivo. Registrar intención; sustituir credencial mediante reset-password temporal; limpiar bloqueo/intentos; cerrar sesiones; conservar enabled y roles, verificar y registrar USUARIO_PASSWORD_TEMPORAL. 200 TemporaryPasswordResponse con active original y mismos indicadores de credencial que reactivación. La contraseña anterior no permite futuros logins; inactivo no puede iniciar sesión. No restablecer automáticamente si el resultado es incierto.

Las repeticiones de reactivación y temporal retornan 200 OperationReplayResponse, no el DTO con secreto; baja repetida devuelve resultado confirmado. Los errores de transición aplican a nuevas intenciones, no replays. Referencias EDH-4, EDH-9, EDH-26, EDH-47 y EDH-53.
## Seguridad y arquitectura

Backend modular FastAPI detrás de Nginx. Todas las operaciones requieren un access token de Keycloak validado por `tpp_security` (RS256, issuer y audience, cliente y vigencia conforme EDH-25) y el permiso `users.manage`. El actor se obtiene de `Principal.subject`, nunca del cuerpo. Los IDs son strings opacos no vacíos. React consume únicamente las APIs funcionales y los endpoints OIDC/cuenta autorizados. No existen endpoints internos HTTP duplicados, repositorio local de usuarios, Session API, cookies propias ni cálculo local de asignaciones.

`KeycloakAdminClient` es el cliente HTTP asíncrono común. Usa Client Credentials de `tpp-admin`, token técnico en memoria, timeouts configurables y reintentos acotados de lecturas. No reintenta escrituras inciertas; no registra cuerpos sensibles ni Authorization. Distingue autorización funcional de errores de la cuenta técnica. No accede a las tablas de Keycloak. `UserService` aplica las reglas funcionales y DTOs explícitos. Los errores de proveedor no se trasladan directamente al cliente. Los privilegios mínimos se certifican en EDH-22 antes de habilitar operaciones.

Errores transversales de EDH-38: 400 INVALID_REQUEST; 401 AUTHENTICATION_REQUIRED/INVALID_ACCESS_TOKEN con WWW-Authenticate; 403 INSUFFICIENT_PERMISSIONS/ACCESS_DENIED; 429 RATE_LIMIT_EXCEEDED cuando aplique; 500 INTERNAL_ERROR; 503 AUTH_SERVICE_UNAVAILABLE/SERVICE_UNAVAILABLE. `ErrorResponse` contiene code, message y traceId; encabezado X-Trace-Id coincide con el traceId hexadecimal no nulo. No exponer ORM, secretos, excepciones ni datos sensibles de validación.
## Consistencia, idempotencia y auditoría

Exigir Idempotency-Key UUID v4; verificar identidad y permiso en cada repetición. Alcance actor y operación, fingerprint de solicitud normalizada sin secretos. Consultar registro previo antes de validar transición del usuario; clave incompatible: 409 IDEMPOTENCY_CONFLICT; ejecución en curso: 409 OPERATION_IN_PROGRESS. No repetir efectos confirmados. Resultados confirmados de modificación y baja pueden reconstruirse de registro seguro; alta/reactivación/temporal repetidas devuelven HTTP 200 con OperationReplayResponse (operationId UUID, targetId, status=COMPLETED, replayed=true, temporaryPasswordAvailable=false), nunca la contraseña ni una nueva escritura.

Coordinar concurrencia mediante PostgreSQL para los recursos afectados (email normalizado en alta; usuario en modificación/ciclo de vida; roles en alta y modificación, compartidos con eliminación de roles). El orden global y mecanismo definitivo se concilian con el diseño de operaciones administrativas y Outbox (EDH-17, paquete P07). La consola nativa no participa de estos locks; no prometer aislamiento frente a cambios externos.

Validar precondiciones antes de efectos; persistir intención durable antes de invocar escrituras externas; registrar cada paso confirmado, targetId y estado observado, sin secretos. Estados PENDING, IN_PROGRESS, COMPLETED, FAILED, PARTIAL y RECONCILIATION_REQUIRED. Confirmar resultado local y evento Outbox en una misma transacción PostgreSQL. No hay transacción distribuida con Keycloak; no prometer rollback de credenciales o cambios externos. Ante fallo previo a efectos: 503 si dependencia indisponible o error funcional según causa; si existen efectos parciales o incertidumbre: 500 OPERATION_PARTIALLY_COMPLETED con operationId. Reconciliar únicamente pasos seguros; no regenerar contraseñas, conceder privilegios ni habilitar cuentas automáticamente ante incertidumbre. Una operación cuyo resultado fue confirmado no se repite por fallos posteriores de observabilidad.

Auditoría propia: actor funcional sub, usuario afectado, operación, estado anterior/posterior cuando exista, roles pertinentes, resultado, operationId y traceId. Un evento funcional por acción confirmada; parciales/inciertos según EDH-16/17. Rechazos sin efectos no generan eventos funcionales de modificación. Nunca incluir contraseña, token, hash ni secreto. Las representaciones de Admin Events de Keycloak no duplican la auditoría funcional.
## Contraseñas temporales

Reutilizar EDH-53, longitud 16, clases y alfabeto aprobados. Enviar a Keycloak mediante reset-password con temporary=true; verificar UPDATE_PASSWORD explícita cuando corresponda. Keycloak aplica la política y administra hashing; no se implementa hashing propio. Ante rechazo inequívoco de política, máximo tres intentos totales; ante timeout o resultado incierto, no regenerar. El secreto se mantiene solo en memoria durante la operación y se devuelve una sola vez en la primera respuesta exitosa con Cache-Control: no-store; no se almacena en operación, fingerprint, logs, auditoría, outbox ni trazas. Si se pierde la respuesta no se recupera; un nuevo restablecimiento requiere decisión explícita y nueva clave.

## Criterios de aceptación

Baja lógica, cierre de sesiones, reactivación segura y temporal para activo/inactivo; precondiciones y autooperación; replay sin secreto; fallo parcial seguro; eventos únicos. Ejecutar pruebas de EDH-47 y matriz USR correspondiente, con evidencia de versión y resultado.

## Anexos

05-users-lifecycle.openapi.yaml y 09-users-deactivate-sequence.mmd, 10-users-reactivate-sequence.mmd, 11-users-temporary-password-sequence.mmd. Reutilizar P03 (EDH-25/38) y los componentes comunes EDH-26 sin duplicarlos.
