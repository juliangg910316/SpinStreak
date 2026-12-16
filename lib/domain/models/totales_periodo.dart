/// Modelo de dominio de los totales de un periodo (semana o mes) de la
/// pantalla de evolución (spec 009).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'totales_periodo.freezed.dart';

/// Tipo de periodo con el que se agrupan las sesiones.
enum TipoPeriodo { semana, mes }

@freezed
abstract class TotalesPeriodo with _$TotalesPeriodo {
  const factory TotalesPeriodo({
    /// Lunes (semana) o día 1 (mes), a las 00:00 locales.
    required DateTime inicio,

    /// Domingo o último día del mes, a las 00:00 locales.
    required DateTime fin,

    /// Kilómetros, suma sin redondear.
    required double distancia,

    /// Suma del tiempo de las sesiones.
    required Duration tiempo,

    /// Suma de las calorías.
    required int calorias,

    /// Número de sesiones.
    required int sesiones,

    /// Número de días (`dia`) distintos con sesión.
    required int dias,
  }) = _TotalesPeriodo;
}
