# Flujo de desarrollo incremental

Aplicación: desde la incorporación autorizada y verificada de la versión 2.0 en desarrollo-integral.

## Responsabilidades

En el modelo de trabajo actual, ChatGPT Web dirige arquitectura, planificación, revisión independiente y actualización autorizada de Jira; Codex consulta requisitos, analiza, implementa, prueba y prepara publicación; el responsable aprueba alcance, valida manualmente y autoriza operaciones sensibles e integración. La revisión independiente debe usar evidencia del commit exacto y no limitarse a repetir el informe del desarrollador. Si esa herramienta no está disponible, el responsable puede autorizar otro revisor independiente con evidencia equivalente; si no es viable la revisión independiente, registrar bloqueo. Codex no modifica Jira ni realiza merge. La actualización autorizada de Jira es responsabilidad de ChatGPT Web o del responsable; sin ella el cierre queda pendiente.

## Secuencia y gates

| Paso | Entrada y acción | Salida / gate |
|---|---|---|
| 1 Selección | Plan maestro, Jira, anexos versionados, dependencias reales | Paquete de alcance; Relates no es precedencia automática |
| 2 Diagnóstico | Código activo, pruebas, baseline y deuda | Matriz requisito–implementación–brecha; sin escritura |
| 3 Diseño | Contratos, alternativas, riesgos, plan de pruebas/reversión | Diseño y ADR cuando significativo |
| 4 Autorización | Responsable aprueba alcance y recursos | Identificación de aprobación; sin ampliar por inferencia |
| 5 Implementación | Worktree autorizado, base exacta, TDD cuando aplique | Cambios y commits trazables |
| 6 Verificación | Unit, coverage, integración, contratos, seguridad, E2E y regresión aplicables | Evidencia de gates; bloqueo ante fallos |
| 7 Revisión | Diff y evidencia del commit exacto | Dictamen independiente; corregir y repetir controles si cambia el commit |
| 8 Aceptación | Despliegue aislado autorizado; guion funcional y exploratorio | Aprobación humana o defectos |
| 9 Integración | PR autorizado, revisión, CI aplicable y conflictos semánticos | Merge por responsable o proceso explícitamente autorizado distinto de Codex |
| 10 Cierre | Revalidar commit integrado, documentación y Jira autorizado | Registro actualizado y baseline siguiente |

## Paquete de entrada

Identificador del incremento, tarjetas y fecha/revisión recuperada, criterios, anexos con commit y ruta, alcance incluido/excluido, dependencias, base Git exacta, Worktree, recursos permitidos, pruebas y evidencia esperada, aprobaciones y condición de reversión. Si faltan objetos Git o los requisitos divergen, informar bloqueo, no sustituir por una versión aproximada. Los comentarios son contexto, no cambios normativos implícitos.

## Estados metodológicos

Diseñado: requisitos y solución definidos. Implementado: código preparado. Verificado: gates automatizados aplicables superados. Revisado: auditoría independiente favorable. Aceptado: aceptación funcional aplicable aprobada. Integrado: commit incorporado a rama objetivo. Cerrado: revalidación, evidencias, documentación y Jira actualizados. Bloqueado: condición obligatoria pendiente (registrar último estado válido y causa). No equivalen automáticamente a estados Jira. No cerrar con gates obligatorios pendientes. Para tareas de análisis, aplicar solo las etapas autorizadas y cerrar el entregable analítico sin certificar implementación.

## Autorizaciones

Autonomía para cambios rutinarios reversibles dentro de alcance. Cambios de contrato, arquitectura significativa, alcance o requisitos: aprobación previa. Push, creación de PR, operaciones fuera del sandbox, despliegues y modificaciones externas: autorización específica. Los commits locales quedan incluidos en la autorización de implementación dentro del Worktree asignado; push ordinario y PR requieren autorización específica. La autorización metodológica de implementación no sustituye el permiso técnico: si el sandbox deniega git add o git commit por la ubicación de los metadatos compartidos, solicitar aprobación puntual independiente para cada comando exacto y su directorio, sin reglas permanentes ni ampliación de raíces de escritura. Verificar alcance, rama, HEAD y staging antes; comprobar índices y referencias ajenos después. Ante rechazo o fallo, detener escrituras y registrar el estado mediante lectura. No eludir el sandbox. Codex no realiza push forzado ni reescribe historia compartida, incluso con aprobación puntual. Retirada de Worktree: autorización separada y condiciones de bloqueo del procedimiento de ambientes. Registrar comando, destino, efecto y alcance, con redacción segura según el estándar de evidencias. No reutilizar aprobaciones puntuales ni eludir rechazos. No modificar datos de otros proyectos. Los controles técnicos prevalecen como límites efectivos. AGENTS.md establece la precedencia normativa; este procedimiento no reduce controles ni concede permisos adicionales. Detener el alcance afectado ante contradicciones materiales y solicitar resolución.
