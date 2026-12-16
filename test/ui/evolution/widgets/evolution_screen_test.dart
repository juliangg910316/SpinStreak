/// Tests de widget de `EvolutionScreen` (spec 009, T5) con un repositorio
/// falso en memoria.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/ui/core/themes/app_theme.dart';
import 'package:spin_streak/ui/evolution/view_model/evolution_cubit.dart';
import 'package:spin_streak/ui/evolution/widgets/evolution_screen.dart';
import 'package:spin_streak/utils/result.dart';

class _Repo implements SessionRepository {
  _Repo(this.resultado);

  final Result<List<Session>> resultado;

  @override
  Future<Result<List<Session>>> getSessions() async => resultado;

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Session _sesion(DateTime dia) => Session(
  id: 1,
  fecha: dia.add(const Duration(hours: 8)),
  dia: dia,
  tiempo: const Duration(minutes: 45),
  distancia: 15.25,
  calorias: 450,
  odometro: 100,
);

void main() {
  final hoy = DateTime(2026, 12, 16, 10);

  setUpAll(() async {
    Intl.defaultLocale = 'es';
    await initializeDateFormatting('es');
  });

  Future<void> montar(WidgetTester tester, Result<List<Session>> r) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider(
          create: (_) =>
              EvolutionCubit(sessionRepository: _Repo(r), now: () => hoy)
                ..cargar(),
          child: const EvolutionScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('muestra el selector y los datos de la semana actual', (
    tester,
  ) async {
    await montar(tester, Result.ok([_sesion(DateTime(2026, 12, 15))]));
    expect(find.text('Semanas'), findsOneWidget);
    expect(find.text('Meses'), findsOneWidget);
    final tarjeta = find.ancestor(
      of: find.text('Esta semana'),
      matching: find.byType(Card),
    );
    for (final t in ['15,25 km', '0:45:00', '450 kcal', '1 sesión', '1 día']) {
      expect(
        find.descendant(of: tarjeta, matching: find.text(t)),
        findsOneWidget,
      );
    }
  });

  testWidgets('al tocar "Meses" aparece "Este mes"', (tester) async {
    await montar(tester, Result.ok([_sesion(DateTime(2026, 12, 15))]));
    expect(find.text('Este mes'), findsNothing);
    await tester.tap(find.text('Meses'));
    await tester.pumpAndSettle();
    expect(find.text('Este mes'), findsOneWidget);
  });

  testWidgets('un periodo a cero se atenúa', (tester) async {
    await montar(tester, Result.ok([_sesion(DateTime(2026, 12, 1))]));
    final opacidad = tester.widget<Opacity>(
      find.ancestor(
        of: find.text('Esta semana'),
        matching: find.byType(Opacity),
      ),
    );
    expect(opacidad.opacity, 0.55);
    expect(find.text('0,00 km'), findsWidgets);
  });

  testWidgets(
    'sin sesiones muestra el mensaje en lugar de la lista y mantiene el selector',
    (tester) async {
      await montar(tester, const Result.ok(<Session>[]));
      expect(find.textContaining('Aún no hay evolución'), findsOneWidget);
      expect(find.text('Semanas'), findsOneWidget);
      expect(find.text('Esta semana'), findsNothing);
    },
  );

  testWidgets('si falla la carga muestra el error', (tester) async {
    await montar(tester, Result.error(Exception('fallo')));
    expect(find.text('No se pudo cargar la evolución.'), findsOneWidget);
  });
}
