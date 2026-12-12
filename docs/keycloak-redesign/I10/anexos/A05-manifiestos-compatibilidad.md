# A05 — Manifiestos, catálogo de compatibilidad y runtime aislado

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

## Contrato lógico del manifiesto
`manifestSchemaVersion, runtimeId, runtimeVersion, artifactFormat, artifactRef, artifactSha256, inputAdapterId, inputAdapterVersion, outputAdapterId, outputAdapterVersion`. Owner Catálogo; no mutación en PUBLICADA/RETIRADA.
- Concordancia de artefacto seleccionado, AVAILABLE, hash bytes, referencias, formatos, contratos INPUT/OUTPUT EDH-94/96 y adaptadores versionados. `artifactRef` no se equipara por suposición a `storage_key`.
- Registro de combinaciones admitidas exactas y versionadas, incluyendo digest de imagen de ejecución; la forma física de ese registro NO está cerrada. Un candidato ONNX Runtime CPU no equivale a soporte certificado de todos los opsets/modelos.

## Publicación EDH-88
- Certificar combinación por evidencia técnica aislada; revalidar bajo locks la misma versión, artefacto, contrato y manifiesto. No ejecutar código de modelo bajo locks ni afirmar calidad científica por ejecutabilidad.
- Publicaciones nuevas exigen allowlist activa; preservar capacidades históricas para inferencias CONFIRMED según contrato de autorización.

## Inferencia EDH-112
`decode → validateInstance(INPUT) → CONFIRMED → load → predict → validateInstance(OUTPUT) → encode → persist output → EXITOSA`.
- Worker aislado, imagen inmutable por digest, límites CPU/mem/disco/tiempo, red y credenciales restringidas, sin instalación dinámica, hash previo a carga y `cleanup()` supervisado.
- Solo un procesamiento ML por ejecución; lease, processing_attempt_id y fencing. Fallas/outputs inválidos → FALLIDA; sin retry automático de ML.
- Migración `artifact`→`executionManifest` incompatible de payload: versión/adaptador/despliegue coordinado explícito, sin endpoints inventados.

## Evidencia pendiente
Matriz de runtime/artifactFormat/opset/adapters/schemaVersion y seguridad de deserialización; backfill de manifiestos; integración con CONFIRMED/RETIRADA; G05/G07 abiertos.
