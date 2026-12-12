# A02 — Persistencia, integridad referencial y migraciones candidatas

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

## Estructura de propiedad
- Único propietario SQL del módulo: `appdb.model_catalog`, con migraciones bajo `tpp_migrator` y grants mínimos según I07/I09. No acceso cruzado a bases; sin triggers.
- Entidades propietarias históricas: modelos/versiones/métricas declaradas/artefactos/idempotencia/outbox/manifiestos. La descomposición y DDL definitivos deben conciliarse con I09 y EDH-83; los ejemplos del ZIP no están ejecutados.
- La fuente `edh59-model-versions.sql` define `model_version_artifacts(version_id,storage_key,sha256,storage_status,ever_published)` y unicidad `(version_id,id)`. `model_versions(id,artifact_id)` requiere FK compuesta que impida referencias a otra versión. `ever_published` no se resetea.
- El SQL histórico de manifiestos define `model_version_execution_manifests(version_id PK,manifest_schema_version,runtime_id,runtime_version,artifact_format,artifact_ref,artifact_sha256,input_adapter_id/version,output_adapter_id/version)`. El checksum del artefacto exige hexadecimal **minúscula**, el manifiesto histórico admite también mayúsculas; resolver backfill y normalización con evidencia.

## Invariantes transaccionales
- BORRADOR→PUBLICADA→RETIRADA, con marca histórica de SemVer publicado; sólo BORRADOR nunca publicado puede eliminarse. Una recomendada PUBLICADA como máximo, o null. No borrar objetos históricamente protegidos.
- `READ COMMITTED`, locks EDH-71 en orden categorías UUID ASC → modelo → versiones UUID ASC → dependientes, rollback y hasta tres intentos en 40P01/40001/55P03. Sin I/O externo bajo locks.
- Idempotency-Key UUIDv4 obligatoria CREATE/CLONE; opcional PUBLISH/RETIRE; retención inicial configurable 24 h y commit conjunto con mutación/outbox. No reutilizar registro administrativo I03.

## Migración segura — secuencia propuesta, NO SQL ejecutable
1. Inspeccionar migraciones reales I09 y naming de tablas/constraints; inventariar versiones históricas y artefactos físicos.
2. Introducir estructuras compatibles sin obligar a inventar manifiestos de versiones PUBLICADAS previas; comprobar referencias y unicidad con datos reales.
3. Normalizar checksums con evidencia sobre bytes; no inferir digest, runtime ni adaptador de un string `framework`.
4. Correr validaciones PostgreSQL sobre copia restaurable; certificar permisos y camino de vuelta para consumidores.
5. Proteger autorizaciones CONFIRMED y objetos históricamente publicados incluso durante rollback.

## Bloqueos
- `artifact_ref` (texto) vs `artifact_id` UUID vs `storage_key`: semántica y FK extra pendientes.
- Diseño de obligación durable y exclusión de cleanup no existe en DDL legado: **DELETE remoto automático deshabilitado** hasta resolución/certificación.
- Backfill, grants, rollback, integridad PostgreSQL real no certificados: G02, G03, G05 abiertos.

## Pruebas exigibles
FK cruzada, unicidad SemVer, double first publish, null recomendada, grants, DDL clean/evolution, crash tras MinIO y antes de commit, rollback y retención histórica. Owners EDH-83 / EDH-71 / I07 / EDH-112.
