# A07 — Dependencias, aceptación y salvedades de cierre I11

**Fuente funcional:** EDH-61; diseño EDH-103; tareas EDH-104–111. Estado: paquete para aprobación documental R4; sin publicar, implementar ni certificar. No modificar Jira/GitHub sin autorización expresa en R5. Salvedades de I01–I10 permanecen.

## 1. Ownership y dependencias de implementación

| Tarjeta | Resultado propio | Requiere para integración/cierre |
|---|---|---|
| EDH-61 | US-16, 29 CA y T-1/T-4/T-5/T-6/T-8/T-14 | EDH-103–111 |
| EDH-103 | diseño integral y A01–A07 | fuentes I02/I05/I07/I08/I09/I10, contratos propietarios |
| EDH-104 | repositorio y consultas locales | EDH-76/83/95, EDH-133, I07/163 |
| EDH-105 | adaptadores agregados y ranking global | EDH-141 (rating), EDH-148 (métricas); S2S y cobertura |
| EDH-106 | servicios de aplicación y proyecciones | EDH-104/105, EDH-22 identidad, EDH-94/96, EDH-71 |
| EDH-107 | router público y seguridad | EDH-106, EDH-25/38, proxy EDH-164 |
| EDH-108 | CatalogPage/listado | EDH-107/158, EDH-135 estado favorito |
| EDH-109 | detalle y selección | EDH-107/158, EDH-94, I10, EDH-62/112 |
| EDH-110 | integración propietarios | EDH-107/108/109, EDH-130/135, EDH-137/142, EDH-144/149, EDH-112 |
| EDH-111 | pruebas, evidencia CI y rendimiento | EDH-104–110, EDH-136/143/150, gates G01–G08 |

Conservar los siete Blocks históricos verificados: EDH-104→106 (10595), 105→106 (10596), 106→107 (10597), 107→110 (10598), 108→110 (10599), 109→110 (10600), 110→111 (10601). Gates son precondiciones técnicas, no nuevos Blocks. Las interfaces y pruebas pueden prepararse en paralelo con fixtures/mocks sólo de prueba, sin afirmar integración completa. No crear dependencias circulares ni duplicar responsabilidad. No alterar títulos, vínculos históricos, estados, responsables ni adjuntos por este paquete; título de EDH-106/107 requiere autorización explícita junto con publicación Jira si se decide actualizarlo.

## 2. Relaciones propuestas

Leídos los diez extremos I11 en Jira el 12/12/2026. Se preservan todos los vínculos observados; los siguientes pares no estaban presentes. R5 debe reconsultar cada par, crear sólo Relates que aún falten, y releer. Cero Blocks nuevos. No afirmar auditoría global del grafo.

| Par | Justificación | Estado |
|---|---|---|
| EDH-104 ↔ EDH-76 | DDL modelos I09 y consultas | Relates propuesto; ausente en lectura actual del extremo I11 |
| EDH-104 ↔ EDH-83 | DDL versiones y recomendada I10 | Relates propuesto; ausente en lectura actual del extremo I11 |
| EDH-104 ↔ EDH-95 | Persistencia de contratos INPUT/OUTPUT | Relates propuesto; ausente en lectura actual del extremo I11 |
| EDH-106 ↔ EDH-22 | Adaptador de identidad Keycloak y privilegios | Relates propuesto; ausente en lectura actual del extremo I11 |
| EDH-107 ↔ EDH-25 | Seguridad y Principal | Relates propuesto; ausente en lectura actual del extremo I11 |
| EDH-107 ↔ EDH-38 | Errores comunes y W3C | Relates propuesto; ausente en lectura actual del extremo I11 |
| EDH-108 ↔ EDH-158 | Integración httpClient y sesión | Relates propuesto; ausente en lectura actual del extremo I11 |
| EDH-109 ↔ EDH-158 | Integración httpClient y selección | Relates propuesto; ausente en lectura actual del extremo I11 |
| EDH-110 ↔ EDH-112 | Selección de versión y aceptación durable | Relates propuesto; ausente en lectura actual del extremo I11 |
| EDH-111 ↔ EDH-143 | Regresión de rating | Relates propuesto; ausente en lectura actual del extremo I11 |
| EDH-111 ↔ EDH-150 | Regresión de métricas | Relates propuesto; ausente en lectura actual del extremo I11 |

