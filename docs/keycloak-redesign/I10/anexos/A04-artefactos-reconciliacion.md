# A04 — Artefactos, reconciliación y eliminación segura

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

## Upload EDH-87
1. Validar propiedad, permiso y BORRADOR; registrar intento y artefacto PENDING en transacción corta.
2. Transferir a MinIO/S3 privado sin locks SQL, clave opaca única no reutilizable; límite inicial configurable 500 MB, MIME orientativo, sin ejecución del archivo.
3. Verificar bytes y SHA-256 real (ETag ≠ SHA-256 general), tamaño y referencia de versión.
4. Revalidar bajo EDH-71; confirmar AVAILABLE y selección atómica o dejar reconciliable. Reemplazo nunca borra referencia previa antes de confirmar nueva.

## Conservación
- Estados de almacenamiento PENDING/AVAILABLE/FAILED independientes de BORRADOR/PUBLICADA/RETIRADA. `ever_published` irreversible. Conservar toda referencia de inferencia CONFIRMED con contratos/manifiesto/artefacto.
- PENDING/FAILED no implican DELETE; objeto remoto huérfano exige inventario. Al no poder demostrar ausencia de referencias, conservar.

## Limpieza sin carrera
- Una doble lectura de elegibilidad no evita TOCTOU. Requerir exclusión durable previa contra nuevas referencias u otro mecanismo equivalente, con obligación durable de trabajo, CAS/fencing o protocolo verificable; nombres de tabla/columnas **no aprobados**.
- El DELETE remoto debe ocurrir fuera de locks. Si el mecanismo de exclusión no existe o no está certificado: **deshabilitar limpieza destructiva automática**.
- Antes de DELETE de BORRADOR preservar la obligación recuperable de limpiar el objeto; un fallo SQL/S3 no debe perder trazabilidad.

## Recuperación
- Reconciliar objeto completo PENDING solo si BORRADOR permanece elegible; checksum y condición física se prueban antes de promoción. AVAILABLE sin objeto / hash divergente es incidencia, no sustitución silenciosa. Retries acotados, sin revelar claves/signed URLs. Separar identidad técnica de usuario.

## Pendientes
- Grants de reconciliador, política de sobrescritura/versionado MinIO, esquema de obligaciones y carreras E2E sin certificar. Owner EDH-87/83/I07/112. G01/G02/G03/G05/G07 abiertos.
