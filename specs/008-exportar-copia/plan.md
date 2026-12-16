# Plan 008 — Exportar copia de seguridad
Estado: listo

## 1. Qué ya existe en el código
- `SessionRepository.getSessions()` devuelve todas las sesiones (de la más reciente a la más antigua). Basta para leerlas: **no se tocan las tablas de drift**.
- `formatearSesiones` (`'12 sesiones'`, `'1 sesión'`, `'1.250 sesiones'`) la añade la spec 009 (tarea 009-T3) en `lib/utils/formatters.dart`; aquí se reutiliza.
- Patrón de pantalla con Cubit, `EstadoError`, `TarjetaAviso`, `mostrarAviso` (`lib/ui/core/ui/aviso.dart`).
- Nada en el proyecto abre el menú Compartir del sistema.

## 2. Dependencia nueva (EXCEPCIÓN: la aprueba el autor)
- **`share_plus: ^13.3.1`** (Flutter Community, Android/iOS; necesita Dart ≥ 3.10 y Flutter ≥ 3.38.1, compatible con el proyecto). Abre la hoja Compartir nativa con un archivo y dice si se compartió o se cerró (`ShareResultStatus.success | dismissed | unavailable`). No pide permisos ni usa red.
- **Alternativa descartada:** un `MethodChannel` propio con código Kotlin (`Intent.ACTION_SEND` + `FileProvider`) y Swift (`UIActivityViewController`). Ahorra la dependencia, pero añade código nativo a dos plataformas y un `FileProvider` que mantener: más riesgo que valor en un proyecto personal.
- `path_provider` no hace falta: `share_plus` acepta el archivo en memoria (`XFile.fromData`) y lo escribe en su carpeta temporal.

## 3. Archivos y responsabilidades
### domain
- `lib/domain/models/formato_copia.dart` (nuevo): `enum FormatoCopia { csv, json }`.
- `lib/domain/backup_export.dart` (nuevo, funciones puras): `nombreArchivoCopia`, `generarCsv`, `generarJson`. RF-4, RF-8 a RF-10.

### data
- `lib/data/services/share/share_service.dart` (nuevo): única clase que importa `share_plus`. `compartirArchivo(nombre, bytes, mimeType)` → `bool` (true = compartido, false = cerrado sin destino); lanza si falla.
- `lib/data/repositories/backup_repository.dart` (nuevo): la UI no puede importar `data/services` (reglas de capas). Envuelve el servicio y devuelve `Result<bool>`. RF-4 a RF-6.

### ui
- `lib/ui/backup/view_model/backup_state.dart` y `backup_cubit.dart` (nuevos). RF-1, RF-3 a RF-7.
- `lib/ui/backup/widgets/backup_screen.dart` (nuevo). RF-1 a RF-3, RF-5, RF-6.
- `lib/routing/route_names.dart`, `lib/routing/app_router.dart`, `lib/config/dependencies.dart` (modificados): ruta `/backup`, `ShareService`, `BackupRepository` y `BackupCubit`.
- `lib/ui/home/widgets/home_screen.dart` (modificado): acceso "Exportar copia" en la cuadrícula que crea la spec 009 (segunda fila, tras "Evolución").
- `pubspec.yaml` / `pubspec.lock`: `share_plus`.

## 4. Funciones puras (`lib/domain/backup_export.dart`)
Las tres reciben las sesiones en cualquier orden y las ordenan por `fecha` ascendente y, si coincide, por `id` ascendente (orden de registro). Sin `intl` (el formato del archivo es fijo, no depende del idioma del móvil).

### `nombreArchivoCopia(formato, hoy)` — RF-4
`'rueda-viva-${yyyy}-${MM}-${dd}.${csv|json}'` con la fecha local de `hoy`.

