/// Tests de aceptación de la spec 002 (rachas): contadores (CA-1 a CA-16).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/domain/streak_calculator.dart';
import 'package:spin_streak/routing/route_names.dart';
import 'package:spin_streak/ui/home/view_model/home_state.dart';

import 'soporte.dart';

void main() {
  late Entorno e;

  /// Test de widget con un entorno nuevo que se cierra al terminar (con
  /// `runAsync`: drift no puede cerrarse dentro del tiempo simulado).
  void testInicio(String nombre, Future<void> Function(WidgetTester) cuerpo) {
    testWidgets(nombre, (tester) async {
      e = Entorno.nuevo();
      try {
        await cuerpo(tester);
      } finally {
        await tester.runAsync(e.cerrar);
      }
    });
  }

  /// Siembra sesiones (días atrás respecto a hoy) y abre el inicio.
  Future<void> sembrarYAbrir(WidgetTester tester, List<int> dias) async {
    await tester.runAsync(() => e.registrarEnDias(dias));
    await abrirInicio(tester, e);
  }

  void esperarEstado({
    required int actual,
    required int mejor,
    required int total,
  }) {
    final state = e.cubit!.state;
    expect(state.status, HomeStatus.ready);
    expect(state.streak.current, actual, reason: 'racha actual');
    expect(state.streak.best, mejor, reason: 'mejor racha');
    expect(state.streak.totalDays, total, reason: 'días entrenados');
  }

  testInicio('CA-1 (RF-1): fecha de hoy y los tres contadores en el inicio', (
    tester,
  ) async {
    await sembrarYAbrir(tester, [1, 0]);

    expect(find.text('martes, 10 de marzo de 2026'), findsOneWidget);
    esperarEstado(actual: 2, mejor: 2, total: 2);
    esperarContadores(tester, actual: 2, mejor: 2, total: 2);
  });

  testInicio('CA-2 (RF-2): tres sesiones hoy cuentan como un día', (
    tester,
  ) async {
    await sembrarYAbrir(tester, [0, 0, 0]);

    esperarEstado(actual: 1, mejor: 1, total: 1);
    esperarContadores(tester, actual: 1, mejor: 1, total: 1);
  });

  testInicio('CA-3 (RF-2): 2 anteayer, 1 ayer y 3 hoy son 3 días', (
    tester,
  ) async {
    await sembrarYAbrir(tester, [2, 2, 1, 0, 0, 0]);

    esperarEstado(actual: 3, mejor: 3, total: 3);
    expect(numeroJuntoA(tester, 'Días entrenados'), '3');
    expect(numeroJuntoA(tester, 'Racha actual'), '3');
  });

  testInicio('CA-4 (RF-3): sesiones hoy, ayer y anteayer dan racha 3', (
    tester,
  ) async {
    await sembrarYAbrir(tester, [2, 1, 0]);

    expect(e.cubit!.state.streak.current, 3);
    expect(numeroJuntoA(tester, 'Racha actual'), '3');
  });

  testInicio(
    'CA-5 (RF-3): ayer y anteayer sin sesión hoy, la racha sigue viva (2)',
    (tester) async {
      await sembrarYAbrir(tester, [2, 1]);

      expect(e.cubit!.state.streak.current, 2);
      expect(numeroJuntoA(tester, 'Racha actual'), '2');
    },
  );

  testInicio('CA-6 (RF-3): hueco hace 3 días, racha actual 3 y mejor 3', (
    tester,
  ) async {
    await sembrarYAbrir(tester, [5, 4, 2, 1, 0]);

    expect(e.cubit!.state.streak.current, 3);
    expect(e.cubit!.state.streak.best, 3);
    expect(numeroJuntoA(tester, 'Racha actual'), '3');
    expect(numeroJuntoA(tester, 'Mejor racha'), '3');
  });

  testInicio('CA-7 (RF-4): último día anteayer (hueco de un día), racha 0', (
    tester,
  ) async {
    await sembrarYAbrir(tester, [2]);

    expect(e.cubit!.state.streak.current, 0);
    expect(numeroJuntoA(tester, 'Racha actual'), '0');
  });

  testInicio(
    'CA-8 (RF-4, RF-5): 5 días que terminan hace 3, racha 0, mejor 5, total 5',
    (tester) async {
      await sembrarYAbrir(tester, [7, 6, 5, 4, 3]);

      esperarEstado(actual: 0, mejor: 5, total: 5);
      esperarContadores(tester, actual: 0, mejor: 5, total: 5);
    },
  );

  testInicio('CA-9 (RF-5): racha antigua de 4, hueco y racha de 2 hasta hoy', (
    tester,
  ) async {
    await sembrarYAbrir(tester, [6, 5, 4, 3, 1, 0]);

    esperarEstado(actual: 2, mejor: 4, total: 6);
    esperarContadores(tester, actual: 2, mejor: 4, total: 6);
  });

  testInicio(
    'CA-10 (RF-6): registrar una sesión hoy actualiza el inicio sin reiniciar',
    (tester) async {
      await tester.runAsync(() => e.registrarEnDias([2, 1]));
      await abrirInicio(tester, e);
      expect(e.cubit!.state.streak.current, 2);

      await irYVolverARuta(
        tester,
        e,
        'Registrar sesión',
        RouteNames.sessionForm,
        () async {
          await e.registrarEn(hoy);
        },
      );

      esperarEstado(actual: 3, mejor: 3, total: 3);
      expect(numeroJuntoA(tester, 'Racha actual'), '3');
      expect(numeroJuntoA(tester, 'Días entrenados'), '3');
      expect(find.text(msgASalvo), findsOneWidget);
    },
  );

  testInicio(
    'CA-11 (RF-6): borrar la única sesión de hoy baja la racha de 3 a 2',
    (tester) async {
      await sembrarYAbrir(tester, [2, 1, 0]);
      esperarEstado(actual: 3, mejor: 3, total: 3);

      await irYVolverARuta(
        tester,
        e,
        'Historial',
        RouteNames.history,
        () async {
          final deHoy = (await e.sesiones()).where(
            (s) => s.dia == DateTime(2026, 3, 10),
          );
          valorDe(await e.repo.deleteSession(deHoy.single.id));
        },
      );

      expect(e.cubit!.state.streak.current, 2);
      expect(e.cubit!.state.streak.totalDays, 2);
      expect(numeroJuntoA(tester, 'Racha actual'), '2');
      expect(numeroJuntoA(tester, 'Días entrenados'), '2');
      esperarUnicoMensaje(msgRiesgo('2 días'));
    },
  );

  testInicio(
    'CA-12 (RF-6): borrar la única sesión deja contadores a 0 y bienvenida',
    (tester) async {
      await sembrarYAbrir(tester, [0]);

      await irYVolverARuta(
        tester,
        e,
        'Historial',
        RouteNames.history,
        () async {
          final unica = (await e.sesiones()).single;
          valorDe(await e.repo.deleteSession(unica.id));
        },
      );

      esperarEstado(actual: 0, mejor: 0, total: 0);
      esperarContadores(tester, actual: 0, mejor: 0, total: 0);
      esperarUnicoMensaje(msgBienvenida);
    },
  );

  testInicio(
    'CA-13 (RF-6): editar la sesión de ayer no cambia contadores ni mensaje',
    (tester) async {
      await sembrarYAbrir(tester, [1, 0]);
      esperarEstado(actual: 2, mejor: 2, total: 2);
      esperarUnicoMensaje(msgASalvo);

      await irYVolverARuta(
        tester,
        e,
        'Historial',
        RouteNames.history,
        () async {
          // Al editar, el reloj ya es "hoy": el día no debe cambiar.
          final deAyer = (await e.sesiones()).where(
            (s) => s.dia == DateTime(2026, 3, 9),
          );
          valorDe(await e.repo.updateSession(deAyer.single.id, datosEditados));
        },
      );

      esperarEstado(actual: 2, mejor: 2, total: 2);
      esperarContadores(tester, actual: 2, mejor: 2, total: 2);
      esperarUnicoMensaje(msgASalvo);
    },
  );

  testInicio('CA-14 (RF-7): sesiones a las 00:05 y a las 23:55 de hoy son 1 '
      'día', (tester) async {
    await tester.runAsync(() async {
      await e.registrarEn(DateTime(2026, 3, 10, 0, 5));
      await e.registrarEn(DateTime(2026, 3, 10, 23, 55));
    });
    e.relojCubit.ahora = DateTime(2026, 3, 10, 23, 58);
    await abrirInicio(tester, e);

    expect(e.cubit!.state.streak.totalDays, 1);
    expect(numeroJuntoA(tester, 'Días entrenados'), '1');
  });

  testInicio('CA-15 (RF-7): ayer 23:55 y hoy 00:05 son 2 días y racha 2', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await e.registrarEn(DateTime(2026, 3, 9, 23, 55));
      await e.registrarEn(DateTime(2026, 3, 10, 0, 5));
    });
    e.relojCubit.ahora = DateTime(2026, 3, 10, 0, 10);
    await abrirInicio(tester, e);

    expect(e.cubit!.state.streak.totalDays, 2);
    expect(e.cubit!.state.streak.current, 2);
    expect(numeroJuntoA(tester, 'Días entrenados'), '2');
    expect(numeroJuntoA(tester, 'Racha actual'), '2');
  });

  group('CA-16 (RNF cambio de hora)', () {
    test(
      'CA-16 (RNF cambio de hora): 28, 29 y 30 de marzo de 2026, racha 3',
      () {
        final dias = [
          DateTime(2026, 3, 28, 10),
          DateTime(2026, 3, 29, 10),
          DateTime(2026, 3, 30, 10),
        ];
        final racha = calculateStreak(dias, DateTime(2026, 3, 30, 12));
        expect(racha.current, 3);
        expect(racha.totalDays, 3);
      },
    );

    test(
      'CA-16 (RNF cambio de hora): 24, 25 y 26 de octubre de 2026, racha 3',
      () {
        final dias = [
          DateTime(2026, 10, 24, 10),
          DateTime(2026, 10, 25, 10),
          DateTime(2026, 10, 26, 10),
        ];
        final racha = calculateStreak(dias, DateTime(2026, 10, 26, 12));
        expect(racha.current, 3);
        expect(racha.totalDays, 3);
      },
    );

    test(
      'CA-16 (RNF cambio de hora): también con días a medianoche (sin hora)',
      () {
        final marzo = calculateStreak([
          DateTime(2026, 3, 28),
          DateTime(2026, 3, 29),
          DateTime(2026, 3, 30),
        ], DateTime(2026, 3, 30, 0, 30));
        final octubre = calculateStreak([
          DateTime(2026, 10, 24),
          DateTime(2026, 10, 25),
          DateTime(2026, 10, 26),
        ], DateTime(2026, 10, 26, 23, 30));
        expect(marzo.current, 3);
        expect(octubre.current, 3);
      },
    );

    test(
      'CA-16 (RNF cambio de hora): con el repositorio (marzo y octubre)',
      () async {
        for (final (dias, hoyDst) in [
          ([28, 29, 30], DateTime(2026, 3, 30, 12)),
          ([24, 25, 26], DateTime(2026, 10, 26, 12)),
        ]) {
          final otro = Entorno.nuevo();
          for (final d in dias) {
            await otro.registrarEn(DateTime(hoyDst.year, hoyDst.month, d, 10));
          }
          final entrenados = valorDe(await otro.repo.getTrainedDays());
          final racha = calculateStreak(entrenados, hoyDst);
          await otro.cerrar();
          expect(racha.current, 3, reason: 'hoy = $hoyDst');
        }
      },
    );
  });
}
