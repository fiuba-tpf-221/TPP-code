# Rediseño Keycloak — control de continuidad

Fecha: 2026-12-10. Incremento I01 (F5-P01/P02), EDH-21 y EDH-22.
Rama exclusiva: redisenio-keycloak. Base original: fca5e002736dfa2e3768f58808d90348f182748d (integracion-frontend-monitoring).
Decisiones I01-D01–D10 aprobadas: EDH-21 referencia arquitectónica global; EDH-22 configuración Keycloak; preservar claves e historial; ocho permisos tpp-api; administrador protegido, otros roles modificables; Keycloak 22.0.1 referencia local; anexos objetivo no activos; privilegios técnicos y 35 pruebas pendientes; seguridad común I02; continuidad en este directorio.

## Estado
Los once anexos son copias byte a byte de F5-P01 y F5-P02. JSON y sintaxis Bash verificados; no se ha ejecutado Keycloak ni los scripts contra una instancia. No se modifica realm operativo, Compose, Nginx, frontend ni backend. Los anexos son diseño objetivo, no documentación del estado ejecutable.
Jira: [EDH-21](https://fiuba-tpf-221.atlassian.net/browse/EDH-21), [EDH-22](https://fiuba-tpf-221.atlassian.net/browse/EDH-22). Descripciones y títulos actualizados y releídos el 2026-12-10; EDH-21 conserva 34 vínculos y EDH-22 conserva 11, ambos Backlog. Los once adjuntos nuevos coinciden por nombre y tamaño en bytes con los blobs Git; hash de bytes descargados de Jira no certificado. Adjuntos históricos conservados y declarados no normativos. Las dos tarjetas referencian anexos en commit 76dfaedba8a5d887409249e84ca2057a05d7af1a. Cierre documental I01 con salvedad de verificación binaria; no cierre de implementación.
Adjuntos históricos: diagrama anterior de EDH-21 y EDH-22-openapi-authentication.yaml no normativos para el rediseño; conservar historial.

## Gates de implementación
No aplicar ni importar en realm existente. El configurador requiere clientes ya creados, no es migrador; puede modificar settings antes de detectar clientes ausentes. Preparar migración segura y respaldo antes de aplicar. Certificar rutas internas /auth frente a proxy real, issuer, regex, direct grants, tema, roles, privilegios de tpp-admin (sin realm-admin ni manage-realm automáticos), versión reproducible del inicializador y funcionamiento sin dependencia Redis. 35 pruebas KC pendientes.
Monitoring actualmente omite issuer/audience y usa realm role: corregir coordinadamente en I02 con tpp_security y audiencia tpp-api. Verificar backend efectivo, contratos y errores, y dependencias de tarjetas EDH-23/24/25/38/40 y pruebas vinculadas; no cancelar tareas ni modificar otras tarjetas en I01.

## Próximo paso
I01: cierre documental registrado, sin activar configuración. I02 (F5-P03, seguridad común): cierre documental registrado. Próximo I03 usuarios, I04 roles, I05 frontend, I06 auditoría, I07 infraestructura, I08 categorías, I09 modelos/versiones, I10 publicador, I11 catálogo, I12 favoritos, I13 rating, I14 integración catálogo, I15 inferencias, I16 métricas, I17 conciliación final. No realizar merge sin autorización.

## I02 — Seguridad común (cierre documental)

Fecha: 2026-12-10. I02-D01 a D07 aprobadas: biblioteca tpp_security, JWT/JWKS estricto, eliminar cookie/contexto BFF, permisos tpp-api, W3C con tpp_observability, actores técnicos separados, actualizar EDH-43. Contratos originales conservados por hash Git; anexos complementarios en I02. Publicación de cinco anexos en commit 87a29bdfc844982ff94d943840303be4392814fb. Descripciones y títulos EDH-25/38/43 actualizados y releídos; 30/32/9 vínculos conservados, Backlog sin cambios. Anexo histórico EDH-25-openapi.yaml no normativo.

Adjuntos Jira verificados el 2026-12-10 por nombre y tamaño frente a los blobs publicados: EDH-25 contiene 01-security-common.openapi.yaml (9125 bytes), 02-access-token.schema.json (2035), 03-secuencia-jwt-jwks.mmd (976), 04-integracion-tpp-security.md (3471); EDH-43 contiene 05-matriz-pruebas-seguridad.csv (2985). EDH-38 referencia los contratos compartidos versionados, sin adjuntos duplicados. Esta distribución de cinco adjuntos distintos reemplaza la propuesta anterior de doce copias. Las tres descripciones referencian el commit de publicación. Verificación binaria de adjuntos descargados de Jira no certificada. Cierre documental con esa salvedad; no cierre de implementación.

Pendientes técnicos: implementar tpp_security e integración con backend y Monitoring; asegurar W3C traceId no nulo aun con exportación deshabilitada; 38 escenarios sin ejecución; certificación OpenAPI completa, revisión de seguridad de dependencias y activación coordinada con realm/frontend/proxy. Mantener gates I01 y conciliación de tareas históricas en los incrementos pertinentes. No modificar runtime ni fusionar ramas en este cierre.

Próximo incremento I03 (F5-P04): gestión de usuarios. Recuperar contratos de usuarios disponibles en paquetes posteriores, conciliar con EDH-21/22/25/38, Jira y código, y conservar decisiones I01/I02. No reabrir incrementos cerrados salvo incompatibilidad demostrada.
