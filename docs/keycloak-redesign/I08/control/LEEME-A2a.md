# I08-R08-A.2a — candidato para revisión
Seis anexos normativos candidatos, no publicados. Colocar I08 junto a I02 en docs/keycloak-redesign para resolver referencias externas; I02 no se copia ni modifica. Fuentes históricas: F5-P09-A_Categorias_descripciones_y_anexos.zip, OpenAPI BFF/interno, SQL, EDH-71/74. Fuente normativa I02/01 blob 146f1eca483c8dc40f179a6199f5f74c09935633, I02/02 13906f96858b59ec0dc88902243edbdca7e8097b, I07/07 e4638859e7ba1adbe1e9ed33a9cd4b0adf368a50, I07/09 3908b4510da75ea08cd5d2b684ce56189df94d25, consultadas en GitHub.

A01/A02: EDH-68; A03/A04: EDH-74; A05: EDH-71; A06: EDH-68. No adjuntar controles a Jira.

Precisiones de materialización: White_Space explícito 25 code points; ICU und determinista candidato, nombre físico category_name_ci; timestamps no decrecientes mediante máximo de reloj y valor bloqueado; Location interno sólo si hay HTTP; error 500 no presupone rollback. La descripción integral posterior deberá incluir gates de ACL, migración y auditoría.

No ejecutar SQL. V1 parcial; no pruebas especializadas/runtime. A07–A15 no incluidos. No hay publicación ni modificaciones Jira.
