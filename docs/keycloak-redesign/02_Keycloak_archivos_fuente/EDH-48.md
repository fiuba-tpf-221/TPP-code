# EDH-48 — Pruebas de gestión de roles mediante Keycloak

## Objetivo
Verificar EDH-14 y EDH-30 en correspondencia con US-06 y US-07, seguridad EDH-25, configuración EDH-22, usuarios EDH-26 a EDH-29 y contratos EDH-38. No probar mecanismos retirados (Session API, TTL/touch, roles activos/inactivos, tablas de perfilado ni HTTP interno equivalente).

## Entorno y niveles
Pruebas unitarias de normalización, DTOs, clasificación funcional/protegida, diferencias de composición y errores; contratos OpenAPI 3.1; integración en Docker Compose aislado con Keycloak real, PostgreSQL, backend y Outbox/RabbitMQ de auditoría; concurrencia con al menos dos procesos o instancias. Los mocks se admiten en pruebas unitarias, no como evidencia de integración. Usar configuración y versiones identificadas; no usar credenciales operativas. Crear actor con roles.manage, actor con users.manage solamente, actor sin permisos, administrador protegido, roles ordinarios con cero/varios permisos, roles técnicos, usuarios activos e inactivos, dos usuarios con roles múltiples. Los fixtures de grupos y composiciones no permitidas son exclusivamente negativos.

## Cobertura obligatoria
- Consulta: filtros AND, case-insensitive, trim, orden global y desempate, paginado y totales, límite de candidatos, exclusión de roles técnicos/incompletos, conteos y detalle, ids opacos.
- Catálogo: tres módulos y ocho permisos canónicos, descripciones, ids nativos, detección de permisos faltantes o ajenos a tpp-api; options de EDH-26 con users.manage.
- Alta: normalización y unicidad case-insensitive incluso contra nombres técnicos, descripción, lista explícita vacía o con permisos válidos, rechazo de campos y permisos inválidos, disponibilidad solo tras alta completa.
- Modificación: PUT completo, inmutabilidad de nombre, diferencias con retiro primero, cero permisos, protección del administrador; no modificar relaciones técnicas.
- Eliminación: 204 sin cuerpo, 404 por inexistencia, 409 para protegido, usuarios activos/inactivos, grupos y composiciones entrantes; verificar capacidades reales de Keycloak y no eliminar si no pueden comprobarse dependencias.
- Seguridad: JWT inválido/ausente, permiso insuficiente, catálogo de autorización; nuevos tokens tras modificar composición y unión de múltiples roles. Certificar privilegios mínimos del cliente técnico sin conceder automáticamente realm-admin/manage-realm.
- Consistencia: fallos parciales o inciertos en cada etapa; operación durable y estado observado; no repetición automática de escrituras inciertas; idempotencia, replays sin duplicar efectos/eventos, nueva clave tras DELETE; carreras asignación/eliminación en ambos órdenes con coordinación compartida.
- Auditoría: ROL_ALTA, ROL_MODIFICACION, ROL_ELIMINACION, snapshots y actor correctos; registro + Outbox local; consultas y rechazos previos sin evento funcional; ausencia de secretos y trazabilidad correcta.

## Ejecución
La matriz 08-roles-validation-matrix.csv define 50 escenarios. Registrar precondiciones, datos reproducibles, pasos, respuesta, estado observado de Keycloak, registro durable y evento cuando corresponda, resultado obtenido, estado y evidencia. En concurrencia usar sincronización controlada, probar ambos órdenes y verificar invariantes finales, no solo códigos HTTP. En fallos inducidos distinguir error previo a efectos y resultado incierto. Validar contrato y semántica; comprobar igualdad de permissionCount con cantidad de permisos, unicidad por id/code y correspondencia exacta con catálogo (no basta JSON Schema). Verificar el rendimiento del límite inicial de 1000 candidatos y documentar duración y número de consultas, sin declarar un SLA no acordado.

## Criterios de aceptación
1. Todos los escenarios críticos ejecutados con resultado satisfactorio; pendientes y fallidos no cuentan como aprobados.
2. No hay efectos de solicitudes rechazadas; roles técnicos y protegidos no sufren cambios.
3. El modelo conserva asignaciones válidas en carreras y fallos, y no habilita roles incompletos.
4. Idempotencia y auditoría no duplican efectos; se pueden identificar resultados parciales.
5. Permisos de nuevos tokens y privilegios del cliente técnico certificados con Keycloak real.
6. API y DTOs cumplen EDH-30/38, incluyendo 204 sin cuerpo y errores seguros.
7. Evidencia registra commit, versiones, configuración, resultados y limitaciones sin secretos.
8. Integrar matriz en pruebas transversales sin perder cobertura; conciliar numeración histórica en matriz maestra.

## Referencias y anexo
EDH-7, EDH-8, EDH-14, EDH-21, EDH-22, EDH-25, EDH-26 a EDH-30, EDH-38, EDH-43. Anexo: 08-roles-validation-matrix.csv. La matriz es una especificación de pruebas, no evidencia de ejecución. Los escenarios 01–40 reconstruyen la cobertura aprobada y su correspondencia numérica histórica debe verificarse; 41–50 conservan los escenarios adicionales aprobados.
