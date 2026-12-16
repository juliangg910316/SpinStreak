# Plan 007 — Migración a material_ui y cupertino_ui
Estado: listo

Spec: `specs/007-migracion-material-ui/spec.md` (aprobada el 2026-12-16). Respeta `docs/constitution.md` y las capas de `AGENTS.md`.

**Excepciones ya aprobadas por el autor en la spec** ("Decisiones del autor"): las dependencias `material_ui` ^1.14.0 y `cupertino_ui` ^1.1.8, la adaptación mecánica de `test/acceptance/` y el cambio del principio 1 de la constitución. **Sin cambios en las tablas de drift**, **sin cambios en `domain` ni `data`** y sin pantallas, rutas ni Cubits nuevos.

## 1. Qué ya existe
- Flutter 3.50.2. `flutter analyze` da 31 avisos `deprecated_member_use`, todos de `info`:
  - 18 imports de `package:flutter/material.dart` o `package:flutter/cupertino.dart` en 17 archivos de `lib/`;
  - 9 imports en 8 archivos de `test/acceptance/` (001 a 004);
  - 4 usos de `GlobalMaterialLocalizations` (en `lib/main.dart` y en 3 soportes de los tests), que vienen de `flutter_localizations`.
- Ningún test fuera de `test/acceptance/` importa esas bibliotecas.
- `material_ui` 1.14.0 y `cupertino_ui` 1.1.8 (revisados en la caché de pub):
  - Los dos reexportan `package:flutter/widgets.dart`.
  - `material_ui` **no** reexporta `cupertino_ui`, aunque depende de él.
  - `material_ui` incluye `GlobalMaterialLocalizations` (con `delegates` = Cupertino + Material + Widgets) y `cupertino_ui` incluye `GlobalCupertinoLocalizations`. Por eso `package:flutter_localizations` ya no se importa en ningún sitio.
  - Los dos traen datos para `dart fix` (`lib/fix_data/`).
- `flutter pub add material_ui cupertino_ui --dry-run` solo cambia esas 2 dependencias (RNF-3).
- La CI (`.github/workflows/ci.yml`, paso "Análisis estático") ejecuta `flutter analyze --no-fatal-infos` y un filtro que deja pasar los `deprecated_member_use`.
- La app (`SpinStreakApp` en `lib/main.dart`) pone `locale`, `supportedLocales` y `localizationsDelegates` en línea dentro del `MaterialApp`. Los tests no pueden leerlos sin montar la app entera, que necesita `get_it` y la BD real.

## 2. Archivos y responsabilidades

| Archivo | Acción | Responsabilidad | RF |
| --- | --- | --- | --- |
| `pubspec.yaml`, `pubspec.lock` | Modificar | Añadir `material_ui: ^1.14.0` y `cupertino_ui: ^1.1.8` en `dependencies` (con `flutter pub add`). `cupertino_icons` **se queda**; `flutter_localizations` se quita en T5 (ver D3) | RF-1, RNF-3 |
| `lib/**/*.dart` (17 archivos) | Modificar | `package:flutter/material.dart` → `package:material_ui/material_ui.dart`; `package:flutter/cupertino.dart` → `package:cupertino_ui/cupertino_ui.dart` (solo `tiempo_picker.dart`, que mantiene los dos). Imports ordenados alfabéticamente (`cupertino_ui` va antes de `material_ui`) | RF-1, RF-2 |
| `lib/main.dart` | Modificar | Quitar el import de `flutter_localizations`. `GlobalMaterialLocalizations` pasa a venir de `material_ui`. Sacar la configuración de idioma a tres constantes públicas de `SpinStreakApp` (sección 5) que use el propio `MaterialApp` | RF-1, RF-4 |
| `.github/workflows/ci.yml` | Modificar | Paso "Análisis estático": `flutter analyze` sin `--no-fatal-infos` y sin el filtro `grep`. Cualquier aviso, `info` incluido, hace fallar el paso. Actualizar el comentario | RF-3 |
| `docs/constitution.md` | Modificar | Principio 1: "Flutter (con `material_ui` y `cupertino_ui`, los componentes Material y Cupertino fuera del SDK) + flutter_bloc + …" | RF-8 |
| `AGENTS.md` | Modificar | "Stack": añadir `material_ui` + `cupertino_ui` (componentes y sus traducciones) y quitar `flutter_localizations` de esa línea, que ya no se importa | RF-8 |
| `.claude/rules/state-management.md` | Modificar | Anti-patrón: "importar `package:material_ui/material_ui.dart` en él" en lugar de `material.dart` | — |
| `test/acceptance/001…004` (8 archivos) | Modificar (**solo QA**, encargo 4) | Sección 8 | RF-7 |
| `test/acceptance/007-migracion-material-ui/` | Crear (**solo QA**, encargo 1) | Tests de CA-1 a CA-6 | RF-1, RF-4 a RF-6 |
| `MEMORY.md` | Modificar (**solo PM**) | Estado y decisiones | — |

