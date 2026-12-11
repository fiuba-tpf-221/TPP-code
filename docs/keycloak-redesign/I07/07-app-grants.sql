-- Candidato. Ejecutar como administrador autorizado después de migraciones. Revisar ACL existentes y membresías antes de habilitar runtime.
BEGIN;
DO $$ BEGIN IF current_database() <> 'appdb' THEN RAISE EXCEPTION 'Base incorrecta'; END IF; END $$;
REVOKE CONNECT,TEMP,CREATE ON DATABASE appdb FROM PUBLIC;
REVOKE CONNECT,TEMP,CREATE ON DATABASE keycloakdb FROM PUBLIC;
GRANT CONNECT ON DATABASE appdb TO tpp_migrator,tpp_backend,tpp_outbox,tpp_reconciler,tpp_monitor;
GRANT CONNECT ON DATABASE keycloakdb TO tpp_keycloak,tpp_monitor;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON SCHEMA administration,integration FROM PUBLIC;
REVOKE ALL ON administration.administrative_operation,integration.outbox_event FROM PUBLIC,tpp_backend,tpp_outbox,tpp_reconciler,tpp_monitor;
-- Gate: ejecutar sólo tras inventario y remediación autorizada de ACL, ownership,
-- membresías, default ACL, funciones, sesiones y CONNECT a otras bases.
-- El siguiente bloque revoca grants directos por columna para identidades listadas.
DO $$ DECLARE r record; BEGIN
 FOR r IN SELECT table_schema,table_name,column_name FROM information_schema.columns
 WHERE (table_schema,table_name) IN (('administration','administrative_operation'),('integration','outbox_event')) LOOP
 EXECUTE format('REVOKE SELECT (%I), INSERT (%I), UPDATE (%I), REFERENCES (%I) ON TABLE %I.%I FROM PUBLIC,tpp_backend,tpp_reconciler,tpp_outbox,tpp_monitor',r.column_name,r.column_name,r.column_name,r.column_name,r.table_schema,r.table_name);
 END LOOP;
END $$;
GRANT USAGE ON SCHEMA administration TO tpp_backend,tpp_reconciler;
GRANT USAGE ON SCHEMA integration TO tpp_backend,tpp_reconciler,tpp_outbox;
GRANT SELECT,INSERT ON administration.administrative_operation TO tpp_backend;
GRANT UPDATE (target_id,status,before_state,observed_state,completed_steps,result_data,updated_at,completed_at,claim_owner,claim_until,claim_version,emitted_transitions,protected_lock_keys) ON administration.administrative_operation TO tpp_backend,tpp_reconciler;
GRANT SELECT ON administration.administrative_operation TO tpp_reconciler;
GRANT SELECT,INSERT ON integration.outbox_event TO tpp_backend,tpp_reconciler;
GRANT SELECT ON integration.outbox_event TO tpp_outbox;
GRANT UPDATE (fecha_publicacion,intentos_publicacion,next_attempt_at,ultimo_error,claim_owner,claim_until,claim_version) ON integration.outbox_event TO tpp_outbox;
-- Sin DELETE runtime. Purga por procedimiento técnico restringido: fecha_publicacion < now()-interval '24 hours'. Pendiente implementación.
-- No grants ML genéricos; conciliar en P09. Verificar acceso heredado, ACL de columnas y ownership.
COMMIT;
