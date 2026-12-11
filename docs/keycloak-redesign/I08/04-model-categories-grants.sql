-- I08 A04 | EDH-74 | ACL objetivo. NO ejecutar sin preflight I07/09.
-- Identidad autorizada, después de migración. Inventariar membresías transitivas,
-- SET ROLE, ACL efectivas/columnas/defaults, propietarios, funciones y sesiones.
-- Este script sólo cubre grants directos del objeto y roles listados, no remedia herencia.
BEGIN;
DO $$ BEGIN IF current_database() <> 'appdb' THEN RAISE EXCEPTION 'Base incorrecta'; END IF; END $$;
REVOKE ALL ON SCHEMA model_catalog FROM PUBLIC,tpp_backend,tpp_outbox,tpp_reconciler,tpp_monitor;
REVOKE ALL ON TABLE model_catalog.model_categories FROM PUBLIC,tpp_backend,tpp_outbox,tpp_reconciler,tpp_monitor;
DO $$ DECLARE r record; BEGIN
 FOR r IN SELECT column_name FROM information_schema.columns WHERE table_schema='model_catalog' AND table_name='model_categories' LOOP
  EXECUTE format('REVOKE SELECT (%I), INSERT (%I), UPDATE (%I), REFERENCES (%I) ON TABLE model_catalog.model_categories FROM PUBLIC,tpp_backend,tpp_outbox,tpp_reconciler,tpp_monitor',r.column_name,r.column_name,r.column_name,r.column_name);
 END LOOP;
END $$;
GRANT USAGE ON SCHEMA model_catalog TO tpp_backend;
GRANT SELECT, INSERT ON TABLE model_catalog.model_categories TO tpp_backend;
GRANT UPDATE (name,description,is_active,updated_at,updated_by) ON TABLE model_catalog.model_categories TO tpp_backend;
COMMIT;
-- tpp_migrator propietario: mantenimiento autorizado, no runtime.
-- Verificar también tpp_keycloak,tpp_audit_writer,tpp_audit_reader y demás identidades:
-- sin acceso efectivo a categorías, incluidos grants indirectos y CONNECT no autorizado.
-- tpp_backend sin DELETE, TRUNCATE, DDL, UPDATE de id/created_at/created_by.
-- No alterar grants I07 de integration.outbox_event ni conceder privilegios globales ML.
