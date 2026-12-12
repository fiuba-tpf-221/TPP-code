# A07 — Dependencias, gates y condiciones de habilitación

**Propietario:** EDH-130. I12-D35–D38. Alcance: US-19/EDH-64, EDH-130–136, sin nuevas tareas. Documento para aprobación global R4; no publicado ni certificado. Fuente de continuidad: [CONTROL.md](../../CONTROL.md) y [I11 A07](../../I11/anexos/A07-dependencias-gates.md). Preservar íntegramente las salvedades de I01–I11 y sus propietarios. Cero nuevos Blocks. No modificar código, infraestructura, migraciones, realm ni estados Jira.

## 1. Responsabilidades e integración

| Dueño | Resultado propio | Dependencias/condición de cierre |
|---|---|---|
| EDH-64 | US-19, 20 CA y T-4/T-14 de EDH-56 | EDH-130–136, CAT-02 e integración I11 |
| EDH-130 | Diseño integral, 7 anexos por dueño único | I02/I05/I06/I07/I08/I09/I10/I11, propietarios y gates |
| EDH-131 | Persistencia, migración, ACL y repositorio | EDH-75/76, EDH-163, preflight EDH-83/95, mapping aprobado |
| EDH-132 | Mutaciones, locks, estado confirmado, Outbox | EDH-131/71/79/88/92; EDH-93/35/36 y A04 |
| EDH-133 | Consultas set-based y agregados locales | EDH-131, EDH-104/105/106, I11 A02/A03 |
| EDH-134 | Router público, tpp_security, DTO/errores | EDH-132/133, EDH-25/38/106/107/164, I02, A01 |
| EDH-135 | Estrella/contador y control de sesión | EDH-134, EDH-108/109/110/158, I05/I11 |
| EDH-136 | Pruebas y evidencia de integración | EDH-131–135, EDH-111/93/36/71, gates I12 |

Desarrollar contratos/fixtures y pruebas en paralelo; mocks sólo para pruebas, nunca evidencia de integración. EDH-136 no bloquea el inicio de EDH-111 ni viceversa; cierre de ambas con propietarios integrados. EDH-71 y EDH-79/88/92 comparten protocolo real de locks, no nuevo servicio. EDH-94/95 mantienen contratos y persistencia INPUT/OUTPUT, EDH-112 aceptación/inferencia; no modificar CONFIRMED ni inventar rutas. EDH-137/144 futuras integraciones no son dependencias de mutación favorita aislada; no atribuir sus gates certificados. Se mantiene requisito I11 de ranking y métricas completas cuando corresponda. EDH-163 conserva cadena de migraciones, roles y restauración; no migración real aquí.

## 2. Traspasos normativos transversales (sin reescribir otros incrementos)

- EDH-104/105/106/107/108/109/110/111: integrar sólo las capacidades A05, desde repositorio EDH-133 y control EDH-135, y dos operaciones A01 en router modular. I11 A01 y CatalogPage no se reescriben. CAT-02 queda resuelto en especificación, G04 abierto. No leer UUID legado, no alterar filtros/rank/page de I11, no repetir estado por otro endpoint. Los contratos existentes ya asignan EDH-130/133/135 como propietarios.
- EDH-93/35/36, EDH-11/33/34 y pruebas EDH-51/52/54: A04 es extensión normativa de registro de eventos/proyección (dos variantes), no copia de sus contratos. Incorporar rama Favoritos y registro eventType/action/entidad a dispatch del productor/consumidor y DTO, filtros/opciones, UI de auditoría protegida audit.view. No reemplazar contratos I06/I08/I09 ni eventos de I10 u otros dominios ya integrados. Confirmar matriz efectiva de variantes, referencias y compatibilidad antes de habilitar; A04 reutiliza unión I09 (16 tipos conocidos) y dos nuevos, no declara catálogo global exhaustivo de eventos I10 ni futuros incrementos. Si se constata una variante desplegada incompatible, bloquear activación y conciliar con owner, no cambiar silenciosamente schemaVersion ni reinterpretar eventos persistidos. Proyección usa A04 `#/$defs/AuditReadRegistryI12`; conservar DTO y endpoints/semántica I06/I09. Para este incremento `MODEL_FAVORITE` identifica ciclo, reference.models identifica modelo; action igual a eventType. Filtros por actor exacto y tipo/acción; no introducir filtros/permissions ajenos. No duplicar outbox/publisher/DLQ/consumer ni tabla auditdb; validar constraints reales (VARCHAR objetivo), grants, rutas y read projection. Preservar salvedad I09 de equivalencia íntegra EDH-36/11/154; no reabrir sus tarjetas ni corregirlas por inferencia. No habilitar mutaciones hasta cadena certificada.
- EDH-25/38/158: referencias directas I02/I05, sin cambios a seguridad común, Keycloak, frontend global o infraestructura. EDH-76/163/83/95 y EDH-71 mantienen responsabilidad de esquema, locks y datos. Los traspasos están en A02–A05/A07, no complementos externos independientes ni descripciones nuevas de otros incrementos.

