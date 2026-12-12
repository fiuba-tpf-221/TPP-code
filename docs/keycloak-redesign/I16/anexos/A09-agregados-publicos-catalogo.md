# A09 — Agregados públicos y CAT-04
**Propietario EDH-148.** D115–133, D19–23, D107–114. Consumidores EDH-105/110/111, productores EDH-82/121. Fuentes [I11 A03](../../I11/anexos/A03-integraciones.md), [I11 A02](../../I11/anexos/A02-consultas-consistencia.md), [I14 A01](../../I14/anexos/A01-contratos-integracion.md), [I15 A12](../../I15/anexos/A12-exportacion-backfill-metricas.md), `EDH-66_metrics_internal.openapi.yaml` ZIP original blob 085f223d4c1c3cbcde2b71ce4bd41f66b225799e. Normativo de consumo I16, no certificación operativa CAT-04.

## 1. Semántica del contador
Por modelId del conjunto elegible definido por Catálogo, contar ejecuciones formales únicas EXITOSA en versiones actualmente PUBLICADAS y elegibles según fuente propietaria. Excluir fallidas/rechazadas/en proceso, cualquier intención no materializada y versiones retiradas; preservar todo histórico privado. Modelo RETIRADO/no visible no aparece en Catálogo/ranking. No inferir elegibilidad por estado aislado: modelo PUBLICADO + versión PUBLICADA y contratos completos según I11, `publicEligible` de Catálogo; recomendada no requerida. Un retiro concurrente que ocurre después de aceptar inferencia puede terminar EXITOSA; sigue privado pero se excluye de público cuando versión retirada. No crear transición de republicación: reevaluar sólo cambios de estado/visibilidad efectivamente permitidos por Catálogo, incluso retiro vía moderación propietaria. No exponer datos individuales.

## 2. Contrato batch A02
Interfaz lógica local autorizada `getPublicUsageCountsBatch(caller,modelIds)`; HTTP condicional POST `/internal/v1/metrics/public/batch`. Body histórico `{modelIds:[UUID...]}` 1..100, sin extras; unicidad semántica al parsear UUID (uppercase/lowercase mismo ID), errores 400; servicio técnico autorizado sólo Catálogo, sin token humano ni tpp-admin, perfil HTTP DENY_UNTIL_CERTIFIED; no exponer `/internal/v1` en Nginx. Response 200 exacto `{counts:[{modelId,successful}],asOf,projectionHealth}`; `successful` entero no negativo; todos IDs una sola vez, orden no contractual. Proyección READY con dos fuentes verificadas; `source.watermark` token original de corte cubierto, `asOf` observación temporal, no equivalencia de cortes globales. Si el caller pide ID inexistente/no elegible/no certificable, no exponer ni devolver cero que implique existencia; tratar lote no certificable 503 (caller sólo debe enviar elegibles). Sin parciales; cero exclusivamente modelo elegible con ausencia confirmada de EXITOSAS de versiones elegibles. Rechazar cobertura incompleta, IDs extra/omitidos/repetidos incluso igual valor, contador float/negativo/null, health no READY/ambigua o shape inválido. UUID correlación semántica, no orden. No asumir omisión=0. Errores A02/I02 seguros, sin exponer actor. `projectionHealth` no acredita existencia de modelo ni reemplaza autoridad.

## 3. Prueba de correspondencia con elegibilidad vigente (PR de consolidación)
La revalidación de I11 es necesaria pero no suficiente si el productor de Métricas arrastra una proyección antigua. Para cada ronda, Catálogo obtiene en su propio snapshot breve el conjunto completo filtrado de IDs y hechos de elegibilidad/versión, claves de ranking y corte propietario verificable cuando exista; cierra SQL antes del batch. Métricas certifica ambas fuentes en la misma lectura local que `counts`. Catálogo compara evidencia del watermark de cobertura de Catálogo devuelto con el corte/estado propietario de la ronda y revalidación final. Una opción conservadora sin modificar el body histórico: igualdad exacta del token propietario certificado de Catálogo y corte confirmado de la ronda (demostrar correspondencia con journal y snapshot); si tokens no comparables o corte global cambió incluso por otro agregado, exigir evidencia equivalente por ámbito o no certificar lote. No comparar como texto ordenado, no asumir igualdad por fecha/lag, no inventar nuevo token o ruta. Si el mecanismo propietario no permite demostrar esa equivalencia sin cambiar contrato, G04/G09 bloquean activación; no fallback. Los cortes de Inferencias son certificados, no prometen sincronía global en tiempo real. No consultar DB de Inferencias ni mantener transacción durante llamada. No añadir `versionIds` al body ni datos privados a response. No snapshots/Outbox/cache de ejecuciones en Catálogo.

