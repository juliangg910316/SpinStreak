/// Tests de aceptación de la spec 003 marcados "(UI)": pantalla del
/// calendario, edición desde el calendario, sin datos, error y navegación.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'soporte.dart';

void main() {
  late Entorno entorno;
  late Montaje montaje;

  setUp(() {
    entorno = Entorno.nuevo();
    montaje = Montaje(entorno);
  });

  // La base se cierra fuera de la zona falsa del test de widget.
  Future<void> cerrar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(entorno.cerrar);
  }

  Future<void> conEjemplo(WidgetTester tester, {bool hoyTambien = false}) =>
      tester.runAsync(() async {
        await entorno.datosDeEjemplo();
        if (hoyTambien) await entorno.sesionHoy();
      });

  void esperarHoySinEntrenar() {
    expect(find.text(fechaHoy), findsOneWidget);
    expect(find.text(msgHoySinEntrenar), findsOneWidget);
  }

  group('Vista del mes', () {
    testWidgets('CA-3 (RF-1): se ven "Calendario", "octubre de 2026", las '
        'iniciales L a D en orden y los días del 1 al 31', (tester) async {
      await montaje.abrirCalendario(tester);

      expect(find.text('Calendario'), findsOneWidget);
      expect(find.text('octubre de 2026'), findsOneWidget);
      final iniciales = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
      final xs = <double>[];
      for (final i in iniciales) {
        expect(find.text(i), findsOneWidget, reason: 'Inicial $i');
        xs.add(tester.getCenter(find.text(i)).dx);
      }
      for (var k = 1; k < xs.length; k++) {
        expect(xs[k], greaterThan(xs[k - 1]), reason: 'Orden de iniciales');
      }
      for (var d = 1; d <= 31; d++) {
        expect(find.text('$d'), findsOneWidget, reason: 'Día $d');
      }
      await cerrar(tester);
    });

    testWidgets('CA-4 (RF-2): ‹ muestra "septiembre de 2026" y › vuelve a '
        '"octubre de 2026"', (tester) async {
      await montaje.abrirCalendario(tester);

      await tocar(tester, find.byTooltip('Mes anterior'));
      expect(find.text('septiembre de 2026'), findsOneWidget);
      expect(find.text('octubre de 2026'), findsNothing);

      await tocar(tester, find.byTooltip('Mes siguiente'));
      expect(find.text('octubre de 2026'), findsOneWidget);
      expect(find.text('septiembre de 2026'), findsNothing);
      await cerrar(tester);
    });

    testWidgets('CA-7 (RF-3): › está desactivada en el mes de hoy, activa '
        'tras ‹ y otra vez desactivada al volver', (tester) async {
      await montaje.abrirCalendario(tester);
      expect(flecha(tester, 'Mes siguiente').onPressed, isNull);

      await tocar(tester, find.byTooltip('Mes anterior'));
      expect(flecha(tester, 'Mes siguiente').onPressed, isNotNull);

      await tocar(tester, find.byTooltip('Mes siguiente'));
      expect(find.text('octubre de 2026'), findsOneWidget);
      expect(flecha(tester, 'Mes siguiente').onPressed, isNull);
      await cerrar(tester);
    });
  });

  group('Selección de día', () {
    testWidgets('CA-18 (RF-7, caso límite): al pulsar el 10 se ven su fecha, '
        'sus totales y sus dos sesiones ("18:00" antes que "8:00"); al pulsar '
        'el 14, su fecha y totales sin número de sesiones', (tester) async {
      await conEjemplo(tester);
      await montaje.abrirCalendario(tester);

      await tocarDia(tester, 10);
      expect(find.text('sábado, 10 de octubre de 2026'), findsOneWidget);
      expect(
        find.text('2 sesiones · 25,4 km · 1:05:20 · 610 kcal'),
        findsOneWidget,
      );
      // Fila de las 18:00 primero y la de las 8:00 después.
      expect(find.text('18:00'), findsOneWidget);
      expect(find.text(fila10Tarde), findsOneWidget);
      expect(find.text('21,9 km/h · 310 kcal'), findsOneWidget);
      expect(find.text('8:00'), findsOneWidget);
      expect(find.text('08:00'), findsNothing);
      expect(find.text(fila10Manana), findsOneWidget);
      expect(find.text('25,0 km/h · 300 kcal'), findsOneWidget);
      expect(yDe(tester, '18:00'), lessThan(yDe(tester, '8:00')));
      expect(yDe(tester, fila10Tarde), lessThan(yDe(tester, fila10Manana)));
      expect(
        yDe(tester, '21,9 km/h · 310 kcal'),
        lessThan(yDe(tester, '25,0 km/h · 300 kcal')),
      );
      expect(find.text(msgHoySinEntrenar), findsNothing);

      await tocarDia(tester, 14);
      expect(find.text('miércoles, 14 de octubre de 2026'), findsOneWidget);
      expect(find.text('14,2 km · 0:40:00 · 350 kcal'), findsOneWidget);
      expect(find.textContaining(RegExp(r'\d+ sesi')), findsNothing);
      expect(find.text('sábado, 10 de octubre de 2026'), findsNothing);
      await cerrar(tester);
    });

    testWidgets('CA-19 (RF-8): con hoy seleccionado, pulsar el 12 o el 20 no '
        'cambia nada', (tester) async {
      await conEjemplo(tester);
      await montaje.abrirCalendario(tester);
      esperarHoySinEntrenar();

      await tocarDia(tester, 12);
      esperarHoySinEntrenar();
      expect(montaje.cubit!.state.seleccionado, oct(15));

      await tocarDia(tester, 20);
      esperarHoySinEntrenar();
      expect(montaje.cubit!.state.seleccionado, oct(15));
      await cerrar(tester);
    });

    testWidgets('CA-20 (RF-15, RF-16): al abrir se ven la fecha de hoy y el '
        'mensaje de RF-16; tras pulsar el 10 y luego el 15, otra vez', (
      tester,
    ) async {
      await conEjemplo(tester);
      await montaje.abrirCalendario(tester);
      esperarHoySinEntrenar();

      await tocarDia(tester, 10);
      expect(find.text('sábado, 10 de octubre de 2026'), findsOneWidget);
      expect(find.text(msgHoySinEntrenar), findsNothing);

      await tocarDia(tester, 15);
      esperarHoySinEntrenar();
      expect(find.text('sábado, 10 de octubre de 2026'), findsNothing);
      await cerrar(tester);
    });

    testWidgets('CA-21 (RF-7, RF-15): con una sesión hoy a las 9:00, al '
        'abrir se ven la fecha de hoy y su fila (con "9:00"), sin el mensaje '
        'de RF-16', (tester) async {
      await tester.runAsync(entorno.sesionHoy);
      await montaje.abrirCalendario(tester);

      expect(find.text(fechaHoy), findsOneWidget);
      expect(find.text('9:00'), findsOneWidget);
      expect(find.text('09:00'), findsNothing);
      expect(find.text(filaHoy), findsOneWidget);
      expect(find.text('24,6 km/h · 290 kcal'), findsOneWidget);
      expect(find.text(msgHoySinEntrenar), findsNothing);
      await cerrar(tester);
    });

    testWidgets('CA-22 (RF-9, RF-10): ‹ muestra la ayuda; el 22 sus sesiones; '
        '‹ otra vez la ayuda; volver a octubre selecciona hoy', (tester) async {
      await conEjemplo(tester);
      await montaje.abrirCalendario(tester);

      await tocar(tester, find.byTooltip('Mes anterior'));
      expect(find.text(msgSinSeleccion), findsOneWidget);
      expect(find.text(fechaHoy), findsNothing);

      await tocarDia(tester, 22);
      expect(find.text('martes, 22 de septiembre de 2026'), findsOneWidget);
      expect(find.text(fila22Sep), findsOneWidget);
      expect(find.text(msgSinSeleccion), findsNothing);

      await tocar(tester, find.byTooltip('Mes anterior'));
      expect(find.text('agosto de 2026'), findsOneWidget);
      expect(find.text(msgSinSeleccion), findsOneWidget);
      expect(find.text('martes, 22 de septiembre de 2026'), findsNothing);

      await tocar(tester, find.byTooltip('Mes siguiente'));
      await tocar(tester, find.byTooltip('Mes siguiente'));
      expect(find.text('octubre de 2026'), findsOneWidget);
      esperarHoySinEntrenar();
      expect(find.text(msgSinSeleccion), findsNothing);
      await cerrar(tester);
    });
  });

  group('Edición desde el calendario', () {
    testWidgets('CA-23 (RF-11): tocar la fila con "8:00" del 10 abre '
        '"Editar sesión" con distancia "12,5"', (tester) async {
      await conEjemplo(tester);
      await montaje.abrirCalendario(tester);

      await tocarDia(tester, 10);
      await tocar(tester, find.text('8:00'));
      expect(find.text('Editar sesión'), findsOneWidget);
      expect(textoDe(tester, 'Distancia'), '12,5');
      await cerrar(tester);
    });

    testWidgets('CA-24 (RF-12, caso límite): cambiar la distancia a "13" y '
        'guardar vuelve con "Sesión actualizada", el 10 seleccionado y '
        'entrenado y los totales actualizados', (tester) async {
      await conEjemplo(tester);
      await montaje.abrirCalendario(tester);

      await tocarDia(tester, 10);
      await tocar(tester, find.text(fila10Manana));
      final distancia = campo('Distancia');
      await tester.ensureVisible(distancia);
      await tester.enterText(distancia, '13');
      await tester.pump();
      await tocar(tester, find.text('Guardar'));

      expect(find.text('Editar sesión'), findsNothing);
      expect(find.text('Sesión actualizada'), findsOneWidget);
      expect(montaje.cubit!.state.seleccionado, oct(10));
      expect(celda(montaje.cubit!.state.mes!, 10).entrenado, isTrue);
      expect(find.text('sábado, 10 de octubre de 2026'), findsOneWidget);
      expect(
        find.text('2 sesiones · 25,9 km · 1:05:20 · 610 kcal'),
        findsOneWidget,
      );
      await cerrar(tester);
    });

    testWidgets('CA-25 (RF-12): borrar la única sesión del 22 de septiembre '
        'vuelve con "Sesión borrada", sin el 22 marcado y sin selección', (
      tester,
    ) async {
      await conEjemplo(tester);
      await montaje.abrirCalendario(tester);

      await tocar(tester, find.byTooltip('Mes anterior'));
      await tocarDia(tester, 22);
      await borrarSesion(tester, fila22Sep);

      expect(find.text('Sesión borrada'), findsOneWidget);
      expect(find.text('septiembre de 2026'), findsOneWidget);
      final estado = montaje.cubit!.state;
      expect(celda(estado.mes!, 22).entrenado, isFalse);
      expect(estado.seleccionado, isNull);
      expect(find.text(msgSinSeleccion), findsOneWidget);
      await cerrar(tester);
    });

    testWidgets('CA-26 (RF-12): borrar la única sesión del 14 vuelve con '
        '"Sesión borrada" y la selección pasa a hoy', (tester) async {
      await conEjemplo(tester);
      await montaje.abrirCalendario(tester);

      await tocarDia(tester, 14);
      await borrarSesion(tester, fila14);

      expect(find.text('Sesión borrada'), findsOneWidget);
      final estado = montaje.cubit!.state;
      expect(celda(estado.mes!, 14).entrenado, isFalse);
      expect(estado.seleccionado, oct(15));
      esperarHoySinEntrenar();
      await cerrar(tester);
    });

    testWidgets('CA-27 (RF-12, RF-16): borrar la sesión de hoy con hoy '
        'seleccionado vuelve con "Sesión borrada" y hoy sigue seleccionado '
        'con el mensaje de RF-16', (tester) async {
      await conEjemplo(tester, hoyTambien: true);
      await montaje.abrirCalendario(tester);
      expect(find.text(msgHoySinEntrenar), findsNothing);

      await borrarSesion(tester, filaHoy);

      expect(find.text('Sesión borrada'), findsOneWidget);
      final estado = montaje.cubit!.state;
      expect(estado.seleccionado, oct(15));
      expect(celda(estado.mes!, 15).entrenado, isFalse);
      esperarHoySinEntrenar();
      await cerrar(tester);
    });
  });

  group('Sin datos y errores', () {
    testWidgets('CA-29 (RF-13): sin sesiones se ve octubre sin días '
        'entrenados, el mensaje de RF-13 encima y la fecha de hoy con RF-16 '
        'debajo', (tester) async {
      await montaje.abrirCalendario(tester);

      expect(find.text('octubre de 2026'), findsOneWidget);
      expect(entrenadosDe(montaje.cubit!.state.mes!), isEmpty);
      expect(montaje.cubit!.state.seleccionado, oct(15));
      expect(find.text(msgSinDias), findsOneWidget);
      esperarHoySinEntrenar();
      final yMes = yDe(tester, 'octubre de 2026');
      expect(yDe(tester, msgSinDias), lessThan(yMes));
      expect(yDe(tester, fechaHoy), greaterThan(yMes));
      expect(
        yDe(tester, msgHoySinEntrenar),
        greaterThan(yDe(tester, fechaHoy)),
      );
      await cerrar(tester);
    });

    testWidgets('CA-30 (RF-13, caso límite): borrar la única sesión, de hoy, '
        'vuelve con "Sesión borrada", el mensaje de RF-13 y hoy seleccionado '
        'con RF-16', (tester) async {
      await tester.runAsync(entorno.sesionHoy);
      await montaje.abrirCalendario(tester);
      expect(find.text(msgSinDias), findsNothing);

      await borrarSesion(tester, filaHoy);

      expect(find.text('Sesión borrada'), findsOneWidget);
      expect(find.text(msgSinDias), findsOneWidget);
      expect(montaje.cubit!.state.seleccionado, oct(15));
      esperarHoySinEntrenar();
      await cerrar(tester);
    });

    testWidgets('CA-31 (RF-14): si falla la carga se ve "No se pudo cargar el '
        'calendario." y no el mes ni las iniciales', (tester) async {
      await montaje.abrirCalendario(tester, repositorio: RepositorioQueFalla());

      expect(find.text(msgErrorCarga), findsOneWidget);
      expect(find.text('octubre de 2026'), findsNothing);
      for (final i in ['L', 'M', 'X', 'J', 'V', 'S', 'D']) {
        expect(find.text(i), findsNothing, reason: 'Inicial $i');
      }
      expect(find.text('15'), findsNothing);
      await cerrar(tester);
    });
  });

  group('Navegación', () {
    testWidgets('CA-32 (Navegación): "Calendario" en el inicio abre el '
        'calendario en octubre de 2026 y atrás vuelve al inicio', (
      tester,
    ) async {
      await montaje.abrirInicio(tester);
      expect(find.text('Racha actual'), findsOneWidget);

      await tocar(tester, find.text('Calendario'));
      expect(find.text('octubre de 2026'), findsOneWidget);

      await atras(tester);
      expect(find.text('octubre de 2026'), findsNothing);
      expect(find.text('Racha actual'), findsOneWidget);
      await cerrar(tester);
    });

    testWidgets('CA-33 (Navegación): tras borrar la única sesión desde el '
        'calendario y volver, el inicio muestra el mensaje de bienvenida', (
      tester,
    ) async {
      await tester.runAsync(entorno.sesionHoy);
      await montaje.abrirInicio(tester);
      expect(find.text(msgBienvenidaInicio), findsNothing);

      await tocar(tester, find.text('Calendario'));
      await borrarSesion(tester, filaHoy);
      expect(find.text('Sesión borrada'), findsOneWidget);

      await atras(tester);
      await asentar(tester);
      expect(find.text('octubre de 2026'), findsNothing);
      expect(find.text(msgBienvenidaInicio), findsOneWidget);
      await cerrar(tester);
    });
  });
}
