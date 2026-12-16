/// Tests de aceptación de la spec 001 marcados "(UI)": formulario, selector
/// de tiempo, ayuda ⓘ, historial, edición, borrado, descarte, navegación
/// desde el inicio y error de guardado (CA-4, CA-13, CA-17, CA-21, CA-23,
/// CA-24 y CA-26 a CA-30).
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/ui/session_form/widgets/tiempo_picker.dart';

import 'soporte.dart';
import 'soporte_ui.dart';

/// Glosario de `docs/ESPECIFICACION.md` (sección 5): nombre, qué significa
/// y para qué sirve.
const Map<String, (String, String)> glosario = {
  'Tiempo': (
    'Duración total de la sesión, desde que empiezas a pedalear hasta que '
        'paras.',
    'Medir el volumen de entrenamiento; es la base de la constancia.',
  ),
  'Velocidad máxima': (
    'La velocidad más alta que alcanzaste durante la sesión, en km/h. En una '
        'bici estática se calcula a partir de las pedaladas por minuto '
        '(cadencia), no de un desplazamiento real.',
    'Indica tus picos de esfuerzo o sprints.',
  ),
  'Distancia': (
    'Kilómetros "virtuales" recorridos en la sesión, calculados por la bici '
        'a partir de las vueltas de los pedales.',
    'Comparar sesiones y acumular km para retos y metas.',
  ),
  'Calorías': (
    'Energía gastada aproximada, en kcal. Es una estimación de la bici '
        '(suele basarse en tiempo, velocidad y resistencia, no en tu peso '
        'real).',
    'Ver tendencias, no como cifra exacta.',
  ),
  'Odómetro': (
    'Total de kilómetros acumulados por la bici desde que se usa (no se '
        'reinicia entre sesiones).',
    'Llevar el total histórico y comprobar que la distancia registrada '
        'cuadra.',
  ),
  'Pulso máximo': (
    'Las pulsaciones por minuto (ppm) más altas registradas durante la '
        'sesión, medidas con los sensores del manillar o una banda.',
    'Medir la intensidad. Referencia orientativa de pulso máximo teórico: '
        '220 − edad.',
  ),
};

const String msgVacio =
    'Aún no hay sesiones. Registra la primera con «Registrar sesión» en el '
    'inicio.';