```sql
-- Lectura local de Métricas con generación y cobertura certificadas en la misma tx.
-- :eligible_model_ids es el lote validado; las filas de visibilidad deben estar probadas.
SELECT ids.model_id, count(e.execution_id) AS successful
FROM unnest(CAST(:eligible_model_ids AS uuid[])) AS ids(model_id)
JOIN metrics.metric_model_visibility m ON m.generation_id=:generation
  AND m.model_id=ids.model_id AND m.model_status='PUBLICADO' AND m.public_eligible IS TRUE
LEFT JOIN metrics.metric_version_visibility v ON v.generation_id=:generation
  AND v.model_id=m.model_id AND v.version_status='PUBLICADA' AND v.public_eligible IS TRUE
LEFT JOIN metrics.metric_execution e ON e.generation_id=:generation
  AND e.model_id=m.model_id AND e.model_version_id=v.model_version_id AND e.status='EXITOSA'
GROUP BY ids.model_id;
```
Validar antes de SQL que cada ID/modelo es elegible, tiene >=1 versión elegible, correspondencia probada y no referencias omitidas; SQL solo no acredita cobertura. Validar después cobertura exacta del resultado. Si falta versión/estado o `public_eligible` null no devolver cero. Sin filtro privado temporal para contador público (todo histórico de versiones elegibles). El conteo por versión excluye estados que no sean EXITOSA, no suma ejecuciones históricas de retiradas.

## 4. Catálogo y ranking
EDH-105 obtiene **todos** los candidatos filtrados antes de LIMIT/OFFSET; MOST_USED ordena por successful DESC, empate nombre CI ASC y UUID ASC conforme I11. División <=100, máximo inicial 3 simultáneos por proveedor, timeout inicial configurable 2 s por llamada (no SLA total), sin retry automático ni circuit breaker MVP; cancelar trabajo restante ante cancelación/fracaso cuando sea posible. Cero candidatos -> no batch. Para sort indispensable usar mismo valor de ranking en tarjetas; no consulta posterior que cambie orden. Para otros sorts, sólo enriquecer página. Si falla cualquier lote indispensable: Catálogo 503 CATALOG_METRICS_UNAVAILABLE, sin ranking/página parcial por falta de métrica. Si sólo decorativa: successfulExecutions=null y `unavailableMetrics` incluye EXECUTIONS una vez; conservar otras métricas confirmadas (favoritos/rating) y otros modelos/lotes; cero verificado no marca EXECUTIONS. No alterar DTO I11 ni cálculo de I12/I13. Fallo SQL base/autoridad -> SERVICE_UNAVAILABLE según I11.

Revalidar bajo snapshot breve I11 A02 §5: primera diferencia relevante -> recomputar una sola vez universo/total/ranking/página completo; segunda -> suprimir ítems inelegibles/no certificables de última página, preservar metadata último cálculo y no bucle. Si la métrica indispensable no puede acreditarse para universo pertinente, 503 en vez de ranking parcial por falla de proveedor; regla de supresión final no autoriza usar métrica obsoleta. Detalle versión retirada -> 404; modelo inelegible -> 404, no versión recomendada inventada. No asegurar que no cambie después del último snapshot. No mantener locks de escritura para GET.

```mermaid
sequenceDiagram
 participant C as Catálogo EDH-105
 participant M as Métricas EDH-148
 participant D as appdb / proyección
 C->>C: Snapshot universo + elegibilidad + corte propietario; fin tx
 loop Lotes <=100, max 3 simultáneos
  C->>M: modelIds; caller autorizado
  M->>D: REPEATABLE READ: READY + cobertura + counts
  alt Cobertura no certificable
   M-->>C: 503 seguro
  else READY
   M-->>C: counts/asOf/projectionHealth
  end
 end
 C->>C: Validar exactitud, prueba de corte, ordenar, paginar, revalidar
 alt Métrica indispensable incompleta
  C-->>C: 503 CATALOG_METRICS_UNAVAILABLE
 else Sólo informativa no disponible
  C-->>C: null + EXECUTIONS
 else Confirmada
  C-->>C: Respuesta catálogo
 end
```

## 5. Pruebas y gates
Fixture: V1 RETIRADA 120 EXITOSA; V2 PUBLICADA elegible 80; V3 PUBLICADA elegible 50; público 130, privado 250. Retirar V2 -> público 50, privado 250; si evento retrasado no devolver 130 como confirmado. Excluir modelo retirado. Lote 1/100 válido, 0/101 inválido, UUID duplicado lexical/semántico, respuesta extra/omitida/duplicada/negative, timeout y health != READY; cero confirmado con cobertura. Universo 100/1000/10000, ganador fuera de primera página inicial; tie correcto, ningún SQL abierto durante IO. Registrar p95/p99, throughput, planes, latencia de lotes, concurrencia, efectos de segunda revalidación y fallas. No declarar SLA ni ejecutar código productivo. CAT-04 resolución normativa de interfaz condicionada a G04/G09; I11-G06/I14-G05/I15-G11/G12 OPEN. No considerar mock como proveedor certificado.
