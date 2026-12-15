/// Tests de aceptación de la spec 003 sobre las funciones puras del
/// calendario: construcción del mes (`construirMes`) y regla del día
/// seleccionado (`diaASeleccionar`).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/domain/calendar_month.dart';
import 'package:spin_streak/domain/models/mes_calendario.dart';

import 'soporte.dart';

/// Comprueba la forma general de la cuadrícula: semanas de 7 celdas, cada
/// día en la columna de su día de la semana (lunes = 0), días consecutivos
/// del 1 a [dias] y huecos solo antes del 1 y después del último.
void esperarCuadricula(MesCalendario mes, int anio, int numMes, int dias) {
  expect(mes.mes, DateTime(anio, numMes));
  for (final semana in mes.semanas) {
    expect(semana, hasLength(7));
  }
  final planas = mes.semanas.expand((s) => s).toList();
  final primero = planas.indexWhere((c) => c != null);
  final ultimo = planas.lastIndexWhere((c) => c != null);
  expect(ultimo - primero + 1, dias, reason: 'Sin huecos entre días');
  for (var i = primero; i <= ultimo; i++) {
    final c = planas[i];
    expect(c, isNotNull);
    expect(c!.dia, DateTime(anio, numMes, i - primero + 1));
    expect(c.dia.weekday, i % 7 + 1, reason: 'Día ${c.dia.day} en su columna');
  }
  expect(primero, lessThan(7), reason: 'La primera semana contiene el día 1');
  expect(planas.length - 1 - ultimo, lessThan(7));
}

int huecosAlPrincipio(MesCalendario mes) =>
    mes.semanas.first.takeWhile((c) => c == null).length;

