# Diseño técnico — Generación segura de contraseñas temporales

## Objetivo

Componente único TemporaryPasswordGenerator.generate() -> str, reutilizado por alta (EDH-27), reactivación y restablecimiento (EDH-29). No realiza I/O ni hashing ni persistencia; Keycloak administra las credenciales (EDH-22).

## Algoritmo

Longitud fija 16. Seleccionar una mayúscula ASCII, una minúscula ASCII, un dígito y un especial de `#"!$%&/()=?|+*{}[]-_<>,`; seleccionar doce caracteres adicionales del alfabeto completo. Utilizar secrets.choice y secrets.SystemRandom().shuffle. No usar random no criptográfico, timestamps, UUID truncados ni hashes de datos personales. No admitir espacios ni caracteres fuera del alfabeto.

## Contraseñas temporales

Reutilizar EDH-53, longitud 16, clases y alfabeto aprobados. Enviar a Keycloak mediante reset-password con temporary=true; verificar UPDATE_PASSWORD explícita cuando corresponda. Keycloak aplica la política y administra hashing; no se implementa hashing propio. Ante rechazo inequívoco de política, máximo tres intentos totales; ante timeout o resultado incierto, no regenerar. El secreto se mantiene solo en memoria durante la operación y se devuelve una sola vez en la primera respuesta exitosa con Cache-Control: no-store; no se almacena en operación, fingerprint, logs, auditoría, outbox ni trazas. Si se pierde la respuesta no se recupera; un nuevo restablecimiento requiere decisión explícita y nueva clave.

## Criterios de aceptación

1. Longitud 16 en todas las generaciones y caracteres dentro de allowlist.
2. Al menos una de cada clase y mezcla criptográficamente segura.
3. Componente único reutilizado en las tres operaciones; no hay persistencia ni hashing propio.
4. Pruebas de propiedades y variabilidad; variabilidad no demuestra seguridad criptográfica por sí sola.
5. Validar integración con política efectiva Keycloak, incluyendo rechazo inequívoco y resultado incierto.
6. No exponer secretos en logs, errores, auditoría, outbox, métricas ni trazas.
7. Entrega únicamente en respuesta autorizada inicial con no-store; sin recuperación ni reexposición.

Fuera de alcance: SMTP, recuperación por token, almacenamiento reversible, historial propio. Referencias EDH-6, EDH-9, EDH-22, EDH-27, EDH-29, EDH-44 y EDH-47. Anexo: 12-temporary-password-generator.py.
