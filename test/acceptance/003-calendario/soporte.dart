/// Soporte común de los tests de aceptación de la spec 003 (calendario).
///
/// "Hoy" fijo (jueves 15 de octubre de 2026, 18:30), reloj mutable,
/// repositorio real sobre drift en memoria, los "datos de ejemplo" de la spec
/// y el montaje de las pantallas (calendario, formulario de edición e inicio)
/// en español.
library;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/data/services/database/app_database.dart';
import 'package:spin_streak/domain/models/mes_calendario.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/routing/route_names.dart';
import 'package:spin_streak/ui/calendar/view_model/calendar_cubit.dart';
import 'package:spin_streak/ui/calendar/widgets/calendar_screen.dart';
import 'package:spin_streak/ui/core/themes/app_theme.dart';
import 'package:spin_streak/ui/home/view_model/home_cubit.dart';
import 'package:spin_streak/ui/home/widgets/home_screen.dart';
import 'package:spin_streak/ui/session_form/view_model/session_form_cubit.dart';
import 'package:spin_streak/ui/session_form/widgets/session_form_screen.dart';
import 'package:spin_streak/utils/result.dart';

/// "Hoy" de la spec: jueves 15 de octubre de 2026, 18:30 (hora local).
final DateTime hoy = DateTime(2026, 10, 15, 18, 30);

/// Día local sin hora.
DateTime dia(int anio, int mes, int d) => DateTime(anio, mes, d);

/// Día de octubre de 2026, sin hora.
DateTime oct(int d) => DateTime(2026, 10, d);

/// Día de septiembre de 2026, sin hora.
DateTime sep(int d) => DateTime(2026, 9, d);

// --- Textos de la spec ---

const String fechaHoy = 'jueves, 15 de octubre de 2026';
const String msgHoySinEntrenar =
    'Hoy aún no has entrenado. Registra una sesión con «Registrar sesión» en '
    'el inicio.';
const String msgSinSeleccion = 'Toca un día marcado para ver sus sesiones.';
const String msgSinDias =
    'Aún no hay días entrenados. Registra tu primera sesión con «Registrar '
    'sesión» en el inicio.';
const String msgErrorCarga = 'No se pudo cargar el calendario.';
const String msgBienvenidaInicio =
    'Aún no has registrado ninguna sesión. Toca «Registrar sesión» para '
    'empezar tu racha.';

// --- Datos de ejemplo de la spec ---

/// 10 de octubre, 8:00: 0:30:00, 12,5 km, 300 kcal.
const SessionData datos10Manana = SessionData(
  tiempo: Duration(minutes: 30),
  distancia: 12.5,
  calorias: 300,
  odometro: 1000,
);

/// 10 de octubre, 18:00: 0:35:20, 12,9 km, 310 kcal.
const SessionData datos10Tarde = SessionData(
  tiempo: Duration(minutes: 35, seconds: 20),
  distancia: 12.9,
  calorias: 310,
  odometro: 1012.9,
);

/// 14 de octubre, 19:00 (la spec no fija sus datos).
const SessionData datos14 = SessionData(
  tiempo: Duration(minutes: 40),
  distancia: 14.2,
  calorias: 350,
  odometro: 1030,
);

/// 3 de octubre, 19:00 (la spec no fija sus datos).
const SessionData datos3 = SessionData(
  tiempo: Duration(minutes: 30),
  distancia: 10.4,
  calorias: 250,
  odometro: 980,
);

/// 22 de septiembre, 19:00 (la spec no fija sus datos).
const SessionData datos22Sep = SessionData(
  tiempo: Duration(minutes: 30),
  distancia: 11.3,
  calorias: 260,
  odometro: 960,
);

/// Sesión de hoy a las 9:00 (CA-21, CA-27, CA-30, CA-33).
const SessionData datosHoy = SessionData(
  tiempo: Duration(minutes: 30),
  distancia: 12.3,
  calorias: 290,
  odometro: 1050,
);

/// Reloj mutable que se inyecta como `now`.
class Reloj {
  Reloj(this.ahora);

  DateTime ahora;

  DateTime call() => ahora;
}

