/// Soporte común de los tests de aceptación de la spec 002 (rachas).
///
/// Monta la pantalla de inicio con el repositorio real sobre drift en
/// memoria, un reloj mutable y pantallas secundarias falsas que registran,
/// editan o borran sesiones antes de volver al inicio.
library;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/data/services/database/app_database.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/ui/core/themes/app_theme.dart';
import 'package:spin_streak/ui/home/view_model/home_cubit.dart';
import 'package:spin_streak/ui/home/widgets/home_screen.dart';
import 'package:spin_streak/utils/result.dart';

/// "Hoy" fijo de los tests: martes 10 de marzo de 2026, 10:00 (hora local).
final DateTime hoy = DateTime(2026, 3, 10, 10);

/// Instante a las 10:00 de hace [dias] días respecto a [hoy].
DateTime haceDias(int dias) =>
    DateTime(hoy.year, hoy.month, hoy.day - dias, 10);

/// Reloj mutable que se inyecta como `now`.
class Reloj {
  Reloj(this.ahora);

  DateTime ahora;

  DateTime call() => ahora;
}

/// Datos de una sesión cualquiera.
const SessionData datosSesion = SessionData(
  tiempo: Duration(minutes: 30),
  distancia: 10,
  calorias: 200,
  odometro: 100,
);

/// Datos distintos para editar una sesión.
const SessionData datosEditados = SessionData(
  tiempo: Duration(minutes: 45),
  distancia: 15.5,
  calorias: 320,
  odometro: 115.5,
  pulsoMax: 150,
  nota: 'Editada',
);

T valorDe<T>(Result<T> resultado) => switch (resultado) {
  Ok<T>(:final value) => value,
  _ => throw StateError('El repositorio devolvió un error: $resultado'),
};

/// Entorno de prueba: base en memoria, reloj del repositorio y del Cubit.
class Entorno {
  Entorno._(this.database, this.relojRepo, this.relojCubit, this.repo);

  factory Entorno.nuevo() {
    // Cada test usa su propia base en memoria: el aviso no aplica.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final database = AppDatabase(NativeDatabase.memory());
    final relojRepo = Reloj(hoy);
    final relojCubit = Reloj(hoy);
    final repo = SessionRepository(database: database, now: relojRepo.call);
    return Entorno._(database, relojRepo, relojCubit, repo);
  }

  final AppDatabase database;
  final Reloj relojRepo;
  final Reloj relojCubit;
  final SessionRepository repo;

  HomeCubit? cubit;

  /// Rutas secundarias abiertas desde el inicio.
  final List<String?> rutas = [];

  /// Registra una sesión con el reloj del repositorio en [instante].
  Future<void> registrarEn(DateTime instante) async {
    relojRepo.ahora = instante;
    valorDe(await repo.addSession(datosSesion));
    relojRepo.ahora = relojCubit.ahora;
  }

  Future<void> registrarEnDias(List<int> diasAtras) async {
    for (final d in diasAtras) {
      await registrarEn(haceDias(d));
    }
  }

  Future<List<Session>> sesiones() async => valorDe(await repo.getSessions());

  Future<void> cerrar() async {
    await cubit?.close();
    await database.close();
  }
}

/// Inicializa intl en español (requisito del plan).
Future<void> prepararIntl() async {
  Intl.defaultLocale = 'es';
  await initializeDateFormatting('es');
}

/// Deja avanzar el trabajo asíncrono real (drift) y repinta.
Future<void> asentar(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  await tester.pump(const Duration(seconds: 1));
}

/// Página falsa de una pantalla secundaria: solo vuelve al inicio al
/// tocar "Hecho" (sin resultado).
class _PaginaFalsa extends StatelessWidget {
  const _PaginaFalsa();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hecho'),
        ),
      ),
    );
  }
}

/// Monta el inicio. Cualquier ruta secundaria abre una página falsa; el
/// nombre de la ruta se guarda en `entorno.rutas`.
Future<void> abrirInicio(WidgetTester tester, Entorno entorno) async {
  await tester.runAsync(prepararIntl);
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);

  final cubit = HomeCubit(
    sessionRepository: entorno.repo,
    now: entorno.relojCubit.call,
  );
  entorno.cubit = cubit;

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: BlocProvider<HomeCubit>(
        create: (_) => cubit..cargar(),
        child: const HomeScreen(),
      ),
      onGenerateRoute: (settings) {
        entorno.rutas.add(settings.name);
        return MaterialPageRoute<Object?>(
          settings: settings,
          builder: (_) => const _PaginaFalsa(),
        );
      },
    ),
  );
  await asentar(tester);
}