### `generarCsv(sesiones)` — RF-8, RF-9
```
salida = '\uFEFF' + cabecera + '\r\n'
por cada sesión ordenada:
  campos = [
    dd/MM/yyyy de fecha (con ceros: '10/07/2026'),
    H:mm de fecha ('8:05', '18:00'),
    H:mm:ss de tiempo ('1:05:20', '0:30:00'),
    decimal(distancia), entero(calorias), decimal(odometro),
    velocidadMax ?? '', pulsoMax ?? '', escapar(nota ?? '')
  ]
  salida += campos.join(';') + '\r\n'
decimal(x): como mucho 2 decimales, sin ceros sobrantes, coma decimal y sin miles:
  redondear a 2 decimales; si es entero → '10'; si no → quitar ceros finales y cambiar '.' por ',' ('12,34', '1234,5')
entero(n): n.toString() ('1200')
escapar(t): si contiene ';', '"', '\n' o '\r' → '"' + t.replaceAll('"', '""') + '"'; si no, t
```
Cabecera exacta: `Fecha;Hora;Tiempo;Distancia (km);Calorías (kcal);Odómetro (km);Velocidad máxima (km/h);Pulso máximo (ppm);Nota`. Fin de línea `\r\n` (RFC 4180, el que espera Excel), también tras la última fila.

### `generarJson(sesiones, {exportado})` — RF-10
```
{
  "app": "Rueda Viva", "formato": 1, "exportado": iso(exportado),
  "sesiones": [ { "fecha": iso(s.fecha), "dia": "yyyy-MM-dd", "tiempoSegundos": s.tiempo.inSeconds,
                  "distanciaKm": s.distancia, "calorias": s.calorias, "odometroKm": s.odometro,
                  "velocidadMaxKmh": s.velocidadMax, "pulsoMax": s.pulsoMax, "nota": s.nota } ... ]
}
iso(d) = 'yyyy-MM-ddTHH:mm:ss' local + desfase de d.timeZoneOffset como '+hh:mm' / '-hh:mm' ('+00:00' si es 0)
```
Con `jsonEncode` de `dart:convert` y `JsonEncoder.withIndent('  ')` (legible). Los `double` sin parte decimal se escriben como enteros (`10`, no `10.0`), como piden los casos límite de la spec; `10.5` y `10.25` tal cual (corregido tras la validación: `jsonEncode` escribe `10.0`, así que se convierte antes el valor: `x == x.truncateToDouble() ? x.toInt() : x`).

## 5. Interfaz
### Estado y Cubit (`BackupCubit`)
- `cargar()`: `getSessions()` → Ok: `status: ready`, `numSesiones`; Error: `status: error`.
- `exportar(FormatoCopia)`:
  ```
  si exportando → return
  emitir exportando: true, aviso: null
  r = await sessionRepository.getSessions()                     // datos frescos
  si Error → emitir exportando: false, aviso: AvisoBackup.error   // RF-6
  hoy = now()
  texto = formato == csv ? generarCsv(lista) : generarJson(lista, exportado: hoy)
  c = await backupRepository.compartirArchivo(nombre: nombreArchivoCopia(formato, hoy),
        bytes: utf8.encode(texto), mimeType: csv ? 'text/csv' : 'application/json')
  Ok(true)  → exportando: false, aviso: null    // compartido: sin mensaje (la hoja ya confirma)
  Ok(false) → exportando: false, aviso: null    // cerrado sin destino (RF-5)
  Error     → exportando: false, aviso: AvisoBackup.error   // RF-6
  ```
  Nunca escribe en el repositorio de sesiones (RF-7).
- Reloj inyectable `now` (por defecto `DateTime.now`).

### Pantalla (`BackupScreen`)
- `AppBar(title: Text('Exportar copia'))`.
- `loading` → progreso; `error` → `EstadoError('No se pudo exportar la copia. Inténtalo de nuevo.')`.
- `ready`: en una columna con desplazamiento:
  - si `numSesiones == 0`: `TarjetaAviso` con el texto de RF-3;
  - si no: `Text(formatearSesiones(numSesiones))` (`'2 sesiones'`);
  - `FilledButton.icon` `'Exportar CSV'` y debajo `Text('Para abrirlo en una hoja de cálculo.')`;
  - `FilledButton.icon` `'Exportar JSON'` y debajo `Text('Copia completa para restaurarla en el futuro.')`;
  - botones con `onPressed: null` si `numSesiones == 0` o `exportando` (RF-3).
- `BlocListener` sobre `aviso`: con `AvisoBackup.error`, `mostrarAviso(ScaffoldMessenger.of(context), <texto de RF-6>, icono: Icons.error_outline_rounded)` (como el error de guardado del formulario); después `limpiarAviso()`.
- Icono del acceso del inicio: `Icons.download_rounded`.

