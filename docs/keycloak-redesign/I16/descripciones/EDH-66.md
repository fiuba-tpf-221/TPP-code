# US-21 — Métricas de uso de modelos (EDH-66)
**Historia:** Como propietario quiero consultar métricas de uso de mis modelos y versiones para conocer su adopción y comportamiento operativo. Diseño EDH-144; implementaciones EDH-145–150. Documento normativo candidato R4 de I16; no certifica implementación.

## Comportamiento funcional
El propietario autenticado con `models.manage` accede a «Ver métricas» desde su listado administrado. No hay menú nuevo. Carga inicial y actualización exclusivamente manual; tarjetas de finalizadas, EXITOSA, FALLIDA, RECHAZADA, en proceso, usuarios únicos y última ejecución; gráfico de resultados terminales por día local, tabla PUBLICADAS/RETIRADAS y detalle por versión. Las métricas declaradas de calidad/evaluación no son estas métricas de uso. El modelo no pierde su histórico al retirarse. Una ejecución formal persistida se contabiliza una sola vez en su último estado; PENDIENTE/EN_EJECUCION forman en proceso, EXITOSA/FALLIDA/RECHAZADA formal forman finalizadas. Confirmación sin materialización y validación exclusiva frontend no cuentan; una repetición materializada tiene otro executionId. DISTINCT del par issuer/sub para usuarios únicos, no suma de versiones. Última ejecución es MAX(requestedAt) de todos los estados. Períodos 7d,30d,90d,custom,all, default 30d; hoy y N−1 días locales Buenos Aires, custom inclusivo, UTC semiabierto, all sin inferior y hasta el fin del día actual. Días vacíos se completan sólo si cobertura READY. Cero confirmado y lastExecutionAt null se distinguen de 503. El backend verifica autorización, cobertura, filtros y correspondencia recurso. No exponer datos individuales. Catálogo muestra ejecuciones EXITOSAS sólo de versiones actualmente PUBLICADAS elegibles; no se suma histórico retirado; mantiene favoritos/rating de sus propietarios. MOST_USED ordena universo elegible completo antes de paginar; si ejecución indispensable no disponible, 503; decoración null + unavailableMetrics según I11/I14. No alterar EDH-67.

## Reglas funcionales originales (26) y adaptación comprobable
**EDH-66-RF-01.** Acceso privado: únicamente el propietario del modelo con permiso «Gestión de modelos».

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S01: 200 READY sólo propietario autorizado; 401 ausente/inválido con WWW-Authenticate; 403 sin models.manage; 404 indistinguible para no propio/inexistente, sin datos privados ni bypass admin. Gate: I16-G01.

**EDH-66-RF-02.** Acción «Ver métricas» desde el listado de modelos administrados; no se agrega opción independiente al menú principal.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S04: Acción desde gestión, no menú nuevo; carga sólo tras AuthContext; conserva navegación/listado y permite histórico retirado; no inicia inferencia. Gate: I16-G10.

**EDH-66-RF-03.** Las métricas públicas son accesibles a cualquier usuario autenticado desde catálogo y detalle, sin permiso especial.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S42: Público sin models.manage/predictions.use; sólo agregados propietarios I11, favoritos/rating vigentes no alterados; EXECUTIONS null si decorativo; orden MOST_RECENT por publicación vigente no requestedAt. Gate: I16-G09.

**EDH-66-RF-04.** Métricas privadas agregadas por modelo completo o desglosadas por versión.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S05: Modelo finalized=4, successful=2, failed=1,rejected=1,inProcess=2; V1 finalizadas=3, V2=1; después finalizadas=5, exitosas=3,en proceso=1, una fila por ejecución. Gate: I16-G08.

**EDH-66-RF-05.** Los resultados definitivos son EXITOSA, FALLIDA y RECHAZADA; PENDIENTE y EN_EJECUCION no integran los contadores finalizados.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S05: Modelo finalized=4, successful=2, failed=1,rejected=1,inProcess=2; V1 finalizadas=3, V2=1; después finalizadas=5, exitosas=3,en proceso=1, una fila por ejecución. Gate: I16-G08.

