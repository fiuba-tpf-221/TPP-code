# A03 — Arquitectura, propiedad y seguridad de Métricas
**Propietario EDH-144.** US-21 / EDH-66. I16-D01–23, D56–70, D134–155, D156–168; PR01–PR07 y precisiones de consolidación del expediente. Especificación documental; gates abiertos. No autoriza despliegue.

## 1. Alcance y responsabilidades
- React / EDH-158 utiliza KeycloakAuthProvider, AuthContext, useAuth y httpClient de I05. Nginx publica `/api/v1`; routers FastAPI de dominio validan `tpp_security` (I02). No BFF autónomo, Session API, cookie propia, X-Internal-Context, proxy genérico, nuevo menú, nueva base o contenedor por comodidad.
- EDH-145 es propietario de migraciones/proyecciones/ACL; EDH-146 consumidor de eventos; EDH-147 cálculo privado; EDH-148 agregado público; EDH-149 rutas públicas y UX; EDH-150 reconstrucción, operación y aceptación. EDH-144 coordina interfaces. Inferencias (EDH-112/121) es fuente de verdad de ejecución/estado/posición/snapshot; Catálogo (EDH-75/82/103/105, publisher EDH-93) de propiedad, versión y elegibilidad. Métricas jamás escribe dominio ajeno. Favoritos, Rating, historial individual, auditoría y Monitoring siguen sus propios contratos. No inventar funcionalidades administrativas ni reglas de moderación EDH-67.
- I07 conserva tres bases: appdb (incl. dominio ML), auditdb, keycloakdb. Separación lógica de unidades propietarias, no tres nuevas bases por servicio. Reutilizar /tpp-ml y /tpp-audit según dueño; nunca enviar payload de negocio por cola de auditoría ni ejecutar ML a causa de error de Métricas. Topología y nombres reales pendientes de inventario G03/G05.

## 2. Autorización por operación
| Operación | Identidad y control |
|---|---|
| Cuatro GET privados A01 | JWT humano RS256, issuer configurado exacto, audiencia tpp-api, azp frontend-client; `models.manage` efectivo y propietario actual. Sin bypass de administrador ni `predictions.use`. |
| Catálogo público I11 | Autenticado, sin permiso funcional nuevo; no habilita GET privado. |
| Agregado público A02 | Caller Catálogo autorizado explícitamente; preferir local; HTTP técnico DENY_UNTIL_CERTIFIED. No JWT humano, ni tpp-admin. |
| Snapshot I15/EDH-82 | Caller Métricas con capacidad lógica de bootstrap; local preferido, HTTP técnico denegado hasta perfiles de ambos extremos. |
| Consumo de broker | Credenciales de infraestructura aisladas y ACL de mínimo privilegio; validación de contrato/identidad del productor; no usar acceso al broker como autorización HTTP. |

Aplicar I02 íntegro: un Authorization, token máximo 16384 bytes, JWT access token RS256, firma/JWKS URL fija, issuer exacto, audiencia tpp-api y cliente permitido, claims válidos, vida máxima 300 s, skew 5 s; ninguna clave expirada. No resolver URL de token ni confiar headers externos. Validar permisos desde roles de cliente; lista canónica de ocho permisos, sin `metrics.manage`/`metrics:bootstrap` como permiso Keycloak. El rol administrador no exime propiedad. Actor humano `Principal(issuer,sub)` exacto y opaco (sin trim/casefold/UUID coercion). Para datos históricos cuyo issuer no esté almacenado, sólo usar namespace autoritativamente probado según política propietaria, nunca inferir identidad por email. Propietario devuelto por Catálogo con issuer de ambiente demostrado; igualdad exacta de ambos campos. Revalidar cada petición, incluidas versiones y retirados; comprobar pertenencia versionId a modelId. No utilizar proyección de visibilidad como autorización. Validación positiva de permiso antes de lookup; no propietario e inexistente/no visible privada: 404 indistinguible conforme I09; permiso faltante 403; 401 credencial ausente/inválida; 503 AUTH_SERVICE_UNAVAILABLE si no puede validarse autenticación y SERVICE_UNAVAILABLE para autoridad o cobertura no verificable. 400 filtros/UUID inválidos; 500 error no previsto seguro. Sin caché de autorización persistente ni ampliar acceso por proyección incompleta.

## 3. Límites de IO y consistencia
Preferir interfaz local explícita con Principal/caller validado y DTO propietario. No consultas SQL ajenas, FK cruzadas, triggers, bloqueo de filas de otro dominio, transacción distribuida ni transacción de Métricas durante HTTP. Autorizar consultando interfaz de Catálogo antes de abrir transacción REPEATABLE READ local y revalidar autoridad al entregar si el resultado depende de cambio concurrente; si no verificable, fallo cerrado, no éxito con identidad obsoleta. No prometer instantánea global ni entre GET separados. Catálogo mantiene su propia revalidación de visibilidad y watermark; ver A09. Consultas agregadas leen sólo proyección local, salvo autorización/revalidación de recursos y verificación explícita de cobertura, nunca consulta síncrona de ejecuciones por métrica. Todo tráfico técnico condicional: identidad, audiencia, scopes/allowlist, origen, Nginx sin /internal/v1, timeouts y permisos reales por gate. No crear cliente ni secreto en esta especificación.

```mermaid
flowchart LR
  UI[React EDH-158] -->|Bearer| N[Nginx /api/v1]
  N --> R[Router Métricas / tpp_security]
  R -->|Principal / autorización| C[Catálogo propietario]
  R --> M[Agregador Métricas]
  C -->|Caller autorizado| M
  I[Inferencias] --> OI[Outbox Inferencias]
  C --> OC[Outbox Catálogo]
  OI --> Q[RabbitMQ /tpp-ml]
  OC --> Q
  Q --> K[Consumidor Métricas]
  K --> P[(appdb / unidad lógica Métricas)]
  M --> P
  K -. snapshot autorizado .-> I
  K -. snapshot autorizado .-> C
```
```mermaid
sequenceDiagram
 participant U as React
 participant R as Router Métricas
 participant C as Catálogo
 participant M as Proyección local
 U->>R: GET con Bearer
 R->>R: Validar JWT, permiso, UUID/filtros
 R->>C: Autorizar owner exacto y pertenencia
 alt No autorizado o autoridad no disponible
  R-->>U: 401/403/404/503 seguro
 else Autorizado
  R->>M: REPEATABLE READ: generación, cobertura y agregados
  M-->>R: DTO confirmado o INCOMPLETE/UNAVAILABLE
  R->>C: Revalidar autoridad pertinente si cambió/no certificable
  R-->>U: 200 confirmado o error seguro sin datos privados
 end
```

## 4. Referencias y activación
[I01 permisos](../../EDH-22/02-permissions-catalog.json), [I02 seguridad](../../I02/01-security-common.openapi.yaml), [I05 frontend](../../I05/06-api-client-contracts.csv), [I07 privilegios](../../I07/05-database-privileges-matrix.csv), [I09 contratos](../../I09/01-models-public.openapi.yaml), [I14 integración](../../I14/anexos/A01-contratos-integracion.md), [I15 A12](../../I15/anexos/A12-exportacion-backfill-metricas.md), A01/A02/A09/A12/A14. Gate G01 seguridad e identidad técnica; G02 identidad histórica; G03 infraestructura. Especificación nueva prevalece sobre narrativa BFF y user_id UUID de anexos originales EDH-144; originales conservados hasta I17.
