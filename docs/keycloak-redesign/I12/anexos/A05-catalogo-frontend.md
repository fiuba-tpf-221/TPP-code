# A05 — Consultas locales, integración con catálogo y frontend

**Propietarios de implementación:** EDH-133 y EDH-135; coordinación EDH-104/105/106/107/108/109/110/111 y EDH-158. Dueño del anexo: EDH-130. I12-D29–D34. Contratos [I11 A01](../../I11/anexos/A01-catalog-public.openapi.yaml), [A02](../../I11/anexos/A02-consultas-consistencia.md), [A03](../../I11/anexos/A03-integraciones.md), [A04](../../I11/anexos/A04-frontend.md), [A07](../../I11/anexos/A07-dependencias-gates.md). I12 A01 es propietario sólo de las dos mutaciones. No alterar OpenAPI I11, no replicar CatalogPage, filtros, detalle o ranking.

## 1. Consultas y reglas de datos

La identidad personal se obtiene del Principal humano validado, sólo issuer objetivo y subject exacto bajo C. La fuente local es `appdb.model_catalog.model_favorite` con `deleted_at IS NULL`; no usar historial cerrado ni sumar altas históricas. Elegibilidad I11 (PUBLICADO, existencia de versión PUBLICADA con INPUT/OUTPUT completo, recomendada opcional) y todas las condiciones de filtros/orden de I11 A02. No inferir visibilidad sólo de la existencia del favorito. El propietario puede tener favorito propio. Identidad desconocida o esquema no compatible no es false; no consultar el esquema legado con cast y no intentar autoconciliar durante GET. No acceso a otra BD, no llamada HTTP interna, no contador materializado. Consulta set-based con parámetros, no concatenar identidad ni modelo. `EXISTS` evita multiplicar filas por versiones/relaciones; el índice parcial da unicidad vigente por par.

### Correspondencia exacta de DTO entre I11 e I12

En I11 `CatalogItem`/`ModelDetail` reutilizan `CatalogItemFields`: estado personal en `isFavorite`, contador público en **`metrics.favorites`** (schema `Metrics`), y marca de indisponibilidad `unavailableMetrics` con `FAVORITES`. I12 `FavoriteState.favoritesCount` es sólo la respuesta de PUT/DELETE. El repositorio local puede exponer `favoritesCount` como nombre interno, pero EDH-106/107 proyectan ese valor a `metrics.favorites` en las consultas I11, no agregan un campo `favoritesCount` al DTO de catálogo ni alteran `Metrics`. En React EDH-135 adapta `FavoriteState.favoritesCount` al contador de la proyección I11; no cambia el nombre de campo de GET ni lo mezcla con el estado personal. Si el dato no está disponible, mantener el `null`/marca `FAVORITES` permitido por I11, jamás copiar cero o false de un fallback. Los demás campos de `Metrics`, `CatalogPage` y paginación conservan sus contratos I11.

Contrato local de repositorio (notación, no HTTP):
- `getFavoriteStates(principal, modelIds)` sobre IDs autorizados de catálogo, devuelve por cada ID `isFavorite: bool`, `favoritesCount: int>=0`. Distinguir cobertura completa de falla; correlacionar por modelId, no por posición, cero real si SELECT exitoso sin filas. No solicitar relaciones de otro usuario, ni devolver UUID de ciclo/subject en DTO públicos. No N+1, sin límite que trunque silenciosamente ranking.
- `onlyFavorites` se resuelve como predicado EXISTS por par vigente antes de total/ranking/page; AND con filtros existentes; no filtrar después de paginar. Para ranking FAVORITES_ASC/DESC, COUNT vigente de todos los modelos elegibles filtrados, ASC/DESC y empate nombre case-insensitive ASC según I09/I11, UUID modelId ASC. No limitar candidatos antes de ordenar. Para otras órdenes, sólo enriquecer la página donde corresponda; ranking externo de I11 no cambia y debe respetar filtro local previo. `CatalogPage` I11 base 1, pageSize fijo 20, total real antes de corte, fuera de rango 200 con items vacíos y metadatos reales. Sin FavoritesPage ni endpoint adicional.

