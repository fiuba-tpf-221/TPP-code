# A08 — Frontend, wizard y contrato visual EDH-59

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

## Evidencia visual recuperada
`EDH-59_attachments.zip` contiene PNG de 1536×1024 con 12 vistas; evidencia de intención UX, NO captura React ejecutada. Modelo→Mis modelos→Detalle→Versiones. Asistente de 7 pasos: Información técnica, Dataset, Métricas, Uso y limitaciones, Contratos, Procesamiento, Artefacto.

## Flujo editado aprobado R07
- Crear con `semver` solamente (`Idempotency-Key` UUIDv4), BORRADOR; los demás pasos guardan mediante operaciones propietarias independientes y sin transacción global. Un BORRADOR puede quedar incompleto.
- `VersionPatch` admite algorithm, framework, trainingDate, datasetDescription, expectedUsage, knownLimitations, preprocessing y postprocessing, sin cambiar SemVer.
- Métricas libres name/value por PUT completo EDH-86. INPUT/OUTPUT usan editor EDH-99 (`expectedRevision`, 409 si revisión desactualizada; 422 inválido); no editor JSON paralelo.
- Upload multipart EDH-87; PENDING/AVAILABLE/FAILED no se simplifican. MIME/extensiones `.pkl/.joblib/.onnx/.zip` del dibujo NO prueban compatibilidad de ejecución.
- Confirmar publish, retiro, clonado, delete. Sustituta para retiro de recomendada debe ser PUBLICADA del mismo modelo; el BORRADOR dibujado como opción es inválido. Acción de marcar recomendada independiente; clonado exige SemVer nuevo.
- `sortBy=semver` allowlist, `sortDirection=DESC` por default, numérico MAJOR/MINOR/PATCH, desempate UUID `id ASC`; no agrupación implícita por estado. Histórico OpenAPI no contiene el default; A01 candidato lo añade.

## Seguridad UI
KeycloakAuthProvider + httpClient EDH-158; 401/403/404 seguros, X-Trace-Id de I02; no BFF/Session API ni conexión S3 directa. Mantener contexto modelId/versionId, modales accesibles, resultados inciertos sin replay ciego; no prometer éxito cuando falla guardado parcial.

## Diferencias explícitas
Campos dibujados sin DTO (nombre de versión, descripción propia, fuente, período, área, tamaño dataset) no se persisten; nombre del modelo contexto. La equivalencia real React-vs-PNG, rutas exactas, accesibilidad y tests E2E siguen pendientes G07.
