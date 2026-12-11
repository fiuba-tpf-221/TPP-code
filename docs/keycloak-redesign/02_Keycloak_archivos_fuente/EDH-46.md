# Pruebas — Modificación de usuario mediante Keycloak

## Objetivo

Verificar EDH-28 en pruebas unitarias, de contrato e integración real. Referencias EDH-21, EDH-22, EDH-25, EDH-38, EDH-43, EDH-53, EDH-16 y EDH-17 según corresponda. No utilizar mocks como evidencia de integración.

## Preparación

Entorno Docker Compose aislado con Keycloak real, PostgreSQL y RabbitMQ para operaciones auditables. Preparar actor autorizado users.manage, actor sin permiso, usuario objetivo distinto, usuarios activos/inactivos y bloqueados, roles funcionales múltiples y cuenta técnica. Registrar versiones, estado inicial y claves idempotentes por caso. Usar tokens reales para integración y fixtures controlados para pruebas unitarias. No imprimir tokens o contraseñas.

## Escenarios de aceptación

- **USR-20 — Modificar nombre y roles:** 200; conjunto funcional final exacto; un USUARIO_MODIFICACION.
- **USR-21 — Autooperación de modificación:** 403 SELF_MODIFICATION_NOT_ALLOWED; sin efectos.
- **USR-22 — Modificar con roles inválidos o vacíos:** 400; conservar estado.
- **USR-23 — Modificar usuario inexistente:** 404 USER_NOT_FOUND.
- **USR-24 — Fallo parcial al modificar asignaciones:** 500 con operationId; estado observado registrado; sin escalamiento automático.
- **USR-25 — Competencia asignación/eliminación de rol:** Exclusión coordinada; ningún rol eliminado con usuarios asignados.
- **USR-35 — Seguridad y ausencia de fugas:** 401/403 sin efectos; ningún secreto en logs, eventos ni almacenamiento; 503 antes de efectos si dependencia indisponible.
- **USR-37 — Modificación con email en cuerpo:** 400; email no administrativamente editable.
- **USR-45 — Preservación de roles técnicos:** Asignaciones técnicas preexistentes intactas; no asignar roles técnicos desde API.

## Controles complementarios

Comparar mappings directos antes/después; verificar que el nuevo token refleje cambios mientras el previo puede seguir vigente. Simular fallo entre retirar y agregar roles; no permitir escalamiento ni borrar asignaciones técnicas. Probar replay con permisos revocados.

Para cada escenario, validar código HTTP, schema OpenAPI y X-Trace-Id; en errores 401 verificar WWW-Authenticate. Para escrituras comprobar Keycloak mediante API autorizada, registro durable y Outbox (commit local, sin asumir rollback distribuido). Verificar eventos consumidos idempotentemente cuando corresponda. Simular interrupciones controladas antes y después de efectos; verificar que no se repitan acciones sensibles. Revisar logs, tracing y mensajes sin secretos. Para lecturas comprobar ausencia de mutaciones y eventos funcionales.

## Evidencias y cierre

Registrar precondiciones, procedimiento, resultado esperado/obtenido, estado, evidencia sanitizada, commit SHA y versiones. Todos los escenarios críticos deben aprobar; documentar fallos y pendientes sin contabilizarlos como exitosos. Ejecutar la matriz compartida 13-users-validation-matrix.csv filtrando esta tarjeta; la matriz es una especificación, no evidencia de ejecución.
