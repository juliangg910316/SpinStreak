/// Tests de `BackupRepository` con un `ShareService` falso.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:spin_streak/data/repositories/backup_repository.dart';
import 'package:spin_streak/data/services/share/share_service.dart';
import 'package:spin_streak/utils/result.dart';

class _FakeShareService implements ShareService {
  _FakeShareService({this.resultado = true, this.error});

  final bool resultado;
  final Exception? error;
  String? nombre;
  List<int>? bytes;
  String? mimeType;

  @override
  Future<bool> compartirArchivo({
    required String nombre,
    required List<int> bytes,
    required String mimeType,
  }) async {
    this.nombre = nombre;
    this.bytes = bytes;
    this.mimeType = mimeType;
    if (error != null) throw error!;
    return resultado;
  }
}

Future<Result<bool>> _compartir(_FakeShareService fake) {
  return BackupRepository(shareService: fake).compartirArchivo(
    nombre: 'rueda-viva-2026-12-16.csv',
    bytes: const [1, 2, 3],
    mimeType: 'text/csv',
  );
}

void main() {
  test('compartido devuelve Ok(true) y pasa los datos al servicio', () async {
    final fake = _FakeShareService();
    final r = await _compartir(fake);
    expect(r, isA<Ok<bool>>().having((o) => o.value, 'value', true));
    expect(fake.nombre, 'rueda-viva-2026-12-16.csv');
    expect(fake.bytes, [1, 2, 3]);
    expect(fake.mimeType, 'text/csv');
  });

  test('cerrado sin destino devuelve Ok(false)', () async {
    final r = await _compartir(_FakeShareService(resultado: false));
    expect(r, isA<Ok<bool>>().having((o) => o.value, 'value', false));
  });

  test('una excepción devuelve Error', () async {
    final r = await _compartir(_FakeShareService(error: Exception('fallo')));
    expect(r, isA<Error<bool>>());
  });
}
