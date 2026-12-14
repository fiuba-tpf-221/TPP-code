# Control maestro de implementación

## Estado vigente — Cierre documental P00-R10-E

Fecha de preparación: 14/12/2026. Aplicación: este registro acredita el cierre de P00 (10/10 etapas de preparación, 100 % metodológico) **únicamente desde la publicación autorizada de este único documento en `desarrollo-integral` y la verificación posterior de su commit y contenido en E5**. Antes de esa condición, E4/E5 pendientes y P00 al 90 % (9/10). D00 no iniciado; no se autoriza implementación, migraciones, despliegue ni cierre de gates operativos. No sustituye `docs/keycloak-redesign/CONTROL.md`. AGENTS.md v2.1 y los procedimientos de ingeniería vigentes conservan plena aplicación. El registro R8-E1 al final es un antecedente, no el estado actual.

| Etapa | Estado al satisfacer E4/E5 | Evidencia y alcance |
|---|---|---|
| P00-R1 | Cerrada en alcance inicial | Diagnóstico del equipo y herramientas según registro histórico; no certificación de entorno productivo. |
| P00-R2 | Cerrada en alcance inicial | Instalación/configuración inicial según registro histórico; compatibilidad final acotada en R10-B6. |
| P00-R3 | Cerrada en alcance inicial | Autenticación y acceso inicial según registro histórico; credenciales no reproducidas. |
| P00-R4 | Cerrada en alcance inicial | Seguridad e inventario inicial, AGENTS v1; baseline productivo pendiente D00. |
| P00-R5 | Cerrada con límites | Estrategia Git, integración y Worktrees; piloto local, escrituras ajenas denegadas en pruebas; Git add/commit con aprobaciones individuales. |
| P00-R6 | Cerrada con límites | Jira lectura, cuatro herramientas Atlassian; referencias y anexos Git, binarios Jira no certificados. |
| P00-R7 | Cerrada con límites | docker info puntual autorizado, inventario operativo e incidencias; no certificación de despliegue. |
| P00-R8 | Cerrada documentalmente | D01–D60, 15 secciones, 22 precisiones; 7 archivos publicados, R8-F adopción verificada en su alcance. |
| P00-R9 | Cerrada en alcance experimental | EXP-01–10, 26 pruebas; cobertura reproducida e INC01/INC02 registrados, sin integrar piloto. |
| P00-R10 | Cerrada con salvedades | A/B seguridad y remediaciones; C 26 decisiones y cinco documentos publicados/adoptados; D cierre PR; E4/E5 condición anterior. |
| D00 | NO INICIADO | Requiere autorización propia; auditoría integral de implementación, no otro rediseño. |

## Referencias inmutables y colaboración

