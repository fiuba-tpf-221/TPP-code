# P00-R9 — Piloto experimental de umbral de cobertura

Experimento aislado, no productivo. Base `f3f9f4faaafd0fd1efa0e8618590dedcb7774b57`, rama `chore/p00-r9-integrado`. No implementa EDH-21 ni inicia D00. No debe fusionarse en `desarrollo-integral`.

## Contrato y pruebas

`meets_threshold` compara cantidades enteras sin redondeo (`covered * 100 >= total * 95`). `evaluate_gate` valida líneas y ramas separadamente antes de combinar los resultados. Se rechazan booleanos y otros tipos no enteros con TypeError, y cantidades inválidas con ValueError. Los criterios EXP-01 a EXP-10 están vinculados a las 26 pruebas originales en `evidence/matrix.csv`.

Desde este directorio, verificar primero la integridad y ejecutar únicamente en una copia de revisión autorizada, con un intérprete conocido:

```sh
shasum -a 256 -c evidence/SHA256SUMS
/opt/homebrew/bin/python3.12 -B -m unittest discover -s tests -v
```

## Procedimiento de cobertura vigente

La ejecución independiente INC01-C del 14/12/2026 utilizó Python 3.12.14, un entorno virtual exclusivo, PyPI oficial sin caché, y coverage 7.16.1 con hash fijado en `evidence/inc01-c/requirements.txt`. No reutilizar el wheel de caché ni los comandos históricos que lo cargan. No buscar dependencias fuera de PATH y rutas autorizadas; si faltan, detenerse. Una nueva descarga/instalación requiere autorización específica.

El ejecutor histórico de INC01-C se conserva como texto en `evidence/inc01-c/runner.py.txt` (bytes originales, solo cambia el nombre). Para reproducir una medición autorizada usar una copia aislada, un entorno virtual recién preparado con el wheel oficial verificado y el procedimiento INC01-C; no sobrescribir evidencias originales. Medir únicamente `coverage_gate.py`, con `branch=True`, `config_file=False`, sin exclusiones, y calcular por separado los gates de líneas y ramas mediante conteos enteros. Los registros y JSON de INC01-C se conservan sin edición.

## Resultados

| Métrica | Resultado independiente |
|---|---|
| Pruebas | 26/26 |
| Líneas | 12/12 (100 %) |
| Ramas | 6/6 (100 %) |
| RED reproducido | 26 errores esperados por NotImplementedError |

Consultar `evidence/INC01-C.md` para procedencia, salvedades y medidas SEC-01–SEC-10. Los archivos de `evidence/historical/` son antecedentes, no instrucciones operativas. Su manifiesto corresponde al inventario original, antes de esta actualización. El manifiesto activo `evidence/SHA256SUMS` abarca todos los archivos finales excepto sí mismo.

Estado: preparación G1/G2; sin commit ni publicación autorizados en esta etapa. No se certifican cobertura productiva ni gates históricos.