No crear tarjetas nuevas. No modificar en I11 los diseños de favoritos/rating/métricas/inferencias, ni seguridad global, ni infraestructura. Los traspasos indispensables quedan expresados en A02–A04 y esta matriz; EDH-158 ya provee transporte reutilizable. No se requieren complementos independientes externos adicionales: referenciar I11 desde propietarios cuando se concilien sus incrementos, sin duplicar anexos ni sustituir sus descripciones. En R5 sólo las diez descripciones I11 (y títulos EDH-106/107 si se autorizan), relaciones aprobadas, anexos y CONTROL.md. No cerrar funcionalmente ni cambiar estados Jira.

## 3. Gates de certificación (0 certificados)

| Gate | Alcance | Dueños y evidencia obligatoria | Estado |
|---|---|---|---|
| I11-G01 | Seguridad/entrada | EDH-22/25/38/107/158/164: JWT/JWKS/issuer/aud/azp/typ, actor humano, W3C no nulo, allowlist, ausencia de rutas internas duplicadas, respuesta 400/401/404/500/503, prueba Keycloak+proxy+router real | OPEN |
| I11-G02 | SQL y contratos | EDH-76/83/94/95/104/106/163: DDL/ACL/migración real, ICU, FK, snapshot, filtros, DTO, schemas EDH-94/96 y semántica de publicación, no nuevas tablas/índices | OPEN |
| I11-G03 | Identidad | EDH-22/106: resolución exacta issuer+sub histórico, autorización mínima, fallback sólo ante ausencia confirmada, 503 técnico, deduplicación y latencia, sin acceso DB Keycloak | OPEN |
| I11-G04 | Favoritos | EDH-130/131/133/134/135/136: migrar identidad UUID histórica a subject opaco según propietario, conservar relaciones, ACL, estado por usuario, conteos y onlyFavorites/ranking global, no acceso si esquema no compatible, contrato real | OPEN |
| I11-G05 | Rating | EDH-137/141/142/143: batch completo, media no redondeada, identidad técnica/audiencia/permiso, sin ratings vs indisponible, regresión | OPEN |
| I11-G06 | Métricas públicas | EDH-144/148/149/150: batch, READY, cobertura/lag/agua de corte y proyección de versiones vigentes, identidad técnica/audiencia/permiso, sin cero desconocido ni ranking parcial | OPEN |
| I11-G07 | Consistencia y retiro | EDH-71/79/88/92/104/106/112/151: concurrencia PostgreSQL y revalidación, única recomputación, no revelar datos detectados retirados, precedencia durable CONFIRMED preservada; sin nuevos locks de escritura GET | OPEN |
| I11-G08 | Aceptación/frontend/rendimiento | EDH-108/109/110/111: OpenAPI 3.1 formal y refs transitivas, Mermaid, browser/E2E, seguridad y accesibilidad, CI, SQL y benchmarks 100/1000/10000, matriz A06 con evidencia reproducible | OPEN |

Lectura base sólo tras gates G01/G02/G03/G07 y proyección segura. Las capacidades que requieren integraciones se habilitan únicamente tras gate propietario correspondiente; no degradar filtros/rankings obligatorios a resultados parciales ni confundir falla con ausencia. No declarar experiencia completa o aceptación de EDH-61/111 hasta G01–G08 certificados. `predictions.use` y EDH-112 son condiciones de la acción de ejecución, no permiso de lectura. No modificar realm, runtime, migraciones ni infraestructura en este cierre.