**EDH-66-RF-06.** Total de ejecuciones finalizadas = EXITOSAS + FALLIDAS + RECHAZADAS.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S05: Modelo finalized=4, successful=2, failed=1,rejected=1,inProcess=2; V1 finalizadas=3, V2=1; después finalizadas=5, exitosas=3,en proceso=1, una fila por ejecución. Gate: I16-G08.

**EDH-66-RF-07.** Usuarios únicos: cada usuario se cuenta una vez por modelo y período; por versión se cuentan usuarios distintos de esa versión. El total del modelo no se obtiene sumando los de versiones.

Adaptación: Preservar regla. Identidad exacta issuer/sub; cero y disponibilidad sólo con cobertura demostrada cuando corresponda. Resultado comprobable: S06: Antes modelo=3, V1=2,V2=2; no sumar 4; actor adicional verificado distinto incrementa modelo a 4; sin normalización de sub. Gate: I16-G02,I16-G08.

**EDH-66-RF-08.** Última ejecución: fecha/hora de la solicitud más reciente registrada en el período, cualquiera sea su estado.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S07: lastExecutionAt=MAX(requestedAt) del período, no fin ni publish; transición conserva fecha; si no hay fila confirmada, last=null. Gate: I16-G08.

**EDH-66-RF-09.** Los filtros temporales se basan en la fecha de creación/solicitud de ejecución, no en su finalización.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S08: Default 30d; 7d incluye 06–12 dic, 30d 13 nov–12 dic, 90d 14 sep–12 dic; custom incluye 01/12 03:00Z y excluye 02/12 03:00Z; all sin límite inferior; todas las consultas por fecha de solicitud. Gate: I16-G08,I16-G10.

**EDH-66-RF-10.** Cada repetición de inferencia genera una nueva ejecución contabilizable, aun si reutiliza los mismos datos.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S15: Sólo ejecución formal persistida produce unidad/evento; una RECHAZADA cuenta; repetición nuevo ID +1; CONFIRMED no materializada/validación UI/heartbeat/fencing no generan evento ni conteo. Gate: I16-G04,I16-G08.

**EDH-66-RF-11.** Filtros: últimos 7, 30 y 90 días; rango personalizado; todo el histórico.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S08: Default 30d; 7d incluye 06–12 dic, 30d 13 nov–12 dic, 90d 14 sep–12 dic; custom incluye 01/12 03:00Z y excluye 02/12 03:00Z; all sin límite inferior; todas las consultas por fecha de solicitud. Gate: I16-G08,I16-G10.

**EDH-66-RF-12.** Filtro predeterminado: últimos 30 días.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S08: Default 30d; 7d incluye 06–12 dic, 30d 13 nov–12 dic, 90d 14 sep–12 dic; custom incluye 01/12 03:00Z y excluye 02/12 03:00Z; all sin límite inferior; todas las consultas por fecha de solicitud. Gate: I16-G08,I16-G10.

**EDH-66-RF-13.** Tabla comparativa por versión, incluyendo versiones retiradas e identificación de su estado.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S10: Serie día local ascendente tres series terminales, días del rango sin datos en 0 sólo READY, mantiene retiradas y sus estados; todos aplican mismo filtro, no suma únicos por versión.; S12: Seis tarjetas más última ejecución; gráfico diario tres series; tabla y estado retirado textual; detalle usa usage-metrics; sólo carga inicial/cambio filtro/manual, sin polling, sin PII. Gate: I16-G08,I16-G10.

**EDH-66-RF-14.** Tarjetas de indicadores y gráfico temporal de ejecuciones diferenciado por EXITOSA, FALLIDA y RECHAZADA.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S12: Seis tarjetas más última ejecución; gráfico diario tres series; tabla y estado retirado textual; detalle usa usage-metrics; sólo carga inicial/cambio filtro/manual, sin polling, sin PII. Gate: I16-G10.

**EDH-66-RF-15.** Gráfico de granularidad diaria para MVP.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S10: Serie día local ascendente tres series terminales, días del rango sin datos en 0 sólo READY, mantiene retiradas y sus estados; todos aplican mismo filtro, no suma únicos por versión. Gate: I16-G08.

