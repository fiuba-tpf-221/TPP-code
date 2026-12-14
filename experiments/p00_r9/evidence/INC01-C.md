# P00-R9 — Consolidación de INC01 y verificación independiente

Fecha de consolidación: 14/12/2026. Alcance documental G1/G2. Código y 26 pruebas originales inalterados. Base f3f9f4faaafd0fd1efa0e8618590dedcb7774b57.

## Fuentes y resultados

- ZIP B original SHA-256 `34e96104f120b4d55393b4c46ce39ba20d6562fd3e1a1128f6de658f353b1fbc`.
- ZIP C de evidencia SHA-256 `23a45de38d6e58cbbbc47b4c872549bc906eb1818f2a24e5b4709d225e2e7dc2`.
- Wheel registrado: `coverage-7.16.1-cp312-cp312-macosx_11_0_arm64.whl`, SHA-256 `070acb9da788dff743a4d36fc015feee12d68f0349959017542017c79f59c21c`. Los registros informan descarga de PyPI e instalación local exitosa. No se recibió el wheel para recalcular su hash.
- RED: 26 errores esperados, GREEN e instrumentación: 26 éxitos cada una, cero omisiones. Los conteos de `coverage_new.json` dan 12/12 líneas y 6/6 ramas, sin exclusiones. Gates independientes: 1200 >= 1140 y 600 >= 570.
- Los 14 archivos de C se incorporan byte a byte; runner.py se conserva como runner.py.txt para distinguir evidencia de código ejecutable. Los registros contienen rutas temporales de ejecución, no rutas a recursos personales.

## Incidente y medidas aprobadas

La búsqueda recursiva sobre HOME y otras ubicaciones excedió el alcance de E01; es la causa altamente probable de las solicitudes de permisos denegadas. No se certifica retrospectivamente ausencia de lecturas personales. La remediación del experimento se acredita mediante nueva ejecución; el aislamiento técnico de lectura y la incorporación normativa de SEC quedan pendientes de R10.

1. SEC-01: no buscar recursivamente en HOME.
2. SEC-02: limitar lectura a Worktree y fuentes autorizadas.
3. SEC-03: no acceder a recursos personales.
4. SEC-04: descubrir herramientas mediante PATH y rutas autorizadas.
5. SEC-05: no usar entornos virtuales ajenos.
6. SEC-06: detenerse ante dependencias faltantes.
7. SEC-07: verificar procedencia, versión e integridad de dependencias.
8. SEC-08: no ocultar errores de permisos en controles de seguridad.
9. SEC-09: detener procesos auxiliares innecesarios.
10. SEC-10: suspender ante solicitudes inesperadas de permisos.

## Hallazgos y límites

OBS01: registros GREEN/REFACTOR originales idénticos; complementados por nueva ejecución, sin acreditar retrospectivamente dos ejecuciones históricas. OBS02: identidad de dependencia acreditada por registros de C, no por inspección directa del wheel. OBS03: README operativo actualizado, original preservado. OBS04: cobertura reproducida según evidencia C. OBS05: restricción técnica de lectura pendiente R10. No se repitieron pruebas en G1/G2, ni se modificaron criterios, código o pruebas. Sin CI, commit, publicación, PR ni integración en esta etapa. Los controles productivos y D00 están fuera de alcance.
