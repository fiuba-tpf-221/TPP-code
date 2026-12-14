# Controles de seguridad del flujo Codex

Versión: 2.1 · Preparación: 14/12/2026 · Aplicación desde la incorporación autorizada y verificada en `desarrollo-integral` y adopción por Worktree.

## Alcance y precedencia

Controles derivados de P00-R9 y P00-R10-B. Complementan AGENTS.md v2.1 y D01–D60 de R8 sin ampliar permisos, rebajar gates ni sustituir requisitos Jira. Se aplican a nuestro flujo de trabajo, no imponen restricciones administrativas a otros integrantes. AGENTS.md no es una frontera técnica; permisos del sandbox, proveedor y host siguen siendo límites efectivos. Una aprobación metodológica no autoriza eludirlos.

## Controles aprobados

- **SEC-01.** No realizar búsquedas recursivas en HOME, ni inventarios indiscriminados del equipo.
- **SEC-02.** Limitar lecturas al Worktree autorizado y fuentes expresamente autorizadas, incluidos runtimes conocidos y metadatos Git compartidos necesarios. La disponibilidad técnica de una ruta no constituye autorización para explorarla.
- **SEC-03.** No acceder a recursos personales, incluidos Fotos, OneDrive, iCloud, credenciales SSH, AWS u otras cuentas y datos ajenos al alcance.
- **SEC-04.** Descubrir herramientas por PATH y rutas conocidas y autorizadas; no buscar instalaciones o cachés mediante exploración amplia.
- **SEC-05.** No reutilizar entornos virtuales de otros proyectos.
- **SEC-06.** Detener la parte afectada ante dependencias faltantes; informar el bloqueo y acordar una provisión controlada antes de reintentar.
- **SEC-07.** Verificar procedencia oficial o autorizada, versión e integridad de dependencias antes de instalar o ejecutar; conservar evidencia reproducible y no reutilizar artefactos de procedencia no acreditada.
- **SEC-08.** No ocultar errores de permisos durante verificaciones de seguridad ni interpretar una falla de invocación como denegación comprobada.
- **SEC-09.** Detener los procesos auxiliares iniciados por la tarea cuando dejen de ser necesarios, sin interferir con procesos ajenos; comprobar su finalización.
- **SEC-10.** Ante una solicitud inesperada de privacidad o permisos del sistema operativo, suspender la tarea afectada, no concederla ni reintentar por otra vía, registrar el hecho sin datos sensibles y solicitar revisión del responsable.

- **B4-D01.** Mantener exclusivamente las cuatro herramientas Atlassian autorizadas: getAccessibleAtlassianResources, getJiraIssue, listJiraIssueComments y searchJiraIssuesUsingJql.
- **B4-D02.** Mantener deshabilitadas las apps adicionales en Codex.
- **B4-D03.** No utilizar las trece herramientas internas de codex_tui durante las tareas ordinarias.
- **B4-D04.** No utilizar orquestación entre sesiones sin autorización explícita; una autorización metodológica no habilita herramientas ni recursos adicionales por sí misma.
- **B4-D05.** Incorporar estas restricciones a AGENTS.md y verificar su adopción por Worktree.
- **B4-D06.** Registrar que la restricción de codex_tui es normativa y no una deshabilitación técnica.

- **B5-D01.** No crear rulesets ni modificar protecciones de GitHub en este flujo; respetar la administración y el trabajo del equipo.
- **B5-D02.** Utilizar desarrollo-integral como única rama de integración de nuestro flujo.
- **B5-D03.** Codex trabaja exclusivamente en una rama de tarea autorizada por sesión, con su Worktree asignado.
- **B5-D04.** Codex no realiza escrituras directas sobre desarrollo-integral; el Worktree de integración es referencia para lectura y verificación.
- **B5-D05.** Integrar mediante PR, revisión independiente, aceptación y autorización expresa; el merge lo realiza el responsable o mecanismo distinto expresamente autorizado, nunca Codex.
- **B5-D06.** No modificar ramas de otros integrantes.
- **B5-D07.** Verificar rama, Worktree y commit base exacto antes de cada tarea, además de remoto, estado y upstream aplicables.
- **B5-D08.** Prohibir force push, eliminación de ramas y reescritura de historia sin autorización específica. Se mantiene D19 y la prohibición absoluta para Codex de force push, reescritura de historia compartida y merge, incluso con aprobación puntual. Cualquier retirada de rama o Worktree por el responsable requiere autorización separada, preservación y controles previos; no forzar eliminación.
- **B5-D09.** Preservar cambios concurrentes de otros integrantes; ante divergencia, detener escrituras afectadas, revisar conflictos semánticos y acordar reconciliación sin sobrescribir trabajo ajeno.
- **B5-D10.** Incorporar estas obligaciones a AGENTS.md y verificar su adopción por Worktree.