## 4. Salvedades de I11 y arrastre

- CAT-01 resuelto normativamente por D05–D08; G03 pendiente de permisos, mapeo histórico y pruebas reales. CAT-02 G04: DDL UUID de favoritos incompatible con subject opaco; no se ha migrado. CAT-03 G05 y CAT-04 G06: rutas históricas y shapes recuperados, seguridad S2S, semántica/coverage y proveedores reales sin certificar. CAT-05 resuelto normativamente por I02 (traceId no nulo), runtime en G01. CAT-06 G03, CAT-07 G02/G07/G08: no ejecución.
- I10 CT-04: contrato `Contract` provisional no normativo para I11; definición EDH-94/96 versionada obligatoria para publicación/consumo. El envelope de I11 es proyección, no reemplaza el schema semántico. No certificada equivalencia integral de SDK/consumidores ni compatibilidad histórica de todos los contratos publicados. Mantener gates I10 G01–G07 (0/7 certificados), artefactos, limpieza durable, manifiestos, rollout expand/migrate/restrict y precedencia EDH-112. No cerrar CR/INC ni QA-P09A-09 ni normalización 322 registros de I10.
- I09 gates de persistencia, ICU, concurrencia y equivalencia EDH-36/11/154, I08 consulta real de categorías, I07 bootstrap/grants/restore, I02 e I05 autenticación/transportes/trace, I06 cadena auditoría, demás salvedades de CONTROL.md vigentes. No corregir por inferencia adjuntos históricos ni merge. No usar pruebas de I11 para certificar aceptación histórica de incrementos anteriores.
- A06 distingue 29 CA funcionales + 80 CA técnicos (109 identificadores) de 46 escenarios históricos de matriz y 14 controles I11. Son 169 registros de trazabilidad, **no 169 pruebas independientes ejecutadas**: hay solapamientos. Todos PENDIENTE_EJECUCION. Cotejo de numeración y contenidos es documental. Los objetivos p95 son experimentales, no SLA.
- Se verificó la fuente ZIP, CRC, 30 SHA-256, blob Git y huellas de descripciones originales Jira, y metadata de seis adjuntos históricos (cinco EDH-103 + imagen EDH-61). No igualdad binaria de descargas Jira. No se revisó visualmente la imagen histórica de EDH-61; se preserva. No se certificaron PostgreSQL, Keycloak, RabbitMQ, MinIO, CI, frontend, Mermaid render ni benchmarks. No afirmar verificación formal OpenAPI si sólo parseo/refs/metaschema local. Ver control/validacion.md.

## 5. Distribución sin duplicados y cierre R5

| Propietario de adjunto nuevo | Archivo(s) |
|---|---|
| EDH-103 | A01, A03, A05, A07 |
| EDH-104 | A02 |
| EDH-108 | A04 |
| EDH-111 | A06 |

Siete anexos distintos, siete asignaciones Jira. Las otras tarjetas referencian archivos normativos de GitHub; no subir descripciones, expediente, ZIP o manifiesto como adjuntos. Preservar cinco adjuntos históricos de EDH-103 e imagen EDH-61; declarar las especificaciones previas no normativas ante contradicción, sin eliminación hasta I17. R5: publicar sólo `publicacion/` bajo `docs/keycloak-redesign/I11/` en `redisenio-keycloak`, verificar blob SHA y SHA-256 contra control, y ningún cambio fuera del alcance. Reemplazar enlaces relativos de Jira por enlaces al commit fijo, no reescribir bytes Git; releer y cotejar texto normalizado. Crear únicamente Relates faltantes aprobados. Preparar paquetes por tarjeta, responsable carga manual, releer metadata por nombre/tamaño/ID y verificar hash binario si disponible, registrar salvedad si no. Actualizar CONTROL.md sólo tras R5 y autorización expresa; cierre documental con gates y salvedades, sin implementación, despliegue ni merge.
