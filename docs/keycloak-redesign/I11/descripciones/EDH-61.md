Como consumidor quiero explorar y buscar modelos publicados para encontrar una solución adecuada a mi necesidad.

## Visibilidad

* El catálogo muestra únicamente modelos en estado PUBLICADO que tengan al menos una versión PUBLICADA.
* No muestra modelos BORRADOR ni RETIRADO.
* El consumidor solo ve versiones PUBLICADAS.
* Versiones BORRADOR y RETIRADA no aparecen en la experiencia de catálogo.
* Un modelo PUBLICADO sin versiones publicadas permanece administrable por su propietario, pero no aparece en el catálogo.

## Búsqueda

La búsqueda textual se realiza exclusivamente sobre:

* nombre;
* descripción corta;
* etiquetas.

La búsqueda es case-insensitive, aplica trim al texto ingresado y admite coincidencias parciales.

## Filtros

* Categoría principal.
* Tipo de entrada.
* Tipo de salida.
* Algoritmo/familia.
* Framework.

Los filtros pueden combinarse. Entre filtros diferentes se aplica AND. Dentro de un mismo filtro multiselección se aplica OR.

Para Tipo de entrada y Tipo de salida se utilizan los tipos lógicos de contrato TABULAR, TEXT e IMAGE, de acuerdo con la decisión transversal T-1. Cuando se seleccionan múltiples tipos se aplica criterio ANY/OR: el tipo lógico del contrato INPUT u OUTPUT correspondiente pertenece a los tipos seleccionados. Todos los filtros relativos a versión se cumplen en la misma versión PUBLICADA.

Los valores de Algoritmo/familia y Framework se obtienen dinámicamente de los valores existentes en los modelos/versiones publicadas disponibles en el catálogo.

## Ordenamiento

* Nombre A-Z.
* Más recientes.
* Más utilizados.
* Más elegidos como favoritos.
* Mejor valorados.

El ordenamiento inicial es Más recientes.

Más utilizados considera exclusivamente ejecuciones EXITOSAS y suma las ejecuciones correspondientes a las versiones publicadas del modelo.

Más elegidos como favoritos se determina por la cantidad de usuarios que marcaron el modelo como favorito.

Mejor valorados ordena por promedio de rating descendente y, ante igualdad, desempata por cantidad de valoraciones.

## Resultados y paginación

Cada resultado muestra como mínimo:

* nombre;
* descripción corta;
* categoría;
* etiquetas;
* propietario;
* algoritmo/familia y framework, únicamente cuando exista una versión recomendada publicada;
* versión recomendada, cuando exista;
* métricas públicas de ejecuciones, favoritos y rating.

Cuando el modelo no tenga versión recomendada se indica "Sin versión recomendada" y continúa disponible en el catálogo.

El catálogo muestra 20 modelos por página y permite navegar entre páginas.

Si no existen modelos publicados disponibles se muestra un estado vacío informativo.

Si una búsqueda o combinación de filtros no produce resultados, se informa que no se encontraron modelos para los criterios seleccionados y se ofrece la acción "Limpiar filtros".

## Detalle del modelo

Desde un resultado se puede acceder al detalle del modelo.

El detalle permite consultar:

* información general;
* propietario;
* colaboradores declarativos;
* categoría y etiquetas;
* documentación;
* versiones PUBLICADAS;
* versión recomendada, cuando exista;
* metadatos y métricas declaradas de la versión seleccionada;
* contrato de entrada y salida;
* métricas públicas de ejecuciones exitosas, favoritos y rating.

Si existe una versión recomendada, se identifica claramente y queda seleccionada inicialmente.

Si no existe una versión recomendada, ninguna versión se selecciona automáticamente. El usuario debe seleccionar una versión PUBLICADA para consultar la información dependiente de versión o utilizar el modelo.

La documentación y los colaboradores son informativos y no pueden modificarse desde esta funcionalidad.

## Acceso y alcance

El catálogo está disponible para cualquier usuario autenticado y no requiere el permiso "Gestión de modelos".

El catálogo y el detalle pueden iniciar la acción "Usar modelo" con versión PUBLICADA seleccionada y permiso predictions.use, pero la ejecución y el flujo posterior quedan fuera del alcance de esta historia.

Las acciones para marcar/desmarcar favoritos y registrar una valoración quedan fuera del alcance de esta historia. EDH-61 únicamente consulta esas métricas para visualización y ordenamiento.

## Criterios de aceptación

