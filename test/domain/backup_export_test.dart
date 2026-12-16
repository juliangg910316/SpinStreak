import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/domain/backup_export.dart';
import 'package:spin_streak/domain/models/formato_copia.dart';
import 'package:spin_streak/domain/models/session.dart';

Session _sesion({
  int id = 1,
  DateTime? fecha,
  Duration tiempo = const Duration(minutes: 30),
  double distancia = 10,
  int calorias = 300,
  double odometro = 100,
  int? velocidadMax,
  int? pulsoMax,
  String? nota,
}) {
  final f = fecha ?? DateTime(2026, 7, 10, 8, 5);
  return Session(
    id: id,
    fecha: f,
    dia: DateTime(f.year, f.month, f.day),
    tiempo: tiempo,
    distancia: distancia,
    calorias: calorias,
    odometro: odometro,
    velocidadMax: velocidadMax,
    pulsoMax: pulsoMax,
    nota: nota,
  );
}

const _cabecera =
    'Fecha;Hora;Tiempo;Distancia (km);Calorías (kcal);Odómetro (km);'
    'Velocidad máxima (km/h);Pulso máximo (ppm);Nota';

List<String> _lineas(String csv) => csv.substring(1).split('\r\n');

void main() {
  group('nombreArchivoCopia', () {
    test('usa la fecha local y la extensión del formato', () {
      final hoy = DateTime(2026, 12, 16, 18, 30);
      expect(
        nombreArchivoCopia(FormatoCopia.csv, hoy),
        'rueda-viva-2026-12-16.csv',
      );
      expect(
        nombreArchivoCopia(FormatoCopia.json, DateTime(2026, 1, 5)),
        'rueda-viva-2026-01-05.json',
      );
    });
  });

  group('generarCsv', () {
    test('sin sesiones: BOM, cabecera y \\r\\n', () {
      final csv = generarCsv([]);
      expect(csv.startsWith('\uFEFF'), isTrue);
      expect(csv, '\uFEFF$_cabecera\r\n');
    });

    test('fila completa y fila con opcionales vacíos', () {
      final csv = generarCsv([
        _sesion(
          tiempo: const Duration(hours: 1, minutes: 5, seconds: 20),
          distancia: 12.34,
          calorias: 1200,
          odometro: 1234.5,
          velocidadMax: 32,
          pulsoMax: 160,
          nota: 'Dijo "uf"; duro',
        ),
        _sesion(id: 2, fecha: DateTime(2026, 12, 16, 18), odometro: 1244.5),
      ]);
      expect(_lineas(csv), [
        _cabecera,
        '10/07/2026;8:05;1:05:20;12,34;1200;1234,5;32;160;"Dijo ""uf""; duro"',
        '16/12/2026;18:00;0:30:00;10;300;1244,5;;;',
        '',
      ]);
    });

    test('decimales: 10, 10,5, 12,34 y 1234,5 sin miles', () {
      String celda(double d) =>
          generarCsv([_sesion(distancia: d)]).split('\r\n')[1].split(';')[3];
      expect(celda(10), '10');
      expect(celda(10.5), '10,5');
      expect(celda(12.34), '12,34');
      expect(celda(1234.5), '1234,5');
    });

    test('nota con salto de línea va entre comillas', () {
      final csv = generarCsv([_sesion(nota: 'Línea 1\nLínea 2')]);
      expect(csv.endsWith(';"Línea 1\nLínea 2"\r\n'), isTrue);
    });

    test('emojis y acentos sin comillas', () {
      final csv = generarCsv([_sesion(nota: 'Pedaleo en el salón 🚴 ñandú')]);
      expect(csv.endsWith(';Pedaleo en el salón 🚴 ñandú\r\n'), isTrue);
    });

    test('ordena por fecha y, si coincide, por id', () {
      final csv = generarCsv([
        _sesion(id: 3, fecha: DateTime(2026, 7, 11, 9)),
        _sesion(id: 2, fecha: DateTime(2026, 7, 10, 18)),
        _sesion(id: 1, fecha: DateTime(2026, 7, 10, 10)),
        _sesion(id: 5, fecha: DateTime(2026, 7, 12, 7), nota: 'b'),
        _sesion(id: 4, fecha: DateTime(2026, 7, 12, 7), nota: 'a'),
      ]);
      final filas = _lineas(csv).skip(1).where((l) => l.isNotEmpty).toList();
      expect(filas.map((f) => f.split(';')[1]), [
        '10:00',
        '18:00',
        '9:00',
        '7:00',
        '7:00',
      ]);
      expect(filas[3].endsWith(';a'), isTrue);
      expect(filas[4].endsWith(';b'), isTrue);
    });
  });

  group('generarJson', () {
    Map<String, Object?> leer(List<Session> sesiones, DateTime exportado) {
      return jsonDecode(generarJson(sesiones, exportado: exportado))
          as Map<String, Object?>;
    }

    String desfase(DateTime d) {
      final o = d.timeZoneOffset;
      final signo = o.isNegative ? '-' : '+';
      final m = o.inMinutes.abs();
      final hh = (m ~/ 60).toString().padLeft(2, '0');
      final mm = (m % 60).toString().padLeft(2, '0');
      return '$signo$hh:$mm';
    }

    test('distancia y odómetro sin decimales se escriben sin ".0"', () {
      final texto = generarJson([
        _sesion(distancia: 10, odometro: 100),
        _sesion(id: 2, distancia: 10.5, odometro: 100.25),
      ], exportado: DateTime(2026, 12, 16));
      expect(texto, contains('"distanciaKm": 10,'));
      expect(texto, contains('"odometroKm": 100,'));
      expect(texto, contains('"distanciaKm": 10.5,'));
      expect(texto, contains('"odometroKm": 100.25,'));
    });

    test('cabecera, claves y tipos', () {
      final hoy = DateTime(2026, 12, 16, 18, 30);
      final json = leer([
        _sesion(
          tiempo: const Duration(hours: 1, minutes: 5, seconds: 20),
          distancia: 12.34,
          calorias: 1200,
          odometro: 1234.5,
          velocidadMax: 32,
          pulsoMax: 160,
          nota: 'Dijo "uf"; duro',
        ),
      ], hoy);
      expect(json['app'], 'Rueda Viva');
      expect(json['formato'], 1);
      expect(json['exportado'], '2026-12-16T18:30:00${desfase(hoy)}');
      final s =
          (json['sesiones']! as List<Object?>).single as Map<String, Object?>;
      expect(
        s['fecha'],
        '2026-07-10T08:05:00${desfase(DateTime(2026, 7, 10, 8, 5))}',
      );
      expect(s['dia'], '2026-07-10');
      expect(s['tiempoSegundos'], 3920);
      expect(s['distanciaKm'], 12.34);
      expect(s['calorias'], 1200);
      expect(s['odometroKm'], 1234.5);
      expect(s['velocidadMaxKmh'], 32);
      expect(s['pulsoMax'], 160);
      expect(s['nota'], 'Dijo "uf"; duro');
    });

    test('opcionales a null y distancia entera', () {
      final json = leer([_sesion()], DateTime(2026, 12, 16, 18, 30));
      final s =
          (json['sesiones']! as List<Object?>).single as Map<String, Object?>;
      expect(s.containsKey('velocidadMaxKmh'), isTrue);
      expect(s['velocidadMaxKmh'], isNull);
      expect(s['pulsoMax'], isNull);
      expect(s['nota'], isNull);
      expect(s['distanciaKm'], 10);
    });

    test('desfase +00:00 con fechas UTC', () {
      final utc = DateTime.utc(2026, 12, 16, 18, 30);
      final json = leer([_sesion(fecha: utc)], utc);
      expect(json['exportado'], '2026-12-16T18:30:00+00:00');
      final s =
          (json['sesiones']! as List<Object?>).single as Map<String, Object?>;
      expect(s['fecha'], '2026-12-16T18:30:00+00:00');
    });

    test('ordena por fecha y, si coincide, por id', () {
      final json = leer([
        _sesion(id: 3, fecha: DateTime(2026, 7, 11, 9)),
        _sesion(id: 2, fecha: DateTime(2026, 7, 10, 18)),
        _sesion(id: 1, fecha: DateTime(2026, 7, 10, 10)),
      ], DateTime(2026, 12, 16));
      final lista = (json['sesiones']! as List<Object?>)
          .cast<Map<String, Object?>>();
      expect(lista.map((s) => (s['fecha']! as String).substring(0, 16)), [
        '2026-07-10T10:00',
        '2026-07-10T18:00',
        '2026-07-11T09:00',
      ]);
    });

    test('lista vacía', () {
      final json = leer([], DateTime(2026, 12, 16));
      expect(json['sesiones'], isEmpty);
    });
  });
}