**EDH-66-RF-16.** Carga al abrir pantalla y acción manual «Actualizar», sin refresco automático.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S12: Seis tarjetas más última ejecución; gráfico diario tres series; tabla y estado retirado textual; detalle usa usage-metrics; sólo carga inicial/cambio filtro/manual, sin polling, sin PII. Gate: I16-G10.

**EDH-66-RF-17.** Los modelos retirados conservan la consulta privada de métricas históricas.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S30: Público 130→50 al retiro; privado 250 inicialmente y preserva todas, ejecución tardía sólo histórica; no volver a publicar RETIRADA; modelo retirado ausente de catálogo.; S04: Acción desde gestión, no menú nuevo; carga sólo tras AuthContext; conserva navegación/listado y permite histórico retirado; no inicia inferencia. Gate: I16-G09,I16-G10.

**EDH-66-RF-18.** Las versiones retiradas mantienen su histórico privado y se identifican visualmente.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S10: Serie día local ascendente tres series terminales, días del rango sin datos en 0 sólo READY, mantiene retiradas y sus estados; todos aplican mismo filtro, no suma únicos por versión.; S30: Público 130→50 al retiro; privado 250 inicialmente y preserva todas, ejecución tardía sólo histórica; no volver a publicar RETIRADA; modelo retirado ausente de catálogo. Gate: I16-G08,I16-G09.

**EDH-66-RF-19.** Contador público de ejecuciones: solo EXITOSAS de versiones actualmente PUBLICADAS; versiones retiradas excluidas del contador público, no del histórico privado.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S30: Público 130→50 al retiro; privado 250 inicialmente y preserva todas, ejecución tardía sólo histórica; no volver a publicar RETIRADA; modelo retirado ausente de catálogo. Gate: I16-G09.

**EDH-66-RF-20.** Privacidad: mostrar métricas agregadas sin identidades de consumidores ni input/output de ejecuciones.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S02: No suplantación; sólo igualdad issuer/sub exacta y pertenencia; 404 no propio o par incorrecto; UUID malformado 400; ningún usuario individual en DTO.; S14: Cuatro GET correctos; /versions/{versionId}/metrics sigue evaluación declarada; sin BFF/cookie/contexto firmado; Bearer, no-store, trace W3C, sin actor/input/output; no endpoint nuevo público. Gate: I16-G01,I16-G10.

**EDH-66-RF-21.** El backend controla propiedad del modelo y permiso antes de entregar datos privados.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S01: 200 READY sólo propietario autorizado; 401 ausente/inválido con WWW-Authenticate; 403 sin models.manage; 404 indistinguible para no propio/inexistente, sin datos privados ni bypass admin. Gate: I16-G01.

**EDH-66-RF-22.** Modelo sin ejecuciones: contadores en cero y estado vacío informativo.

Adaptación: Preservar regla. Identidad exacta issuer/sub; cero y disponibilidad sólo con cobertura demostrada cuando corresponda. Resultado comprobable: S11: READY vacío: seis contadores 0,last=null; mensaje histórico vs intervalo sólo si probado; gap/sin baseline 503, no DTO cero; estado indisponible distinto. Gate: I16-G08,I16-G06.

**EDH-66-RF-23.** Período sin datos: indicadores en cero y mensaje específico de ausencia de ejecuciones en el intervalo.

Adaptación: Preservar regla. Identidad exacta issuer/sub; cero y disponibilidad sólo con cobertura demostrada cuando corresponda. Resultado comprobable: S11: READY vacío: seis contadores 0,last=null; mensaje histórico vs intervalo sólo si probado; gap/sin baseline 503, no DTO cero; estado indisponible distinto. Gate: I16-G08,I16-G06.

**EDH-66-RF-24.** Indicador adicional «En proceso» = PENDIENTE + EN_EJECUCION, separado de resultados definitivos.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S05: Modelo finalized=4, successful=2, failed=1,rejected=1,inProcess=2; V1 finalizadas=3, V2=1; después finalizadas=5, exitosas=3,en proceso=1, una fila por ejecución. Gate: I16-G08.

**EDH-66-RF-25.** Al pasar a resultado definitivo, la ejecución deja «En proceso» y pasa al contador final correspondiente.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S05: Modelo finalized=4, successful=2, failed=1,rejected=1,inProcess=2; V1 finalizadas=3, V2=1; después finalizadas=5, exitosas=3,en proceso=1, una fila por ejecución. Gate: I16-G08.

