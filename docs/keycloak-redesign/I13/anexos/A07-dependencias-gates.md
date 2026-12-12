# Dependencias, gates y control de entrega — EDH-137

Base fija `046880d092233dfe2a97e1b3dc947728fd5b0451`; I13-D01–D60 y G01–G08 aprobadas en R2. Candidato a aprobación global R4. Ocho tarjetas EDH-65 y EDH-137–143, Backlog sin transición. Título EDH-142: «Implementación EDH-65 (5/6) – IMP-05 — API pública y frontend». Sin nuevas tarjetas ni Blocks. Preservar seis Blocks históricos 10517–10522 y restantes relaciones. Mantener I01–I12 cerrados documentalmente, sus salvedades y adjuntos históricos hasta I17.

## Propiedad y distribución (un único adjunto normativo por anexo)
| Tarjeta | Anexos propios | Dependencias de consumo |
|---|---|---|
| EDH-137 | A07, A10 | EDH-65/56, EDH-59/61/64, EDH-103, EDH-11/33/34/36 |
| EDH-138 | A02 | EDH-163, I06/08, I07/05–09, EDH-139/141 |
| EDH-139 | A03, A06, A08 | EDH-138, EDH-140, EDH-93/35/36 |
| EDH-140 | ninguno (referencia A03) | EDH-103/106, EDH-62/112, EDH-25/38 |
| EDH-141 | A04 | EDH-105/106, I11 A01–A03, EDH-138 |
| EDH-142 | A01, A05 | EDH-139/140/141, EDH-158, EDH-108/109/110 |
| EDH-143 | A09 | EDH-138–142, EDH-111, EDH-61/64, EDH-62/112, EDH-148 |
| EDH-65 | ninguno (referencias) | US-20, EDH-56 y decisiones T-4/T-7/T-17 |

## Relates para R4 y P4
Verificados por lectura Jira en ambos extremos el 2026-12-12: los ocho pares siguientes están ausentes. Propuesta sujeta a aprobación R4; revalidar antes de escritura P4. No crear si ya existe relación equivalente. EDH-141↔105, EDH-142↔110 y EDH-143↔111 ya existen; preservar. No bloquear recíprocamente EDH-105/141: desarrollo por contrato.

| Par | Motivo |
|---|---|
| EDH-138 ↔ EDH-163 | Migración y ACL |
| EDH-139 ↔ EDH-93 | Patrón y publicación Outbox |
| EDH-139 ↔ EDH-36 | Consumo y deduplicación |
| EDH-140 ↔ EDH-112 | Contrato propietario de intento |
| EDH-140 ↔ EDH-25 | Seguridad y Principal |
| EDH-141 ↔ EDH-25 | S2S batch |
| EDH-142 ↔ EDH-158 | Transporte y sesión |
| EDH-137 ↔ EDH-11 | Proyección y filtros de auditoría |

## Complementos transversales
No se proponen CT externos independientes ni cambios de descripciones de incrementos cerrados: los traspasos a propietarios de auditoría, catálogo, seguridad, infraestructura, transporte y ejecuciones están especificados en A03/A04/A06/A07/A08, con referencias y Relates. La integración de registros y filtros previos permanece como gate G05 e I17; si exige una modificación externa no prevista, solicitar autorización expresa.

## Gates (todos OPEN, no equivalen a implementación)
- I13-G01: JWT/JWKS, issuer/sub, actor técnico rechazado en rutas personales, perfiles caller/audiencia reales y W3C no nulo.
- I13-G02: mapeo histórico inequívoco, colisiones, respaldo, evidencia antes/después, sujetos representables sin coerción.
- I13-G03: DDL/ACL/EXPLAIN, rollback compatible, restore I07, inventario y nombre físico confirmado. Esquema `rating` propuesto, no observado.
- I13-G04: contratos Catalog y Execution reales, I15 adapta intento histórico; visibilidad, estados, no-op, lock, rollback, TOCTOU y errores. No habilitar alta si intento no verificable; no escritura si dependencia indispensable falla.
- I13-G05: extensión audit canónica, registro envelope/lectura y filtros, coexistencia I06–I12 (incluida I10), Outbox atómico, legacy reconciliado, RabbitMQ mandatory/confirm/ruteabilidad, fencing y dedup/hash; no habilitar mutaciones sin variante y consumidor certificados.
- I13-G06: batch exacto, S2S si HTTP, agregados y precisión ranking; I11-G05 OPEN. No habilitar ranking por rating sin cobertura confiable. HTTP remoto denegado hasta perfil efectivo certificado.
- I13-G07: transporte/identidad/sesión, UI no optimista, respuesta outcome y lectura reconciliadora, compatibilidad SDK/cliente, pruebas de dos usuarios.
- I13-G08: ejecución de matriz, contract tests, lint formal OpenAPI 3.1, migración y rollback PostgreSQL, Mermaid render, regresión E2E, carga 100/1000/10000, latencia, errores, no SLA certificado.

## Pendientes históricos RAT-P01–P07 y disposición
| ID histórico | Tratamiento I13 | Gate |
|---|---|---|
| RAT-P01 | Ruta existente de inferencias; subject UUID y `eligible` no obligatorio históricos; EDH-112 describe `hasEligibleAttempt`. I15 concilia campo, respuesta obligatoria y autorización; no endpoint paralelo. | G04 |
| RAT-P02 | Interfaz de disponibilidad/owner/existencia/visibilidad de Catálogo; GET público no basta. Contrato lógico A03, verificar implementación propietaria. | G04 |
| RAT-P03 | Batch local preferido, remoto deny-until-certified; no subject en ruta pública. | G01/G06 |
| RAT-P04 | RATING_CREATED/UPDATED, MODEL_RATING, productor `rating` y schemaVersion 1 según R2; extensión A06 de envelope y lectura, no v2 histórico; coexistencia real pendiente. | G05 |
| RAT-P05 | 403 propietario/sin intento, 409 modelo no disponible, 404 inexistente/no visible; GET eligibility 200 negativo confirmado; A01. | G01/G04 |
| RAT-P06 | Identidad/legacy outbox/DDL/ACL/retención y dispatch, A02/A08. | G02/G03/G05 |
| RAT-P07 | TOCTOU, concurrencia, PostgreSQL, Keycloak, RabbitMQ, OpenAPI, Mermaid, benchmarks y pruebas. | G04–G08 |

## Aceptación y salvedades
A09 contiene 209 registros de trazabilidad: 30 CA funcional, 48 CA técnico, 94 escenario histórico, 13 control histórico, 24 control I13. No son pruebas independientes; las enumeraciones sin identificador histórico se desglosan con ID reconstruido explícito, y se mantienen solapamientos. Los 30 CA funcionales y 48 técnicos conservan texto original en columna `criterio_original`; adaptación en `caso_esperado`. Todos PENDIENTE. EDH-143 registra precondición, fixture, estímulo, esperado/actual, evidencia, versión y resultado por ejecución real. No usar mocks como sustituto de certificación de contratos proveedores. Las fuentes originales se verificaron por CRC 72/72 + 7/7, SHA-256 histórico 71/71, siete anexos iguales entre ZIP y ocho descripciones originales idénticas a Jira. Igualdad binaria de descargas Jira no certificada; wireframe histórico no revisado visualmente. Validación de referencias externas de fuente en control; lint formal y compatibilidad runtime pendientes. No editar código, infraestructura, realm, migraciones operativas ni CONTROL.md. No subir expediente, scripts, ZIP ni descripciones como adjuntos Jira. Mantener todas las salvedades I01–I12; I17 limpieza histórica autorizada por separado.
