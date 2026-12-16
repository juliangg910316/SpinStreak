/// Tests de aceptación de la spec 009 sobre el cálculo de los totales
/// semanales y mensuales, sus títulos y sus formatos (CA-1 a CA-6, CA-9 y
/// CA-13).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:spin_streak/domain/evolution_calculator.dart';
import 'package:spin_streak/domain/models/totales_periodo.dart';
import 'package:spin_streak/utils/formatters.dart';

import 'soporte.dart';

/// Comprueba los totales de [p].
void esperarTotales(
  TotalesPeriodo p, {
  required DateTime inicio,
  required DateTime fin,
  required double distancia,
  required Duration tiempo,
  required int calorias,
  required int sesiones,
  required int dias,
}) {
  final id = 'Periodo $inicio';
  expect(p.inicio, inicio, reason: '$id: inicio');
  expect(p.fin, fin, reason: '$id: fin');
  expect(p.distancia, closeTo(distancia, 1e-9), reason: '$id: distancia');
  expect(p.tiempo, tiempo, reason: '$id: tiempo');
  expect(p.calorias, calorias, reason: '$id: calorías');
  expect(p.sesiones, sesiones, reason: '$id: sesiones');
  expect(p.dias, dias, reason: '$id: días');
}

/// Comprueba que [p] va de [inicio] a [fin] con todo a cero.
void esperarCero(TotalesPeriodo p, DateTime inicio, DateTime fin) =>
    esperarTotales(
      p,
      inicio: inicio,
      fin: fin,
      distancia: 0,
      tiempo: Duration.zero,
      calorias: 0,
      sesiones: 0,
      dias: 0,
    );

