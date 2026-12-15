/// Tests de aceptación de la spec 001: validación de la entrada del
/// formulario (CA-5 a CA-12 y CA-14 a CA-16, parte de validación).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/domain/models/entrada_sesion.dart';
import 'package:spin_streak/domain/session_validator.dart';

import 'soporte.dart';

/// Comprueba que [entrada] es inválida y que solo [campo] tiene error, igual
/// a [error].
void esperarSoloError(
  EntradaSesion entrada,
  CampoSesion campo,
  ErrorCampo error, {
  String? motivo,
}) {
  final errores = erroresDe(validarSesion(entrada));
  expect(errores, {campo: error}, reason: motivo);
}

void main() {
  test('CA-5 (RF-3): entrada sin tocar tiene todos los errores a la vez', () {
    final errores = erroresDe(validarSesion(const EntradaSesion()));

    expect(errores[CampoSesion.distancia], isA<Falta>());
    expect(errores[CampoSesion.calorias], isA<Falta>());
    expect(errores[CampoSesion.odometro], isA<Falta>());
    expect(errores[CampoSesion.tiempo], isA<FueraDeRango>());
    expect(errores.containsKey(CampoSesion.velocidadMax), isFalse);
    expect(errores.containsKey(CampoSesion.pulsoMax), isFalse);
  });

  test('CA-6 (RF-3): distancia con solo espacios es "falta"', () {
    esperarSoloError(
      entradaValida.copyWith(distancia: '   '),
      CampoSesion.distancia,
      const ErrorCampo.falta(),
    );
  });

  test('CA-7 (RF-4): distancia no numérica', () {
    for (final valor in ['abc', '-5', '12,', '1e3']) {
      esperarSoloError(
        entradaValida.copyWith(distancia: valor),
        CampoSesion.distancia,
        const ErrorCampo.noNumerico(),
        motivo: 'distancia "$valor"',
      );
    }
  });

  test('CA-8 (RF-4): odómetro con separador de miles no es numérico', () {
    esperarSoloError(
      entradaValida.copyWith(odometro: '1.234,5'),
      CampoSesion.odometro,
      const ErrorCampo.noNumerico(),
    );
  });

  test('CA-9 (RF-4): un único valor fuera de rango, con su rango', () {
    const distancia = ErrorCampo.fueraDeRango(
      min: 0,
      max: 200,
      minExclusivo: true,
    );
    const velocidad = ErrorCampo.fueraDeRango(min: 1, max: 100);
    const pulso = ErrorCampo.fueraDeRango(min: 40, max: 240);
    final casos = <(EntradaSesion, CampoSesion, ErrorCampo)>[
      (
        entradaValida.copyWith(tiempo: const Duration(hours: 5, seconds: 1)),
        CampoSesion.tiempo,
        const ErrorCampo.fueraDeRango(min: 1, max: 18000),
      ),
      (
        entradaValida.copyWith(distancia: '0'),
        CampoSesion.distancia,
        distancia,
      ),
      (
        entradaValida.copyWith(distancia: '200,01'),
        CampoSesion.distancia,
        distancia,
      ),
      (
        entradaValida.copyWith(calorias: '5001'),
        CampoSesion.calorias,
        const ErrorCampo.fueraDeRango(min: 0, max: 5000),
      ),
      (
        entradaValida.copyWith(odometro: '1000000'),
        CampoSesion.odometro,
        const ErrorCampo.fueraDeRango(min: 0, max: 999999),
      ),
      (
        entradaValida.copyWith(velocidadMax: '0'),
        CampoSesion.velocidadMax,
        velocidad,
      ),
      (
        entradaValida.copyWith(velocidadMax: '101'),
        CampoSesion.velocidadMax,
        velocidad,
      ),
      (entradaValida.copyWith(pulsoMax: '39'), CampoSesion.pulsoMax, pulso),
      (entradaValida.copyWith(pulsoMax: '241'), CampoSesion.pulsoMax, pulso),
    ];
    for (final (entrada, campo, error) in casos) {
      esperarSoloError(entrada, campo, error, motivo: '$entrada');
    }
  });

  test('CA-10 (RF-4): un único valor con demasiados decimales', () {
    final casos = <(EntradaSesion, CampoSesion, int)>[
      (entradaValida.copyWith(distancia: '12,555'), CampoSesion.distancia, 2),
      (entradaValida.copyWith(odometro: '1500,123'), CampoSesion.odometro, 2),
      (entradaValida.copyWith(calorias: '10,5'), CampoSesion.calorias, 0),
      (
        entradaValida.copyWith(velocidadMax: '30,0'),
        CampoSesion.velocidadMax,
        0,
      ),
      (entradaValida.copyWith(pulsoMax: '150.5'), CampoSesion.pulsoMax, 0),
    ];
    for (final (entrada, campo, max) in casos) {
      esperarSoloError(
        entrada,
        campo,
        ErrorCampo.demasiadosDecimales(max: max),
        motivo: '$entrada',
      );
    }
  });

  test('CA-11 (RF-4): tiempo 00:00:00 está fuera de rango', () {
    final errores = erroresDe(
      validarSesion(entradaValida.copyWith(tiempo: Duration.zero)),
    );
    expect(errores[CampoSesion.tiempo], isA<FueraDeRango>());
  });

  test('CA-12 (RF-4): los valores en el límite de su rango son válidos', () {
    final minimos = datosDe(
      validarSesion(
        const EntradaSesion(
          tiempo: Duration(seconds: 1),
          distancia: '0,01',
          calorias: '0',
          odometro: '0',
          velocidadMax: '1',
          pulsoMax: '40',
        ),
      ),
    );
    expect(minimos.tiempo, const Duration(seconds: 1));
    expect(minimos.distancia, closeTo(0.01, 1e-9));
    expect(minimos.calorias, 0);
    expect(minimos.odometro, closeTo(0, 1e-9));
    expect(minimos.velocidadMax, 1);
    expect(minimos.pulsoMax, 40);

    final maximos = datosDe(
      validarSesion(
        const EntradaSesion(
          tiempo: Duration(hours: 5),
          distancia: '200',
          calorias: '5000',
          odometro: '999999',
          velocidadMax: '100',
          pulsoMax: '240',
        ),
      ),
    );
    expect(maximos.tiempo, const Duration(hours: 5));
    expect(maximos.distancia, closeTo(200, 1e-9));
    expect(maximos.calorias, 5000);
    expect(maximos.odometro, closeTo(999999, 1e-6));
    expect(maximos.velocidadMax, 100);
    expect(maximos.pulsoMax, 240);
  });

  test(
    'CA-14 (RF-6): opcionales vacíos o con espacios son válidos y nulos',
    () {
      for (final relleno in ['', '   ']) {
        final datos = datosDe(
          validarSesion(
            entradaValida.copyWith(
              velocidadMax: relleno,
              pulsoMax: relleno,
              nota: relleno,
            ),
          ),
        );
        expect(datos.velocidadMax, isNull, reason: 'relleno "$relleno"');
        expect(datos.pulsoMax, isNull, reason: 'relleno "$relleno"');
        expect(datos.nota, isNull, reason: 'relleno "$relleno"');
      }
    },
  );

  test('CA-15 (RF-6): opcionales rellenos se validan y la nota se recorta', () {
    final datos = datosDe(
      validarSesion(
        entradaValida.copyWith(
          velocidadMax: '32',
          pulsoMax: '160',
          nota: '  Intervalos  ',
        ),
      ),
    );
    expect(datos.velocidadMax, 32);
    expect(datos.pulsoMax, 160);
    expect(datos.nota, 'Intervalos');
  });

  test('CA-16 (RF-7): coma y punto como separador decimal', () {
    final distancias = {'12,5': 12.5, '12.5': 12.5, ',5': 0.5};
    distancias.forEach((texto, esperado) {
      final datos = datosDe(
        validarSesion(entradaValida.copyWith(distancia: texto)),
      );
      expect(datos.distancia, closeTo(esperado, 1e-9), reason: '"$texto"');
    });
    for (final texto in ['1500,25', '1500.25']) {
      final datos = datosDe(
        validarSesion(entradaValida.copyWith(odometro: texto)),
      );
      expect(datos.odometro, closeTo(1500.25, 1e-9), reason: '"$texto"');
    }
  });
}
