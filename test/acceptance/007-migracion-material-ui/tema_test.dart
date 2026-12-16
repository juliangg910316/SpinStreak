/// Tests de aceptación de la spec 007: los colores y la tipografía de la
/// spec 005 no cambian al pasar a `material_ui` (CA-4, CA-5, CA-6).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spin_streak/ui/core/themes/app_theme.dart';

const _primario = Color(0xFFFF5A1F);

void _compruebaTipografia(ThemeData tema) {
  final texto = tema.textTheme;
  expect(texto.bodyLarge!.fontFamily, 'Figtree');
  expect(texto.bodyMedium!.fontFamily, 'Figtree');
  expect(texto.bodySmall!.fontFamily, 'Figtree');
  expect(texto.displayLarge!.fontFamily, 'BricolageGrotesque');
  expect(texto.headlineMedium!.fontFamily, 'BricolageGrotesque');
  expect(texto.titleLarge!.fontFamily, 'BricolageGrotesque');
}

void main() {
  test('CA-4 (RF-5): el tema claro mantiene fondo #FFF8F3, principal '
      '#FF5A1F y texto #1F1A17', () {
    final ThemeData tema = AppTheme.light;
    expect(tema.scaffoldBackgroundColor, const Color(0xFFFFF8F3));
    expect(tema.colorScheme.surface, const Color(0xFFFFF8F3));
    expect(tema.colorScheme.primary, _primario);
    expect(tema.colorScheme.onSurface, const Color(0xFF1F1A17));
  });

  test('CA-5 (RF-5): el tema oscuro mantiene fondo #1C1B1F, principal '
      '#FF5A1F y texto #F4EDE8', () {
    final ThemeData tema = AppTheme.dark;
    expect(tema.scaffoldBackgroundColor, const Color(0xFF1C1B1F));
    expect(tema.colorScheme.surface, const Color(0xFF1C1B1F));
    expect(tema.colorScheme.primary, _primario);
    expect(tema.colorScheme.onSurface, const Color(0xFFF4EDE8));
  });

  test('CA-6 (RF-6): el tema claro usa Figtree en los textos y Bricolage '
      'Grotesque en los títulos y números', () {
    _compruebaTipografia(AppTheme.light);
  });

  test('CA-6 (RF-6): el tema oscuro usa Figtree en los textos y Bricolage '
      'Grotesque en los títulos y números', () {
    _compruebaTipografia(AppTheme.dark);
  });
}
