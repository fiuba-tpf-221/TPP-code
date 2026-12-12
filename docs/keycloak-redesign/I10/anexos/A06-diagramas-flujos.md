# A06 — Secuencias textuales canónicas y casos de carrera

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

## SQ-01 Alta BORRADOR
React→/api/v1→Catálogo: POST con SemVer y Idempotency-Key. Catálogo autentica JWT, verifica owner, adquiere locks EDH-71, crea versión BORRADOR y outbox en commit local; respuesta 201. Replay de misma intención no crea otra versión.

## SQ-02 Upload
POST multipart→registrar PENDING→liberar SQL→transferir MinIO→verificar SHA→revalidar BORRADOR bajo locks→marcar AVAILABLE/seleccionar→commit. Crash intermedio: reconciliar conservadoramente. No calls S3 con locks.

## SQ-03 Publicación
Catálogo valida contratos EDH-94, métricas, artefacto y manifiesto/allowlist con evidencia previa; locks categoría→modelo→versión→dependencias; revalida; transición + primera recomendación histórica + outbox; commit. Delivery EDH-93 posterior.

## SQ-04 Recomendar/retirar
Recomendación y retiro comparten locks; retiro de recomendada exige reemplazo publicado si quedan otras. Retiro irreversible. Moderación `models.moderate` propietario separado.

## SQ-05 Clonar/eliminar
Clonar de PUB/RETIRADA con nuevo SemVer crea BORRADOR sin artefacto. Delete solo BORRADOR nunca publicado, deja obligación de limpieza; no borrar MinIO en SQL transaction.

## SQ-06 Inferencia frente a retiro
Inference API prepara→reserva en Catálogo→confirmación durable CONFIRMED bajo locks; si CONFIRMED primero, retiro no cancela ejecución. Si retiro primero, nueva aceptación se rechaza. Materialización local/outbox recuperable por requestId; worker identidad técnica y runtime aislado.

## SQ-07 Limpieza concurrente
Reconciliador inventaría objeto no referenciado→reclama exclusión durable contra nuevas referencias→DELETE MinIO fuera de SQL→confirma reconciliación. **Protocolo físico no aprobado; hasta certificarlo, no ejecutar DELETE automático.**

## SQ-08 Contratos y wizard
React guarda metadatos PATCH, métricas PUT, contratos INPUT/OUTPUT PUT expectedRevision y upload separadamente. `Guardar borrador` no equivale a transacción global. Publicación requiere confirmación explícita y verificación backend.

## Controles por secuencia
Ver A07 (matriz), A03 (carreras), A04 (MinIO) y A05 (compatibilidad). Estas secuencias no certifican la implementación.
