/// Tests de los formateadores de totales (`formatearKmTotal`, `formatearSesiones`).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:spin_streak/utils/formatters.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
    Intl.defaultLocale = 'es';
  });

  group('formatearKmTotal', () {
    test('siempre con 2 decimales', () {
      expect(formatearKmTotal(0), '0,00 km');
      expect(formatearKmTotal(15.25), '15,25 km');
      expect(formatearKmTotal(15.5), '15,50 km');
    });

    test('con punto de miles', () {
      expect(formatearKmTotal(1234.5), '1.234,50 km');
    });
  });

  group('formatearSesiones', () {
    test('singular solo con 1', () {
      expect(formatearSesiones(1), '1 sesión');
    });

    test('plural con 0 y con varias', () {
      expect(formatearSesiones(0), '0 sesiones');
      expect(formatearSesiones(3), '3 sesiones');
    });

    test('con punto de miles', () {
      expect(formatearSesiones(1250), '1.250 sesiones');
    });
  });
}
