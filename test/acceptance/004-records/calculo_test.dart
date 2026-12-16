/// Tests de aceptación de la spec 004 sobre el cálculo de los récords y los
/// récords batidos (CA-1 a CA-11 y CA-26 a CA-28).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/domain/models/record_personal.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/domain/records_calculator.dart';
import 'package:spin_streak/ui/records/view_model/records_cubit.dart';
import 'package:spin_streak/ui/records/view_model/records_state.dart';

import 'soporte.dart';

/// Orden de la tabla de definiciones de la spec.
const List<TipoRecord> ordenSpec = [
  TipoRecord.tiempo,
  TipoRecord.distancia,
  TipoRecord.calorias,
  TipoRecord.velocidadMax,
  TipoRecord.pulsoMax,
];

/// Récord del tipo [tipo] en [records].
RecordPersonal recordDe(List<RecordPersonal> records, TipoRecord tipo) =>
    records.singleWhere((r) => r.tipo == tipo);

/// Id de la sesión del récord [tipo], o null si no tiene sesión.
int? idDe(List<RecordPersonal> records, TipoRecord tipo) =>
    recordDe(records, tipo).sesion?.id;

/// Datos de una sesión nueva para comprobar si bate récords. Si el caso no
/// dice las calorías, son menos de 500 (no bate el récord de S1).
SessionData nueva({
  required Duration tiempo,
  required double distancia,
  int calorias = 400,
  int? velocidadMax,
  int? pulsoMax,
}) => SessionData(
  tiempo: tiempo,
  distancia: distancia,
  calorias: calorias,
  odometro: 1100,
  velocidadMax: velocidadMax,
  pulsoMax: pulsoMax,
);