## 3. Relaciones de Jira

Lectura directa de ocho extremos el 12/12/2026: 33 relaciones únicas, 26 Relates y 7 Blocks. Conservar todos los IDs existentes. Blocks históricos: EDH-75→131 (10483), 131→132 (10484), 131→133 (10485), 71→132 (10486), 132→134 (10487), 133→134 (10488), 134→135 (10489). Ninguna arista nueva de tipo Block. Gate no equivale a bloqueo Jira. Relates existentes EDH-131–136 con EDH-64/130; EDH-130↔103, EDH-133↔104/105, EDH-134↔106/107, EDH-135↔108/109/110, EDH-136↔111/93/132/133/134/135. No duplicar; inventario detallado en expediente local.

| Par propuesto (Relates) | Justificación | Estado |
|---|---|---|
| EDH-131 ↔ EDH-76 | DDL y FK de modelos propietarios I09 | Ausente en lectura 12/12/2026 |
| EDH-131 ↔ EDH-163 | Migración, roles, ACL y recuperación I07 | Ausente en lectura 12/12/2026 |
| EDH-132 ↔ EDH-79 | Retiro de modelo y preservación FK/ciclos | Ausente en lectura 12/12/2026 |
| EDH-132 ↔ EDH-88 | Publicación y elegibilidad bajo locks compartidos | Ausente en lectura 12/12/2026 |
| EDH-132 ↔ EDH-92 | Retiro de versión y pérdida de elegibilidad | Ausente en lectura 12/12/2026 |
| EDH-132 ↔ EDH-93 | Inserción Outbox, contrato productor y publisher | Ausente en lectura 12/12/2026 |
| EDH-132 ↔ EDH-36 | Validación, deduplicación y proyección auditoría | Ausente en lectura 12/12/2026 |
| EDH-130 ↔ EDH-11 | Registro de acciones/entidad y consulta auditoría | Ausente en lectura 12/12/2026 |
| EDH-134 ↔ EDH-25 | JWT/Principal y seguridad común | Ausente en lectura 12/12/2026 |
| EDH-134 ↔ EDH-38 | ErrorResponse, headers y W3C | Ausente en lectura 12/12/2026 |
| EDH-135 ↔ EDH-158 | httpClient, sesión y aislamiento React | Ausente en lectura 12/12/2026 |
| EDH-136 ↔ EDH-131 | Pruebas migración/persistencia, coordinación sin bloqueo | Ausente en lectura 12/12/2026 |

Estos 12 pares no estaban presentes en los extremos I12 leídos. Los externos existen y están Backlog. En R5-P4 reconsultar par por par, crear sólo ausentes con autorización y releer IDs. Verificación localizada, no certificación global del grafo. No modificar relaciones existentes, estados, responsables ni prioridades.

## 4. Gates (0/8 certificados)

