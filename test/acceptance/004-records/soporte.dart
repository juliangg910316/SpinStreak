/// Soporte común de los tests de aceptación de la spec 004 (récords): "hoy"
/// fijo, datos base S1, S2 y S3, reloj mutable y entorno con el repositorio
/// real sobre drift en memoria.
library;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/data/services/database/app_database.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/utils/result.dart';

/// "Hoy" de la spec: sábado 10 de octubre de 2026, 18:30 (hora local).
final DateTime hoy = DateTime(2026, 10, 10, 18, 30);

/// Instante de registro de S1: jueves 8 de octubre de 2026, 10:00.
final DateTime instanteS1 = DateTime(2026, 10, 8, 10);

/// Instante de registro de S2: viernes 9 de octubre de 2026, 10:00.
final DateTime instanteS2 = DateTime(2026, 10, 9, 10);

/// Instante de registro de S3: sábado 10 de octubre de 2026, 18:30.
final DateTime instanteS3 = hoy;

/// S1: 1:05:20, 12,34 km, 500 kcal, sin velocidad máxima ni pulso.
const SessionData datosS1 = SessionData(
  tiempo: Duration(hours: 1, minutes: 5, seconds: 20),
  distancia: 12.34,
  calorias: 500,
  odometro: 1000,
);

/// S2: 0:30:00, 10 km, 300 kcal, velocidad máxima 32, pulso 160.
const SessionData datosS2 = SessionData(
  tiempo: Duration(minutes: 30),
  distancia: 10,
  calorias: 300,
  odometro: 1010,
  velocidadMax: 32,
  pulsoMax: 160,
);

/// S3: 0:20:00, 8 km, 200 kcal, velocidad máxima 32, pulso 140.
const SessionData datosS3 = SessionData(
  tiempo: Duration(minutes: 20),
  distancia: 8,
  calorias: 200,
  odometro: 1018,
  velocidadMax: 32,
  pulsoMax: 140,
);

/// Reloj mutable que se inyecta como `now`.
class Reloj {
  Reloj(this.ahora);

  DateTime ahora;

  DateTime call() => ahora;
}

/// Valor de un `Result` correcto; falla el test si es un error.
T valorDe<T>(Result<T> resultado) => switch (resultado) {
  Ok<T>(:final value) => value,
  _ => fail('El repositorio devolvió un error: $resultado'),
};

/// Sesiones base registradas (con su id real).
class Base {
  Base(this.s1, this.s2, this.s3);

  final Session s1;
  final Session s2;
  final Session s3;
}

/// Base en memoria y repositorio real con reloj mutable.
class Entorno {
  Entorno._(this.database, this.reloj, this.repo);

  factory Entorno.nuevo() {
    // Cada test usa su propia base en memoria: el aviso no aplica.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final database = AppDatabase(NativeDatabase.memory());
    final reloj = Reloj(hoy);
    final repo = SessionRepository(database: database, now: reloj.call);
    return Entorno._(database, reloj, repo);
  }

  final AppDatabase database;
  final Reloj reloj;
  final SessionRepository repo;

  /// Registra [datos] con el reloj en [instante] y lo deja de nuevo en "hoy".
  Future<void> registrarEn(DateTime instante, SessionData datos) async {
    reloj.ahora = instante;
    valorDe(await repo.addSession(datos));
    reloj.ahora = hoy;
  }

  /// Registra solo S1.
  Future<Session> registrarSoloS1() async {
    await registrarEn(instanteS1, datosS1);
    return (await sesiones()).single;
  }

  /// Registra S1, S2 y S3, cada una con el reloj en su día.
  Future<Base> registrarBase() async {
    await registrarEn(instanteS1, datosS1);
    await registrarEn(instanteS2, datosS2);
    await registrarEn(instanteS3, datosS3);
    final todas = await sesiones();
    Session porFecha(DateTime f) => todas.singleWhere((s) => s.fecha == f);
    return Base(
      porFecha(instanteS1),
      porFecha(instanteS2),
      porFecha(instanteS3),
    );
  }

  Future<List<Session>> sesiones() async => valorDe(await repo.getSessions());

  Future<void> cerrar() => database.close();
}