### Ruta, navegación y DI
- `RouteNames.backup = '/backup'`; en `AppRouter`, `MaterialPageRoute<void>` con `BlocProvider(create: (_) => getIt<BackupCubit>()..cargar(), child: const BackupScreen())`.
- `dependencies.dart`: `registerLazySingleton<ShareService>(ShareService.new)`, `registerLazySingleton<BackupRepository>(() => BackupRepository(shareService: getIt()))`, `registerFactory<BackupCubit>(() => BackupCubit(sessionRepository: getIt(), backupRepository: getIt()))`.
- Inicio: acceso `'Exportar copia'` en la segunda fila de la cuadrícula, tras `'Evolución'`, con `_abrir(RouteNames.backup)`.

## 6. Cambios en drift
Ninguno.

## 7. Decisiones técnicas
- **Generar el contenido en el dominio** (texto) y compartir en `data`: el formato es lógica pura y se prueba sin plataforma. Descartado: generarlo en el repositorio (mezcla formato y E/S).
- **`BackupRepository` separado de `SessionRepository`**: compartir no es acceso a sesiones; así los tests de la pantalla sustituyen solo el envío (fake a mano) y siguen usando el repositorio de sesiones real en memoria. Descartado: añadir `compartir` a `SessionRepository`.
- **Releer las sesiones al exportar** (no reutilizar las de `cargar()`): exporta siempre lo último guardado.
- **Formato del CSV sin `intl`**: "Excel en español" es un formato de archivo fijo (`;` y coma, sin miles), no el idioma del móvil. Descartado: `NumberFormat('es')`, que añade punto de miles a partir de 5 cifras y cambia si cambia CLDR.
- **Sin mensaje de éxito**: la hoja Compartir ya confirma; la spec solo pide mensaje en el error (RF-6) y ninguno al cancelar (RF-5).

## 8. Casos límite y su tratamiento
- Sin sesiones → botones desactivados (no se genera archivo vacío).
- Notas con `;`, comillas, saltos de línea, acentos y emojis → `escapar` + UTF-8 con BOM.
- Horario de verano/invierno → cada `fecha` con su propio `timeZoneOffset`.
- Doble toque rápido → `exportando` desactiva los botones e ignora la segunda llamada.

## 9. Cobertura
| RF | Dónde |
| --- | --- |
| RF-1, RF-2, RF-3 | `BackupScreen` + `BackupCubit.cargar()` |
| RF-4 | `nombreArchivoCopia` + `BackupCubit.exportar` + `BackupRepository`/`ShareService` |
| RF-5, RF-6 | `BackupCubit.exportar` (`Ok(false)` / `Error`) + aviso en la pantalla |
| RF-7 | `BackupCubit` solo llama a `getSessions()` |
| RF-8, RF-9 | `generarCsv` |
| RF-10 | `generarJson` |
| Navegación | `home_screen.dart`, rutas y DI |

## 10. Verificación
- Tests unitarios del dominio (`test/domain/backup_export_test.dart`), del repositorio con un `ShareService` falso y de la pantalla/Cubit con un `BackupRepository` falso.
- Tests de aceptación `test/acceptance/008-exportar-copia/` en verde.
- `dart format .`, `flutter analyze` y `flutter test` en verde. Mientras falten símbolos de tareas posteriores, `flutter analyze` dará errores **solo** en `test/acceptance/008-exportar-copia/`.
- Recorrido manual (autor, en el móvil): exportar CSV y abrirlo en una hoja de cálculo (columnas bien separadas, acentos y comas decimales correctos); exportar JSON y guardarlo en Drive o Archivos; cerrar la hoja sin elegir destino (sin error).

## 11. Interfaces para los tests
### domain
```dart
// lib/domain/models/formato_copia.dart
enum FormatoCopia { csv, json }

// lib/domain/backup_export.dart (funciones puras; ordenan por fecha y luego id, ascendente)
String nombreArchivoCopia(FormatoCopia formato, DateTime hoy); // 'rueda-viva-2026-12-16.csv'
String generarCsv(List<Session> sesiones);  // empieza por '\uFEFF'; líneas terminadas en '\r\n' (también la última)
String generarJson(List<Session> sesiones, {required DateTime exportado});
```
**Zona horaria en los tests:** los tests se ejecutan en la zona del equipo (el CI está en UTC; el Mac del autor, en otra). Los desfases de `fecha` y `exportado` del JSON son `fecha.timeZoneOffset` de cada `DateTime` local: el test debe calcular el sufijo esperado a partir de ese `DateTime` (p. ej. `+02:00` en Madrid en julio, `+00:00` en UTC), no fijarlo como literal. La parte `yyyy-MM-ddTHH:mm:ss` sí es fija (hora local con la que se creó la sesión).

