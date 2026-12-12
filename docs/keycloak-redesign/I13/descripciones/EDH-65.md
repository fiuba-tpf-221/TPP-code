# EDH-65 — US-20 – Rating de modelos

Diseño objetivo I13; candidato a aprobación R4, no implementación certificada. Keycloak/tpp_security I01/I02, issuer exacto y sub opaco, traceId W3C no nulo; sin BFF autónomo, Session API ni X-Internal-Context. Sin acceso directo a bases ajenas. Mantener I01–I12 y adjuntos históricos hasta I17.

## Historia y reglas funcionales
Como consumidor quiero calificar modelos que intenté utilizar para expresar mi valoración y ayudar a otros usuarios del catálogo.

Cualquier usuario humano autenticado, incluso sin permisos funcionales adicionales, puede calificar si es elegible. El backend obtiene identidad del Principal, nunca de userId de cliente. El propietario no puede calificar su propio modelo; la propiedad no se transfiere. Para alta se exige al menos una ejecución formal EXITOSA, FALLIDA o RECHAZADA registrada por backend en cualquier versión histórica; PENDIENTE, EN_EJECUCION y errores exclusivos de frontend no habilitan. Modificación de rating existente no exige otro intento. Modelo PUBLICADO con al menos una versión PUBLICADA elegible conforme I11 (contratos completos) y recomendada opcional. BORRADOR/RETIRADO o PUBLICADO sin versión elegible impiden alta/modificación; conservar historial. Si recupera elegibilidad por transición permitida, reanudar sin generar evento por reaparición; no reactivar RETIRADO contra I09/I10.

Rating entero 1–5 por modelo (no versión), único por usuario/modelo. Puede modificarse ilimitadamente si se cumplen precondiciones; no DELETE, medias estrellas, reseñas ni comentarios. Repetir valor vigente es no-op, sin modificar timestamps ni generar evento. Alta/cambio efectivo se audita atómicamente con actor/modelo/fecha/old/new; ningún fallo o no-op se audita como cambio funcional. Promedio aritmético de valores persistidos, count usuarios; presentación un decimal, ranking sin redondeo a precisión visual. Sin ratings confirmados: null/0 y «Sin calificaciones»; indisponibilidad separada. Catálogo y detalle muestran agregados; detalle rating propio. Ranking global ASC/DESC, sin ratings al final en ambos sentidos, count DESC, nombre CI ASC, UUID ASC; filtros antes de rank, página 20 luego de ordenar. No confundir rating con favoritos ni con métrica de uso. Concurrencia no duplica filas; sólo estados comprometidos.

EDH-56 T-4: PUBLICADO sin versión PUBLICADA no permite alta ni modificación; relaciones históricas conservadas. T-7: sólo RECHAZADA formal persistida habilita; error exclusivo frontend no crea ejecución. T-17: «Última ejecución» de métricas sigue fecha de solicitud más reciente registrada sin importar estado, no inferir éxito; pertenece al dueño de métricas. Mantener las precisiones transversales del 08/10/2026. EDH-61/64 y EDH-59/62 son dependencias, no nuevas funcionalidades. Wireframe histórico de EDH-65 preservado, no revisado visualmente; A05 adapta estados de UI.

## Criterios de aceptación CA1–CA30
1. Solo usuarios con al menos un intento de ejecución sobre el modelo pueden calificar.
2. Los intentos EXITOSA, FALLIDA o RECHAZADA habilitan el rating independientemente del resultado.
3. El propietario no puede calificar su propio modelo.
4. Solo se aceptan calificaciones enteras de 1 a 5.
5. Cada usuario mantiene una única calificación vigente por modelo.
6. Puede modificar su calificación mientras el modelo esté PUBLICADO.
7. Los modelos RETIRADOS no permiten altas ni modificaciones.
8. El catálogo y el detalle muestran promedio y cantidad de calificaciones.
9. Los modelos sin ratings muestran «Sin calificaciones», no cero estrellas.
10. Altas y modificaciones exitosas quedan auditadas.
11. Cualquier usuario autenticado puede calificar sin permiso específico cumpliendo elegibilidad.
12. Una ejecución sobre cualquier versión habilita la calificación, sea o no recomendada o reciente.
13. Los intentos EXITOSA, FALLIDA o RECHAZADA habilitan la calificación.
14. El backend valida elegibilidad e impide registrar o modificar calificaciones de otro usuario.
15. Solo valores enteros de 1 a 5, sin fracciones ni medias estrellas.
16. Una sola calificación vigente por usuario y modelo independientemente del número de ejecuciones.
17. Puede modificarla cuantas veces quiera mientras esté PUBLICADO sin realizar otra ejecución.
18. No se permite eliminar calificaciones; solo modificar su valor.
19. Solo se registra rating numérico, sin comentarios ni reseñas.
20. Seleccionar el valor vigente no genera modificación persistida ni auditoría.
21. Los modelos BORRADOR no admiten altas ni modificaciones.
22. Un PUBLICADO sin versión recomendada permite calificar si existe al menos una versión PUBLICADA y se cumple elegibilidad.
23. RETIRADO conserva ratings históricos, impide altas/modificaciones y deja de aparecer en el catálogo público.
24. El promedio se calcula con media aritmética de calificaciones vigentes y se presenta con un decimal.
25. La cantidad representa usuarios con calificación vigente, excluyendo modificaciones históricas.
26. Catálogo y detalle muestran promedio y cantidad; detalle muestra rating propio cuando corresponda.
27. Sin ratings se muestra «Sin calificaciones» y no cero estrellas.
28. El catálogo permite ordenar por promedio ascendente o descendente. Empates: mayor cantidad, luego nombre ascendente. Sin ratings al final en ambos sentidos.
29. Altas y modificaciones exitosas se auditan con usuario, modelo, fecha/hora, valor anterior cuando corresponda y nuevo. Fallos y operaciones sin cambios no se auditan.
30. En concurrencia hay a lo sumo una calificación vigente por usuario y modelo; promedio y contador reflejan el estado persistido.

## Anexos técnicos
**Propios:** ninguno; consultar referencias.
**Referencias compartidas:** [A01-rating-public.openapi.yaml](../anexos/A01-rating-public.openapi.yaml), [A03-dominio-elegibilidad-concurrencia.md](../anexos/A03-dominio-elegibilidad-concurrencia.md), [A05-catalogo-frontend.md](../anexos/A05-catalogo-frontend.md), [A07-dependencias-gates.md](../anexos/A07-dependencias-gates.md), [A09-aceptacion.csv](../anexos/A09-aceptacion.csv).

## Definición de terminado
Ejecutar los registros asignados de A09 con precondiciones, fixtures, resultados esperados/reales y evidencia; verificar gates aplicables de A07. No transición de estado por aprobación documental. Preservar metadatos y dependencias históricas; no nuevas tarjetas/Blocks.
