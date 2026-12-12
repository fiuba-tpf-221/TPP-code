# A07 — Almacenamiento privado de entradas, salidas y parciales
**Propietario EDH-114**; EDH-115/117/126/127/166. I15-D27–28, D63–68, D83–85. Candidato R3. [A01](A01-inferences-public.openapi.yaml), [A02](A02-inferences-internal.openapi.yaml), [A04](A04-persistencia-migraciones.md), [I10 A04](../../I10/anexos/A04-artefactos-reconciliacion.md).

## Propiedad y modelo
MinIO/S3 privado existente I07; inventariar bucket/ACL/versionado/encryption y credenciales, no crear bucket público, servicio adicional ni compartir acceso de catálogo/usuario por defecto. Backend de Inferencias propietario de input/output; Catálogo propietario de artefacto ML, access por autorización CONFIRMED. PostgreSQL guarda referencia, SHA-256 real, byte_size, MIME físico, descriptor saneado, tipo lógico, estado de referencia. Binarios/contenidos completos no van a SQL/Outbox/telemetría. Claves finales opacas, únicas y no reutilizadas. Hash real de bytes, ETag no demuestra SHA-256. Limitar tamaño, MIME, dimensiones, parsing CSV/imagen, recursos de descompresión y malware según política certificada; no asumir límite 500 MB de upload de artefactos de modelo como límite de input de inferencia. Configurar y validar límites por modalidad, Nginx/backend/storage coherentes; 413/415 para transporte, no generar intento formal por solicitud que no llegó a dominio. No interpolar nombres recibidos como ruta física.

## Ingesta y asociación durable
1. Autenticar, autorizar y validar metadata/formato de transporte y origen si repetición; staging por intento con clave opaca, sin lock SQL durante transferencia. Streaming CSV, TEXT, imagen y formulario estructurado en representación recibida y registrada; conservar entrada formal inválida si recibida para RECHAZADA. Calcular hash/tamaño y comprobar objeto terminado; no usar MIME como autoridad científica. Rechazar objetos incompletos y verificar checksum/tamaño desde almacenamiento.
2. Promover/copy a clave definitiva inmutable exclusiva del dueño antes de persistir referencia (o prueba equivalente de versión inmutable). Si el worker tiene PUT de staging, no debe poder sobrescribir final; no confundir verificación previa de una clave mutable con integridad final. Verificar bytes después de promoción, conservar obligación/referencia recuperable. No exposición pública de clave ni de objeto sin autorización. El claim A02 puede emitir capacidades temporales internas GET INPUT, GET artefacto ML mediado por Inferencias conforme A03/A06 (PR16) y PUT staging OUTPUT con método, objeto, plazo, maxBytes y vínculo a attempt/fence; expiración no posterior al deadline permitido + margen de cleanup certificado, nunca credencial amplia. Si una URL expiró, no habilitar acceso a otro objeto; resolver como falla técnica o supervisión segura, sin nuevo predict. Implementación de capacidades exige G06/G07; si no se certifica, interfaz local/proxy autorizado equivalente, no fallback público.
3. En transacción corta, revalidar intento/estado/ownership y persistir referencia de input junto a PREPARED/REJECTED_LOCAL o asociación a ejecución al materializar; output final + EXITOSA en mismo commit con eventos. Si commit falla, objeto puede quedar sin referencia, conservar evidencia y reconciliar, no fabricar éxito. `OUTPUT_PARTIAL` únicamente asociado como parcial privado; no descarga de éxito ni vista de output completo. Si una fila comprometida refiere objeto faltante, corrupto o hash divergente, incidente operativo y lectura 503, no cambiar terminal ni devolver archivo sustituto. No reejecutar automáticamente.

