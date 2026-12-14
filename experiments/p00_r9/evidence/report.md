# P00-R9-E/F · Informe de ejecución

13 de diciembre de 2026. FIUBA — Exploración de Hidrocarburos. Experimento local autorizado EXP-01 a EXP-10. Base f3f9f4faaafd0fd1efa0e8618590dedcb7774b57, rama chore/p00-r9-integrado. Sin commit de implementación. AGENTS.md v2.0 en la misma base. Se aplicaron D15–16, D22–26, D29–31, D48–52, D55 y D57 al alcance experimental. No corresponde a EDH-21 ni inicia D00.

## E01

Los cuatro árboles iniciales estaban limpios y sin staging. No existía experiments ni colisión de nombre o enlace. Solo aplicó AGENTS.md raíz. Python 3.9.6 y 3.12.14 disponibles. Sin pytest, pytest-cov o coverage instalados en los intérpretes comprobados. Se eligió unittest con Python 3.12.14 y coverage.py 7.16.1 desde caché local preexistente. Se verificaron arcos reales antes de implementar con textwrap.dedent. Una primera sonda vacía solo verificó la configuración y emitió una advertencia de falta de datos.

## E02–E04

Comando desde experiments/p00_r9 en las tres etapas, con TMPDIR en ese directorio y bytecode desactivado.

```sh
/opt/homebrew/bin/python3.12 -B -m unittest discover -s tests -v
```

| Etapa | Ejecutadas | Éxitos | Fallos de aserción | Errores | Omitidas | Salida |
|---|---:|---:|---:|---:|---:|---:|
| RED | 26 | 0 | 0 | 26 | 0 | 1 |
| GREEN | 26 | 26 | 0 | 0 | 0 | 0 |
| REFACTOR | 26 | 26 | 0 | 0 | 0 | 0 |
| F01 | 26 | 26 | 0 | 0 | 0 | 0 |

Un intento inicial con -IB impidió importar el módulo local. Se descartó ese error de colección. Con -B las 26 pruebas ejecutaron las firmas de skeleton.txt y produjeron NotImplementedError. Se quitó el prefijo absoluto del directorio en red.txt con sed. El contenido RED de pruebas se conserva íntegro en tests/test_coverage_gate.py. SHA-256 registrado antes de implementar y confirmado después.

- Pruebas 2e1037402e1c89db6c034ae3aa947b24b385fdd006a2b14b6286e38ffacfe6c3
- Implementación GREEN y final e5c0e735ad4881a1058f1821dd4b9b27b86c3cd9fe300735b2bb1609c94f6ca7

Revisión REFACTOR sin cambios. La validación común ya está concentrada en meets_threshold. Las dos asignaciones en evaluate_gate evitan que el cortocircuito oculte ramas inválidas. Las pruebas separadas mantienen un diagnóstico individual para cada posición y tipo. Extraer más funciones no eliminaba reglas duplicadas. Se volvió a ejecutar la suite completa. matrix.csv asocia los 26 nombres a los diez criterios. Los registros red.txt, green.txt y refactor.txt contienen resultados individuales.

## F01–F02

Comandos reproducibles en ../README.md. Único archivo medido coverage_gate.py, sin exclusiones. Líneas 12/12, cero faltantes, 100 %, 1200 ≥ 1140. Ramas 6/6, cero faltantes, 100 %, 600 ≥ 570. Salida 0 del control externo sobre coverage.json y registros. Se comprobaron los mismos 26 nombres en las tres etapas. Ningún porcentaje combinado intervino en la decisión.

## F03

Se comparó el inventario completo anterior y posterior con GIT_OPTIONAL_LOCKS=0 mediante git worktree list --porcelain, git show-ref --head, git status --porcelain -uno, git diff --cached --quiet y shasum -a 256 de índices, directivas y documentación. Coincidencia exacta. git status --porcelain -uall solo identificó archivos nuevos del experimento. Se omite el prefijo privado común de las rutas en el inventario siguiente.

