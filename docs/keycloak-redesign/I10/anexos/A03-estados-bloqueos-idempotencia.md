# A03 — Máquina de estados, bloqueos e idempotencia

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

## Transiciones
- Versión BORRADOR→PUBLICADA→RETIRADA, sin reversión; delete físico sólo de BORRADOR nunca publicado. SemVer manual `MAJOR.MINOR.PATCH`, unicidad por modelo y reserva irreversible tras publicación.
- Primera publicación **histórica** del modelo asigna primera recomendada en la misma transacción; posteriores publicaciones no reasignan automáticamente ni si la recomendada está null.
- Recomendación única entre PUBLICADAS o null; el propietario retira su recomendada con sustituta publicada cuando hay otras, o sin ella si es la única. Retiro administrativo puede dejar null.
- Clonar PUBLICADA/RETIRADA de modelo PUBLICADO crea nuevo BORRADOR con nuevo SemVer, sin copiar artefacto, historial, estado ni recomendación.

## Serialización EDH-71
- Un `READ COMMITTED` / conexión, locks categoría(s) UUID asc., modelo, versiones UUID asc., dependencias; verificación bajo locks antes de mutar.
- Tres intentos **totales** para 40P01, 40001 y 55P03; `409 RESOURCE_BUSY` agotado, no retry de 23505 funcional ni de commit incierto. Backoff 50/100ms y timeout 5s eran candidatos sin certificación runtime.
- Carreras: first publish×first publish; publish×category deactivate; publish×model retirement; publish×upload; edit×publish; recommend×retire; CONFIRMED×retire.

## Idempotencia por operación
- CREATE/CLONE UUIDv4 obligatoria; PUBLISH/RETIRE opcional. Clave normalizada por actor+operación+scope+request fingerprint, 24h configurable. Replay equivalente devuelve resultado original tras reautorizar; fingerprint distinto 409. No confundir con requestId de inferencia.
- PATCH/PUT métricas/DELETE no adquieren automáticamente este contrato; no retry ciego. No-op no genera evento funcional.

## Aceptaciones CONFIRMED
- Reserva no equivale a aceptación. La confirmación durable en Catálogo es punto de linearización frente a retiro; confirmación previa permite ejecución posterior, aunque MATERIALIZED tarde en aparecer. Un commit ambiguo debe resolverse por requestId.

## Pendientes/Pruebas
- Contratos físicos de locks/recuperación deben probarse con PostgreSQL real. G03/G04 abiertos. Owner EDH-88/92/71/112; matriz R08-CR.