void main() {
  group('Vista del mes', () {
    test('CA-1 (RF-1): octubre de 2026 tiene 5 semanas, 3 huecos al '
        'principio, el 1 en jueves, el 31 en sábado y 1 hueco al final', () {
      final mes = construirMes(DateTime(2026, 10, 20), <DateTime>{}, hoy);

      esperarCuadricula(mes, 2026, 10, 31);
      expect(mes.semanas, hasLength(5));
      expect(mes.semanas.first.sublist(0, 3), everyElement(isNull));
      expect(mes.semanas.first[3]?.dia, oct(1));
      expect(mes.semanas.last[5]?.dia, oct(31));
      expect(mes.semanas.last[6], isNull);
    });

    test('CA-2 (RF-1, caso límite): junio y marzo de 2026, febrero de 2028 '
        '(bisiesto) y febrero de 2027 tienen la cuadrícula correcta', () {
      final junio = construirMes(DateTime(2026, 6), <DateTime>{}, hoy);
      esperarCuadricula(junio, 2026, 6, 30);
      expect(huecosAlPrincipio(junio), 0);
      expect(junio.semanas.first.first?.dia, dia(2026, 6, 1));

      final marzo = construirMes(DateTime(2026, 3, 15), <DateTime>{}, hoy);
      esperarCuadricula(marzo, 2026, 3, 31);
      expect(huecosAlPrincipio(marzo), 6);
      expect(marzo.semanas, hasLength(6));

      final feb28 = construirMes(DateTime(2028, 2, 10), <DateTime>{}, hoy);
      esperarCuadricula(feb28, 2028, 2, 29);
      expect(huecosAlPrincipio(feb28), 1, reason: 'Empieza en martes');
      expect(celdasDe(feb28), hasLength(29));

      final feb27 = construirMes(DateTime(2027, 2), <DateTime>{}, hoy);
      esperarCuadricula(feb27, 2027, 2, 28);
      expect(feb27.semanas, hasLength(4));
      expect(
        feb27.semanas.expand((s) => s),
        everyElement(isNotNull),
        reason: '4 semanas exactas, sin huecos',
      );
    });

    test('CA-6 (RF-3): octubre de 2026 no permite avanzar; septiembre de '
        '2026 y diciembre de 2025 sí', () {
      expect(construirMes(oct(1), <DateTime>{}, hoy).puedeAvanzar, isFalse);
      expect(construirMes(sep(1), <DateTime>{}, hoy).puedeAvanzar, isTrue);
      expect(
        construirMes(dia(2025, 12, 1), <DateTime>{}, hoy).puedeAvanzar,
        isTrue,
      );
    });

    test('CA-10 (RF-5): solo el día 15 es "hoy"; si hoy tiene sesión, es a la '
        'vez "hoy" y entrenado', () {
      final mes = construirMes(oct(1), {oct(10)}, hoy);
      expect(
        [
          for (final c in celdasDe(mes))
            if (c.esHoy) c.dia,
        ],
        [oct(15)],
      );

      final conHoy = construirMes(oct(1), {oct(10), oct(15)}, hoy);
      final celda15 = celda(conHoy, 15);
      expect(celda15.esHoy, isTrue);
      expect(celda15.entrenado, isTrue);
    });

    test('CA-11 (RF-6): los días 16 a 31 son futuros y ninguno sale '
        'entrenado aunque se pase el 20; el 15 no es futuro; septiembre no '
        'tiene futuros', () {
      final mes = construirMes(oct(1), {oct(10), oct(20)}, hoy);
      for (final c in celdasDe(mes)) {
        expect(c.esFuturo, c.dia.day >= 16, reason: 'Día ${c.dia.day}');
        if (c.esFuturo) {
          expect(c.entrenado, isFalse, reason: 'Día ${c.dia.day}');
        }
      }
      expect(celda(mes, 15).esFuturo, isFalse);
      expect(celda(mes, 20).entrenado, isFalse);
      expect(celda(mes, 10).entrenado, isTrue);

      final septiembre = construirMes(sep(1), {oct(10)}, hoy);
      expect(celdasDe(septiembre).where((c) => c.esFuturo), isEmpty);
    });
  });

  group('Selección de día', () {
    final diasEjemplo = {sep(22), oct(3), oct(10), oct(14)};

    test('CA-15 (RF-12, RF-15): regla de qué día queda seleccionado', () {
      // Al abrir en el mes de hoy: hoy.
      expect(
        diaASeleccionar(
          previo: null,
          diasEntrenados: diasEjemplo,
          mesVisible: oct(1),
          hoy: hoy,
        ),
        oct(15),
      );
      // Al abrir en otro mes: ninguno.
      expect(
        diaASeleccionar(
          previo: null,
          diasEntrenados: diasEjemplo,
          mesVisible: sep(1),
          hoy: hoy,
        ),
        isNull,
      );
      // Recarga con un día seleccionado que sigue teniendo sesiones.
      expect(
        diaASeleccionar(
          previo: oct(10),
          diasEntrenados: diasEjemplo,
          mesVisible: oct(1),
          hoy: hoy,
        ),
        oct(10),
      );
      expect(
        diaASeleccionar(
          previo: sep(22),
          diasEntrenados: diasEjemplo,
          mesVisible: sep(1),
          hoy: hoy,
        ),
        sep(22),
      );
      // Hoy seleccionado sin sesiones: hoy.
      expect(
        diaASeleccionar(
          previo: oct(15),
          diasEntrenados: diasEjemplo,
          mesVisible: oct(1),
          hoy: hoy,
        ),
        oct(15),
      );
      // Otro día del mes de hoy que ya no tiene sesiones: hoy.
      expect(
        diaASeleccionar(
          previo: oct(14),
          diasEntrenados: {sep(22), oct(3), oct(10)},
          mesVisible: oct(1),
          hoy: hoy,
        ),
        oct(15),
      );
      // Un día de otro mes que ya no tiene sesiones: ninguno.
      expect(
        diaASeleccionar(
          previo: sep(22),
          diasEntrenados: {oct(3), oct(10), oct(14)},
          mesVisible: sep(1),
          hoy: hoy,
        ),
        isNull,
      );
    });

    test('CA-16 (RF-7, RF-8): se pueden seleccionar los días entrenados y '
        'hoy, no un día pasado sin sesiones ni uno futuro', () {
      final mes = construirMes(oct(1), diasEjemplo, hoy);
      for (final d in [3, 10, 14, 15]) {
        expect(celda(mes, d).seleccionable, isTrue, reason: 'Día $d');
      }
      for (final d in [12, 20]) {
        expect(celda(mes, d).seleccionable, isFalse, reason: 'Día $d');
      }
    });
  });
}
