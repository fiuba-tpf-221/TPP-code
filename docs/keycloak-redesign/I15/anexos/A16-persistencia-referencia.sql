-- A16 — EDH-113: DDL DE REFERENCIA I15-R3 para instalación limpia.
-- NO EJECUTAR COMO MIGRACIÓN. No aplica directamente a instalaciones legacy.
-- PostgreSQL real, esquema y grants sujetos I15-G02/G03/G07/G11; Alembic appdb I07.
-- Preserva modelo histórico EDH-112, V001/V002 y EDH-123; PR06/PR08/PR10.
-- Ejecutar sólo en entorno aislado tras adaptar revisión Alembic; no DROP/TRUNCATE, no triggers.
-- Las columnas legadas user_id, ml_artifact_reference/adapter_version se conservan durante
-- expand/migrate/restrict real; este objetivo limpio no autoriza eliminarlas.
-- No CREATE DATABASE ni DDL de integration.outbox_event (existente I06).
CREATE SCHEMA inference;
CREATE TABLE inference.inference_acceptance_intents (
    request_id uuid PRIMARY KEY,
    user_issuer text COLLATE "C" NOT NULL CHECK (length(user_issuer)>0),
    user_sub text COLLATE "C" NOT NULL CHECK (length(user_sub)>0),
    model_id uuid NOT NULL,
    model_version_id uuid NOT NULL,
    -- UUIDv4 para NUEVAS intenciones. Mantener varchar y versión para legacy.
    idempotency_key varchar(200) COLLATE "C" NOT NULL,
    fingerprint_version text NOT NULL,
    request_fingerprint char(64) NOT NULL CHECK (request_fingerprint ~ '^[0-9a-f]{64}$'),
    status varchar(20) NOT NULL CHECK (status IN ('PREPARED','CONFIRMED','MATERIALIZED','DENIED','REJECTED_LOCAL')),
    authorization_id uuid,
    decision_reason varchar(80),
    confirmed_at timestamptz,
    origin_execution_id uuid,
    input_artifact_key text NOT NULL,
    input_sha256 char(64) NOT NULL CHECK (input_sha256 ~ '^[0-9a-f]{64}$'),
    input_byte_size bigint NOT NULL CHECK (input_byte_size>=0),
    input_media_type text NOT NULL,
    input_filename text,
    input_contract_snapshot jsonb,
    output_contract_snapshot jsonb,
    execution_manifest jsonb,
    validator_version text,
    parser_version text,
    input_adapter_version text,
    output_adapter_version text,
    runtime_version text,
    -- Claim de reconciliación, nunca fuente de confirmación de Catálogo.
    claim_owner text,
    claim_until timestamptz,
    claim_version bigint NOT NULL DEFAULT 0 CHECK (claim_version>=0),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE (user_issuer,user_sub,idempotency_key),
    CHECK ((claim_owner IS NULL)=(claim_until IS NULL)),
    CHECK (status NOT IN ('CONFIRMED','MATERIALIZED') OR
      (authorization_id IS NOT NULL AND confirmed_at IS NOT NULL AND
       input_contract_snapshot IS NOT NULL AND output_contract_snapshot IS NOT NULL AND execution_manifest IS NOT NULL)),
    CHECK (status <> 'REJECTED_LOCAL' OR (authorization_id IS NULL AND confirmed_at IS NULL)),
    CHECK (status <> 'DENIED' OR confirmed_at IS NULL),
    CHECK (updated_at >= created_at),
    CHECK (input_contract_snapshot IS NULL OR jsonb_typeof(input_contract_snapshot)='object'),
    CHECK (output_contract_snapshot IS NULL OR jsonb_typeof(output_contract_snapshot)='object'),
    CHECK (execution_manifest IS NULL OR jsonb_typeof(execution_manifest)='object')
);
CREATE TABLE inference.inference_executions (
    id uuid PRIMARY KEY,
    request_id uuid NOT NULL UNIQUE REFERENCES inference.inference_acceptance_intents(request_id) ON DELETE RESTRICT,
    user_issuer text COLLATE "C" NOT NULL CHECK (length(user_issuer)>0),
    user_sub text COLLATE "C" NOT NULL CHECK (length(user_sub)>0),
    model_id uuid NOT NULL,
    model_version_id uuid NOT NULL,
    origin_execution_id uuid REFERENCES inference.inference_executions(id) ON DELETE RESTRICT,
    status varchar(20) NOT NULL CHECK (status IN ('PENDIENTE','EN_EJECUCION','EXITOSA','FALLIDA','RECHAZADA')),
    requested_at timestamptz NOT NULL,
    status_occurred_at timestamptz NOT NULL,
    started_at timestamptz,
    finished_at timestamptz,
    claimed_at timestamptz,
    runtime_started_at timestamptz,
    processing_attempt_id uuid,
    worker_principal text,
    worker_instance_id text,
    lease_expires_at timestamptz,
    runtime_deadline_at timestamptz,
    fencing_version bigint NOT NULL DEFAULT 0 CHECK (fencing_version>=0 AND fencing_version<=9007199254740991),
    timeout_seconds integer CHECK (timeout_seconds>0),
    quarantined_at timestamptz,
    -- Staging reservado por attempt; no permiso de escritura a clave final.
    output_staging_artifact_id uuid,
    output_staging_key text,
    input_contract_snapshot jsonb,
    output_contract_snapshot jsonb,
    execution_manifest jsonb,
    validator_version text,
    parser_version text,
    input_adapter_version text,
    output_adapter_version text,
    runtime_version text,
    error_summary text,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CHECK (origin_execution_id IS NULL OR origin_execution_id<>id),
    CHECK (status_occurred_at>=requested_at),
    CHECK (finished_at IS NULL OR finished_at>=requested_at),
    CHECK (started_at IS NULL OR started_at>=requested_at),
    CHECK (finished_at IS NULL OR started_at IS NULL OR finished_at>=started_at),
    CHECK (status NOT IN ('EXITOSA','FALLIDA','RECHAZADA') OR finished_at IS NOT NULL),
    CHECK (status <> 'PENDIENTE' OR (started_at IS NULL AND finished_at IS NULL AND processing_attempt_id IS NULL AND fencing_version=0)),
    CHECK (status <> 'RECHAZADA' OR (started_at IS NULL AND processing_attempt_id IS NULL AND fencing_version=0)),
    CHECK (status <> 'EN_EJECUCION' OR (processing_attempt_id IS NOT NULL AND claimed_at IS NOT NULL AND started_at IS NOT NULL AND lease_expires_at IS NOT NULL AND runtime_deadline_at IS NOT NULL AND fencing_version>0 AND worker_principal IS NOT NULL AND worker_instance_id IS NOT NULL)),
    CHECK (status <> 'EN_EJECUCION' OR finished_at IS NULL),
    CHECK (status NOT IN ('EXITOSA','FALLIDA') OR (started_at IS NOT NULL AND processing_attempt_id IS NOT NULL AND fencing_version>0)),
    CHECK (status = 'RECHAZADA' OR (input_contract_snapshot IS NOT NULL AND output_contract_snapshot IS NOT NULL AND execution_manifest IS NOT NULL)),
    CHECK ((output_staging_artifact_id IS NULL)=(output_staging_key IS NULL)),
    CHECK (input_contract_snapshot IS NULL OR jsonb_typeof(input_contract_snapshot)='object'),
    CHECK (output_contract_snapshot IS NULL OR jsonb_typeof(output_contract_snapshot)='object'),
    CHECK (execution_manifest IS NULL OR jsonb_typeof(execution_manifest)='object')
);
ALTER TABLE inference.inference_acceptance_intents ADD CONSTRAINT fk_inference_intent_origin
    FOREIGN KEY (origin_execution_id) REFERENCES inference.inference_executions(id) ON DELETE RESTRICT;
