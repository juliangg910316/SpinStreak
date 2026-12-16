/// Tests unitarios de `calcularEvolucion` (spec 009, tarea T1).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/domain/evolution_calculator.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/totales_periodo.dart';

int _id = 0;

Session _sesion(
  DateTime fecha, {
  double km = 10,
  int minutos = 30,
  int kcal = 300,
}) {
  return Session(
    id: ++_id,
    fecha: fecha,
    dia: DateTime(fecha.year, fecha.month, fecha.day),
    tiempo: Duration(minutes: minutos),
    distancia: km,
    calorias: kcal,
    odometro: 1000,
  );
}

void main() {
  _titulos();
  // Miércoles 16 de diciembre de 2026.
  final hoy = DateTime(2026, 12, 16, 18, 30);

  List<TotalesPeriodo> semanas(List<Session> s, [DateTime? h]) =>
      calcularEvolucion(s, tipo: TipoPeriodo.semana, hoy: h ?? hoy);
  List<TotalesPeriodo> meses(List<Session> s, [DateTime? h]) =>
      calcularEvolucion(s, tipo: TipoPeriodo.mes, hoy: h ?? hoy);

  test('sin sesiones devuelve lista vacía', () {
    expect(semanas([]), isEmpty);
    expect(meses([]), isEmpty);
  });

  test('solo una sesión de hoy: un único periodo', () {
    final s = semanas([_sesion(DateTime(2026, 12, 16, 18))]);
    expect(s, hasLength(1));
    expect(s.single.inicio, DateTime(2026, 12, 14));
    expect(s.single.fin, DateTime(2026, 12, 20));
    expect(s.single.sesiones, 1);
    expect(s.single.dias, 1);
    expect(meses([_sesion(DateTime(2026, 12, 16, 18))]), hasLength(1));
  });

  test('huecos: semanas intermedias y la actual aparecen con ceros', () {
    final s = semanas([_sesion(DateTime(2026, 11, 30, 10))]);
    expect(s.map((p) => p.inicio), [
      DateTime(2026, 12, 14),
      DateTime(2026, 12, 7),
      DateTime(2026, 11, 30),
    ]);
    expect(s[0].sesiones, 0);
    expect(s[0].distancia, 0);
    expect(s[0].tiempo, Duration.zero);
    expect(s[0].calorias, 0);
    expect(s[0].dias, 0);
    expect(s[1].sesiones, 0);
    expect(s[2].sesiones, 1);
  });

  test('semana que cruza de año es un solo periodo', () {
    final h = DateTime(2027, 1, 3);
    final s = semanas([
      _sesion(DateTime(2026, 12, 29, 9)),
      _sesion(DateTime(2027, 1, 2, 9)),
    ], h);
    expect(s, hasLength(1));
    expect(s.single.inicio, DateTime(2026, 12, 28));
    expect(s.single.fin, DateTime(2027, 1, 3));
    expect(s.single.sesiones, 2);
    expect(s.single.dias, 2);
  });

  test('varias sesiones el mismo día suman pero cuentan un día', () {
    final s = semanas([
      _sesion(DateTime(2026, 12, 16, 8), km: 5, minutos: 15, kcal: 150),
      _sesion(DateTime(2026, 12, 16, 19), km: 20.5, minutos: 60, kcal: 600),
    ]);
    expect(s.single.sesiones, 2);
    expect(s.single.dias, 1);
    expect(s.single.distancia, 25.5);
    expect(s.single.tiempo, const Duration(minutes: 75));
    expect(s.single.calorias, 750);
  });

  test('cambio de hora (25 oct 2026, 0:30) cuenta en su día local', () {
    final h = DateTime(2026, 10, 28);
    // Domingo 25: pertenece a la semana del lunes 19, no a la del 26.
    final todas = semanas([_sesion(DateTime(2026, 10, 25, 0, 30))], h);
    expect(todas, hasLength(2));
    expect(todas.last.inicio, DateTime(2026, 10, 19));
    expect(todas.last.sesiones, 1);
    expect(todas.last.fin, DateTime(2026, 10, 25));
  });

  test('meses: agrupa por mes con huecos y suma', () {
    final m = meses([
      _sesion(DateTime(2026, 10, 3, 9)),
      _sesion(DateTime(2026, 12, 2, 9), km: 5),
      _sesion(DateTime(2026, 12, 16, 9), km: 7),
    ]);
    expect(m.map((p) => p.inicio), [
      DateTime(2026, 12, 1),
      DateTime(2026, 11, 1),
      DateTime(2026, 10, 1),
    ]);
    expect(m[0].fin, DateTime(2026, 12, 31));
    expect(m[1].fin, DateTime(2026, 11, 30));
    expect(m[0].sesiones, 2);
    expect(m[0].distancia, 12);
    expect(m[1].sesiones, 0);
    expect(m[2].sesiones, 1);
  });

  test('meses que cruzan de año', () {
    final m = meses([_sesion(DateTime(2026, 12, 20, 9))], DateTime(2027, 1, 3));
    expect(m.map((p) => p.inicio), [
      DateTime(2027, 1, 1),
      DateTime(2026, 12, 1),
    ]);
  });
}

