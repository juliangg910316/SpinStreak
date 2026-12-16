# Plan 009 — Evolución semanal y mensual
Estado: listo

## 1. Qué ya existe en el código
- `SessionRepository.getSessions()` devuelve todas las sesiones (`Session` con `fecha`, `dia` local sin hora, `tiempo`, `distancia`, `calorias`). Basta para esta spec: **no se tocan el repositorio ni las tablas de drift**.
- `lib/utils/formatters.dart`: `formatearTiempo` (horas sin límite: `105:00:00`), `formatearKcal` (`1.200 kcal`), `formatearDias` (`1 día`, `0 días`, `1.000 días`).
- Patrón de pantalla con Cubit (`RecordsCubit`/`RecordsState`/`RecordsScreen`), `EstadoError`, `TarjetaAviso`, `Dimens`, `ColoresApp`.
- El inicio (`HomeScreen`) tiene una fila de 3 accesos (`_Acceso`) bajo "Explorar".

## 2. Archivos y responsabilidades
### domain
- `lib/domain/models/totales_periodo.dart` (nuevo, freezed): `TipoPeriodo` (enum) y `TotalesPeriodo`. RF-5.
- `lib/domain/evolution_calculator.dart` (nuevo, funciones puras con "hoy"): `calcularEvolucion` (RF-2, RF-3, RF-5 a RF-7) y `tituloPeriodo` (RF-4).

### utils
- `lib/utils/formatters.dart` (modificado): `formatearKmTotal` (`1.234,50 km`) y `formatearSesiones` (`1 sesión`, `0 sesiones`, `1.250 sesiones`; también la usa la spec 008). RNF de formatos.

### ui
- `lib/ui/evolution/view_model/evolution_state.dart` y `evolution_cubit.dart` (nuevos). RF-1, RF-8 a RF-10.
- `lib/ui/evolution/widgets/evolution_screen.dart` (nuevo): selector, lista y estados. RF-1 a RF-5, RF-9, RF-10.
- `lib/routing/route_names.dart`, `lib/routing/app_router.dart`, `lib/config/dependencies.dart` (modificados): ruta `/evolution` y `EvolutionCubit`.
- `lib/ui/home/widgets/home_screen.dart` (modificado): los accesos pasan a una cuadrícula de 3 columnas y se añade "Evolución" (Navegación).

## 3. Funciones puras (`lib/domain/evolution_calculator.dart`)
### `calcularEvolucion(sesiones, {tipo, hoy}) → List<TotalesPeriodo>` — RF-2, RF-3, RF-5 a RF-7
```
si sesiones está vacía → []
inicioDe(d) = semana: DateTime(d.year, d.month, d.day - (d.weekday - 1))   // lunes
              mes:    DateTime(d.year, d.month, 1)
siguiente(i) = semana: DateTime(i.year, i.month, i.day + 7)
               mes:    DateTime(i.year, i.month + 1, 1)
fin(i) = día anterior a siguiente(i)  (DateTime(s.year, s.month, s.day - 1))
diaHoy = DateTime(hoy.year, hoy.month, hoy.day)
masAntigua = mínimo de s.dia
grupos = agrupar sesiones por inicioDe(s.dia)        // SIEMPRE por `dia` (local), nunca por fecha UTC (RF-6)
periodos = []
i = inicioDe(diaHoy)
mientras i >= inicioDe(masAntigua):
  g = grupos[i] ?? []
  periodos.add(TotalesPeriodo(inicio: i, fin: fin(i),
     distancia: suma distancia, tiempo: suma tiempo, calorias: suma calorias,
     sesiones: g.length, dias: nº de `dia` distintos en g))
  i = anterior(i)   // semana: DateTime(i.year, i.month, i.day - 7); mes: DateTime(i.year, i.month - 1, 1)
devolver periodos  // del actual (índice 0) al más antiguo
```
Toda la aritmética de fechas con el constructor `DateTime(y, m, d ± n)` (días de calendario), nunca restando `Duration`: así el cambio de hora no desplaza días. Si alguna sesión tuviera un `dia` posterior a hoy (no debería), se ignora.

