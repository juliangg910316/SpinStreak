import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/data/repositories/backup_repository.dart';
import 'package:spin_streak/data/repositories/session_repository.dart';
import 'package:spin_streak/data/services/database/app_database.dart';
import 'package:spin_streak/domain/models/formato_copia.dart';
import 'package:spin_streak/domain/models/session.dart';
import 'package:spin_streak/domain/models/session_data.dart';
import 'package:spin_streak/ui/backup/view_model/backup_cubit.dart';
import 'package:spin_streak/ui/backup/view_model/backup_state.dart';
import 'package:spin_streak/utils/result.dart';

class _FakeBackupRepository implements BackupRepository {
  Result<bool> respuesta = const Result.ok(true);
  Completer<void>? bloqueo;
  int llamadas = 0;
  String? nombre;
  String? contenido;
  String? mimeType;
  List<int>? bytes;

  @override
  Future<Result<bool>> compartirArchivo({
    required String nombre,
    required List<int> bytes,
    required String mimeType,
  }) async {
    llamadas++;
    this.nombre = nombre;
    this.bytes = bytes;
    contenido = utf8.decode(bytes);
    this.mimeType = mimeType;
    await bloqueo?.future;
    return respuesta;
  }
}

/// Falla en la llamada número [falla] a `getSessions()` (1 = la primera).
class _SessionRepositoryFalla extends SessionRepository {
  _SessionRepositoryFalla({required super.database, required this.falla});

  final int falla;
  int _n = 0;

  @override
  Future<Result<List<Session>>> getSessions() {
    _n++;
    if (_n == falla) return Future.value(Result.error(Exception('fallo')));
    return super.getSessions();
  }
}

void main() {
  late AppDatabase db;
  final hoy = DateTime(2026, 12, 16, 9);
  const datos = SessionData(
    tiempo: Duration(minutes: 30),
    distancia: 10.5,
    calorias: 200,
    odometro: 100,
    nota: 'Hola; "mundo"',
  );

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  SessionRepository repo() => SessionRepository(database: db, now: () => hoy);

  BackupCubit cubit(SessionRepository r, _FakeBackupRepository f) =>
      BackupCubit(sessionRepository: r, backupRepository: f, now: () => hoy);

  test('cargar: ready con el número de sesiones', () async {
    final r = repo();
    await r.addSession(datos);
    await r.addSession(datos);
    final c = cubit(r, _FakeBackupRepository());
    expect(c.state.status, BackupStatus.loading);
    await c.cargar();
    expect(c.state.status, BackupStatus.ready);
    expect(c.state.numSesiones, 2);
    await c.close();
  });

  test('cargar: error si falla la lectura', () async {
    final c = cubit(
      _SessionRepositoryFalla(database: db, falla: 1),
      _FakeBackupRepository(),
    );
    await c.cargar();
    expect(c.state.status, BackupStatus.error);
    await c.close();
  });

  test('exportar CSV: nombre, tipo y contenido', () async {
    final r = repo();
    await r.addSession(datos);
    final f = _FakeBackupRepository();
    final c = cubit(r, f);
    await c.cargar();
    await c.exportar(FormatoCopia.csv);
    expect(f.nombre, 'rueda-viva-2026-12-16.csv');
    expect(f.mimeType, 'text/csv');
    // utf8.decode descarta el BOM: se comprueba en los bytes.
    expect(f.bytes!.take(3), [0xEF, 0xBB, 0xBF]);
    expect(f.contenido, startsWith('Fecha;Hora;'));
    expect(f.contenido, contains('"Hola; ""mundo"""'));
    expect(c.state.exportando, isFalse);
    expect(c.state.aviso, isNull);
    await c.close();
  });

  test('exportar JSON: nombre, tipo y contenido', () async {
    final r = repo();
    await r.addSession(datos);
    final f = _FakeBackupRepository();
    final c = cubit(r, f);
    await c.cargar();
    await c.exportar(FormatoCopia.json);
    expect(f.nombre, 'rueda-viva-2026-12-16.json');
    expect(f.mimeType, 'application/json');
    final json = jsonDecode(f.contenido!) as Map<String, dynamic>;
    expect(json['app'], 'Rueda Viva');
    expect((json['sesiones'] as List), hasLength(1));
    await c.close();
  });

  test('cerrado sin destino: sin aviso', () async {
    final r = repo();
    await r.addSession(datos);
    final f = _FakeBackupRepository()..respuesta = const Result.ok(false);
    final c = cubit(r, f);
    await c.cargar();
    await c.exportar(FormatoCopia.csv);
    expect(c.state.aviso, isNull);
    expect(c.state.exportando, isFalse);
    await c.close();
  });

  test('error al compartir: aviso de error y limpiarAviso', () async {
    final r = repo();
    await r.addSession(datos);
    final f = _FakeBackupRepository()
      ..respuesta = Result.error(Exception('no'));
    final c = cubit(r, f);
    await c.cargar();
    await c.exportar(FormatoCopia.csv);
    expect(c.state.aviso, AvisoBackup.error);
    expect(c.state.exportando, isFalse);
    c.limpiarAviso();
    expect(c.state.aviso, isNull);
    await c.close();
  });

  test('error al releer las sesiones: aviso y no se comparte', () async {
    final r = _SessionRepositoryFalla(database: db, falla: 2);
    await r.addSession(datos);
    final f = _FakeBackupRepository();
    final c = cubit(r, f);
    await c.cargar();
    await c.exportar(FormatoCopia.json);
    expect(c.state.aviso, AvisoBackup.error);
    expect(c.state.exportando, isFalse);
    expect(f.llamadas, 0);
    await c.close();
  });

  test('doble llamada mientras exporta: la segunda se ignora', () async {
    final r = repo();
    await r.addSession(datos);
    final f = _FakeBackupRepository()..bloqueo = Completer<void>();
    final c = cubit(r, f);
    await c.cargar();
    final primera = c.exportar(FormatoCopia.csv);
    await Future<void>.delayed(Duration.zero);
    expect(c.state.exportando, isTrue);
    await c.exportar(FormatoCopia.json);
    f.bloqueo!.complete();
    await primera;
    expect(f.llamadas, 1);
    expect(c.state.exportando, isFalse);
    await c.close();
  });

  test('exportar no modifica las sesiones', () async {
    final r = repo();
    await r.addSession(datos);
    final antes = switch (await r.getSessions()) {
      Ok(:final value) => value,
      Error() => fail('lectura'),
    };
    final c = cubit(r, _FakeBackupRepository());
    await c.cargar();
    await c.exportar(FormatoCopia.csv);
    await c.exportar(FormatoCopia.json);
    final despues = switch (await r.getSessions()) {
      Ok(:final value) => value,
      Error() => fail('lectura'),
    };
    expect(despues, antes);
    await c.close();
  });
}
