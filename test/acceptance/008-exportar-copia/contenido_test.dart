/// Tests de aceptación de la spec 008 sobre el contenido de la copia y el
/// nombre del archivo (CA-4 nombre, CA-7 a CA-12).
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/domain/backup_export.dart';
import 'package:spin_streak/domain/models/formato_copia.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/ui/backup/view_model/backup_cubit.dart';

import 'soporte.dart';
import 'soporte_ui.dart';

/// Sesión cualquiera con la nota [nota].
SessionData conNota(String nota) => SessionData(
  tiempo: const Duration(minutes: 20),
  distancia: 8,
  calorias: 200,
  odometro: 1500,
  nota: nota,
);

void main() {
  late Entorno e;

  setUp(() => e = Entorno.nuevo());
  tearDown(() => e.cerrar());

  group('Nombre del archivo', () {
    test('CA-4 (RF-4): el archivo se llama rueda-viva-2026-12-16.csv o '
        '.json con la fecha local de hoy', () {
      expect(
        nombreArchivoCopia(FormatoCopia.csv, hoy),
        'rueda-viva-2026-12-16.csv',
      );
      expect(
        nombreArchivoCopia(FormatoCopia.json, hoy),
        'rueda-viva-2026-12-16.json',
      );
    });
  });

  group('Exportar no cambia los datos', () {
    test('CA-7 (RF-7): tras exportar en CSV y JSON siguen las mismas dos '
        'sesiones con los mismos datos', () async {
      await e.registrarBase();
      final antes = await e.sesiones();
      expect(antes, hasLength(2));

      final compartir = CompartirFalso();
      final cubit = BackupCubit(
        sessionRepository: e.repo,
        backupRepository: compartir,
        now: () => hoy,
      );
      try {
        await cubit.cargar();
        await cubit.exportar(FormatoCopia.csv);
        await cubit.exportar(FormatoCopia.json);
      } finally {
        await cubit.close();
      }

      expect(compartir.llamadas, 2, reason: 'Se exportó dos veces');
      final despues = await e.sesiones();
      expect(despues, hasLength(2));
      Session porFecha(List<Session> l, DateTime f) =>
          l.singleWhere((s) => s.fecha == f);
      for (final f in [instanteS1, instanteS2]) {
        expect(porFecha(despues, f), porFecha(antes, f));
      }
    });
  });

  group('CSV', () {
    test('CA-8 (RF-8, RF-9): BOM, cabecera y las filas de S1 y S2 en '
        'orden', () async {
      await e.registrarBase();
      final sesiones = await e.sesiones();

      for (final entrada in [sesiones, sesiones.reversed.toList()]) {
        final csv = generarCsv(entrada);
        expect(csv.startsWith('\uFEFF'), isTrue, reason: 'Empieza por BOM');
        final lineas = csv
            .substring(1)
            .split('\r\n')
            .where((l) => l.isNotEmpty)
            .toList();
        expect(lineas, [cabeceraCsv, filaS1, filaS2]);
        expect(csv, csvS1S2);
      }
    });

    test('CA-9 (RF-9, caso límite): una nota con salto de línea se lee '
        'intacta en una sola celda con un lector CSV estándar', () async {
      const nota = 'Línea 1\nLínea 2';
      await e.registrarEn(instanteS2, conNota(nota));

      final filas = leerCsv(generarCsv(await e.sesiones()));

      expect(filas, hasLength(2), reason: 'Cabecera y una fila');
      expect(filas[0], cabeceraCsv.split(';'));
      expect(filas[1], hasLength(9));
      expect(filas[1][8], nota);
    });

    test('CA-10 (caso límite): una nota con emoji, acentos y eñe aparece '
        'tal cual y sin comillas', () async {
      const nota = 'Pedaleo en el salón 🚴 ñandú';
      await e.registrarEn(instanteS2, conNota(nota));

      final csv = generarCsv(await e.sesiones());
      final lineas = csv.split('\r\n').where((l) => l.isNotEmpty).toList();

      expect(lineas, hasLength(2));
      expect(lineas[1], endsWith(';$nota'));
      expect(lineas[1].contains('"'), isFalse, reason: 'Sin comillas');
    });
  });

  group('JSON', () {
    test('CA-11 (RF-10): app, formato, exportado y las sesiones S1 y S2 '
        'con sus claves', () async {
      await e.registrarBase();
      final sesiones = await e.sesiones();

      for (final entrada in [sesiones, sesiones.reversed.toList()]) {
        final leido = jsonDecode(
          generarJson(entrada, exportado: hoy),
        ) as Map<String, Object?>;

        expect(leido['app'], 'Rueda Viva');
        expect(leido['formato'], 1);
        expect(leido['exportado'], '2026-12-16T18:30:00${sufijoDesfase(hoy)}');

        final lista = leido['sesiones']! as List<Object?>;
        expect(lista, hasLength(2));
        final s1 = lista[0]! as Map<String, Object?>;
        final s2 = lista[1]! as Map<String, Object?>;

        expect(s1['fecha'], '2026-07-10T08:05:00${sufijoDesfase(instanteS1)}');
        expect(s1['dia'], '2026-07-10');
        expect(s1['tiempoSegundos'], 3920);
        expect(s1['distanciaKm'], 12.34);
        expect(s1['calorias'], 1200);
        expect(s1['odometroKm'], 1234.5);
        expect(s1['velocidadMaxKmh'], 32);
        expect(s1['pulsoMax'], 160);
        expect(s1['nota'], notaS1);

        expect(s2['fecha'], '2026-12-16T18:00:00${sufijoDesfase(instanteS2)}');
        expect(s2['dia'], '2026-12-16');
        expect(s2['tiempoSegundos'], 1800);
        expect(s2['distanciaKm'], isA<num>());
        expect(s2['distanciaKm'], 10);
        expect(s2['calorias'], 300);
        expect(s2['odometroKm'], 1244.5);
        for (final clave in ['velocidadMaxKmh', 'pulsoMax', 'nota']) {
          expect(s2.containsKey(clave), isTrue, reason: 'S2 tiene "$clave"');
          expect(s2[clave], isNull, reason: 'S2 "$clave" es null');
        }
      }
    });
  });

  group('Orden', () {
    test('CA-12 (caso límite): dos sesiones el mismo día salen las dos, '
        'primero la de las 10:00, en CSV y en JSON', () async {
      await e.registrarEn(DateTime(2026, 12, 16, 10), conNota('mañana'));
      await e.registrarEn(DateTime(2026, 12, 16, 18), conNota('tarde'));
      final sesiones = await e.sesiones();

      for (final entrada in [sesiones, sesiones.reversed.toList()]) {
        final filas = leerCsv(generarCsv(entrada));
        expect(filas, hasLength(3), reason: 'Cabecera y dos filas');
        expect(filas[1].sublist(0, 2), ['16/12/2026', '10:00']);
        expect(filas[1][8], 'mañana');
        expect(filas[2].sublist(0, 2), ['16/12/2026', '18:00']);
        expect(filas[2][8], 'tarde');

        final leido = jsonDecode(
          generarJson(entrada, exportado: hoy),
        ) as Map<String, Object?>;
        final lista = (leido['sesiones']! as List<Object?>)
            .cast<Map<String, Object?>>();
        expect(lista, hasLength(2));
        expect(lista[0]['nota'], 'mañana');
        expect(lista[0]['fecha'], startsWith('2026-12-16T10:00:00'));
        expect(lista[1]['nota'], 'tarde');
        expect(lista[1]['fecha'], startsWith('2026-12-16T18:00:00'));
      }
    });
  });
}
