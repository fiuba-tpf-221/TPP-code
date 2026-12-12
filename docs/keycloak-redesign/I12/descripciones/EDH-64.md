# US-19 — Favoritos de modelos (EDH-64)

**Como consumidor**, quiero marcar modelos como favoritos para acceder fácilmente a los modelos que prefiero utilizar. Épica EDH-56. Diseño integral EDH-130 e implementación EDH-131–136. Rediseño Keycloak I12, decisiones I12-D01–D38.

## Reglas funcionales

Cualquier usuario humano autenticado puede administrar sus propios favoritos sin permiso funcional específico; incluye rol Consulta y propietario de un modelo. Favorito pertenece al par usuario-modelo, no a versión, con máximo una relación vigente. Identidad proviene del Principal de Keycloak validado, no del request; ningún usuario puede actuar por otro. Se preservan relaciones históricas al migrar y al cerrar un ciclo.

Agregar o quitar requiere modelo elegible en catálogo: PUBLICADO y al menos una versión PUBLICADA con contratos completos conforme I11; recomendada opcional. Para modelo inexistente, 404; para BORRADOR, RETIRADO o sin versión elegible, 409, sin cambios. Baja lógica sólo del vigente. Repetir PUT sobre vigente o DELETE sin vigente en modelo elegible devuelve estado confirmado sin duplicación ni nuevo evento. Una nueva alta tras baja crea otro ciclo. Si pierde elegibilidad, se oculta de catálogo y «Mis favoritos», preservando vigente/histórico sin permitir gestión histórica. Si recupera elegibilidad por publicación válida según I10, reaparece el mismo ciclo vigente. No reactivar modelo RETIRADO fuera de las reglas existentes. T-4 y T-14 de EDH-56 prevalecen sobre la redacción histórica «mientras permanezca PUBLICADO»; no gestión ni vista de históricos en MVP.

Catálogo/detalle muestran estrella vacía/rellena del usuario y contador público de vigentes de modelos elegibles. Cero confirmado es distinto de desconocido. Agregar/quitar sin modal; no cambiar visual ni count antes de confirmación backend. No optimismo ni doble envío; error/resultado incierto requiere reconsulta, no replay automático. «Mis favoritos» reutiliza CatalogPage de EDH-61/I11, filtro onlyFavorites combinado con búsqueda/filtros antes de total/ranking/page, orden global FAVORITES_ASC/DESC y página 20. Si vacío confirmado ofrecer quitar filtro o volver al catálogo; no simular vacío por error. Estado y respuesta aislados entre identidades/sesiones.

Altas y bajas efectivas se auditan atómicamente (usuario, modelo, ciclo, operación, instante, trace); no fallos, lecturas, no-op, migración técnica, retiro ni reaparición. Contador local, no evento de dominio de métricas. No servicio/BD/pantalla adicional, comentarios o favoritos por versión.

## Criterios de aceptación (20 IDs históricos conservados)
1. **CA01** — Alta sólo de modelo PUBLICADO con versión PUBLICADA elegible y contratos completos; 200 y ciclo único.
2. **CA02** — Máximo un ciclo vigente por subject/modelo; no-op no duplica.
3. **CA03** — Baja lógica únicamente de vigente y modelo elegible conforme T-14; no disponible 409, historial intacto.
4. **CA04** — Contador SQL de ciclos vigentes de modelos elegibles; cero real distinto de desconocido.
5. **CA05** — Excluir inelegibles en universo previo a rank/page y revalidar; no cerrar ciclo.
6. **CA06** — Preservar id, tiempos y ciclos cerrados/vigentes ocultos, sin API histórica ni evento de métricas.
7. **CA07** — Principal humano válido sin permiso funcional adicional, incluido rol Consulta.
8. **CA08** — FK modelo UUID, par subject/modelo; cambios de versión no crean otros ciclos.
9. **CA09** — No excluir propietario de modelo elegible; misma API y reglas.
10. **CA10** — Recomendación opcional; exigir al menos una versión publicada elegible, no recomendada.
11. **CA11** — Mostrar bool confirmado del actor; desconocido no se representa como false.
12. **CA12** — Sólo 200 confirmado actualiza estrella/contador, sin modal; recarga fallida no deshace éxito.
13. **CA13** — onlyFavorites EXISTS por subject y modelos elegibles antes de total/rank/page.
14. **CA14** — AND con filtros I11; filtros versión simultáneos; no ranking local parcial.
15. **CA15** — FAVORITES_ASC/DESC global, empate nombre CI/modelId, antes de paginar.
16. **CA16** — COUNT(deleted_at IS NULL) para elegibles, histórico cerrado no cuenta.
17. **CA17** — Vacío confirmado con acción quitar filtro/volver; error no equivale a vacío.
18. **CA18** — EDH-71, lock par, unicidad parcial y estado/count coherentes antes de commit.
19. **CA19** — Un evento por cambio efectivo confirmado; no por no-op/fallo/migración/retiro.
20. **CA20** — Principal validado y subject exacto, sin identidad en request; aislar estado UI por sesión.

## Integración y referencias

EDH-61/103–111 son propietarios del catálogo; EDH-130–136 de favoritos; EDH-25/38 e I05 de seguridad y transporte. [I11 contrato catálogo](../../I11/anexos/A01-catalog-public.openapi.yaml). Los criterios históricos originales y sus casos individuales están en A06; los IDs no se renumeran. Preservar imagen histórica `a_clean_modern_ui_wireframe_layout_dashboard_lis.png` (ID 10084) hasta I17; ilustrativa, no fuente normativa de arquitectura ni revisión visual certificada. No nuevo adjunto en esta historia.
- [A01 — A01-favorites-public.openapi.yaml](../anexos/A01-favorites-public.openapi.yaml) — referencia normativa; no duplicar adjunto.
- [A05 — A05-catalogo-frontend.md](../anexos/A05-catalogo-frontend.md) — referencia normativa; no duplicar adjunto.
- [A06 — A06-aceptacion.csv](../anexos/A06-aceptacion.csv) — referencia normativa; no duplicar adjunto.
- [A07 — A07-dependencias-gates.md](../anexos/A07-dependencias-gates.md) — referencia normativa; no duplicar adjunto.
## Estado y definición de terminado
Candidato documental I12 para aprobación R4 y publicación R5 autorizada. No implica implementación, despliegue ni aceptación ejecutada. Todos los gates aplicables OPEN y registros A06 PENDIENTE. Mantener estados, responsables, prioridades y adjuntos históricos; ningún nuevo Block. La implementación termina sólo con código revisado, contratos y migración real conciliados, pruebas reproducibles con expected/actual y evidencia CI, y defectos/gates resueltos. Los propietarios externos conservan sus responsabilidades.
