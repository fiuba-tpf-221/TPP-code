# Estándar de evidencias y entregas

Aplicación: desde la incorporación autorizada y verificada de la versión 2.0.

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