```sql
-- Pseudocódigo de integración; candidatos_i11 representa el conjunto de la consulta existente,
-- NO vista, tabla ni función nueva. :subject deriva de Principal validado, no del request.
SELECT c.id
FROM candidatos_i11 c
WHERE (NOT :only_favorites OR EXISTS (
    SELECT 1 FROM model_catalog.model_favorite f
    WHERE f.model_id=c.id AND f.user_id=:subject COLLATE "C" AND f.deleted_at IS NULL));
-- Agregados set-based del conjunto requerido, no un SELECT por modelo:
SELECT c.id AS model_id,
       EXISTS (SELECT 1 FROM model_catalog.model_favorite f
               WHERE f.model_id=c.id AND f.user_id=:subject COLLATE "C" AND f.deleted_at IS NULL) AS is_favorite,
       COALESCE(g.cnt,0) AS favorites_count
FROM candidatos_i11 c
LEFT JOIN (SELECT model_id,COUNT(*) AS cnt FROM model_catalog.model_favorite
           WHERE deleted_at IS NULL GROUP BY model_id) g ON g.model_id=c.id;
-- Restringir agregación al conjunto requerido mediante join/subconsulta de candidatos
-- en la consulta definitiva, sin duplicar filas. COALESCE sólo para ausencia confirmada.
```

Los nombres auxiliares son notación; la consulta física y planes son EDH-104/133, sin segunda API. En consultas con varias sentencias usar snapshot REPEATABLE READ READ ONLY de I11. No locks de escritura en GET; terminar transacción antes de IO remoto. Revalidar en snapshot local breve según I11 A02: para `onlyFavorites`, comprobar que filas aún cumplen predicado; para ranking favoritos, detectar cambios relevantes en página, total y claves; con primer cambio recalcular todo una vez (total/ranking/página), con segundo cambio excluir ítems que ya no satisfacen predicados o cuya proyección no puede certificarse y conservar metadatos del último cálculo. No devolver favorito detectado inelegible; no prometer snapshot entre páginas o frente a cambios posteriores. Si datos de ranking/filtro indispensables no se pueden obtener/revalidar, 503 CATALOG_METRICS_UNAVAILABLE según I11 (o SERVICE_UNAVAILABLE para falla SQL base que impida elegibilidad/total; no confundir cobertura con ausencia). No ranking parcial. Para lecturas sin filtro/orden dependiente y estado/contador meramente informativo, null conforme a campos I11 + unavailableMetrics FAVORITES; no false/0 por falla. No devolver 200 parcial si falla SQL que impide construir DTO base. La puerta de habilitación CAT-02/G04 exige compatibilidad/mapeo verificado; no fingir datos con esquema UUID. Al perder disponibilidad o retirarse, ocultar relación utilizable y modelo de ranking público; no cerrar ciclo. Al recuperar elegibilidad según I10, relación vigente reaparece sin nuevo evento; no reactivar RETIRADO fuera de las reglas de modelos.

## 2. Componente frontend y estados

Una única `CatalogPage` compartida con «Mis favoritos» (`onlyFavorites=true`), sin nueva API de usuario ni pantalla histórica. EDH-135 provee componente estrella + contador y servicio de mutación reutilizables en listado y detalle de EDH-108/109; EDH-110 coordina navegación e invalidación. Mantener filtros, búsqueda, sort, page y opciones I11. No protección global con models.manage/predictions.use; cualquier humano autenticado incluso Consulta y propietario. `predictions.use` sólo para acción de inferencia, no condiciona estrella. Usar proveedor React Keycloak, AuthContext/useAuth, httpClient I05/EDH-158, Bearer en memoria, origen/prefijo permitido `/api/v1`; no cookie propia, BFF, Session API, X-Internal-Context, mocks runtime ni token persistido. No llamar Keycloak directamente para otros usuarios.

