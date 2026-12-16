/// Soporte de los tests de widget de la spec 008: monta la pantalla
/// "Exportar copia" y el inicio con el repositorio real (drift en memoria) o
/// con repositorios falsos escritos a mano, en español y con el reloj fijado.
/// Incluye el falso de `BackupRepository` que registra lo que se comparte.
library;

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:spin_streak/data/repositories/backup_repository.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/routing/route_names.dart';
import 'package:spin_streak/ui/backup/view_model/backup_cubit.dart';
import 'package:spin_streak/ui/backup/widgets/backup_screen.dart';
import 'package:spin_streak/ui/core/themes/app_theme.dart';
import 'package:spin_streak/ui/home/view_model/home_cubit.dart';
import 'package:spin_streak/ui/home/widgets/home_screen.dart';
import 'package:spin_streak/utils/result.dart';

import 'soporte.dart';

const String titulo = 'Exportar copia';
const String botonCsv = 'Exportar CSV';
const String botonJson = 'Exportar JSON';
const String fraseCsv = 'Para abrirlo en una hoja de cálculo.';
const String fraseJson = 'Copia completa para restaurarla en el futuro.';
const String msgSinSesiones =
    'Aún no hay sesiones que exportar. Registra tu primera sesión con '
    '«Registrar sesión» en el inicio.';
const String msgError = 'No se pudo exportar la copia. Inténtalo de nuevo.';

/// Falso de `BackupRepository` escrito a mano: guarda el último archivo
/// pedido y devuelve [respuesta] (por defecto, compartido).
class CompartirFalso implements BackupRepository {
  CompartirFalso({Result<bool>? respuesta})
    : respuesta = respuesta ?? const Result.ok(true);

  Result<bool> respuesta;
  int llamadas = 0;
  String? nombre;
  List<int>? bytes;
  String? mimeType;

  /// Contenido del último archivo, en texto UTF-8.
  String get contenido => utf8.decode(bytes!);

  @override
  Future<Result<bool>> compartirArchivo({
    required String nombre,
    required List<int> bytes,
    required String mimeType,
  }) async {
    llamadas++;
    this.nombre = nombre;
    this.bytes = bytes;
    this.mimeType = mimeType;
    return respuesta;
  }

  // Cualquier otro miembro del repositorio no se usa en estos tests.
  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Repositorio falso escrito a mano: la primera carga de sesiones (la de
/// `cargar()`) lee del repositorio real; las siguientes fallan.
class RepositorioQueFallaAlExportar implements SessionRepository {
  RepositorioQueFallaAlExportar(this.real);

  final SessionRepository real;
  int cargas = 0;

  @override
  Future<Result<List<Session>>> getSessions() async {
    cargas++;
    if (cargas == 1) return real.getSessions();
    return Result.error(Exception('fallo simulado'));
  }

  @override
  Future<Result<List<DateTime>>> getTrainedDays() => real.getTrainedDays();

  // Cualquier otro miembro del repositorio no se usa en estos tests.
  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Inicializa intl en español.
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

/// Pantalla alta.
void pantallaGrande(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

/// Pantalla de un móvil normal (unos 393 × 873 puntos).
void pantallaMovil(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
}

/// Montaje de las pantallas con un repositorio y un falso de compartir, sin
/// `getIt`.
class Montaje {
  Montaje(this.repo, this.compartir, {this.repoInicio});

  final SessionRepository repo;
  final CompartirFalso compartir;

  /// Repositorio del inicio (por defecto, [repo]).
  final SessionRepository? repoInicio;

  final List<Future<void> Function()> _cierres = [];

  Widget _backup() => BlocProvider<BackupCubit>(
    create: (_) => BackupCubit(
      sessionRepository: repo,
      backupRepository: compartir,
      now: () => hoy,
    )..cargar(),
    child: const BackupScreen(),
  );

  Route<Object?>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == RouteNames.backup) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _backup(),
      );
    }
    return null;
  }

  Future<void> _montar(
    WidgetTester tester,
    Widget home, {
    bool movil = false,
  }) async {
    await tester.runAsync(prepararIntl);
    if (movil) {
      pantallaMovil(tester);
    } else {
      pantallaGrande(tester);
    }
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: home,
        onGenerateRoute: onGenerateRoute,
      ),
    );
    await asentar(tester);
  }

  /// Abre "Exportar copia" como pantalla inicial.
  Future<void> abrirBackup(WidgetTester tester) => _montar(tester, _backup());

  /// Abre el inicio con el reloj fijado en "hoy".
  Future<void> abrirInicio(WidgetTester tester, {bool movil = false}) async {
    final cubit = HomeCubit(
      sessionRepository: repoInicio ?? repo,
      now: () => hoy,
    );
    _cierres.add(cubit.close);
    await _montar(
      tester,
      BlocProvider<HomeCubit>(
        create: (_) => cubit..cargar(),
        child: const HomeScreen(),
      ),
      movil: movil,
    );
  }

  Future<void> cerrar() async {
    for (final c in _cierres) {
      await c();
    }
  }
}

/// Botón (`ButtonStyleButton`) que contiene el texto [texto].
ButtonStyleButton boton(WidgetTester tester, String texto) =>
    tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text(texto),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );

/// Comprueba si el botón [texto] está activo.
void esperarActivo(WidgetTester tester, String texto, {required bool activo}) {
  expect(find.text(texto), findsOneWidget, reason: 'Botón "$texto"');
  expect(
    boton(tester, texto).onPressed != null,
    activo,
    reason: '"$texto" ${activo ? 'activo' : 'desactivado'}',
  );
}

/// Toca el primer widget de [finder], tras hacerlo visible.
Future<void> tocar(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  await asentar(tester);
}
