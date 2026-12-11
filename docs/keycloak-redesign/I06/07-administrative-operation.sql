-- appdb; DDL objetivo no destructivo; aplicar mediante migración P08.
BEGIN;
CREATE SCHEMA IF NOT EXISTS administration;
CREATE TABLE administration.administrative_operation (
 operation_id uuid PRIMARY KEY, actor_issuer varchar NOT NULL, actor_id varchar NOT NULL,
 operation_type varchar NOT NULL CHECK(operation_type IN ('USER_CREATE','USER_UPDATE','USER_DEACTIVATE','USER_REACTIVATE','USER_TEMPORARY_PASSWORD','ROLE_CREATE','ROLE_UPDATE','ROLE_DELETE')), idempotency_key uuid NOT NULL CHECK(idempotency_key::text ~ '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$'),
 request_fingerprint varchar(64) NOT NULL CHECK(request_fingerprint ~ '^[0-9a-f]{64}$'),
 safe_request_data jsonb NOT NULL CHECK(jsonb_typeof(safe_request_data)='object'), target_id varchar, status varchar NOT NULL CHECK(status IN ('PENDING','IN_PROGRESS','COMPLETED','FAILED','PARTIAL','RECONCILIATION_REQUIRED')),
 before_state jsonb CHECK(before_state IS NULL OR jsonb_typeof(before_state)='object'), observed_state jsonb CHECK(observed_state IS NULL OR jsonb_typeof(observed_state)='object'), completed_steps jsonb NOT NULL DEFAULT '[]' CHECK(jsonb_typeof(completed_steps)='array'), result_data jsonb CHECK(result_data IS NULL OR jsonb_typeof(result_data)='object'),
 trace_id varchar(32) CHECK(trace_id ~ '^[0-9a-f]{32}$' AND trace_id <> repeat('0',32)),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(), completed_at timestamptz,
 claim_owner varchar, claim_until timestamptz, claim_version bigint NOT NULL DEFAULT 0 CHECK(claim_version>=0),
 emitted_transitions jsonb NOT NULL DEFAULT '{}' CHECK(jsonb_typeof(emitted_transitions)='object'),
 -- Candidato R06: barrera durable de recursos; no equivale a fencing Keycloak.
 protected_lock_keys bigint[] NOT NULL DEFAULT '{}'::bigint[] CHECK(array_position(protected_lock_keys,NULL::bigint) IS NULL),
 UNIQUE(actor_issuer,actor_id,idempotency_key), CHECK ((claim_owner IS NULL)=(claim_until IS NULL)),
 CHECK (length(actor_issuer)>0 AND length(actor_id)>0),
 CHECK (target_id IS NULL OR length(target_id)>0),
 CHECK (claim_owner IS NULL OR length(claim_owner)>0),
 CHECK (status NOT IN ('COMPLETED','FAILED') OR (claim_owner IS NULL AND cardinality(protected_lock_keys)=0)),
 CHECK (status <> 'PENDING' OR cardinality(protected_lock_keys)=0),
 CHECK (updated_at>=created_at),
 CHECK (completed_at IS NULL OR completed_at>=created_at),
 CHECK ((status IN ('COMPLETED','FAILED'))=(completed_at IS NOT NULL))
);
CREATE INDEX administrative_protected_resources ON administration.administrative_operation USING gin(protected_lock_keys) WHERE status IN ('IN_PROGRESS','PARTIAL','RECONCILIATION_REQUIRED');
CREATE INDEX administrative_pending ON administration.administrative_operation(status,claim_until,updated_at);
-- Fingerprint TPP-FP-v1 y locks TPP-LOCK-v1: ver 21-convenciones-integracion.md.
-- emitted_transitions: mapa transición lógica -> eventId, actualizado bajo lock de fila en la misma transacción que Outbox.
-- No purgar operaciones pendientes; retención final e idempotencia >=30 días.
COMMIT;
