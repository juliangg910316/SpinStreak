# Tareas 009 — Evolución semanal y mensual
Estado: listo

Orden y paralelismo (workers de Orca): T1 y T3 en paralelo; T2 tras T1; T4 tras T2; T5 tras T3 y T4; T6 tras T5. Archivos compartidos con la spec 008: `lib/utils/formatters.dart` (T3), rutas y DI (T5) e inicio (T6): las tareas de la 008 que los tocan van después.

- [x] **T1. Modelo `TotalesPeriodo` y `calcularEvolucion`.** RF-2, RF-3, RF-5, RF-6, RF-7
  - Archivos: `lib/domain/models/totales_periodo.dart` (+ `build_runner`), `lib/domain/evolution_calculator.dart` (solo `calcularEvolucion`).
  - Tests: `test/domain/evolution_calculator_test.dart`: sin sesiones, solo hoy, huecos con ceros, semana que cruza año, varias sesiones el mismo día, sesión del 25 oct 2026 a las 0:30 (cambio de hora), semanas y meses.
  - Hecho cuando: los tests de la tarea y CA-1 a CA-6 de `test/acceptance/009-evolucion/` (cálculo) en verde.

- [x] **T2. `tituloPeriodo`.** RF-4
  - Archivos: `lib/domain/evolution_calculator.dart`.
  - Tests: en `test/domain/evolution_calculator_test.dart`: "Esta semana", "Semana pasada", mismo mes, cruce de mes y de año, "Este mes", "Noviembre 2026", las 12 abreviaturas.
  - Hecho cuando: tests de la tarea en verde.

- [x] **T3. Formateadores `formatearKmTotal` y `formatearSesiones`.** RNF de formatos (009) y RF-1 (008)
  - Archivos: `lib/utils/formatters.dart`.
  - Tests: `test/utils/formatters_test.dart` (crear o ampliar): `'0,00 km'`, `'15,25 km'`, `'1.234,50 km'`, `'0 sesiones'`, `'1 sesión'`, `'1.250 sesiones'`.
  - Hecho cuando: tests de la tarea en verde.

- [x] **T4. `EvolutionState` y `EvolutionCubit`.** RF-1 (tipo inicial), RF-8, RF-9, RF-10
  - Archivos: `lib/ui/evolution/view_model/evolution_state.dart` (+ `build_runner`), `evolution_cubit.dart`.
  - Tests: `test/ui/evolution/view_model/evolution_cubit_test.dart` con drift en memoria y un fake que falla: ready con semanas y meses, sinSesiones, error, `cambiarTipo`.
  - Hecho cuando: tests de la tarea en verde.

- [x] **T5. `EvolutionScreen`, ruta y DI.** RF-1 a RF-5, RF-9, RF-10
  - Archivos: `lib/ui/evolution/widgets/evolution_screen.dart`, `lib/routing/route_names.dart`, `lib/routing/app_router.dart`, `lib/config/dependencies.dart`.
  - Tests: `test/ui/evolution/widgets/evolution_screen_test.dart`: selector, datos de una tarjeta, periodo a cero atenuado, mensajes vacío y error.
  - Hecho cuando: tests de la tarea y CA-7, CA-8, CA-9, CA-11, CA-12 y CA-13 de aceptación en verde.

- [x] **T6. Accesos del inicio en cuadrícula de 3 columnas y acceso "Evolución".** RF-1, RF-8, Navegación
  - Archivos: `lib/ui/home/widgets/home_screen.dart`.
  - Tests: en el test de widget del inicio: los 4 accesos visibles en una pantalla de 360 dp de ancho, sin desbordamiento, y "Evolución" abre la pantalla.
  - Hecho cuando: tests de la tarea, CA-10 y CA-14 de aceptación y **todos** los de `test/acceptance/009-evolucion/` en verde; `flutter analyze` sin errores en `test/acceptance/009-evolucion/`.
