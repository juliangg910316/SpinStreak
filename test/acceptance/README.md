# Tests de aceptación

Una carpeta por spec (`NNN-nombre/`), con los tests que prueban sus casos de aceptación.

- Los escribe **solo el subagente `qa-aceptacion`** (`/sdd-tests NNN-nombre`), o una sesión lanzada a mano con `SDD_ROL=qa claude`.
- Se escriben a partir de `specs/NNN-nombre/spec.md` y de las "Interfaces para los tests" de su `plan.md`, sin leer la implementación.
- Quien implementa **no los modifica** (constitución, principio 7). El hook `.claude/hooks/proteger_tests_aceptacion.py` lo bloquea en Claude Code.
- QA solo escribe archivos `.dart` dentro de la carpeta de una spec y solo acepta encargos de esa spec (tests nuevos, retroactivos, revisar tests que el validador marcó como "test mal" o una adaptación mecánica de imports y nombres fijada en el plan tras una dependencia aprobada).
- Reglas: `.claude/rules/testing-standards.md`.
