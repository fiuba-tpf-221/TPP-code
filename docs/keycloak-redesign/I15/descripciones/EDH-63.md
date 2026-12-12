# US-18 – Historial y repetición de inferencias

## Objetivo y alcance
Consultar historial privado y repetir deliberadamente ejecuciones anteriores.

## Especificación de implementación
Autenticación humana y propiedad exacta issuer/sub; no exige predictions.use para lectura ni gestión de modelos. Historial de los cinco estados aun retirados; nombre actual de Catálogo sin duplicar snapshot de nombre. Buscar coincidencia parcial case-insensitive por ID o nombre; trim del texto, OR interno y filtros AND por estado, modelo, fechas inclusivas. Resolver todas las páginas de IDs candidatos antes del SQL global; error si dependencia indispensable no completa. Orden requested_at,id estable asc/desc, base 1, 20 filas, totalItems/totalPages, vacío diferenciado y refresh manual. Detalle con fechas/duración nulas cuando no conocidas, input original y resumen sin output completo; sólo EXITOSA descarga válida, no parcial. Ajeno/inexistente indistinguible 404.
Repetición requiere predictions.use y origen propio EXITOSA/FALLIDA, modelo y versión exacta PUBLICADOS. GET rerun-context no ejecuta; precarga entrada y versión original, conserva/reemplaza archivo protegido mediante token acotado. Revalida ownership, token, contrato y elegibilidad al POST; retiro previo a CONFIRMED 409 sin alterar origen. Nueva clave, nueva ejecución, referencia al origen inmediato inmutable, admite cadenas sin árbol MVP. No repetir automáticamente por pérdida de respuesta ni cambiar versión silenciosamente. T-3: repetición sólo EXITOSA/FALLIDA propia y publicación exacta, con predictions.use. T-18: nombre de modelo referenciado, inmutable desde primera publicación, sin snapshot redundante. T-19: retiro previo a confirmación impide nueva aceptación sin alterar historia. Referencias EDH-59/60/61/62; conservar wireframe EDH-63_wireframe_historial_inferencias.png.

La rama POST con token histórico exige originExecutionId (PR15); si no se puede comprobar propiedad, elegibilidad o integridad no emitir ni consumir token. El historial es paginado máximo 20, sin permiso predictions.use para lectura.

## Criterios de aceptación
- **EDH-63-CA-01**: Cualquier usuario autenticado puede acceder a «Mis inferencias», sin requerir permisos de gestión de modelos.
- **EDH-63-CA-02**: Cada usuario consulta exclusivamente sus propias ejecuciones, incluidas EXITOSA, FALLIDA, RECHAZADA y las que están en procesamiento.
- **EDH-63-CA-03**: El historial presenta como mínimo identificador, fecha de solicitud, modelo, versión y estado.
- **EDH-63-CA-04**: El historial conserva ejecuciones de modelos y versiones posteriormente retirados.
- **EDH-63-CA-05**: Se puede buscar por identificador o nombre de modelo con coincidencia parcial y case-insensitive.
- **EDH-63-CA-06**: Se aplica trim al texto de búsqueda.
- **EDH-63-CA-07**: Se puede filtrar por estado, modelo y rango de fechas de creación.
- **EDH-63-CA-08**: Los filtros se combinan entre sí y con la búsqueda usando AND entre criterios diferentes.
- **EDH-63-CA-09**: El orden predeterminado es fecha de creación descendente y se permite invertirlo.
- **EDH-63-CA-10**: Se muestran 20 ejecuciones por página, con navegación entre páginas.
- **EDH-63-CA-11**: Cuando no existen ejecuciones, se muestra un estado vacío informativo.
- **EDH-63-CA-12**: Cuando una búsqueda o filtros no arrojan resultados, se informa y se ofrece «Limpiar filtros».
- **EDH-63-CA-13**: El usuario puede actualizar manualmente el historial para conocer los estados recientes.
- **EDH-63-CA-14**: Se puede acceder al detalle de cualquier ejecución propia, independientemente de su estado.
- **EDH-63-CA-15**: El detalle muestra identificador, modelo, versión exacta, estado, fecha de solicitud, inicio, finalización y duración cuando corresponda.
- **EDH-63-CA-16**: Se permite consultar el input original.
- **EDH-63-CA-17**: Para entradas con archivos, se identifica el archivo y se permite recuperar el contenido persistido.
- **EDH-63-CA-18**: Se presenta un resumen del resultado sin mostrar el output completo en pantalla.
- **EDH-63-CA-19**: Solo EXITOSA permite descargar el output completo, con los formatos de EDH-62.
- **EDH-63-CA-20**: FALLIDA y RECHAZADA presentan errores comprensibles, sin información técnica sensible.
- **EDH-63-CA-21**: Los outputs parciales o inválidos conservados de ejecuciones FALLIDAS no se presentan como resultados exitosos.
- **EDH-63-CA-22**: Repetición sólo desde EXITOSA/FALLIDA propia, modelo y versión publicados, con predictions.use.
- **EDH-63-CA-23**: RECHAZADA, PENDIENTE y EN_EJECUCION no ofrecen «Volver a ejecutar».
- **EDH-63-CA-24**: Si modelo o versión están RETIRADOS, se permite consultar el detalle histórico, pero no repetir.
- **EDH-63-CA-25**: «Volver a ejecutar» abre el formulario EDH-62 con versión exacta e input originales precargados.
- **EDH-63-CA-26**: El usuario puede modificar el input precargado antes de ejecutar.
- **EDH-63-CA-27**: La repetición no inicia automáticamente: el usuario debe confirmar mediante «Ejecutar».
- **EDH-63-CA-28**: La nueva solicitud revalida el estado PUBLICADO de modelo y versión y el cumplimiento del contrato de entrada.
- **EDH-63-CA-29**: Cada repetición crea una nueva ejecución con identificador único y no reutiliza el resultado.
- **EDH-63-CA-30**: La nueva ejecución referencia a su ejecución origen, incluso con input modificado.
- **EDH-63-CA-31**: Backend verifica identidad exacta issuer/sub y ownership; repetición además requiere predictions.use; ajeno o inexistente 404 indistinguible.
- **EDH-63-CA-32**: Si modelo o versión dejan de estar PUBLICADOS mientras se prepara una repetición, su solicitud se rechaza al intentar ejecutarla, sin alterar el histórico original.
- **EDH-63-CA-33**: El filtro por rango de fechas es inclusivo en ambos extremos, según fecha y hora de creación.
- **EDH-63-CA-34**: Al repetir una ejecución con CSV o imagen, se recupera el archivo original y el usuario puede mantenerlo o reemplazarlo.
- **EDH-63-CA-35**: Cuando existe una ejecución origen, el detalle muestra un enlace a ella para facilitar trazabilidad, sin requerir árbol de ejecuciones en el MVP.

## Contratos, dependencias y evidencias
[A01-inferences-public.openapi.yaml](../anexos/A01-inferences-public.openapi.yaml); [A09-historial-repeticion.md](../anexos/A09-historial-repeticion.md); [A10-frontend-inferencias.md](../anexos/A10-frontend-inferencias.md); [A14-aceptacion-trazabilidad.csv](../anexos/A14-aceptacion-trazabilidad.csv). Los anexos tienen propietario único según A15; usar referencias, no duplicar adjuntos. Conservar relaciones existentes y gates I01–I14. Matriz A14 conserva texto original y adaptación; ningún escenario se declara ejecutado. Implementación debe adjuntar evidencia CI reproducible; no cambiar estado Jira por aprobación documental.