void main() {
  late Entorno e;

  setUpAll(() async {
    Intl.defaultLocale = 'es';
    await initializeDateFormatting('es');
  });

  setUp(() => e = Entorno.nuevo());
  tearDown(() => e.cerrar());

  Future<List<TotalesPeriodo>> semanas({DateTime? hoyDe}) async =>
      calcularEvolucion(
        await e.sesiones(),
        tipo: TipoPeriodo.semana,
        hoy: hoyDe ?? hoy,
      );

  Future<List<TotalesPeriodo>> meses({DateTime? hoyDe}) async =>
      calcularEvolucion(
        await e.sesiones(),
        tipo: TipoPeriodo.mes,
        hoy: hoyDe ?? hoy,
      );

  group('Cálculo semanal', () {
    test('CA-1 (RF-2, RF-3, RF-5, RF-7): con S1–S4, tres semanas: 14–20 dic, '
        '7–13 dic a cero y 30 nov – 6 dic', () async {
      await e.registrarBase();
      final s = await semanas();

      expect(s, hasLength(3));
      esperarTotales(
        s[0],
        inicio: DateTime(2026, 12, 14),
        fin: DateTime(2026, 12, 20),
        distancia: 15.25,
        tiempo: const Duration(minutes: 45),
        calorias: 450,
        sesiones: 1,
        dias: 1,
      );
      esperarCero(s[1], DateTime(2026, 12, 7), DateTime(2026, 12, 13));
      esperarTotales(
        s[2],
        inicio: DateTime(2026, 11, 30),
        fin: DateTime(2026, 12, 6),
        distancia: 35.5,
        tiempo: const Duration(hours: 1, minutes: 45),
        calorias: 1050,
        sesiones: 3,
        dias: 2,
      );
    });

    test('CA-2 (RF-3, caso límite): solo S1, tres semanas, las dos más '
        'recientes a cero', () async {
      await e.registrarEn(instanteS1, datosS1);
      final s = await semanas();

      expect(s, hasLength(3));
      esperarCero(s[0], DateTime(2026, 12, 14), DateTime(2026, 12, 20));
      esperarCero(s[1], DateTime(2026, 12, 7), DateTime(2026, 12, 13));
      esperarTotales(
        s[2],
        inicio: DateTime(2026, 11, 30),
        fin: DateTime(2026, 12, 6),
        distancia: 10,
        tiempo: const Duration(minutes: 30),
        calorias: 300,
        sesiones: 1,
        dias: 1,
      );
    });

    test('CA-3 (caso límite): el lunes 28 dic 2026 y el domingo 3 ene 2027 '
        'están en la misma semana y en meses distintos', () async {
      final hoyEnero = DateTime(2027, 1, 3, 18, 30);
      await e.registrarEn(DateTime(2026, 12, 28, 10), datosS1);
      await e.registrarEn(DateTime(2027, 1, 3, 10), datosS4);

      final s = await semanas(hoyDe: hoyEnero);
      expect(s, hasLength(1));
      esperarTotales(
        s.single,
        inicio: DateTime(2026, 12, 28),
        fin: DateTime(2027, 1, 3),
        distancia: 25.25,
        tiempo: const Duration(minutes: 75),
        calorias: 750,
        sesiones: 2,
        dias: 2,
      );
      expect(
        tituloPeriodo(s.single, tipo: TipoPeriodo.semana, hoy: hoyEnero),
        'Esta semana',
      );

      final m = await meses(hoyDe: hoyEnero);
      expect(m, hasLength(2));
      esperarTotales(
        m[0],
        inicio: DateTime(2027, 1, 1),
        fin: DateTime(2027, 1, 31),
        distancia: 15.25,
        tiempo: const Duration(minutes: 45),
        calorias: 450,
        sesiones: 1,
        dias: 1,
      );
      esperarTotales(
        m[1],
        inicio: DateTime(2026, 12, 1),
        fin: DateTime(2026, 12, 31),
        distancia: 10,
        tiempo: const Duration(minutes: 30),
        calorias: 300,
        sesiones: 1,
        dias: 1,
      );
    });

    test(
      'CA-3 (RF-4, caso límite): la semana que cruza el año se titula '
      '"28 dic – 3 ene 2027" cuando ya no es la actual ni la pasada',
      () async {
        final hoyMasTarde = DateTime(2027, 1, 20, 18, 30);
        await e.registrarEn(DateTime(2026, 12, 28, 10), datosS1);
        await e.registrarEn(DateTime(2027, 1, 3, 10), datosS4);

        final s = await semanas(hoyDe: hoyMasTarde);
        final cruce = s.singleWhere((p) => p.inicio == DateTime(2026, 12, 28));
        expect(
          tituloPeriodo(cruce, tipo: TipoPeriodo.semana, hoy: hoyMasTarde),
          '28 dic – 3 ene 2027',
        );
      },
    );
  });

  group('Cálculo mensual', () {
    test('CA-4 (RF-2, RF-5, RF-7): con S1–S4, diciembre y noviembre de '
        '2026', () async {
      await e.registrarBase();
      final m = await meses();

      expect(m, hasLength(2));
      esperarTotales(
        m[0],
        inicio: DateTime(2026, 12, 1),
        fin: DateTime(2026, 12, 31),
        distancia: 40.75,
        tiempo: const Duration(hours: 2),
        calorias: 1200,
        sesiones: 3,
        dias: 2,
      );
      esperarTotales(
        m[1],
        inicio: DateTime(2026, 11, 1),
        fin: DateTime(2026, 11, 30),
        distancia: 10,
        tiempo: const Duration(minutes: 30),
        calorias: 300,
        sesiones: 1,
        dias: 1,
      );
      expect(tituloPeriodo(m[0], tipo: TipoPeriodo.mes, hoy: hoy), 'Este mes');
      expect(
        tituloPeriodo(m[1], tipo: TipoPeriodo.mes, hoy: hoy),
        'Noviembre 2026',
      );
    });

    test('CA-5 (RF-3): 15 sep 2026 y hoy, cuatro meses con noviembre y '
        'octubre a cero', () async {
      await e.registrarEn(DateTime(2026, 9, 15, 10), datosS1);
      await e.registrarEn(instanteS4, datosS4);
      final m = await meses();

      expect(m, hasLength(4));
      expect(m[0].inicio, DateTime(2026, 12, 1));
      expect(m[0].sesiones, 1);
      esperarCero(m[1], DateTime(2026, 11, 1), DateTime(2026, 11, 30));
      esperarCero(m[2], DateTime(2026, 10, 1), DateTime(2026, 10, 31));
      expect(m[3].inicio, DateTime(2026, 9, 1));
      expect(m[3].fin, DateTime(2026, 9, 30));
      expect(m[3].sesiones, 1);
      expect(m[3].distancia, closeTo(10, 1e-9));
    });

    test('CA-6 (RF-6, caso límite): el 25 oct 2026 a las 0:30 (cambio de '
        'hora) cuenta en la semana del 19–25 oct y en octubre', () async {
      await e.registrarEn(DateTime(2026, 10, 25, 0, 30), datosS1);

      final s = await semanas();
      final semana = s.singleWhere((p) => p.inicio == DateTime(2026, 10, 19));
      esperarTotales(
        semana,
        inicio: DateTime(2026, 10, 19),
        fin: DateTime(2026, 10, 25),
        distancia: 10,
        tiempo: const Duration(minutes: 30),
        calorias: 300,
        sesiones: 1,
        dias: 1,
      );
      expect(s.last, semana, reason: 'Es la semana de la sesión más antigua');
      for (final p in s.where((p) => p != semana)) {
        expect(p.sesiones, 0, reason: 'Semana ${p.inicio}');
      }
      expect(
        tituloPeriodo(semana, tipo: TipoPeriodo.semana, hoy: hoy),
        '19–25 oct 2026',
      );

      final m = await meses();
      expect(m, hasLength(3));
      esperarTotales(
        m.last,
        inicio: DateTime(2026, 10, 1),
        fin: DateTime(2026, 10, 31),
        distancia: 10,
        tiempo: const Duration(minutes: 30),
        calorias: 300,
        sesiones: 1,
        dias: 1,
      );
    });

    test('Sin sesiones (RF-9): la lista de periodos está vacía', () async {
      expect(await semanas(), isEmpty);
      expect(await meses(), isEmpty);
    });
  });

  group('Títulos', () {
    test('CA-9 (RF-4): con "hoy" el 23 dic 2026, "Esta semana", "Semana '
        'pasada", "7–13 dic 2026" y "30 nov – 6 dic 2026"', () async {
      final hoy23 = DateTime(2026, 12, 23, 18, 30);
      await e.registrarBase();
      final s = await semanas(hoyDe: hoy23);

      expect(
        [
          for (final p in s)
            tituloPeriodo(p, tipo: TipoPeriodo.semana, hoy: hoy23),
        ],
        [
          'Esta semana',
          'Semana pasada',
          '7–13 dic 2026',
          '30 nov – 6 dic 2026',
        ],
      );
      expect(s[1].sesiones, 1, reason: 'La semana pasada tiene S4');
    });
  });

  group('Formatos', () {
    test('CA-13 (RNF formatos, caso límite): diciembre suma 105 horas y '
        '1.234,5 km: "105:00:00" y "1.234,50 km"', () async {
      await e.registrarDiciembreGrande();
      final m = await meses();

      expect(m, hasLength(1));
      expect(m.single.tiempo, const Duration(hours: 105));
      expect(m.single.distancia, closeTo(1234.5, 1e-6));
      expect(m.single.sesiones, 21);
      expect(m.single.dias, 16);
      expect(formatearTiempo(m.single.tiempo), '105:00:00');
      expect(formatearKmTotal(m.single.distancia), '1.234,50 km');
      expect(formatearSesiones(m.single.sesiones), '21 sesiones');
    });

    test('CA-13 (RNF formatos): distancia, tiempo, calorías, sesiones y '
        'días de un periodo', () {
      expect(formatearKmTotal(15.25), '15,25 km');
      expect(formatearKmTotal(35.5), '35,50 km');
      expect(formatearKmTotal(0), '0,00 km');
      expect(formatearKmTotal(1234.5), '1.234,50 km');
      expect(formatearTiempo(Duration.zero), '0:00:00');
      expect(formatearTiempo(const Duration(minutes: 45)), '0:45:00');
      expect(
        formatearTiempo(const Duration(hours: 12, minutes: 5, seconds: 20)),
        '12:05:20',
      );
      expect(formatearKcal(1200), '1.200 kcal');
      expect(formatearKcal(0), '0 kcal');
      expect(formatearSesiones(1), '1 sesión');
      expect(formatearSesiones(0), '0 sesiones');
      expect(formatearSesiones(5), '5 sesiones');
      expect(formatearDias(1), '1 día');
      expect(formatearDias(0), '0 días');
      expect(formatearDias(4), '4 días');
    });
  });
}
