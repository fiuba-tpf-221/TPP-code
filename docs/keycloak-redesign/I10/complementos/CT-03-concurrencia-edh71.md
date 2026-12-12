# CT-03 — EDH-71: locks, carreras y revalidación

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

READ COMMITTED, una conexión; categorías UUID ASC → modelo → versiones UUID ASC → dependientes. Revalidar invariantes con locks. Hasta 3 intentos totales SQL 40P01/40001/55P03, sin retry commits inciertos/23505 ni S3/HTTP/RabbitMQ bajo locks. Proteger primera recomendación, retire vs recommend, model retire vs publish, category deactivate vs publish, upload vs publish, clone/delete, CONFIRMED vs retire; Outbox mismo commit y delivery asíncrono. Requiere prueba PostgreSQL real G03.
