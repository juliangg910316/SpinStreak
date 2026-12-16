/// Tests de aceptación de la spec 007: los textos propios de los componentes
/// Material y Cupertino siguen en español tras la migración (CA-2, CA-3).
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spin_streak/main.dart';

/// Monta una `MaterialApp` con la configuración de idioma de la app.
Widget _app({required Widget home}) => MaterialApp(
  locale: SpinStreakApp.locale,
  supportedLocales: SpinStreakApp.supportedLocales,
  localizationsDelegates: SpinStreakApp.localizationsDelegates,
  home: home,
);

void main() {
  testWidgets('CA-2 (RF-4): el botón de volver de una pantalla secundaria '
      'tiene el texto de ayuda "Atrás"', (tester) async {
    await tester.pumpWidget(
      _app(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        Scaffold(appBar: AppBar(title: const Text('X'))),
                  ),
                ),
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    expect(find.text('X'), findsOneWidget);
    expect(find.byTooltip('Atrás'), findsOneWidget);
  });

  testWidgets('CA-3 (RF-4): las traducciones de Material y Cupertino de la '
      'app están en español', (tester) async {
    late BuildContext contexto;
    await tester.pumpWidget(
      _app(
        home: Builder(
          builder: (context) {
            contexto = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(SpinStreakApp.locale, const Locale('es'));
    expect(SpinStreakApp.supportedLocales, const [Locale('es')]);

    final material = MaterialLocalizations.of(contexto);
    expect(material.backButtonTooltip, 'Atrás');
    expect(material.cancelButtonLabel, 'Cancelar');

    final cupertino = CupertinoLocalizations.of(contexto);
    expect(cupertino.cancelButtonLabel, 'Cancelar');
    expect(cupertino.alertDialogLabel, 'Alerta');
  });
}
