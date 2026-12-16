/// Tests de aceptación de la spec 008 sobre la pantalla "Exportar copia",
/// la exportación con el menú Compartir y el acceso del inicio (CA-1 a CA-6
/// y CA-13).
library;

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/utils/result.dart';

import 'soporte.dart';
import 'soporte_ui.dart';

void main() {
  late Entorno e;

  /// Test de widget con base en memoria nueva, cerrada al terminar.
  void testUi(
    String nombre,
    Future<void> Function(WidgetTester, Entorno) cuerpo,
  ) {
    testWidgets(nombre, (tester) async {
      e = Entorno.nuevo();
      try {
        await cuerpo(tester, e);
      } finally {
        await tester.runAsync(e.cerrar);
      }
    });
  }

  Future<void> base(WidgetTester tester, Entorno e) async =>
      tester.runAsync(e.registrarBase);

  group('Pantalla', () {
    testUi('CA-1 (RF-1, RF-2): desde el inicio se ven "2 sesiones", las '
        'frases de cada formato y los dos botones activos', (tester, e) async {
      await base(tester, e);
      final m = Montaje(e.repo, CompartirFalso());
      try {
        await m.abrirInicio(tester);
        await tocar(tester, find.text(titulo));

        expect(find.text(titulo), findsOneWidget);
        expect(find.text('2 sesiones'), findsOneWidget);
        expect(find.text(fraseCsv), findsOneWidget);
        expect(find.text(fraseJson), findsOneWidget);
        esperarActivo(tester, botonCsv, activo: true);
        esperarActivo(tester, botonJson, activo: true);
        expect(find.text(msgSinSesiones), findsNothing);
        expect(find.text(msgError), findsNothing);
      } finally {
        await tester.runAsync(m.cerrar);
      }
    });

    testUi('CA-2 (RF-1, caso límite): con solo S2 se ve "1 sesión"', (
      tester,
      e,
    ) async {
      await tester.runAsync(() => e.registrarEn(instanteS2, datosS2));
      await Montaje(e.repo, CompartirFalso()).abrirBackup(tester);

      expect(find.text('1 sesión'), findsOneWidget);
      expect(find.text('1 sesiones'), findsNothing);
    });

    testUi('CA-3 (RF-3): sin sesiones se ve el mensaje y los dos botones '
        'están desactivados', (tester, e) async {
      final compartir = CompartirFalso();
      await Montaje(e.repo, compartir).abrirBackup(tester);

      expect(find.text(msgSinSesiones), findsOneWidget);
      esperarActivo(tester, botonCsv, activo: false);
      esperarActivo(tester, botonJson, activo: false);

      await tester.tap(find.text(botonCsv), warnIfMissed: false);
      await asentar(tester);
      expect(compartir.llamadas, 0, reason: 'No se genera un archivo vacío');
    });
  });

  group('Exportar', () {
    testUi('CA-4 (RF-4): "Exportar CSV" comparte rueda-viva-2026-12-16.csv '
        'con el CSV de S1 y S2, y "Exportar JSON" el .json', (tester, e) async {
      await base(tester, e);
      final compartir = CompartirFalso();
      await Montaje(e.repo, compartir).abrirBackup(tester);

      await tocar(tester, find.text(botonCsv));
      expect(compartir.llamadas, 1);
      expect(compartir.nombre, 'rueda-viva-2026-12-16.csv');
      expect(compartir.mimeType, 'text/csv');
      // Se comparan los bytes: utf8.decode quita el BOM inicial y la spec
      // exige que el archivo empiece por él (UTF-8 con BOM).
      expect(compartir.bytes, utf8.encode(csvS1S2));

      await tocar(tester, find.text(botonJson));
      expect(compartir.llamadas, 2);
      expect(compartir.nombre, 'rueda-viva-2026-12-16.json');
      expect(compartir.mimeType, 'application/json');
      final leido = jsonDecode(compartir.contenido) as Map<String, Object?>;
      expect(leido['app'], 'Rueda Viva');
      expect(leido['formato'], 1);
      expect(leido['exportado'], '2026-12-16T18:30:00${sufijoDesfase(hoy)}');
      final lista = (leido['sesiones']! as List<Object?>)
          .cast<Map<String, Object?>>();
      expect(lista.map((s) => s['dia']), ['2026-07-10', '2026-12-16']);
      expect(lista[0]['nota'], notaS1);
      expect(lista[1]['tiempoSegundos'], 1800);

      expect(find.text(msgError), findsNothing);
    });

    testUi('CA-5 (RF-5): si se cierra el menú Compartir sin destino, la '
        'pantalla sigue igual y sin mensaje de error', (tester, e) async {
      await tester.runAsync(() => e.registrarEn(instanteS1, datosS1));
      final compartir = CompartirFalso(respuesta: const Result.ok(false));
      await Montaje(e.repo, compartir).abrirBackup(tester);

      await tocar(tester, find.text(botonCsv));

      expect(compartir.llamadas, 1, reason: 'Se abrió el menú Compartir');
      expect(find.text(titulo), findsOneWidget);
      expect(find.text('1 sesión'), findsOneWidget);
      esperarActivo(tester, botonCsv, activo: true);
      esperarActivo(tester, botonJson, activo: true);
      expect(find.text(msgError), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testUi('CA-6 (RF-6): si falla la carga de las sesiones al exportar, se '
        've el mensaje de error', (tester, e) async {
      await base(tester, e);
      final compartir = CompartirFalso();
      await Montaje(
        RepositorioQueFallaAlExportar(e.repo),
        compartir,
      ).abrirBackup(tester);
      expect(find.text('2 sesiones'), findsOneWidget);

      await tocar(tester, find.text(botonJson));

      expect(find.text(msgError), findsOneWidget);
      expect(compartir.llamadas, 0, reason: 'No hay nada que compartir');
      expect(find.text('2 sesiones'), findsOneWidget);
      expect(find.text(botonJson), findsOneWidget);
    });

    testUi('CA-6 (RF-6): si falla la apertura del menú Compartir, se ve el '
        'mensaje de error', (tester, e) async {
      await base(tester, e);
      final compartir = CompartirFalso(
        respuesta: Result.error(Exception('fallo simulado')),
      );
      await Montaje(e.repo, compartir).abrirBackup(tester);

      await tocar(tester, find.text(botonJson));

      expect(compartir.llamadas, 1);
      expect(find.text(msgError), findsOneWidget);
      expect(find.text('2 sesiones'), findsOneWidget);
      expect(find.text(botonJson), findsOneWidget);
    });
  });

  group('Inicio', () {
    testUi('CA-13 (navegación): el acceso "Exportar copia" se ve junto a los '
        'demás sin desplazamiento horizontal y abre la pantalla', (
      tester,
      e,
    ) async {
      final m = Montaje(e.repo, CompartirFalso());
      try {
        await m.abrirInicio(tester, movil: true);
        final ancho =
            tester.view.physicalSize.width / tester.view.devicePixelRatio;

        const accesos = [
          'Historial',
          'Calendario',
          'Récords',
          'Evolución',
          titulo,
        ];
        for (final acceso in accesos) {
          expect(find.text(acceso), findsOneWidget, reason: acceso);
        }
        expect(find.byIcon(Icons.download_rounded), findsOneWidget);
        await tester.ensureVisible(find.text(titulo));
        await tester.pump();

        for (final acceso in accesos) {
          final rect = tester.getRect(find.text(acceso));
          expect(rect.left, greaterThanOrEqualTo(0), reason: acceso);
          expect(rect.right, lessThanOrEqualTo(ancho), reason: acceso);
          final scrollsHorizontales = find.ancestor(
            of: find.text(acceso),
            matching: find.byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.right,
            ),
          );
          expect(
            scrollsHorizontales,
            findsNothing,
            reason: '"$acceso" no está en una lista horizontal',
          );
        }

        await tocar(tester, find.text(titulo));
        expect(find.text(titulo), findsOneWidget);
        expect(find.text(msgSinSesiones), findsOneWidget);
        expect(find.text(botonCsv), findsOneWidget);
        expect(find.text(botonJson), findsOneWidget);
      } finally {
        await tester.runAsync(m.cerrar);
      }
    });
  });
}
