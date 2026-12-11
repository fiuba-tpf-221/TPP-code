# API — Alta de usuario mediante Keycloak

## Objetivo y alcance

Implementar EDH-2 mediante POST /api/v1/users. Solicitud CreateUserRequest: firstName,lastName,email,active,roleIds obligatorios. Crear incluso si active=false; siempre generar contraseña temporal.

## Secuencia

1. Validar autenticación, permiso y datos; verificar unicidad y roles asignables; registrar intención durable.
2. Crear usuario deshabilitado en Keycloak, con email/username según configuración EDH-22. Registrar ID confirmado antes de continuar; no atribuir automáticamente un usuario encontrado por email tras timeout sin evidencia de identidad de la operación.
3. Establecer contraseña temporal; asignar roles funcionales; habilitar únicamente si active=true y pasos previos confirmados.
4. Verificar estado, roles y Required Action; confirmar resultado y USUARIO_ALTA mediante registro local y Outbox.
5. Responder 201 Created, Location /api/v1/users/{id}, Cache-Control: no-store. DTO plano UserDetail más temporaryPassword; credentialBlocked=false, failedLoginAttempts=0, passwordChangeRequired=true. Repetición 200 OperationReplayResponse.

Si hay fallo posterior a la creación, mantener usuario deshabilitado cuando sea posible confirmar su estado; registrar parcial/incierto. No eliminar ni habilitar automáticamente ante resultado ambiguo. Email duplicado definitivo 409 EMAIL_ALREADY_EXISTS; selección inválida 400 INVALID_ROLE_SELECTION. No existe recuperación posterior de contraseña. Referencias EDH-2, EDH-22, EDH-26, EDH-44 y EDH-53.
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
## Contraseñas temporales

Reutilizar EDH-53, longitud 16, clases y alfabeto aprobados. Enviar a Keycloak mediante reset-password con temporary=true; verificar UPDATE_PASSWORD explícita cuando corresponda. Keycloak aplica la política y administra hashing; no se implementa hashing propio. Ante rechazo inequívoco de política, máximo tres intentos totales; ante timeout o resultado incierto, no regenerar. El secreto se mantiene solo en memoria durante la operación y se devuelve una sola vez en la primera respuesta exitosa con Cache-Control: no-store; no se almacena en operación, fingerprint, logs, auditoría, outbox ni trazas. Si se pierde la respuesta no se recupera; un nuevo restablecimiento requiere decisión explícita y nueva clave.

## Criterios de aceptación

Alta activa/inactiva; roles y estado verificados; email único; temporal única; idempotencia; alta parcial segura; un evento; sin fugas. Ejecutar pruebas de EDH-44 y matriz USR correspondiente, con evidencia de versión y resultado.

## Anexos

03-users-create.openapi.yaml y 07-users-create-sequence.mmd. Reutilizar P03 (EDH-25/38) y los componentes comunes EDH-26 sin duplicarlos.
