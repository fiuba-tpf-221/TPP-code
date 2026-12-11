-- Ejecutar exclusivamente en auditdb después de migraciones.
BEGIN;
DO $$ BEGIN IF current_database() <> 'auditdb' THEN RAISE EXCEPTION 'Base incorrecta'; END IF; END $$;
REVOKE CONNECT,TEMP,CREATE ON DATABASE auditdb FROM PUBLIC;
GRANT CONNECT ON DATABASE auditdb TO tpp_migrator,tpp_audit_writer,tpp_audit_reader,tpp_monitor;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON SCHEMA audit FROM PUBLIC;
REVOKE ALL ON audit.auditoria_evento FROM PUBLIC,tpp_audit_writer,tpp_audit_reader,tpp_monitor;
-- Gate: ejecutar sólo tras inventario y remediación autorizada de ACL, ownership,
-- membresías, default ACL, funciones, sesiones y CONNECT a otras bases.
-- El siguiente bloque revoca grants directos por columna para identidades listadas.
DO $$ DECLARE r record; BEGIN
 FOR r IN SELECT table_schema,table_name,column_name FROM information_schema.columns
 WHERE (table_schema,table_name) IN (('audit','auditoria_evento')) LOOP
 EXECUTE format('REVOKE SELECT (%I), INSERT (%I), UPDATE (%I), REFERENCES (%I) ON TABLE %I.%I FROM PUBLIC,tpp_audit_writer,tpp_audit_reader,tpp_monitor',r.column_name,r.column_name,r.column_name,r.column_name,r.table_schema,r.table_name);
 END LOOP;
END $$;
GRANT USAGE ON SCHEMA audit TO tpp_audit_writer,tpp_audit_reader;
GRANT INSERT ON audit.auditoria_evento TO tpp_audit_writer;
GRANT SELECT (id_evento,content_hash) ON audit.auditoria_evento TO tpp_audit_writer;
GRANT SELECT ON audit.auditoria_evento TO tpp_audit_reader;
COMMIT;
-- Probar UPDATE/DELETE/TRUNCATE denegados, verificar membresías y privilegios heredados. No otorgar pg_read_all_data.