**EDH-66-RF-26.** Las métricas declaradas de evaluación/calidad en la publicación de versiones permanecen separadas de las métricas operativas observadas.

Adaptación: Preservar semántica funcional; aplicación según oráculo vinculado. Resultado comprobable: S14: Cuatro GET correctos; /versions/{versionId}/metrics sigue evaluación declarada; sin BFF/cookie/contexto firmado; Bearer, no-store, trace W3C, sin actor/input/output; no endpoint nuevo público. Gate: I16-G10,I16-G01.

## Criterios de aceptación originales (38)
**EDH-66-CA-01.** Solo el propietario del modelo que posea el permiso «Gestión de modelos» puede consultar sus métricas privadas.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S01: 200 READY sólo propietario autorizado; 401 ausente/inválido con WWW-Authenticate; 403 sin models.manage; 404 indistinguible para no propio/inexistente, sin datos privados ni bypass admin. Gate: I16-G01.

**EDH-66-CA-02.** La acción «Ver métricas» está disponible desde el listado de modelos administrados por el propietario.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S04: Acción desde gestión, no menú nuevo; carga sólo tras AuthContext; conserva navegación/listado y permite histórico retirado; no inicia inferencia. Gate: I16-G10.

**EDH-66-CA-03.** Cualquier usuario autenticado puede consultar las métricas públicas de modelos disponibles en el catálogo, sin permisos especiales.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S42: Público sin models.manage/predictions.use; sólo agregados propietarios I11, favoritos/rating vigentes no alterados; EXECUTIONS null si decorativo; orden MOST_RECENT por publicación vigente no requestedAt. Gate: I16-G09.

**EDH-66-CA-04.** El backend verifica propiedad y permisos antes de devolver métricas privadas.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S01: 200 READY sólo propietario autorizado; 401 ausente/inválido con WWW-Authenticate; 403 sin models.manage; 404 indistinguible para no propio/inexistente, sin datos privados ni bypass admin.; S02: No suplantación; sólo igualdad issuer/sub exacta y pertenencia; 404 no propio o par incorrecto; UUID malformado 400; ningún usuario individual en DTO. Gate: I16-G01.

**EDH-66-CA-05.** Las métricas privadas se visualizan a nivel de modelo completo y desglosadas por versión.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S05: Modelo finalized=4, successful=2, failed=1,rejected=1,inProcess=2; V1 finalizadas=3, V2=1; después finalizadas=5, exitosas=3,en proceso=1, una fila por ejecución.; S10: Serie día local ascendente tres series terminales, días del rango sin datos en 0 sólo READY, mantiene retiradas y sus estados; todos aplican mismo filtro, no suma únicos por versión. Gate: I16-G08.

**EDH-66-CA-06.** Se contabilizan separadamente ejecuciones EXITOSAS, FALLIDAS y RECHAZADAS.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S05: Modelo finalized=4, successful=2, failed=1,rejected=1,inProcess=2; V1 finalizadas=3, V2=1; después finalizadas=5, exitosas=3,en proceso=1, una fila por ejecución. Gate: I16-G08.

**EDH-66-CA-07.** Total de ejecuciones finalizadas = EXITOSAS + FALLIDAS + RECHAZADAS.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S05: Modelo finalized=4, successful=2, failed=1,rejected=1,inProcess=2; V1 finalizadas=3, V2=1; después finalizadas=5, exitosas=3,en proceso=1, una fila por ejecución. Gate: I16-G08.

**EDH-66-CA-08.** PENDIENTE y EN_EJECUCION no se incluyen en resultados definitivos.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S05: Modelo finalized=4, successful=2, failed=1,rejected=1,inProcess=2; V1 finalizadas=3, V2=1; después finalizadas=5, exitosas=3,en proceso=1, una fila por ejecución. Gate: I16-G08.

**EDH-66-CA-09.** «En proceso» agrupa ejecuciones PENDIENTES y EN_EJECUCION.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S05: Modelo finalized=4, successful=2, failed=1,rejected=1,inProcess=2; V1 finalizadas=3, V2=1; después finalizadas=5, exitosas=3,en proceso=1, una fila por ejecución. Gate: I16-G08.

