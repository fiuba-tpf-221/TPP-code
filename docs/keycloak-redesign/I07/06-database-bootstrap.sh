#!/usr/bin/env bash
# Candidato: ejecutar desde entorno técnico aislado con PGPASSFILE protegido.
set -euo pipefail
: "${PGHOST:?}" "${PGUSER:?}" "${PGPASSFILE:?}"
export PGDATABASE=postgres
[[ ${TPP_BOOTSTRAP_CONFIRM:-} == YES ]] || { echo 'Requiere preflight, respaldo y TPP_BOOTSTRAP_CONFIRM=YES' >&2; exit 2; }
# No altera contraseñas, propietarios existentes ni tablas. Provisionar roles LOGIN y credenciales por canal técnico seguro antes de ejecutar.
# Requiere ventana exclusiva y preflight ACL/dependencias/sesiones documentado.
[[ ${TPP_PREFLIGHT_APPROVED:-} == YES ]] || exit 2
psql -X -v ON_ERROR_STOP=1 <<'SQL'
SELECT pg_advisory_lock(7240701::bigint);
DO $$
DECLARE r text;
BEGIN
 FOREACH r IN ARRAY ARRAY['tpp_db_admin','tpp_keycloak','tpp_migrator','tpp_backend','tpp_outbox','tpp_reconciler','tpp_audit_writer','tpp_audit_reader','tpp_monitor'] LOOP
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname=r AND rolcanlogin) THEN RAISE EXCEPTION 'Falta provisionar rol LOGIN %',r; END IF;
 IF r <> 'tpp_db_admin' AND EXISTS(SELECT 1 FROM pg_roles WHERE rolname=r AND (rolsuper OR rolcreaterole OR rolcreatedb OR rolreplication OR rolbypassrls)) THEN RAISE EXCEPTION 'Rol runtime excesivo: %',r; END IF;
 END LOOP;
END $$;

DO $$
BEGIN
 IF EXISTS(SELECT 1 FROM pg_database WHERE datname IN ('appdb','auditdb','keycloakdb') AND pg_get_userbyid(datdba) <> CASE WHEN datname='keycloakdb' THEN 'tpp_keycloak' ELSE 'tpp_migrator' END) THEN RAISE EXCEPTION 'Propietario incompatible; revisar explícitamente sin ALTER OWNER automático'; END IF;
END $$;
SELECT format('CREATE DATABASE %I OWNER %I',d,o) FROM (VALUES ('appdb','tpp_migrator'),('auditdb','tpp_migrator'),('keycloakdb','tpp_keycloak')) AS v(d,o) WHERE NOT EXISTS(SELECT 1 FROM pg_database WHERE datname=d) \gexec
SELECT pg_advisory_unlock(7240701::bigint);
SQL
psql -X -v ON_ERROR_STOP=1 -d appdb -c 'CREATE EXTENSION IF NOT EXISTS postgis'
echo 'Bootstrap completado; faltan migraciones, grants y pruebas de acceso.'
