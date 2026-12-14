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
