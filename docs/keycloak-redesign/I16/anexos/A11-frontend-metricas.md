# A11 — Frontend de Métricas
**Propietario EDH-149.** D09–23, D134–155, D24–41. React EDH-158/I05, API A01. G01/G10. Wireframe original EDH-66 identificado por Jira, imagen no certificada binariamente. No nuevo dashboard, menu, BFF ni auto refresh.

## Navegación y controles
Desde listado de gestión de modelos del propietario (incluye retirados según I09), acción «Ver métricas», sólo permiso models.manage efectivo. Mantener navegación al modelo y regreso conservando contexto de listado conforme patrón I05/I09, ruta protegida; no introducir opción de menú principal. Backend vuelve a comprobar ownership cada GET, UI no es frontera de seguridad. Ningún permiso predictions.use requerido. Direct link a versión valida par UUID y permiso/propiedad; no consultar antes de inicialización de AuthContext. Catálogo público muestra contador EXITOSA y otros agregados propietarios I11–I14 sin exponer privados ni confundir la acción de usar modelo con consultar métricas.

Pantalla privada: encabezado nombre/estado del modelo tomado del detalle propietario (no inventar DTO), selección 7/30/90 días, personalizado (dos date inputs) y todo histórico, default 30d; botón Actualizar. Tarjetas finalizadas, EXITOSAS, FALLIDAS, RECHAZADAS, usuarios únicos, en proceso; última ejecución como fecha/hora local de solicitud o «Sin ejecuciones». Gráfico diario tres series terminales por día Buenos Aires y tabla por versión con estado PUBLICADA/RETIRADA identificado textual y accesible; seleccionar fila lleva al detalle de uso de esa versión, no a `/versions/{id}/metrics` de evaluación. No sumar usuarios únicos por versión. Etiquetas y números exactos; no mostrar null/error como 0. Si la API devuelve la fila sin datos por intervalo, mostrar cero sólo READY; ausencia histórica completa se distingue de ausencia del intervalo mediante A08. Si no hay versiones históricas, tabla vacía certificada. Si se desconoce histórico total, mostrar sólo ausencia del intervalo, no inventar mensaje de ausencia global. Presentación de gráfico con ejes/días locales, texto alternativo y estado visual no sólo color. Wireframe esquemático:
```
Gestionar modelos > Modelo > Ver métricas              [Actualizar]
[7 días] [30 días] [90 días] [Personalizado] [Todo]
[Desde] [Hasta] (si custom; validar ambos)
[Finalizadas] [Exitosas] [Fallidas] [Rechazadas] [En proceso] [Usuarios únicos]
Última ejecución: fecha/hora local / Sin ejecuciones
[Gráfico diario: EXITOSA/FALLIDA/RECHAZADA, fecha de solicitud]
Versión / Estado / Finalizadas / Exitosas / Fallidas / Rechazadas / En proceso / Únicos / Última / Ver uso
```

## Integración API y consistencia de ronda
- GET `/api/v1/models/{modelId}/metrics` indicadores, `/metrics/versions` tabla (cada fila `MetricsResponse` con versionStatus), `/metrics/timeline` series; GET `/api/v1/models/{modelId}/versions/{versionId}/usage-metrics` detalle. Mismos filtros validados; no enviar actor/owner en parámetros; no llamadas a `/internal/v1` ni consultar directamente productor. `/metrics` de versión declarada no se reutiliza. Conservar arrays históricos del listado/serie; contrato A01. Se añade versionStatus a filas para cumplir identificación de retiradas sin inferir por conteos; ver PR08. Cada GET es una observación coherente, no snapshot común entre llamadas; no inferir consistencia atómica de timestamps iguales. Si paneles tienen cortes distintos, no prometer sincronía; mostrar indicación de corte cuando el DTO dispone; no sumar filas para sustituir indicador fallido. 
- Carga inicial al ingresar; actualización manual; cambio de filtros/versión dispara nueva ronda; no polling/auto refresh de métrica. Validar calendario y rangos antes de enviar, from/to sólo custom. Si filtro inválido, informar sin aplicarlo; conservar filtro anterior con etiqueta inequívoca, no lanzar consulta inválida. No forzar logout por 403/503. 401 coordinado por I05; 404 mostrar recurso no accesible; 503 indicar «Métricas no disponibles temporalmente», sin render cero ni error crudo. Si sólo una sección falla, no certificar pantalla completa, marcar sección indisponible y no mezclar con ronda anterior como actual. Cancelación/timeout mediante cliente común.
- Identidad de solicitud: `(issuer exacto, sub opaco, sessionGeneration, modelId, versionId|null, period,from,to,requestGeneration,operation)`; guardar sólo en memoria privada, no logs. Al iniciar nueva ronda, cancelar abortables, invalidar resultados anteriores; aplicar sólo respuestas que coinciden con actor, permiso vigente, generación, ruta, filtro y última secuencia; descartar tardías aun si cancelación no efectiva. Cambio de actor, revocación de permiso, logout o sesión inválida limpia datos/requests y desmonta vista. No usar localStorage/sessionStorage/caché compartida para datos privados; Cache-Control no-store. No utilizar Mock API en runtime. Si permiso reaparece, consultar nuevo contexto sin recuperar datos anteriores. Refresh de Keycloak no equivale a auto refresh de Métricas.

## Estados y pruebas
| Estado | UI y efecto |
|---|---|
| AUTH_INIT | Sin flash protegido ni requests privados |
| LOADING (nueva ronda) | Skeleton accesible, datos anteriores no se etiquetan actuales |
| READY datos | Tarjetas/tabla/gráfico según respuesta válida, asOf cuando presente |
| READY vacío | 0 / sin ejecuciones en ámbito certificado, last null |
| INVALID_FILTER | Mensaje de campo; no aplicar ni consultar |
| INCOMPLETE/UNAVAILABLE/503 | Mensaje indisponible, acción Actualizar habilitada, no 0; 403/503 no logout |
| STALE/CANCELLED | No actualizar estado; si sesión cambió, limpiar |
| ACCESS_DENIED/404 | No revelar propietario/recursos; volver a gestión |

```mermaid
stateDiagram-v2
 [*] --> AUTH_INIT
 AUTH_INIT --> LOADING: Principal y permiso válidos
 AUTH_INIT --> ACCESS_DENIED: Sin autorización
 LOADING --> READY: Respuesta vigente y certificada
 LOADING --> UNAVAILABLE: Error 503 o respuesta inválida
 READY --> LOADING: Filtro válido / Actualizar / otra versión
 UNAVAILABLE --> LOADING: Acción manual
 READY --> READY: Filtro inválido, no se aplica
 LOADING --> ACCESS_DENIED: Sesión o permiso revocado
 READY --> ACCESS_DENIED: Sesión o permiso revocado
 UNAVAILABLE --> ACCESS_DENIED: Sesión o permiso revocado
```
E2E: owner y no owner, usuario sólo predictions.use, cambio de permisos/token, navegación/retirados, filtros y límites fecha, dos requests invertidos, logout/login de otro actor, 401 concurrente, 403/503 sin logout, no mocks/persistencia; inspeccionar red sin inputs/output ni tokens en logs. Ver A13 y G10.
