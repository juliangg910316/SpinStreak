---
description: Estándares de pruebas - tests de aceptación por spec (rol QA) y tests unitarios y de widget.
globs: ["test/**", "integration_test/**"]
paths:
  - "test/**"
  - "integration_test/**"
---

# Pruebas

## Objetivo

- Tests activados por el autor el 2026-12-15 (principios 6 y 7 de la constitución).
- Dos tipos con dueños distintos:
  - **Aceptación** (`test/acceptance/NNN-nombre/`): prueban la spec. Los escribe el subagente **`qa-aceptacion`** (`/sdd-tests`), a partir de `spec.md` (casos de aceptación) y de las "Interfaces para los tests" de `plan.md`, **sin leer la implementación**. Nadie más los modifica.
  - **Unitarios y de widget** (`test/` replicando `lib/`): los escribe quien implementa, tests primero, como parte de cada tarea.

## Reglas

- **Prioridad**: lógica de `lib/domain/` (racha, validaciones, récords, calendario). Casos mínimos de la racha: sin días, hoy, ayer, hueco de un día, varias sesiones el mismo día, cambio de hora (horario de verano).
- **Nombres**: cada archivo termina en `_test.dart`. Los de aceptación llevan el id del caso: `test('CA-3 (RF-5): ...')`.
- **Tipos**: unit (domain, repositorios), widget (pantallas con un Cubit o repositorio fake). Integration y golden solo si el autor lo decide.
- **Sin dependencias nuevas** (decisión del autor, 2026-12-15): solo `flutter_test`. **Fakes escritos a mano**, nada de `mockito`/`mocktail`; los Cubits se prueban sin `bloc_test` (llamar al método y comprobar `cubit.state`, o escuchar `cubit.stream` en el test).
- **Repositorios**: probar contra `AppDatabase(NativeDatabase.memory())`, cerrando la base en `tearDown`.
- **Tiempo**: fijar "hoy" inyectando el reloj (`now:`), nunca depender de `DateTime.now()`.
- **Ejecución**: `flutter test`, `flutter test test/acceptance/NNN-nombre/` o `--plain-name "<nombre>"` para uno solo.
- **Protección**: el hook `.claude/hooks/proteger_tests_aceptacion.py` reconoce el rol por el subagente (`agent_type`) o por `SDD_ROL`: solo QA (`qa-aceptacion` o `SDD_ROL=qa claude`) escribe en `test/acceptance/`, y solo archivos `.dart` dentro de `test/acceptance/NNN-nombre/`, con Write/Edit (no desde la terminal); QA no lee `lib/`; el `validador` no escribe nada. Solo actúa en Claude Code: con otros agentes, la protección es la revisión del validador.

## Anti-patrones

- Tests que dependen de la fecha real o del orden de ejecución.
- Usar `get_it` en tests en lugar de pasar dependencias por constructor.
- Golden tests frágiles de pantallas que aún cambian.
- Un fake que sustituye justo el código que el test debería probar.
- Cambiar, saltar (`skip`) o debilitar un test de aceptación para que pase.

## Checklist

- [ ] Reloj fijado y base de datos en memoria.
- [ ] Cada caso de aceptación de la spec tiene su test.
- [ ] `flutter test` y `flutter analyze` en verde.