## Configuración de referencia y verificaciones

| Control | Naturaleza y evidencia | Límite |
|---|---|---|
| Perfil local fiuba-development | Codex 0.177.4 reconoció el perfil separado y la selección explícita de permisos en `codex sandbox`. SHA-256 final `057d988bcd5bf2af21ac0d4e62273599ca1d1cd3ce61e88967def96a48ddabe4`. | Específico del entorno; revalidar ante cambios. |
| Lectura | AGENTS.md permitido; archivo testigo de respaldo INC02 denegado con Operation not permitted, también tras ajuste de compatibilidad. | No se certificó todo el sistema ni los recursos personales. |
| Escritura | `os.access` positivo en Worktree y negativo en directorio testigo externo; npm informó EPERM al crear su log externo. | Prueba preliminar y un intento concreto; no exhaustiva. |
| Red | Configuración de red directa deshabilitada. | No verificada exhaustivamente; no cubre necesariamente canales de herramientas MCP ni comandos elevados. |
| Aprobaciones | on-request; regla INC02 retirada, respaldo intacto y execpolicy check sin coincidencias; archivo default.rules vacío al final. | No acredita ausencia universal de políticas de otras fuentes ni fuerza el comportamiento de un usuario en futuras aprobaciones. |
| MCP Atlassian | Cuatro herramientas de lectura visibles y conectadas; apps adicionales deshabilitadas en perfil, sin otras apps visibles. | No revoca permisos OAuth del proveedor ni certifica todos los posibles canales. |
| codex_tui | Trece herramientas internas visibles y conectadas. | Prohibición normativa; no se verificó deshabilitación técnica. |
| Git y runtimes | Git 2.37.0, rama/HEAD/status; Python 3.12.14, Node 16.15.1 y consulta npm 8.13.1 mediante Node. | No certifica escrituras Git elevadas con el perfil nuevo, instalación de dependencias ni runtimes productivos. |
| Docker | Docker 29.9.3 y Compose 5.7.1 consultados fuera del sandbox. | No certifica acceso al daemon, inicialización, integración o despliegue; D36 vigente. |
| Ramas | Cinco ramas remotas y PR #2 preservados al consultar B6-A; cero rulesets visibles por decisión del responsable. | Control de alcance normativo/operativo, no barrera GitHub. No presumir que referencias de otros integrantes permanezcan inmóviles. |
| Preservación local | Informe B6: 4/4 HEAD, árboles limpios e índices coincidentes; 12/12 referencias locales preservadas antes de la última corrección, rama/HEAD/status de integración revalidados después. | Informe de Terminal del responsable, no acceso independiente al equipo; no afirmar nueva auditoría exhaustiva posterior. |

Las excepciones de lectura del perfil local se limitan a runtimes conocidos, metadatos compartidos necesarios y configuración Git de identidad. La revisión de nombres de claves de la configuración global informó únicamente user.name y user.email; no se inspeccionaron sus valores. No incorporar nuevas excepciones de forma automática. Las raíces de escritura y los recursos temporales se limitan al ámbito autorizado; denegaciones explícitas para recursos sensibles se mantienen. Los metadatos compartidos siguen sin permiso general de escritura. No publicar el TOML personal. Ver procedimiento reproducible y transición de perfiles en worktrees-environments.md.

## Incidentes y remediaciones

**INC01 (R9):** búsqueda recursiva fuera de alcance y reutilización de recursos/dependencias preexistentes ajenos al piloto; solicitudes de privacidad de macOS rechazadas por el responsable. No se acredita retrospectivamente ausencia de lecturas personales ni exfiltración; no se afirma que hayan ocurrido sin evidencia. SEC-01 a SEC-10 aprobados. Nueva ejecución controlada en entorno temporal independiente, con evidencia de descarga oficial y hash registrado de coverage.py 7.16.1: 26 errores RED esperados; 26/26 GREEN e instrumentación; 12/12 líneas y 6/6 ramas sin exclusiones, diez criterios experimentales. No se recibió el wheel para recalcular su hash directamente. Los registros GREEN/REFACTOR originales eran idénticos; la nueva evidencia complementa, no demuestra dos ejecuciones históricas distintas. README actualizado y originales preservados. R10 verificó denegación de lectura del archivo testigo, no aislamiento absoluto. La ausencia de permisos de privacidad concedidos no se certificó exhaustivamente desde la interfaz de macOS.

