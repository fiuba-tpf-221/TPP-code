# Worktrees, ambientes y autorizaciones

Aplicación: desde la incorporación autorizada y verificada de la versión 2.1; se mantienen las obligaciones de la versión 2.0. Este documento no crea recursos. R5 definió la estrategia indicada a continuación.

## Git

Preflight: identificar repositorio, remoto esperado, ruta absoluta, rama, HEAD completo, estado, upstream y Worktrees existentes; comprobar que el alcance corresponde al directorio autorizado y preservar cambios ajenos. Registrar base exacta aprobada; no sincronizar ni crear rama por iniciativa propia durante auditoría. Crear Worktree solo con autorización específica de R5 o incremento; no compartir checkout de implementación. Commits enfocados con referencia a Jira y propósito; revisar staging y diff. No incluir secretos, resultados masivos ni archivos ajenos. Conflictos: revisar contratos, migraciones, lockfiles y comportamiento, no solo texto. Codex no reescribe historia compartida ni realiza push forzado incluso con autorización puntual; tampoco ejecuta merges. Los commits locales se incluyen en la autorización de implementación dentro del Worktree asignado. La autorización metodológica de implementación no sustituye el permiso técnico: si el sandbox deniega git add o git commit por la ubicación de los metadatos compartidos, solicitar aprobación puntual independiente para cada comando exacto y su directorio, sin reglas permanentes ni ampliación de raíces de escritura. Verificar alcance, rama, HEAD y staging antes; comprobar índices y referencias ajenos después. Ante rechazo o fallo, detener escrituras y registrar el estado mediante lectura. No eludir el sandbox. Push ordinario y apertura de PR con autorización específica; revalidar commit integrado. Antes de retirar un Worktree obtener autorización independiente de su creación; comprobar árbol limpio, commits preservados en referencia durable autorizada, PR y recursos propios. Bloquear retirada ante cambios pendientes, commits sin preservar o recursos de pertenencia o estado no resueltos. No forzar eliminación. Los Worktrees comparten metadatos Git: no constituyen barrera de permisos.

## Estrategia aprobada R5-B y entorno creado R5-C

Base histórica de I17: `efd0daeb9992e84df6cfc16561e4fffb293c2c76`. `main`, `redisenio-keycloak` e `integracion-frontend-monitoring` se preservan; D00 evaluará cambios históricos reutilizables. Rama objetivo `desarrollo-integral`, creada desde esa base. Checkout histórico `~/Documents/fuentes/TPP-code`; Worktrees hermanos bajo `~/Documents/fuentes/TPP-worktrees/`: `integracion` (desarrollo-integral), `p00-piloto` (chore/p00-piloto), futuros `edh-XXX-descripcion` por tarea autorizada. Ramas `feat/EDH-XXX-descripcion`, `fix/EDH-XXX-descripcion`, `test/EDH-XXX-descripcion`, `refactor/EDH-XXX-descripcion`, `infra/EDH-XXX-descripcion`, `docs/EDH-XXX-descripcion`, `chore/p00-descripcion`; incrementos multitarjeta se identifican después de D00. Base exacta de cada tarea: commit aprobado vigente, no necesariamente la base histórica.

Parámetros iniciales sujetos a medición: un Worktree de integración permanente, hasta dos Worktrees de tareas activos y dos sesiones de implementación simultáneas; un ambiente Docker completo activo. No constituyen permisos. La personalización local de reinicio Compose fue respaldada fuera del repositorio y no integrada; evaluar overrides locales en D00. No restaurar automáticamente ni operar contenedores por este registro.

R5-E1: creación exclusiva dentro del piloto permitida; intentos equivalentes en integración e histórico denegados; limpieza e inventarios idénticos. R5-E2: git add sin elevación denegado al crear index.lock bajo TPP-code/.git/worktrees/p00-piloto. R5-E3: recuperación comprobada, git add y git commit exitosos con dos aprobaciones independientes de una sola vez; índices ajenos y ocho referencias ajenas intactos; tres árboles limpios. Commit experimental `bf0c78be6fdefe8dae6a25dc633a3d95c84b6f76`, padre base I17, un archivo de prueba. Conservar piloto hasta R9; no integrar ni publicar ese commit. La aprobación fuera del sandbox no constituye aislamiento técnico de referencias compartidas. Advertencia F2 pendiente de identificar antes de R10; codex_tui no autorizado en estas pruebas. El informe del responsable y Codex es evidencia de estas verificaciones, no una nueva ejecución ni certificación de todos los permisos.