**EDH-66-CA-10.** Al finalizar, la ejecución sale de «En proceso» y pasa a su estado definitivo.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S05: Modelo finalized=4, successful=2, failed=1,rejected=1,inProcess=2; V1 finalizadas=3, V2=1; después finalizadas=5, exitosas=3,en proceso=1, una fila por ejecución. Gate: I16-G08.

**EDH-66-CA-11.** Cada nueva ejecución cuenta individualmente, incluidas las generadas con «Volver a ejecutar».

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S15: Sólo ejecución formal persistida produce unidad/evento; una RECHAZADA cuenta; repetición nuevo ID +1; CONFIRMED no materializada/validación UI/heartbeat/fencing no generan evento ni conteo. Gate: I16-G04,I16-G08.

**EDH-66-CA-12.** El cálculo temporal se basa en la fecha de creación de cada ejecución.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S08: Default 30d; 7d incluye 06–12 dic, 30d 13 nov–12 dic, 90d 14 sep–12 dic; custom incluye 01/12 03:00Z y excluye 02/12 03:00Z; all sin límite inferior; todas las consultas por fecha de solicitud. Gate: I16-G08,I16-G10.

**EDH-66-CA-13.** Usuarios únicos cuenta una sola vez a cada usuario que ejecutó el modelo durante el período seleccionado.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S06: Antes modelo=3, V1=2,V2=2; no sumar 4; actor adicional verificado distinto incrementa modelo a 4; sin normalización de sub. Gate: I16-G02,I16-G08.

**EDH-66-CA-14.** Los usuarios únicos de una versión consideran exclusivamente ejecuciones de esa versión.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S06: Antes modelo=3, V1=2,V2=2; no sumar 4; actor adicional verificado distinto incrementa modelo a 4; sin normalización de sub. Gate: I16-G02,I16-G08.

**EDH-66-CA-15.** Los usuarios únicos del modelo se calculan sin sumar usuarios por versión para evitar duplicaciones.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S06: Antes modelo=3, V1=2,V2=2; no sumar 4; actor adicional verificado distinto incrementa modelo a 4; sin normalización de sub. Gate: I16-G02,I16-G08.

**EDH-66-CA-16.** Última ejecución corresponde a la solicitud más reciente del período, con independencia del estado.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S07: lastExecutionAt=MAX(requestedAt) del período, no fin ni publish; transición conserva fecha; si no hay fila confirmada, last=null. Gate: I16-G08.

**EDH-66-CA-17.** Sin ejecuciones en el período, «Última ejecución» muestra «Sin ejecuciones».

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S11: READY vacío: seis contadores 0,last=null; mensaje histórico vs intervalo sólo si probado; gap/sin baseline 503, no DTO cero; estado indisponible distinto. Gate: I16-G08,I16-G06.

**EDH-66-CA-18.** Permite últimos 7, 30, 90 días, rango personalizado y todo el histórico.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S08: Default 30d; 7d incluye 06–12 dic, 30d 13 nov–12 dic, 90d 14 sep–12 dic; custom incluye 01/12 03:00Z y excluye 02/12 03:00Z; all sin límite inferior; todas las consultas por fecha de solicitud. Gate: I16-G08,I16-G10.

**EDH-66-CA-19.** Por defecto se muestran los últimos 30 días.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S08: Default 30d; 7d incluye 06–12 dic, 30d 13 nov–12 dic, 90d 14 sep–12 dic; custom incluye 01/12 03:00Z y excluye 02/12 03:00Z; all sin límite inferior; todas las consultas por fecha de solicitud. Gate: I16-G08,I16-G10.

**EDH-66-CA-20.** El rango personalizado permite fechas inicial y final inclusivas.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S08: Default 30d; 7d incluye 06–12 dic, 30d 13 nov–12 dic, 90d 14 sep–12 dic; custom incluye 01/12 03:00Z y excluye 02/12 03:00Z; all sin límite inferior; todas las consultas por fecha de solicitud. Gate: I16-G08,I16-G10.

