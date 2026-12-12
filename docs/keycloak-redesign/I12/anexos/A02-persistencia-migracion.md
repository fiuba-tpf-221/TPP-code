# A02 — Persistencia, identidad, migración y privilegios

**Propietario:** EDH-131; coordinación EDH-163, EDH-76, EDH-83, EDH-95, EDH-132 y EDH-133. **Decisiones:** I12-D01–D11, D38. Diseño objetivo para R4; ningún SQL de este documento es una migración autorizada. Referencias: [I09 DDL modelos](../../I09/03-models.sql), [ACL modelos](../../I09/04-models-grants.sql), [I10 persistencia](../../I10/anexos/A02-persistencia-migraciones.md), [I11 consultas](../../I11/anexos/A02-consultas-consistencia.md), [Outbox I06](../../I06/08-outbox-event.sql), I07 y EDH-163.

## 1. Ownership e identidad

`appdb.model_catalog.model_favorite` es única fuente de relaciones usuario/modelo. `user_id` es el subject opaco exacto emitido por el issuer único controlado de I01/I02. Lógicamente la identidad es el par (issuer, sub); el almacenamiento de sólo sub es válido únicamente con namespace estable, issuer configurado y verificado, sin reutilizar otro issuer sobre la misma BD sin transición aprobada. `TEXT COLLATE "C"`, NOT NULL y no vacío; sin trim, lower, cast a UUID, NFC/NFD, comparación por nombre/email, FK hacia Keycloak ni acceso a keycloakdb. Id de modelo y ciclo UUID. UTF-8; datos no representables (por ejemplo NUL en TEXT) o identidades que no puedan indexarse íntegramente deben bloquear certificación, no truncarse, sustituirse ni normalizarse. Verificar límites reales de subjects/índice PostgreSQL con el issuer objetivo y I02; no imponer un límite nuevo silencioso. El actor técnico no administra favoritos personales.

## 2. Diseño relacional objetivo (instalación nueva)

```sql
-- ESPECIFICACIÓN DDL, NO EJECUTAR COMO MIGRACIÓN.
-- Sólo después de verificar appdb, tpp_migrator, modelos y su PK UUID, UTF8, ownership e I07.
CREATE TABLE model_catalog.model_favorite (
    id UUID PRIMARY KEY,
    user_id TEXT COLLATE "C" NOT NULL,
    model_id UUID NOT NULL REFERENCES model_catalog.models(id) ON DELETE RESTRICT,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    deleted_at TIMESTAMPTZ NULL,
    CONSTRAINT ck_favorite_subject CHECK (length(user_id)>0),
    CONSTRAINT ck_favorite_dates CHECK (
        updated_at >= created_at AND
        (deleted_at IS NULL OR (deleted_at >= created_at AND updated_at >= deleted_at))
    )
);
CREATE UNIQUE INDEX uq_favorite_current_pair
    ON model_catalog.model_favorite(user_id, model_id) WHERE deleted_at IS NULL;
CREATE INDEX ix_favorite_current_model
    ON model_catalog.model_favorite(model_id) WHERE deleted_at IS NULL;
```

Vigente significa `deleted_at IS NULL`, independiente de elegibilidad pública del modelo. Una baja cierra exactamente el ciclo vigente, nunca UPDATE de un ciclo cerrado ni DELETE físico; nueva alta genera id UUID nuevo y timestamps UTC administrados por aplicación. En alta `created_at=updated_at=ts`, `deleted_at=null`; en baja `updated_at=deleted_at=ts` con `ts >= max(created_at,updated_at)` del registro bloqueado, sin alterar `created_at`, `user_id`, `model_id` ni `id`. Si reloj retrocede, elegir instante no menor que estado bloqueado; documentar fuente de reloj y control de anomalías. Ningún no-op cambia timestamps. Unicidad parcial protege incluso frente a escritura concurrente; no convierte una colisión de advisory lock en identidad. No cascadas, triggers, RLS nuevo, contador materializado, Redis dedicado, tablas espejo ni copia de Outbox. El FK impide eliminar modelos con ciclos históricos. EDH-79 debe conservar la invariante de eliminación física de BORRADOR y no sortear FK con cascada/limpieza; si existen históricos incompatibles detener y conciliar, no borrarlos. Modelos y versiones retirados se conservan según I09/I10. Evaluar coste de FK y scans de históricos; no agregar índice total no aprobado por anticipado. Sólo índice parcial de agregación y unicidad requeridos, evitar duplicación de índices preexistentes equivalentes. Proponer índice adicional por separado sólo con EXPLAIN/medición y autorización.

