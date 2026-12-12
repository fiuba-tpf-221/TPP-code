# A10 — Dependencias, propietarios, incompatibilidades y gates

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

## Propiedad primaria
- EDH-82: contrato de diseño integral de versiones y 13 operaciones públicas.
- EDH-83: persistencia y grants de Catálogo; EDH-84: consulta; EDH-85: BORRADOR; EDH-86: métricas declaradas; EDH-87: upload y cleanup; EDH-88: publicación/recomendación; EDH-89: clone/delete; EDH-90: React; EDH-91: QA; EDH-92: retiro/moderación.
- Fuera de I10: I02 seguridad; I05/EDH-158 frontend; I07 infraestructura; I09 modelos/categorías; EDH-71 locks; EDH-94/96/99/100/101 contratos; EDH-93 Outbox; EDH-112 inferencias; I06 auditoría. No duplicar owner ni tablas.

## Reglas Jira para después de aprobación
Proponer nuevos vínculos **Relates**, no Blocks; conservar los existentes. No crear enlaces durante R09-C. No duplicar anexos comunes por tarjeta.

## Incompatibilidades que no se deben cerrar editorialmente
`artifact_ref`/artifact_id/storage_key; DDL durable cleanup; runtime+digest/allowlist; `artifact`→`executionManifest`; OpenAPI vs I02 ErrorResponse/trace; historical BFF/Session; permiso técnico `QA-P09A-09`; migración/backfill; pruebas reales; 322 registros sin normalizar; equivalencias I09 EDH-36/11/154.

## Gates
G01–G07 todos abiertos. Ver A07 y R08-D P00–P13. No completar CI ni datos ficticios. Registrar responsable, evidencia y decisión expresa para desbloquear.

## Precedencia de reglas
Historia EDH-59 para comportamiento funcional → decisiones I10 aprobadas para rediseño → propietario de contratos externos para integración → fuentes históricas como evidencia, salvo incompatibilidad. Ningún nuevo endpoint/tabla/permiso se crea por anexo transversal.
