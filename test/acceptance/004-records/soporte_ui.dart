/// Soporte de los tests de widget de la spec 004: monta la pantalla de
/// récords, el inicio y el formulario con el repositorio real (drift en
/// memoria) o con repositorios falsos escritos a mano, en español y con el
/// reloj fijado.
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/routing/route_names.dart';
import 'package:spin_streak/ui/core/themes/app_theme.dart';
import 'package:spin_streak/ui/home/view_model/home_cubit.dart';
import 'package:spin_streak/ui/home/widgets/home_screen.dart';
import 'package:spin_streak/ui/records/view_model/records_cubit.dart';
import 'package:spin_streak/ui/records/widgets/records_screen.dart';
import 'package:spin_streak/ui/session_form/view_model/session_form_cubit.dart';
import 'package:spin_streak/ui/session_form/view_model/session_form_state.dart';
import 'package:spin_streak/ui/session_form/widgets/session_form_screen.dart';
import 'package:spin_streak/utils/result.dart';

import 'soporte.dart';

/// Nombres de los récords, de arriba abajo.
const String nombreTiempo = 'Sesión más larga';
const String nombreDistancia = 'Mayor distancia';
const String nombreCalorias = 'Más calorías';
const String nombreVelocidad = 'Mayor velocidad máxima';
const String nombrePulso = 'Mayor pulso máximo';
const List<String> nombresRecords = [
  nombreTiempo,
  nombreDistancia,
  nombreCalorias,
  nombreVelocidad,
  nombrePulso,
];

const String msgSinRecords =
    'Aún no hay récords. Registra tu primera sesión con «Registrar sesión» '
    'en el inicio.';
const String msgErrorCarga = 'No se pudieron cargar los récords.';
const String msgErrorGuardado =
    'No se pudo guardar la sesión. Inténtalo de nuevo.';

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

/// Pantalla grande para que quepan los cinco récords y el formulario.
void pantallaGrande(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

/// Repositorio falso escrito a mano: la carga de sesiones falla.
class RepositorioQueNoCarga implements SessionRepository {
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

/// Repositorio falso escrito a mano: lee del repositorio real, pero el alta
/// de sesiones falla.
class RepositorioQueNoGuarda implements SessionRepository {
  RepositorioQueNoGuarda(this.real);

  final SessionRepository real;

  @override
  Future<Result<List<Session>>> getSessions() => real.getSessions();

  @override
  Future<Result<List<DateTime>>> getTrainedDays() => real.getTrainedDays();

  @override
  Future<Result<void>> addSession(SessionData datos) async =>
      Result.error(Exception('fallo simulado'));

  @override
  Future<Result<void>> updateSession(int id, SessionData datos) =>
      real.updateSession(id, datos);

  @override
  Future<Result<void>> deleteSession(int id) => real.deleteSession(id);

  // Cualquier otro miembro del repositorio no se usa en estos tests.
  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Montaje de las pantallas con un repositorio dado, sin `getIt`.
class Montaje {
  Montaje(this.repo);

  final SessionRepository repo;

  /// Último Cubit del formulario creado.
  SessionFormCubit? formCubit;

  final List<Future<void> Function()> _cierres = [];

  Route<Object?>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == RouteNames.sessionForm) {
      return MaterialPageRoute<ResultadoFormulario>(
        settings: settings,
        builder: (_) => BlocProvider<SessionFormCubit>(
          create: (_) {
            final cubit = SessionFormCubit(
              sessionRepository: repo,
              original: settings.arguments as Session?,
            );
            formCubit = cubit;
            return cubit;
          },
          child: const SessionFormScreen(),
        ),
      );
    }
    if (settings.name == RouteNames.records) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => BlocProvider<RecordsCubit>(
          create: (_) => RecordsCubit(sessionRepository: repo)..cargar(),
          child: const RecordsScreen(),
        ),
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
        onGenerateRoute: onGenerateRoute,
      ),
    );
    await asentar(tester);
  }

  /// Abre la pantalla de récords como pantalla inicial.
  Future<void> abrirRecords(WidgetTester tester) => _montar(
    tester,
    BlocProvider<RecordsCubit>(
      create: (_) => RecordsCubit(sessionRepository: repo)..cargar(),
      child: const RecordsScreen(),
    ),
  );

  /// Abre el inicio (spec 002) con el reloj fijado en "hoy".
  Future<void> abrirInicio(WidgetTester tester) async {
    final cubit = HomeCubit(sessionRepository: repo, now: () => hoy);
    _cierres.add(cubit.close);
    await _montar(
      tester,
      BlocProvider<HomeCubit>(
        create: (_) => cubit..cargar(),
        child: const HomeScreen(),
      ),
    );
  }

  Future<void> cerrar() async {
    for (final c in _cierres) {
      await c();
    }
  }
}

