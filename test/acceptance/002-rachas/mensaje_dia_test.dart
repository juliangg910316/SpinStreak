/// Tests de aceptación de la spec 002 (rachas): mensaje del día (CA-17 a
/// CA-25).
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/domain/models/mensaje_dia.dart';
import 'package:spin_streak/domain/models/streak.dart';
import 'package:spin_streak/domain/streak_message.dart';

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

  Future<void> sembrarYAbrir(WidgetTester tester, List<int> dias) async {
    await tester.runAsync(() => e.registrarEnDias(dias));
    await abrirInicio(tester, e);
  }

  /// Simula que la app pasa a segundo plano y vuelve a primer plano en
  /// [instante].
  Future<void> volverAPrimerPlanoEn(
    WidgetTester tester,
    DateTime instante,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    e.relojCubit.ahora = instante;
    e.relojRepo.ahora = instante;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await asentar(tester);
  }

  testInicio(
    'CA-17 (RF-8): sin sesiones, contadores a 0 y bienvenida encima de ellos',
    (tester) async {
      await abrirInicio(tester, e);

      esperarContadores(tester, actual: 0, mejor: 0, total: 0);
      esperarUnicoMensaje(msgBienvenida);
      expect(e.cubit!.state.mensaje, const MensajeDia.bienvenida());

      final yMensaje = tester.getTopLeft(find.text(msgBienvenida)).dy;
      for (final etiqueta in [
        'Racha actual',
        'Mejor racha',
        'Días entrenados',
      ]) {
        expect(
          yMensaje,
          lessThan(tester.getTopLeft(find.text(etiqueta)).dy),
          reason: 'El mensaje debe estar encima de "$etiqueta"',
        );
      }
    },
  );

  testInicio('CA-18 (RF-9): ayer y anteayer sin sesión hoy, aviso de 2 días', (
    tester,
  ) async {
    await sembrarYAbrir(tester, [2, 1]);

    esperarUnicoMensaje(msgRiesgo('2 días'));
    expect(e.cubit!.state.mensaje, const MensajeDia.riesgo(dias: 2));
  });

  testInicio(
    'CA-19 (RF-10): sesión hoy tras un hueco, racha a salvo y racha 1',
    (tester) async {
      await sembrarYAbrir(tester, [4, 3, 0]);

      esperarUnicoMensaje(msgASalvo);
      expect(e.cubit!.state.mensaje, const MensajeDia.aSalvo());
      expect(e.cubit!.state.streak.current, 1);
      expect(numeroJuntoA(tester, 'Racha actual'), '1');
    },
  );

  testInicio(
    'CA-20 (RF-11): 5 días que terminan hace 3, racha reiniciada (mejor 5)',
    (tester) async {
      await sembrarYAbrir(tester, [7, 6, 5, 4, 3]);

      esperarUnicoMensaje(msgReiniciada('5 días'));
      expect(
        e.cubit!.state.mensaje,
        const MensajeDia.reiniciada(mejorRacha: 5),
      );
    },
  );

  group('CA-21 (RF-12): un único mensaje, el que corresponde', () {
    for (final (nombre, dias, esperado) in [
      ('sin sesiones', <int>[], msgBienvenida),
      ('sesión hoy', [1, 0], msgASalvo),
      ('ayer sí y hoy no', [1], msgRiesgo('1 día')),
      ('racha a 0 con sesiones', [3], msgReiniciada('1 día')),
    ]) {
      testInicio('CA-21 (RF-12): $nombre', (tester) async {
        await sembrarYAbrir(tester, dias);

        esperarUnicoMensaje(esperado);
      });
    }

    test('CA-21 (RF-12): mensajeDelDia elige uno de los cuatro casos', () {
      expect(mensajeDelDia(Streak.empty), const MensajeDia.bienvenida());
      expect(
        mensajeDelDia(
          const Streak(current: 2, best: 2, totalDays: 2, trainedToday: true),
        ),
        const MensajeDia.aSalvo(),
      );
      expect(
        mensajeDelDia(
          const Streak(current: 2, best: 4, totalDays: 6, trainedToday: false),
        ),
        const MensajeDia.riesgo(dias: 2),
      );
      expect(
        mensajeDelDia(
          const Streak(current: 0, best: 4, totalDays: 6, trainedToday: false),
        ),
        const MensajeDia.reiniciada(mejorRacha: 4),
      );
    });
  });

  testInicio('CA-22 (RF-12): una única sesión ayer, aviso de "1 día"', (
    tester,
  ) async {
    await sembrarYAbrir(tester, [1]);

    esperarUnicoMensaje(msgRiesgo('1 día'));
    expect(
      find.text('Entrena hoy para mantener tu racha de 1 día.'),
      findsOneWidget,
    );
  });

  testInicio(
    'CA-23 (RF-12): una única sesión hace 3 días, mejor racha de "1 día"',
    (tester) async {
      await sembrarYAbrir(tester, [3]);

      esperarUnicoMensaje(
        'Tu racha se ha reiniciado. Tu mejor racha es de 1 día: registra una '
        'sesión hoy para empezar una nueva.',
      );
    },
  );

  testInicio(
    'CA-24 (RF-13): al volver al primer plano el 11 de marzo se recalcula',
    (tester) async {
      await sembrarYAbrir(tester, [0]);
      expect(find.text('martes, 10 de marzo de 2026'), findsOneWidget);
      esperarUnicoMensaje(msgASalvo);

      await volverAPrimerPlanoEn(tester, DateTime(2026, 3, 11, 9));

      expect(find.text('miércoles, 11 de marzo de 2026'), findsOneWidget);
      expect(find.text('martes, 10 de marzo de 2026'), findsNothing);
      expect(e.cubit!.state.streak.current, 1);
      expect(numeroJuntoA(tester, 'Racha actual'), '1');
      esperarUnicoMensaje(msgRiesgo('1 día'));
    },
  );

  testInicio(
    'CA-25 (RF-13): sesión el 9, abierto el 10 y vuelta el 11: racha 0',
    (tester) async {
      await sembrarYAbrir(tester, [1]);
      esperarUnicoMensaje(msgRiesgo('1 día'));

      await volverAPrimerPlanoEn(tester, DateTime(2026, 3, 11, 9));

      expect(e.cubit!.state.streak.current, 0);
      expect(numeroJuntoA(tester, 'Racha actual'), '0');
      esperarUnicoMensaje(msgReiniciada('1 día'));
    },
  );
}
