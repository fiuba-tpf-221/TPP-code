# Convenciones de integración I06 — candidato R06

Complementa los 19 anexos P07 conciliados. No es código ejecutable ni migración. Las definiciones nuevas requieren aprobación; los contratos I01–I05 prevalecen. Las variantes ML quedan fuera hasta su incremento. No confundir las pruebas de vectores con certificación runtime.

## 1. Canonicalización TPP-CANON-v1

Aplicar validaciones de contrato y normalización de negocio I03/I04 primero. EDH-27/28: trim y colapso de espacios en nombre/apellido, email de alta trim/lowercase. EDH-30: nombre de rol trim/colapso, descripción trim; conservar capitalización del nombre para fingerprint, usar lowercase Unicode independiente de locale para clave de unicidad (propuesta a certificar con proveedor). Los conjuntos roleIds, permissionIds y permissionCodes cuando correspondan se ordenan por bytes UTF-8 de cada ID; duplicados de entrada se rechazan según los DTO. No normalizar opacos, texto libre ni Unicode adicionalmente. Para interoperabilidad, las operaciones de normalización de negocio deben implementarse en una función compartida, no replicadas por servicio. No consultar el estado mutable del proveedor para construir el fingerprint.

Perfil JSON: objetos con claves únicas (rechazar duplicadas durante parseo, antes de perder información); claves ordenadas lexicográficamente por bytes UTF-8 sin signo; strings de escalares Unicode válidos, sin BOM, sin normalización NFC/NFD; rechazar surrogate aislado. Escape `"`, `\` y controles U+0000–001F según JSON: `\b`, `\t`, `\n`, `\f`, `\r`, y para los restantes `\u00xx` minúscula. No escapar `/`, ni otros caracteres Unicode. Sin espacios estructurales, sin salto final. Booleanos y null literales; números exclusivamente enteros exactos en [-9007199254740991, 9007199254740991], base diez, sin ceros iniciales ni signo positivo, -0 se representa 0; rechazar fracciones y no finitos en estas variantes. En arrays preservar orden salvo conjuntos normalizados de manera explícita. Esta convención propia no se presenta como implementación de RFC 8785. Nuevas variantes numéricas ML deben versionarse antes de utilizarse.

Hash = SHA-256(bytes UTF-8 de dominio + byte NUL 0x00 + bytes UTF-8 de JSON canónico), hex minúscula 64 posiciones. Dominios versionados `TPP-FP-v1`, `TPP-EVENT-v1`, `TPP-LOCK-v1`. No cambiar algoritmos bajo la misma versión; una evolución debe considerar idempotencia y registros existentes.

### Fingerprint de intención

Objeto exacto `operationType`, `targetId`, `data`. Alta: targetId=null, data incluye datos de alta validados; modificación/baja/reactivación/reset/eliminación: targetId es el ID opaco de ruta. Para operación sin body, data={}. El alta no incluye el ID futuro generado por Keycloak. Resolver campos opcionales únicamente según el contrato vigente; ausencia y null no se equiparan sin regla explícita. No incluir actor (ya está en clave de unicidad), idempotencyKey, timestamps, traceId, contraseña, ni resultados. Aplicar autorización antes de buscar idempotencia, comparar intención antes de validar transición mutable; 409 IDEMPOTENCY_CONFLICT o OPERATION_IN_PROGRESS según contrato. No-op confirmado sin evento de modificación según EDH-28/30.

### Hash del evento

Envelope completo (03 y variante 04); conservar exactamente valores validados, incluidas cadenas temporales, UUID y orden de arrays ya emitidos. No volver a normalizar el envelope después de emitirlo. La deduplicación compara hash persistido contra hash del envelope válido recibido. Cambios de transporte, recordedAt o presentación no forman parte del hash; no intentar reconstruir envelope desde columnas de auditoría. No es una firma digital.

## 2. Locks

Codificar recurso como array JSON con namespace explícito: ["user",issuer,id], ["email",emailNormalizado], ["role-name",nombreNormalizadoParaUnicidad], ["role",id]. El ámbito de email y roles presupone el único realm objetivo I01; no extender a multirealm sin nueva definición. Calcular hash TPP-LOCK-v1, tomar primeros 8 bytes e interpretar como entero signed int64 big-endian; utilizar familia de un bigint de PostgreSQL, sin mezclar con la variante de dos int32. Ordenar y deduplicar claves numéricas antes de adquirir. Una colisión implica exclusión adicional (no equivale a identidad de recurso); las revalidaciones siempre usan identidad original. Conexión dedicada, try-lock repetido con deadline monotónico total 5s configurable para todos los recursos y readquisiciones; liberar adquiridos al vencer y responder RESOURCE_BUSY. No mezclar locks de sesión con locks transaccionales. Pérdida de conexión detiene nuevas escrituras; claim_version solo protege confirmación local. No se garantiza exclusión frente a consola externa. 

### Barrera durable ante pérdida de conexión (nueva propuesta R06, requiere aprobación)

Los advisory locks desaparecen al perder la sesión PostgreSQL, pero Keycloak puede seguir ejecutando una solicitud anterior. Por eso, además de la exclusión de sesión, persistir `protected_lock_keys bigint[]` en el registro de la operación antes de enviar el primer efecto externo. Se usan las mismas claves numéricas TPP-LOCK-v1, ordenadas, únicas, sin null; las colisiones se tratan conservadoramente. El conjunto incluye los recursos completos de la operación (para altas, email o nombre normalizado y los roles asociados; para cambios, identidad y recursos anteriores/nuevos según corresponda). Bajo los advisory locks completos, buscar otra operación no terminal con intersección de claves (`protected_lock_keys && :keys`) y devolver `409 RESOURCE_BUSY` si existe. Excluir el mismo operation_id únicamente para su recuperación autorizada; no ejecutar de nuevo la intención incierta. Las solicitudes en PENDING que aún no iniciaron efectos no reservan recursos durables. No permitir dos operaciones concurrentes con claves intersectadas: verificar e instalar la barrera en una transacción local antes de la llamada externa, bajo los locks de sesión; si el commit es incierto, no enviar efecto y recuperar el registro. El ejecutor no puede eliminar una barrera con claim_version obsoleto.

La barrera sobrevive a crash y expiración del claim. Si cambia el conjunto requerido después de un efecto, no iniciar nuevos efectos; conservar claves previas y ampliar únicamente bajo locks del conjunto completo, mediante revalidación y confirmación local; si hay conflicto, reconciliar sin escritura en Keycloak. No reducir las claves mientras existan efectos no resueltos. Liberar la barrera (array vacío) en la misma transacción local que cierra el estado terminal, únicamente si no quedan efectos pendientes; si no hay evidencia suficiente para cerrar, mantener la incertidumbre, bloqueo de recursos y alerta técnica. No introducir endpoint manual ni purgar la operación. La recuperación exclusivamente de lectura puede consultar la evidencia bajo los locks correspondientes. No afirmar fencing externo, ni aislamiento frente a acciones directas en Keycloak. Para altas sin ID recuperable, proteger email/nombre y no vincular por coincidencia solamente. Si aparece un recurso nuevo no identificado en la intención, no inferir que está protegido; escalar y documentar límites. La implementación requiere pruebas de pérdida de sesión con escritura en vuelo, concurrencia y grants. Esta propuesta agrega una columna y un índice GIN; está sujeta a aprobación junto con I06-ADM-93.

## 3. Sanitización por construcción

No serializar objetos del proveedor, headers, bodies de errores, tokens, contraseñas, hashes de contraseñas, client secrets, cookies, credenciales de conexión, ni stack traces. Construir snapshots mediante allowlist por variante, fuente autorizada y tipos/longitudes. No copiar errores textuales al reason o ultimo_error: usar código controlado de catálogo del servicio o null; no interpolar parámetros del proveedor ni entrada de usuario. Los logs de diagnóstico solo contienen código controlado, operationId/eventId/traceId válidos y métricas. Para nombre, email y descripción funcionales permitidos, conservar solo el dato de negocio obtenido del flujo autorizado; aplicar detección de patrones de credenciales conocidas y bloquear/redactar el campo inseguro de forma explícita antes de generar el evento; no registrar el texto rechazado. Si un valor requerido no puede representarse de forma segura, conservar operación durable y señalar falta de evidencia/publicación; no fabricar éxito ni descartar silenciosamente el hecho auditable. La detección de secretos arbitrarios no es completa por regex; requiere separación de fuentes, revisión de campos libres y pruebas con secretos sintéticos. El consumidor valida envelope y variante, no persiste ni republica payload inválido/inseguro. DLQ inválida: código permitido, timestamp, identificadores validados únicamente si seguros; nunca cuerpo, header o excepción originales. Para evento válido recuperable, preservar envelope y retry count. No ACK original hasta transferencia confirmada y enrutada. No modificar un envelope ya emitido para sanitizarlo y reutilizar su eventId.

## 4. Acciones y referencias

Para los ocho tipos administrativos, action=eventType (códigos de matriz 01). No derivar acciones de texto libre ni duplicar catálogos divergentes; actionOptions y filtro action utilizan esos mismos códigos. Para los seis nativos, utilizar los códigos funcionales de matriz 01 cuando la correspondencia sea certificada; no inferir eventos de timeout. Los futuros dominios registrarán sus propios códigos. `references.roles` es el nombre candidato de la colección de roles; por ID opaco, único en la colección, con displayOrigin HISTORICAL o UNAVAILABLE al emitir; incluir rol directamente afectado y roles asociados comprobados antes/después, incluso retirados, sin reconstruir a partir de directorio actual. No inventar IDs. El filtro roleId aplica coincidencia exacta a entidad ROL o references.roles[].id; no buscar por nombre. Para opciones, integrar directorio y referencias históricas y conservar identidades eliminadas por separado. Si el display no está disponible, mostrar el ID como identificador explícito, no como nombre histórico; no inferir active/historicalOnly. No modificar eventos persistidos para enriquecer presentación. Las variantes 03/04 se validan conjuntamente; catálogo de variantes soportadas en este incremento: administración. Las variantes ML se incorporan después.

## 5. Persistencia y consulta

DDL objetivo, no migración. Registrar representación histórica y content_hash; no permitir mutación de payload Outbox. El cierre terminal libera claim; confirmación de publicación libera claim. Emitted_transitions es un mapa de transición lógica estable a UUID bajo lock de fila, confirmado junto con estado y Outbox. No introducir FK funcional. Privilegios por columna, propietario migrator y pruebas runtime en I07. En federación excluir íntegramente resultados incompletos de una fuente, señalar cobertura y no contarla como completa. En exceso comprobado de candidatos devolver 400 QUERY_SCOPE_TOO_BROAD. 503 si ninguna fuente EVENTS solicitada puede recuperarse íntegramente. El fallo DIRECTORY no implica fallo EVENTS. No garantizar snapshot entre páginas. No generar IDs nativos artificiales. Opciones y eventos tienen límites separados.

## 6. Vectores reproducibles

Vectores sintéticos; se compararon implementaciones independientes Python y Node para canonicalización, SHA-256 y extracción int64. No son tests de los servicios ni se incluyen scripts ejecutables en el paquete. Los vectores de arrays ya contienen datos normalizados; validar normalización de negocio aparte.

### FP-01 — TPP-FP-v1

JSON canónico (sin salto final):

```json
{"data":{"description":"Área técnica","name":"Analista","permissionIds":["p-01","p-02"]},"operationType":"ROLE_UPDATE","targetId":"role-123"}
```

SHA-256: `7fea90128de577074bcab750e4c655203a7dcd813b755dc575889bd365038a51`

### FP-02 — TPP-FP-v1

JSON canónico (sin salto final):

```json
{"data":{"description":"Área técnica","name":"Analista","permissionIds":["p-01","p-02"]},"operationType":"ROLE_UPDATE","targetId":"role-123"}
```

SHA-256: `7fea90128de577074bcab750e4c655203a7dcd813b755dc575889bd365038a51`

### FP-03 — TPP-FP-v1

JSON canónico (sin salto final):

```json
{"data":{"description":"Área técnica","name":"analista","permissionIds":["p-01","p-02"]},"operationType":"ROLE_UPDATE","targetId":"role-123"}
```

SHA-256: `f260cf0b53e336a5ae6bfae98dc0e771f445bdb354aa5752091bda15ac4f2c00`

### CAN-01 — TPP-FP-v1

JSON canónico (sin salto final):

```json
{"a":"é","z":[null,true,false,0,-42,9007199254740991],"":"é","😀":"\n"}
```

SHA-256: `2f7fdfafcf0f0d5a88b4380175ec8969f8e5d4648f4f49f14d13c46ad796aedb`

### CAN-02 — TPP-FP-v1

JSON canónico (sin salto final):

```json
{"a":"é"}
```

SHA-256: `17d8fe7bcec715c0eea864fcd6abbafd7ef3c09b43bec3a17785d940cb976ca3`

### CAN-03 — TPP-FP-v1

JSON canónico (sin salto final):

```json
{"a":"é"}
```

SHA-256: `43dd337aeb9b6fcb9ff64686b112651b2f9895ffc70f8832059417dbafcbfd24`

### LOCK-01 — TPP-LOCK-v1

JSON canónico (sin salto final):

```json
["role","role-123"]
```

SHA-256: `400aaaf80f06b086cad8df2c7caa53f9f1cd04fdf99d0b6c5929c7c1f40cfc62`

Clave bigint: `4614688750575202438`

### LOCK-02 — TPP-LOCK-v1

JSON canónico (sin salto final):

```json
["user","https://issuer.example/realms/tpp","user-123"]
```

SHA-256: `8c8fed32f4eab99551495acf3541e8fe2ec1adc428c68a1678d10e4e9c03f139`

Clave bigint: `-8318169183616845419`

### LOCK-03 — TPP-LOCK-v1

JSON canónico (sin salto final):

```json
["email","ana@example.test"]
```

SHA-256: `67e67dfa73d462f67e14644a065c21088d09e6bdbaaa4aefb836dd7d937c90d9`

Clave bigint: `7486809945188623094`

### LOCK-04 — TPP-LOCK-v1

JSON canónico (sin salto final):

```json
["role-name","analista"]
```

SHA-256: `55cb1def3957c9551945828156906ec0bbc406f06e04da7469b521b5cdb0b898`

Clave bigint: `6182067826792581461`

### LOCK-05 — TPP-LOCK-v1

JSON canónico (sin salto final):

```json
["user","a:b","c"]
```

SHA-256: `d41b88f6a8714f4eb108bf31ab7994cdfad7341db321e3c4f033dd97d068010d`

Clave bigint: `-3162783720328310962`

### LOCK-06 — TPP-LOCK-v1

JSON canónico (sin salto final):

```json
["user","a","b:c"]
```

SHA-256: `94b7cbbb6c6175e941d46e961f6d2ef04314dcd4f9b4f7400843559b7bd96811`

Clave bigint: `-7730486229520517655`

### HASH-01 — TPP-EVENT-v1

JSON canónico (sin salto final):

```json
{"eventId":"f38f9f37-d6cb-45b1-8fde-1ddf63e0a2b7","eventType":"ROL_MODIFICACION","occurredAt":"2026-12-11T11:00:00Z","operationId":"d881d7a1-9758-44d3-8c9c-19c95815f761","payload":{"action":"ROL_MODIFICACION","actor":{"display":"Ana","displayOrigin":"HISTORICAL","id":"u-1","type":"USER"},"affectedUser":null,"after":{"permissionIds":["p-01","p-02"]},"before":{"permissionIds":["p-01"]},"entity":{"display":"Analista","displayOrigin":"HISTORICAL","id":"r-1","type":"ROL"},"reason":null,"references":{"roles":[{"display":"Analista","displayOrigin":"HISTORICAL","id":"r-1"}]},"result":"SUCCESS"},"producer":"administration","schemaVersion":1,"traceId":null}
```

SHA-256: `37b78e224debb69c7d57f2af3830462856313ff76a997ef0d75b274f0b357491`