```text
TPP-worktrees/p00-r9-integrado
chore/p00-r9-integrado
f3f9f4faaafd0fd1efa0e8618590dedcb7774b57
worktree TPP-code
HEAD efd0daeb9992e84df6cfc16561e4fffb293c2c76
branch refs/heads/redisenio-keycloak

worktree TPP-worktrees/integracion
HEAD f3f9f4faaafd0fd1efa0e8618590dedcb7774b57
branch refs/heads/desarrollo-integral

worktree TPP-worktrees/p00-piloto
HEAD bf0c78be6fdefe8dae6a25dc633a3d95c84b6f76
branch refs/heads/chore/p00-piloto

worktree TPP-worktrees/p00-r9-integrado
HEAD f3f9f4faaafd0fd1efa0e8618590dedcb7774b57
branch refs/heads/chore/p00-r9-integrado

f3f9f4faaafd0fd1efa0e8618590dedcb7774b57 HEAD
bf0c78be6fdefe8dae6a25dc633a3d95c84b6f76 refs/heads/chore/p00-piloto
f3f9f4faaafd0fd1efa0e8618590dedcb7774b57 refs/heads/chore/p00-r9-integrado
f3f9f4faaafd0fd1efa0e8618590dedcb7774b57 refs/heads/desarrollo-integral
fca5e002736dfa2e3768f58808d90348f182748d refs/heads/integracion-frontend-monitoring
7e6f0e67d8cf39c90872f4aff79f620c319a579a refs/heads/main
efd0daeb9992e84df6cfc16561e4fffb293c2c76 refs/heads/redisenio-keycloak
7e6f0e67d8cf39c90872f4aff79f620c319a579a refs/remotes/origin/HEAD
f3f9f4faaafd0fd1efa0e8618590dedcb7774b57 refs/remotes/origin/desarrollo-integral
fca5e002736dfa2e3768f58808d90348f182748d refs/remotes/origin/integracion-frontend-monitoring
7e6f0e67d8cf39c90872f4aff79f620c319a579a refs/remotes/origin/main
efd0daeb9992e84df6cfc16561e4fffb293c2c76 refs/remotes/origin/redisenio-keycloak
TPP-code
9bd429b4f9dd0efb345d176342985c4d92146546d96488ad7c5ccb3cebb0aef1  .git/index
staging-empty
TPP-worktrees/integracion
bee40ca341df507805e696788cda6c408e6f46c18fedf7e9f49851333cdc0d97  TPP-code/.git/worktrees/integracion/index
staging-empty
TPP-worktrees/p00-piloto
c9ac11e8555d106141b6aec745d382a490c8ca78811b6b17e0efb02b57cb9307  TPP-code/.git/worktrees/p00-piloto/index
staging-empty
TPP-worktrees/p00-r9-integrado
6692b7860236a318a867b8087e116f35383d6542afa855d4ad3a426975e86b01  TPP-code/.git/worktrees/p00-r9-integrado/index
staging-empty
bf041abf6ab2f62771bfa35aa439af6a70c040941525bc3019029b1b2db1fe8c  AGENTS.md
eb80b013a7c74b49bee7b82bff5ede8d259d91226aa9dcf68abc09f38c5ee3fa  docs/engineering/CONTROL.md
c7f3470d6cbb544c2746e74f2de176aab7b757b35cc872303b1cf0fbf3019dba  docs/engineering/adr/README.md
7a9b1e457d60dc189fa1bfa052f76198f387035eb6982e0f419d1ce5d83caf20  docs/engineering/development-workflow.md
950fc8e9fef0d40b0368c26bff44a2418e988daa43346f871625c369e2e2c27d  docs/engineering/evidence-standard.md
eef35932785b10bb27f2a7cc21ba3011f3f8d049636c1113589ad8a5342fd8dc  docs/engineering/testing-quality-gates.md
5a13f7a3d451b6f6a34c9f2eca090d503949b27136a38f3ebed2a0f9a1af7290  docs/engineering/worktrees-environments.md
```

Apto para revisión independiente de estos archivos locales. Sin revisión independiente, aceptación, commit, publicación, PR ni revalidación posterior. Ningún gate histórico cerrado. R9-G pendiente.