**INC02 (R9):** aprobación persistente de un comando específico de consulta `gh pr list`. R10 respaldó la regla original (SHA-256 `cf01db30a4f648625b12a917a1064f84767d474dc7429b81ef0c35fd9d30339a`) y retiró la regla, conservando la configuración general (SHA-256 `bb0d82817c49c66f5c3906097b86535df92a9c70607c0d5910ce4afd4ef82ec6`). El archivo de reglas vacío (SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`) y `matchedRules: []` fueron observados; se conserva el respaldo fuera del repositorio. No se acredita revocación de credenciales ni inexistencia de toda política persistente futura. No repetir el piloto ni restaurar la regla retirada.

**Hallazgos de configuración R10:** la declaración de codex_tui como MCP convencional falló por transporte inválido y se retiró; la CLI de sandbox selecciona automáticamente el sistema operativo en la versión observada. Las primeras pruebas de ruta de cat y un bucle Zsh que alteraba PATH no acreditaban denegaciones; se corrigieron y se revalidó. Git requirió lectura acotada de configuración global y npm requirió excepciones de lectura de su instalación; la ejecución directa de npm siguió denegada. Docker queda fuera del sandbox. Las advertencias por overrides/servidor compartido no justifican retirar restricciones; no se certifica el comportamiento de todos los modos de ejecución de Codex.

## Operaciones y respuesta ante incidentes

Al inicio verificar alcance, Worktree, base, perfil y MCP. Al ejecutar, respetar SEC y límites de la tarea; operaciones sensibles requieren aprobación puntual de comando exacto y directorio. No elegir aprobación persistente ni reusar una anterior. Si una operación no puede ejecutarse con permisos autorizados, detener y registrar; no buscar un mecanismo alternativo que eluda controles. Ante solicitud inesperada de privacidad, suspender, no conceder, preservar evidencia y requerir revisión. Cerrar procesos auxiliares propios no necesarios y verificar preservación de recursos. Aplicar evidence-standard.md.

## Evidencia histórica y límites de cierre

- Base documental R8: `f3f9f4faaafd0fd1efa0e8618590dedcb7774b57`. Evidencia piloto R9 en rama `chore/p00-r9-integrado`, commit `038506ab6165a552dd6a24c7965396bd81d6659f`, bajo `experiments/p00_r9/`; PR #2 observado abierto, borrador, sin merge ni auto-merge al cierre B6-A. No integrar el piloto. R10-D resolverá su cierre operativo con autorización separada. El piloto R5 local `bf0c78be6fdefe8dae6a25dc633a3d95c84b6f76` tampoco se integra.
- R9-D: referencias normativas EDH-21 consultadas; no se certificó igualdad binaria de adjuntos Jira con Git. Divergencias históricas de nomenclatura, B-R3-01/02, BFF/A16 y correspondencias adicionales se transfieren a D00; preservar fuentes y salvedades.
- R8: metodología diferencial, baseline, inventario y conciliación de gates históricos pendientes de D00. No se altera testing-quality-gates.md. Se mantienen ≥95 % por métrica aplicable, TDD cuando corresponda, pruebas obligatorias y criterios obligatorios con evidencia, revisión independiente, aceptación, regresiones y revalidación postintegración. No se habilita implementación por este documento.
- I01–I17 permanecen cerrados documentalmente con todas las salvedades de `docs/keycloak-redesign/CONTROL.md` y anexos normativos; los 4.425 registros de aceptación y 103 gates inventariados no constituyen pruebas ejecutadas ni gates certificados. No se modifican esos documentos ni se cierran condiciones operativas.
- R10-B6 se cerró con salvedades: aislamiento no exhaustivo, escritura y red parcialmente verificadas, `codex_tui` y ramas con control compensatorio, compatibilidad productiva pendiente. R10-C no certifica seguridad integral. R10-D y R10-E requieren actuaciones y autorizaciones posteriores; `docs/engineering/CONTROL.md` se actualizará solo en R10-E. D00 no iniciado.
