/// Soporte de los tests de widget de la spec 001: monta el formulario, el
/// historial y el inicio con el repositorio real (drift en memoria) o con un
/// repositorio falso que falla, en español y con el reloj fijado.
library;

import 'package:flutter/cupertino.dart' show CupertinoPicker;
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
import 'package:spin_streak/ui/history/view_model/history_cubit.dart';
import 'package:spin_streak/ui/history/widgets/history_screen.dart';
import 'package:spin_streak/ui/home/view_model/home_cubit.dart';
import 'package:spin_streak/ui/home/widgets/home_screen.dart';
import 'package:spin_streak/ui/session_form/view_model/session_form_cubit.dart';
import 'package:spin_streak/ui/session_form/widgets/session_form_screen.dart';
import 'package:spin_streak/utils/result.dart';

import 'soporte.dart';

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

/// Pantalla grande para que quepa todo el formulario y el historial.
void pantallaGrande(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

/// Repositorio falso escrito a mano: todas las escrituras fallan.
class RepositorioQueFalla implements SessionRepository {
  @override
  Future<Result<List<Session>>> getSessions() async =>
      const Result.ok(<Session>[]);

  @override
  Future<Result<List<DateTime>>> getTrainedDays() async =>
      const Result.ok(<DateTime>[]);

  @override
  Future<Result<void>> addSession(SessionData datos) async =>
      Result.error(Exception('fallo simulado'));

  @override
  Future<Result<void>> updateSession(int id, SessionData datos) async =>
      Result.error(Exception('fallo simulado'));

  @override
  Future<Result<void>> deleteSession(int id) async =>
      Result.error(Exception('fallo simulado'));

  // Cualquier otro miembro del repositorio no se usa en estos tests.
  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Montaje de las pantallas de la spec con un repositorio dado.
class Montaje {
  Montaje(this.repo, {DateTime Function()? now}) : now = now ?? (() => hoy);

  final SessionRepository repo;
  final DateTime Function() now;

  /// Último Cubit del formulario creado.
  SessionFormCubit? formCubit;

  final List<Future<void> Function()> _cierres = [];

  Route<Object?>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == RouteNames.sessionForm) {
      // El plan no indica dónde se declara `ResultadoFormulario`: la ruta se
      // tipa con `Object?`.
      return MaterialPageRoute<Object?>(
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
    if (settings.name == RouteNames.history) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => BlocProvider<HistoryCubit>(
          create: (_) => HistoryCubit(sessionRepository: repo)..cargar(),
          child: const HistoryScreen(),
        ),
      );
    }
    return null;
  }

  Widget _app(Widget home) => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('es'),
    supportedLocales: const [Locale('es')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: home,
    onGenerateRoute: onGenerateRoute,
  );

  Future<void> _montar(WidgetTester tester, Widget home) async {
    await tester.runAsync(prepararIntl);
    pantallaGrande(tester);
    await tester.pumpWidget(_app(home));
    await asentar(tester);
  }

  /// Abre el formulario (nuevo o de edición de [original]) desde una página
  /// lanzadora, para poder comprobar si el formulario se cierra.
  Future<void> abrirFormulario(WidgetTester tester, {Session? original}) async {
    await _montar(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.of(context)
                      .pushNamed(RouteNames.sessionForm, arguments: original),
              child: const Text('Lanzadora'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Lanzadora'));
    await asentar(tester);
  }

  /// Abre el historial como pantalla inicial.
  Future<void> abrirHistorial(WidgetTester tester) async {
    await _montar(
      tester,
      BlocProvider<HistoryCubit>(
        create: (_) => HistoryCubit(sessionRepository: repo)..cargar(),
        child: const HistoryScreen(),
      ),
    );
  }

  /// Abre el inicio (spec 002) con el resto de pantallas reales.
  Future<void> abrirInicio(WidgetTester tester) async {
    final cubit = HomeCubit(sessionRepository: repo, now: now);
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

/// Columna [indice] del selector de tiempo (0 horas, 1 minutos, 2 segundos).
Finder columnaDelSelector(int indice) =>
    find.byType(CupertinoPicker).at(indice);

/// Elige el elemento [elemento] en la columna [indice] del selector de tiempo
/// moviendo su `scrollController` (o arrastrándola si no lo expone).
Future<void> elegirEnColumna(
  WidgetTester tester,
  int indice,
  int elemento,
) async {
  final columna = columnaDelSelector(indice);
  final picker = tester.widget<CupertinoPicker>(columna);
  final controller = picker.scrollController;
  if (controller is FixedExtentScrollController) {
    controller.jumpToItem(elemento);
  } else {
    final actual = tester
        .state<ScrollableState>(
          find.descendant(of: columna, matching: find.byType(Scrollable)),
        )
        .position
        .pixels;
    final destino = elemento * picker.itemExtent;
    await tester.drag(columna, Offset(0, -(destino - actual)));
  }
  await tester.pumpAndSettle();
}

/// Textos de los elementos construidos en la columna [indice] del selector.
List<String> elementosDeColumna(WidgetTester tester, int indice) => tester
    .widgetList<Text>(
      find.descendant(
        of: columnaDelSelector(indice),
        matching: find.byType(Text),
      ),
    )
    .map((t) => t.data ?? '')
    .toList();

/// Texto visible que contiene [texto] (también dentro de `RichText`).
Finder conTexto(String texto) => find.textContaining(texto, findRichText: true);