| Gate | Criterio verificable y evidencia exigida | Propietarios | Estado |
|---|---|---|---|
| I12-G01 | Keycloak real, issuer/aud/azp/firma/exp/JWKS y actor humano, W3C no nulo, Nginx/router, dos operaciones, sin cookies/contexto BFF, errores, ausencia suplantación y permiso extra; contrato 3.1 formal y pruebas negativas | EDH-134/25/38/22/164 | OPEN |
| I12-G02 | Preflight de instalación, inventario de todos los ciclos/identidades/namespace, mapping aprobado y sin colisiones, backup/restore, backfill por id y campos, cutover sin consumidores incompatibles, rollback seguro y preservación histórica | EDH-131/163 | OPEN |
| I12-G03 | PostgreSQL real, DDL/ACL/roles por login, C/UTF8/subject indexable, constraints/FK/índices, Alembic y planes, ausencia DELETE/TRUNCATE y grants indebidos, no cascade/trigger | EDH-131/163/76 | OPEN |
| I12-G04 | EDH-71 real, publicación/retiro en ambos órdenes, modelo/categorías/versión, lock par/vectores/colisiones, 3 intentos y errores tipados, state+count antes de commit, resultado incierto sin replay, sin IO bajo locks | EDH-132/71/79/88/92 | OPEN |
| I12-G05 | Registro compatible de todos los tipos efectivos, A04 semántica/schema/read, atomicidad Outbox, claim/confirm/return, reentrega/dedup hash/contradicción y proyección/consulta audit.view; sanitización real, no eventos no-op | EDH-132/93/35/36/11 | OPEN |
| I12-G06 | Consultas locales reales, datos completos por actor, conteo cero vs unknown, onlyFavorites antes de ranking/total/page, ranking global y revalidación I11, no N+1, contratos EDH-104/105 | EDH-133/104/105/106 | OPEN |
| I12-G07 | React real I05/I11/158, listado/detalle/onlyFavorites, una mutación en vuelo, no optimismo/replay, incertidumbre, 401/403/409/503, generación de sesión y accesibilidad | EDH-135/108/109/110/158 | OPEN |
| I12-G08 | A06 con expected/actual y evidencia CI, PostgreSQL/Keycloak/RabbitMQ/E2E reales, pruebas formales OpenAPI, JSON schemas y variantes previas, Mermaid/browser y accesibilidad, integración EDH-111, EXPLAIN y mediciones 100/1000/10000; defectos registrados | EDH-136/111 | OPEN |

**Habilitación:** no usar persistencia UUID incompatible o mapeo sin certificar. Lecturas personalizadas y ranking favoritos requieren G01–G03/G06 y prerrequisitos de lectura I11; mutaciones requieren G01–G05 y condiciones de consistencia/readback G06 aplicables; interfaz de favoritos requiere G07 además de capacidades backend certificadas. Integración plena exige G08. G02 bloquea todo acceso funcional de favoritos hasta resolver identidades; el catálogo base sólo puede seguir si I11 permite degradación decorativa explícita null+FAVORITES con sus gates base certificados, jamás filtro/ranking parcial. No certificar I11-G04 sólo por cerrar I12 documentalmente; requiere evidencias de migración, ACL, estado por usuario, conteo, ranking/onlyFavorites y frontend de I12. La ejecución de favoritos aislada no depende de certificar rating o métricas externas; para catálogo integral respetar I11-G05/G06/G07/G08 y gates propietarios. I11-G04 y todos I12 permanecen OPEN.

## 5. Trazabilidad y salvedades

A06: 132 registros = 20 CA funcionales + 48 CA técnicos + 36 escenarios originales + 10 adicionales históricos + 18 controles I12, todos PENDIENTE. Solapamientos y mapeo individual, no 132 tests independientes. Las adaptaciones CA-25/27/28/31 y P22/P23/P31/P43 preservan intención, retiran la arquitectura obsoleta y adoptan contratos aprobados; 2 rutas internas retiradas, no duplicación. EDH-136 conserva matriz de casos históricos, amplia cobertura de identidad, schema, seguridad, concurrency, auditoría y UI. Fixtures y validación estática no son ejecución. Conservar IDs y adjuntos originales (EDH-64 imagen 10084, EDH-130 10307–10313) hasta I17; no afirmar igualdad binaria de descargas Jira ni revisión visual del wireframe. GitHub fuente normativa tras R4/R5; no duplicar anexos entre tarjetas. No subir expediente de control, ZIP, scripts o descripciones a adjuntos.

FAV-01: resolución documental de nombres y extensión A04, interoperabilidad G05 pendiente. FAV-02/CAT-02: A02 y D01–D06, implementación G02/G03/I11-G04 pendiente. FAV-03: A03 clave y vectores, PostgreSQL G04 pendiente. FAV-04: gates G01–G08; sin despliegue. FAV-05: 33 relaciones actuales y 12 propuestas, verificar escrituras sólo R5-P4. FAV-06: I02 traceId W3C no nulo para eventos nuevos, no falsificar históricos; runtime G01/G05 pendiente. Salvedades de I09 EDH-36/11/154, I10 artifact_ref, exclusión MinIO, executionManifest, Contract provisional, SDK, QA-P09A-09, 322 registros no normalizados, G01–G07 I10, I11 G01–G08, y todas las de I01–I08 permanecen; no reabrir incrementos ni subsanar por inferencia.
