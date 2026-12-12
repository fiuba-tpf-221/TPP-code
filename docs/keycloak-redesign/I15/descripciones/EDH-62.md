# US-17 – Ejecución de inferencias

## Objetivo y alcance
Ejecutar una versión publicada de un modelo, de forma asincrónica, con entrada validada y resultado protegido.

## Especificación de implementación
El actor humano autenticado con predictions.use llega desde EDH-61 con modelId/versionId. La recomendada es preselección sólo si elegible; sin recomendada elegir explícitamente. Cambios de versión con contrato distinto requieren confirmar descarte. Preparación GET no crea ejecución. TABULAR SINGLE_RECORD usa formulario, MULTI_RECORD CSV sin grilla; TEXT texto, IMAGE archivo. Validaciones UX no sustituyen EDH-94/96/101 backend: tipos, rango, cardinalidad, orden, nulabilidad, valores y precisión exacta; no coerciones científicas.
Una instancia inválida formalmente recibida por backend crea RECHAZADA con entrada y errores; validación exclusiva frontend, autenticación fallida, retiro o indisponibilidad no son RECHAZADA. POST con clave idempotente y snapshot exacto; reserva no es aceptación. CONFIRMED durable previo al retiro obliga a materializar PENDIENTE, 202 sólo con ID real; 503 RESOLVING sin ID ficticio. Estados PENDIENTE, EN_EJECUCION, EXITOSA, FALLIDA, RECHAZADA; terminales inmutables, sin cancelación ni reintento ML automático. EXITOSA exige output válido y durable; FALLIDA conserva parcial si disponible, nunca descargable como éxito. Resumen sin contenido íntegro, descarga CSV/TXT/imagen según contrato. Historial propio accesible aun sin predictions.use. Repetición explícita sólo de EXITOSA/FALLIDA propia con permiso, versión/modelo exactos publicados; nuevo ID y originExecutionId. Cada cambio efectivo origina obligaciones auditadas, sin duplicar contenidos. T-3: repetir sólo EXITOSA/FALLIDA propia y versión exacta publicada con predictions.use. T-7: rechazo sólo formal backend. T-11: aceptación anterior al retiro termina y cuenta en histórico privado; éxito retirado no cuenta en métrica pública. T-13: CSV con encabezados y cero filas válido si contrato admite cero. T-16: editar datos generales del modelo publicado no afecta aceptadas ni modifica versiones inmutables. T-17: última ejecución es requested_at más reciente de cualquier estado registrado. T-19: revalidar publicación al confirmar; retiro previo impide aceptación. Métricas de proyección I16. Referencias funcionales EDH-59/60/61; conservar wireframe EDH-62_wireframe_inferencias.png.

GET de preparación sin versionId sólo ofrece opciones (PR14), sin selección/contratos ni aceptación; obtener contratos exige versión exacta. Si recomendada elegible, el frontend la selecciona explícitamente antes de preparar.

