/// Tests de aceptación de la spec 003 sobre el estado del calendario
/// (`CalendarCubit`) con el repositorio real sobre drift en memoria.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/ui/calendar/view_model/calendar_cubit.dart';

import 'soporte.dart';

void main() {
  late Entorno entorno;

  setUp(() => entorno = Entorno.nuevo());
  tearDown(() => entorno.cerrar());

  Future<CalendarCubit> cargado() async {
    final cubit = entorno.nuevoCubit();
    await cubit.cargar();
    return cubit;
  }

  group('Vista del mes', () {
    test('CA-5 (RF-2, caso límite): retroceder 10 meses desde octubre de '
        '2026 muestra diciembre de 2025', () async {
      final cubit = await cargado();
      expect(cubit.state.mesVisible, oct(1));
      for (var i = 0; i < 10; i++) {
        cubit.mesAnterior();
      }
      expect(cubit.state.mesVisible, dia(2025, 12, 1));
      expect(cubit.state.mes?.mes, dia(2025, 12, 1));
    });

    test('CA-6 (RF-3): en el mes de hoy, pedir el mes siguiente no cambia el '
        'mes visible', () async {
      final cubit = await cargado();
      expect(cubit.state.mes?.puedeAvanzar, isFalse);
      cubit.mesSiguiente();
      expect(cubit.state.mesVisible, oct(1));
      expect(cubit.state.mes?.mes, oct(1));

      cubit.mesAnterior();
      expect(cubit.state.mes?.puedeAvanzar, isTrue);
      cubit.mesSiguiente();
      expect(cubit.state.mesVisible, oct(1));
    });

    test('CA-8 (RF-4, caso límite): con los datos de ejemplo, en octubre '
        'solo están entrenados el 3, el 10 y el 14; el 10 es una sola '
        'celda', () async {
      await entorno.datosDeEjemplo();
      final cubit = await cargado();
      final mes = cubit.state.mes!;
      expect(mes.mes, oct(1));
      expect(entrenadosDe(mes), [3, 10, 14]);
      expect(celdasDe(mes).where((c) => c.dia == oct(10)), hasLength(1));
      expect(celdasDe(mes), hasLength(31));
    });

    test('CA-9 (RF-4, caso límite): agosto de 2026, anterior a la primera '
        'sesión, no tiene días entrenados', () async {
      await entorno.datosDeEjemplo();
      final cubit = await cargado();
      cubit
        ..mesAnterior()
        ..mesAnterior();
      expect(cubit.state.mesVisible, dia(2026, 8, 1));
      expect(entrenadosDe(cubit.state.mes!), isEmpty);
      expect(celdasDe(cubit.state.mes!), hasLength(31));
    });

    test('CA-12 (RF-4, caso límite): dos sesiones el 29 de marzo de 2026 '
        '(cambio de hora) a las 01:30 y 23:30 solo marcan el 29', () async {
      await entorno.registrarEn(DateTime(2026, 3, 29, 1, 30), datos3);
      await entorno.registrarEn(DateTime(2026, 3, 29, 23, 30), datos14);
      final cubit = await cargado();
      for (var i = 0; i < 7; i++) {
        cubit.mesAnterior();
      }
      expect(cubit.state.mesVisible, dia(2026, 3, 1));
      expect(entrenadosDe(cubit.state.mes!), [29]);
    });
  });

  group('Selección de día', () {
    test('CA-13 (RF-15): al abrir, el día seleccionado es el 15 de octubre '
        'de 2026 sin hora, sin sesiones hoy', () async {
      await entorno.datosDeEjemplo();
      final cubit = await cargado();
      expect(cubit.state.seleccionado, oct(15));
    });

    test('CA-13 (RF-15): al abrir, el día seleccionado es el 15 de octubre '
        'de 2026 sin hora, con una sesión hoy', () async {
      await entorno.datosDeEjemplo();
      await entorno.sesionHoy();
      final cubit = await cargado();
      expect(cubit.state.seleccionado, oct(15));
    });

    test('CA-14 (RF-10, RF-15): al pasar a septiembre no hay selección; al '
        'volver a octubre, hoy vuelve a estar seleccionado', () async {
      await entorno.datosDeEjemplo();
      final cubit = await cargado();
      expect(cubit.state.seleccionado, oct(15));
      cubit.mesAnterior();
      expect(cubit.state.mesVisible, sep(1));
      expect(cubit.state.seleccionado, isNull);
      cubit.mesSiguiente();
      expect(cubit.state.mesVisible, oct(1));
      expect(cubit.state.seleccionado, oct(15));
    });

    test('CA-17 (RF-7, RF-8): se selecciona el 10; intentar el 12 o el 20 no '
        'cambia nada; seleccionar el 15 (hoy) lo selecciona', () async {
      await entorno.datosDeEjemplo();
      final cubit = await cargado();
      cubit.seleccionarDia(oct(10));
      expect(cubit.state.seleccionado, oct(10));
      cubit.seleccionarDia(oct(12));
      expect(cubit.state.seleccionado, oct(10));
      cubit.seleccionarDia(oct(20));
      expect(cubit.state.seleccionado, oct(10));
      cubit.seleccionarDia(oct(15));
      expect(cubit.state.seleccionado, oct(15));
    });
  });

  group('Edición desde el calendario', () {
    test('CA-28 (RF-12, caso límite): cargado a las 23:50 y recargado a las '
        '00:10 del 16, "hoy" pasa a ser el 16 y queda seleccionado', () async {
      await entorno.datosDeEjemplo();
      entorno.relojCubit.ahora = DateTime(2026, 10, 15, 23, 50);
      final cubit = await cargado();
      expect(cubit.state.seleccionado, oct(15));
      expect(celda(cubit.state.mes!, 16).esFuturo, isTrue);

      entorno.relojCubit.ahora = DateTime(2026, 10, 16, 0, 10);
      await cubit.cargar();
      final mes = cubit.state.mes!;
      expect(celda(mes, 16).esHoy, isTrue);
      expect(celda(mes, 16).esFuturo, isFalse);
      expect(celda(mes, 15).esHoy, isFalse);
      expect(cubit.state.seleccionado, oct(16));
    });
  });
}
