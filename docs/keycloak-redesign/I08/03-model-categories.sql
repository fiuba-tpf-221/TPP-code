-- I08 A03 | EDH-74 | DDL objetivo, NO ejecutar sobre instalación existente.
-- Preflight I07/09, respaldo restaurado, cadena Alembic app y exclusión global.
-- Ejecutar como tpp_migrator en appdb; detener si objeto existe o ICU no está disponible.
-- ICU und determinista es candidato sujeto a certificación (R03-D04).
BEGIN;
DO $$ BEGIN
 IF current_database() <> 'appdb' OR current_user <> 'tpp_migrator' THEN
  RAISE EXCEPTION 'Base o identidad incorrecta';
 END IF;
 IF current_setting('server_encoding') <> 'UTF8' THEN RAISE EXCEPTION 'Se requiere UTF8'; END IF;
END $$;
CREATE SCHEMA model_catalog AUTHORIZATION tpp_migrator;
CREATE COLLATION model_catalog.category_name_ci (provider = icu, locale = 'und', deterministic = true);
-- White_Space Unicode explícito (25 code points), sin NFC/NFD ni colapso interior.
CREATE TABLE model_catalog.model_categories (
 id UUID PRIMARY KEY,
 name VARCHAR(150) NOT NULL,
 description TEXT NOT NULL,
 is_active BOOLEAN NOT NULL DEFAULT TRUE,
 created_at TIMESTAMPTZ NOT NULL,
 updated_at TIMESTAMPTZ NOT NULL,
 created_by TEXT COLLATE "C" NOT NULL,
 updated_by TEXT COLLATE "C" NOT NULL,
 CONSTRAINT ck_model_categories_name_not_blank CHECK (length(name)>0 AND name COLLATE "C" = btrim(name, U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000') COLLATE "C"),
 CONSTRAINT ck_model_categories_description_not_blank CHECK (length(description)>0 AND description COLLATE "C" = btrim(description, U&'\0009\000A\000B\000C\000D\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000') COLLATE "C"),
 CONSTRAINT ck_model_categories_timestamps CHECK (updated_at >= created_at),
 CONSTRAINT ck_model_categories_created_by CHECK (length(created_by)>0),
 CONSTRAINT ck_model_categories_updated_by CHECK (length(updated_by)>0)
);
CREATE UNIQUE INDEX uq_model_categories_name_ci ON model_catalog.model_categories (lower(name COLLATE model_catalog.category_name_ci));
CREATE INDEX ix_model_categories_active_name ON model_catalog.model_categories (is_active, lower(name COLLATE model_catalog.category_name_ci));
COMMIT;
-- UUID generado en aplicación; alta timestamps y actor iguales; updated_at no retrocede,
-- usar máximo del reloj y valor bloqueado. Sin triggers. Inmutabilidad por ACL A04.
-- Identidad lógica issuer+sub; issuer único estable por ambiente, sub exacto (sin trim).
-- EDH-76/I09 es propietario de models.category_id NOT NULL y FK ON DELETE RESTRICT.
-- Consultas: usar misma expresión lower y collation; LIKE literal con escape explícito.
-- Certificar versiones ICU, collation actual/registrada, Unicode y comportamiento tras upgrades.
-- Si existe schema/tabla, no aplicar ciegamente: conciliación y revisión Alembic autorizada.
