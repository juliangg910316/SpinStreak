/// Tests de aceptación de la spec 009 sobre la pantalla "Evolución" y su
/// acceso desde el inicio (CA-7 a CA-14).
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/domain/models/totales_periodo.dart';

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

  group('Pantalla "Evolución"', () {
    testUi('CA-7 (RF-1, RF-4, RF-5): "Semanas" seleccionado y las tres '
        'semanas con sus totales, en orden', (tester, e) async {
      await base(tester, e);
      await Montaje(e.repo, hoy).abrirEvolucion(tester);

      expect(find.text('Evolución'), findsOneWidget);
      final selector = tester.widget<SegmentedButton<TipoPeriodo>>(
        find.byType(SegmentedButton<TipoPeriodo>),
      );
      expect(selector.selected, {TipoPeriodo.semana});
      expect(find.text('Semanas'), findsOneWidget);
      expect(find.text('Meses'), findsOneWidget);

      esperarOrden(tester, [
        'Esta semana',
        'Semana pasada',
        '30 nov – 6 dic 2026',
      ]);
      esperarPeriodo('Esta semana', [
        '15,25 km',
        '0:45:00',
        '450 kcal',
        '1 sesión',
        '1 día',
      ]);
      esperarPeriodo('Semana pasada', [
        '0,00 km',
        '0:00:00',
        '0 kcal',
        '0 sesiones',
        '0 días',
      ]);
      esperarPeriodo('30 nov – 6 dic 2026', [
        '35,50 km',
        '1:45:00',
        '1.050 kcal',
        '3 sesiones',
        '2 días',
      ]);
      expect(find.text(msgSinEvolucion), findsNothing);
      expect(find.text(msgErrorCarga), findsNothing);
    });

    testUi('CA-8 (RF-2, RF-4): al tocar "Meses" se ven "Este mes" y '
        '"Noviembre 2026"', (tester, e) async {
      await base(tester, e);
      await Montaje(e.repo, hoy).abrirEvolucion(tester);

      await tester.tap(find.text('Meses'));
      await asentar(tester);

      final selector = tester.widget<SegmentedButton<TipoPeriodo>>(
        find.byType(SegmentedButton<TipoPeriodo>),
      );
      expect(selector.selected, {TipoPeriodo.mes});
      esperarOrden(tester, ['Este mes', 'Noviembre 2026']);
      esperarPeriodo('Este mes', [
        '40,75 km',
        '2:00:00',
        '1.200 kcal',
        '3 sesiones',
        '2 días',
      ]);
      esperarPeriodo('Noviembre 2026', ['10,00 km']);
      expect(find.text('Esta semana'), findsNothing);
    });

    testUi('CA-9 (RF-4): con "hoy" el 23 dic 2026, las semanas se titulan '
        '"Esta semana", "Semana pasada", "7–13 dic 2026" y "30 nov – 6 dic '
        '2026"', (tester, e) async {
      await base(tester, e);
      await Montaje(
        e.repo,
        DateTime(2026, 12, 23, 18, 30),
      ).abrirEvolucion(tester);

      esperarOrden(tester, [
        'Esta semana',
        'Semana pasada',
        '7–13 dic 2026',
        '30 nov – 6 dic 2026',
      ]);
      esperarPeriodo('Semana pasada', ['15,25 km', '1 sesión']);
    });

    testUi('CA-11 (RF-9): sin sesiones se ve el mensaje y no hay lista', (
      tester,
      e,
    ) async {
      await Montaje(e.repo, hoy).abrirEvolucion(tester);

      expect(find.text(msgSinEvolucion), findsOneWidget);
      expect(find.text('Esta semana'), findsNothing);
      expect(find.text('Semana pasada'), findsNothing);
      expect(find.textContaining(' km'), findsNothing);
      expect(find.textContaining('sesiones'), findsNothing);
      expect(find.text(msgErrorCarga), findsNothing);
    });

    testWidgets('CA-12 (RF-10): si falla la carga se ve "No se pudo cargar '
        'la evolución."', (tester) async {
      await Montaje(RepositorioQueNoCarga(), hoy).abrirEvolucion(tester);

      expect(find.text(msgErrorCarga), findsOneWidget);
      expect(find.text('Esta semana'), findsNothing);
      expect(find.textContaining(' km'), findsNothing);
      expect(find.text(msgSinEvolucion), findsNothing);
    });

    testUi('CA-13 (RNF formatos, caso límite): "Este mes" muestra '
        '"105:00:00" y "1.234,50 km"', (tester, e) async {
      await tester.runAsync(e.registrarDiciembreGrande);
      await Montaje(e.repo, hoy).abrirEvolucion(tester);

      await tester.tap(find.text('Meses'));
      await asentar(tester);
      esperarPeriodo('Este mes', ['105:00:00', '1.234,50 km', '21 sesiones']);
    });
  });

  group('Inicio y recálculo', () {
    testUi('CA-10 (RF-8): tras registrar otra sesión hoy de 5 km y volver, '
        '"Esta semana" muestra "20,25 km", "2 sesiones" y "1 día"', (
      tester,
      e,
    ) async {
      await tester.runAsync(() => e.registrarEn(instanteS4, datosS4));
      final m = Montaje(e.repo, hoy);
      try {
        await m.abrirInicio(tester);

        await tocar(tester, find.text('Evolución'));
        esperarPeriodo('Esta semana', ['15,25 km', '1 sesión', '1 día']);

        await tester.binding.handlePopRoute();
        await asentar(tester);
        expect(find.text('Esta semana'), findsNothing);

        await tocar(tester, find.text('Registrar sesión'));
        expect(find.byType(TextField), findsWidgets);
        await rellenarYGuardar(
          tester,
          m,
          tiempo: const Duration(minutes: 10),
          distancia: '5',
        );
        expect(find.byType(TextField), findsNothing);

        await tocar(tester, find.text('Evolución'));
        esperarPeriodo('Esta semana', ['20,25 km', '2 sesiones', '1 día']);
      } finally {
        await tester.runAsync(m.cerrar);
      }
    });

    testUi('CA-14 (navegación): el acceso "Evolución" se ve junto a los '
        'demás sin desplazamiento horizontal y abre la pantalla', (
      tester,
      e,
    ) async {
      final m = Montaje(e.repo, hoy);
      try {
        await m.abrirInicio(tester, movil: true);
        final ancho =
            tester.view.physicalSize.width / tester.view.devicePixelRatio;

        for (final acceso in ['Historial', 'Calendario', 'Récords']) {
          expect(find.text(acceso), findsOneWidget, reason: acceso);
        }
        final evolucion = find.text('Evolución');
        expect(evolucion, findsOneWidget);
        expect(find.byIcon(Icons.insights_rounded), findsOneWidget);
        await tester.ensureVisible(evolucion);
        await tester.pump();

        for (final acceso in [
          'Historial',
          'Calendario',
          'Récords',
          'Evolución',
        ]) {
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

        await tocar(tester, evolucion);
        expect(find.byType(SegmentedButton<TipoPeriodo>), findsOneWidget);
        expect(find.text('Evolución'), findsOneWidget);
        expect(find.text(msgSinEvolucion), findsOneWidget);
      } finally {
        await tester.runAsync(m.cerrar);
      }
    });
  });
}