/// Tests de `tituloPeriodo` (spec 009, tarea T2).
void _titulos() {
  // Miércoles 16 de diciembre de 2026.
  final hoy = DateTime(2026, 12, 16, 18, 30);

  TotalesPeriodo periodo(DateTime inicio, DateTime fin) => TotalesPeriodo(
    inicio: inicio,
    fin: fin,
    distancia: 0,
    tiempo: Duration.zero,
    calorias: 0,
    sesiones: 0,
    dias: 0,
  );

  String semana(DateTime i, DateTime f, [DateTime? h]) =>
      tituloPeriodo(periodo(i, f), tipo: TipoPeriodo.semana, hoy: h ?? hoy);
  String mes(int a, int m, [DateTime? h]) => tituloPeriodo(
    periodo(DateTime(a, m, 1), DateTime(a, m + 1, 0)),
    tipo: TipoPeriodo.mes,
    hoy: h ?? hoy,
  );

  group('tituloPeriodo', () {
    test('semana actual y pasada', () {
      expect(
        semana(DateTime(2026, 12, 14), DateTime(2026, 12, 20)),
        'Esta semana',
      );
      expect(
        semana(DateTime(2026, 12, 7), DateTime(2026, 12, 13)),
        'Semana pasada',
      );
    });

    test('semana dentro del mismo mes', () {
      expect(
        semana(DateTime(2026, 11, 23), DateTime(2026, 11, 29)),
        '23–29 nov 2026',
      );
      expect(
        semana(DateTime(2026, 11, 16), DateTime(2026, 11, 22)),
        '16–22 nov 2026',
      );
    });

    test('semana que cruza mes y año', () {
      expect(
        semana(DateTime(2026, 10, 26), DateTime(2026, 11, 1)),
        '26 oct – 1 nov 2026',
      );
      expect(
        semana(
          DateTime(2026, 12, 28),
          DateTime(2027, 1, 3),
          DateTime(2027, 2, 1),
        ),
        '28 dic – 3 ene 2027',
      );
    });

    test('mes actual y mes con nombre', () {
      expect(mes(2026, 12), 'Este mes');
      expect(mes(2026, 11), 'Noviembre 2026');
    });

    test('las 12 abreviaturas', () {
      const abr = [
        'ene',
        'feb',
        'mar',
        'abr',
        'may',
        'jun',
        'jul',
        'ago',
        'sep',
        'oct',
        'nov',
        'dic',
      ];
      final h = DateTime(2030, 1, 1);
      for (var m = 1; m <= 12; m++) {
        expect(
          semana(DateTime(2026, m, 10), DateTime(2026, m, 16), h),
          '10–16 ${abr[m - 1]} 2026',
        );
      }
    });

    test('los 12 nombres de mes', () {
      const nombres = [
        'Enero',
        'Febrero',
        'Marzo',
        'Abril',
        'Mayo',
        'Junio',
        'Julio',
        'Agosto',
        'Septiembre',
        'Octubre',
        'Noviembre',
        'Diciembre',
      ];
      final h = DateTime(2030, 1, 1);
      for (var m = 1; m <= 12; m++) {
        expect(mes(2026, m, h), '${nombres[m - 1]} 2026');
      }
    });
  });
}
