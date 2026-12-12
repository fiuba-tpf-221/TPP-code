# A02 — Consultas, persistencia y consistencia

**Propietarios:** EDH-104 (repositorio), EDH-106 (orquestación); EDH-103 (diseño). **Alcance:** sólo lectura de catálogo; decisiones I11-D09–D14/D25. No migración ni implementación certificada.

## Fuentes y límites físicos

- I08/03: `model_catalog.model_categories(id,name,is_active,...)`; I09/03: `models(id,name,short_description,detailed_description,documentation,owner_id,category_id,status,first_published_at,...)`, `model_tags(model_id,name)`, `model_collaborators(model_id,name)`. Categoría por FK, propietario `TEXT COLLATE "C"` exacto, colaboradores declarativos de texto. No joins a Keycloak.
- I10/EDH-83 es propietario de `model_versions`, SemVer, metadatos, `published_at`, recomendada y FK; EDH-94/95 de `model_version_contracts(version_id,contract_type,logical_type,definition,schema_version,revision,...)`, UNIQUE(version_id,contract_type). La proyección de persistencia final de versiones y contratos se verifica antes de implementar; no presumir columnas no certificadas. Validar FK de versión recomendada en mismo modelo; recomendada no sustituida.
- EDH-130/133 es propietario de `model_favorite`, relaciones vigentes (`deleted_at IS NULL`). Su DDL histórico `user_id UUID` es incompatible con subject opaco I02/I09. I12 debe conciliar almacenamiento/índice/migración y preservación de identidad histórica; I11 no ejecuta cambio, no convierte a UUID/email. No confundir ausencia de tabla, mapeo no certificado o fallo SQL con ausencia de favoritos.
- `tpp_backend` sólo usa grants de los propietarios en appdb; no nuevos grants generales, tablas, triggers, índices o funciones; migraciones bajo tpp_migrator en EDH-163/I07, exclusión de despliegue, backup/restore. No leer auditdb, keycloakdb ni DB de ejecuciones/rating.

## Semántica canónica de consulta

Router EDH-107 valida forma antes de ejecutar. Parámetros de A01: `search` opcional trim Unicode antes de contar 200 caracteres; vacío equivale a ausente. Usar `lower` y collation ICU objetivo I08/I09 (`model_catalog.category_name_ci`) con parametrización y escape literal explícito de `%`, `_` y backslash. Buscar sólo nombre, descripción corta, etiquetas; no buscar dueño, descripción detallada, documentación o colaboradores. Sin concatenación SQL. UUID de `categoryId`; arrays de filtros repetidos (no CSV), sin combinar versión; normalizar duplicados de opciones sin alterar semántica. Algoritmo/framework deben corresponder a los valores canónicos publicados; normalización/deduplicación case-insensitive consistente con opciones y predicados, conservar un valor de presentación determinista (desempate por representación textual estable). No aceptar valores lógicos ajenos a TABULAR/TEXT/IMAGE, `userId`, pageSize variable, valores escalares múltiples, parámetros desconocidos. `page` entero >=1, default 1; `onlyFavorites` boolean, default false; `sort` default MOST_RECENT. No imponer truncamiento de candidatos ni cambiar pageSize. Parseo inválido 400 INVALID_REQUEST, UUID inexistente válido como filtro: 200 vacío.

Definir V_pub(m) como las versiones de m en estado PUBLICADA con par INPUT/OUTPUT publicado completo según EDH-94. La publicación propietaria garantiza completitud; detectar datos incompatibles y no revelar contratos/versiones inelegibles ni sustituirlos, registrar incidencia sanitizada. No corregir datos durante GET. Un modelo elegible requiere `m.status='PUBLICADO'` y V_pub(m) no vacío. La invariante categoría activa de I08/I09 debe ser verificada en G02/G07, no inventar una regla adicional que oculte categorías históricas administrables. `categoryId` se aplica a m; opciones de filtro provienen de modelos elegibles y V_pub de todo el universo visible, sin aplicar filtros de la consulta actual ni limitar a página; arrays vacíos si no hay opciones. Usar EXISTS (no joins que multipliquen resultados) para etiquetas y para una única versión candidata que cumpla simultáneamente todos los predicados de versión. OR dentro de cada array; AND entre dimensiones y con texto/favoritos. Sin filtro de versión, basta existencia de V_pub. No combinar algoritmos o contratos de versiones distintas. Para nombre case-insensitive, mismo criterio de I09; todos los órdenes deterministas con UUID como último desempate.

