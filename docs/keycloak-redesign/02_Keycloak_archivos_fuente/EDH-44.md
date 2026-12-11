# Pruebas — Alta de usuario mediante Keycloak

## Objetivo

Verificar EDH-27 en pruebas unitarias, de contrato e integración real. Referencias EDH-21, EDH-22, EDH-25, EDH-38, EDH-43, EDH-53, EDH-16 y EDH-17 según corresponda. No utilizar mocks como evidencia de integración.

## Preparación

Entorno Docker Compose aislado con Keycloak real, PostgreSQL y RabbitMQ para operaciones auditables. Preparar actor autorizado users.manage, actor sin permiso, usuario objetivo distinto, usuarios activos/inactivos y bloqueados, roles funcionales múltiples y cuenta técnica. Registrar versiones, estado inicial y claves idempotentes por caso. Usar tokens reales para integración y fixtures controlados para pruebas unitarias. No imprimir tokens o contraseñas.

## Escenarios de aceptación

- **USR-01 — Alta activa válida:** 201; usuario habilitado, roles correctos, temporal y acción UPDATE_PASSWORD; un evento USUARIO_ALTA.
- **USR-02 — Alta inicialmente inactiva:** 201; enabled=false, temporal generada; login denegado.
- **USR-03 — Normalización nombre y apellido:** Trim y colapso; longitud evaluada después de normalizar.
- **USR-04 — Email normalizado y dominio libre:** 201 para email válido de dominio no registrado; trim y lowercase.
- **USR-05 — Email duplicado incluso con distinta capitalización:** 409 EMAIL_ALREADY_EXISTS; sin nuevo usuario ni evento funcional.
- **USR-06 — Email inválido o nombre vacío/longitud excesiva:** 400 INVALID_REQUEST; sin efectos.
- **USR-07 — Roles vacíos, inexistentes, duplicados o técnicos:** 400; sin efectos.
- **USR-08 — Falla tras crear usuario deshabilitado:** 500 parcial con operationId; usuario no habilitado si estado confirmable; reconciliar.
- **USR-09 — Idempotencia concurrente de alta:** Una intención; ningún segundo usuario; 409 si en curso o clave incompatible.
- **USR-35 — Seguridad y ausencia de fugas:** 401/403 sin efectos; ningún secreto en logs, eventos ni almacenamiento; 503 antes de efectos si dependencia indisponible.
- **USR-36 — Alta con campos adicionales prohibidos:** 400; no aceptar credenciales ni atributos internos.
- **USR-40 — Repetición de alta sin reexposición de contraseña:** 200 OperationReplayResponse; no nueva credencial.
- **USR-43 — Rechazo inequívoco de política de contraseña:** Regenerar hasta tres intentos totales; nunca devolver secreto rechazado.
- **USR-44 — Resultado incierto de escritura de credencial:** 500 parcial/indeterminado; no regenerar automáticamente; operationId.

## Controles complementarios

Verificar también login con temporal y Required Action, y que la contraseña no se exponga en consultas posteriores. Ejecutar prueba de pérdida de respuesta y repetición; no registrar el valor de prueba en evidencia.

Para cada escenario, validar código HTTP, schema OpenAPI y X-Trace-Id; en errores 401 verificar WWW-Authenticate. Para escrituras comprobar Keycloak mediante API autorizada, registro durable y Outbox (commit local, sin asumir rollback distribuido). Verificar eventos consumidos idempotentemente cuando corresponda. Simular interrupciones controladas antes y después de efectos; verificar que no se repitan acciones sensibles. Revisar logs, tracing y mensajes sin secretos. Para lecturas comprobar ausencia de mutaciones y eventos funcionales.

## Evidencias y cierre

Registrar precondiciones, procedimiento, resultado esperado/obtenido, estado, evidencia sanitizada, commit SHA y versiones. Todos los escenarios críticos deben aprobar; documentar fallos y pendientes sin contabilizarlos como exitosos. Ejecutar la matriz compartida 13-users-validation-matrix.csv filtrando esta tarjeta; la matriz es una especificación, no evidencia de ejecución.
