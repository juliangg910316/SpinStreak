# MEMORY.md -- Rueda Viva (SpinStreak)

## Estado actual (2026-12-16)
- **Specs 001 a 007 `implementadas`**, todas con tests de aceptación en `test/acceptance/` (001–004; 007), validadas y con el recorrido manual del autor. El detalle de cada una está en `specs/NNN-*/`.
  - MVP: 001 registro, 002 rachas, 003 calendario, 004 récords (5, con calorías desde la Fase 2). 005 diseño "Fuego" (claro/oscuro, Figtree + Bricolage). 006 nombre "Rueda Viva" y logo (iconos con `tool/generar_iconos.sh --instalar`). 007 migración a `material_ui`/`cupertino_ui` (Fase 3).
- Plan de agentes en Orca: Fases 0 a 3 hechas (tests activados y protegidos por hook, tests retroactivos, récord de calorías, migración). 155 tests; `flutter analyze` sin avisos y el CI tampoco tolera `info`.
- BD en `schemaVersion` 2. Android: Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20. Flutter 3.50.2 (local y CI).
- En el móvil está la APK **release** (instalada desde cero el 2026-10-16); para leer la BD por `adb` hay que instalar la debug.
- Diseño de referencia: https://claude.ai/artifact/Lb8Ea2k8nbwZStQ324fmuc.

## Decisiones (y por qué)
- Android e iOS, uso personal, datos solo locales: no necesita backend.
- Racha estrictamente diaria, sin comodines (autor). No se registran días pasados: evita "rellenar" rachas. **Riesgo aceptado**: una sesión olvidada o borrada rompe la racha.
- Sin copia de seguridad hasta la v2: **riesgo aceptado** de perder datos al desinstalar o cambiar de móvil.
- Columna `dia` local (`yyyy-MM-dd`) calculada al registrar: clave de la racha y del agrupado. Fila de drift `SessionRow` (no choca con `Session`).
- Identificadores sin cambiar (`com.juliangg.spin_streak`, `spinStreak`, BD `spinstreak`): cambiarlos instalaría otra app o perdería datos.
- Sin streams: `Future<Result<T>>` y `cargar()` tras cada acción (el autor prefiere control explícito). `freezed` en modelos y estados. Validaciones en `lib/domain/`.
- Tiempo como `Duration` con selector propio (`CupertinoPicker`, máx. 05:00:00). Entrada numérica con coma o punto, sin miles.
- RC-3 también cubre los textos propios de Flutter: traducciones de `material_ui` (`SpinStreakApp.localizationsDelegates`), `locale: es`.
- SDD: el autor solo aprueba la spec; plan y tareas pasan a `listo` salvo excepciones de la skill `sdd`. Tests de aceptación por QA (no lee `lib/`), validador de solo lectura, Dev con Sonnet. Solo el PM actualiza `MEMORY.md` (evita choques entre ramas).
- Tests sin dependencias nuevas: `flutter_test`, fakes a mano, drift en memoria.
- Calendario con cuadrícula propia (sin `table_calendar`). v2: evolución semanal/mensual y diferencia de odómetro.

## Errores a evitar
- En "Interfaces para los tests", copiar los textos visibles ya resueltos del código (unidades y formato), no la plantilla. La hora de las filas es `H:mm` (`8:00`): dar un ejemplo de una cifra.
- Los tipos de `material_ui` y del SDK son clases distintas: una migración a medias no compila. Los tests nuevos de UI importan `material_ui`, nunca `material.dart`.
- Al cambiar imports en `test/acceptance/`, sección "Adaptación mecánica" en el plan y encargo 4 de QA; nunca el Dev.
- No controlar el móvil del autor con `adb shell input`: lo interactivo lo prueba el autor. `adb` solo para instalar, capturar o leer la BD.
- Antes de un "Hecho cuando" visual, `flutter devices`. Comprobaciones visuales en el simulador de iOS (`xcrun simctl ui booted appearance dark|light`, `xcrun simctl io booted screenshot`); para ver una pantalla, cambiar temporalmente `initialRoute`. Los estilos de icono de iOS se cambian en «Personalizar».
- En el Mac no hay `node`: la BD del simulador (`xcrun simctl get_app_container booted com.juliangg.spinStreak data` → `Documents/spinstreak.sqlite`) se lee con `python3` + `sqlite3` en `?mode=ro`.
- Probar migraciones sin tocar datos reales: copiar antes la BD (`adb exec-out run-as com.juliangg.spin_streak cat app_flutter/spinstreak.sqlite`; solo con la APK debug, que se instala encima con `adb install -r` sin perder datos), probar con una BD de prueba y restaurar. Si el móvil se desconecta, avisar al autor de que no toque datos hasta restaurar. En Git Bash, `MSYS_NO_PATHCONV=1`.
- Con BD de prueba cargadas por `cargar_bd.sh` se perdieron escrituras (causa sin identificar; en el uso normal la app guarda bien). Leer el archivo tras cada escritura para detectarlo.
- Si una tarea solo se puede probar desde una pantalla que aún no existe, decidir con el autor si se pospone la comprobación.

## Próximos pasos
- Sin spec en curso. Pendiente decidir con el autor la siguiente fase del plan de agentes (p. ej. tareas en paralelo con workers de Orca).
