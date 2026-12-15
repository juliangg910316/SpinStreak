/// Tests de aceptación de la spec 001: registro, edición, borrado e
/// historial sobre los datos guardados (CA-1 a CA-3, CA-14, CA-15, CA-18 a
/// CA-20, CA-22 y CA-25).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/domain/session_history.dart';
import 'package:spin_streak/domain/session_validator.dart';

import 'soporte.dart';

/// Datos nuevos para editar una sesión (todos distintos de [datosValidos]).
const SessionData datosNuevos = SessionData(
  tiempo: Duration(minutes: 45, seconds: 10),
  distancia: 18.25,
  calorias: 420,
  odometro: 1518.25,
  velocidadMax: 35,
  pulsoMax: 170,
  nota: 'Editada',
);

void esperarDatos(Session s, SessionData d) {
  expect(s.tiempo, d.tiempo);
  expect(s.distancia, closeTo(d.distancia, 1e-9));
  expect(s.calorias, d.calorias);
  expect(s.odometro, closeTo(d.odometro, 1e-9));
  expect(s.velocidadMax, d.velocidadMax);
  expect(s.pulsoMax, d.pulsoMax);
  expect(s.nota, d.nota);
}

void main() {
  late Entorno e;

  setUp(() => e = Entorno.nuevo());
  tearDown(() => e.cerrar());

  group('Registro', () {
    test('CA-1 (RF-1): se guarda con la fecha y hora actuales', () async {
      final datos = datosDe(validarSesion(entradaValida));
      await e.registrarEn(hoy, datos);

      final sesiones = await e.sesiones();
      expect(sesiones, hasLength(1));
      final s = sesiones.single;
      expect(s.fecha, DateTime(2026, 10, 10, 18, 30));
      expect(s.dia, DateTime(2026, 10, 10));
      esperarDatos(s, datosValidos);
    });

    test('CA-2 (RF-1): el día es el local del instante del registro', () async {
      await e.registrarEn(DateTime(2026, 10, 10, 23, 59, 59), datosValidos);
      await e.registrarEn(DateTime(2026, 10, 11, 0, 0, 1), datosNuevos);

      final sesiones = await e.sesiones();
      final primera = sesiones.singleWhere(
        (s) => s.fecha == DateTime(2026, 10, 10, 23, 59, 59),
      );
      final segunda = sesiones.singleWhere(
        (s) => s.fecha == DateTime(2026, 10, 11, 0, 0, 1),
      );
      expect(primera.dia, DateTime(2026, 10, 10));
      expect(segunda.dia, DateTime(2026, 10, 11));
    });

    test(
      'CA-3 (RF-2, RF-14): editar conserva fecha y día originales',
      () async {
        await e.registrarEn(hoy, datosValidos);
        final id = (await e.sesiones()).single.id;

        e.reloj.ahora = DateTime(2026, 10, 12, 9, 15);
        valorDe(await e.repo.updateSession(id, datosNuevos));

        final s = (await e.sesiones()).single;
        expect(s.id, id);
        expect(s.fecha, DateTime(2026, 10, 10, 18, 30));
        expect(s.dia, DateTime(2026, 10, 10));
        esperarDatos(s, datosNuevos);
      },
    );

    test('CA-14 (RF-6): se guarda sin opcionales si están vacíos', () async {
      final datos = datosDe(
        validarSesion(
          entradaValida.copyWith(velocidadMax: '  ', pulsoMax: '', nota: '  '),
        ),
      );
      await e.registrarEn(hoy, datos);

      final s = (await e.sesiones()).single;
      expect(s.velocidadMax, isNull);
      expect(s.pulsoMax, isNull);
      expect(s.nota, isNull);
    });

    test('CA-15 (RF-6): se guardan los opcionales rellenos', () async {
      final datos = datosDe(
        validarSesion(
          entradaValida.copyWith(
            velocidadMax: '32',
            pulsoMax: '160',
            nota: '  Intervalos  ',
          ),
        ),
      );
      await e.registrarEn(hoy, datos);

      final s = (await e.sesiones()).single;
      expect(s.velocidadMax, 32);
      expect(s.pulsoMax, 160);
      expect(s.nota, 'Intervalos');
    });
  });

  group('Historial', () {
    test(
      'CA-18 (RF-9): de lo más reciente a lo más antiguo, por día',
      () async {
        await e.registrarEn(DateTime(2026, 10, 9, 10), datosValidos);
        await e.registrarEn(DateTime(2026, 10, 10, 8), datosValidos);
        await e.registrarEn(DateTime(2026, 10, 10, 18, 30), datosValidos);

        final dias = agruparPorDia(await e.sesiones());
        expect(dias, hasLength(2));
        expect(dias[0].dia, DateTime(2026, 10, 10));
        expect(dias[0].sesiones.map((s) => s.fecha), [
          DateTime(2026, 10, 10, 18, 30),
          DateTime(2026, 10, 10, 8),
        ]);
        expect(dias[1].dia, DateTime(2026, 10, 9));
        expect(dias[1].sesiones.map((s) => s.fecha), [
          DateTime(2026, 10, 9, 10),
        ]);
      },
    );

    test('CA-19 (RF-9): a igual fecha y hora, primero la segunda', () async {
      await e.registrarEn(hoy, datosValidos);
      await e.registrarEn(hoy, datosNuevos);

      final dias = agruparPorDia(await e.sesiones());
      expect(dias, hasLength(1));
      final sesiones = dias.single.sesiones;
      expect(sesiones, hasLength(2));
      esperarDatos(sesiones[0], datosNuevos);
      esperarDatos(sesiones[1], datosValidos);
    });

    test('CA-20 (RF-10): totales y número de sesiones por día', () async {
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
      await e.registrarEn(DateTime(2026, 10, 9, 10), delDia9);
      await e.registrarEn(DateTime(2026, 10, 10, 8), datosValidos);
      await e.registrarEn(DateTime(2026, 10, 10, 18, 30), otra);

      final dias = agruparPorDia(await e.sesiones());
      expect(dias, hasLength(2));

      final dia10 = dias[0];
      expect(dia10.dia, DateTime(2026, 10, 10));
      expect(dia10.numSesiones, 2);
      expect(dia10.distanciaTotal, closeTo(25.4, 1e-9));
      expect(
        dia10.tiempoTotal,
        const Duration(hours: 1, minutes: 5, seconds: 20),
      );
      expect(dia10.caloriasTotal, 610);

      final dia9 = dias[1];
      expect(dia9.dia, DateTime(2026, 10, 9));
      expect(dia9.numSesiones, 1);
      expect(dia9.distanciaTotal, closeTo(8.4, 1e-9));
      expect(dia9.tiempoTotal, const Duration(minutes: 20, seconds: 5));
      expect(dia9.caloriasTotal, 150);
    });

    test('CA-22 (RF-11): velocidad media = distancia / tiempo', () async {
      await e.registrarEn(DateTime(2026, 10, 10, 8), datosValidos);
      await e.registrarEn(
        hoy,
        const SessionData(
          tiempo: Duration(minutes: 35, seconds: 20),
          distancia: 12.9,
          calorias: 310,
          odometro: 1512.9,
        ),
      );

      final sesiones = await e.sesiones();
      final s1 = sesiones.singleWhere((s) => s.distancia == 12.5);
      final s2 = sesiones.singleWhere((s) => s.distancia == 12.9);
      expect(s1.velocidadMedia, closeTo(25, 1e-9));
      expect(s2.velocidadMedia.toStringAsFixed(1), '21.9');
    });
  });

  group('Edición y borrado', () {
    test('CA-25 (RF-13): editar y borrar una sesión de hace 5 días', () async {
      final hace5 = DateTime(2026, 10, 5, 18, 30);
      await e.registrarEn(hace5, datosValidos);
      await e.registrarEn(hoy, datosValidos);
      final antigua = (await e.sesiones()).singleWhere((s) => s.fecha == hace5);
      final deHoy = (await e.sesiones()).singleWhere((s) => s.fecha == hoy);

      valorDe(await e.repo.updateSession(antigua.id, datosNuevos));
      final editada = (await e.sesiones()).singleWhere(
        (s) => s.id == antigua.id,
      );
      expect(editada.fecha, hace5);
      expect(editada.dia, DateTime(2026, 10, 5));
      esperarDatos(editada, datosNuevos);

      valorDe(await e.repo.deleteSession(antigua.id));
      final quedan = await e.sesiones();
      expect(quedan, [deHoy]);
    });
  });
}
