-- I16 A05 / EDH-145. DDL DE REFERENCIA para instalación limpia PostgreSQL 15+.
-- NO ejecutar en producción ni como migration Alembic. Confirmar esquema físico,
-- inventario/roles/ACL/estado previo; no hay GRANT, CREATE DATABASE ni FK ajena.
-- schema metrics es nombre de referencia, no decisión de despliegue.
BEGIN;
CREATE SCHEMA metrics;
CREATE TABLE metrics.projection_generation (
 generation_id uuid PRIMARY KEY,
 state text NOT NULL CHECK (state IN ('BUILDING','CERTIFIED','RETIRED','INVALID')),
 created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
 certified_at timestamptz,
 CHECK (state <> 'CERTIFIED' OR certified_at IS NOT NULL)
);
CREATE TABLE metrics.projection_active (
 singleton boolean PRIMARY KEY DEFAULT true CHECK (singleton),
 generation_id uuid NOT NULL REFERENCES metrics.projection_generation(generation_id)
);
CREATE TABLE metrics.metric_execution (
 generation_id uuid NOT NULL REFERENCES metrics.projection_generation(generation_id),
 execution_id uuid NOT NULL,
 model_id uuid NOT NULL,
 model_version_id uuid NOT NULL,
 actor_issuer text COLLATE "C" NOT NULL CHECK (actor_issuer ~ '[^[:space:]]'),
 actor_sub text COLLATE "C" NOT NULL CHECK (actor_sub ~ '[^[:space:]]'),
 requested_at timestamptz NOT NULL,
 status text NOT NULL CHECK (status IN ('PENDIENTE','EN_EJECUCION','EXITOSA','FALLIDA','RECHAZADA')),
 last_sequence bigint NOT NULL CHECK (last_sequence BETWEEN 1 AND 9007199254740991),
 status_occurred_at timestamptz NOT NULL,
 updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
 PRIMARY KEY (generation_id,execution_id)
 -- No CHECK sequence-to-state universal for historical baseline; validator A06.
);
CREATE INDEX metric_execution_model_date ON metrics.metric_execution(generation_id,model_id,requested_at);
CREATE INDEX metric_execution_version_date ON metrics.metric_execution(generation_id,model_id,model_version_id,requested_at);
CREATE INDEX metric_execution_model_status_date ON metrics.metric_execution(generation_id,model_id,status,requested_at);
CREATE INDEX metric_execution_model_actor_date ON metrics.metric_execution(generation_id,model_id,actor_issuer,actor_sub,requested_at);
CREATE INDEX metric_execution_version_status ON metrics.metric_execution(generation_id,model_id,model_version_id,status);
CREATE TABLE metrics.metric_model_visibility (
 generation_id uuid NOT NULL REFERENCES metrics.projection_generation(generation_id),
 model_id uuid NOT NULL,
 model_status text NOT NULL CHECK (model_status IN ('BORRADOR','PUBLICADO','RETIRADO')),
 public_eligible boolean,
 last_sequence bigint CHECK (last_sequence > 0), -- unknown only in uncertified state
 observed_at timestamptz NOT NULL,
 PRIMARY KEY (generation_id,model_id)
);
CREATE TABLE metrics.metric_version_visibility (
 generation_id uuid NOT NULL REFERENCES metrics.projection_generation(generation_id),
 model_version_id uuid NOT NULL,
 model_id uuid NOT NULL,
 version_status text NOT NULL CHECK (version_status IN ('BORRADOR','PUBLICADA','RETIRADA')),
 public_eligible boolean,
 last_sequence bigint CHECK (last_sequence > 0),
 observed_at timestamptz NOT NULL,
 PRIMARY KEY (generation_id,model_version_id)
);
CREATE INDEX metric_version_model ON metrics.metric_version_visibility(generation_id,model_id,version_status);
-- Inbox is immutable verified event reference, not an authority for domain state.
-- Only validated, minimal, allowed payload; quarantine invalid bytes separately under approved security policy.
CREATE TABLE metrics.metric_received_event (
 event_id uuid PRIMARY KEY,
 source text NOT NULL CHECK (source IN ('INFERENCES','CATALOG')),
 schema_version text NOT NULL CHECK (length(schema_version)>0),
 event_type text NOT NULL,
 aggregate_type text NOT NULL CHECK (aggregate_type IN ('EXECUTION','MODEL','VERSION')),
 aggregate_id uuid NOT NULL,
 aggregate_sequence bigint NOT NULL CHECK (aggregate_sequence > 0),
 position bigint CHECK (position > 0), -- exact only if producer contract proves it
 position_token text COLLATE "C",
 hash_profile text NOT NULL CHECK (hash_profile='I16-H1'),
 content_sha256 text NOT NULL CHECK (content_sha256 ~ '^[0-9a-f]{64}$'),
 raw_sha256 text NOT NULL CHECK (raw_sha256 ~ '^[0-9a-f]{64}$'),
 safe_payload jsonb NOT NULL CHECK (jsonb_typeof(safe_payload)='object'),
 received_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE (source,aggregate_type,aggregate_id,aggregate_sequence),
 CHECK ((source='INFERENCES' AND aggregate_type='EXECUTION') OR (source='CATALOG' AND aggregate_type IN ('MODEL','VERSION')))
);
CREATE UNIQUE INDEX metric_event_position_unique ON metrics.metric_received_event(source,position) WHERE position IS NOT NULL;
CREATE TABLE metrics.metric_processed_event (
 generation_id uuid NOT NULL REFERENCES metrics.projection_generation(generation_id),
 event_id uuid NOT NULL REFERENCES metrics.metric_received_event(event_id),
 outcome text NOT NULL CHECK (outcome IN ('APPLIED','STALE','BUFFERED','BASELINE_COVERED','QUARANTINED')),
 processed_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
 PRIMARY KEY (generation_id,event_id)
);
CREATE TABLE metrics.metric_projection_checkpoint (
 generation_id uuid NOT NULL REFERENCES metrics.projection_generation(generation_id),
 source text NOT NULL CHECK (source IN ('INFERENCES','CATALOG')),
 initialization_complete boolean NOT NULL DEFAULT false,
 snapshot_id uuid,
 snapshot_watermark text COLLATE "C",
 source_confirmed_watermark text COLLATE "C",
 observed_position bigint CHECK (observed_position>=0),
 contiguous_position bigint CHECK (contiguous_position>=0),
 confirmed_position bigint CHECK (confirmed_position>=0),
 has_gap boolean NOT NULL DEFAULT true,
 health text NOT NULL DEFAULT 'INCOMPLETE' CHECK (health IN ('READY','INCOMPLETE','UNAVAILABLE')),
 last_processed_at timestamptz,
 last_reconciled_at timestamptz,
 last_verified_at timestamptz,
 health_reason text NOT NULL,
 PRIMARY KEY (generation_id,source),
 CHECK (contiguous_position IS NULL OR observed_position IS NULL OR contiguous_position<=observed_position),
 CHECK (health<>'READY' OR (initialization_complete AND NOT has_gap AND snapshot_watermark IS NOT NULL AND source_confirmed_watermark IS NOT NULL AND last_verified_at IS NOT NULL))
 -- READY also requires proof, incidents, coverage and consistency in application; CHECK insufficient.
);
CREATE TABLE metrics.metric_projection_incident (
 incident_id uuid PRIMARY KEY,
 generation_id uuid REFERENCES metrics.projection_generation(generation_id),
 source text NOT NULL CHECK (source IN ('INFERENCES','CATALOG')),
 aggregate_id uuid, model_id uuid, event_id uuid,
 position_from bigint CHECK (position_from>0), position_to bigint CHECK (position_to>0),
 incident_type text NOT NULL CHECK (incident_type IN ('GAP','CONTRADICTION','INVALID_SCHEMA','DLQ','SOURCE_DIVERGENCE','IDENTITY','RETENTION')),
 safe_reason text NOT NULL,
 detected_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
 resolved_at timestamptz,
 resolution_reference text,
 CHECK (position_from IS NULL OR position_to IS NULL OR position_from<=position_to),
 CHECK ((resolved_at IS NULL AND resolution_reference IS NULL) OR (resolved_at IS NOT NULL AND resolution_reference IS NOT NULL AND resolved_at>=detected_at))
);
CREATE INDEX metric_incident_open ON metrics.metric_projection_incident(source,generation_id,model_id) WHERE resolved_at IS NULL;
CREATE TABLE metrics.metric_snapshot_progress (
 generation_id uuid NOT NULL REFERENCES metrics.projection_generation(generation_id),
 source text NOT NULL CHECK (source IN ('INFERENCES','CATALOG')),
 snapshot_id uuid NOT NULL,
 watermark text COLLATE "C" NOT NULL,
 next_cursor text COLLATE "C",
 page_count bigint NOT NULL DEFAULT 0 CHECK (page_count>=0),
 item_count bigint NOT NULL DEFAULT 0 CHECK (item_count>=0),
 complete boolean NOT NULL DEFAULT false,
 PRIMARY KEY (generation_id,source),
 UNIQUE(generation_id,source,snapshot_id),
 CHECK (NOT complete OR next_cursor IS NULL)
);
CREATE TABLE metrics.metric_snapshot_page (
 generation_id uuid NOT NULL, source text NOT NULL, snapshot_id uuid NOT NULL,
 page_no bigint NOT NULL CHECK(page_no>0),
 request_cursor_sha256 text NOT NULL CHECK(request_cursor_sha256 ~ '^[0-9a-f]{64}$'),
 page_sha256 text NOT NULL CHECK(page_sha256 ~ '^[0-9a-f]{64}$'),
 item_count integer NOT NULL CHECK(item_count BETWEEN 0 AND 1000),
 PRIMARY KEY(generation_id,source,snapshot_id,page_no),
 UNIQUE(generation_id,source,snapshot_id,request_cursor_sha256),
 FOREIGN KEY(generation_id,source,snapshot_id) REFERENCES metrics.metric_snapshot_progress(generation_id,source,snapshot_id)
);
COMMIT;
-- No seed READY; no cross-domain FK; no trigger; no GRANT. Snapshot items uniqueness
-- enforced by generation projection PK plus explicit duplicate detection (no blind UPSERT).
-- Business checks, ACL, locking, migration/rollback and retention: A04/A06/A07/A10.