/// Valor de un `Result` correcto; falla el test si es un error.
T valorDe<T>(Result<T> resultado) => switch (resultado) {
  Ok<T>(:final value) => value,
  _ => fail('El repositorio devolvió un error: $resultado'),
};

/// Base en memoria, repositorio real con reloj mutable y reloj del Cubit.
class Entorno {
  Entorno._(this.database, this.relojRepo, this.relojCubit, this.repo);

  factory Entorno.nuevo() {
    // Cada test usa su propia base en memoria: el aviso no aplica.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final database = AppDatabase(NativeDatabase.memory());
    final relojRepo = Reloj(hoy);
    final relojCubit = Reloj(hoy);
    final repo = SessionRepository(database: database, now: relojRepo.call);
    return Entorno._(database, relojRepo, relojCubit, repo);
  }

  final AppDatabase database;
  final Reloj relojRepo;
  final Reloj relojCubit;
  final SessionRepository repo;

  final List<CalendarCubit> _cubits = [];

  /// Registra [datos] con el reloj del repositorio en [instante].
  Future<void> registrarEn(DateTime instante, SessionData datos) async {
    relojRepo.ahora = instante;
    valorDe(await repo.addSession(datos));
    relojRepo.ahora = hoy;
  }

  /// Datos de ejemplo de la spec (ninguna sesión hoy).
  Future<void> datosDeEjemplo() async {
    await registrarEn(DateTime(2026, 9, 22, 19), datos22Sep);
    await registrarEn(DateTime(2026, 10, 3, 19), datos3);
    await registrarEn(DateTime(2026, 10, 10, 8), datos10Manana);
    await registrarEn(DateTime(2026, 10, 10, 18), datos10Tarde);
    await registrarEn(DateTime(2026, 10, 14, 19), datos14);
  }

  /// Sesión de hoy a las 9:00.
  Future<void> sesionHoy() => registrarEn(DateTime(2026, 10, 15, 9), datosHoy);

  Future<List<Session>> sesiones() async => valorDe(await repo.getSessions());

  /// Cubit del calendario con el reloj del Cubit (sin cargar).
  CalendarCubit nuevoCubit({SessionRepository? repositorio}) {
    final cubit = CalendarCubit(
      sessionRepository: repositorio ?? repo,
      now: relojCubit.call,
    );
    _cubits.add(cubit);
    return cubit;
  }

  Future<void> cerrar() async {
    for (final c in _cubits) {
      if (!c.isClosed) await c.close();
    }
    await database.close();
  }
}

/// Celdas con día (sin huecos) de un mes.
List<CeldaDia> celdasDe(MesCalendario mes) =>
    mes.semanas.expand((s) => s).whereType<CeldaDia>().toList();

/// Celda del día [d] del mes; falla si no existe o si está repetida.
CeldaDia celda(MesCalendario mes, int d) {
  final encontradas = celdasDe(mes).where((c) => c.dia.day == d).toList();
  expect(encontradas, hasLength(1), reason: 'Celda del día $d');
  return encontradas.single;
}

/// Números de los días entrenados de un mes, en orden.
List<int> entrenadosDe(MesCalendario mes) => [
  for (final c in celdasDe(mes))
    if (c.entrenado) c.dia.day,
];

// --- Montaje de pantallas ---

/// Inicializa intl en español.
Future<void> prepararIntl() async {
  Intl.defaultLocale = 'es';
  await initializeDateFormatting('es');
}

/// Deja avanzar el trabajo asíncrono real (drift) y repinta.
Future<void> asentar(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  await tester.pump(const Duration(seconds: 1));
}

/// Pantalla alta para que quepan el calendario y las sesiones del día.
void pantallaGrande(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 4000);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

/// Repositorio falso escrito a mano: la carga de sesiones falla.
class RepositorioQueFalla implements SessionRepository {
  @override
  Future<Result<List<Session>>> getSessions() async =>
      Result.error(Exception('fallo simulado'));

  @override
  Future<Result<List<DateTime>>> getTrainedDays() async =>
      Result.error(Exception('fallo simulado'));

  // Cualquier otro miembro del repositorio no se usa en estos tests.
  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Montaje de las pantallas con el entorno dado.
class Montaje {
  Montaje(this.entorno);

