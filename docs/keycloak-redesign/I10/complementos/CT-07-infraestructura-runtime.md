# CT-07 — I07: infraestructura, MinIO y runtime

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

PostgreSQL appdb.model_catalog con tpp_migrator/grants mínimos, MinIO privado, RabbitMQ, Nginx/Keycloak. No acceso SQL entre módulos; no ampliar automáticamente tpp_reconciler I06. Upload streaming, 500 MB inicial configurable, clave opaca no reutilizable, SHA real. Limpieza remota destructiva DESHABILITADA sin exclusión durable certificada. Runtime aislado digest, límites CPU/mem/disco/tiempo/red; sin paquetes dinámicos ni credenciales compartidas. ONNX CPU candidato sin matriz certificada. No ejecutar migraciones ni activar runtime con estos documentos.
