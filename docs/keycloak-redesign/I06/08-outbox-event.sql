-- appdb; DDL objetivo no destructivo.
BEGIN;
CREATE SCHEMA IF NOT EXISTS integration;
CREATE TABLE integration.outbox_event (
 id_evento uuid PRIMARY KEY, tipo_evento varchar(100) NOT NULL, schema_version integer NOT NULL CHECK(schema_version>0),
 producer varchar NOT NULL, payload jsonb NOT NULL CHECK(jsonb_typeof(payload)='object'), operation_id uuid,
 trace_id varchar(32) CHECK(trace_id ~ '^[0-9a-f]{32}$' AND trace_id <> repeat('0',32)),
 fecha_evento timestamptz NOT NULL, fecha_creacion timestamptz NOT NULL DEFAULT now(), fecha_publicacion timestamptz,
 intentos_publicacion integer NOT NULL DEFAULT 0 CHECK(intentos_publicacion>=0), next_attempt_at timestamptz NOT NULL DEFAULT now(), ultimo_error varchar(200),
 claim_owner varchar, claim_until timestamptz, claim_version bigint NOT NULL DEFAULT 0 CHECK(claim_version>=0),
 CHECK (payload ?& ARRAY['eventId','eventType','schemaVersion','producer','operationId','traceId','occurredAt','payload']),
 CHECK (jsonb_typeof(payload->'eventId')='string' AND jsonb_typeof(payload->'eventType')='string' AND jsonb_typeof(payload->'schemaVersion')='number' AND jsonb_typeof(payload->'producer')='string' AND jsonb_typeof(payload->'occurredAt')='string' AND jsonb_typeof(payload->'payload')='object'),
 CHECK (jsonb_typeof(payload->'operationId') IN ('string','null') AND jsonb_typeof(payload->'traceId') IN ('string','null')),
 CHECK ((payload->>'eventId') IS NOT NULL AND (payload->>'eventId')::uuid=id_evento),
 CHECK ((payload->>'eventType') IS NOT NULL AND payload->>'eventType'=tipo_evento),
 CHECK ((payload->>'schemaVersion') IS NOT NULL AND (payload->>'schemaVersion')::integer=schema_version),
 CHECK ((payload->>'producer') IS NOT NULL AND payload->>'producer'=producer),
 CHECK ((payload->>'operationId')::uuid IS NOT DISTINCT FROM operation_id),
 CHECK (payload->>'traceId' IS NOT DISTINCT FROM trace_id),
 CHECK ((payload->>'occurredAt') IS NOT NULL AND (payload->>'occurredAt')::timestamptz=fecha_evento),
 CHECK (fecha_publicacion IS NULL OR fecha_publicacion>=fecha_creacion),
 CHECK ((claim_owner IS NULL)=(claim_until IS NULL)),
 CHECK (claim_owner IS NULL OR length(claim_owner)>0),
 CHECK (fecha_publicacion IS NULL OR claim_owner IS NULL)
);
CREATE INDEX outbox_pending ON integration.outbox_event(next_attempt_at,fecha_creacion) WHERE fecha_publicacion IS NULL;
CREATE INDEX outbox_published ON integration.outbox_event(fecha_publicacion) WHERE fecha_publicacion IS NOT NULL;
-- Permisos por columna y propietario migrator en I07: publisher no modifica columnas del envelope.
-- payload contiene envelope completo; validar 03 y variante antes de INSERT.
COMMIT;