1. El catálogo muestra únicamente modelos en estado PUBLICADO que tengan al menos una versión en estado PUBLICADA.
2. Los modelos en estado BORRADOR o RETIRADO no se muestran en el catálogo. Tampoco se muestran versiones BORRADOR o RETIRADA.
3. La búsqueda textual se realiza exclusivamente sobre nombre, descripción corta y etiquetas, ignorando mayúsculas/minúsculas, eliminando espacios al inicio y al final y admitiendo coincidencias parciales.
4. El catálogo permite filtrar por categoría principal, tipo de entrada, tipo de salida, algoritmo/familia y framework.
5. Los valores disponibles para algoritmo/familia y framework se obtienen de los valores existentes en los modelos/versiones publicadas disponibles en el catálogo.
6. Los filtros pueden combinarse. Entre filtros diferentes se aplica AND y, cuando un filtro admite múltiples valores, dentro de ese filtro se aplica OR.
7. Para tipo de entrada y tipo de salida, seleccionar múltiples tipos utiliza criterio ANY: el modelo coincide cuando el tipo lógico de su contrato correspondiente pertenece a los tipos seleccionados, en una misma versión PUBLICADA para todos los filtros de versión.
8. La búsqueda textual puede combinarse con cualquiera de los filtros disponibles.
9. El catálogo permite ordenar por Nombre A-Z, Más recientes, Más utilizados, Más elegidos como favoritos y Mejor valorados.
10. El ordenamiento inicial del catálogo es Más recientes.
11. Más utilizados considera exclusivamente ejecuciones EXITOSAS y suma las ejecuciones correspondientes a las versiones publicadas del modelo.
12. Más elegidos como favoritos se determina por la cantidad de usuarios que marcaron el modelo como favorito.
13. Mejor valorados ordena por promedio de rating descendente y, ante igualdad, utiliza como desempate la cantidad de valoraciones.
14. Cada resultado muestra como mínimo nombre, descripción corta, categoría, etiquetas, propietario, algoritmo/familia y framework si existe versión recomendada publicada, versión recomendada —cuando exista— y métricas públicas de ejecuciones, favoritos y rating.
15. Cuando el modelo no tenga una versión recomendada, se indica "Sin versión recomendada" y el modelo continúa disponible en el catálogo.
16. El catálogo muestra 20 modelos por página y permite navegar entre páginas cuando la cantidad de resultados supera dicho límite.
17. Cuando no existan modelos publicados disponibles, se muestra un estado vacío informando que actualmente no existen modelos disponibles.
18. Cuando la búsqueda o combinación de filtros no produzca resultados, se informa que no se encontraron modelos para los criterios seleccionados y se ofrece la acción "Limpiar filtros".
19. Desde un resultado del catálogo el usuario puede acceder al detalle del modelo.
20. El detalle permite consultar la información general, propietario, colaboradores declarativos, categoría, etiquetas y documentación del modelo.
21. El detalle permite consultar exclusivamente las versiones PUBLICADAS del modelo.
22. Si existe una versión recomendada, esta se identifica claramente y queda seleccionada inicialmente al ingresar al detalle.
23. Si no existe una versión recomendada, ninguna versión se selecciona automáticamente y el usuario debe elegir una versión publicada para consultar la información dependiente de versión o utilizar el modelo.
24. Al seleccionar una versión publicada se muestran sus metadatos, métricas declaradas y contrato de entrada y salida.
25. La documentación y los colaboradores mostrados desde el catálogo son exclusivamente informativos y no pueden modificarse desde esta funcionalidad.
26. El detalle muestra las métricas públicas del modelo correspondientes a ejecuciones exitosas, favoritos y rating.
27. El acceso al catálogo está disponible para cualquier usuario autenticado y no requiere el permiso "Gestión de modelos".
28. El catálogo y el detalle permiten iniciar la acción "Usar modelo" con versión PUBLICADA seleccionada y permiso predictions.use, pero la ejecución y su flujo posterior quedan fuera del alcance de EDH-61.
29. Las acciones para marcar/desmarcar un modelo como favorito y registrar una valoración quedan fuera del alcance de EDH-61; esta historia únicamente consulta y utiliza esas métricas para visualización y ordenamiento.

## Integración con EDH-64 – Favoritos de modelos (refinamiento aprobado)

* El catálogo y el detalle muestran un indicador de estrella vacía/rellena según si el modelo es favorito del usuario autenticado, junto con el contador público vigente de favoritos.
* Incorporar «Solo mis favoritos» como filtro combinable con búsqueda y los demás filtros. Si no hay resultados se muestra estado vacío y acceso para quitar el filtro.
* El ordenamiento existente «Más elegidos como favoritos» se basa en relaciones vigentes; EDH-64 además permite ordenar por cantidad de favoritos ascendente y descendente.
* El modelo PUBLICADO con al menos una versión PUBLICADA puede marcarse favorito aunque no posea versión recomendada. Los RETIRADOS no aparecen en catálogo, favoritos utilizables ni rankings.
* La acción de agregar/quitar favoritos y sus reglas de seguridad, concurrencia y auditoría pertenecen a EDH-64, sin cambiar el alcance de gestión definido en esta historia.

