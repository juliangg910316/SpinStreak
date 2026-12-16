/// Tests de aceptación de la spec 004 sobre la pantalla "Récords", la
/// corrección de un récord y la navegación (CA-12 a CA-18, CA-24 y CA-29).
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/domain/models/session.dart';

import 'soporte.dart';
import 'soporte_ui.dart';

const String jueves8 = 'jueves, 8 de octubre de 2026';
const String viernes9 = 'viernes, 9 de octubre de 2026';
const String sabado10 = 'sábado, 10 de octubre de 2026';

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

  Future<Session> soloS1(WidgetTester tester) async =>
      (await tester.runAsync(e.registrarSoloS1))!;

  Future<List<Session>> sesiones(WidgetTester tester) async =>
      (await tester.runAsync(e.sesiones))!;

  group('Pantalla de récords', () {
    testUi('CA-12 (RF-1, RF-2, RF-6): los cinco récords de arriba abajo con '
        'su valor y su fecha', (tester) async {
      await base(tester);
      await m.abrirRecords(tester);

      expect(find.text('Récords'), findsOneWidget);
      final alturas = [
        for (final n in nombresRecords) tester.getTopLeft(find.text(n)).dy,
      ];
      for (var i = 1; i < alturas.length; i++) {
        expect(
          alturas[i],
          greaterThan(alturas[i - 1]),
          reason:
              '"${nombresRecords[i]}" va debajo de '
              '"${nombresRecords[i - 1]}"',
        );
      }
      esperarRecord(nombreTiempo, '1:05:20', jueves8);
      esperarRecord(nombreDistancia, '12,34 km', jueves8);
      esperarRecord(nombreCalorias, '500 kcal', jueves8);
      esperarRecord(nombreVelocidad, '32 km/h', viernes9);
      esperarRecord(nombrePulso, '160 ppm', viernes9);
      expect(find.text(msgSinRecords), findsNothing);
    });

    testUi('CA-13 (RF-3): con solo S1, velocidad máxima y pulso muestran '
        '"Sin datos"', (tester) async {
      await soloS1(tester);
      await m.abrirRecords(tester);

      esperarRecord(nombreTiempo, '1:05:20', jueves8);
      esperarRecord(nombreDistancia, '12,34 km', jueves8);
      esperarRecord(nombreCalorias, '500 kcal', jueves8);
      esperarSinDatos(nombreVelocidad);
      esperarSinDatos(nombrePulso);
      expect(find.text(msgSinRecords), findsNothing);
    });

    testUi('CA-14 (RF-4): sin sesiones, el mensaje va encima de los cinco '
        'récords "Sin datos"', (tester) async {
      await m.abrirRecords(tester);

      expect(find.text(msgSinRecords), findsOneWidget);
      final yMensaje = tester.getTopLeft(find.text(msgSinRecords)).dy;
      for (final n in nombresRecords) {
        expect(
          tester.getTopLeft(find.text(n)).dy,
          greaterThan(yMensaje),
          reason: 'El mensaje va encima de "$n"',
        );
        esperarSinDatos(n);
      }
      expect(find.text('Sin datos'), findsNWidgets(5));
    });

    testWidgets('CA-15 (RF-7): si falla la carga se ve el error y ningún '
        'récord', (tester) async {
      final montaje = Montaje(RepositorioQueNoCarga());
      await montaje.abrirRecords(tester);

      expect(find.text(msgErrorCarga), findsOneWidget);
      for (final n in nombresRecords) {
        expect(find.text(n), findsNothing, reason: n);
      }
      expect(find.text('Sin datos'), findsNothing);
      expect(find.text(msgSinRecords), findsNothing);
    });

    testUi('CA-29 (RNF de formato): una única sesión de 1.200 kcal muestra '
        '"1.200 kcal" con su fecha', (tester) async {
      await tester.runAsync(
        () => e.registrarEn(instanteS1, datosS1.copyWith(calorias: 1200)),
      );
      await m.abrirRecords(tester);

      esperarRecord(nombreCalorias, '1.200 kcal', jueves8);
    });
  });

  group('Corregir un récord', () {
    testUi('CA-16 (RF-8): tocar un récord con valor abre "Editar sesión" con '
        'su sesión', (tester) async {
      await base(tester);
      await m.abrirRecords(tester);

      await tocar(tester, find.text(nombreDistancia));
      expect(find.text('Editar sesión'), findsOneWidget);
      expect(textoDe(tester, 'Distancia'), '12,34');
      expect(find.byTooltip('Borrar'), findsOneWidget);
    });

    testUi('CA-16 (RF-8): tocar un récord "Sin datos" no hace nada', (
      tester,
    ) async {
      await soloS1(tester);
      await m.abrirRecords(tester);

      await tocar(tester, find.text(nombrePulso));
      expect(find.text('Editar sesión'), findsNothing);
      expect(find.text('Récords'), findsOneWidget);
      expect(find.text(nombrePulso), findsOneWidget);
      expect(m.formCubit, isNull, reason: 'No se abre el formulario');
    });

    testUi('CA-17 (RF-9, RF-5): editar la sesión de un récord vuelve con '
        '"Sesión actualizada" y lo recalcula', (tester) async {
      await base(tester);
      await m.abrirRecords(tester);

      await tocar(tester, find.text(nombreDistancia));
      expect(find.text('Editar sesión'), findsOneWidget);
      await escribir(tester, 'Distancia', '9');
      await tocar(tester, find.text('Guardar'));

      expect(find.text('Editar sesión'), findsNothing);
      expect(find.text('Récords'), findsOneWidget);
      expect(find.text('Sesión actualizada'), findsOneWidget);
      esperarRecord(nombreDistancia, '10 km', viernes9);
    });

    testUi('CA-18 (RF-9, RF-5): borrar la sesión de un récord vuelve con '
        '"Sesión borrada" y lo recalcula', (tester) async {
      await base(tester);
      await m.abrirRecords(tester);

      await tocar(tester, find.text(nombrePulso));
      expect(find.text('Editar sesión'), findsOneWidget);
      await tocar(tester, find.byTooltip('Borrar'));
      expect(find.text('¿Borrar esta sesión?'), findsOneWidget);
      await tocar(tester, find.text('Borrar').last);

      expect(find.text('Editar sesión'), findsNothing);
      expect(find.text('Récords'), findsOneWidget);
      expect(find.text('Sesión borrada'), findsOneWidget);
      esperarRecord(nombrePulso, '140 ppm', sabado10);
      expect(await sesiones(tester), hasLength(2));
    });
  });

  group('Navegación', () {
    testUi('CA-24 (navegación, RF-5): inicio → Récords → atrás; tras '
        'registrar 13 km, el récord de distancia es de hoy', (tester) async {
      await base(tester);
      await m.abrirInicio(tester);

      await tocar(tester, find.text('Récords'));
      expect(find.text(nombreTiempo), findsOneWidget);
      esperarRecord(nombreDistancia, '12,34 km', jueves8);

      await tester.binding.handlePopRoute();
      await asentar(tester);
      expect(find.text(nombreTiempo), findsNothing);
      expect(find.text('Registrar sesión'), findsOneWidget);

      await tocar(tester, find.text('Registrar sesión'));
      expect(find.byType(TextField), findsWidgets);
      await rellenarYGuardar(
        tester,
        m,
        tiempo: const Duration(minutes: 10),
        distancia: '13',
      );
      expect(find.byType(TextField), findsNothing);

      await tocar(tester, find.text('Récords'));
      expect(find.text(nombreTiempo), findsOneWidget);
      esperarRecord(nombreDistancia, '13 km', sabado10);
    });
  });
}
