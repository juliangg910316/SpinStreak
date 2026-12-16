/// Tests de aceptación de la spec 004 sobre el aviso de récord al registrar
/// una sesión desde el inicio (CA-19 a CA-23, CA-25 y CA-30).
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/ui/session_form/view_model/session_form_state.dart';
import 'package:spin_streak/utils/result.dart';

import 'soporte.dart';
import 'soporte_ui.dart';

/// Repositorio falso escrito a mano para CA-25: la lectura de las sesiones
/// falla, pero el alta y el resto delegan en el repositorio real.
class RepositorioQueNoLee implements SessionRepository {
  RepositorioQueNoLee(this.real);

  final SessionRepository real;

  @override
  Future<Result<List<Session>>> getSessions() async =>
      Result.error(Exception('fallo simulado'));

  @override
  Future<Result<List<DateTime>>> getTrainedDays() => real.getTrainedDays();

  @override
  Future<Result<void>> addSession(SessionData datos) => real.addSession(datos);

  @override
  Future<Result<void>> updateSession(int id, SessionData datos) =>
      real.updateSession(id, datos);

  @override
  Future<Result<void>> deleteSession(int id) => real.deleteSession(id);

  // Cualquier otro miembro del repositorio no se usa en estos tests.
  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Entorno e;
  late Montaje m;

  /// Test de widget con base en memoria nueva, cerrada al terminar.
  void testUi(String nombre, Future<void> Function(WidgetTester) cuerpo) {
    testWidgets(nombre, (tester) async {
      e = Entorno.nuevo();
      m = Montaje(e.repo);
      try {
        await cuerpo(tester);
      } finally {
        await tester.runAsync(m.cerrar);
        await tester.runAsync(e.cerrar);
      }
    });
  }

  Future<Base> base(WidgetTester tester) async =>
      (await tester.runAsync(e.registrarBase))!;

  Future<List<Session>> sesiones(WidgetTester tester) async =>
      (await tester.runAsync(e.sesiones))!;

  /// Abre el formulario nuevo desde el inicio.
  Future<void> abrirRegistro(WidgetTester tester) async {
    await m.abrirInicio(tester);
    await tocar(tester, find.text('Registrar sesión'));
    expect(find.byType(TextField), findsWidgets);
    expect(m.formCubit, isNotNull);
  }

  testUi('CA-19 (RF-10): varios récords batidos en un único mensaje', (
    tester,
  ) async {
    await base(tester);
    await abrirRegistro(tester);
    await rellenarYGuardar(
      tester,
      m,
      tiempo: const Duration(hours: 1, minutes: 10),
      distancia: '13',
      velocidadMax: '32',
      pulsoMax: '170',
    );

    expect(find.byType(TextField), findsNothing, reason: 'Vuelve al inicio');
    expect(
      find.text(
        'Sesión guardada. ¡Nuevos récords de tiempo, distancia y pulso '
        'máximo!',
      ),
      findsOneWidget,
    );
    expect(find.text('Sesión guardada'), findsNothing);
    expect(await sesiones(tester), hasLength(4));
  });

  testUi('CA-20 (RF-10): un récord batido', (tester) async {
    await base(tester);
    await abrirRegistro(tester);
    await rellenarYGuardar(
      tester,
      m,
      tiempo: const Duration(minutes: 10),
      distancia: '13',
    );

    expect(find.byType(TextField), findsNothing, reason: 'Vuelve al inicio');
    expect(
      find.text('Sesión guardada. ¡Nuevo récord de distancia!'),
      findsOneWidget,
    );
    expect(find.text('Sesión guardada'), findsNothing);
  });

  testUi('CA-30 (RF-10): 0:10:00, 5 km y 600 kcal, sin opcionales, avisa del '
      'récord de calorías', (tester) async {
    await base(tester);
    await abrirRegistro(tester);
    await rellenarYGuardar(
      tester,
      m,
      tiempo: const Duration(minutes: 10),
      distancia: '5',
      calorias: '600',
    );

    expect(find.byType(TextField), findsNothing, reason: 'Vuelve al inicio');
    expect(
      find.text('Sesión guardada. ¡Nuevo récord de calorías!'),
      findsOneWidget,
    );
    expect(find.text('Sesión guardada'), findsNothing);
    expect(await sesiones(tester), hasLength(4));
  });

  testUi('CA-30 (RF-10): 1:10:00, 13 km, 600 kcal y pulso 170 nombra las '
      'calorías tras la distancia', (tester) async {
    await base(tester);
    await abrirRegistro(tester);
    await rellenarYGuardar(
      tester,
      m,
      tiempo: const Duration(hours: 1, minutes: 10),
      distancia: '13',
      calorias: '600',
      pulsoMax: '170',
    );

    expect(find.byType(TextField), findsNothing, reason: 'Vuelve al inicio');
    expect(
      find.text(
        'Sesión guardada. ¡Nuevos récords de tiempo, distancia, calorías y '
        'pulso máximo!',
      ),
      findsOneWidget,
    );
    expect(find.text('Sesión guardada'), findsNothing);
  });