| Estado | Render/acción | Siguiente paso |
|---|---|---|
| Confirmado false | Estrella vacía, contador real si disponible | Click PUT |
| Confirmado true | Estrella rellena, contador real si disponible | Click DELETE |
| Desconocido / indisponible | Estado explícito «No disponible temporalmente»; no estrella falsa ni cero | Relectura manual; deshabilitar mutación hasta recuperar estado y elegibilidad |
| Mutación pendiente | Mantener último valor confirmado, indicar progreso, bloquear otros clicks del mismo modelo/actor/sesión incluso en otro componente | Esperar respuesta, no optimismo ni modal |
| 200 confirmado | Aplicar FavoriteState si corresponde a generación actual; marcar resto de proyecciones invalidadas | Refrescar detalle/lista y ranking dependiente |
| 400/403/404/409 conocido | Error seguro según código, no simular éxito; 404/409 refrescar elegibilidad; RESOURCE_BUSY relectura antes de acción nueva | Mantener/invalidar último confirmado según error |
| 401 | Manejar con auth común I05, limpiar sesión/estado según política; no replay ciego de mutación | Reautenticar si corresponde |
| 500/503 / timeout / desconexión / abort después de envío | Resultado potencialmente incierto; mostrar estado desactualizado, bloquear acción hasta GET seguro; sin logout por 503 ni reenvío | Reconsulta, no inferir si solicitud tuvo efecto |
| 200 pero recarga falla | Conservar éxito de mutación confirmada; vista global explícitamente desactualizada y sin acciones sobre datos invalidados | Reintentar sólo GET |

No confirmar cambio visual por click, no modal, no manipular `favoritesCount` con incrementos locales. Al quitar en `onlyFavorites=true`, reconsultar página/total/orden global. Si página actual queda fuera de rango, adoptar primera/última válida según UX I11 tras respuesta del servidor (si totalPages=0, page=1 y vacío), sin loop; conservar restantes filtros, ofrecer quitar filtro/volver al catálogo. Si cambio de filtro/búsqueda/orden/onlyFavorites, page=1 según I11; si misma búsqueda después de mutación, mantener página válida. En ranking FAVORITES no mover elementos localmente, aún si la fila actual cambia; solicitar algoritmo global. Cuando mismo modelo presente en lista y detalle, compartir estado/invalidador por par y generación (no almacenar token ni datos personalizados entre sesiones). GET posterior a confirmación puede devolver estado más nuevo por otra acción; no resucitar respuestas anteriores. Distinguir requestId/generation local para descartar respuestas anteriores: captura issuer+sub+generación de autenticación, parámetros y secuencia; invalidar/abortar lecturas al cambiar filtros o modelo y descartar si no coincide. En logout/cambio cuenta eliminar selección, estado personal, errores y pendientes; abortar espera no significa cancelar transacción remota. Refresh token del mismo actor/sesión no cambia identidad; no aceptar respuesta de sesión anterior. Una respuesta tardía de A nunca modifica B. No auto-replay de mutación ante refresh, timeout o error. Estado de UI y transporte no son autorización backend.

## 3. Integración, accesibilidad y aceptación

Estrella accesible con botón, etiqueta "Agregar a favoritos"/"Quitar de favoritos", `aria-pressed` sólo si estado conocido, estado deshabilitado/ocupado, foco y mensaje accesible `aria-live`; no depender sólo de color. Contador usa valor entero confirmado, diferencia 0 y desconocido, renderizar texto seguro, sin exponer subjects. Reutilizar layout, Pager, estado de vacío y búsqueda con debounce 300 ms de I11. Sin polling implícito. No logs de tokens, headers, sujetos en métricas ni respuestas privadas de otros usuarios. Pruebas React/E2E listado/detalle/Mis favoritos, propietario y rol sin permisos, doble click cruzado, cambios de identidad y refresh, errores 401/403/404/409/503, resultados inciertos, recarga fallida, último favorito, filtros, rankings, accesibilidad y servidor real. Regresión EDH-111 sin duplicar pruebas de rating/métricas/inferencia. G06/G07/G08 e I11-G04 permanecen OPEN.
