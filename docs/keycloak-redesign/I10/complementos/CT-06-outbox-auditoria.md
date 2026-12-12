# CT-06 — EDH-93/I06: eventos, auditoría y entrega

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

Cambios efectivos y obligaciones por destino audit/dominio se registran en mismo commit local. No-op y rechazo no producen cambio funcional exitoso. EDH-93 publica Outbox posterior con publisher confirms/mandatory return, at-least-once e idempotencia de consumidor; eventId y actor funcional, no actor publisher. Journal de métricas separado de progreso RabbitMQ. No declarar entrega exactly-once, no RabbitMQ bajo locks. Envelope, auditoría de destino y recuperación pendientes de evidencia G06.