void main() {
  late Entorno e;
  late Montaje m;

  /// Test de widget con base en memoria nueva, cerrada al terminar.
  void testUi(String nombre, Future<void> Function(WidgetTester) cuerpo) {
    testWidgets(nombre, (tester) async {
      e = Entorno.nuevo();
      m = Montaje(e.repo);
      try {
        await cuerpo(tester);
      } finally {
        await tester.runAsync(m.cerrar);
        await tester.runAsync(e.cerrar);
      }
    });
  }

  Future<void> registrar(
    WidgetTester tester,
    DateTime instante, [
    SessionData datos = datosValidos,
  ]) async {
    await tester.runAsync(() async {
      await e.registrarEn(instante, datos);
      e.reloj.ahora = hoy;
    });
  }

  Future<List<Session>> sesiones(WidgetTester tester) async =>
      (await tester.runAsync(e.sesiones))!;

  /// Pulsa atrás (botón del sistema).
  Future<void> atras(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await asentar(tester);
  }

  group('Formulario', () {
    testUi(
      'CA-4 (RF-2): la fecha se ve solo como lectura en la edición y no en '
      'una sesión nueva',
      (tester) async {
        await registrar(tester, hoy);
        final s = (await sesiones(tester)).single;
        await m.abrirFormulario(tester, original: s);

        expect(find.text('Editar sesión'), findsOneWidget);
        const fecha = 'Registrada el sábado, 10 de octubre de 2026 a las 18:30';
        final textoFecha = conTexto(fecha);
        expect(textoFecha, findsOneWidget);
        expect(
          find.ancestor(of: textoFecha, matching: find.byType(EditableText)),
          findsNothing,
          reason: 'La fecha no puede ser un campo editable',
        );
        await tocar(tester, textoFecha);
        expect(find.byType(DatePickerDialog), findsNothing);
        expect(find.byType(Dialog), findsNothing);
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.text('Editar sesión'), findsOneWidget);
      },
    );

    testUi('CA-4 (RF-2): el formulario de una sesión nueva no muestra fecha', (
      tester,
    ) async {
      await m.abrirFormulario(tester);
      expect(find.text('Registrar sesión'), findsOneWidget);
      expect(conTexto('Registrada el'), findsNothing);
      expect(conTexto('2026'), findsNothing);
    });

    testUi(
      'CA-13 (RF-5): con 1 h 23 min 45 s en el selector, al aceptar el campo '
      'muestra 1:23:45',
      (tester) async {
        await m.abrirFormulario(tester);
        final cubit = m.formCubit!;

        expect(find.text('Toca para elegir'), findsOneWidget);
        await tocar(tester, find.text('Toca para elegir'));
        expect(find.byType(TiempoPicker), findsOneWidget);
        await elegirEnColumna(tester, 0, 1);
        await elegirEnColumna(tester, 1, 23);
        await elegirEnColumna(tester, 2, 45);
        await tocar(tester, find.text('Aceptar'));
        expect(find.byType(TiempoPicker), findsNothing);
        expect(
          cubit.state.entrada.tiempo,
          const Duration(hours: 1, minutes: 23, seconds: 45),
        );
        expect(find.text('1:23:45'), findsOneWidget);
      },
    );

    testUi(
      'CA-13 (RF-5): al elegir 5 horas, minutos y segundos quedan en 0 y no se '
      'pueden cambiar; al aceptar el campo muestra 5:00:00',
      (tester) async {
        await m.abrirFormulario(tester);
        final cubit = m.formCubit!;
        await tocar(tester, find.text('Toca para elegir'));
        expect(find.byType(TiempoPicker), findsOneWidget);
        // Primero minutos y segundos distintos de 0; después 5 horas.
        await elegirEnColumna(tester, 1, 23);
        await elegirEnColumna(tester, 2, 45);
        await elegirEnColumna(tester, 0, 5);

        for (final columna in [1, 2]) {
          final items = elementosDeColumna(tester, columna);
          expect(items, ['00'], reason: 'Columna $columna con 5 horas');
        }
        // Intentar cambiar minutos y segundos no tiene efecto.
        await elegirEnColumna(tester, 1, 10);
        await elegirEnColumna(tester, 2, 10);
        expect(elementosDeColumna(tester, 1), ['00']);
        expect(elementosDeColumna(tester, 2), ['00']);

        await tocar(tester, find.text('Aceptar'));
        expect(find.byType(TiempoPicker), findsNothing);
        expect(cubit.state.entrada.tiempo, const Duration(hours: 5));
        expect(find.text('5:00:00'), findsOneWidget);
      },
    );

    testUi('CA-17 (RF-8): la ayuda ⓘ muestra el texto del glosario; la nota no '
        'tiene ayuda', (tester) async {
      await m.abrirFormulario(tester);

      for (final MapEntry(key: nombre, value: (significa, sirve))
          in glosario.entries) {
        final boton = find.byTooltip('Qué es: $nombre');
        expect(boton, findsOneWidget, reason: 'Ayuda de $nombre');
        await tocar(tester, boton);
        expect(conTexto(significa), findsOneWidget, reason: nombre);
        expect(conTexto(sirve), findsOneWidget, reason: nombre);
        await tocar(tester, find.text('Entendido'));
        expect(conTexto(significa), findsNothing, reason: nombre);
      }
      expect(find.byTooltip('Qué es: Nota'), findsNothing);
      expect(find.byTooltip('Qué es: Nota (opcional)'), findsNothing);
    });
  });

  group('Historial', () {
    const otra = SessionData(
      tiempo: Duration(minutes: 35, seconds: 20),
      distancia: 12.9,
      calorias: 310,
      odometro: 1512.9,
    );
    const delDia9 = SessionData(
      tiempo: Duration(minutes: 20, seconds: 5),
      distancia: 8.4,
      calorias: 150,
      odometro: 1487.5,
    );

    testUi('CA-21 (RF-10): cabeceras con fecha, totales y nº de sesiones', (
      tester,
    ) async {
      await registrar(tester, DateTime(2026, 10, 9, 10), delDia9);
      await registrar(tester, DateTime(2026, 10, 10, 8));
      await registrar(tester, DateTime(2026, 10, 10, 18, 30), otra);
      await m.abrirHistorial(tester);

      expect(find.text('Historial'), findsOneWidget);
      expect(conTexto('sábado, 10 de octubre de 2026'), findsOneWidget);
      expect(conTexto('2 sesiones'), findsOneWidget);
      expect(conTexto('25,4 km'), findsOneWidget);
      expect(conTexto('1:05:20'), findsOneWidget);
      expect(conTexto('610 kcal'), findsOneWidget);

      expect(conTexto('viernes, 9 de octubre de 2026'), findsOneWidget);
      // Cabecera y fila del día 9 muestran los mismos valores.
      expect(conTexto('8,4 km'), findsAtLeastNWidgets(2));
      expect(conTexto('0:20:05'), findsAtLeastNWidgets(2));
      expect(conTexto('150 kcal'), findsAtLeastNWidgets(2));
      expect(conTexto('1 sesión'), findsNothing);
      expect(conTexto('sesiones'), findsOneWidget);
    });

    testUi('CA-23 (RF-11): la fila muestra hora, tiempo, km, km/h y kcal', (
      tester,
    ) async {
      await registrar(tester, hoy);
      await m.abrirHistorial(tester);

      expect(conTexto('18:30'), findsOneWidget);
      expect(conTexto('0:30:00'), findsWidgets);
      expect(conTexto('12,5 km'), findsWidgets);
      expect(conTexto('25,0 km/h'), findsOneWidget);
      expect(conTexto('300 kcal'), findsWidgets);
    });

    testUi('CA-24 (RF-12): sin sesiones se invita a registrar la primera', (
      tester,
    ) async {
      await m.abrirHistorial(tester);
      expect(find.text(msgVacio), findsOneWidget);
    });

    testUi('CA-24 (RF-12): al borrar la última sesión vuelve el mensaje', (
      tester,
    ) async {
      await registrar(tester, hoy);
      await m.abrirHistorial(tester);
      expect(find.text(msgVacio), findsNothing);

      await tocar(tester, find.text('18:30'));
      await tocar(tester, find.byTooltip('Borrar'));
      await tocar(tester, find.text('Borrar').last);

      expect(find.text('Historial'), findsOneWidget);
      expect(find.text(msgVacio), findsOneWidget);
      expect(await sesiones(tester), isEmpty);
    });
  });

  group('Edición y borrado', () {
    final ayer = DateTime(2026, 10, 9, 10);

    testUi(
      'CA-26 (RF-13, RF-14): editar una sesión de un día anterior desde el '
      'historial',
      (tester) async {
        await registrar(tester, ayer);
        await m.abrirHistorial(tester);

        await tocar(tester, find.text('10:00'));
        expect(find.text('Editar sesión'), findsOneWidget);
        expect(textoDe(tester, 'Distancia'), '12,5');
        expect(textoDe(tester, 'Calorías'), '300');
        expect(find.text('0:30:00'), findsOneWidget);

        await escribir(tester, 'Distancia', '250');
        await tocar(tester, find.text('Guardar'));
        expect(
          find.text('Debe ser mayor que 0 km y como máximo 200 km'),
          findsOneWidget,
        );
        expect(find.text('Editar sesión'), findsOneWidget);
        final sinCambio = (await sesiones(tester)).single;
        expect(sinCambio.distancia, 12.5);

        await escribir(tester, 'Distancia', '13');
        await tocar(tester, find.text('Guardar'));
        expect(find.text('Editar sesión'), findsNothing);
        expect(find.text('Historial'), findsOneWidget);
        expect(find.text('Sesión actualizada'), findsOneWidget);
        final editada = (await sesiones(tester)).single;
        expect(editada.distancia, 13);
        expect(editada.fecha, ayer);
        expect(editada.dia, DateTime(2026, 10, 9));
      },
    );

    testUi('CA-27 (RF-15): borrar pide confirmación', (tester) async {
      await registrar(tester, ayer);
      await m.abrirHistorial(tester);
      await tocar(tester, find.text('10:00'));

      await tocar(tester, find.byTooltip('Borrar'));
      expect(find.text('¿Borrar esta sesión?'), findsOneWidget);
      expect(find.text('No se puede deshacer.'), findsOneWidget);
      await tocar(tester, find.text('Cancelar'));
      expect(find.text('¿Borrar esta sesión?'), findsNothing);
      expect(find.text('Editar sesión'), findsOneWidget);
      expect(await sesiones(tester), hasLength(1));

      await tocar(tester, find.byTooltip('Borrar'));
      await tocar(tester, find.text('Borrar').last);
      expect(find.text('Editar sesión'), findsNothing);
      expect(find.text('Historial'), findsOneWidget);
      expect(find.text('Sesión borrada'), findsOneWidget);
      expect(await sesiones(tester), isEmpty);
    });

    testUi('CA-28 (RF-16): atrás con cambios pregunta si descartarlos', (
      tester,
    ) async {
      await registrar(tester, ayer);
      await m.abrirHistorial(tester);
      await tocar(tester, find.text('10:00'));

      await escribir(tester, 'Distancia', '13');
      await atras(tester);
      expect(find.text('¿Descartar los cambios?'), findsOneWidget);
      await tocar(tester, find.text('Seguir editando'));
      expect(find.text('¿Descartar los cambios?'), findsNothing);
      expect(find.text('Editar sesión'), findsOneWidget);
      expect(textoDe(tester, 'Distancia'), '13');

      await atras(tester);
      expect(find.text('¿Descartar los cambios?'), findsOneWidget);
      await tocar(tester, find.text('Descartar'));
      expect(find.text('Editar sesión'), findsNothing);
      expect(find.text('Historial'), findsOneWidget);
      expect((await sesiones(tester)).single.distancia, 12.5);
    });

    testUi('CA-28 (RF-16): si se deja como estaba, atrás sale sin preguntar', (
      tester,
    ) async {
      await registrar(tester, ayer);
      await m.abrirHistorial(tester);
      await tocar(tester, find.text('10:00'));
      final original = textoDe(tester, 'Distancia');

      await escribir(tester, 'Distancia', '14');
      await escribir(tester, 'Distancia', original);
      await atras(tester);
      expect(find.text('¿Descartar los cambios?'), findsNothing);
      expect(find.text('Editar sesión'), findsNothing);
      expect(find.text('Historial'), findsOneWidget);
    });
  });

  group('Navegación y errores', () {
    testUi(
      'CA-29 (navegación): registrar desde el inicio y verla en el historial',
      (tester) async {
        await m.abrirInicio(tester);

        await tocar(tester, find.text('Registrar sesión'));
        expect(find.byType(TextField), findsWidgets);
        m.formCubit!.cambiarTiempo(const Duration(minutes: 30));
        await asentar(tester);
        await escribir(tester, 'Distancia', '12,5');
        await escribir(tester, 'Calorías', '300');
        await escribir(tester, 'Odómetro', '1500');
        await tocar(tester, find.text('Guardar'));

        expect(find.byType(TextField), findsNothing);
        expect(find.text('Sesión guardada'), findsOneWidget);
        final guardada = (await sesiones(tester)).single;
        expect(guardada.fecha, hoy);

        await tocar(tester, find.text('Historial'));
        expect(conTexto('18:30'), findsOneWidget);
        expect(conTexto('12,5 km'), findsWidgets);
      },
    );

    testWidgets(
      'CA-30 (RC-1): si falla el guardado se ve el error y se conservan los '
      'datos',
      (tester) async {
        final montaje = Montaje(RepositorioQueFalla());
        await montaje.abrirFormulario(tester);
        montaje.formCubit!.cambiarTiempo(const Duration(minutes: 30));
        await asentar(tester);
        await escribir(tester, 'Distancia', '12,5');
        await escribir(tester, 'Calorías', '300');
        await escribir(tester, 'Odómetro', '1500');
        await escribir(tester, 'Nota (opcional)', 'Intervalos');
        await tocar(tester, find.text('Guardar'));

        expect(
          find.text('No se pudo guardar la sesión. Inténtalo de nuevo.'),
          findsOneWidget,
        );
        expect(find.text('Registrar sesión'), findsOneWidget);
        expect(find.text('Lanzadora'), findsNothing);
        expect(find.text('0:30:00'), findsOneWidget);
        expect(textoDe(tester, 'Distancia'), '12,5');
        expect(textoDe(tester, 'Calorías'), '300');
        expect(textoDe(tester, 'Odómetro'), '1500');
        expect(textoDe(tester, 'Nota (opcional)'), 'Intervalos');
      },
    );
  });
}
