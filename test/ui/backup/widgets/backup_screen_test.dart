/// Tests de widget de `BackupScreen` (spec 008, T5) con repositorios falsos.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spin_streak/data/repositories/backup_repository.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/ui/backup/view_model/backup_cubit.dart';
import 'package:spin_streak/ui/backup/widgets/backup_screen.dart';
import 'package:spin_streak/ui/core/themes/app_theme.dart';
import 'package:spin_streak/utils/result.dart';

class _Repo implements SessionRepository {
  _Repo(this.sesiones);

  final List<Session> sesiones;

  @override
  Future<Result<List<Session>>> getSessions() async => Result.ok(sesiones);

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Backup implements BackupRepository {
  _Backup(this.resultado);

  final Result<bool> resultado;
  int llamadas = 0;

  @override
  Future<Result<bool>> compartirArchivo({
    required String nombre,
    required List<int> bytes,
    required String mimeType,
  }) async {
    llamadas++;
    return resultado;
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Session _sesion(int id) => Session(
  id: id,
  fecha: DateTime(2026, 7, 10, 8),
  dia: DateTime(2026, 7, 10),
  tiempo: const Duration(minutes: 30),
  distancia: 10,
  calorias: 200,
  odometro: 100,
);

void main() {
  setUpAll(() async {
    Intl.defaultLocale = 'es';
    await initializeDateFormatting('es');
  });

  Future<void> montar(WidgetTester tester, int n, _Backup backup) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider(
          create: (_) => BackupCubit(
            sessionRepository: _Repo([for (var i = 1; i <= n; i++) _sesion(i)]),
            backupRepository: backup,
            now: () => DateTime(2026, 12, 16, 10),
          )..cargar(),
          child: const BackupScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool desactivado(WidgetTester tester, String texto) =>
      tester
          .widget<ButtonStyleButton>(
            find.ancestor(
              of: find.text(texto),
              matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
            ),
          )
          .onPressed ==
      null;

  testWidgets('muestra número de sesiones, botones y explicaciones', (
    tester,
  ) async {
    await montar(tester, 2, _Backup(const Result.ok(true)));

    expect(find.text('Exportar copia'), findsOneWidget);
    expect(find.text('2 sesiones'), findsOneWidget);
    expect(find.text('Para abrirlo en una hoja de cálculo.'), findsOneWidget);
    expect(
      find.text('Copia completa para restaurarla en el futuro.'),
      findsOneWidget,
    );
    expect(desactivado(tester, 'Exportar CSV'), isFalse);
    expect(desactivado(tester, 'Exportar JSON'), isFalse);
  });

  testWidgets('sin sesiones: aviso y botones desactivados', (tester) async {
    await montar(tester, 0, _Backup(const Result.ok(true)));

    expect(
      find.text(
        'Aún no hay sesiones que exportar. Registra tu primera sesión con '
        '«Registrar sesión» en el inicio.',
      ),
      findsOneWidget,
    );
    expect(desactivado(tester, 'Exportar CSV'), isTrue);
    expect(desactivado(tester, 'Exportar JSON'), isTrue);
  });

  testWidgets('cerrar la hoja sin destino no muestra aviso', (tester) async {
    final backup = _Backup(const Result.ok(false));
    await montar(tester, 1, backup);

    await tester.tap(find.text('Exportar CSV'));
    await tester.pumpAndSettle();

    expect(backup.llamadas, 1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('un error al compartir muestra el aviso', (tester) async {
    final backup = _Backup(Result.error(Exception('fallo')));
    await montar(tester, 1, backup);

    await tester.tap(find.text('Exportar JSON'));
    await tester.pumpAndSettle();

    expect(
      find.text('No se pudo exportar la copia. Inténtalo de nuevo.'),
      findsOneWidget,
    );
  });
}