**EDH-66-CA-21.** Todos los indicadores, tablas y gráficos aplican el período elegido.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S08: Default 30d; 7d incluye 06–12 dic, 30d 13 nov–12 dic, 90d 14 sep–12 dic; custom incluye 01/12 03:00Z y excluye 02/12 03:00Z; all sin límite inferior; todas las consultas por fecha de solicitud.; S10: Serie día local ascendente tres series terminales, días del rango sin datos en 0 sólo READY, mantiene retiradas y sus estados; todos aplican mismo filtro, no suma únicos por versión. Gate: I16-G08,I16-G10.

**EDH-66-CA-22.** Se informa y no aplica un rango personalizado inválido.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S09: UI no aplica ni consulta con rango inválido; API 400 INVALID_REQUEST seguro, sin sustitución por default ni filtros ignorados; filtro previo marcado inequívoco. Gate: I16-G10.

**EDH-66-CA-23.** Se presentan tarjetas de finalizadas, EXITOSAS, FALLIDAS, RECHAZADAS, usuarios únicos y en proceso.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S12: Seis tarjetas más última ejecución; gráfico diario tres series; tabla y estado retirado textual; detalle usa usage-metrics; sólo carga inicial/cambio filtro/manual, sin polling, sin PII. Gate: I16-G10.

**EDH-66-CA-24.** Se muestra un gráfico temporal de ejecuciones agrupadas por día con estados EXITOSA, FALLIDA y RECHAZADA.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S10: Serie día local ascendente tres series terminales, días del rango sin datos en 0 sólo READY, mantiene retiradas y sus estados; todos aplican mismo filtro, no suma únicos por versión.; S12: Seis tarjetas más última ejecución; gráfico diario tres series; tabla y estado retirado textual; detalle usa usage-metrics; sólo carga inicial/cambio filtro/manual, sin polling, sin PII. Gate: I16-G08,I16-G10.

**EDH-66-CA-25.** Hay tabla comparativa por versión con versiones PUBLICADAS y RETIRADAS.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S10: Serie día local ascendente tres series terminales, días del rango sin datos en 0 sólo READY, mantiene retiradas y sus estados; todos aplican mismo filtro, no suma únicos por versión.; S12: Seis tarjetas más última ejecución; gráfico diario tres series; tabla y estado retirado textual; detalle usa usage-metrics; sólo carga inicial/cambio filtro/manual, sin polling, sin PII. Gate: I16-G08,I16-G10.

**EDH-66-CA-26.** Las versiones RETIRADAS están visualmente identificadas en el desglose.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S12: Seis tarjetas más última ejecución; gráfico diario tres series; tabla y estado retirado textual; detalle usa usage-metrics; sólo carga inicial/cambio filtro/manual, sin polling, sin PII. Gate: I16-G10.

**EDH-66-CA-27.** Se pueden consultar las métricas específicas de una versión desde el desglose del modelo.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S04: Acción desde gestión, no menú nuevo; carga sólo tras AuthContext; conserva navegación/listado y permite histórico retirado; no inicia inferencia.; S14: Cuatro GET correctos; /versions/{versionId}/metrics sigue evaluación declarada; sin BFF/cookie/contexto firmado; Bearer, no-store, trace W3C, sin actor/input/output; no endpoint nuevo público. Gate: I16-G10,I16-G01.

**EDH-66-CA-28.** Se consultan al ingresar y pueden actualizarse con «Actualizar», sin refresco automático.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S12: Seis tarjetas más última ejecución; gráfico diario tres series; tabla y estado retirado textual; detalle usa usage-metrics; sólo carga inicial/cambio filtro/manual, sin polling, sin PII. Gate: I16-G10.

**EDH-66-CA-29.** Catálogo y detalle muestran solo ejecuciones EXITOSAS, favoritos vigentes, promedio de rating y cantidad de calificaciones vigentes.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S42: Público sin models.manage/predictions.use; sólo agregados propietarios I11, favoritos/rating vigentes no alterados; EXECUTIONS null si decorativo; orden MOST_RECENT por publicación vigente no requestedAt. Gate: I16-G09.

**EDH-66-CA-30.** El contador público suma solo EXITOSAS de versiones actualmente PUBLICADAS.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S30: Público 130→50 al retiro; privado 250 inicialmente y preserva todas, ejecución tardía sólo histórica; no volver a publicar RETIRADA; modelo retirado ausente de catálogo. Gate: I16-G09.

