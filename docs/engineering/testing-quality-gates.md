# Pruebas y gates de calidad

Aplicación: desde la incorporación autorizada y verificada de la versión 2.0. Las herramientas y comandos definitivos se fijarán con D00; no se presume que exista CI funcional.

| Métrica unitaria | Gate |
|---|---|
| Backend líneas y ramas, cada una | ≥95 % |
| Frontend líneas, ramas y funciones, cada una | ≥95 % |
| Monitoring, workers ML y bibliotecas ejecutables | ≥95 % en métricas equivalentes disponibles |
| Código nuevo o modificado | ≥95 % en métricas aplicables |
| Pruebas obligatorias | 100 % exitosas |
| Criterios de aceptación obligatorios | 100 % con evidencia |
| Regresiones de cobertura no autorizadas | 0 |

Medir cada componente por separado, sin promediar resultados para ocultar incumplimientos. Gate incremental desde el primer cambio ejecutable; gate global por componente al cierre integral de su implementación. D00 medirá línea base, universo de archivos, métricas, exclusiones y deuda; fijará metodología de cobertura diferencial (líneas ejecutables modificadas y ramas/funciones afectadas cuando medibles) y herramientas por componente. Si una métrica obligatoria no puede medirse, registrar bloqueo y acordar mecanismo verificable; no declarar 100 % por ausencia de datos. No redondear hacia arriba para aprobar. Comparar universo y versiones equivalentes; documentar cambios de denominador y exigir aprobación expresa del responsable para toda exclusión, no solo revisión técnica. No mezclar cobertura de integración o E2E con unitaria. No reducir cobertura existente para compensar cambios; una excepción de regresión requiere autorización explícita y no elimina el mínimo incremental ni global aplicable. Deuda histórica: planificar por componente y requisito; no aumentar deuda. Medir déficit frente al 95 % por métrica y componente y registrar además universo y unidades no cubiertas para evitar ocultarlo por cambios de denominador. Una regresión excepcional requiere aprobación expresa, motivo, impacto, plazo o condición y estrategia de recuperación; solo si respeta mínimos aplicables y no aumenta deuda bajo 95 %. Una caída de 98 a 97 % exige aprobación; de 96 a 94 % no se admite. No compensar métricas ni componentes. El 95 % no reemplaza aserciones significativas.

## Capas

Unitarias: reglas, errores, límites y escenarios negativos; dobles controlados, sin dependencias reales. TDD cuando corresponda; defecto reproducido antes de corregir. Integración: dependencias reales y datos aislados, transacciones, idempotencia, fallos y concurrencia. Contratos: compatibilidad HTTP, mensajes, esquemas, consumidores y errores. Seguridad: autenticación/autorización positiva y negativa, secretos, dependencias y límites según riesgo. E2E: recorridos críticos y regresión acumulativa. Manual: guion por criterio y exploración del usuario. Calidad: formatter, lint, tipos y análisis estático aplicable. Rendimiento/accesibilidad según requisitos y riesgo. No silenciar fallos, quitar aserciones o reclasificar pruebas para cumplir gates.

## Ejecución y evidencia

Registrar comando reproducible (referencias seguras y redacciones declaradas según evidence-standard.md), versión de herramienta, commit, entorno, alcance, resultados, exit code, numeradores/denominadores, reportes y exclusiones. pytest/coverage y Jest son candidatos según inventario, no comandos certificados. Antes del primer incremento ejecutable, D00 debe entregar y validar con aprobación del responsable la metodología diferencial, universo, métricas, denominadores, identificación de código nuevo/modificado, baseline comparable, herramientas y comandos reproducibles por componente, y controles CI; los gates deben ejecutarse localmente y en CI cuando esté habilitado, sin declarar CI aprobado si no se ejecutó. Separar fallos preexistentes de regresiones mediante baseline reproducible. Un fallo preexistente en una prueba obligatoria sigue bloqueando el cierre correspondiente. Cambios exclusivamente editoriales pueden no requerir pruebas ejecutables, documentando motivo y verificando diff. Repetir gates aplicables tras merge sobre el commit integrado.

## Exclusiones y continuidad histórica

Por cada exclusión registrar ID, componente, ruta o unidad, métrica, motivo verificable, universo y efecto cuantitativo antes/después, vigencia, responsable, aprobación expresa y evidencia. Sin aprobación no aplicar la exclusión; revisar al cambiar alcance o vigencia. No usar exclusiones para ocultar código ejecutable sin pruebas. D00 conciliará el inventario de gates y regresiones históricos I01–I17, referencias, obligatoriedad, estado real y salvedades; no presumir exhaustividad ni certificación operativa.