  final Entorno entorno;

  /// Último Cubit del calendario creado.
  CalendarCubit? cubit;

  Widget _calendario(SessionRepository repo) => BlocProvider<CalendarCubit>(
    create: (_) {
      final c = entorno.nuevoCubit(repositorio: repo);
      cubit = c;
      return c..cargar();
    },
    child: const CalendarScreen(),
  );

  Route<Object?>? _rutas(RouteSettings settings) {
    if (settings.name == RouteNames.sessionForm) {
      // El plan no indica dónde se declara `ResultadoFormulario`: la ruta se
      // tipa con `Object?`.
      return MaterialPageRoute<Object?>(
        settings: settings,
        builder: (_) => BlocProvider<SessionFormCubit>(
          create: (_) => SessionFormCubit(
            sessionRepository: entorno.repo,
            original: settings.arguments as Session?,
          ),
          child: const SessionFormScreen(),
        ),
      );
    }
    if (settings.name == RouteNames.calendar) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _calendario(entorno.repo),
      );
    }
    return null;
  }

  Future<void> _montar(WidgetTester tester, Widget home) async {
    await tester.runAsync(prepararIntl);
    pantallaGrande(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: home,
        onGenerateRoute: _rutas,
      ),
    );
    await asentar(tester);
  }

  /// Abre el calendario como pantalla inicial.
  Future<void> abrirCalendario(
    WidgetTester tester, {
    SessionRepository? repositorio,
  }) => _montar(tester, _calendario(repositorio ?? entorno.repo));

  /// Abre el inicio (spec 002) con el calendario y el formulario reales.
  Future<void> abrirInicio(WidgetTester tester) => _montar(
    tester,
    BlocProvider<HomeCubit>(
      create: (_) => HomeCubit(
        sessionRepository: entorno.repo,
        now: entorno.relojCubit.call,
      )..cargar(),
      child: const HomeScreen(),
    ),
  );
}

/// Toca el primer widget de [finder], tras hacerlo visible.
Future<void> tocar(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  await asentar(tester);
}

/// Toca el día [d] de la cuadrícula visible.
Future<void> tocarDia(WidgetTester tester, int d) =>
    tocar(tester, find.text('$d'));

/// Filas de sesión de los datos de la spec, identificadas por su texto
/// "tiempo · distancia" (texto único por fila; la hora puede repetirse entre
/// días distintos).
const String fila10Manana = '0:30:00 · 12,5 km';
const String fila10Tarde = '0:35:20 · 12,9 km';
const String fila14 = '0:40:00 · 14,2 km';
const String fila22Sep = '0:30:00 · 11,3 km';
const String filaHoy = '0:30:00 · 12,3 km';

/// Borra la sesión cuya fila muestra [fila] en el día seleccionado.
Future<void> borrarSesion(WidgetTester tester, String fila) async {
  await tocar(tester, find.text(fila));
  expect(find.text('Editar sesión'), findsOneWidget);
  await tocar(tester, find.byTooltip('Borrar'));
  await tocar(tester, find.text('Borrar').last);
}

/// "Atrás" del sistema (la spec no exige un botón concreto en la barra).
Future<void> atras(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await asentar(tester);
}

/// Campo de texto del formulario con la etiqueta [etiqueta].
Finder campo(String etiqueta) => find.widgetWithText(TextField, etiqueta);

/// Texto actual del campo con la etiqueta [etiqueta].
String textoDe(WidgetTester tester, String etiqueta) {
  final editable = find.descendant(
    of: campo(etiqueta),
    matching: find.byType(EditableText),
  );
  expect(editable, findsOneWidget, reason: 'Campo "$etiqueta"');
  return tester.widget<EditableText>(editable).controller.text;
}

/// Botón de flecha con el tooltip [tooltip].
IconButton flecha(WidgetTester tester, String tooltip) =>
    tester.widget<IconButton>(
      find.ancestor(
        of: find.byTooltip(tooltip),
        matching: find.byType(IconButton),
      ),
    );

/// Posición vertical del primer texto [texto].
double yDe(WidgetTester tester, String texto) =>
    tester.getTopLeft(find.text(texto).first).dy;