void main() {
  late Entorno e;

  setUp(() => e = Entorno.nuevo());
  tearDown(() => e.cerrar());

  group('Cálculo de los récords', () {
    test('CA-1 (RF-1, RF-2, RF-6): cinco récords en orden; empate de '
        'velocidad máxima para la más antigua', () async {
      final b = await e.registrarBase();
      final sesiones = await e.sesiones();

      // El resultado no debe depender del orden de la lista de entrada.
      for (final lista in [sesiones, sesiones.reversed.toList()]) {
        final records = calcularRecords(lista);
        expect(records.map((r) => r.tipo).toList(), ordenSpec);
        expect(idDe(records, TipoRecord.tiempo), b.s1.id);
        expect(idDe(records, TipoRecord.distancia), b.s1.id);
        expect(idDe(records, TipoRecord.calorias), b.s1.id);
        expect(recordDe(records, TipoRecord.calorias).sesion?.calorias, 500);
        expect(
          idDe(records, TipoRecord.velocidadMax),
          b.s2.id,
          reason: 'Empate a 32 entre S2 y S3: gana la más antigua (S2)',
        );
        expect(idDe(records, TipoRecord.pulsoMax), b.s2.id);
        expect(recordDe(records, TipoRecord.tiempo).sesion?.fecha, instanteS1);
        expect(
          recordDe(records, TipoRecord.velocidadMax).sesion?.fecha,
          instanteS2,
        );
      }
    });

    test('CA-2 (RF-3): sin velocidad máxima ni pulso, esos récords quedan '
        'sin sesión', () async {
      await e.registrarEn(instanteS1, datosS1);
      await e.registrarEn(
        instanteS2,
        const SessionData(
          tiempo: Duration(minutes: 40),
          distancia: 15,
          calorias: 350,
          odometro: 1020,
        ),
      );
      final todas = await e.sesiones();
      final s1 = todas.singleWhere((s) => s.fecha == instanteS1);
      final otra = todas.singleWhere((s) => s.fecha == instanteS2);

      final records = calcularRecords(todas);
      expect(records.map((r) => r.tipo).toList(), ordenSpec);
      expect(idDe(records, TipoRecord.tiempo), s1.id);
      expect(idDe(records, TipoRecord.distancia), otra.id);
      expect(
        idDe(records, TipoRecord.calorias),
        s1.id,
        reason: 'Las calorías son obligatorias: tienen sesión (500 > 350)',
      );
      expect(recordDe(records, TipoRecord.velocidadMax).sesion, isNull);
      expect(recordDe(records, TipoRecord.pulsoMax).sesion, isNull);
    });

    test('CA-3 (RF-4): sin sesiones, los cinco récords están sin sesión', () {
      final records = calcularRecords(const <Session>[]);
      expect(records.map((r) => r.tipo).toList(), ordenSpec);
      expect(records, hasLength(5));
      for (final r in records) {
        expect(r.sesion, isNull, reason: '${r.tipo}');
      }
    });

    test('CA-4 (RF-6): misma fecha y hora y misma distancia, gana la que se '
        'registró primero', () async {
      await e.registrarEn(instanteS2, datosS2);
      await e.registrarEn(instanteS2, datosS2);
      final todas = await e.sesiones();
      expect(todas, hasLength(2));
      final primera = todas.map((s) => s.id).reduce((a, b) => a < b ? a : b);

      for (final lista in [todas, todas.reversed.toList()]) {
        final records = calcularRecords(lista);
        expect(idDe(records, TipoRecord.distancia), primera);
      }
    });

    test('CA-5: dos sesiones el mismo día compiten por separado', () async {
      await e.registrarEn(
        DateTime(2026, 10, 10, 9),
        nueva(tiempo: const Duration(minutes: 30), distancia: 10),
      );
      await e.registrarEn(
        DateTime(2026, 10, 10, 12),
        nueva(tiempo: const Duration(minutes: 30), distancia: 12),
      );
      final todas = await e.sesiones();
      final de12 = todas.singleWhere((s) => s.distancia == 12);

      final records = calcularRecords(todas);
      final distancia = recordDe(records, TipoRecord.distancia).sesion;
      expect(distancia?.id, de12.id);
      expect(distancia?.distancia, 12, reason: 'No se suman (no 22 km)');
    });

    test('CA-6 (RF-5): editar y borrar la sesión de un récord lo recalcula al '
        'recargar', () async {
      final b = await e.registrarBase();
      final cubit = RecordsCubit(sessionRepository: e.repo);
      addTearDown(cubit.close);

      await cubit.cargar();
      expect(cubit.state.status, RecordsStatus.ready);
      expect(idDe(cubit.state.records, TipoRecord.distancia), b.s1.id);

      valorDe(
        await e.repo.updateSession(b.s1.id, datosS1.copyWith(distancia: 9)),
      );
      await cubit.cargar();
      expect(cubit.state.status, RecordsStatus.ready);
      expect(idDe(cubit.state.records, TipoRecord.distancia), b.s2.id);

      valorDe(await e.repo.deleteSession(b.s2.id));
      valorDe(await e.repo.deleteSession(b.s3.id));
      await cubit.cargar();
      expect(cubit.state.status, RecordsStatus.ready);
      expect(cubit.state.records.map((r) => r.tipo).toList(), ordenSpec);
      expect(
        recordDe(cubit.state.records, TipoRecord.velocidadMax).sesion,
        isNull,
      );
      expect(recordDe(cubit.state.records, TipoRecord.pulsoMax).sesion, isNull);
    });

    test('CA-26 (RF-1, RF-6): empate a 500 kcal, el récord de calorías es de '
        'S1 (la más antigua)', () async {
      await e.registrarEn(instanteS1, datosS1);
      await e.registrarEn(
        instanteS2,
        nueva(
          tiempo: const Duration(minutes: 30),
          distancia: 10,
          calorias: 500,
        ),
      );
      final todas = await e.sesiones();
      expect(todas, hasLength(2));
      final s1 = todas.singleWhere((s) => s.fecha == instanteS1);

      for (final lista in [todas, todas.reversed.toList()]) {
        final records = calcularRecords(lista);
        expect(idDe(records, TipoRecord.calorias), s1.id);
        expect(
          recordDe(records, TipoRecord.calorias).sesion?.fecha,
          instanteS1,
        );
      }
    });

    test(
      'CA-26 (caso límite): con solo sesiones de 0 kcal, el récord de '
      'calorías tiene sesión (la más antigua), no está "Sin datos"',
      () async {
        await e.registrarEn(instanteS1, datosS1.copyWith(calorias: 0));
        await e.registrarEn(instanteS2, datosS2.copyWith(calorias: 0));
        final todas = await e.sesiones();
        final s1 = todas.singleWhere((s) => s.fecha == instanteS1);

        for (final lista in [todas, todas.reversed.toList()]) {
          final records = calcularRecords(lista);
          final calorias = recordDe(records, TipoRecord.calorias).sesion;
          expect(calorias, isNotNull, reason: '0 kcal es un récord válido');
          expect(calorias?.id, s1.id);
          expect(calorias?.calorias, 0);
        }
      },
    );

    test('CA-27 (RF-5): borrar S1 pasa el récord de calorías a S2; editar S3 '
        'a 350 kcal lo pasa a S3', () async {
      final b = await e.registrarBase();
      final cubit = RecordsCubit(sessionRepository: e.repo);
      addTearDown(cubit.close);

      await cubit.cargar();
      expect(cubit.state.status, RecordsStatus.ready);
      expect(idDe(cubit.state.records, TipoRecord.calorias), b.s1.id);

      valorDe(await e.repo.deleteSession(b.s1.id));
      await cubit.cargar();
      expect(cubit.state.status, RecordsStatus.ready);
      expect(idDe(cubit.state.records, TipoRecord.calorias), b.s2.id);
      expect(
        recordDe(cubit.state.records, TipoRecord.calorias).sesion?.calorias,
        300,
      );

      valorDe(
        await e.repo.updateSession(b.s3.id, datosS3.copyWith(calorias: 350)),
      );
      await cubit.cargar();
      expect(cubit.state.status, RecordsStatus.ready);
      expect(idDe(cubit.state.records, TipoRecord.calorias), b.s3.id);
      expect(
        recordDe(cubit.state.records, TipoRecord.calorias).sesion?.calorias,
        350,
      );
    });
  });

  group('Récords batidos', () {
    test('CA-7 (RF-10): bate tiempo, distancia y pulso; las calorías (400 < '
        '500) y la velocidad máxima (empata) no cuentan', () async {
      await e.registrarBase();
      final anteriores = await e.sesiones();
      final batidos = recordsBatidos(
        anteriores,
        nueva(
          tiempo: const Duration(hours: 1, minutes: 10),
          distancia: 13,
          calorias: 400,
          velocidadMax: 32,
          pulsoMax: 170,
        ),
      );
      expect(batidos, [
        TipoRecord.tiempo,
        TipoRecord.distancia,
        TipoRecord.pulsoMax,
      ]);
    });

    test('CA-8 (RF-10): bate los cinco, en el orden de la tabla', () async {
      await e.registrarBase();
      final anteriores = await e.sesiones();
      final batidos = recordsBatidos(
        anteriores,
        nueva(
          tiempo: const Duration(hours: 1, minutes: 10),
          distancia: 13,
          calorias: 600,
          velocidadMax: 33,
          pulsoMax: 170,
        ),
      );
      expect(batidos, ordenSpec);
    });

    test('CA-9 (RF-11): sin sesiones anteriores no bate ningún récord '
        '(primera de todas)', () {
      final batidos = recordsBatidos(
        const <Session>[],
        nueva(
          tiempo: const Duration(hours: 1),
          distancia: 20,
          velocidadMax: 40,
          pulsoMax: 180,
        ),
      );
      expect(batidos, isEmpty);
    });

    test('CA-9 (RF-11): tras borrar todas las sesiones no bate ningún '
        'récord', () async {
      final b = await e.registrarBase();
      for (final s in [b.s1, b.s2, b.s3]) {
        valorDe(await e.repo.deleteSession(s.id));
      }
      final anteriores = await e.sesiones();
      expect(anteriores, isEmpty);
      final batidos = recordsBatidos(
        anteriores,
        nueva(
          tiempo: const Duration(hours: 1),
          distancia: 20,
          velocidadMax: 40,
          pulsoMax: 180,
        ),
      );
      expect(batidos, isEmpty);
    });

    test('CA-10 (RF-11): con solo S1, solo bate distancia; la primera '
        'velocidad máxima y el primer pulso no cuentan', () async {
      await e.registrarSoloS1();
      final anteriores = await e.sesiones();
      final batidos = recordsBatidos(
        anteriores,
        nueva(
          tiempo: const Duration(minutes: 10),
          distancia: 13,
          velocidadMax: 30,
          pulsoMax: 150,
        ),
      );
      expect(batidos, [TipoRecord.distancia]);
    });

    test('CA-11 (RF-11): igualar el récord en todo no bate ninguno', () async {
      await e.registrarBase();
      final anteriores = await e.sesiones();
      final batidos = recordsBatidos(
        anteriores,
        nueva(
          tiempo: const Duration(hours: 1, minutes: 5, seconds: 20),
          distancia: 12.34,
          calorias: 500,
          velocidadMax: 32,
          pulsoMax: 160,
        ),
      );
      expect(batidos, isEmpty);
    });

    test('CA-11 (RF-11): ser menor en todo no bate ninguno', () async {
      await e.registrarBase();
      final anteriores = await e.sesiones();
      final batidos = recordsBatidos(
        anteriores,
        nueva(
          tiempo: const Duration(minutes: 10),
          distancia: 5,
          calorias: 100,
          velocidadMax: 20,
          pulsoMax: 100,
        ),
      );
      expect(batidos, isEmpty);
    });

    test('CA-28 (RF-10): 0:10:00, 5 km y 501 kcal, sin opcionales, solo bate '
        'calorías', () async {
      await e.registrarBase();
      final anteriores = await e.sesiones();
      final batidos = recordsBatidos(
        anteriores,
        nueva(tiempo: const Duration(minutes: 10), distancia: 5, calorias: 501),
      );
      expect(batidos, [TipoRecord.calorias]);
    });

    test('CA-28 (caso límite): 0:10:00, 5 km y 0 kcal, sin opcionales, no '
        'bate ninguno', () async {
      await e.registrarBase();
      final anteriores = await e.sesiones();
      final batidos = recordsBatidos(
        anteriores,
        nueva(tiempo: const Duration(minutes: 10), distancia: 5, calorias: 0),
      );
      expect(batidos, isEmpty);
    });
  });
}