/// Tarjeta (`Card`) del récord con el nombre [nombre].
Finder tarjeta(String nombre) =>
    find.ancestor(of: find.text(nombre), matching: find.byType(Card));

/// Texto [texto] dentro de la tarjeta del récord [nombre].
Finder enTarjeta(String nombre, String texto) =>
    find.descendant(of: tarjeta(nombre), matching: find.text(texto));

/// Comprueba que la tarjeta del récord [nombre] muestra [valor] y [fecha].
void esperarRecord(String nombre, String valor, String fecha) {
  expect(tarjeta(nombre), findsOneWidget, reason: 'Tarjeta "$nombre"');
  expect(enTarjeta(nombre, valor), findsOneWidget, reason: '$nombre: $valor');
  expect(enTarjeta(nombre, fecha), findsOneWidget, reason: '$nombre: $fecha');
}

/// Comprueba que la tarjeta del récord [nombre] muestra solo "Sin datos".
void esperarSinDatos(String nombre) {
  expect(tarjeta(nombre), findsOneWidget, reason: 'Tarjeta "$nombre"');
  expect(enTarjeta(nombre, 'Sin datos'), findsOneWidget, reason: nombre);
  for (final unidad in ['km', 'kcal', 'km/h', 'ppm', '2026']) {
    expect(
      find.descendant(
        of: tarjeta(nombre),
        matching: find.textContaining(unidad),
      ),
      findsNothing,
      reason: '$nombre "Sin datos" no muestra valor ni fecha ($unidad)',
    );
  }
  expect(
    find.descendant(
      of: tarjeta(nombre),
      matching: find.byIcon(Icons.chevron_right_rounded),
    ),
    findsNothing,
    reason: '$nombre "Sin datos" no tiene chevron',
  );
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

/// Escribe [texto] en el campo con la etiqueta [etiqueta].
Future<void> escribir(
  WidgetTester tester,
  String etiqueta,
  String texto,
) async {
  final f = campo(etiqueta);
  await tester.ensureVisible(f);
  await tester.enterText(f, texto);
  await tester.pump();
}

/// Toca el primer widget de [finder], tras hacerlo visible.
Future<void> tocar(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  await asentar(tester);
}

/// Rellena el formulario abierto (nuevo) y pulsa "Guardar". El tiempo se
/// fija con el Cubit del formulario (el selector se prueba en la spec 001).
/// Si el caso no dice las calorías, son 300 (menos que las 500 de S1).
Future<void> rellenarYGuardar(
  WidgetTester tester,
  Montaje m, {
  required Duration tiempo,
  required String distancia,
  String calorias = '300',
  String? velocidadMax,
  String? pulsoMax,
}) async {
  m.formCubit!.cambiarTiempo(tiempo);
  await asentar(tester);
  await escribir(tester, 'Distancia', distancia);
  await escribir(tester, 'Calorías', calorias);
  await escribir(tester, 'Odómetro', '1500');
  if (velocidadMax != null) {
    await escribir(tester, 'Velocidad máxima (opcional)', velocidadMax);
  }
  if (pulsoMax != null) {
    await escribir(tester, 'Pulso máximo (opcional)', pulsoMax);
  }
  await tocar(tester, find.text('Guardar'));
}

/// Textos que indicarían un aviso de récord.
Finder avisoDeRecord() => find.textContaining('¡Nuevo');