## 3. Preflight de lectura (ejemplos parametrizables)

```sql
SELECT current_database(), current_user, current_setting('server_encoding');
SELECT n.nspname, c.relname, c.relkind, pg_get_userbyid(c.relowner) AS owner
FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
WHERE n.nspname IN ('model_catalog','integration')
  AND c.relname IN ('models','model_versions','model_version_contracts','model_favorite','outbox_event');
SELECT table_schema,table_name,column_name,data_type,udt_name,is_nullable,collation_name
FROM information_schema.columns
WHERE (table_schema='model_catalog' AND table_name IN ('models','model_versions','model_version_contracts','model_favorite'))
OR (table_schema='integration' AND table_name='outbox_event') ORDER BY 1,2,ordinal_position;
SELECT conrelid::regclass,conname,pg_get_constraintdef(oid)
FROM pg_constraint WHERE connamespace IN (to_regnamespace('model_catalog'),to_regnamespace('integration'));
SELECT schemaname,tablename,indexname,indexdef FROM pg_indexes
WHERE schemaname IN ('model_catalog','integration') ORDER BY 1,2,3;
SELECT table_schema,table_name,grantee,privilege_type FROM information_schema.table_privileges
WHERE table_schema IN ('model_catalog','integration');
SELECT table_schema,table_name,column_name,grantee,privilege_type FROM information_schema.column_privileges
WHERE table_schema IN ('model_catalog','integration');
```

Verificar además roles y membresías transitivas/SET ROLE, ownership, default ACL, permisos de schema, SECURITY DEFINER, FK entrantes, dependencias Alembic, extensión/collation/versiones, espacio y tiempos de bloqueo. Cuando exista tabla física y tras verificar nombres/tipos, medir: filas totales, vigentes/cerradas, distribución por modelo, distinct legacy IDs, duplicados vigentes por par, nulos, timestamp inválido, huérfanos (`LEFT JOIN models`), inconsistencias de estado y dependencia de consumidores. Registrar conteos/huellas en expediente protegido, no volcar sujetos reales a Jira, logs o repositorio. No ejecutar consultas contra una estructura que no existe ni asumir que documentación = BD real. I10/EDH-83/95 siguen siendo propietarios de versiones/contratos.

## 4. Migración versionada y preservación de identidad

| Caso | Conducta | Evidencia obligatoria |
|---|---|---|
| Instalación nueva sin tabla | Crear estructura objetivo con Alembic, luego ACL; no CREATE IF NOT EXISTS para ocultar deriva | DDL, propietario, FK, índices, pruebas positivas/negativas |
| Instalación existente vacía | Inventariar tipo y dependencias; evolucionar de forma versionada, conservar evidencia de cero filas y rollback | Pre/post inventario, transacción/lock de migración, verificación de tipo/collation |
| Instalación con relaciones | Procedimiento expandir, mapear, verificar, cutover controlado; preservar cada fila/ciclo | Mapeo aprobado, recuentos/huellas, equivalencia por ciclo, respaldo restaurado |
| Tipo TEXT ya existente | Verificar issuer, origen de los valores, exactitud y todas las invariantes; no declarar compatible sólo por tipo | Evidencia identidad y constraints/ACL; evolución si necesaria |

