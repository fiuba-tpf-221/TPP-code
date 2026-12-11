-- I09 A04 candidato; administrador autorizado tras migración, preflight I07/09.
-- Inventariar ownership, membresías transitivas/SET ROLE, ACL de tabla/columna/default,
-- funciones SECURITY DEFINER y sesiones. Detener ante divergencia no autorizada.
BEGIN;
DO $$ BEGIN IF current_database() <> 'appdb' THEN RAISE EXCEPTION 'Base incorrecta'; END IF; END $$;
REVOKE ALL ON TABLE model_catalog.models,model_catalog.model_collaborators,model_catalog.model_tags FROM PUBLIC,tpp_backend,tpp_outbox,tpp_reconciler,tpp_monitor,tpp_audit_writer,tpp_audit_reader,tpp_keycloak;
DO $$ DECLARE r record; BEGIN
 FOR r IN SELECT table_schema,table_name,column_name FROM information_schema.columns WHERE table_schema='model_catalog' AND table_name IN ('models','model_collaborators','model_tags') LOOP
 EXECUTE format('REVOKE SELECT (%I), INSERT (%I), UPDATE (%I), REFERENCES (%I) ON TABLE %I.%I FROM PUBLIC,tpp_backend,tpp_outbox,tpp_reconciler,tpp_monitor,tpp_audit_writer,tpp_audit_reader,tpp_keycloak',r.column_name,r.column_name,r.column_name,r.column_name,r.table_schema,r.table_name);
 END LOOP;
END $$;
GRANT USAGE ON SCHEMA model_catalog TO tpp_backend;
GRANT SELECT,INSERT,DELETE ON model_catalog.models,model_catalog.model_collaborators,model_catalog.model_tags TO tpp_backend;
GRANT UPDATE (name,short_description,detailed_description,documentation,category_id,status,first_published_at,retired_at,updated_at,updated_by) ON model_catalog.models TO tpp_backend;
COMMIT;
-- No modificar ACL I08 categorías ni I06/I07 Outbox. No grants globales, DDL/TRUNCATE runtime.
-- DELETE y transiciones restringidos por dominio, no por ACL de fila; credencial backend confiable.
-- Verificar permisos efectivos positivos/negativos por login real, incluyendo columnas,
-- herencia, propietarios, default ACL y roles no enumerados; no asumir script suficiente.