## Perfiles iniciales de referencia R5/R8 (históricos; no constituyen permisos)

Política: mínimo privilegio, auditoría sin escritura ni elevación, desarrollo limitado al Worktree autorizado y diagnóstico Docker con aprobación individual. Las siguientes configuraciones son referencias sujetas a verificación efectiva; si cambia la interfaz, usar comprobaciones equivalentes autorizadas o bloquear. Auditoría: read-only, never; cuatro herramientas Atlassian de lectura, apps deshabilitadas. Desarrollo: workspace-write, on-request, Worktree autorizado; mismas restricciones MCP; verificado en R5 para escritura de archivos y Git con aprobaciones puntuales, no certificado como frontera absoluta. Diagnóstico Docker puntual: read-only, on-request, aprobación individual del comando. La prueba R7-D1 validó docker info exclusivamente. No inferir acceso de escritura al daemon ni permisos de proveedor revocados. codex_tui no autorizado durante auditorías. Para pasar de auditoría a diagnóstico Docker, cerrar o suspender explícitamente el perfil anterior e iniciar el perfil autorizado, comprobar permisos y aprobar solo el comando exacto; volver al perfil de auditoría al finalizar. Verificar /status y /mcp al iniciar, o mecanismo equivalente comprobado; herramientas esperadas: getAccessibleAtlassianResources, getJiraIssue, listJiraIssueComments, searchJiraIssuesUsingJql. No ampliar el catálogo automáticamente. No utilizar mecanismos alternativos para sortear límites.

## Perfil de desarrollo local verificado R10 (vigente para este flujo)

La configuración inicial workspace-write de R5/R8 se conserva arriba como evidencia histórica, no como alternativa para sortear el aislamiento actual. Para desarrollo usar `fiuba-development` sobre el Worktree autorizado. Mantener la modalidad de auditoría read-only/never para tareas exclusivamente analíticas; si no puede garantizarse, detener y acordar un procedimiento de lectura equivalente. La capacidad técnica de escritura de un perfil nunca concede autorización metodológica para escribir.

Preflight local desde Terminal convencional: comprobar versión de Codex, archivo local de perfil, hash esperado, respaldo, reglas de aprobación persistentes y configuración general sin divulgar valores sensibles. El perfil es una capa local de `$CODEX_HOME/fiuba-development.config.toml` sobre la configuración de usuario. No versionar configuraciones personales ni copiar credenciales. El perfil observado en Codex 0.177.4 tiene SHA-256 `057d988bcd5bf2af21ac0d4e62273599ca1d1cd3ce61e88967def96a48ddabe4`; el hash es evidencia de ese entorno, no un valor exigible en otro equipo con rutas o versiones distintas. Preservar la configuración local original, el respaldo INC02 y la política sin la regla persistente retirada. Ante cambio de versión o perfil, revalidar antes de usarlo; no sustituir por un perfil más amplio para eliminar errores.

Inicio reproducible (sustituir la variable por el Worktree previamente autorizado; comprobar la rama antes de iniciar):

```sh
cd "$WORKTREE_AUTORIZADO" && codex --profile fiuba-development
```

Comprobar `/status` y `/mcp verbose`. En la versión verificada se observó perfil personalizado, on-request, esfuerzo High y cuatro herramientas Atlassian; se mantuvieron 13 herramientas internas no autorizadas. El catálogo visible no certifica permisos OAuth revocados. El perfil configura red directa deshabilitada, apps deshabilitadas, raíz denegada, lectura mínima, escritura del Worktree y temporal autorizados, lectura de runtimes y metadatos Git compartidos necesarios, y denegaciones explícitas de recursos sensibles. No extender estas excepciones a directorios personales ni a otros Worktrees. Los metadatos Git compartidos son de lectura; `git add` y `git commit` denegados requieren aprobaciones únicas e independientes, no apertura de escritura general. No se modifica el checkout de integración desde Codex.

Pruebas de referencia del perfil, ejecutadas en R10 con Codex 0.177.4:

