/// Soporte de los tests de widget de la spec 009: monta la pantalla
/// "Evolución", el inicio y el formulario con el repositorio real (drift en
/// memoria) o con un repositorio falso escrito a mano, en español y con el
/// reloj fijado.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/routing/route_names.dart';
import 'package:spin_streak/ui/core/themes/app_theme.dart';
import 'package:spin_streak/ui/evolution/view_model/evolution_cubit.dart';
import 'package:spin_streak/ui/evolution/widgets/evolution_screen.dart';
import 'package:spin_streak/ui/home/view_model/home_cubit.dart';
import 'package:spin_streak/ui/home/widgets/home_screen.dart';
import 'package:spin_streak/ui/session_form/view_model/session_form_cubit.dart';
import 'package:spin_streak/ui/session_form/view_model/session_form_state.dart';
import 'package:spin_streak/ui/session_form/widgets/session_form_screen.dart';
import 'package:spin_streak/utils/result.dart';

const String msgSinEvolucion =
    'Aún no hay evolución que mostrar. Registra tu primera sesión con '
    '«Registrar sesión» en el inicio.';
const String msgErrorCarga = 'No se pudo cargar la evolución.';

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

/// Pantalla alta para que quepan varios periodos y el formulario.
void pantallaGrande(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

/// Pantalla de un móvil normal (unos 393 × 873 puntos).
void pantallaMovil(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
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

/// Montaje de las pantallas con un repositorio y un "hoy" dados, sin `getIt`.
class Montaje {
  Montaje(this.repo, this.hoy);

  final SessionRepository repo;
  final DateTime hoy;

  /// Último Cubit del formulario creado.
  SessionFormCubit? formCubit;

  final List<Future<void> Function()> _cierres = [];

  Widget _evolucion() => BlocProvider<EvolutionCubit>(
    create: (_) =>
        EvolutionCubit(sessionRepository: repo, now: () => hoy)..cargar(),
    child: const EvolutionScreen(),
  );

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
    if (settings.name == RouteNames.evolution) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _evolucion(),
      );
    }
    return null;
  }

  Future<void> _montar(
    WidgetTester tester,
    Widget home, {
    bool movil = false,
  }) async {
    await tester.runAsync(prepararIntl);
    if (movil) {
      pantallaMovil(tester);
    } else {
      pantallaGrande(tester);
    }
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

  /// Abre la pantalla "Evolución" como pantalla inicial.
  Future<void> abrirEvolucion(WidgetTester tester) =>
      _montar(tester, _evolucion());

  /// Abre el inicio con el reloj fijado en [hoy].
  Future<void> abrirInicio(WidgetTester tester, {bool movil = false}) async {
    final cubit = HomeCubit(sessionRepository: repo, now: () => hoy);
    _cierres.add(cubit.close);
    await _montar(
      tester,
      BlocProvider<HomeCubit>(
        create: (_) => cubit..cargar(),
        child: const HomeScreen(),
      ),
      movil: movil,
    );
  }

  Future<void> cerrar() async {
    for (final c in _cierres) {
      await c();
    }
  }
}

/// Tarjeta (`Card`) del periodo con el título [titulo].
Finder tarjeta(String titulo) =>
    find.ancestor(of: find.text(titulo), matching: find.byType(Card));

/// Texto [texto] dentro de la tarjeta del periodo [titulo].
Finder enTarjeta(String titulo, String texto) =>
    find.descendant(of: tarjeta(titulo), matching: find.text(texto));

/// Comprueba que la tarjeta del periodo [titulo] muestra los [valores].
void esperarPeriodo(String titulo, List<String> valores) {
  expect(tarjeta(titulo), findsOneWidget, reason: 'Tarjeta "$titulo"');
  for (final v in valores) {
    expect(enTarjeta(titulo, v), findsOneWidget, reason: '$titulo: $v');
  }
}

/// Comprueba que los [titulos] aparecen de arriba abajo en ese orden.
void esperarOrden(WidgetTester tester, List<String> titulos) {
  for (final t in titulos) {
    expect(find.text(t), findsOneWidget, reason: 'Título "$t"');
  }
  final alturas = [for (final t in titulos) tester.getTopLeft(find.text(t)).dy];
  for (var i = 1; i < alturas.length; i++) {
    expect(
      alturas[i],
      greaterThan(alturas[i - 1]),
      reason: '"${titulos[i]}" va debajo de "${titulos[i - 1]}"',
    );
  }
}

/// Campo de texto del formulario con la etiqueta [etiqueta].
Finder campo(String etiqueta) => find.widgetWithText(TextField, etiqueta);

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
Future<void> rellenarYGuardar(
  WidgetTester tester,
  Montaje m, {
  required Duration tiempo,
  required String distancia,
  String calorias = '150',
}) async {
  m.formCubit!.cambiarTiempo(tiempo);
  await asentar(tester);
  await escribir(tester, 'Distancia', distancia);
  await escribir(tester, 'Calorías', calorias);
  await escribir(tester, 'Odómetro', '1500');
  await tocar(tester, find.text('Guardar'));
}