/// Toca [boton] del inicio, comprueba que abre la ruta [ruta], ejecuta
/// [accion] (registrar, editar o borrar) mientras está en ella y vuelve al
/// inicio.
Future<void> irYVolverARuta(
  WidgetTester tester,
  Entorno entorno,
  String boton,
  String ruta,
  Future<void> Function() accion,
) async {
  final finder = find.text(boton);
  await tester.ensureVisible(finder.first);
  await tester.tap(finder.first);
  await asentar(tester);
  expect(entorno.rutas, contains(ruta), reason: '"$boton" debe abrir $ruta');
  expect(find.text('Hecho'), findsOneWidget);
  await tester.runAsync(accion);
  await tester.tap(find.text('Hecho'));
  await asentar(tester);
}

Iterable<String> _textosBajo(Element raiz) sync* {
  final pendientes = <Element>[raiz];
  while (pendientes.isNotEmpty) {
    final e = pendientes.removeLast();
    final w = e.widget;
    if (w is Text && w.data != null) yield w.data!;
    if (w is Text && w.textSpan != null) yield w.textSpan!.toPlainText();
    if (w is RichText) yield w.text.toPlainText();
    e.visitChildren(pendientes.add);
  }
}

final RegExp _numero = RegExp(r'^\d[\d.]*$');

/// Número que acompaña a la etiqueta [etiqueta] ("Racha actual", "Mejor
/// racha", "Días entrenados"): el único texto numérico del menor ancestro
/// de la etiqueta que contiene alguno.
String numeroJuntoA(WidgetTester tester, String etiqueta) {
  final label = find.text(etiqueta);
  expect(label, findsOneWidget, reason: 'Etiqueta "$etiqueta"');
  String? encontrado;
  tester.element(label).visitAncestorElements((ancestro) {
    final numeros = _textosBajo(ancestro).where(_numero.hasMatch).toSet();
    if (numeros.isEmpty) return true;
    expect(
      numeros,
      hasLength(1),
      reason: 'Varios números junto a "$etiqueta": $numeros',
    );
    encontrado = numeros.single;
    return false;
  });
  expect(encontrado, isNotNull, reason: 'Sin número junto a "$etiqueta"');
  return encontrado!;
}

/// Comprueba los tres contadores en la pantalla.
void esperarContadores(
  WidgetTester tester, {
  required int actual,
  required int mejor,
  required int total,
}) {
  expect(numeroJuntoA(tester, 'Racha actual'), '$actual');
  expect(numeroJuntoA(tester, 'Mejor racha'), '$mejor');
  expect(numeroJuntoA(tester, 'Días entrenados'), '$total');
}

const String msgBienvenida =
    'Aún no has registrado ninguna sesión. Toca «Registrar sesión» para '
    'empezar tu racha.';
const String msgASalvo = 'Hoy ya has entrenado. ¡Racha a salvo!';

String msgRiesgo(String dias) => 'Entrena hoy para mantener tu racha de $dias.';

String msgReiniciada(String dias) =>
    'Tu racha se ha reiniciado. Tu mejor racha es de $dias: registra una '
    'sesión hoy para empezar una nueva.';

/// Comienzos de los cuatro mensajes del día.
const List<String> comienzosMensajes = [
  'Aún no has registrado ninguna sesión',
  'Hoy ya has entrenado',
  'Entrena hoy para mantener tu racha',
  'Tu racha se ha reiniciado',
];

/// Comprueba que se ve exactamente un mensaje del día y que es [esperado].
void esperarUnicoMensaje(String esperado) {
  var total = 0;
  for (final c in comienzosMensajes) {
    total += find.textContaining(c).evaluate().length;
  }
  expect(total, 1, reason: 'Debe verse exactamente un mensaje del día');
  expect(find.text(esperado), findsOneWidget);
}
