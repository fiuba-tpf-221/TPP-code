# A04 — Frontend de catálogo y detalle

**Propietarios:** EDH-108 (listado), EDH-109 (detalle), EDH-110 (integraciones). EDH-158/I05 provee autenticación y transporte. Decisiones I11-D20–D24. Especificación funcional y técnica de componentes; no implementación React ni wireframe operativo certificado.

## Componentes y navegación

Conservar layout y componentes comunes I05 (KeycloakAuthProvider/AuthContext/useAuth/httpClient, Pager y controles accesibles). Registrar catálogo dentro de navegación autenticada sin exigir models.manage ni predictions.use para leer. No proteger globalmente padre `/modelos` con permiso de gestión propia. Reutilizar una única CatalogPage para exploración y «Mis favoritos» (`onlyFavorites=true`); no FavoritesPage independiente ni API `/users/me/favorites`. Las rutas de frontend concretas se ajustan al router existente; no duplicar rutas públicas de I09/gestión propia ni inferencias. Uso de modelos navega al flujo EDH-62 con modelId/versionId, no invoca ejecución; exige permiso predictions.use dinámico y versión publicada seleccionada. Sin recomendada, selección explícita. Estado de UI sólo por actor (issuer+sub) y sesión; no persistir tokens ni resultados personalizados entre sesiones.

## Listado

- Montaje autenticado: GET `/api/v1/catalog/filters` y GET `/api/v1/catalog/models` con MOST_RECENT, page=1, onlyFavorites=false salvo acceso «Mis favoritos». Options completas del universo visible, no derivadas de página; si falla filtros, estado de error/reintento diferenciado, no tratarlas como opciones vacías. No solicitar listas de propietarios o permisos.
- Campo búsqueda sólo nombre/descr. corta/tags, trim, máximo 200 tras trim, debounce 300 ms; filtrar texto con backend, no ordenar/filtrar localmente. Cambios de búsqueda/filtros/sort/onlyFavorites reinician página 1; arrays repetidos inputTypes/outputTypes TABULAR/TEXT/IMAGE, algorithms/frameworks, categoryId UUID. No CSV ni campos internos de contratos. Controles con etiquetas accesibles, multiselección y limpiar filtros. Reusar paginador backend base 1/20; no recalcular total por tamaño de página.
- Órdenes de A01: Más recientes, Nombre A–Z, Más utilizados, Favoritos ↑/↓, Rating ↑/↓. Mostrar 0 verdadero; sin valoración count 0 y promedio null «Sin valoraciones»; indisponible null+enum mostrar «No disponible temporalmente», no cero ni falso. Sin recomendada, «Sin versión recomendada», no algoritmo/framework de otra versión. Propietario displayName del servidor, incluido fallback aprobado «Propietario no disponible»; nunca resolver Keycloak en React.
- Cada tarjeta muestra nombre, descripción corta, categoría, etiquetas, propietario, recomendada, metadatos de recomendada si existe, ejecuciones/favoritos/rating. Estrella de EDH-135 sólo para estado confirmado o tratamiento explícito de indisponibilidad, no activar por optimismo. Acceso al detalle siempre con modelId. Mostrar «Usar modelo» directamente sólo si hay versión publicada seleccionable conforme a EDH-61 y permiso vigente; si no hay recomendada, navegar al detalle para elección sin iniciar inferencia.
- Estados: carga inicial; resultados; global vacío; combinación sin resultados (limpiar filtros); favoritos sin resultados (quitar filtro); página fuera de rango (200, metadata real, ofrecer primera/última página válida, no loop); error recuperable de filtros o consulta; 503 de ranking sin resultados parciales; página reducida por revalidación sin inventar total. No mostrar datos del usuario anterior ni resultados de búsqueda anterior como vigentes. Ante recarga fallida, estado anterior explícitamente desactualizado si se conserva y no acción sobre datos invalidados.

## Detalle

