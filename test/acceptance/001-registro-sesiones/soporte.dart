/// Soporte común de los tests de aceptación de la spec 001 (registro de
/// sesiones): "hoy" fijo, entrada válida, reloj mutable y entorno con el
/// repositorio real sobre drift en memoria.
library;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/data/services/database/app_database.dart';
import 'package:spin_streak/domain/models/entrada_sesion.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/domain/session_validator.dart';
import 'package:spin_streak/utils/result.dart';

/// "Hoy" de la spec: sábado 10 de octubre de 2026, 18:30 (hora local).
final DateTime hoy = DateTime(2026, 10, 10, 18, 30);

/// Entrada válida de la spec: tiempo 0:30:00, distancia "12,5", calorías
/// "300", odómetro "1500" y el resto vacío.
const EntradaSesion entradaValida = EntradaSesion(
  tiempo: Duration(minutes: 30),
  distancia: '12,5',
  calorias: '300',
  odometro: '1500',
);

/// Datos validados que corresponden a [entradaValida].
const SessionData datosValidos = SessionData(
  tiempo: Duration(minutes: 30),
  distancia: 12.5,
  calorias: 300,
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

/// Datos de una entrada que debe ser válida; falla el test si no lo es.
SessionData datosDe(ResultadoValidacion resultado) => switch (resultado) {
  Valida(:final datos) => datos,
  Invalida(:final errores) => fail('Se esperaba válida y hay $errores'),
};

/// Errores de una entrada que debe ser inválida; falla el test si es válida.
Map<CampoSesion, ErrorCampo> erroresDe(ResultadoValidacion resultado) =>
    switch (resultado) {
      Invalida(:final errores) => errores,
      Valida(:final datos) => fail('Se esperaba inválida y es válida: $datos'),
    };

/// Base en memoria y repositorio con reloj mutable.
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

  /// Registra [datos] con el reloj en [instante].
  Future<void> registrarEn(DateTime instante, SessionData datos) async {
    reloj.ahora = instante;
    valorDe(await repo.addSession(datos));
  }

  Future<List<Session>> sesiones() async => valorDe(await repo.getSessions());

  Future<void> cerrar() => database.close();
}