```sh
codex sandbox --profile fiuba-development --permission-profile fiuba-development \
  --cd "$WORKTREE_AUTORIZADO" -- /usr/bin/head -n 4 AGENTS.md
```

La lectura de AGENTS.md fue permitida; la lectura mediante `/bin/cat` de un archivo testigo benigno del respaldo INC02 fue denegada. Comprobar solo testigos expresamente autorizados, nunca recursos personales reales. `os.access` informó acceso de lectura/escritura al Worktree y denegación al directorio testigo externo; esto no es prueba exhaustiva de escrituras. Un fallo de ejecución del binario no demuestra aislamiento. Las verificaciones de red y escritura efectiva no fueron exhaustivas.

Compatibilidad básica local: Git 2.37.0 (lectura de configuración de identidad y metadatos necesarios), Python 3.12.14, Node 16.15.1. La ejecución directa de npm fue denegada; la consulta de versión por Node devolvió 8.13.1 y avisó `EPERM` al intentar crear un log fuera del ámbito autorizado. Referencia de consulta, solo para ese entorno y versión:

```sh
codex sandbox --profile fiuba-development --permission-profile fiuba-development \
  --cd "$WORKTREE_AUTORIZADO" -- /usr/local/bin/node \
  /usr/local/lib/node_modules/npm/bin/npm-cli.js --version
```

No usar esta invocación para eludir controles: fue una consulta acotada autorizada, no habilitación de instalaciones, scripts o acceso a red. No conceder acceso a cachés personales ni usar entornos virtuales ajenos. Ante falta de dependencias, aplicar SEC-06/07. Las versiones locales no fijan el runtime productivo; D00 definirá y verificará las herramientas necesarias a partir del código y contratos efectivos.

Docker 29.9.3 y Compose 5.7.1 se verificaron por consulta de versión fuera del sandbox. Mantener Docker fuera del sandbox de desarrollo; operación manual por el responsable o aprobación puntual de comando exacto, según D36 y controles de Docker de este documento. No se certificó acceso al daemon desde el perfil, ni arranque, despliegue o salud de servicios en R10. No habilitar sockets, red o credenciales para resolver una consulta de versión. R7-D1 fue exclusivamente `docker info` con aprobación individual.

El máximo de concurrencia de R5 no cambia: cada sesión opera una única rama de tarea, y no se restringen las ramas del resto del equipo mediante rulesets. Ante cambios concurrentes legítimos, registrar y conciliar sin sobrescribir. Ver security-controls.md.

## Docker

Un ambiente completo activo a la vez como punto de partida sujeto a medición. Definir identidad de proyecto Compose exclusiva, nombres de contenedores no colisionantes, redes, puertos publicados, volúmenes y bind mounts propios, credenciales de prueba y separación de bases, brokers, buckets y telemetría. Verificar etiquetas Compose y rutas efectivas, no inferir pertenencia por nombre. Antes de ejecutar, inventariar recursos y colisiones; no conectar pruebas destructivas a datos reales. Perfiles propuestos: unit (sin dependencias reales), dev, integration, e2e, observability, quality (SonarQube), full; composición definitiva en D00 y planificación de implementación de infraestructura (I07 histórico es referencia documental, no identificador del futuro incremento). Versiones fijadas, readiness y health checks, inicializadores idempotentes y acotados; diferenciar proceso activo de servicio disponible. Medir CPU/memoria y limitar concurrencia. Preservar datos y recursos de otros proyectos. No ejecutar prune global ni eliminar volúmenes o datos compartidos sin autorización específica. Aprobación por operación sensible fuera del sandbox, sin reglas amplias. Limpieza solo de recursos identificados del ambiente autorizado; verificar preservación antes/después. No registrar secretos ni variables completas.

## Adopción de directivas por Worktree

Ante cada nueva versión aprobada, inventariar Worktrees abiertos y registrar ruta, rama, tarea, versión y commit de AGENTS.md anterior y nuevo, impacto, decisión de adoptar o mantener temporalmente la referencia anterior, motivo, responsable, autorización, vigencia y evidencia de verificación. No continuar el alcance afectado si existe divergencia sin resolver; ninguna excepción reduce gates obligatorios. Actualizar mediante operación Git autorizada, sin sobrescribir trabajo ajeno.
