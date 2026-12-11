-- I09 A03 candidato DDL objetivo. NO ejecutar sobre instalación existente.
-- Preflight I07/09: inventario, respaldo restaurado, exclusión global y cadena Alembic app.
-- Extraer BEGIN/COMMIT al integrar Alembic; detener ante objetos existentes/divergencias.
BEGIN;
DO $$ BEGIN
 IF current_database() <> 'appdb' OR current_user <> 'tpp_migrator' THEN RAISE EXCEPTION 'Base o identidad incorrecta'; END IF;
 IF current_setting('server_encoding') <> 'UTF8' THEN RAISE EXCEPTION 'UTF8 requerido'; END IF;
 IF to_regclass('model_catalog.model_categories') IS NULL OR to_regcollation('model_catalog.category_name_ci') IS NULL THEN RAISE EXCEPTION 'I08 requerido'; END IF;
END $$;
CREATE TABLE model_catalog.models (
  id UUID PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  short_description TEXT NOT NULL,
  detailed_description TEXT NOT NULL,
  documentation TEXT,
  owner_id TEXT COLLATE "C" NOT NULL,
  category_id UUID NOT NULL REFERENCES model_catalog.model_categories(id) ON DELETE RESTRICT,
  status VARCHAR(20) NOT NULL DEFAULT 'BORRADOR',
  first_published_at TIMESTAMPTZ,
  retired_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL,
  created_by TEXT COLLATE "C" NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL,
  updated_by TEXT COLLATE "C" NOT NULL,
  CONSTRAINT ck_models_name CHECK (name COLLATE "C" = btrim(name, U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000') COLLATE "C" AND length(name)>0),
  CONSTRAINT ck_models_short_description CHECK (short_description COLLATE "C" = btrim(short_description, U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000') COLLATE "C" AND char_length(short_description) BETWEEN 1 AND 500),
  CONSTRAINT ck_models_detailed_description CHECK (detailed_description COLLATE "C" = btrim(detailed_description, U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000') COLLATE "C" AND char_length(detailed_description) BETWEEN 1 AND 10000),
  CONSTRAINT ck_models_documentation CHECK (documentation IS NULL OR (documentation COLLATE "C" = btrim(documentation, U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000') COLLATE "C" AND char_length(documentation) BETWEEN 1 AND 20000)),
  CONSTRAINT ck_models_status CHECK (status IN ('BORRADOR','PUBLICADO','RETIRADO')),
  CONSTRAINT ck_models_history CHECK (
    (status='BORRADOR' AND first_published_at IS NULL AND retired_at IS NULL)
    OR (status='PUBLICADO' AND first_published_at IS NOT NULL AND retired_at IS NULL)
    OR (status='RETIRADO' AND first_published_at IS NOT NULL AND retired_at IS NOT NULL)
  ),
  CONSTRAINT ck_models_dates CHECK (updated_at >= created_at AND (first_published_at IS NULL OR updated_at >= first_published_at) AND (retired_at IS NULL OR updated_at >= retired_at)),
  CONSTRAINT ck_models_subjects CHECK (length(owner_id)>0 AND length(created_by)>0 AND length(updated_by)>0),
  CONSTRAINT ck_models_creator_owner CHECK (owner_id = created_by),
  CONSTRAINT ck_models_publication_dates CHECK (first_published_at IS NULL OR first_published_at >= created_at),
  CONSTRAINT ck_models_retirement_dates CHECK (retired_at IS NULL OR (retired_at >= first_published_at AND retired_at >= created_at))
);
CREATE UNIQUE INDEX uq_models_name_ci ON model_catalog.models(lower(name COLLATE model_catalog.category_name_ci));
CREATE INDEX ix_models_owner_updated ON model_catalog.models(owner_id,updated_at DESC,id ASC);
CREATE INDEX ix_models_category_status ON model_catalog.models(category_id,status);

CREATE TABLE model_catalog.model_collaborators (
  id UUID PRIMARY KEY,
  model_id UUID NOT NULL REFERENCES model_catalog.models(id) ON DELETE CASCADE,
  name VARCHAR(150) NOT NULL,
  CONSTRAINT ck_model_collaborators_name CHECK (name COLLATE "C" = btrim(name, U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000') COLLATE "C" AND char_length(name)>0)
);
CREATE UNIQUE INDEX uq_model_collaborators_name_ci ON model_catalog.model_collaborators(model_id, lower(name COLLATE model_catalog.category_name_ci));

CREATE TABLE model_catalog.model_tags (
  id UUID PRIMARY KEY,
  model_id UUID NOT NULL REFERENCES model_catalog.models(id) ON DELETE CASCADE,
  name VARCHAR(100) NOT NULL,
  CONSTRAINT ck_model_tags_name CHECK (name COLLATE "C" = btrim(name, U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000') COLLATE "C" AND char_length(name)>0)
);
CREATE UNIQUE INDEX uq_model_tags_name_ci ON model_catalog.model_tags(model_id, lower(name COLLATE model_catalog.category_name_ci));
COMMIT;
-- UUID aplicación. Identidad exacta sin trim; issuer único estable. Alta: tres actores iguales.
-- Timestamps UTC, máximo reloj/valor bloqueado; primera publicación y retiro una vez.
-- Sin triggers/RLS; servicio valida transiciones, nombre histórico, <=50 elementos por colección.
-- No crear model_versions ni recommended_version_id (EDH-83); futura FK RESTRICT.
-- EDH-70: después de lock categoría, sentencia posterior en misma tx READ COMMITTED:
-- SELECT EXISTS (SELECT 1 FROM model_catalog.models WHERE category_id = :category_id AND status = 'PUBLICADO');
-- No habilitar inactivación sin consulta real. Certificar ICU y versión de collation; no pg_trgm.
-- No backfill por email, no downgrade destructivo ni stamp sin evidencia.
