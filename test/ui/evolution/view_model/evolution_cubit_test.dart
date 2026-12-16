/// Tests del `EvolutionCubit` (spec 009, T4) con drift en memoria y un
/// repositorio que falla.
library;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/data/services/database/app_database.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/domain/models/totales_periodo.dart';
import 'package:spin_streak/ui/evolution/view_model/evolution_cubit.dart';
import 'package:spin_streak/ui/evolution/view_model/evolution_state.dart';
import 'package:spin_streak/utils/result.dart';

class _RepositorioQueFalla extends SessionRepository {
  _RepositorioQueFalla()
    : super(database: AppDatabase(NativeDatabase.memory()));

  @override
  Future<Result<List<Session>>> getSessions() async =>
      Result.error(Exception('fallo'));
}

void main() {
  final hoy = DateTime(2026, 12, 16, 10);
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> registrar(DateTime fecha, double km) async {
    final repo = SessionRepository(database: db, now: () => fecha);
    await repo.addSession(
      SessionData(
        tiempo: const Duration(minutes: 30),
        distancia: km,
        calorias: 300,
        odometro: 100,
      ),
    );
  }

  test('estado inicial: loading, semanas y sin sesiones por defecto', () {
    final cubit = EvolutionCubit(
      sessionRepository: SessionRepository(database: db),
    );
    expect(cubit.state.status, EvolutionStatus.loading);
    expect(cubit.state.tipo, TipoPeriodo.semana);
    cubit.close();
  });

  test('cargar con sesiones: ready con semanas y meses', () async {
    await registrar(DateTime(2026, 11, 20, 8), 10);
    await registrar(DateTime(2026, 12, 16, 8), 5);
    final cubit = EvolutionCubit(
      sessionRepository: SessionRepository(database: db),
      now: () => hoy,
    );
    await cubit.cargar();

    expect(cubit.state.status, EvolutionStatus.ready);
    expect(cubit.state.sinSesiones, isFalse);
    expect(cubit.state.hoy, hoy);
    expect(cubit.state.semanas.first.inicio, DateTime(2026, 12, 14));
    expect(cubit.state.semanas.first.distancia, 5);
    expect(cubit.state.semanas.last.inicio, DateTime(2026, 11, 16));
    expect(cubit.state.meses.map((m) => m.inicio), [
      DateTime(2026, 12),
      DateTime(2026, 11),
    ]);
    await cubit.close();
  });

  test('cargar sin sesiones: ready y sinSesiones', () async {
    final cubit = EvolutionCubit(
      sessionRepository: SessionRepository(database: db),
      now: () => hoy,
    );
    await cubit.cargar();

    expect(cubit.state.status, EvolutionStatus.ready);
    expect(cubit.state.sinSesiones, isTrue);
    expect(cubit.state.semanas, isEmpty);
    expect(cubit.state.meses, isEmpty);
    await cubit.close();
  });

  test('cargar con fallo: error', () async {
    final cubit = EvolutionCubit(
      sessionRepository: _RepositorioQueFalla(),
      now: () => hoy,
    );
    await cubit.cargar();

    expect(cubit.state.status, EvolutionStatus.error);
    await cubit.close();
  });

  test('cambiarTipo solo cambia el tipo, sin recargar', () async {
    await registrar(DateTime(2026, 12, 16, 8), 5);
    final cubit = EvolutionCubit(
      sessionRepository: SessionRepository(database: db),
      now: () => hoy,
    );
    await cubit.cargar();
    final antes = cubit.state;

    cubit.cambiarTipo(TipoPeriodo.mes);

    expect(cubit.state.tipo, TipoPeriodo.mes);
    expect(cubit.state.semanas, antes.semanas);
    expect(cubit.state.meses, antes.meses);
    expect(cubit.state.status, EvolutionStatus.ready);
    await cubit.close();
  });
}
