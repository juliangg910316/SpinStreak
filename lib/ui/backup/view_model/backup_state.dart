/// Estado inmutable de la pantalla de exportar copia (spec 008).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_state.freezed.dart';

enum BackupStatus { loading, ready, error }

/// Avisos puntuales que la pantalla muestra y luego limpia.
enum AvisoBackup { error }

@freezed
abstract class BackupState with _$BackupState {
  const factory BackupState({
    @Default(BackupStatus.loading) BackupStatus status,

    /// Sesiones guardadas (RF-1, RF-3).
    @Default(0) int numSesiones,

    /// Hay una exportación en curso: los botones se desactivan.
    @Default(false) bool exportando,
    AvisoBackup? aviso,
  }) = _BackupState;
}