### Predicado lógico (pseudocódigo SQL no ejecutable)

```sql
-- Nombres de versiones y columnas físicas sujetos a EDH-83/95, no DDL.
SELECT m.id FROM model_catalog.models m
 WHERE m.status = 'PUBLICADO'
   AND (:category_absent OR m.category_id = :category_id)
   AND (:search_absent OR name_matches_literal(m.name, :search)
        OR name_matches_literal(m.short_description, :search)
        OR EXISTS (SELECT 1 FROM model_catalog.model_tags t
                   WHERE t.model_id=m.id AND name_matches_literal(t.name,:search)))
   AND EXISTS (SELECT 1 FROM V_pub v WHERE v.model_id=m.id
        AND (:algorithm_absent OR algorithm_matches(v,:algorithms))
        AND (:framework_absent OR framework_matches(v,:frameworks))
        AND (:inputs_absent OR input_logical_type(v)=ANY(:input_types))
        AND (:outputs_absent OR output_logical_type(v)=ANY(:output_types)))
   AND (:not_only_favorites OR EXISTS (SELECT 1 FROM favorite_vigente f
         WHERE f.model_id=m.id AND f.actor_subject=:principal_subject));
```

Los nombres auxiliares `V_pub`, `favorite_vigente`, `name_matches_literal` y predicados son notación lógica, **no** vistas/funciones/tablas propuestas. `actor_subject` no es una columna nueva: se mapea a la persistencia definitiva de EDH-130/133. El contrato de consulta de favoritos se invoca por módulo/repositorio local; no leer datos ajenos ni inventar API. Agregados por modelo, no por fila de versión; `COUNT` del universo previo a paginación; 20 por página, totalPages=ceil(totalItems/20), cero para vacío, página fuera de rango 200 items=[] y metadatos reales.

## Orden

| Sort | Claves (en orden) | Fuente |
|---|---|---|
| MOST_RECENT | max(published_at de todas las versiones actualmente PUBLICADAS elegibles del modelo) DESC, id ASC | local |
| NAME_ASC | nombre case-insensitive ASC, id ASC | local |
| FAVORITES_ASC / DESC | conteo vigente ASC/DESC, nombre ASC, id ASC | local EDH-133 |
| MOST_USED | EXITOSAS públicas DESC, nombre ASC, id ASC | EDH-148 |
| RATING_ASC / DESC | con rating antes que sin rating; media no redondeada ASC/DESC, cantidad DESC, nombre ASC, id ASC | EDH-141 |

Los filtros de versión definen si el modelo entra, no limitan el conjunto de versiones publicado usado para MOST_RECENT ni el contador público de ejecuciones. No ordenar por metadata descriptiva ni por la recomendada. No convertir null de indisponibilidad a cero. Si una métrica obligatoria no se obtiene de todo el universo, 503, nunca página/ranking parcial.

## Algoritmo y fronteras transaccionales