**EDH-66-CA-31.** «Más utilizados» se ordena exclusivamente por ese contador público de EXITOSAS, conforme EDH-61.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S33: Ganador aparece página1; successful DESC, empate nombre CI/UUID ASC; max100 IDs/lote, <=3 concurrentes por proveedor, 2s inicial configurable; cero candidatos no llamadas; no SQL durante IO ni cache paralela. Gate: I16-G09,I16-G12.

**EDH-66-CA-32.** Modelos RETIRADOS conservan métricas privadas históricas, pero no aparecen en catálogo ni rankings públicos.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S30: Público 130→50 al retiro; privado 250 inicialmente y preserva todas, ejecución tardía sólo histórica; no volver a publicar RETIRADA; modelo retirado ausente de catálogo.; S04: Acción desde gestión, no menú nuevo; carga sólo tras AuthContext; conserva navegación/listado y permite histórico retirado; no inicia inferencia. Gate: I16-G09,I16-G10.

**EDH-66-CA-33.** Favoritos y rating públicos siguen las reglas de EDH-64 y EDH-65.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S42: Público sin models.manage/predictions.use; sólo agregados propietarios I11, favoritos/rating vigentes no alterados; EXECUTIONS null si decorativo; orden MOST_RECENT por publicación vigente no requestedAt. Gate: I16-G09.

**EDH-66-CA-34.** Métricas privadas solo muestran datos agregados, sin identidades, entradas ni resultados individuales.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S02: No suplantación; sólo igualdad issuer/sub exacta y pertenencia; 404 no propio o par incorrecto; UUID malformado 400; ningún usuario individual en DTO.; S14: Cuatro GET correctos; /versions/{versionId}/metrics sigue evaluación declarada; sin BFF/cookie/contexto firmado; Bearer, no-store, trace W3C, sin actor/input/output; no endpoint nuevo público. Gate: I16-G01,I16-G10.

**EDH-66-CA-35.** Sin ejecuciones en un modelo, contadores en cero y mensaje informativo.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S11: READY vacío: seis contadores 0,last=null; mensaje histórico vs intervalo sólo si probado; gap/sin baseline 503, no DTO cero; estado indisponible distinto. Gate: I16-G08,I16-G06.

**EDH-66-CA-36.** Sin ejecuciones en el período seleccionado, indicadores en cero y mensaje específico.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S11: READY vacío: seis contadores 0,last=null; mensaje histórico vs intervalo sólo si probado; gap/sin baseline 503, no DTO cero; estado indisponible distinto. Gate: I16-G08,I16-G06.

**EDH-66-CA-37.** Versiones RETIRADAS mantienen las ejecuciones históricas en las métricas privadas.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S10: Serie día local ascendente tres series terminales, días del rango sin datos en 0 sólo READY, mantiene retiradas y sus estados; todos aplican mismo filtro, no suma únicos por versión.; S30: Público 130→50 al retiro; privado 250 inicialmente y preserva todas, ejecución tardía sólo histórica; no volver a publicar RETIRADA; modelo retirado ausente de catálogo. Gate: I16-G08,I16-G09.

**EDH-66-CA-38.** Métricas operativas observadas se muestran separadas de métricas declaradas de evaluación de versiones.

Adaptación: Preservar; adaptar identidad/seguridad/cobertura conforme escenario I16. Resultado comprobable: S14: Cuatro GET correctos; /versions/{versionId}/metrics sigue evaluación declarada; sin BFF/cookie/contexto firmado; Bearer, no-store, trace W3C, sin actor/input/output; no endpoint nuevo público. Gate: I16-G10,I16-G01.

## Precisiones transversales EDH-56 (4)
**EDH-66-CT-01.** Los errores de validación exclusivamente de frontend no crean ejecuciones ni cuentan como RECHAZADAS. Solo los rechazos formalmente registrados por backend cuentan.

Adaptación: Preservar criterio original con precisión Keycloak/contrato propietario; oráculo I16 específico vinculado. Resultado comprobable: S15: Sólo ejecución formal persistida produce unidad/evento; una RECHAZADA cuenta; repetición nuevo ID +1; CONFIRMED no materializada/validación UI/heartbeat/fencing no generan evento ni conteo. Gate: I16-G04,I16-G08.

