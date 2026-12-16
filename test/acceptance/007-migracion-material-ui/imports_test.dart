/// Tests de aceptación de la spec 007: ningún archivo propio importa las
/// bibliotecas obsoletas de Material y Cupertino del SDK (CA-1).
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Imports de las bibliotecas obsoletas, anclados al principio de la línea.
/// Se construye con una `RegExp` para que este archivo no se encuentre a sí
/// mismo al buscar.
final RegExp _importObsoleto = RegExp(
  r'''^\s*import\s+['"]package:flutter/(material|cupertino)\.dart['"]''',
  multiLine: true,
);

bool _esGenerado(String ruta) =>
    ruta.endsWith('.g.dart') || ruta.endsWith('.freezed.dart');

List<String> _importsObsoletos(String carpeta) {
  final hallazgos = <String>[];
  final directorio = Directory(carpeta);
  if (!directorio.existsSync()) {
    return hallazgos;
  }
  for (final entidad in directorio.listSync(recursive: true)) {
    if (entidad is! File) continue;
    final ruta = entidad.path;
    if (!ruta.endsWith('.dart') || _esGenerado(ruta)) continue;
    final lineas = entidad.readAsLinesSync();
    for (var i = 0; i < lineas.length; i++) {
      if (_importObsoleto.hasMatch(lineas[i])) {
        hallazgos.add('$ruta:${i + 1}: ${lineas[i].trim()}');
      }
    }
  }
  return hallazgos;
}

void main() {
  test('CA-1 (RF-1): lib/ no importa las bibliotecas obsoletas de Material ni '
      'de Cupertino', () {
    expect(Directory('lib').existsSync(), isTrue);
    expect(_importsObsoletos('lib'), isEmpty);
  });

  test('CA-1 (RF-1): test/ no importa las bibliotecas obsoletas de Material '
      'ni de Cupertino', () {
    expect(Directory('test').existsSync(), isTrue);
    expect(_importsObsoletos('test'), isEmpty);
  });
}