## Criterios de aceptación
- **EDH-62-CA-01**: Usuario autenticado con predictions.use puede iniciar desde «Usar modelo» de EDH-61; no requiere permiso de gestión de modelos.
- **EDH-62-CA-02**: La pantalla presenta nombre, descripción del modelo y versión seleccionada.
- **EDH-62-CA-03**: Solo pueden ejecutarse versiones PUBLICADAS de modelos PUBLICADOS.
- **EDH-62-CA-04**: Se preselecciona la versión recomendada si existe; de lo contrario, el usuario elige explícitamente una versión PUBLICADA.
- **EDH-62-CA-05**: Es posible cambiar la versión antes de ejecutar. Si el contrato de entrada difiere y ya hay datos cargados, se solicita confirmación antes de descartarlos.
- **EDH-62-CA-06**: Se construye la entrada dinámica según el contrato de la versión (TABULAR, TEXT o IMAGE de EDH-60).
- **EDH-62-CA-07**: TABULAR SINGLE_RECORD permite completar un registro mediante campos y restricciones del contrato.
- **EDH-62-CA-08**: TABULAR MULTI_RECORD admite únicamente carga CSV, sin grilla editable.
- **EDH-62-CA-09**: TEXT ofrece un área de texto y valida restricciones de longitud.
- **EDH-62-CA-10**: IMAGE permite cargar una imagen y valida las dimensiones declaradas.
- **EDH-62-CA-11**: Se validan tipos, obligatoriedad, nulabilidad, rangos, valores permitidos, cardinalidad y orden significativo cuando corresponda.
- **EDH-62-CA-12**: El frontend presenta errores antes del envío y el backend revalida la entrada de manera independiente.
- **EDH-62-CA-13**: Una instancia formal inválida recibida por backend autorizado genera RECHAZADA con entrada/errores seguros, sin invocar modelo ni reservar/confirmar Catálogo; fallo de transporte o validación exclusiva frontend no crea ejecución.
- **EDH-62-CA-14**: Cada solicitud aceptada recibe un identificador único asociado al usuario, modelo y versión exacta.
- **EDH-62-CA-15**: La ejecución es asincrónica y su estado puede consultarse sin permanecer en la pantalla.
- **EDH-62-CA-16**: Se soportan PENDIENTE, EN_EJECUCION, EXITOSA, FALLIDA y RECHAZADA.
- **EDH-62-CA-17**: Una solicitud aceptada comienza PENDIENTE, pasa a EN_EJECUCION al iniciar procesamiento y termina EXITOSA o FALLIDA.
- **EDH-62-CA-18**: No es posible cancelar manualmente ejecuciones aceptadas.
- **EDH-62-CA-19**: Si se supera el timeout configurado por la plataforma, la ejecución termina FALLIDA con el error correspondiente.
- **EDH-62-CA-20**: No se realizan reintentos automáticos; el usuario puede iniciar otra ejecución reutilizando datos anteriores.
- **EDH-62-CA-21**: Una ejecución aceptada continúa si el modelo o versión se retira después; el retiro impide nuevas aceptaciones.
- **EDH-62-CA-22**: Una ejecución es EXITOSA solo si el procesamiento concluye y la salida cumple el contrato.
- **EDH-62-CA-23**: Una salida incompatible genera FALLIDA, conserva el output recibido si existe y nunca se presenta como exitoso.
- **EDH-62-CA-24**: El resumen muestra identificador, modelo, versión, estado, fechas relevantes, duración, tipo de salida y error si existe, sin mostrar el output completo.
- **EDH-62-CA-25**: Solo las EXITOSAS habilitan descarga: TABULAR en CSV, TEXT en TXT e IMAGE como archivo de imagen.
- **EDH-62-CA-26**: FALLIDA y RECHAZADA no permiten descargar un resultado como exitoso.
- **EDH-62-CA-27**: Los mensajes de error son comprensibles y no exponen detalles técnicos sensibles.
- **EDH-62-CA-28**: «Mis inferencias» permite a cada usuario consultar solamente sus propias ejecuciones.
- **EDH-62-CA-29**: El historial es paginado y lista al menos fecha, modelo, versión, estado y acceso al resumen.
- **EDH-62-CA-30**: «Volver a ejecutar» precarga input y versión exacta de origen propio EXITOSA/FALLIDA sólo si siguen publicados y posee predictions.use.
- **EDH-62-CA-31**: Al reejecutar, el backend vuelve a validar el input y que modelo y versión sigan PUBLICADOS.
- **EDH-62-CA-32**: Se registran todas las ejecuciones, incluso RECHAZADAS y FALLIDAS, con identificador, usuario, modelo, versión, fechas, estado, input, output disponible y errores.
- **EDH-62-CA-33**: Se conserva output parcial o inválido cuando exista, sin presentarlo como resultado exitoso.
- **EDH-62-CA-34**: Cada ejecución genera el evento resumido de auditoría; input/output completos no se duplican en auditoría.
- **EDH-62-CA-35**: Un CSV sin registros respeta el mínimo del contrato MULTI_RECORD; cero registros es válido solo cuando el contrato lo admite (mínimo 0 o sin mínimo restrictivo).
- **EDH-62-CA-36**: Cuando el orden es significativo, el CSV contiene el campo de orden declarado y se validan sus valores y el orden.
- **EDH-62-CA-37**: Si un CSV o imagen no puede interpretarse, se informa error y no se invoca el modelo.
- **EDH-62-CA-38**: Se verifica que modelo y versión sean PUBLICADOS en el instante de aceptación formal de la solicitud, para evitar nuevas ejecuciones luego de un retiro.
- **EDH-62-CA-39**: Puede consultarse el historial de una versión RETIRADA, pero no se puede volver a ejecutar esa versión.

## Contratos, dependencias y evidencias
[A01-inferences-public.openapi.yaml](../anexos/A01-inferences-public.openapi.yaml); [A05-aceptacion-idempotencia-recuperacion.md](../anexos/A05-aceptacion-idempotencia-recuperacion.md); [A06-estados-worker-runtime.md](../anexos/A06-estados-worker-runtime.md); [A07-almacenamiento-privado.md](../anexos/A07-almacenamiento-privado.md); [A09-historial-repeticion.md](../anexos/A09-historial-repeticion.md); [A10-frontend-inferencias.md](../anexos/A10-frontend-inferencias.md); [A14-aceptacion-trazabilidad.csv](../anexos/A14-aceptacion-trazabilidad.csv). Los anexos tienen propietario único según A15; usar referencias, no duplicar adjuntos. Conservar relaciones existentes y gates I01–I14. Matriz A14 conserva texto original y adaptación; ningún escenario se declara ejecutado. Implementación debe adjuntar evidencia CI reproducible; no cambiar estado Jira por aprobación documental.
