# Pruebas — Baja, reactivación y contraseña temporal mediante Keycloak

## Objetivo

Verificar EDH-29 en pruebas unitarias, de contrato e integración real. Referencias EDH-21, EDH-22, EDH-25, EDH-38, EDH-43, EDH-53, EDH-16 y EDH-17 según corresponda. No utilizar mocks como evidencia de integración.

## Preparación

Entorno Docker Compose aislado con Keycloak real, PostgreSQL y RabbitMQ para operaciones auditables. Preparar actor autorizado users.manage, actor sin permiso, usuario objetivo distinto, usuarios activos/inactivos y bloqueados, roles funcionales múltiples y cuenta técnica. Registrar versiones, estado inicial y claves idempotentes por caso. Usar tokens reales para integración y fixtures controlados para pruebas unitarias. No imprimir tokens o contraseñas.

## Escenarios de aceptación

- **USR-26 — Baja válida con sesiones:** 200 active=false; sesiones cerradas; recursos y roles preservados.
- **USR-27 — Baja de usuario inactivo:** 409 USER_ALREADY_INACTIVE para nueva intención.
- **USR-28 — Reactivación válida:** 200; temporal, bloqueo limpio, sesiones cerradas, habilitar al final; un evento.
- **USR-29 — Reactivación de usuario activo:** 409 USER_ALREADY_ACTIVE para nueva intención.
- **USR-30 — Restablecer temporal en activo e inactivo:** 200; enabled preservado, bloqueo limpio, acción requerida, sesiones cerradas.
- **USR-31 — Autooperación baja/reactivación/temporal:** 403 SELF_MODIFICATION_NOT_ALLOWED; sin efectos.
- **USR-32 — Usuario inexistente en ciclo de vida:** 404 USER_NOT_FOUND.
- **USR-33 — Falla cierre de sesiones tras baja:** 500 parcial; nunca rehabilitar; registrar y reconciliar.
- **USR-34 — Falla reactivación antes de habilitar:** 500 parcial; mantener deshabilitado si confirmable.
- **USR-35 — Seguridad y ausencia de fugas:** 401/403 sin efectos; ningún secreto en logs, eventos ni almacenamiento; 503 antes de efectos si dependencia indisponible.
- **USR-41 — Repetición de reactivación sin nueva contraseña:** 200 OperationReplayResponse; no efectos.
- **USR-42 — Repetición de restablecimiento sin nueva contraseña:** 200 OperationReplayResponse; no efectos.
- **USR-43 — Rechazo inequívoco de política de contraseña:** Regenerar hasta tres intentos totales; nunca devolver secreto rechazado.
- **USR-44 — Resultado incierto de escritura de credencial:** 500 parcial/indeterminado; no regenerar automáticamente; operationId.

## Controles complementarios

Verificar login previo y posterior, cierre de todas las sesiones y rechazo de refresh; no exigir rechazo inmediato de JWT previamente emitido antes de exp más tolerancia. Probar bloqueo y limpieza, reactivación sin doble evento, timeout de credencial y fallo de cierre. Los trabajos ML aceptados no se cancelan.

Para cada escenario, validar código HTTP, schema OpenAPI y X-Trace-Id; en errores 401 verificar WWW-Authenticate. Para escrituras comprobar Keycloak mediante API autorizada, registro durable y Outbox (commit local, sin asumir rollback distribuido). Verificar eventos consumidos idempotentemente cuando corresponda. Simular interrupciones controladas antes y después de efectos; verificar que no se repitan acciones sensibles. Revisar logs, tracing y mensajes sin secretos. Para lecturas comprobar ausencia de mutaciones y eventos funcionales.

## Evidencias y cierre

Registrar precondiciones, procedimiento, resultado esperado/obtenido, estado, evidencia sanitizada, commit SHA y versiones. Todos los escenarios críticos deben aprobar; documentar fallos y pendientes sin contabilizarlos como exitosos. Ejecutar la matriz compartida 13-users-validation-matrix.csv filtrando esta tarjeta; la matriz es una especificación, no evidencia de ejecución.
