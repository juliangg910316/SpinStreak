/// Soporte común de los tests de aceptación de la spec 008 (exportar copia):
/// "hoy" fijo, datos base S1 y S2, reloj mutable, entorno con el repositorio
/// real sobre drift en memoria, un lector CSV estándar escrito a mano y el
/// sufijo de desfase horario esperado en el JSON.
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

/// Instante de registro de S1: viernes 10 de julio de 2026, 8:05.
final DateTime instanteS1 = DateTime(2026, 7, 10, 8, 5);

/// Instante de registro de S2: miércoles 16 de diciembre de 2026, 18:00.
final DateTime instanteS2 = DateTime(2026, 12, 16, 18);

/// Nota de S1 (con `;` y comillas dobles).
const String notaS1 = 'Dijo "uf"; duro';

/// S1: 1:05:20, 12,34 km, 1200 kcal, odómetro 1234,5 km, velocidad máxima
/// 32, pulso 160 y nota «Dijo "uf"; duro».
const SessionData datosS1 = SessionData(
  tiempo: Duration(hours: 1, minutes: 5, seconds: 20),
  distancia: 12.34,
  calorias: 1200,
  odometro: 1234.5,
  velocidadMax: 32,
  pulsoMax: 160,
  nota: notaS1,
);

/// S2: 0:30:00, 10 km, 300 kcal, odómetro 1244,5 km, sin opcionales.
const SessionData datosS2 = SessionData(
  tiempo: Duration(minutes: 30),
  distancia: 10,
  calorias: 300,
  odometro: 1244.5,
);

/// Cabecera del CSV (RF-8).
const String cabeceraCsv =
    'Fecha;Hora;Tiempo;Distancia (km);Calorías (kcal);Odómetro (km);'
    'Velocidad máxima (km/h);Pulso máximo (ppm);Nota';

/// Fila de S1 en el CSV (CA-8).
const String filaS1 =
    '10/07/2026;8:05;1:05:20;12,34;1200;1234,5;32;160;"Dijo ""uf""; duro"';

/// Fila de S2 en el CSV (CA-8).
const String filaS2 = '16/12/2026;18:00;0:30:00;10;300;1244,5;;;';

/// CSV completo esperado con S1 y S2 (BOM y líneas terminadas en `\r\n`,
/// según las interfaces del plan).
const String csvS1S2 = '\uFEFF$cabeceraCsv\r\n$filaS1\r\n$filaS2\r\n';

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

  /// Registra S1 y S2, cada una con el reloj en su instante.
  Future<void> registrarBase() async {
    await registrarEn(instanteS1, datosS1);
    await registrarEn(instanteS2, datosS2);
  }

  Future<List<Session>> sesiones() async => valorDe(await repo.getSessions());

  Future<void> cerrar() => database.close();
}

/// Sufijo de desfase horario ISO 8601 (`+02:00`, `+00:00`, `-05:00`) del
/// `DateTime` local [d], calculado con su `timeZoneOffset` (el plan indica
/// que no se fije como literal: depende de la zona del equipo).
String sufijoDesfase(DateTime d) {
  final offset = d.timeZoneOffset;
  final signo = offset.isNegative ? '-' : '+';
  final minutos = offset.inMinutes.abs();
  final hh = (minutos ~/ 60).toString().padLeft(2, '0');
  final mm = (minutos % 60).toString().padLeft(2, '0');
  return '$signo$hh:$mm';
}

/// Lector CSV estándar (RFC 4180) escrito a mano con separador [separador]:
/// celdas entre comillas dobles con `""` como comilla interna, saltos de
/// línea dentro de las comillas y filas terminadas en `\r\n` o `\n`. Ignora
/// el BOM inicial.
List<List<String>> leerCsv(String texto, {String separador = ';'}) {
  final entrada = texto.startsWith('\uFEFF') ? texto.substring(1) : texto;
  final filas = <List<String>>[];
  var fila = <String>[];
  final celda = StringBuffer();
  var entreComillas = false;
  var i = 0;
  while (i < entrada.length) {
    final c = entrada[i];
    if (entreComillas) {
      if (c == '"') {
        if (i + 1 < entrada.length && entrada[i + 1] == '"') {
          celda.write('"');
          i += 2;
          continue;
        }
        entreComillas = false;
      } else {
        celda.write(c);
      }
      i++;
      continue;
    }
    if (c == '"') {
      entreComillas = true;
    } else if (c == separador) {
      fila.add(celda.toString());
      celda.clear();
    } else if (c == '\r' || c == '\n') {
      if (c == '\r' && i + 1 < entrada.length && entrada[i + 1] == '\n') {
        i++;
      }
      fila.add(celda.toString());
      celda.clear();
      filas.add(fila);
      fila = <String>[];
    } else {
      celda.write(c);
    }
    i++;
  }
  if (celda.isNotEmpty || fila.isNotEmpty) {
    fila.add(celda.toString());
    filas.add(fila);
  }
  return filas;
}
