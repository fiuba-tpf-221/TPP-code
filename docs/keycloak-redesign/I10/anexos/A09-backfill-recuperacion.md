# A09 — Backfill, compatibilidad histórica y recuperación operativa

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

## Inventario previo obligatorio
- Determinar tablas y grants reales del ambiente I07/I09 antes de aplicar migraciones EDH-83.
- Levantar versiones y SemVer PUBLICADOS históricos, artefactos y objetos MinIO, contratos INPUT/OUTPUT, métricas, snapshot de inferencias CONFIRMED, manifest y SHA.
- El manifiesto histórico es de referencia; no poner NOT NULL a columnas existentes ni asignar runtime/digest/adaptador ficticios a versiones antiguas.

## Compatibilidad de despliegue
1. Migración aditiva conservadora, con respaldos y recuperación verificada.
2. Backfill por lote validado, reproducible, con verificación referencial y clasificación explícita de incompletos.
3. Publicar allowlist y digest solo tras certificación, preservar compatibilidad con autorizaciones CONFIRMED históricas.
4. Evolución de DTO `artifact`→`executionManifest`: adaptación/versionado/despliegue coordinado antes de cambiar consumidor.
5. Verificar rollback sin borrar registros publicados, objetos protegidos ni obligaciones de Outbox.

## Reconciliación post-fallo
- Upload PENDING con objeto completo: puede finalizar únicamente si BORRADOR sigue elegible; SQL incierto consultar resultado, no crear nueva mutación.
- AVAILABLE hash divergente/objeto ausente: incidencia crítica, no sustituir bytes.
- Objeto huérfano: inventario, no DELETE automático sin exclusión durable.
- P00/P01 R08 pendientes para normalizar 322 candidatos y obtener casos canónicos.

## Pendientes no negociables
DDL físico de cleanup y claims/fencing, correspondencia artifact_ref, allowlist runtime real, policy MinIO, FK, auditoría real, recuperación PostgreSQL+RabbitMQ y G01–G07. Owner EDH-83/87/88/I07/112.