No cambian `AppTheme` ni `ColoresApp` (los valores de color y tipografía son los mismos). Si al migrar aparece algún miembro obsoleto dentro de los paquetes nuevos (p. ej. un parámetro de `ThemeData` que `dart fix` quiera cambiar), se aplica el sustituto solo si `flutter analyze` lo pide y no cambia el aspecto (RF-5, RF-6).

## 3. Funciones puras en `lib/domain/`
Ninguna: no hay reglas de negocio.

## 4. Algoritmo (migración)
```
1. flutter pub add material_ui:^1.14.0 cupertino_ui:^1.1.8
   comprobar que pubspec.lock solo añade esos 2 paquetes (si cambia otro: parar y avisar al PM)
2. QA: adaptación mecánica de test/acceptance/001..004 (sección 8) + tests nuevos de 007 (en rojo)
3. Dev: en lib/, sustituir los imports (sed o Edit) y quitar el de flutter_localizations de main.dart
   dart fix --apply lib    (con ruta: el hook bloquea dart fix sin ruta o con test/)
   añadir las constantes de SpinStreakApp (sección 5)
   dart format . ; flutter analyze → "No issues found!" ; flutter test → todo en verde
4. Dev: CI sin el filtro
5. Dev: documentación (constitución, AGENTS.md, regla de estado)
```
Entre los pasos 2 y 3, los tests de 001 a 004 adaptados **fallarán al compilar**, porque mezclan tipos de `material_ui` (en el test) con los del SDK (en `lib/`). Es lo esperado y se resuelve en el paso 3. Por eso la migración de `lib/` es una sola tarea atómica: una migración a medias tampoco compila.

## 5. Interfaz
Sin pantallas, rutas, Cubits ni registros en DI nuevos. Único cambio de API, en `lib/main.dart`:
```dart
class SpinStreakApp extends StatelessWidget {
  const SpinStreakApp({super.key});

  /// RC-3: idioma de la app y de los textos propios de Material y Cupertino.
  static const locale = Locale('es');
  static const supportedLocales = [Locale('es')];
  static const localizationsDelegates = GlobalMaterialLocalizations.delegates;

  // build(): MaterialApp(locale: locale, supportedLocales: supportedLocales,
  //   localizationsDelegates: localizationsDelegates, …resto igual)
}
```
RF-4: las traducciones salen de `material_ui`, y `delegates` incluye la de Cupertino (`CupertinoPicker` del selector de tiempo).

## 6. Cambios en tablas de drift
Ninguno. `schemaVersion` sigue en 2 (RNF-1).

