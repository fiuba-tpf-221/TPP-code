# CT-05 — EDH-112: inferencias y conservación de aceptaciones

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

Catálogo es dueño de versión y confirmación durable; Inference API de intents, ejecuciones, outbox y worker. Reserva no es aceptación; CONFIRMED antecede retiro o este rechaza la confirmación. MATERIALIZED posterior puede recuperarse por requestId único; no transacción distribuida. Snapshot inmutable de artefacto, manifiesto, contratos, digest/runtime/adaptadores/validador. Worker identidad técnica y acceso temporal incluso RETIRADA; fencing/lease; no duplicar predict. Retención para EVER_PUBLISHED y CONFIRMED. DTO artifact→executionManifest incompatible, tratamiento coordinado pendiente.
