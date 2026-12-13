-- I17-R3 / D04,D43. appdb, esquema model_catalog. REFERENCIA NO EJECUTABLE COMO MIGRACION APROBADA.
-- Actores issuer/sub exactos, sin normalización ni inferencia de UUID históricos.
-- Si existen filas, verificar mapeo acreditado y evolución aditiva; bloquear si no se puede acreditar.
-- No crear schema/roles ni ejecutar grants sin reconciliar I07.
-- EDH-94 / EDH-60. ESQUEMA DE REFERENCIA; NO ejecutar directamente en producción.
-- Migración versionada posterior a EDH-83, previa inspección del esquema real. Sin triggers.
-- Aplicar mediante migración versionada, idempotente al nivel de la herramienta y reproducible en CI.
-- No utilizar IF NOT EXISTS para cambios evolutivos ni ocultar divergencias del esquema.
CREATE TABLE model_catalog.model_version_contracts (
 id UUID PRIMARY KEY,
 version_id UUID NOT NULL REFERENCES model_catalog.model_versions(id) ON DELETE RESTRICT,
 contract_type VARCHAR(10) NOT NULL CHECK (contract_type IN ('INPUT','OUTPUT')),
 logical_type VARCHAR(10) NOT NULL CHECK (logical_type IN ('TABULAR','TEXT','IMAGE')),
 definition JSONB NOT NULL CHECK (jsonb_typeof(definition)='object'),
 schema_version INTEGER NOT NULL DEFAULT 1 CHECK (schema_version >= 1),
 revision INTEGER NOT NULL DEFAULT 1 CHECK (revision >= 1),
 created_at TIMESTAMPTZ NOT NULL,
 updated_at TIMESTAMPTZ NOT NULL,
 created_by_issuer TEXT NOT NULL CHECK (length(created_by_issuer) > 0),
 created_by_sub TEXT NOT NULL CHECK (length(created_by_sub) > 0),
 updated_by_issuer TEXT NOT NULL CHECK (length(updated_by_issuer) > 0),
 updated_by_sub TEXT NOT NULL CHECK (length(updated_by_sub) > 0),
 CONSTRAINT uq_contract_version_direction UNIQUE (version_id, contract_type),
 CONSTRAINT chk_contract_dates CHECK (updated_at >= created_at)
);
-- Índice del filtro por tipo lógico/dirección para EDH-61.
CREATE INDEX idx_mvc_logical_direction_version ON model_catalog.model_version_contracts(logical_type, contract_type, version_id);
-- INSERT de primera creación con expectedRevision=0; bajo lock modelo→versión:
-- INSERT ... revision=1; unique conflict => CONTRACT_MODIFIED.
-- UPDATE condicionado por revision, tras comprobar no-op y mantener locks.
-- No hay restricción que exija dos contratos al estado PUBLICADA;
-- la comprobación es responsabilidad del servicio transaccional EDH-88.
-- Los contratos de versión BORRADOR se borran explícitamente antes de model_versions.
-- Model Catalog API debe ser el único escritor autorizado.

-- CHECKLIST DE MIGRACION EVOLUTIVA:
-- 1. Validar tipos y claves de model_versions(id) y roles actuales de Catálogo.
-- 2. Aplicar CREATE TABLE/INDEX en herramienta de migraciones bajo control de versión;
--    bloquear despliegue si existe tabla con forma incompatible. No usar IF NOT EXISTS
--    como sustituto de evolución real. Preservar datos existentes.
-- 3. Restringir USAGE/SELECT/INSERT/UPDATE/DELETE al rol de Model Catalog API;
--    consumo por interfaces autorizadas, nunca acceso SQL desde otra API.
-- 4. Probar UNIQUE(version_id,contract_type), FK RESTRICT, checks JSONB, fechas y revision.
-- 5. Probar dos sesiones concurrentes expectedRevision=0: una confirmación y un 409.
-- 6. Integrar borrado explícito de contratos en transacción de eliminación de BORRADOR.
-- 7. Rollback: NO efectuar DROP TABLE en entornos con registros sin respaldo y
--    procedimiento de reversión de datos aprobado; preferir rollback de app compatible.
-- 8. Validar instalación limpia y migración de base poblada en PostgreSQL real.
-- 9. La precisión DECIMAL(15,6) corresponde a valores lógicos JSON; se valida en
--    biblioteca versionada con decimal exacto, NO en columna SQL numeric.
