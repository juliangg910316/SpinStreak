/// Soporte común de los tests de aceptación de la spec 009 (evolución):
/// "hoy" fijo, datos base S1 a S4, reloj mutable y entorno con el
/// repositorio real sobre drift en memoria.
library;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/data/services/database/app_database.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/utils/result.dart';

/// "Hoy" de la spec: miércoles 16 de diciembre de 2026, 18:30 (hora local).
final DateTime hoy = DateTime(2026, 12, 16, 18, 30);

/// S1: lunes 30 de noviembre de 2026, 10:00.
final DateTime instanteS1 = DateTime(2026, 11, 30, 10);

/// S2: miércoles 2 de diciembre de 2026, 10:00.
final DateTime instanteS2 = DateTime(2026, 12, 2, 10);

/// S3: miércoles 2 de diciembre de 2026, 19:00.
final DateTime instanteS3 = DateTime(2026, 12, 2, 19);

/// S4: miércoles 16 de diciembre de 2026, 18:00.
final DateTime instanteS4 = DateTime(2026, 12, 16, 18);

/// S1: 0:30:00, 10 km, 300 kcal.
const SessionData datosS1 = SessionData(
  tiempo: Duration(minutes: 30),
  distancia: 10,
  calorias: 300,
  odometro: 1000,
);

/// S2: 1:00:00, 20,5 km, 600 kcal.
const SessionData datosS2 = SessionData(
  tiempo: Duration(hours: 1),
  distancia: 20.5,
  calorias: 600,
  odometro: 1020.5,
);

/// S3: 0:15:00, 5 km, 150 kcal.
const SessionData datosS3 = SessionData(
  tiempo: Duration(minutes: 15),
  distancia: 5,
  calorias: 150,
  odometro: 1025.5,
);

/// S4: 0:45:00, 15,25 km, 450 kcal.
const SessionData datosS4 = SessionData(
  tiempo: Duration(minutes: 45),
  distancia: 15.25,
  calorias: 450,
  odometro: 1040.75,
);

/// Sesión cualquiera (los casos que no fijan sus valores).
const SessionData datosCualquiera = SessionData(
  tiempo: Duration(minutes: 20),
  distancia: 8,
  calorias: 200,
  odometro: 1500,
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

  /// Registra S1, S2, S3 y S4, cada una con el reloj en su instante.
  Future<void> registrarBase() async {
    await registrarEn(instanteS1, datosS1);
    await registrarEn(instanteS2, datosS2);
    await registrarEn(instanteS3, datosS3);
    await registrarEn(instanteS4, datosS4);
  }

  /// Sesiones de diciembre de 2026 (del 1 al 16) que suman 105 horas y
  /// 1.234,5 km: 21 sesiones de 5 h (el máximo válido), 20 de 58,75 km y
  /// una de 59,5 km.
  Future<void> registrarDiciembreGrande() async {
    var n = 0;
    Future<void> una(DateTime instante) async {
      final km = n == 0 ? 59.5 : 58.75;
      n++;
      await registrarEn(
        instante,
        SessionData(
          tiempo: const Duration(hours: 5),
          distancia: km,
          calorias: 100,
          odometro: 2000.0 + n * 60,
        ),
      );
    }

    for (var d = 1; d <= 16; d++) {
      await una(DateTime(2026, 12, d, 8));
    }
    for (var d = 1; d <= 5; d++) {
      await una(DateTime(2026, 12, d, 20));
    }
  }

  Future<List<Session>> sesiones() async => valorDe(await repo.getSessions());

  Future<void> cerrar() => database.close();
}
