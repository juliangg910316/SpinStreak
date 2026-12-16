/// View model de la pantalla de exportar copia (spec 008).
///
/// Carga el número de sesiones con [cargar] y exporta con [exportar]: genera
/// el archivo con la lógica del dominio y lo comparte con el repositorio de
/// copias. Nunca escribe en el repositorio de sesiones (RF-7).
library;

import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/backup_repository.dart';
import '../../../data/repositories/session_repository.dart';
import '../../../domain/backup_export.dart';
import '../../../domain/models/formato_copia.dart';
import '../../../domain/models/session.dart';
import '../../../utils/result.dart';
import 'backup_state.dart';

class BackupCubit extends Cubit<BackupState> {
  BackupCubit({
    required this._sessionRepository,
    required this._backupRepository,
    this._now = DateTime.now,
  }) : super(const BackupState());

  final SessionRepository _sessionRepository;
  final BackupRepository _backupRepository;
  final DateTime Function() _now;

  /// Carga el número de sesiones (RF-1, RF-3).
  Future<void> cargar() async {
    final result = await _sessionRepository.getSessions();
    if (isClosed) return;

    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(status: BackupStatus.ready, numSesiones: value.length),
        );
      case Error():
        emit(state.copyWith(status: BackupStatus.error));
    }
  }

  /// Genera y comparte la copia en [formato]. Ignora la llamada si ya hay una
  /// exportación en curso.
  Future<void> exportar(FormatoCopia formato) async {
    if (state.exportando) return;
    emit(state.copyWith(exportando: true, aviso: null));

    // Relee las sesiones: exporta siempre lo último guardado.
    final result = await _sessionRepository.getSessions();
    if (isClosed) return;
    final List<Session> sesiones;
    switch (result) {
      case Ok(:final value):
        sesiones = value;
      case Error():
        emit(state.copyWith(exportando: false, aviso: AvisoBackup.error));
        return;
    }

    final hoy = _now();
    final esCsv = formato == FormatoCopia.csv;
    final texto = esCsv
        ? generarCsv(sesiones)
        : generarJson(sesiones, exportado: hoy);
    final envio = await _backupRepository.compartirArchivo(
      nombre: nombreArchivoCopia(formato, hoy),
      bytes: utf8.encode(texto),
      mimeType: esCsv ? 'text/csv' : 'application/json',
    );
    if (isClosed) return;

    switch (envio) {
      // Compartido o cerrado sin destino (RF-5): sin mensaje.
      case Ok():
        emit(state.copyWith(exportando: false, aviso: null));
      case Error():
        emit(state.copyWith(exportando: false, aviso: AvisoBackup.error));
    }
  }

  /// Borra el aviso tras mostrarlo.
  void limpiarAviso() => emit(state.copyWith(aviso: null));
}
