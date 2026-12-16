/// Estado inmutable de la pantalla de evolución (spec 009).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/models/totales_periodo.dart';

part 'evolution_state.freezed.dart';

enum EvolutionStatus { loading, ready, error }

@freezed
abstract class EvolutionState with _$EvolutionState {
  const factory EvolutionState({
    @Default(EvolutionStatus.loading) EvolutionStatus status,

    /// Tipo de periodo seleccionado; empieza en semanas (RF-1).
    @Default(TipoPeriodo.semana) TipoPeriodo tipo,

    /// Periodos semanales, del actual al más antiguo.
    @Default([]) List<TotalesPeriodo> semanas,

    /// Periodos mensuales, del actual al más antiguo.
    @Default([]) List<TotalesPeriodo> meses,

    /// No hay ninguna sesión (RF-9).
    @Default(false) bool sinSesiones,

    /// El `now()` de la última carga, para titular los periodos.
    DateTime? hoy,
  }) = _EvolutionState;
}
