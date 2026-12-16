/// Tests de widget de los accesos de `HomeScreen` (spec 009, T6): los cuatro
/// accesos caben en 360 dp de ancho y "Evolución" abre su pantalla.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/routing/route_names.dart';
import 'package:spin_streak/ui/core/themes/app_theme.dart';
import 'package:spin_streak/ui/home/view_model/home_cubit.dart';
import 'package:spin_streak/ui/home/widgets/home_screen.dart';
import 'package:spin_streak/utils/result.dart';

class _Repo implements SessionRepository {
  @override
  Future<Result<List<DateTime>>> getTrainedDays() async => const Result.ok([]);

  @override
  Future<Result<List<Session>>> getSessions() async => const Result.ok([]);

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() async {
    Intl.defaultLocale = 'es';
    await initializeDateFormatting('es');
  });

  Future<void> montar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => settings.name == RouteNames.evolution
              ? const Scaffold(body: Text('Pantalla evolución'))
              : BlocProvider(
                  create: (_) =>
                      HomeCubit(sessionRepository: _Repo(), now: DateTime.now)
                        ..cargar(),
                  child: const HomeScreen(),
                ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('los 4 accesos se ven en 360 dp sin desbordamiento', (
    tester,
  ) async {
    await montar(tester);

    for (final acceso in ['Historial', 'Calendario', 'Récords', 'Evolución']) {
      final finder = find.text(acceso);
      expect(finder, findsOneWidget, reason: acceso);
      final caja = tester.getRect(finder);
      expect(caja.left, greaterThanOrEqualTo(0), reason: acceso);
      expect(caja.right, lessThanOrEqualTo(360), reason: acceso);
    }
    expect(find.byIcon(Icons.insights_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Evolución" abre la pantalla de evolución', (tester) async {
    await montar(tester);

    await tester.ensureVisible(find.text('Evolución'));
    await tester.pump();
    await tester.tap(find.text('Evolución'));
    await tester.pumpAndSettle();

    expect(find.text('Pantalla evolución'), findsOneWidget);
  });
}