### `tituloPeriodo(periodo, {tipo, hoy}) → String` — RF-4
```
semana:
  si periodo.inicio == inicioDe(diaHoy)              → 'Esta semana'
  si periodo.inicio == inicioDe(diaHoy) - 7 días     → 'Semana pasada'
  si inicio.month == fin.month → '${inicio.day}–${fin.day} ${abr[fin.month]} ${fin.year}'   // '7–13 dic 2026'
  si no                        → '${inicio.day} ${abr[inicio.month]} – ${fin.day} ${abr[fin.month]} ${fin.year}'  // '28 dic – 3 ene 2027'
mes:
  si periodo.inicio == inicioDe(diaHoy) → 'Este mes'
  si no → '${nombre[inicio.month]} ${inicio.year}'   // 'Noviembre 2026'
abr = ene feb mar abr may jun jul ago sep oct nov dic (sin punto)
nombre = Enero … Diciembre (mayúscula inicial)
```
Guion de rango: `–` (U+2013, guion medio). Si cruza meses, con espacios alrededor; si no, sin espacios. Listas fijas en el dominio (sin `intl`): así no dependen de las abreviaturas de CLDR ("dic.", "sept").

## 4. Interfaz
### Estado y Cubit (`EvolutionCubit`)
- `cargar()`: `getSessions()` → Ok: `status: ready`, `hoy: _now()`, `semanas` y `meses` calculados con ese `hoy`, `sinSesiones: lista vacía`; Error: `status: error` (RF-10). Se llama al abrir la pantalla.
- `cambiarTipo(TipoPeriodo)`: solo cambia `tipo` (no recarga).
- Reloj inyectable `now` (por defecto `DateTime.now`), como `HomeCubit`.
- RF-8: el Cubit se crea nuevo cada vez que se abre la pantalla (factory en DI) y carga al abrir; las sesiones solo se pueden cambiar desde otras pantallas, así que al volver a "Evolución" los totales ya están recalculados. El selector vuelve a "Semanas" (estado inicial).

### Pantalla (`EvolutionScreen`)
- `AppBar(title: Text('Evolución'))`.
- `loading` → `CircularProgressIndicator`; `error` → `EstadoError('No se pudo cargar la evolución.')`; `ready` + `sinSesiones` → el selector (RF-1) y, en lugar de la lista, `TarjetaAviso` con el texto de RF-9 (corregido tras 009-T6: la spec solo sustituye la lista).
- `ready` con sesiones: `SegmentedButton<TipoPeriodo>` con los segmentos `'Semanas'` y `'Meses'` arriba y debajo un `ListView` con una `Card` por periodo (en el orden de la lista): título (`tituloPeriodo`) y cinco datos: `formatearKmTotal`, `formatearTiempo`, `formatearKcal`, `formatearSesiones`, `formatearDias`. Cada dato es un `Text` con el texto completo (p. ej. `'15,25 km'`), sin `Text.rich`.
- Periodo a cero (`sesiones == 0`): la tarjeta entera con `Opacity(opacity: 0.55)` (RNF: atenuado, pero legible).
- Diseño spec 005: mismos márgenes (`Dimens.margen`) y tarjetas que "Récords", sin el acento de la racha. Icono del acceso: `Icons.insights_rounded`.

### Ruta, navegación y DI
- `RouteNames.evolution = '/evolution'`; en `AppRouter`, `MaterialPageRoute<void>` con `BlocProvider(create: (_) => getIt<EvolutionCubit>()..cargar(), child: const EvolutionScreen())`.
- `dependencies.dart`: `registerFactory<EvolutionCubit>(() => EvolutionCubit(sessionRepository: getIt()))`.
- Inicio: la fila de accesos pasa a una **cuadrícula de 3 columnas** (filas de `Row` con `Expanded`; la segunda fila con huecos vacíos a la derecha para que todos los accesos midan lo mismo). Orden: Historial, Calendario, Récords / Evolución, (Exportar copia de la spec 008). `onTap: () => _abrir(RouteNames.evolution)` (recarga el inicio al volver, como los demás).

## 5. Cambios en drift
Ninguno.