## Aclaraciones transversales aprobadas (revisiones de EDH-56, 08/10/2026)

* **Decisión T-1:** Los filtros de tipo de entrada y salida del catálogo se basan en los tipos lógicos TABULAR, TEXT e IMAGE, no en los tipos internos de campos TABULAR.
* **Decisión T-4:** Un modelo PUBLICADO sin versiones PUBLICADAS no está disponible para nuevas altas de favoritos ni ratings. Las relaciones existentes se conservan históricamente; las calificaciones no se modifican hasta volver a existir una versión PUBLICADA.
* **Decisión T-5:** En catálogo, para filtros relativos a versión, debe existir al menos una misma versión PUBLICADA que satisfaga simultáneamente todos los filtros de versión; no se combinan atributos de versiones diferentes.
* **Decisión T-6:** Algoritmo y framework en la tarjeta del catálogo se muestran únicamente si hay versión recomendada. Sin recomendada se muestra «Sin versión recomendada» y los metadatos de versión se consultan tras seleccionar una versión en el detalle.
* **Decisión T-8:** «Más recientes» en catálogo ordena por fecha de publicación de la versión PUBLICADA más reciente de cada modelo, descendente; no por cambios en metadata descriptiva.
* **Decisión T-14:** «Mis favoritos» muestra solo modelos disponibles (PUBLICADO con al menos una versión PUBLICADA); no se incorpora vista o gestión de favoritos históricos al MVP. Un favorito de un modelo no disponible queda fuera de la vista y no puede quitarse manualmente desde ella; su relación histórica se conserva.

Estas aclaraciones complementan las reglas funcionales y criterios de aceptación de la historia. Ante divergencias con redacciones anteriores, prevalecen estas decisiones transversales aprobadas.

## Precisiones transversales aprobadas — EDH-56 (08/10/2026)

* Los filtros de tipo de entrada y salida usan los tipos lógicos TABULAR, TEXT e IMAGE, no STRING/INTEGER/DECIMAL.
* El catálogo muestra solo modelos PUBLICADOS con al menos una versión PUBLICADA, incluidos los resultados del filtro «Solo mis favoritos»; no ofrece favoritos históricos.
* Todos los filtros relativos a una versión deben cumplirse simultáneamente en una misma versión PUBLICADA; no mezclar atributos de versiones distintas.
* Si no hay versión recomendada, en la tarjeta se muestra «Sin versión recomendada», sin algoritmo ni framework; esos metadatos se muestran al seleccionar una versión en el detalle.
* «Más recientes» ordena por fecha de publicación de la versión actualmente PUBLICADA más reciente del modelo, descendente.

Estas precisiones complementan los criterios de aceptación anteriores y prevalecen en caso de redacción divergente.

## Diseño técnico e implementación vigentes

Arquitectura: React → Nginx `/api/v1` → router FastAPI (EDH-107) → servicios de aplicación del catálogo (EDH-106) → repositorios (EDH-104) y adaptadores (EDH-105). El módulo de modelos es propietario de `appdb.model_catalog`; no hay BFF autónomo, API HTTP duplicada, Session API, cookie propia ni `X-Internal-Context`. El único contrato HTTP de lectura es A01; A02–A07 definen consultas, integraciones, frontend, flujos, aceptación y dependencias. EDH-103 es la fuente técnica; EDH-61 la fuente funcional. Mantener las decisiones T-1/T-4/T-5/T-6/T-8/T-14 e I01–I10. Las mutaciones de favoritos/rating y la aceptación de inferencias pertenecen a sus propietarios.

La lectura es para cualquier usuario autenticado; «Usar modelo» requiere predictions.use y versión publicada elegida. El catálogo sólo integra las acciones propietarias. Identidad histórica del propietario conserva subject y texto seguro según EDH-103; fallos técnicos indispensables son explícitos. El diseño no certifica implementación. Los adjuntos históricos se conservan; EDH-103 A01–A07 constituyen la especificación técnica de I11 una vez publicada y aprobada.


## Anexos normativos y referencias

* [A01-catalog-public.openapi.yaml](../anexos/A01-catalog-public.openapi.yaml) — fuente compartida de I11.
* [A04-frontend.md](../anexos/A04-frontend.md) — fuente compartida de I11.
* [A06-aceptacion.csv](../anexos/A06-aceptacion.csv) — fuente compartida de I11.

Los enlaces relativos son válidos en el paquete y el repositorio; en Jira se convertirán en enlaces a commit fijo durante R5. No se certifica ejecución ni se autoriza despliegue. Preservar adjuntos históricos hasta I17.
