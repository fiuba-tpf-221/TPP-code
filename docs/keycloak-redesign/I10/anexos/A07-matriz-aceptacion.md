# A07 — Matriz de aceptación, trazabilidad y certificación

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

## Fuentes de prueba
- Historia EDH-59: CA-01 a CA-28 normativos.
- Matriz histórica `edh59-matriz-trazabilidad.csv`: 60 filas; 57 con identificador de prueba y tres precisiones sin prueba propia; estados históricos preservados.
- I10 R03–R07: 322 registros candidatos sin normalización individual; **382 registros brutos**, no casos únicos ni ejecutados.
- R08: 12 familias T01–T12; índice CR-01 a CR-20 sin incremento artificial del bruto; plan P00–P13.

## Inventarios de trabajo disponibles y su nivel
- `I10_R08B_matriz_base_historica_y_cobertura.xlsx`: 60 filas y propuesta de cobertura.
- `I10_R08C_matriz_cobertura_certificacion_v1.xlsx`: 28 CA, G01–G07, T01–T12, críticos y evidencias vacías.
- `I10_R08D_plan_certificacion_consolidado_v1.xlsx`: programa P00–P13. **No se copiaron como ejecutables a este anexo; son referencias de trabajo.**

## Esquema canónico de prueba
`testId,sourceIds,acceptanceCriteria,decisionIds,owner,preconditions,stimulus,expectedResult,durableEffects,negativeAssertions,environment,gate,executionStatus,evidenceRef,caveats`.
- Fusionar solo casos con mismas precondiciones, estímulo, efectos y nivel; conservar variantes por carrera, fallo, privilegio, runtime y entorno.
- Evidencia: commit, migraciones, fixtures, entorno real, comando CI, resultados y efectos persistidos.

## Cierre documental vs certificación
- G01 Seguridad, G02 persistencia, G03 concurrencia, G04 idempotencia, G05 artefactos/contratos, G06 eventos/auditoría, G07 integración: todos **PENDIENTES**.
- `QA-P09A-09` BLOQUEADO_CLIENTE_AUDIENCIA. No declarar QA-Aprobada/ejecutada a partir de `APROBADO_DOCUMENTAL` histórico.
- P00–P01 normalizan 322 registros; sin eso no existe conteo canónico definitivo. EDH-91 no cumple aún definición de terminado de implementación.

## Pruebas prioritarias
Doble primera publicación, category deactivate vs publish, recomendar vs retire, CONFIRMED vs retire, upload vs publish, limpieza vs nueva referencia, digest/runtime incompatible, idempotencia commit ambiguo, salida inválida, RabbitMQ duplicado, Keycloak y UI accesible.