## 6. Decisiones técnicas
- **Agrupar por `dia`, no por `fecha`**: `dia` es la fecha local fijada al registrar (misma clave que la racha), inmune al cambio de hora y a UTC (RF-6). Descartado: `fecha.toLocal()`, porque repetiría la lógica que ya resolvió el registro.
- **Calcular semanas y meses en `cargar()`** y no al cambiar de tipo: con 3 años de sesiones son ~160 semanas y ~36 meses, cálculo trivial (RNF de 1 s). Descartado: recalcular en cada cambio (más estado y sin ventaja).
- **Títulos en el dominio con listas fijas**: el texto exacto lo fija la spec; `DateFormat.MMM('es')` da "dic." y "sept.". Descartado: `intl` con limpieza de puntos (frágil ante cambios de CLDR).
- **Cuadrícula de 3 columnas en el inicio** con `Row`s: 5 accesos no caben legibles en una fila. Descartado: `GridView` dentro del `ListView` (anidar scrolls) y `Wrap` (anchos desiguales).
- **Lista con `ListView.builder`** para que 160 tarjetas se desplacen con fluidez.

## 7. Casos límite y su tratamiento
- Sin sesiones → `[]` en el dominio y RF-9 en la pantalla.
- Semana actual sin sesiones → aparece primero con ceros (el bucle empieza en `inicioDe(hoy)`).
- Semana que cruza meses/años → una sola semana (clave = lunes); en meses, cada sesión cuenta en el mes de su `dia`.
- Cambio de hora → `dia` local y aritmética con `DateTime(y, m, d)`.
- Varias sesiones el mismo día → suman, pero `dias` cuenta `dia` distintos.
- Sumas de `double` (`0.1 + 0.2`) → el formato a 2 decimales redondea.

## 8. Cobertura
| RF / RNF | Dónde |
| --- | --- |
| RF-1 | `EvolutionScreen` (selector, `Semanas` por defecto), ruta y acceso del inicio |
| RF-2, RF-3 | `calcularEvolucion` |
| RF-4 | `tituloPeriodo` |
| RF-5 | `TotalesPeriodo` + tarjeta de la pantalla |
| RF-6, RF-7 | `calcularEvolucion` (agrupado por `dia`, días distintos) |
| RF-8 | Cubit nuevo y `cargar()` al abrir la pantalla |
| RF-9, RF-10 | `EvolutionScreen` según el estado |
| RNF formatos | `formatearKmTotal`, `formatearSesiones`, `formatearTiempo`, `formatearKcal`, `formatearDias` |
| Navegación | `home_screen.dart`, `route_names.dart`, `app_router.dart`, `dependencies.dart` |

## 9. Verificación
- Tests unitarios del dominio (`test/domain/evolution_calculator_test.dart`) y de los formateadores; tests de widget de la pantalla con un repositorio en memoria.
- Tests de aceptación `test/acceptance/009-evolucion/` en verde.
- `dart format .`, `flutter analyze` y `flutter test` en verde. Mientras no existan los símbolos de una tarea posterior, `flutter analyze` dará errores **solo** en `test/acceptance/009-evolucion/` (tests escritos antes del código); cada tarea no debe añadir otros.
- Recorrido manual (autor): abrir "Evolución", cambiar Semanas/Meses, comprobar con el historial real los totales de esta semana y este mes, y el modo oscuro.

## 10. Interfaces para los tests
### domain
```dart
// lib/domain/models/totales_periodo.dart
enum TipoPeriodo { semana, mes }

@freezed
abstract class TotalesPeriodo with _$TotalesPeriodo {
  const factory TotalesPeriodo({
    required DateTime inicio,   // lunes (semana) o día 1 (mes), a las 00:00 locales
    required DateTime fin,      // domingo o último día del mes, a las 00:00 locales
    required double distancia,  // km, suma sin redondear
    required Duration tiempo,   // suma
    required int calorias,      // suma
    required int sesiones,      // nº de sesiones
    required int dias,          // nº de `dia` distintos
  }) = _TotalesPeriodo;
}

// lib/domain/evolution_calculator.dart (funciones puras)
/// Periodos desde el que contiene [hoy] (índice 0) hasta el de la sesión más
/// antigua, incluidos los vacíos (con ceros). Lista vacía si no hay sesiones.
/// Agrupa por `Session.dia`. Semanas de lunes a domingo.
List<TotalesPeriodo> calcularEvolucion(
  List<Session> sesiones, {
  required TipoPeriodo tipo,
  required DateTime hoy,
});

/// 'Esta semana', 'Semana pasada', '7–13 dic 2026', '28 dic – 3 ene 2027',
/// 'Este mes', 'Noviembre 2026'. Guion: '–' (U+2013).
String tituloPeriodo(
  TotalesPeriodo periodo, {
  required TipoPeriodo tipo,
  required DateTime hoy,
});
```

