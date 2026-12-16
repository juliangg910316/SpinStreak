/// Servicio que abre el menú Compartir del sistema con un archivo.
///
/// Es la única clase del proyecto que importa `share_plus`: el resto de la
/// app lo usa a través de `BackupRepository`.
library;

import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

class ShareService {
  const ShareService();

  /// Abre el menú Compartir con un archivo en memoria llamado [nombre].
  ///
  /// Devuelve `true` si el usuario eligió un destino (o la plataforma no
  /// informa del resultado) y `false` si cerró el menú sin elegir. Lanza si
  /// no se puede abrir.
  Future<bool> compartirArchivo({
    required String nombre,
    required List<int> bytes,
    required String mimeType,
  }) async {
    final resultado = await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(Uint8List.fromList(bytes), mimeType: mimeType)],
        fileNameOverrides: [nombre],
      ),
    );
    return resultado.status != ShareResultStatus.dismissed;
  }
}