## 7. Decisiones
- **D1. Constantes públicas en `SpinStreakApp` para el idioma.** Permiten probar RF-4 con la configuración real de la app sin montarla entera (necesitaría `get_it` y la BD real, que las reglas de tests evitan). *Descartada:* que el test copie a mano `Locale('es')` y los delegados, porque probaría la copia y no la app.
- **D2. Migración de `lib/` en una sola tarea.** Los tipos de `material_ui` y los del SDK son clases distintas (`ThemeData`, `MaterialApp`…): un estado intermedio no compila. *Descartada:* migrar por carpetas.
- **D3 (sustituida el 2026-12-16 por decisión del autor: `flutter_localizations` se quita, tarea T5).** ~~`flutter_localizations` se queda en `pubspec.yaml`~~ aunque `lib/` ya no la importe. RNF-3 prohíbe tocar las dependencias existentes, y `material_ui` y `cupertino_ui` dependen de ella de todos modos. *Descartada:* quitarla, que sería un cambio de dependencias que la spec no pide.
- **D4. `dart fix --apply lib` como ayuda, no como fuente.** Puede que no reescriba imports de bibliotecas obsoletas. Lo que manda es `flutter analyze` sin avisos y la búsqueda de CA-1.
- **D5. Diferencias visibles** (decisión del autor): si el recorrido encuentra alguna, se corrige en `AppTheme` o en el widget, con una tarea nueva, sin `/sdd-change`.
- **Riesgo R1 (`flutter_test` y el SDK):** `flutter_test` sigue importando `material.dart` del SDK (p. ej. `find.byTooltip` comprueba `widget is Tooltip` con la clase del SDK). Los tests usan `find.byTooltip` 19 veces. En Flutter 3.50 ese finder también compara la semántica de `RawTooltip` (capa `widgets`), así que debería encontrar los tooltips de `material_ui`. Si algún test de aceptación falla solo por eso, es un desvío: **el Dev para y vuelve al PM**, y el PM pregunta al autor (es un cambio de test de aceptación).

## 8. Adaptación mecánica de los tests de aceptación
Encargo 4 de `qa-aceptacion`, aprobado por el autor en la spec. Carpetas: `test/acceptance/001-registro-sesiones/`, `002-rachas/`, `003-calendario/` y `004-records/`. Solo estas sustituciones, línea por línea, y nada más:

| # | Línea actual (exacta) | Queda | Archivos |
| --- | --- | --- | --- |
| S1 | `import 'package:flutter/material.dart';` | `import 'package:material_ui/material_ui.dart';` | 001 `pantallas_test.dart`, 001 `soporte_ui.dart`, 002 `soporte.dart`, 003 `pantallas_test.dart`, 003 `soporte.dart`, 004 `aviso_test.dart`, 004 `pantallas_test.dart`, 004 `soporte_ui.dart` |
| S2 | `import 'package:flutter/cupertino.dart' show CupertinoPicker;` | `import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPicker;` | 001 `soporte_ui.dart` |
| S3 | `import 'package:flutter_localizations/flutter_localizations.dart';` | *(se borra la línea: `GlobalMaterialLocalizations` viene ahora de `material_ui`, y dejarla daría un import ambiguo)* | 001 `soporte_ui.dart`, 003 `soporte.dart`, 004 `soporte_ui.dart` |

Después, `dart format` en esas carpetas (solo puede reordenar imports). El validador comprueba que el diff de `test/acceptance/001…004` respecto a `44c8b31` solo contiene estas líneas (CA-7).

## 9. Interfaces para los tests
Para los tests nuevos de `test/acceptance/007-migracion-material-ui/`. Imports: `package:material_ui/material_ui.dart`, `package:cupertino_ui/cupertino_ui.dart` y `package:flutter_test/flutter_test.dart`. **Nunca** las bibliotecas obsoletas: CA-1 lo comprueba también en `test/`.