**EDH-66-CT-02.** El orden «Más recientes» en catálogo sigue fecha de publicación de la versión PUBLICADA más reciente; es distinto del filtro temporal por fecha de solicitud en métricas.

Adaptación: Preservar criterio original con precisión Keycloak/contrato propietario; oráculo I16 específico vinculado. Resultado comprobable: S42: Público sin models.manage/predictions.use; sólo agregados propietarios I11, favoritos/rating vigentes no alterados; EXECUTIONS null si decorativo; orden MOST_RECENT por publicación vigente no requestedAt. Gate: I16-G09.

**EDH-66-CT-03.** Una ejecución aceptada antes del retiro que termina después sigue en métricas históricas privadas; no se incluye en el contador público si al contabilizarla su versión está RETIRADA.

Adaptación: Preservar criterio original con precisión Keycloak/contrato propietario; oráculo I16 específico vinculado. Resultado comprobable: S30: Público 130→50 al retiro; privado 250 inicialmente y preserva todas, ejecución tardía sólo histórica; no volver a publicar RETIRADA; modelo retirado ausente de catálogo. Gate: I16-G09.

**EDH-66-CT-04.** «Última ejecución» es la fecha/hora de solicitud registrada más reciente del período, incluidos estados RECHAZADA, PENDIENTE y EN_EJECUCION.

Adaptación: Preservar criterio original con precisión Keycloak/contrato propietario; oráculo I16 específico vinculado. Resultado comprobable: S07: lastExecutionAt=MAX(requestedAt) del período, no fin ni publish; transición conserva fecha; si no hay fila confirmada, last=null. Gate: I16-G08.

## Seguridad, límites y evidencia
Reutilizar `tpp_security`, Principal y Bearer de I02; identidad humana exacta `(issuer, sub)` opaca, sin coerción UUID; permiso `models.manage` y propiedad actual verificada por Catálogo para toda lectura privada. No autorizar mediante la proyección local, ni exponer identidad de consumidores, input/output o secretos. 401 credencial inválida/ausente, 403 permiso insuficiente, 404 recurso inexistente/no propio (indistinguible), 400 petición inválida, 503 dependencia/cobertura no verificable; formato I02 y traceId, sin detalles sensibles. Interfaces internas preferentemente locales; HTTP técnico denegado hasta certificar cliente, audiencia, alcance y allowlist. No BFF autónomo, Session API, cookies propias ni X-Internal-Context. No reenviar JWT humano a proveedores. Reutilizar appdb y RabbitMQ existentes; no FK ni escrituras/lecturas directas en dominio ajeno, transacciones distribuidas, nuevos permisos o infraestructura. Gates abiertos: la documentación, mocks y parseo no prueban implementación. Para cada criterio registrar fixture, estímulo, resultado esperado/real, evidencia reproducible, commit, entorno, fecha y responsable. Los IDs de escenario y gate de la matriz [A13](../anexos/A13-aceptacion-trazabilidad.csv) preservan trazabilidad individual; todos PENDIENTE_EJECUCION.

## Referencias normativas
- [A01 — A01-metrics-public.openapi.yaml](../anexos/A01-metrics-public.openapi.yaml)
- [A03 — A03-arquitectura-propiedad-seguridad.md](../anexos/A03-arquitectura-propiedad-seguridad.md)
- [A08 — A08-agregados-consultas-privadas.md](../anexos/A08-agregados-consultas-privadas.md)
- [A09 — A09-agregados-publicos-catalogo.md](../anexos/A09-agregados-publicos-catalogo.md)
- [A11 — A11-frontend-metricas.md](../anexos/A11-frontend-metricas.md)
- [A13 — A13-aceptacion-trazabilidad.csv](../anexos/A13-aceptacion-trazabilidad.csv)
- [A14 — A14-dependencias-gates.md](../anexos/A14-dependencias-gates.md)
- [I02 seguridad](../../I02/01-security-common.openapi.yaml), [I15 contratos](../../I15/anexos/A12-exportacion-backfill-metricas.md), [I14 coordinación](../../I14/anexos/A01-contratos-integracion.md), [CONTROL](../../CONTROL.md). Prevalecen los contratos de cada propietario.
