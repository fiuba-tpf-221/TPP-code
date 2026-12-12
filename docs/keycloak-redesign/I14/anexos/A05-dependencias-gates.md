# A05 — Dependencias, gates y traspasos
**Propietario:** EDH-110. I14-D01–D05, D29–D40. Diseño R2 aprobado; propuesta definitiva R4; 0/8 gates certificados.

## 1. Matriz de ownership y alcance
| Tarjeta | Rol y modificación |
|---|---|
| EDH-110 | Descripción integral y título «Implementación EDH-61 (7/8) – Integración transversal del catálogo»; A01/A02/A03/A05 |
| EDH-105 | Complemento aditivo de lotes; conserva descripción anterior |
| EDH-111 | Complemento aditivo de aceptación; A04; conserva matriz I11 |
| EDH-61/103/104/106/107/108/109 | Referencias I11, sin modificación |
| EDH-130/133/134/135/136 | Favoritos I12, sin modificación |
| EDH-137/140/141/142/143 | Rating I13, sin modificación |
| EDH-62/112 | Inferencias I15, traspaso, sin modificación |
| EDH-66/144/148/149/150 | Métricas I16, traspaso, sin modificación |
| EDH-158 | Transporte I05, sin modificación de descripción |
No nuevas tarjetas, servicios, endpoints, tablas, permisos ni eventos. No modificar estado, asignación, prioridad, etiquetas ni adjuntos anteriores. Sólo archivos I14 en rama redisenio-keycloak.

## 2. Relaciones directas EDH-110 verificadas en R1
| ID Jira | Tipo/dirección desde EDH-110 | Destino |
|---|---|---|
|10496|Relates|EDH-135|
|10538|Relates|EDH-149|
|10588|Relates|EDH-103|
|10598|Blocks entrante|EDH-107|
|10599|Blocks entrante|EDH-108|
|10600|Blocks entrante|EDH-109|
|10601|Blocks saliente|EDH-111|
|10603|Relates|EDH-142|
|10768|Relates|EDH-112|
Único nuevo Relates aprobado: EDH-110 ↔ EDH-158 (sesión, transporte e invalidaciones). Verificar ausencia en ambos extremos antes de crear, releer ambos y registrar ID. Resultado esperado EDH-110: 10 relaciones, seis Relates y cuatro Blocks históricos, si no hay otros cambios concurrentes. No añadir Blocks ni eliminar vínculos. No crear Relates EDH-141/148/133 desde EDH-110 porque EDH-105 ya se relaciona con ellos (10602/10536/10491); EDH-110 ya se relaciona con EDH-135. Preservar histórico.

## 3. Gates operativos
| Gate | Responsable/coordinación | Evidencia de cierre (todos OPEN) |
|---|---|---|
| I14-G01 | EDH-158/107/110/111, I01/I02/I05 | JWT/JWKS Keycloak real, Nginx, sesión A/B y nueva sesión mismo actor, sujeto opaco, permisos dinámicos, no cookies/BFF ni rutas internas públicas |
| I14-G02 | EDH-105/106/107/110/135/142/111 | Contratos OpenAPI 3.1 y refs transitivas, SDK/DTO, errores, ID/shape/null, autorización local o S2S, ejemplos y tests reales |
| I14-G03 | EDH-110/108/109/135/142/158/111 | Invalidaciones/lecturas tardías, doble click, acciones cruzadas, commit incierto, recarga fallida, accesibilidad, pruebas React/E2E |
| I14-G04 | EDH-104/105/106/110/111 | SQL real/ICU, filtros/ranking global, page correctiva, retiro concurrente, recomputación única y metadata I11 |
| I14-G05 | EDH-105/141/148/111 | Cobertura batch, valores/precisión, fallas, seguridad S2S si necesaria, proyección READY/reconciliación y lag I16 |
| I14-G06 | EDH-110/112/111 | Navegación sin ejecución, autorización/retirada frente a CONFIRMED, I15 contrato real y elegibilidad rating |
| I14-G07 | EDH-110/136/143/111 y propietarios I06 | Outbox/canon real, ausencia de duplicados funcionales, trazas W3C y privacidad |
| I14-G08 | EDH-111/136/143/150 | Matriz A04, tests unitarios/integración/E2E, evidencia CI, benchmarks 100/1000/10000, p50/p95/p99, throughput, EXPLAIN, resultados y límites |
I11-G04/05/06 y G01–G03/G07/G08, I12 gates y I13-G01–G08 permanecen abiertos conforme CONTROL.md. CAT-02/CAT-03 resueltos normativamente en I12/I13, no certificación. I13-G06 y I11-G05 impiden habilitar HTTP rating sin perfil; I13-G04 depende I15. CAT-04 I11-G06 depende I16. Mantener I01–I10 salvedades, no sustituirlas por gates de integración. Mocks sólo tests, no fallback runtime. p95 <1s búsqueda simple y <4s ranking son objetivos experimentales I11, no SLA.

## 4. Traspasos
I15: sustituir BFF/cookie/contexto firmado históricos sin reabrir autorización durable CONFIRMED (coordinación propietario ante retiro). Revalidación backend, identidad issuer/sub exactos, contrato y manifiesto I10/EDH-94/96; conservar reserva, materialización, recuperación, fencing e idempotencia propietaria. Conciliar `/internal/v1/inferences/rating-eligibility`, hasEligibleAttempt frente a eligible opcional, identidad UUID incompatible; respuesta booleana obligatoria, prueba inequívoca de intento formal EXITOSA/FALLIDA/RECHAZADA de cualquier versión histórica, no CONFIRMED ni PENDIENTE/EN_EJECUCION. No nueva ruta/campo elegido por I14. I16: adaptar EDH-144/148/149, retirar responsabilidad BFF histórica; contrato batch público del proveedor (histórico /internal/v1/metrics/public/batch), cobertura todos IDs, READY/asOf/reconciliación/lag y publicaciones/retiros; sólo EXITOSAS de versiones actualmente PUBLICADAS; cero confirmado, seguridad técnica. No almacenar proyección en catálogo. I17: conciliación global, salvedades documentales, adjuntos históricos obsoletos sólo limpieza expresamente autorizada. No certificar runtime a partir de documentos.

## 5. Distribución de anexos
| Tarjeta | Adjuntos nuevos únicos |
|---|---|
| EDH-110 | A01-contratos-integracion.md; A02-frontend-coordinacion-estado.md; A03-flujos-integracion.md; A05-dependencias-gates.md |
| EDH-111 | A04-aceptacion-regresion.csv |
EDH-111 conserva A06-aceptacion.csv I11 (ID 10581, 100240 bytes); EDH-110/105 no devolvieron adjuntos en R1. Confirmar inventario al publicar, no inferir igualdad binaria de Jira por nombre/tamaño. No adjuntar ZIP, descripciones, manifiesto ni scripts a Jira. Referencias absolutas a commit normativo fijo en R5-P3; mantener archivos Git congelados. R5 P1 publicación local autorizada, P2 verificación remota independiente, P3 descripciones/título/complementos, P4 único Relates, P5 adjuntos manuales y metadata, P6 append CONTROL autorizado. Sin merge ni despliegue.

Fuentes [I11 A07](../../I11/anexos/A07-dependencias-gates.md), [I12 A07](../../I12/anexos/A07-dependencias-gates.md), [I13 A07](../../I13/anexos/A07-dependencias-gates.md), [CONTROL](../../CONTROL.md), [A04](A04-aceptacion-regresion.csv).
