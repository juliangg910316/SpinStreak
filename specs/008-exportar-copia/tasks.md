# Tareas 008 — Exportar copia de seguridad
Estado: listo

Orden y paralelismo (workers de Orca): T1 y T2 en paralelo (y con 009-T1/T3); T3 tras T2; T4 tras T1, T3 y 009-T3; T5 tras T4 y 009-T5; T6 tras T5 y 009-T6. Archivos compartidos con la spec 009: `lib/utils/formatters.dart` (la 008 solo usa `formatearSesiones`, de 009-T3), rutas y DI (T5) e inicio (T6).

- [ ] **T1. Dependencia `share_plus`, `ShareService` y `BackupRepository`.** RF-4, RF-5, RF-6
  - Archivos: `pubspec.yaml`/`pubspec.lock` (`share_plus: ^13.3.1`), `lib/data/services/share/share_service.dart`, `lib/data/repositories/backup_repository.dart`.
  - Tests: `test/data/repositories/backup_repository_test.dart` con un `ShareService` falso: compartido → `Ok(true)`, cerrado → `Ok(false)`, excepción → `Error`.
  - Hecho cuando: tests de la tarea en verde y `flutter build apk --debug` compila (el plugin se integra en Android).

- [x] **T2. `FormatoCopia`, `nombreArchivoCopia` y `generarCsv`.** RF-4, RF-8, RF-9
  - Archivos: `lib/domain/models/formato_copia.dart`, `lib/domain/backup_export.dart`.
  - Tests: `test/domain/backup_export_test.dart`: BOM, cabecera, `\r\n`, decimales (`10`, `10,5`, `12,34`, `1234,5`), opcionales vacíos, escapado de `;`, comillas y saltos de línea, emojis, orden por fecha e id.
  - Hecho cuando: tests de la tarea y CA-8, CA-9, CA-10 (y la parte CSV de CA-12) de aceptación en verde.

- [ ] **T3. `generarJson`.** RF-10
  - Archivos: `lib/domain/backup_export.dart`.
  - Tests: en `test/domain/backup_export_test.dart`: claves y tipos, `null` en opcionales, desfase calculado con `timeZoneOffset` (incluido `+00:00`), orden.
  - Hecho cuando: tests de la tarea y CA-11 y CA-12 de aceptación en verde.

- [ ] **T4. `BackupState` y `BackupCubit`.** RF-1, RF-3 a RF-7
  - Archivos: `lib/ui/backup/view_model/backup_state.dart` (+ `build_runner`), `backup_cubit.dart`.
  - Tests: `test/ui/backup/view_model/backup_cubit_test.dart` con drift en memoria y un `BackupRepository` falso: ready/numSesiones, error de carga, exportar CSV y JSON (nombre y contenido), cerrado sin aviso, errores con aviso, doble llamada ignorada, sesiones intactas.
  - Hecho cuando: tests de la tarea en verde.

- [ ] **T5. `BackupScreen`, ruta y DI.** RF-1 a RF-3, RF-5, RF-6
  - Archivos: `lib/ui/backup/widgets/backup_screen.dart`, `lib/routing/route_names.dart`, `lib/routing/app_router.dart`, `lib/config/dependencies.dart`.
  - Tests: `test/ui/backup/widgets/backup_screen_test.dart`: número de sesiones, explicaciones, botones desactivados sin sesiones, aviso de error, cerrar sin aviso.
  - Hecho cuando: tests de la tarea y CA-1 a CA-7 de aceptación en verde.

- [ ] **T6. Acceso "Exportar copia" en el inicio.** Navegación
  - Archivos: `lib/ui/home/widgets/home_screen.dart` (segunda fila de la cuadrícula de 009-T6, tras "Evolución").
  - Tests: en el test de widget del inicio: los 5 accesos visibles en 360 dp sin desbordamiento; "Exportar copia" abre su pantalla.
  - Hecho cuando: tests de la tarea, CA-13 y **todos** los de `test/acceptance/008-exportar-copia/` en verde; `flutter analyze` sin errores ni avisos en todo el proyecto.
