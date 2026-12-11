-- modelo_auditoria.sql
-- PostgreSQL
-- Base de auditoría desacoplada del modelo funcional.
-- Script idempotente para creación de objetos.

BEGIN;

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ============================================================
-- AUDITORIA_EVENTO
-- ============================================================
CREATE TABLE IF NOT EXISTS auditoria_evento (
    id_evento                      UUID PRIMARY KEY,
    fecha_hora                     TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    tipo_actor                     VARCHAR(30) NOT NULL,
    id_actor                       UUID NULL,
    actor_representacion           VARCHAR(254) NULL,

    id_usuario_afectado            UUID NULL,
    usuario_afectado_representacion VARCHAR(254) NULL,

    tipo_entidad                   VARCHAR(50) NOT NULL,
    id_entidad                     VARCHAR(100) NULL,
    entidad_representacion         VARCHAR(254) NULL,

    accion                         VARCHAR(50) NOT NULL,
    resultado                      VARCHAR(20) NOT NULL,
    motivo                         VARCHAR(200) NULL,

    valor_anterior                 JSONB NULL,
    valor_nuevo                    JSONB NULL,
    contexto                       JSONB NULL
);

-- ============================================================
-- ÍNDICES PARA CONSULTA
-- EDH-11: período, actor, usuario afectado, rol, entidad, acción.
-- ============================================================

CREATE INDEX IF NOT EXISTS ix_auditoria_evento_fecha_hora
    ON auditoria_evento (fecha_hora DESC);

CREATE INDEX IF NOT EXISTS ix_auditoria_evento_id_actor
    ON auditoria_evento (id_actor)
    WHERE id_actor IS NOT NULL;

CREATE INDEX IF NOT EXISTS ix_auditoria_evento_actor_representacion
    ON auditoria_evento (LOWER(actor_representacion))
    WHERE actor_representacion IS NOT NULL;

CREATE INDEX IF NOT EXISTS ix_auditoria_evento_id_usuario_afectado
    ON auditoria_evento (id_usuario_afectado)
    WHERE id_usuario_afectado IS NOT NULL;

CREATE INDEX IF NOT EXISTS ix_auditoria_evento_usuario_afectado_repr
    ON auditoria_evento (LOWER(usuario_afectado_representacion))
    WHERE usuario_afectado_representacion IS NOT NULL;

CREATE INDEX IF NOT EXISTS ix_auditoria_evento_tipo_entidad
    ON auditoria_evento (tipo_entidad);

CREATE INDEX IF NOT EXISTS ix_auditoria_evento_accion
    ON auditoria_evento (accion);

CREATE INDEX IF NOT EXISTS ix_auditoria_evento_resultado
    ON auditoria_evento (resultado);

-- Índice compuesto útil para filtros frecuentes por entidad/acción y rango temporal.
CREATE INDEX IF NOT EXISTS ix_auditoria_evento_entidad_accion_fecha
    ON auditoria_evento (tipo_entidad, accion, fecha_hora DESC);

-- Índice GIN para búsquedas sobre referencias genéricas, incluyendo roles,
-- almacenadas dentro de contexto JSONB.
CREATE INDEX IF NOT EXISTS ix_auditoria_evento_contexto_gin
    ON auditoria_evento
    USING GIN (contexto jsonb_path_ops);

-- Índices GIN opcionales para inspección/consulta sobre snapshots.
CREATE INDEX IF NOT EXISTS ix_auditoria_evento_valor_anterior_gin
    ON auditoria_evento
    USING GIN (valor_anterior jsonb_path_ops);

CREATE INDEX IF NOT EXISTS ix_auditoria_evento_valor_nuevo_gin
    ON auditoria_evento
    USING GIN (valor_nuevo jsonb_path_ops);

COMMIT;

-- ============================================================
-- REGLAS DE DISEÑO / CONTRATO
-- ============================================================
-- 1. No existen FK hacia usuario, rol, dominio u otras entidades funcionales.
-- 2. id_evento se genera en origen y se reutiliza de punta a punta
--    (outbox -> broker -> auditoría) para lograr idempotencia.
-- 3. Los eventos son inmutables: la aplicación no debe ejecutar UPDATE ni DELETE
--    sobre auditoria_evento.
-- 4. valor_anterior y valor_nuevo contienen solo los campos relevantes al evento.
-- 5. La capa de negocio debe usar claves consistentes entre valor_anterior
--    y valor_nuevo para permitir construir el diff del evento.
-- 6. contexto contiene referencias genéricas para filtros transversales.
--    Ejemplo conceptual:
--
--    {
--      "referencias": {
--        "ROL": [
--          {
--            "id": "uuid-del-rol",
--            "representacion": "Geólogo"
--          }
--        ]
--      }
--    }
--
-- 7. Nunca deben almacenarse contraseñas, hashes de contraseña ni valores
--    que la definición funcional excluya expresamente de auditoría.
-- 8. El histórico conserva identificadores y representaciones legibles
--    aun cuando la entidad funcional original sea eliminada.
-- 9. traceId técnico: cuando el evento proviene de un flujo trazable, el consumidor
--    conserva el traceId original dentro de contexto (por ejemplo contexto.traceId).
--    traceId no reemplaza a id_evento: id_evento sigue siendo la clave de idempotencia.
-- 10. Los catálogos históricos de filtros se reconstruyen desde esta base:
--     actores USER desde id_actor/actor_representacion,
--     usuarios afectados desde id_usuario_afectado/usuario_afectado_representacion,
--     y roles desde contexto.referencias.ROL.
-- 11. La estrategia de retención de auditoría no se define en este DDL.
