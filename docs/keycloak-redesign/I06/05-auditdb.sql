-- Ejecutar únicamente en auditdb; DDL objetivo, no migración.
BEGIN;
CREATE SCHEMA IF NOT EXISTS audit;
CREATE TABLE audit.auditoria_evento (
 id_evento uuid PRIMARY KEY, tipo_evento varchar(100) NOT NULL, schema_version integer NOT NULL CHECK(schema_version>0),
 fecha_evento timestamptz NOT NULL, fecha_registro timestamptz NOT NULL DEFAULT now(),
 actor_tipo varchar(30) NOT NULL CHECK(actor_tipo IN ('USER','SYSTEM','UNIDENTIFIED')), actor_id varchar, actor_display varchar, actor_display_origin varchar NOT NULL,
 usuario_afectado_id varchar, usuario_afectado_display varchar, usuario_afectado_display_origin varchar, entidad_tipo varchar NOT NULL, entidad_id varchar, entidad_display varchar, entidad_display_origin varchar NOT NULL,
 accion varchar NOT NULL, resultado varchar NOT NULL CHECK(resultado IN ('SUCCESS','FAILURE','PARTIAL','UNKNOWN')), motivo varchar(200),
 valor_anterior jsonb, valor_nuevo jsonb, referencias jsonb NOT NULL DEFAULT '{}' CHECK(jsonb_typeof(referencias)='object'),
 operation_id uuid, trace_id varchar(32) CHECK(trace_id ~ '^[0-9a-f]{32}$' AND trace_id <> repeat('0',32)), producer varchar NOT NULL,
 content_hash varchar(64) NOT NULL CHECK(content_hash ~ '^[0-9a-f]{64}$'),
 CHECK (actor_display_origin IN ('HISTORICAL','UNAVAILABLE') AND ((actor_display_origin='UNAVAILABLE' AND actor_display IS NULL) OR (actor_display_origin='HISTORICAL' AND actor_display IS NOT NULL))),
 CHECK ((usuario_afectado_display_origin IS NULL AND usuario_afectado_id IS NULL AND usuario_afectado_display IS NULL) OR (usuario_afectado_display_origin IS NOT NULL AND ((usuario_afectado_display_origin='UNAVAILABLE' AND usuario_afectado_display IS NULL) OR (usuario_afectado_display_origin='HISTORICAL' AND usuario_afectado_display IS NOT NULL)))),
 CHECK (entidad_display_origin IN ('HISTORICAL','UNAVAILABLE') AND ((entidad_display_origin='UNAVAILABLE' AND entidad_display IS NULL) OR (entidad_display_origin='HISTORICAL' AND entidad_display IS NOT NULL))),
 CHECK (valor_anterior IS NULL OR (jsonb_typeof(valor_anterior)='object' AND valor_anterior <> '{}'::jsonb)),
 CHECK (valor_nuevo IS NULL OR (jsonb_typeof(valor_nuevo)='object' AND valor_nuevo <> '{}'::jsonb)),
 CHECK ((actor_tipo='USER' AND actor_id IS NOT NULL AND length(actor_id)>0) OR (actor_tipo<>'USER' AND actor_id IS NULL)),
 CHECK (length(tipo_evento)>0 AND length(producer)>0 AND length(entidad_tipo)>0 AND length(accion)>0),
 CHECK (actor_display IS NULL OR length(actor_display)>0),
 CHECK (entidad_display IS NULL OR length(entidad_display)>0),
 CHECK (usuario_afectado_display IS NULL OR length(usuario_afectado_display)>0),
 CHECK (usuario_afectado_id IS NULL OR length(usuario_afectado_id)>0),
 CHECK (entidad_id IS NULL OR length(entidad_id)>0)
);
CREATE INDEX audit_date ON audit.auditoria_evento(fecha_evento DESC,id_evento);
CREATE INDEX audit_actor ON audit.auditoria_evento(actor_tipo,actor_id,fecha_evento DESC);
CREATE INDEX audit_affected ON audit.auditoria_evento(usuario_afectado_id,fecha_evento DESC);
CREATE INDEX audit_entity ON audit.auditoria_evento(entidad_tipo,fecha_evento DESC);
CREATE INDEX audit_action ON audit.auditoria_evento(accion,fecha_evento DESC);
CREATE INDEX audit_operation ON audit.auditoria_evento(operation_id);
CREATE INDEX audit_refs ON audit.auditoria_evento USING gin(referencias);
-- content_hash se calcula sobre el envelope íntegro validado antes de proyectar columnas (TPP-EVENT-v1).
-- No recalcular desde la proyección ni incorporar recordedAt. Comparar el hash persistido.
-- GRANT y propietarios se aplican en I07; no dar UPDATE/DELETE/TRUNCATE a runtime.
COMMIT;
