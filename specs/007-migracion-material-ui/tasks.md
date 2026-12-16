# Tareas 007 — Migración a material_ui y cupertino_ui
Estado: listo

Plan: `specs/007-migracion-material-ui/plan.md` (listo). En cada tarea: `dart format .` sin cambios y `flutter test` en verde (salvo lo que se indica entre T1 y T2). Nadie salvo QA toca `test/acceptance/`. `dart fix` siempre con ruta (`dart fix --apply lib`).

**Orden:** T1 → QA (adaptación mecánica de la sección 8 del plan + tests nuevos de 007, en rojo) → T2 → T3 → T4 → validador.

- [x] **T1. Añadir las dependencias.** RNF-3
  - `flutter pub add material_ui:^1.14.0 cupertino_ui:^1.1.8`. Sin cambios en el código.
  - Tests: ninguno nuevo (solo cambian `pubspec.yaml` y `pubspec.lock`).
  - Hecho cuando: `pubspec.yaml` tiene las dos dependencias; `git diff pubspec.lock` solo añade `material_ui` y `cupertino_ui` (si cambia algún otro paquete, para y vuelve BLOQUEADA); `flutter test` sigue en verde y `flutter analyze` da los mismos 31 avisos `deprecated_member_use` que antes, y ninguno más.

- [x] **T2. Migrar `lib/` a `material_ui` y `cupertino_ui`.** RF-1, RF-2, RF-4, RF-5, RF-6, RF-7
  - En los 17 archivos de `lib/`, sustituir los imports (plan §2; `tiempo_picker.dart` lleva los dos paquetes). Quitar el import de `flutter_localizations` de `main.dart`. Añadir `SpinStreakApp.locale`, `.supportedLocales` y `.localizationsDelegates` y usarlos en el `MaterialApp` (plan §5). `dart fix --apply lib` si ayuda (plan D4). No cambiar ningún valor del tema.
  - Tests: los de aceptación de 001 a 007 hacen de red. No hacen falta tests unitarios nuevos: no hay lógica nueva.
  - Hecho cuando: no queda ningún import de `package:flutter/material.dart` ni de `package:flutter/cupertino.dart` en `lib/`; `flutter analyze` da "No issues found!"; `flutter test` está en verde, incluidos CA-1 a CA-7 (`flutter test test/acceptance/`). Si algún test de aceptación falla por algo que no sea la migración de `lib/` (p. ej. el riesgo R1 del plan), para y vuelve BLOQUEADA.

- [x] **T3. CI sin tolerar avisos.** RF-3
  - `.github/workflows/ci.yml`, paso "Análisis estático": `flutter analyze` a secas, sin `--no-fatal-infos` ni el filtro `grep`, con el comentario actualizado.
  - Tests: ninguno (es configuración de CI).
  - Hecho cuando: el paso solo ejecuta `flutter analyze` (que falla con cualquier aviso, `info` incluido) y `flutter analyze` da "No issues found!" en local.

- [x] **T4. Documentar el stack.** RF-8
  - `docs/constitution.md` (principio 1), `AGENTS.md` ("Stack", sin `flutter_localizations` en esa línea) y `.claude/rules/state-management.md` (anti-patrón con `material_ui`), con el texto del plan §2.
  - Tests: ninguno (documentación).
  - Hecho cuando: los tres documentos nombran `material_ui` y `cupertino_ui` como dice el plan, y `grep -rn "flutter/material.dart" docs AGENTS.md .claude/rules` no encuentra nada.

- [x] **T5. Quitar `flutter_localizations` de las dependencias.** RNF-3 (decisión del autor del 2026-12-16)
  - `flutter pub remove flutter_localizations`. Sin cambios en el código.
  - Tests: ninguno nuevo.
  - Hecho cuando: `pubspec.yaml` no tiene `flutter_localizations`; en `pubspec.lock` solo cambia su tipo de dependencia (pasa a transitiva, porque `material_ui` y `cupertino_ui` la usan) y ninguna versión; `grep -rn flutter_localizations lib test` no encuentra nada; `flutter analyze` da "No issues found!" y `flutter test` está en verde.
