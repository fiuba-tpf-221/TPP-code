# Pruebas — Consulta y detalle de usuarios mediante Keycloak

## Objetivo

Verificar EDH-26 en pruebas unitarias, de contrato e integración real. Referencias EDH-21, EDH-22, EDH-25, EDH-38, EDH-43, EDH-53, EDH-16 y EDH-17 según corresponda. No utilizar mocks como evidencia de integración.

## Preparación

Entorno Docker Compose aislado con Keycloak real, PostgreSQL y RabbitMQ para operaciones auditables. Preparar actor autorizado users.manage, actor sin permiso, usuario objetivo distinto, usuarios activos/inactivos y bloqueados, roles funcionales múltiples y cuenta técnica. Registrar versiones, estado inicial y claves idempotentes por caso. Usar tokens reales para integración y fixtures controlados para pruebas unitarias. No imprimir tokens o contraseñas.

## Escenarios de aceptación

- **USR-10 — Consulta sin filtros:** 200; solo usuarios funcionales, página 1 y tamaño 20.
- **USR-11 — Filtros parciales case-insensitive:** Coincidencias correctas por nombre, apellido, email.
- **USR-12 — Filtros AND y roleIds OR repetidos:** Resultados cumplen intersección de filtros y unión de roles.
- **USR-13 — Estado administrativo y bloqueo:** Filtro según enabled y estado informado por Attack Detection.
- **USR-14 — Paginación y página fuera de rango:** 200; totales correctos y items vacío fuera de rango.
- **USR-15 — Paginación u ordenamiento inválido:** 400; roles no ordenable.
- **USR-16 — Detalle propio y ajeno autorizado:** 200; DTO explícito, contador y acción requerida correctos.
- **USR-17 — Detalle inexistente:** 404 USER_NOT_FOUND.
- **USR-18 — Opciones de roles:** Solo roles funcionales asignables, sin active ni roles técnicos.
- **USR-19 — Falla al consultar datos requeridos:** 503; no inventar bloqueo ni totales ni devolver resultados parciales como completos.
- **USR-35 — Seguridad y ausencia de fugas:** 401/403 sin efectos; ningún secreto en logs, eventos ni almacenamiento; 503 antes de efectos si dependencia indisponible.
- **USR-38 — Consulta supera límite operativo:** 400 QUERY_SCOPE_TOO_BROAD; no truncar.
- **USR-39 — Ordenamiento predeterminado estable:** email ASC e id ASC de desempate.

## Controles complementarios

Comparar contra conjunto de datos conocido; verificar filtros repetidos roleIds, orden estable y límites exactos 1000/1001; verificar recuperación por páginas y ausencia de cuentas técnicas. Probar pageSize=0,101 y páginas posteriores al total.

Para cada escenario, validar código HTTP, schema OpenAPI y X-Trace-Id; en errores 401 verificar WWW-Authenticate. Para escrituras comprobar Keycloak mediante API autorizada, registro durable y Outbox (commit local, sin asumir rollback distribuido). Verificar eventos consumidos idempotentemente cuando corresponda. Simular interrupciones controladas antes y después de efectos; verificar que no se repitan acciones sensibles. Revisar logs, tracing y mensajes sin secretos. Para lecturas comprobar ausencia de mutaciones y eventos funcionales.

## Evidencias y cierre

Registrar precondiciones, procedimiento, resultado esperado/obtenido, estado, evidencia sanitizada, commit SHA y versiones. Todos los escenarios críticos deben aprobar; documentar fallos y pendientes sin contabilizarlos como exitosos. Ejecutar la matriz compartida 13-users-validation-matrix.csv filtrando esta tarjeta; la matriz es una especificación, no evidencia de ejecución.