- I17: `efd0daeb9992e84df6cfc16561e4fffb293c2c76`, rama histórica `redisenio-keycloak`; publicación normativa I17 `7c7dadd9417129e4252efc6fee2e0407046080fc`. Fuentes fijas: [CONTROL histórico](https://github.com/fiuba-tpf-221/TPP-code/blob/efd0daeb9992e84df6cfc16561e4fffb293c2c76/docs/keycloak-redesign/CONTROL.md), [I17 A21/A22/A24/A25 y matrices](https://github.com/fiuba-tpf-221/TPP-code/tree/7c7dadd9417129e4252efc6fee2e0407046080fc/docs/keycloak-redesign/I17).
- R8: `f3f9f4faaafd0fd1efa0e8618590dedcb7774b57`, padre I17. R10-C: `0040161158db8147a04a12c066a8b988c4372330`, padre R8, cinco documentos exclusivamente (186 inserciones, cinco eliminaciones). [Commit R10-C](https://github.com/fiuba-tpf-221/TPP-code/commit/0040161158db8147a04a12c066a8b988c4372330). Base de esta publicación: R10-C. El SHA de cierre se obtiene en E5; no se inventa ni se incorpora un hash autorreferencial.
- R9: `038506ab6165a552dd6a24c7965396bd81d6659f`, padre R8, árbol `0451262d8644af3026e9da04728beb2af24a530e`, 28 archivos experimentales, manifiesto 27 entradas. [Evidencias](https://github.com/fiuba-tpf-221/TPP-code/tree/038506ab6165a552dd6a24c7965396bd81d6659f/experiments/p00_r9). PR [#2](https://github.com/fiuba-tpf-221/TPP-code/pull/2) cerrado 2026-12-14T14:32:36Z, merged=false, merged_at=null, draft=true, auto_merge=null; cierre confirmado por lectura posterior. No integrar el piloto.
- R5 piloto local `bf0c78be6fdefe8dae6a25dc633a3d95c84b6f76`, padre I17, no publicar ni integrar. D-D01 a D-D06: cierre PR sin merge; conservar rama remota R9, rama local R5, ambos Worktrees experimentales sin nuevas tareas; no eliminar archivos, ramas, commits ni recursos; verificar cierre y referencias. No hubo nueva inspección local en R10-D.
- Referencias remotas observadas en E1: `main` 7e6f0e67d8cf39c90872f4aff79f620c319a579a; `redisenio-keycloak` I17; `integracion-frontend-monitoring` fca5e002736dfa2e3768f58808d90348f182748d; `chore/p00-r9-integrado` R9; `desarrollo-integral` R10-C. Cinco intactas respecto de R10-D. Son observaciones fechadas, no obligación de inmovilidad de ramas ajenas; revalidar antes de operar y detener ante divergencia material. Cero rulesets visibles en B6 por decisión B5: no imponer restricciones a otros integrantes.
- Worktree de integración: AGENTS v2.1 adoptado según informe Codex posterior a R10-C; históricos TPP-code y p00-piloto mantienen versión histórica, p00-r9-integrado v2.0; no reutilizarlos para nuevas tareas. Futuros Worktrees adoptan v2.1 o posterior aprobada. B6 verificó 4 HEAD, 4 índices, árboles limpios y 12 referencias locales mediante informe del responsable; R10-C reportó preservación de los tres Worktrees ajenos e índices y adopción en integración. E5 debe verificar estado local de la publicación, no presumirlo.

## Evidencia de calidad, decisiones y responsabilidades

R8: D01–D60 preservadas textualmente en AGENTS v2.1; 15 secciones y 22 precisiones de R8 conservadas. R8-D3 contrastó síntesis, no conversación primaria; H11/H14 ejecución D00; RD3-01 corregida; E2-05 D00; publicación R8 y verificación posterior reportadas, 7 blobs contrastados; no nueva auditoría histórica semántica ni SHA-256 remoto independiente. Mantener las fuentes originales y el historial de hallazgos. R10-C añade SEC-01–10, B4-D01–06, B5-D01–10 (26 decisiones), trazadas en AGENTS y [security-controls.md](security-controls.md). El total de 92 identificadores (60+26+6 de R10-D) no incluye todas las decisiones históricas del rediseño ni las 22 precisiones como decisiones nuevas.

Jira y anexos aprobados son autoridad normativa; GitHub, estado versionado; ejecución y pruebas, evidencia de comportamiento. ChatGPT coordina arquitectura, diagnóstico, planificación y revisión; escrituras Jira solo con autorización expresa. Codex Local implementa en una rama de tarea/Worktree autorizado por sesión, Jira exclusivamente lectura; integración es referencia de lectura/verificación para Codex. Responsable realiza aceptación manual, despliegue y merge autorizado; no force push, reescritura de historia compartida ni merge por Codex. Toda operación sensible exige aprobación individual, nunca persistente. Relates no es dependencia automática. Preservar concurrencia ajena, detener ante conflicto material y no redefinir requisitos.

Gates de [testing-quality-gates.md](testing-quality-gates.md), sin modificación: ≥95 % en cada métrica unitaria aplicable (backend líneas y ramas; frontend líneas, ramas y funciones; monitoring, ML y otros ejecutables métricas equivalentes). ≥95 % código nuevo/modificado desde primer cambio ejecutable; global por componente al cierre integral; baseline y deuda D00. 100 % pruebas y criterios obligatorios con evidencia; no regresiones no autorizadas, ni aumento de deuda bajo el mínimo, no redondeo favorable, no promedios entre componentes/métricas, no exclusiones sin aprobación, no aserciones debilitadas. TDD cuando corresponda, reproducción de defecto, pruebas positivas/negativas/límites, contratos, integración, seguridad, E2E, regresiones acumulativas, revisión independiente, aceptación manual y revalidación postmerge. D00 debe entregar metodología diferencial reproducible, universo, denominadores, herramientas, baseline y CI aplicable aprobados antes del primer incremento ejecutable. No presumir CI funcional.

## Piloto, incidentes y controles de seguridad

R9: RED 26 errores esperados; GREEN e instrumentación 26/26; 10/10 criterios experimentales; 12/12 líneas y 6/6 ramas, cero exclusiones en único módulo medido. No extrapolar al producto. GREEN/REFACTOR originales idénticos; nueva ejecución controlada complementa, no demuestra dos ejecuciones históricas. INC01: búsqueda recursiva HOME, recursos/entornos ajenos y dependencia cacheada; solicitudes macOS rechazadas; no se acredita retrospectivamente ausencia de lecturas personales/exfiltración ni se afirma que ocurrieron sin evidencia. Wheel coverage 7.16.1 registrado SHA-256 `070acb9da788dff743a4d36fc015feee12d68f0349959017542017c79f59c21c`; descarga oficial informada en ejecución nueva, wheel no recibido para recalcular. README actualizado, originales conservados, 14 archivos de nueva evidencia. R9-D EDH-21: referencias y metadatos, 28 objetos Git, no equivalencia binaria Jira; divergencias de nomenclatura R3, B-R3-01/02 Jira vs documentación, BFF/A16 y correspondencias adicionales a D00.

INC02: regla persistente específica gh pr list retirada; respaldo SHA-256 `cf01db30a4f648625b12a917a1064f84767d474dc7429b81ef0c35fd9d30339a`; matchedRules vacío; archivo default.rules vacío SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`; configuración general intacta SHA-256 `bb0d82817c49c66f5c3906097b86535df92a9c70607c0d5910ce4afd4ef82ec6`. No revoca credenciales ni acredita inexistencia universal de otras políticas. No restaurar regla ni repetir piloto.

Perfil `fiuba-development`, SHA-256 `057d988bcd5bf2af21ac0d4e62273599ca1d1cd3ce61e88967def96a48ddabe4`, Codex 0.177.4 observado, razonamiento High, on-request. Iniciar desde Worktree autorizado con `codex --profile fiuba-development`; verificar /status y /mcp, alcance y base. No publicar TOML personal. Lectura de AGENTS permitida; testigo externo denegado; os.access preliminar y EPERM log npm. No aislamiento exhaustivo, no prueba universal de escritura ni red. Configuración red directa deshabilitada; no certificación de canales MCP/elevados. Cuatro herramientas Atlassian: getAccessibleAtlassianResources, getJiraIssue, listJiraIssueComments, searchJiraIssuesUsingJql. Apps deshabilitadas; 13 herramientas codex_tui visibles, prohibición normativa, no bloqueo técnico; OAuth no reducido. No búsqueda de HOME, recursos personales, venv ajenos; dependencia faltante bloquea; procedencia e integridad; no ocultar permisos; finalizar auxiliares; suspender ante privacidad inesperada. Aplicar SEC-01–10 y controles compensatorios B4/B5 completos, no solo este resumen. AGENTS no es frontera técnica. No se certificó exhaustivamente configuración de privacidad macOS.

Git 2.37.0, Python 3.12.14, Node 16.15.1, npm 8.13.1 (consulta versión por Node; ejecución directa denegada, log externo EPERM); Docker 29.9.3 / Compose 5.7.1 fuera del sandbox. Git lectura verificada, escrituras elevadas con perfil nuevo no ensayadas; instalación de dependencias y compatibilidad productiva D00. Docker daemon no certificado con perfil; aprobaciones puntuales o ejecución manual. F2/overrides y servidor compartido: advertencia informativa, no retirar restricciones; no certificación de todos los modos. Errores iniciales de sintaxis sandbox, transporte codex_tui, ruta cat y variable Zsh no fueron pruebas de denegación; corregidos y revalidados. Detalle íntegro en security-controls.md, worktrees-environments.md y evidence-standard.md.

## Traspaso obligatorio a D00 (sin iniciar)

D00 audita el producto completo: frontend, backend, ML, monitoring, infraestructura, datos, seguridad, contratos, observabilidad y flujos. Recuperar primero commit final E5 y referencias reales, AGENTS v2.1, documentación de ingeniería, CONTROL histórico, I01–I17 y Jira/adjuntos aprobados. No convertir una propuesta en requisito ni implementar durante diagnóstico. Registrar discrepancia, propietario, consumidor, fuente y revisión, evidencia, estado y dependencia real por criterio. Clasificar implementado/verificado, parcial, no implementado, discrepante, bloqueado o no verificado con pruebas y alcance; no inferir por nombres de archivos, tarjetas o contenedores.

I17: 21 US vigentes y una retirada (US-09), no 21 implementadas; 4.425 registros A20 no son pruebas independientes/ejecutadas; 103 condiciones A21 (101 históricas, dos OPEN_PROPUESTO), cero certificadas por I17. 290 adaptaciones, 322 candidatos I10 (34 precisiones, 288 aserciones), 60 reglas; propiedad/cobertura exhaustiva no acreditadas. 454 declaraciones de interfaces no endpoints activos; 10 operaciones públicas propias I17; 83 hallazgos T07, H01–H08 no reconstruidos, 28 observaciones visuales no certifican React. A22/A25, T08–T13 y CONTROL anterior prevalecen para detalle; preservar 352 adjuntos históricos inventariados y no eliminar. B-R3-01/02 exclusivamente documentales. Mantener P04 I08 cinco gates, dos correspondencias reconstruidas, 43 escenarios/76 vínculos; QA-P09A-09, CAT-04, I11-G06, I14-G05, I15-G11, doce I16 y restantes; equivalencias EDH-36/11/154, ADF/HTML/render, binarios Jira, SDK/manifest/artifactRef, runtime, ACL/migraciones/restore, perfiles técnicos/audiencias, snapshots/posiciones, topología/broker y cobertura. No declarar exhaustividad, no cerrar ni renumerar gates por inferencia. Conciliar cada gate con evidencia efectiva.

Infraestructura R7: investigar fallo de import realm Keycloak (invalidPasswordMinSpecialCharsMessage observado), setup incompleto, versiones no conciliadas, XA, health checks, imágenes no fijadas, exposición de puertos y consumo SonarQube; causas raíz no confirmadas. No cambiar Docker, datos, redes ni recursos ajenos durante auditoría sin autorización específica; un ambiente completo activo a la vez como punto de partida, capacidad medida. Inventariar runtime efectivo, Compose, locks, dependencias, CI y pruebas; distinguir disponibilidad de herramientas y operación real. R8 H11/H14 y metodología de cobertura/conciliación gates son entregables D00, no deuda omitida.

Orden de A24 es propuesta: fundamentos I01/I02/I05/I07 y auditoría I06; administración I03/I04; categorías I08 y modelos I09; versiones I10 y contratos I17 (validador/persistencia antes de publicación); catálogo I11/I14, favoritos I12, rating I13; inferencias I15, métricas I16 y moderación I17; regresión acumulativa. D00 valida dependencias reales y reutilización de ramas históricas antes de fijar incrementos; no usar IDs históricos como planificación ejecutable automática. Entregar matriz trazable, baseline/deuda, riesgos y bloqueos, metodología diferencial aprobable, DAG de dependencias y plan maestro priorizado por incrementos con alcance, responsables, aceptación, pruebas y gates. D00 y cada escritura/implementación requieren su autorización propia.

## Registro vigente de incrementos (a completar después de D00)

| ID | Jira | Dependencias reales | Base | Estado | Evidencia | PR / commit integrado | Bloqueos |
|---|---|---|---|---|---|---|---|

## Antecedente histórico íntegro — CONTROL al preparar R8-E1

El texto siguiente se conserva sin cambios, incluidos estados y rutas históricas. Sus declaraciones de pendiente son las de aquella fecha, no el estado vigente. No se introducen nuevas rutas personales ni credenciales.

# Control maestro de implementación

Aplicación: desde la incorporación autorizada y verificada de la versión 2.0. No sustituye `docs/keycloak-redesign/CONTROL.md`. Fecha de preparación: 13/12/2026.

| Etapa | Estado de referencia | Evidencia / condición |
|---|---|---|
| P00-R1 a R4 | Cerradas en alcance inicial | Diagnóstico, instalación, autenticación, seguridad inicial |
| P00-R5 | Cerrada en alcance ensayado | R5-A a F; escritura piloto y denegaciones ajenas, Git con aprobación puntual; no aislamiento absoluto |
| P00-R6 | Cerrada en alcance inicial | Jira lectura y anexos Git; equivalencia binaria Jira no verificada |
| P00-R7 | Cerrada en alcance inicial | docker info con aprobación individual; administración no certificada |
| P00-R8-A/B | Cerradas | Diagnóstico v1.0 y aprobación D01–D60 |
| P00-R8-C | Cerrada | Paquete candidato inicial preparado |
| P00-R8-D1 | Cerrada | Auditoría inicial: 56/60 completas, 17 hallazgos |
| P00-R8-D2 | Cerrada | C01–C06 aprobados, paquete corregido |
| P00-R8-D3 | Cerrada documentalmente | 60/60, 15/15, 22/22; RD3-01 corregida en esta preparación; contraste de fuente primaria por autor, auditoría de síntesis por Codex |
| P00-R8-E | Preparación definitiva | Auditoría de bytes finales y autorización de publicación pendientes |
| P00-R8-F | Pendiente | Verificación de incorporación y adopción por Worktree |
| P00-R9 | Parcial | Piloto integrado sobre entorno aislado pendiente |
| P00-R10 | Pendiente | Certificación |
| D00 | Pendiente | Auditoría integral tras certificación P00 |

Avance al preparar R8-E1: 7/10 etapas P00 cerradas en su alcance; R8 y R9 parciales, R10 pendiente.

Línea base histórica I17: `efd0daeb9992e84df6cfc16561e4fffb293c2c76`, rama `redisenio-keycloak`; commit de cierre recuperado de GitHub y sincronizado fast-forward, CONTROL.md único archivo modificado (74 inserciones). I01–I17 cerrados documentalmente con salvedades; 4.425 registros de aceptación no equivalen a pruebas ejecutadas; 103 condiciones/gates inventariados, cero certificados por I17. Preservar íntegramente `docs/keycloak-redesign/CONTROL.md`, A22/A25 y demás fuentes y salvedades; no autoriza código, migraciones, producción ni cierre de gates.

Rama de integración aprobada `desarrollo-integral`, Worktree `~/Documents/fuentes/TPP-worktrees/integracion`, creada desde la base I17. Último estado informado R5-E3: histórico e integración limpios en la base; piloto `chore/p00-piloto` limpio en `bf0c78be6fdefe8dae6a25dc633a3d95c84b6f76` (no integrar ni publicar). Aprobaciones puntuales de git add y git commit, índices ajenos y ocho referencias ajenas intactos. Advertencia F2 pendiente de identificación antes de R10. No se afirma estado remoto actual de las ramas nuevas ni se certifica aislamiento absoluto. Verificar nuevamente base, original y destinos antes de publicar. Registrar adopción por Worktree en R8-F; piloto no adopta automáticamente la nueva versión.

## Registro de incrementos (a completar después de D00)

| ID | Jira | Dependencias reales | Base | Estado | Evidencia | PR / commit integrado | Bloqueos |
|---|---|---|---|---|---|---|---|

Los IDs I01–I17 identifican el rediseño documental histórico; la nomenclatura de implementación se definirá después de D00. No inventar tareas ni fechas. D00 identifica código existente, brechas, cobertura inicial, deuda e incidencias; incluye fallo de arranque Keycloak durante importación de realm, setup pendiente, versiones no conciliadas, advertencia XA, health checks, exposición y consumo de SonarQube. Causas raíz no confirmadas quedan como hipótesis. No modificar Jira ni infraestructura por este registro.

D00 debe conciliar gates y regresiones históricas con sus salvedades, y producir metodología diferencial aprobada antes del primer incremento ejecutable. No confundir cierre documental con certificación operativa.
