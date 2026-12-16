/// View model de la evolución semanal y mensual (spec 009).
///
/// Pide las sesiones al repositorio con [cargar] y calcula los periodos con
/// la lógica del dominio (`calcularEvolucion`). No contiene reglas de negocio.
library;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/session_repository.dart';
import '../../../domain/evolution_calculator.dart';
import '../../../domain/models/totales_periodo.dart';
import '../../../utils/result.dart';
import 'evolution_state.dart';

class EvolutionCubit extends Cubit<EvolutionState> {
  EvolutionCubit({required this._sessionRepository, this._now = DateTime.now})
    : super(const EvolutionState());

  final SessionRepository _sessionRepository;
  final DateTime Function() _now;

  /// Carga las sesiones y calcula semanas y meses. Se llama al abrir la
  /// pantalla (RF-8).
  Future<void> cargar() async {
    final result = await _sessionRepository.getSessions();
    if (isClosed) return;

    switch (result) {
      case Ok(:final value):
        final hoy = _now();
        emit(
          state.copyWith(
            status: EvolutionStatus.ready,
            hoy: hoy,
            semanas: calcularEvolucion(
              value,
              tipo: TipoPeriodo.semana,
              hoy: hoy,
            ),
            meses: calcularEvolucion(value, tipo: TipoPeriodo.mes, hoy: hoy),
            sinSesiones: value.isEmpty,
          ),
        );
      case Error():
        // RF-10.
        emit(state.copyWith(status: EvolutionStatus.error));
    }
  }

  /// Cambia entre semanas y meses sin recargar.
  void cambiarTipo(TipoPeriodo tipo) => emit(state.copyWith(tipo: tipo));
}
