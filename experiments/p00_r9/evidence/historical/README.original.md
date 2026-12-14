# P00-R9-E/F · Umbral experimental

Desde experiments/p00_r9, meets_threshold comprueba el 95 % mediante productos enteros. evaluate_gate valida líneas y ramas por separado antes de combinar resultados. Se exige el tipo int exacto. Los tipos inválidos producen TypeError y los conteos fuera de rango producen ValueError. No hay dependencias de ejecución.

## Reproducción

Verificar primero la entrega desde este directorio. El manifiesto omite únicamente su propio archivo.

```sh
shasum -a 256 -c evidence/SHA256SUMS
export TMPDIR="$PWD" PYTHONDONTWRITEBYTECODE=1 GIT_OPTIONAL_LOCKS=0
p=/opt/homebrew/bin/python3.12
"$p" -B -m unittest discover -s tests -v
```

La evidencia RED conserva el esqueleto como texto para evitar importarlo por accidente. Para reproducir RED sin sobrescribir la implementación, ejecutar en memoria con las mismas pruebas.

```sh
"$p" -B -c '
import sys, types, unittest
from pathlib import Path
stub = types.ModuleType("coverage_gate")
sys.modules[stub.__name__] = stub
exec(Path("evidence/skeleton.txt").read_text(), stub.__dict__)
unittest.main(module=None, argv=["unittest", "discover", "-s", "tests", "-v"])
'
```

## Cobertura

Usar coverage.py 7.16.1 disponible localmente para Python 3.12.14. En esta ejecución PYTHONPATH apuntó al wheel local compatible, leído como ZIP, sin instalación. Si ya está disponible en el intérprete, omitir la asignación. El wheel utilizado tiene SHA-256 070acb9da788dff743a4d36fc015feee12d68f0349959017542017c79f59c21c.

Comando aplicado para F01. Repetirlo solo sobre una copia de revisión autorizada porque vuelve a generar el JSON con fecha nueva. La base de datos de cobertura se mantiene en memoria.

```sh
export PYTHONPATH="$WHEEL_LOCAL"
"$p" -B -c '
import coverage, unittest
cov = coverage.Coverage(branch=True, timid=True, data_file=None,
                        config_file=False, include=["coverage_gate.py"])
with cov.collect():
    suite = unittest.defaultTestLoader.discover("tests")
    result = unittest.TextTestRunner(verbosity=2).run(suite)
cov.json_report(outfile="evidence/coverage.json", pretty_print=True)
if not result.wasSuccessful() or result.skipped or result.testsRun != 26:
    raise SystemExit(1)
'
```

## Evaluación independiente de la evidencia

Este control lee el JSON y los registros sin importar el componente. Ejecutarlo con el intérprete indicado, con las aserciones habilitadas.

```sh
"$p" -IB -c '
import csv, json, re
from pathlib import Path
e = Path("evidence")
report = json.loads((e / "coverage.json").read_text())
assert report["meta"]["branch_coverage"]
assert list(report["files"]) == ["coverage_gate.py"]
s = report["files"]["coverage_gate.py"]["summary"]
assert s["excluded_lines"] == 0
for metric, total in [("lines", "num_statements"), ("branches", "num_branches")]:
    c, n = s["covered_" + metric], s[total]
    print(metric, c, n, c * 100, n * 95, c * 100 >= n * 95)
    assert n > 0 and c * 100 >= n * 95
rows = list(csv.DictReader((e / "matrix.csv").read_text().splitlines()))
assert {r["criterio"] for r in rows} == {f"EXP-{i:02}" for i in range(1, 11)}
names = sorted(r["prueba"] for r in rows)
assert len(set(names)) == len(names) == 26
for stage in ("red", "green", "refactor"):
    log = (e / (stage + ".txt")).read_text()
    result = "ERROR" if stage == "red" else "ok"
    assert sorted(re.findall(r"^(test_\w+) .*\.\.\. " + result + "$", log, re.M)) == names
    if stage == "red":
        assert log.count("\nNotImplementedError\n") == 26
    print(stage, len(names), result)
'
```