CREATE TABLE inference.inference_artifacts (
    id uuid PRIMARY KEY,
    execution_id uuid NOT NULL REFERENCES inference.inference_executions(id) ON DELETE RESTRICT,
    kind varchar(24) NOT NULL CHECK (kind IN ('INPUT','OUTPUT','OUTPUT_PARTIAL')),
    storage_key text NOT NULL UNIQUE,
    mime_type text NOT NULL,
    filename text,
    byte_size bigint NOT NULL CHECK (byte_size>=0),
    sha256 char(64) NOT NULL CHECK (sha256 ~ '^[0-9a-f]{64}$'),
    stored_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE(execution_id,kind,storage_key)
);
CREATE UNIQUE INDEX ix_inference_single_input ON inference.inference_artifacts(execution_id) WHERE kind='INPUT';
CREATE UNIQUE INDEX ix_inference_single_output ON inference.inference_artifacts(execution_id) WHERE kind='OUTPUT';
CREATE TABLE inference.inference_errors (
    id uuid PRIMARY KEY,
    execution_id uuid NOT NULL REFERENCES inference.inference_executions(id) ON DELETE RESTRICT,
    error_code varchar(80) NOT NULL,
    public_message text NOT NULL,
    field_path text,
    detail_private text,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE inference.inference_outbox (
    id uuid PRIMARY KEY,
    aggregate_id uuid NOT NULL REFERENCES inference.inference_executions(id) ON DELETE RESTRICT,
    event_type varchar(100) NOT NULL CHECK (event_type IN ('EXECUTION_REQUESTED','ExecutionCreated','ExecutionStatusChanged')),
    schema_version integer NOT NULL CHECK(schema_version>0),
    payload jsonb NOT NULL CHECK (jsonb_typeof(payload)='object'),
    aggregate_sequence bigint,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    published_at timestamptz,
    attempts integer NOT NULL DEFAULT 0 CHECK (attempts>=0),
    next_attempt_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_error varchar(200),
    claim_owner text,
    claim_until timestamptz,
    claim_version bigint NOT NULL DEFAULT 0 CHECK (claim_version>=0),
    CHECK ((claim_owner IS NULL)=(claim_until IS NULL)),
    CHECK (published_at IS NULL OR (claim_owner IS NULL AND published_at>=created_at)),
    CHECK ((event_type='EXECUTION_REQUESTED' AND aggregate_sequence IS NULL AND schema_version=1) OR
           (event_type IN ('ExecutionCreated','ExecutionStatusChanged') AND aggregate_sequence IS NOT NULL AND aggregate_sequence>=1 AND schema_version=2)),
    CHECK (payload ?& ARRAY['eventId','eventType','schemaVersion']),
    CHECK ((payload->>'eventId')::uuid IS NOT NULL AND (payload->>'eventId')::uuid=id),
    CHECK (payload->>'eventType' IS NOT NULL AND payload->>'eventType'=event_type),
    CHECK ((payload->>'schemaVersion')::integer IS NOT NULL AND (payload->>'schemaVersion')::integer=schema_version)
);
CREATE UNIQUE INDEX ix_inference_single_command ON inference.inference_outbox(aggregate_id) WHERE event_type='EXECUTION_REQUESTED';
CREATE UNIQUE INDEX ix_inference_metric_aggregate_sequence ON inference.inference_outbox(aggregate_id,aggregate_sequence) WHERE event_type IN ('ExecutionCreated','ExecutionStatusChanged');
CREATE INDEX idx_ie_user_date ON inference.inference_executions(user_issuer,user_sub,requested_at DESC,id DESC);
CREATE INDEX idx_ie_user_status_date ON inference.inference_executions(user_issuer,user_sub,status,requested_at DESC,id DESC);
CREATE INDEX idx_ie_model_version_date ON inference.inference_executions(model_id,model_version_id,requested_at DESC);
-- Candidato rating: validar tamaño de índice y EXPLAIN en G03/G11 antes de instalar.
CREATE INDEX idx_ie_rating_eligibility ON inference.inference_executions(user_issuer,user_sub,model_id,status) WHERE status IN ('EXITOSA','FALLIDA','RECHAZADA');
CREATE INDEX idx_ie_status_lease ON inference.inference_executions(status,lease_expires_at) WHERE status='EN_EJECUCION';
CREATE INDEX idx_ia_execution ON inference.inference_artifacts(execution_id,kind);
CREATE INDEX idx_ier_execution ON inference.inference_errors(execution_id);
CREATE INDEX idx_io_unpublished ON inference.inference_outbox(next_attempt_at,created_at,id) WHERE published_at IS NULL;
CREATE INDEX idx_intent_status ON inference.inference_acceptance_intents(status,created_at);

-- V001/V002 históricos adaptados a cadena app y ownership; no IDENTITY ni triggers.
CREATE TABLE inference.inference_metrics_commit_cursor (
    singleton boolean PRIMARY KEY DEFAULT true CHECK (singleton),
    next_position bigint NOT NULL CHECK (next_position>=0)
);
INSERT INTO inference.inference_metrics_commit_cursor(singleton,next_position) VALUES (true,0);
CREATE TABLE inference.inference_metrics_sequence (
    execution_id uuid PRIMARY KEY REFERENCES inference.inference_executions(id) ON DELETE RESTRICT,
    last_sequence bigint NOT NULL CHECK (last_sequence>=1)
);
CREATE TABLE inference.inference_metrics_change_position (
    position bigint PRIMARY KEY CHECK (position>0),
    event_id uuid NOT NULL UNIQUE REFERENCES inference.inference_outbox(id) ON DELETE RESTRICT,
    execution_id uuid NOT NULL REFERENCES inference.inference_executions(id) ON DELETE RESTRICT,
    aggregate_sequence bigint NOT NULL CHECK (aggregate_sequence>=1),
    state_snapshot jsonb NOT NULL CHECK(jsonb_typeof(state_snapshot)='object'),
    occurred_at timestamptz NOT NULL,
    UNIQUE(execution_id,aggregate_sequence)
);
CREATE TABLE inference.inference_metrics_export_snapshot (
    snapshot_id uuid PRIMARY KEY,
    cutoff_position bigint NOT NULL CHECK(cutoff_position>=0),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    status text NOT NULL CHECK(status IN ('BUILDING','READY','EXPIRED')),
    CHECK(expires_at>created_at)
);
CREATE TABLE inference.inference_metrics_export_snapshot_item (
    snapshot_id uuid NOT NULL REFERENCES inference.inference_metrics_export_snapshot(snapshot_id) ON DELETE CASCADE,
    ordinal bigint NOT NULL CHECK(ordinal>=1),
    execution_id uuid NOT NULL,
    payload jsonb NOT NULL CHECK(jsonb_typeof(payload)='object'),
    PRIMARY KEY(snapshot_id,ordinal),
    UNIQUE(snapshot_id,execution_id)
);
CREATE INDEX ix_inference_snapshot_cleanup ON inference.inference_metrics_export_snapshot(expires_at,snapshot_id) WHERE status IN ('READY','EXPIRED');
-- position PK ya provee índice B-tree para > watermark; evitar índice redundante V002 si EXPLAIN confirma.
CREATE INDEX ix_inference_execution_changes ON inference.inference_metrics_change_position(execution_id,aggregate_sequence DESC);

-- TRANSACCIONES DE APLICACIÓN, NO CHECKS ENTRE TABLAS:
-- 1. Lock cursor primero en toda creación/transición efectiva (A12). Luego intención/agregado.
-- 2. Actor/IDs/snapshots/origen de ejecución deben coincidir con intención; ownership origen mismo actor.
-- 3. REJECTED_LOCAL <=> RECHAZADA; resto MATERIALIZED con CONFIRMED durable del dueño.
-- 4. PENDIENTE + comando + métricas + auditoría canónica atómicos, único request_id.
-- 5. Claim único; CAS con status/attempt/fence/worker y clock_timestamp; lease/complete tardíos sin transición.
-- 6. Output final verificado y estado EXITOSA atómicos; OUTPUT_PARTIAL nunca descarga exitosa.
-- 7. Transición terminal no se modifica; recuperación supervisor tras fencing/exclusión demostrada.
-- 8. Evento, secuencia, posición, estado y cursor se validan cruzadamente y escriben en mismo commit.
-- 9. No UPDATE envelope inmutable, no DELETE automático de histórico, no grants globales.
-- 10. Snapshot sólo READY con cobertura certificada; DELETE CASCADE de items sólo al expirar y bajo retención autorizada.
