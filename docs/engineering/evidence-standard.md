# Estándar de evidencias y entregas

Aplicación: desde la incorporación autorizada y verificada de la versión 2.1; se mantienen las obligaciones de la versión 2.0.

Cada entrega debe identificar los campos aplicables según su tipo; justificar «No aplica» cuando corresponda, sin omitir gates obligatorios. Campos: ID de tarea/incremento; tipo (análisis, diseño, implementación, revisión); requisitos Jira y revisión/fecha; anexos (commit, ruta, hash si disponible); versión y commit AGENTS; alcance y exclusiones; base y HEAD final completos; rama y Worktree; archivos modificados; decisiones/ADR; autorizaciones (operación, destino, alcance, resultado); entorno y versiones; comandos, exit codes y reportes; riesgos, limitaciones, deuda, bloqueos; estado metodológico y próximo paso; PR y commit integrado si existen.

## Matriz mínima de trazabilidad

| Jira / criterio | Anexo/revisión | Código o contrato | Prueba / ID | Resultado y evidencia | Commit |
|---|---|---|---|---|---|
| Completar por criterio | | | | | |

## Registro de ejecución

| Control | Comando y entorno | Esperado | Observado / exit code | Evidencia | Estado |
|---|---|---|---|---|---|
| Completar por control | | | | | |

Estados: aprobado, fallido, bloqueado, no ejecutado, no aplicable (justificación). No confundir simulación, inspección estática y ejecución real. No afirmar equivalencia binaria Jira/Git por tamaño. Distinguir evidencia directa, informe de tercero e inferencia. Conservar reportes reproducibles asociados a SHA exacto; referencias a archivos y hashes cuando corresponda. Registrar comandos reproducibles con referencias a variables o mecanismos seguros en lugar de valores sensibles (p. ej. `$TOKEN`), declarar qué campos se redactaron sin incluir sus valores; redactar también reportes y datos sensibles; no publicar reportes crudos sin revisión. Registrar revisión independiente, aceptación manual, PR y revalidación postintegración por separado. Una modificación posterior invalida evidencia afectada hasta revalidación. Mantener entregas concisas; preferir referencias a anexos extensos fuera del prompt cuando sea viable (recomendación operativa). Registrar adopción de directivas por Worktree según worktrees-environments.md. Para análisis no exigir PR, commit nuevo ni pruebas no aplicables; para implementación registrar todos los gates aplicables y su evidencia.

## Evidencia de seguridad y controles compensatorios (R10-C)

Para cada incidente o control de sesión registrar ID, alcance autorizado, versión de herramienta y perfil, hash del perfil y de respaldo pertinente (sin contenido sensible), comando o acción exacta con rutas parametrizadas, resultado esperado, observado y código de salida cuando se capture, fecha, fuente, estado, impacto, medida correctiva, limitación residual y responsable de resolverla. Distinguir observación directa, reporte local del responsable y conclusión inferida. Conservar evidencia original y correcciones en registros separados; no reemplazar la historia ni afirmar certeza retroactiva. No publicar configuraciones de usuario, credenciales, identidad local innecesaria, tokens, logs sin redactar ni rutas personales absolutas.

| Tipo | Criterio de acreditación |
|---|---|
| Técnico observado | Resultado de una prueba específica con herramienta, perfil, alcance y testigo identificados. No generalizar a todo el sistema. |
| Configurado | Valor observado o registrado; no equivale a prueba efectiva de todos los efectos. |
| Normativo / compensatorio | Decisión aprobada y adoptada; no equivale a restricción técnica de proveedor o sistema. |
| Pendiente / parcial | Evidencia insuficiente, no ejecutada o cobertura limitada; registrar qué falta sin aprobar un gate obligatorio por inferencia. |

Registrar denegaciones de lectura/escritura con su error real; un ejecutable inexistente o una ruta incorrecta no acredita denegación. `os.access` es evidencia preliminar. El aviso npm de escritura de log denegada acredita únicamente ese intento. La versión de una herramienta no acredita instalaciones, integración, acceso al daemon, red ni ejecución productiva. El filtrado MCP no revoca permisos OAuth, y una lista de herramientas no prueba imposibilidad de usar otras vías. Un control compensatorio de ramas no equivale a un ruleset activo.

Verificar preservación de referencias, índices, staging, árboles y PR según el alcance de la operación; comparar con base exacta y distinguir cambios ajenos legítimos de cambios propios. No restaurar cambios de otros integrantes sin acuerdo. Registrar aprobación puntual, rechazo y resultado; no seleccionar opciones persistentes para operaciones sensibles. No ocultar errores o inventar exit codes. Ante incidentes, detener la parte afectada, preservar evidencias y requerir revisión antes de reanudar. Los resultados de R9/R10 acreditan un piloto y un perfil local, no gates productivos ni certificación integral. Ver security-controls.md.
