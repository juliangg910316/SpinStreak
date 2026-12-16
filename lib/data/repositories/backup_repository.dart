/// Repositorio de copias de seguridad: envuelve el menú Compartir del sistema.
///
/// La UI no puede importar `data/services`, así que pasa por aquí. Devuelve
/// `Result` en vez de lanzar excepciones.
library;

import '../../utils/result.dart';
import '../services/share/share_service.dart';

class BackupRepository {
  BackupRepository({required this._shareService});

  final ShareService _shareService;

  /// Abre el menú Compartir con un archivo. `Ok(true)`: compartido;
  /// `Ok(false)`: el usuario lo cerró sin destino; `Error`: no se pudo abrir.
  Future<Result<bool>> compartirArchivo({
    required String nombre,
    required List<int> bytes,
    required String mimeType,
  }) async {
    try {
      final compartido = await _shareService.compartirArchivo(
        nombre: nombre,
        bytes: bytes,
        mimeType: mimeType,
      );
      return Result.ok(compartido);
    } on Exception catch (e) {
      return Result.error(e);
    }
  }
}
