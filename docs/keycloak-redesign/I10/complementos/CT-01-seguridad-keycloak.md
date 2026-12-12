# CT-01 — Seguridad Keycloak y contratos compartidos

> **I10-R09-C — CANDIDATO PARA REVISIÓN; NO PUBLICADO NI CERTIFICADO.**
> Fuente primaria: F5-P09-A (EDH-59, EDH-82–92 y anexos), descripciones candidatas I10-R09-B y decisiones aprobadas I10 R01–R09-A. Las precisiones nuevas están identificadas como propuesta o pendiente.
> **Prevalencia:** decisiones I02/I05/I07/I09/I10 aprobadas y propietario de cada contrato frente a narrativas históricas BFF/Session. No se autoriza migración ni despliegue.

Aplica EDH-82–92 donde se muta/consulta recurso. JWT Bearer validado por `tpp_security`: JWKS, issuer, audiencia `tpp-api`, cliente autorizado, vigencia y `sub` opaco. Para owner se exige `models.manage` + owner exacto; moderación `models.moderate` separada; servicio técnico con identidad y audiencia propias, nunca JWT del usuario. 401 ausente/inválido, 403 permiso, 404 ajeno/no visible según contrato; ErrorResponse y W3C `X-Trace-Id` de I02; nulabilidad del campo sigue pendiente. No BFF autónomo, Session API, cookies/touch, `X-Internal-Context` ni headers de identidad arbitraria. Contratos públicos A01 candidatos pendientes de control normativo.