1. El router autentica y valida; el servicio recibe Principal y query normalizada. Para orden local iniciar snapshot PostgreSQL `REPEATABLE READ READ ONLY` si hay varias sentencias (conteo/página/proyección). Leer universo filtrado, total, página, versiones/recomendada y estado local favorito necesario. Para ranking externo, leer candidatos **todos** sin LIMIT/OFFSET, claves de desempate y hechos de elegibilidad publicados que permitan detectar cambios relevantes. Finalizar transacción antes de cualquier IO remoto.
2. Si ranking externo, EDH-105 reúne agregados obligatorios completos según A03, valida cobertura, ordena globalmente y corta página. Para orden local no solicita métricas de los candidatos fuera de página. Leer/enriquecer página de forma local consistente y traer sólo agregados visuales adicionales de los IDs seleccionados; reusar métrica obligatoria ya obtenida para el ranking. Resolver propietarios únicos de DTO finales fuera de SQL. Si un estado favorito sólo informativo no está disponible, usar null + FAVORITES; si participa en filtro/ranking, fallo 503. Una caída SQL que impida determinar elegibilidad/total no permite respuesta 200 parcial.
3. Inmediatamente antes de emitir respuesta, abrir nuevo snapshot local breve de sólo lectura. Verificar que los ítems a devolver siguen satisfaciendo predicados, que las versiones/recomendada que se exponen siguen PUBLICADAS y pertenecen al modelo, que proyección y claves relevantes no quedaron obsoletas. Para ranking externo comparar conjunto de IDs elegibles y hechos de versiones relevantes para el ranking; para local comparar total/página calculados y hechos relevantes bajo el nuevo snapshot. Usar consultas set-based y sin IO remoto. Ante cambio relevante detectado, descartar la respuesta previa y repetir 1–3 **una sola vez**, incluido ranking y total/página completos. Si segundo cambio detectado, no volver a buclear: suprimir ítems que no satisfacen predicados o cuyos datos de publicación/recomendada/proyección no pueden certificarse en el snapshot final; conservar metadatos del último cálculo, incluso página más corta. No devolver versión retirada ni recomendación inventada. No prometer ausencia de cambios ocurridos después del último snapshot ni consistencia atómica con proyecciones remotas. No mantener locks de escritura para responder GET. Si falla la revalidación por dependencia indispensable, 503 en vez de devolver datos anteriores.
4. Detalle: snapshot de modelo elegible, datos declarativos y versiones PUBLICADAS, recomendada opcional; resolver owner/métricas fuera SQL; revalidar todos los elementos publicados que se exponen. Ante cambio repetir una vez; si modelo ya inelegible -> 404, si versión seleccionada dejó de estar publicada -> 404 para GET versión. Para detalle modelo después de segundo cambio devolver exclusivamente proyección certificable en snapshot final (prunar versiones y limpiar recomendada si procede; si no puede reconstruirse DTO seguro, 503). GET versión lee par completo, metadatos y métricas declaradas, valida pertenencia y estado antes de retornar; no autoriza inferencia. GET filtros usa snapshot de sólo lectura para el universo y opciones; no expone datos privados. Las opciones pueden cambiar antes de la siguiente búsqueda.
5. No eventos de dominio, escrituras de catálogo, auditoría funcional ni Outbox por GET. No caché distribuida, materialización adicional, locks de escritura ni transacción distribuida. Trazas y métricas técnicas con cardinalidad acotada, sin payload sensible. Las publicaciones/retiros siguen EDH-71/I09/I10 y aceptación durable EDH-112.

## Preflight de índices (lectura, no migración)

En ambiente aislado/restaurado, con conexión autorizada a appdb, verificar `current_database()`, `current_user`, propietario/schema, encoding UTF8, collation ICU y versión efectiva; usar los SELECT siguientes para inventario antes de diseñar queries definitivas. No ejecutar DDL, no asumir que nombres históricos existen; revisar FK/índices/ACL positivos y negativos con EDH-163.

```sql
SELECT current_database(), current_user, current_setting('server_encoding');
SELECT table_schema, table_name, column_name, data_type, udt_name, is_nullable
FROM information_schema.columns
WHERE table_schema='model_catalog' AND table_name IN
 ('models','model_tags','model_collaborators','model_categories','model_versions','model_version_contracts','model_favorite')
ORDER BY table_name,ordinal_position;
SELECT schemaname,tablename,indexname,indexdef FROM pg_indexes
WHERE schemaname='model_catalog' ORDER BY tablename,indexname;
SELECT conrelid::regclass AS tabla,conname,pg_get_constraintdef(oid) AS definicion
FROM pg_constraint WHERE connamespace=to_regnamespace('model_catalog') ORDER BY 1,2;
SELECT collname,collprovider,collisdeterministic,collversion
FROM pg_collation WHERE oid=to_regcollation('model_catalog.category_name_ci');
```

Ejecutar `EXPLAIN (ANALYZE, BUFFERS)` sólo sobre consultas SELECT definitivas parametrizadas y datasets controlados 100/1.000/10.000 modelos con distribución de versiones, tags y favoritos. Comparar planes, filas, cardinalidad y tiempos; registrar PostgreSQL/ICU, hardware, tamaño, datos, percentiles end-to-end. No instalar pg_trgm ni nuevos índices en MVP inicial; cualquier cambio posterior requiere evidencia, owner y autorización separada. p95 <1 s búsqueda simple y <4 s ranking externo son hipótesis experimentales, no SLA ni pruebas ejecutadas. No prometer tiempo total con timeout por lote.