  testUi('CA-21 (RF-11): la primera sesión de todas muestra solo "Sesión '
      'guardada"', (tester) async {
    await abrirRegistro(tester);
    await rellenarYGuardar(
      tester,
      m,
      tiempo: const Duration(hours: 1),
      distancia: '20',
      velocidadMax: '40',
      pulsoMax: '180',
    );

    expect(find.byType(TextField), findsNothing, reason: 'Vuelve al inicio');
    expect(find.text('Sesión guardada'), findsOneWidget);
    expect(avisoDeRecord(), findsNothing);
    expect(await sesiones(tester), hasLength(1));
  });

  testUi('CA-21 (RF-11): una sesión que no bate nada muestra solo "Sesión '
      'guardada"', (tester) async {
    await base(tester);
    await abrirRegistro(tester);
    await rellenarYGuardar(
      tester,
      m,
      tiempo: const Duration(minutes: 10),
      distancia: '5',
    );

    expect(find.byType(TextField), findsNothing, reason: 'Vuelve al inicio');
    expect(find.text('Sesión guardada'), findsOneWidget);
    expect(avisoDeRecord(), findsNothing);
  });

  testUi('CA-22 (RF-12): editar desde "Récords" no avisa aunque la sesión '
      'pase a tener récords', (tester) async {
    final b = await base(tester);
    await m.abrirRecords(tester);

    await tocar(tester, find.text(nombreVelocidad));
    expect(find.text('Editar sesión'), findsOneWidget);
    expect(m.formCubit!.state.original?.id, b.s2.id);
    m.formCubit!.cambiarTiempo(const Duration(hours: 1, minutes: 30));
    await asentar(tester);
    await escribir(tester, 'Distancia', '20');
    final cubit = m.formCubit!;
    await tocar(tester, find.text('Guardar'));

    expect(find.text('Editar sesión'), findsNothing);
    expect(find.text('Sesión actualizada'), findsOneWidget);
    expect(avisoDeRecord(), findsNothing);
    expect(find.textContaining('Sesión guardada'), findsNothing);
    expect(cubit.state.status, SessionFormStatus.actualizada);
    expect(cubit.state.recordsBatidos, isEmpty);
    // S2 pasa a tener los récords de tiempo y distancia.
    esperarRecord(nombreTiempo, '1:30:00', 'viernes, 9 de octubre de 2026');
    esperarRecord(nombreDistancia, '20 km', 'viernes, 9 de octubre de 2026');
  });

  testWidgets('CA-23 (RC-1): si falla el guardado se ve el error, el '
      'formulario sigue abierto y no hay aviso de récord', (tester) async {
    e = Entorno.nuevo();
    m = Montaje(RepositorioQueNoGuarda(e.repo));
    try {
      await base(tester);
      await abrirRegistro(tester);
      final cubit = m.formCubit!;
      await rellenarYGuardar(
        tester,
        m,
        tiempo: const Duration(hours: 1, minutes: 10),
        distancia: '13',
        velocidadMax: '33',
        pulsoMax: '170',
      );

      expect(find.text(msgErrorGuardado), findsOneWidget);
      expect(find.byType(TextField), findsWidgets, reason: 'Sigue abierto');
      expect(textoDe(tester, 'Distancia'), '13');
      expect(avisoDeRecord(), findsNothing);
      expect(find.textContaining('Sesión guardada'), findsNothing);
      expect(cubit.state.status, SessionFormStatus.error);
      expect(cubit.state.recordsBatidos, isEmpty);
      expect(await sesiones(tester), hasLength(3));
    } finally {
      await tester.runAsync(m.cerrar);
      await tester.runAsync(e.cerrar);
    }
  });

  testWidgets('CA-25 (RF-11, RC-1): si falla la lectura de las sesiones '
      'anteriores, la sesión se guarda igual y solo se ve "Sesión guardada"', (
    tester,
  ) async {
    e = Entorno.nuevo();
    m = Montaje(RepositorioQueNoLee(e.repo));
    try {
      await base(tester);
      await abrirRegistro(tester);
      final cubit = m.formCubit!;
      await rellenarYGuardar(
        tester,
        m,
        tiempo: const Duration(hours: 1, minutes: 10),
        distancia: '13',
        velocidadMax: '32',
        pulsoMax: '170',
      );

      expect(find.byType(TextField), findsNothing, reason: 'Vuelve al inicio');
      expect(find.text('Sesión guardada'), findsOneWidget);
      expect(avisoDeRecord(), findsNothing);
      expect(find.text(msgErrorGuardado), findsNothing);
      expect(cubit.state.status, SessionFormStatus.guardada);
      expect(cubit.state.recordsBatidos, isEmpty);

      // La sesión queda guardada (se comprueba con el repositorio real).
      final todas = await sesiones(tester);
      expect(todas, hasLength(4));
      final nueva = todas.singleWhere((s) => s.distancia == 13);
      expect(nueva.tiempo, const Duration(hours: 1, minutes: 10));
      expect(nueva.velocidadMax, 32);
      expect(nueva.pulsoMax, 170);
      expect(nueva.fecha, hoy);
    } finally {
      await tester.runAsync(m.cerrar);
      await tester.runAsync(e.cerrar);
    }
  });
}