1. Freeze funcional de mutaciones y lecturas personalizadas dependientes del esquema durante cutover (incluye todos los pods/consumidores de favoritos); coordinación I07/EDH-163 y catálogo I11. Respaldo verificable y restauración probada en entorno aislado. Preflight y snapshot de filas con identificadores, timestamps, estado de ciclo y origen de identidad. No purgar nada.
2. Inventariar cada identidad legacy (incluidas las de ciclos cerrados), su autoridad y namespace original. Generar conjunto de mapeos verificados y aprobados fuera del runtime, con evidencia de autoridad histórica: legacy namespace/id -> issuer objetivo + subject exacto. Una igualdad de UUID textual no prueba equivalencia. Usuarios eliminados, identificadores ambiguos o sin evidencia quedan sin resolver; no inventar subject ni asignar por email, nombre, similitud o coincidencia. Validar unicidad del origen y destino y relaciones; detectar múltiples legacy IDs que convergen y duplicados vigentes proyectados, aunque distintos ciclos cerrados no violen índice. No fusionar automáticamente. Requerir resolución explícita aprobada antes de habilitar; conservar los registros originales y evidencia protegida. No guardar tokens/credenciales ni exportar datos reales al paquete documental.
3. Con escritores incompatibles detenidos, migrator genera revisión Alembic expand/migrate/restrict según inventario. Candidatos: columna temporal TEXT COLLATE C más backfill parametrizado y verificado desde staging de migración bajo ACL restrictiva; no convertir `user_id::text` como asignación de identidad. Conservar columnas/respaldos originales bajo control hasta validar y autorizar retiro técnico. Las tablas temporales de conciliación no son fuente de verdad del runtime ni se exponen a la aplicación. Aplicar DDL transaccional cuando proceda, en cadena appdb única, sin stamp arbitrario, CREATE IF NOT EXISTS, DROP/RECREATE o downgrade destructivo. Si volumen requiere etapas separadas, mantener exclusión funcional y gates OPEN hasta cutover completo.
4. Validar mapeo completo de filas, asociación de cada id a mismo model_id y timestamps, exactamente igual total/vigentes/cerrados (por modelo y por estado), cero duplicados vigentes del par nuevo, cero huérfanos/nulos, `length(user_id)>0`, cronología, collation C y límites físicos. Comprobar equivalencia uno-a-uno del ciclo (comparación protegida por id y hash/snapshot, no sólo recuento). Si conflicto, detener, rollback o restaurar por procedimiento autorizado. No corregir timestamps o identidades arbitrariamente.
5. Cutover atómico compatible con aplicación nueva: NOT NULL/constraints e índice parcial válidos, FK RESTRICT, grants mínimos, todos los consumidores con Principal exacto y consultas migradas. Retener evidencia de mapeo, versiones y backup con acceso autorizado. El proceso técnico no publica FAVORITE_ADDED/REMOVED ni altera timestamps de negocio. No reconstruir auditoría histórica ni falsificar traceId. Pruebas con dos sujetos no UUID, casing y Unicode distintos y data histórica. No iniciar tráfico si falta clasificación o mapping, schema, ACL o rollback certificado. En transición futura de issuer repetir inventario; no abrir otro issuer simultáneamente ni reutilizar namespace.
6. Recuperación: antes de admitir escrituras nuevas puede restaurarse snapshot bajo exclusión y revocar la habilitación. Tras nuevas escrituras con sujetos opacos, no es reversible mediante cast UUID; congelar, conciliar cambios y restaurar sólo con procedimiento aprobado que preserve cada nuevo ciclo/Outbox. Validar restauración y coherencia sin perder hechos. Nunca resetear producción ni descartar ciclos para conseguir índice.

## 5. ACL objetivo

`model_catalog` y tabla propiedad del migrator según I07. Runtime `tpp_backend` sólo `USAGE` schema existente, `SELECT`, `INSERT` sobre las seis columnas necesarias y `UPDATE (updated_at, deleted_at)`; sin DELETE, TRUNCATE, REFERENCES, DDL, cambio de identidad/modelo/id/created_at, GRANT OPTION. Grants de Outbox pertenecen a I06/I07: backend inserta columnas autorizadas, no concede cambios de payload; publisher tiene permisos de claim/publicación, no escribe favoritos. Sin acceso de `tpp_outbox`, `tpp_reconciler`, `tpp_monitor`, `tpp_audit_writer`, `tpp_audit_reader`, `tpp_keycloak`, PUBLIC u otros roles no autorizados a filas de favoritos. Verificar permisos efectivos y revocar grants previos incompatibles por tabla/columna/membresía con administración autorizada; no modificar ACL ajenas. SQL de referencia:

```sql
-- OBJETIVO, NO SCRIPT PARA EJECUTAR EN ENTORNO EXISTENTE.
GRANT USAGE ON SCHEMA model_catalog TO tpp_backend;
GRANT SELECT ON model_catalog.model_favorite TO tpp_backend;
GRANT INSERT (id,user_id,model_id,created_at,updated_at,deleted_at)
  ON model_catalog.model_favorite TO tpp_backend;
GRANT UPDATE (updated_at,deleted_at) ON model_catalog.model_favorite TO tpp_backend;
```

ACL de columnas no distingue un ciclo cerrado: las transiciones y ownership del par se imponen en servicio/repositorio bajo locks; no exponer ejecución SQL ni confiar en ACL como autorización de fila. Certificar con conexiones reales y pruebas de permisos negativos incluyendo privilegios heredados. No acceso cross-database. Revisión de rollback y restricciones en PostgreSQL real, índice parcial y EXPLAIN de consultas definitivas 100/1.000/10.000 modelos. No ejecutar DDL por aprobación documental. I12-G02/G03 e I11-G04 quedan OPEN.
