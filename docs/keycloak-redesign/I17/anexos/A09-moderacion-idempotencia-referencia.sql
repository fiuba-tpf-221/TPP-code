-- I17 / EDH-152. REFERENCIA NO EJECUTABLE SIN CONCILIACIÓN DE MIGRACIONES.
-- Verificar nombres físicos y UNIQUE(model_id,id) de model_versions; evolucionar tabla existente si compatible.
CREATE TABLE model_catalog.moderation_idempotency (
 id uuid PRIMARY KEY,
 operation_id uuid NOT NULL UNIQUE,
 actor_issuer text NOT NULL CHECK (length(actor_issuer)>0),
 actor_sub text NOT NULL CHECK (length(actor_sub)>0),
 operation text NOT NULL CHECK (operation IN ('RETIRE_MODEL','RETIRE_VERSION')),
 model_id uuid NOT NULL REFERENCES model_catalog.models(id) ON DELETE RESTRICT,
 version_id uuid,
 idempotency_key uuid NOT NULL CHECK (idempotency_key::text ~ '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$'),
 fingerprint bytea NOT NULL CHECK (octet_length(fingerprint)=32),
 state text NOT NULL CHECK (state IN ('RESERVED','CONFIRMED')),
 http_status integer,
 response_body jsonb,
 created_at timestamptz NOT NULL,
 confirmed_at timestamptz,
 expires_at timestamptz,
 UNIQUE(actor_issuer,actor_sub,operation,model_id,idempotency_key),
 FOREIGN KEY(model_id,version_id) REFERENCES model_catalog.model_versions(model_id,id) ON DELETE RESTRICT,
 CHECK ((operation='RETIRE_MODEL' AND version_id IS NULL) OR (operation='RETIRE_VERSION' AND version_id IS NOT NULL)),
 CHECK ((state='RESERVED' AND http_status IS NULL AND response_body IS NULL AND confirmed_at IS NULL AND expires_at IS NULL) OR
 (state='CONFIRMED' AND http_status IS NOT NULL AND http_status=200 AND response_body IS NOT NULL AND jsonb_typeof(response_body)='object' AND confirmed_at IS NOT NULL AND expires_at IS NOT NULL AND confirmed_at>=created_at AND expires_at>confirmed_at))
);
CREATE INDEX moderation_idempotency_expiry_idx ON model_catalog.moderation_idempotency(expires_at) WHERE state='CONFIRMED';
-- RESERVED existe sólo dentro de la transacción de transición; no confirmar una reserva sola.
-- TTL por defecto 30 días configurable; purgar únicamente CONFIRMED vencidos.
-- Fingerprint SHA-256 de serialización inequívoca versionada (operación, UUIDs canónicos y reason trim exacto).
-- No almacenar JWT, encabezados ni trazas de replay; outbox común en el mismo commit.
-- READ COMMITTED; locks D29; rollback confirmado antes de reintentos; no I/O externo bajo locks.
