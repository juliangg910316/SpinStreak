/// Tests unitarios del récord de calorías en `records_calculator.dart`
/// (spec 004, plan §11).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/domain/models/record_personal.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/domain/records_calculator.dart';

Session _sesion(int id, int calorias, {DateTime? fecha}) {
  final f = fecha ?? DateTime(2026, 10, id);
  return Session(
    id: id,
    fecha: f,
    dia: DateTime(f.year, f.month, f.day),
    tiempo: const Duration(minutes: 30),
    distancia: 10,
    calorias: calorias,
    odometro: 1000,
  );
}

SessionData _datos(int calorias) => SessionData(
  tiempo: const Duration(minutes: 30),
  distancia: 10,
  calorias: calorias,
  odometro: 1000,
);

void main() {
  group('calcularRecords con calorías', () {
    test('devuelve 5 récords en el orden de TipoRecord', () {
      final records = calcularRecords([_sesion(1, 100), _sesion(2, 300)]);
      expect(records.map((r) => r.tipo), TipoRecord.values);
      expect(records, hasLength(5));
      expect(TipoRecord.values[2], TipoRecord.calorias);
      final cal = records.firstWhere((r) => r.tipo == TipoRecord.calorias);
      expect(cal.sesion?.id, 2);
    });

    test('empate de calorías: gana la más antigua', () {
      final records = calcularRecords([_sesion(2, 300), _sesion(1, 300)]);
      final cal = records.firstWhere((r) => r.tipo == TipoRecord.calorias);
      expect(cal.sesion?.id, 1);
    });

    test('todas con 0 kcal: récord con sesión, no null', () {
      final records = calcularRecords([_sesion(2, 0), _sesion(1, 0)]);
      final cal = records.firstWhere((r) => r.tipo == TipoRecord.calorias);
      expect(cal.sesion?.id, 1);
    });
  });

  group('recordsBatidos con calorías', () {
    test('cuenta calorías si es estrictamente mayor', () {
      expect(recordsBatidos([_sesion(1, 300)], _datos(301)), [
        TipoRecord.calorias,
      ]);
    });

    test('un empate no bate', () {
      expect(recordsBatidos([_sesion(1, 300)], _datos(300)), isEmpty);
    });

    test('va tras distancia y antes de velocidad máxima', () {
      final anterior = _sesion(1, 100);
      const nueva = SessionData(
        tiempo: Duration(minutes: 31),
        distancia: 11,
        calorias: 200,
        odometro: 1000,
      );
      expect(recordsBatidos([anterior], nueva), [
        TipoRecord.tiempo,
        TipoRecord.distancia,
        TipoRecord.calorias,
      ]);
    });

    test('0 kcal nunca bate', () {
      expect(recordsBatidos([_sesion(1, 0)], _datos(0)), isEmpty);
    });
  });
}