- **CA-1 (búsqueda de imports):** recorrer con `dart:io` los `.dart` de `lib/` y `test/` (rutas relativas a la raíz del proyecto, que es el directorio de trabajo de `flutter test`), sin `*.g.dart` ni `*.freezed.dart`. Fallar si alguna línea empieza por `import 'package:flutter/material.dart'` o `import 'package:flutter/cupertino.dart'` (también con `show`/`hide`/`as` detrás). **El propio test no debe contener esos textos literales al principio de una línea**: construir el patrón por partes (p. ej. `'package:flutter/' + 'material.dart'`) o con una `RegExp` anclada con `^import`, para no encontrarse a sí mismo.
- **Configuración de idioma de la app** (`package:spin_streak/main.dart`):
  - `SpinStreakApp.locale` → `Locale('es')`
  - `SpinStreakApp.supportedLocales` → `List<Locale>` = `[Locale('es')]`
  - `SpinStreakApp.localizationsDelegates` → `List<LocalizationsDelegate<dynamic>>` (las traducciones de Material, Cupertino y Widgets)
  - **CA-2:** montar `MaterialApp(locale: SpinStreakApp.locale, supportedLocales: SpinStreakApp.supportedLocales, localizationsDelegates: SpinStreakApp.localizationsDelegates, home: …)`, abrir con `Navigator.push` una `MaterialPageRoute` con `Scaffold(appBar: AppBar(title: Text('X')))` y comprobar `find.byTooltip('Atrás')` → `findsOneWidget`.
  - **CA-3:** con el mismo `MaterialApp`, desde un `BuildContext` del árbol: `MaterialLocalizations.of(context).backButtonTooltip == 'Atrás'` y `MaterialLocalizations.of(context).cancelButtonLabel == 'Cancelar'`; `CupertinoLocalizations.of(context).cancelButtonLabel == 'Cancelar'` y `CupertinoLocalizations.of(context).alertDialogLabel == 'Alerta'`.
- **Tema** (`package:spin_streak/ui/core/themes/app_theme.dart`): `AppTheme.light` y `AppTheme.dark`, de tipo `ThemeData` (de `material_ui`).
  - **CA-4 (claro):** `scaffoldBackgroundColor` y `colorScheme.surface` = `Color(0xFFFFF8F3)`; `colorScheme.primary` = `Color(0xFFFF5A1F)`; `colorScheme.onSurface` = `Color(0xFF1F1A17)`.
  - **CA-5 (oscuro):** `scaffoldBackgroundColor` y `colorScheme.surface` = `Color(0xFF1C1B1F)`; `colorScheme.primary` = `Color(0xFFFF5A1F)`; `colorScheme.onSurface` = `Color(0xFFF4EDE8)`.
  - **CA-6 (en los dos temas):**
    - Textos: `textTheme.bodyLarge!.fontFamily`, `textTheme.bodyMedium!.fontFamily` y `textTheme.bodySmall!.fontFamily` = `'Figtree'`.
    - Títulos y números: `textTheme.displayLarge!.fontFamily`, `textTheme.headlineMedium!.fontFamily` y `textTheme.titleLarge!.fontFamily` = `'BricolageGrotesque'`.
- **CA-7 a CA-11:** sin test nuevo. CA-7 son los tests de 001 a 004 adaptados (sección 8); CA-8 a CA-10 los revisa el validador; CA-11 es el recorrido del autor.

Estado esperado antes de implementar: los tests de 007 **no compilan** (las constantes de `SpinStreakApp` no existen y `AppTheme` devuelve el `ThemeData` del SDK). Esa es su forma de estar en rojo.

## 10. Estrategia de verificación
- Por tarea: `dart format .` sin cambios, `flutter analyze` → "No issues found!" (desde la tarea de `lib/`) y `flutter test` en verde.
- CA-1 a CA-7 en verde: `flutter test test/acceptance/`.
- El validador:
  - comprueba CA-7 (diff de `test/acceptance/001…004` respecto a `44c8b31`), CA-8 (`flutter analyze`), CA-9 (`ci.yml`) y CA-10 (constitución y `AGENTS.md`);
  - busca imports obsoletos con `grep` y revisa que `pubspec.lock` solo añada `material_ui` y `cupertino_ui` (RNF-3) y que `app_database.dart` no cambie (RNF-1).
- CA-11: recorrido manual del autor con `flutter run` en un dispositivo o simulador. Primero instala la versión de `master`, registra sesiones si no las hay e instala la nueva encima. Después recorre en claro y en oscuro el inicio, el formulario (alta, edición, errores, selector de tiempo, ayuda ⓘ, diálogo de descartar), el historial (borrado con confirmación), el calendario y los récords, y comprueba que el botón de volver dice "Atrás" al mantenerlo pulsado.