**JSON:** las claves y tipos de RF-10; con `jsonDecode`, `distanciaKm` de 10 km puede llegar como `10.0` (comparar como número). Va con sangría de 2 espacios (no se compara el texto exacto, sino el objeto leído).

### data
```dart
// lib/data/repositories/backup_repository.dart
class BackupRepository {
  BackupRepository({required ShareService shareService});
  /// Abre el menú Compartir con un archivo. Ok(true): compartido; Ok(false):
  /// el usuario lo cerró sin destino; Error: no se pudo abrir.
  Future<Result<bool>> compartirArchivo({
    required String nombre,
    required List<int> bytes,
    required String mimeType,   // 'text/csv' o 'application/json'
  });
}
```
Los tests sustituyen `BackupRepository` por un fake escrito a mano (`implements BackupRepository`) que guarda el último `nombre` y `bytes` (`utf8.decode(bytes)` para leer el contenido) y devuelve lo que el test elija. No necesitan `ShareService`.

### ui/backup
```dart
// lib/ui/backup/view_model/backup_state.dart (freezed)
enum BackupStatus { loading, ready, error }
enum AvisoBackup { error }
const factory BackupState({
  @Default(BackupStatus.loading) BackupStatus status,
  @Default(0) int numSesiones,
  @Default(false) bool exportando,
  AvisoBackup? aviso,
});

// lib/ui/backup/view_model/backup_cubit.dart
BackupCubit({
  required SessionRepository sessionRepository,
  required BackupRepository backupRepository,
  DateTime Function() now = DateTime.now,
});
Future<void> cargar();                       // 1 llamada a getSessions()
Future<void> exportar(FormatoCopia formato); // otra llamada a getSessions() + compartirArchivo
void limpiarAviso();

// lib/ui/backup/widgets/backup_screen.dart
const BackupScreen({super.key});             // lee el BackupCubit del contexto
```
Ruta: `RouteNames.backup = '/backup'` (sin argumentos, `MaterialPageRoute<void>`).

**Montaje en un test de widget** (como la spec 004): `Intl.defaultLocale = 'es'` y `initializeDateFormatting('es')`; `MaterialApp(theme: AppTheme.light, …)`; `BlocProvider<BackupCubit>(create: (_) => BackupCubit(sessionRepository: repo, backupRepository: fake, now: () => hoy)..cargar(), child: const BackupScreen())`. Para partir del inicio, `HomeScreen` con `HomeCubit(sessionRepository: repo, now: …)` y un `onGenerateRoute` que construya `RouteNames.backup` como arriba. Para "falla la carga al exportar" (CA-6), un fake de `SessionRepository` cuyo `getSessions()` devuelva `Ok` la primera vez (`cargar`) y `Result.error(...)` la segunda (`exportar`).

**Textos** (sin `Key`; se buscan por texto):

| Elemento | Texto |
| --- | --- |
| Título y acceso del inicio | `'Exportar copia'` (acceso con `Icons.download_rounded`) |
| Número de sesiones | `'2 sesiones'`, `'1 sesión'` |
| Botones | `'Exportar CSV'`, `'Exportar JSON'` (`FilledButton`; desactivado = `onPressed == null`) |
| Explicaciones | `'Para abrirlo en una hoja de cálculo.'`, `'Copia completa para restaurarla en el futuro.'` |
| Sin sesiones | `'Aún no hay sesiones que exportar. Registra tu primera sesión con «Registrar sesión» en el inicio.'` |
| Error (aviso al exportar, o en lugar de la pantalla si falla `cargar()`) | `'No se pudo exportar la copia. Inténtalo de nuevo.'` |

- Para comprobar si un botón está desactivado: `tester.widget<ButtonStyleButton>(find.ancestor(of: find.text('Exportar CSV'), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton))).onPressed == null` (`FilledButton.icon` crea una subclase de `FilledButton`).