## Recuperación por propietario
`GET /api/v1/inferences/{id}/input` y `/download` autentican humano y actor exacto cada vez, 404 indistinguible para ajeno/inexistente. Consultar input original de los cinco estados propios si existe y es recuperable; salida completa exclusivamente EXITOSA. 409 si propio pero contenido no elegible/ausente confirmado según estado; 503 si objeto esperado no verificable. Streaming por backend autorizado (PR09), `Content-Type` real seguro, CSV/TXT/IMAGE y JSON original para formulario válido; entrada ilegible formalmente recibida puede entregarse como descarga binaria segura según contrato de input, no ejecutar ni renderizar contenido activo. Nombre saneado y Content-Disposition attachment cuando archivo; impedir path traversal, CRLF, HTML ejecutable o URL pública. No cache compartido; Cache-Control no-store para datos privados; no usar link directo no autorizado ni credenciales del usuario hacia MinIO. Si se implementa alternativa firmada pública, requiere aprobación/compatibilidad del contrato y gate, no definida como predeterminada. Moderación no recupera archivos ajenos.

Repetición: GET rerun-context sólo con permiso + propietario + EXITOSA/FALLIDA + modelo/versión elegible; verificar objeto y hash, emitir token opaco temporal vinculado a issuer/sub, origen, artifactId/hash/tamaño, modelId/versionId y alcance exclusivo de input repetido; expiración configurable, no logs ni almacenamiento persistente alternativo frontend. Exigir originExecutionId en la rama canónica de POST con token (PR15). Revalidar al POST, token de otro actor/alterado/expirado -> error protegido sin aceptación. Replay de una intención ya durable con misma huella se recupera según A05 sin usar token caducado para nuevo acto. Copiar entrada original a clave independiente para nueva ejecución; compartir objeto físico sólo con prueba de retención/exclusión y autorización adicional; diseño por defecto copia. Si reemplaza archivo, nueva referencia; no mutar bytes originales. No emitir token ante corrupción/ausencia.

## Reconciliación y limpieza
Inventario de staging/objetos promovidos y referencias persistentes por propietario. Caso staging parcial o fallo previo a commit: conservar hasta que obligación se resuelva; no borrar objetos en uso por otro intento, referencias de intenciones PREPARED/CONFIRMED, ejecuciones o snapshots históricos. Una doble lectura de referencias no evita TOCTOU. Exclusión durable previa contra nueva referencia, fencing/CAS y obligación de DELETE fuera de lock; si no está certificada, limpieza destructiva automática DESHABILITADA (I10). No TTL ni borrado histórico MVP por retiro. Retención, backup/restore, cifrado, malware, límites, URLs firmadas y política de overwrite/versionado se certifican con EDH-166/G06. Evidencia: hashes, fallo staging→commit, falta objeto referenciado, upload tardío después de fence, dos usuarios, tokens, archivo reemplazado/copias y carrera de GC. No asumir MinIO desplegado con configuración objetivo.

```mermaid
sequenceDiagram
 participant I as Inference API
 participant S as MinIO
 participant P as PostgreSQL
 I->>S: staging y hash real
 I->>S: verificar/promover clave inmutable
 S-->>I: integridad comprobada
 I->>P: CAS + referencia + estado + eventos
 alt Commit confirmado
 P-->>I: referencia durable
 else Commit fallido o incierto
 Note over I,S: conservar objeto y reconciliar sin borrado ciego
 I->>P: recuperar referencia por identidad de intento
 end
```

## Secuencia de recuperación protegida (SEC-08; EDH-123 detalle y artefactos)
```mermaid
sequenceDiagram
 participant R as React
 participant I as Inferencias
 participant P as Persistencia propietaria
 participant S as MinIO privado
 R->>I: GET input o download con JWT
 I->>P: Consultar ejecución por id y actor exacto
 alt Ajena o inexistente
 I-->>R: 404 sin información
 else Propia
 I->>I: Verificar estado EXITOSA para download
 I->>S: Leer referencia autorizada y verificar integridad
 alt Archivo autorizado e íntegro
 I-->>R: Streaming protegido y no-store
 else Prohibido o ausente/corrupto
 I-->>R: Error tipado sin clave física
 end
 end
```