### utils
```dart
// lib/utils/formatters.dart (requiere Intl.defaultLocale = 'es')
String formatearKmTotal(double km);  // '15,25 km', '0,00 km', '1.234,50 km' (siempre 2 decimales y punto de miles)
String formatearSesiones(int n);     // '1 sesión', '0 sesiones', '3 sesiones', '1.250 sesiones'
// Ya existen: formatearTiempo(Duration) '0:45:00', '105:00:00';
// formatearKcal(int) '450 kcal', '1.050 kcal', '0 kcal'; formatearDias(int) '1 día', '0 días', '2 días'.
```

### ui/evolution
```dart
// lib/ui/evolution/view_model/evolution_state.dart (freezed)
enum EvolutionStatus { loading, ready, error }
const factory EvolutionState({
  @Default(EvolutionStatus.loading) EvolutionStatus status,
  @Default(TipoPeriodo.semana) TipoPeriodo tipo,
  @Default([]) List<TotalesPeriodo> semanas,  // calcularEvolucion(tipo: semana, hoy)
  @Default([]) List<TotalesPeriodo> meses,    // calcularEvolucion(tipo: mes, hoy)
  @Default(false) bool sinSesiones,
  DateTime? hoy,                              // el `now()` de la última carga
});

// lib/ui/evolution/view_model/evolution_cubit.dart
EvolutionCubit({required SessionRepository sessionRepository, DateTime Function() now = DateTime.now});
Future<void> cargar();                 // getSessions(): Ok → ready; Error → error
void cambiarTipo(TipoPeriodo tipo);

// lib/ui/evolution/widgets/evolution_screen.dart
const EvolutionScreen({super.key});    // lee el EvolutionCubit del contexto
```

Ruta: `RouteNames.evolution = '/evolution'` (sin argumentos, `MaterialPageRoute<void>`).

**Montaje en un test de widget** (igual que la spec 004): `Intl.defaultLocale = 'es'` y `await initializeDateFormatting('es')`; `MaterialApp(theme: AppTheme.light, …)`; `BlocProvider<EvolutionCubit>(create: (_) => EvolutionCubit(sessionRepository: repo, now: () => hoy)..cargar(), child: const EvolutionScreen())`. Para partir del inicio, `HomeScreen` con `HomeCubit(sessionRepository: repo, now: …)` y un `onGenerateRoute` que construya `RouteNames.evolution` como arriba (y `RouteNames.sessionForm` como en la spec 004 para registrar). Las sesiones de días anteriores se crean con un `SessionRepository(database: AppDatabase(NativeDatabase.memory()), now: () => <fecha>)` por fecha.

**Textos y elementos** (sin `Key`; se buscan por texto):

| Elemento | Texto / widget |
| --- | --- |
| Título | `'Evolución'` |
| Acceso del inicio | `'Evolución'` (icono `Icons.insights_rounded`) |
| Selector | `SegmentedButton<TipoPeriodo>` con `'Semanas'` y `'Meses'`; se cambia con `tester.tap(find.text('Meses'))` |
| Título de periodo | `tituloPeriodo(...)` |
| Datos de un periodo | `'15,25 km'`, `'0:45:00'`, `'450 kcal'`, `'1 sesión'`, `'1 día'` (cada uno en su propio `Text`) |
| Sin sesiones | `'Aún no hay evolución que mostrar. Registra tu primera sesión con «Registrar sesión» en el inicio.'` |
| Error de carga | `'No se pudo cargar la evolución.'` |

- Cada periodo es una `Card`; para comprobar a qué periodo pertenece un dato: `find.descendant(of: find.ancestor(of: find.text('Esta semana'), matching: find.byType(Card)), matching: find.text('15,25 km'))`.
- La lista es perezosa (`ListView.builder`): usar una pantalla alta o desplazar antes de buscar periodos lejanos.
