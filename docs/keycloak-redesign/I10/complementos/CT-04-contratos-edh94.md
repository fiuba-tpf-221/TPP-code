# CT-04 — INPUT/OUTPUT EDH-94/96/99/100/101

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

INPUT y OUTPUT separados, TABULAR/TEXT/IMAGE, schema_version backend, revisión optimistic `expectedRevision` (0 alta); PUT completo. Guardar BORRADOR incompleto consistente, publicar exige completos. 409 CONTRACT_MODIFIED conserva edición local, 422 validación inválida por path. DECIMAL(15,6) exacto, INTEGER sin boolean, DATE/DATETIME estrictos, cardinalidades/required/nullable independientes. En inferencia `decode→validate INPUT→CONFIRMED→predict→validate OUTPUT→encode`, reutilizar validador EDH-96 y adaptadores versionados. No introducir endpoints/validadores paralelos.


## Evidencia recuperada EDH-94 — conciliación de cierre

Fuentes originales disponibles: `edh94-contracts.sql`, `edh94-bff.openapi.yaml`, `edh94-model-catalog-internal.openapi.yaml`, `edh94-diagramas-secuencia.md`, `edh94-matriz-pruebas.csv`. Los dos OpenAPI históricos contienen **3 operaciones cada uno**, rutas equivalentes en `/api/v1` y `/internal/v1`, e idéntica definición de los esquemas principales de dominio. La persistencia de referencia incluye `UNIQUE(version_id,contract_type)`, FK RESTRICT, revisión >=1, schema_version >=1 y no exige ambos contratos a nivel DB: publicación los verifica transaccionalmente. No ejecutar este DDL como migración final.

La propiedad de estos contratos y reglas continúa en EDH-94. **No trasladar sin adaptación la seguridad de los adjuntos** (`SessionCookie`, `X-Internal-Context`, `traceId` UUID), incompatible con Bearer Keycloak/TraceId W3C I02. I10 A01 conserva un `Contract` simplificado provisional sin referencias internas: no es el `Contract` canónico EDH-94 ni debe sustituir sus DTO. Su eliminación está bloqueada hasta inspeccionar SDK/consumidores externos.

El anexo `edh94-matriz-pruebas.csv` contiene 55 escenarios con `evidencia_ci` pendiente. No se consideran ejecutados y no se fusionan automáticamente con los 322 pendientes I10 ni con los 382 registros brutos sin deduplicación. Un adaptador público EDH-94 y sus pruebas de compatibilidad quedan pendientes de su propietario.