- GET `/api/v1/catalog/models/{modelId}` con modelId válido. Mostrar información general (nombre, descripciones, categoría, etiquetas, dueño, colaboradores declarativos, documentación), métricas públicas y versiones publicadas. Documentación null significa no disponible; renderizar texto seguro, no HTML arbitrario. Lista de versiones por SemVer según dato publicado; no crear nueva recomendada. Seleccionar recomendada válida al entrar y solicitar versión exacta; sin recomendada ninguna preselección. Cambiar versión cancela/descarta la consulta anterior y limpia su contenido. GET `/api/v1/catalog/models/{modelId}/versions/{versionId}` muestra metadatos, métricas declaradas numéricas y contratos INPUT/OUTPUT según EDH-94; no editar ni mostrar datos privados o artefactos/manifiestos.
- Selección ausente/obsoleta, permiso perdido o detalle no visible → deshabilitar «Usar modelo»; 404 de versión limpia selección, relee detalle y solicita elección explícita, sin sustitución arbitraria. 404 de modelo muestra estado recuperable y retorno al listado. Fallo de métrica informativa no bloquea lectura restante; dependencia indispensable 503 se presenta como error recuperable. Estado de carga y foco/aria-live accesibles. UI jamás usa presencia de botón como autorización backend.

## Transporte y estados concurrentes

Usar httpClient común de EDH-158 con allowlist de origen/prefijo `/api/v1`, Bearer Keycloak sólo en memoria, refresh coordinado I05, timeout y AbortController. Cada solicitud de filtros/lista/detalle/versión asocia generation token al actor+sesión y parámetros (modelo/versión/filtros/page). Abort al cambio y descartar respuesta tardía aunque cancelación no se propague. Cambio identidad, logout o sesión inválida borra selección, datos personalizados, errores y respuestas pendientes; cambio permisos reevalúa acciones sin ocultar lectura autorizada. 401 según I05; 403/503 no logout automático; 400 errores de validación, 404 no diferencia existencia, 500/503 recuperables con traceId y reintento manual de lectura. No fallback a mocks runtime. No registrar tokens, definiciones completas, entradas ni resultados; no renderizar HTML no confiable ni URLs externas arbitrarias. No refrescar todos los datos por polling implícito.

## Integraciones propietarias

EDH-135/EDH-130 administra acción estrella, estado y mutación; EDH-142/EDH-137 rating propio y elegibilidad; EDH-149/EDH-144 métricas; EDH-62/112 inferencia. No duplicar componentes de mutación o control de permisos. Tras alta/baja/valoración confirmada, refrescar proyección de tarjeta/detalle/estado propio y ranking global cuando orden/filtro dependa; conservar filtros y página válida, no reordenar página cliente. Recarga fallida no revierte éxito confirmado; resultado incierto se resuelve conforme dueño, sin replay automático ni segundo envío por catálogo. No presentar acciones no integradas como funcionales ni datos mock como reales. Favoritos/rating sin autorización o dependencia indisponible muestran estado recuperable y control propietario coherente. Gates G04/G05/G06 y G08; los resultados de lectura no autorizan escrituras.

## Contratos UI → backend

| Operación | Disparador | Respuesta |
|---|---|---|
| searchCatalogModels | Montaje, cambio búsqueda/filtros/orden/página, refresh confirmado | CatalogPage; sólo servidor pagina y ordena |
| getCatalogFilters | Montaje y refresh explícito de opciones | CatalogFilters; error separado de [] |
| getCatalogModel | Entrar/releer detalle | ModelDetail; 404 no visible |
| getCatalogVersion | Recomendada inicial o selección explícita | VersionDetail, sólo publicada y del modelo |

Los endpoints son exclusivamente A01. Otras acciones usan los contratos de su dueño. No generar SDK de dominio que interprete definition sin EDH-94/96. A06 incluye casos de UI; E2E real, accesibilidad, estados de sesión y regresión permanecen pendientes.
