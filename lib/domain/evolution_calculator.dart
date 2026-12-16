/// Lógica pura de la evolución semanal y mensual (spec 009): agrupa las
/// sesiones por periodo según su día local (`Session.dia`).
library;

import 'models/session.dart';
import 'models/totales_periodo.dart';

DateTime _inicioDe(DateTime d, TipoPeriodo tipo) => switch (tipo) {
  TipoPeriodo.semana => DateTime(d.year, d.month, d.day - (d.weekday - 1)),
  TipoPeriodo.mes => DateTime(d.year, d.month, 1),
};

DateTime _siguiente(DateTime i, TipoPeriodo tipo) => switch (tipo) {
  TipoPeriodo.semana => DateTime(i.year, i.month, i.day + 7),
  TipoPeriodo.mes => DateTime(i.year, i.month + 1, 1),
};

DateTime _anterior(DateTime i, TipoPeriodo tipo) => switch (tipo) {
  TipoPeriodo.semana => DateTime(i.year, i.month, i.day - 7),
  TipoPeriodo.mes => DateTime(i.year, i.month - 1, 1),
};

/// Periodos desde el que contiene [hoy] (índice 0) hasta el de la sesión más
/// antigua, incluidos los vacíos (con ceros). Lista vacía si no hay sesiones.
///
/// Agrupa por `Session.dia`; semanas de lunes a domingo. La aritmética usa el
/// constructor `DateTime(y, m, d ± n)` para que el cambio de hora no desplace
/// días.
List<TotalesPeriodo> calcularEvolucion(
  List<Session> sesiones, {
  required TipoPeriodo tipo,
  required DateTime hoy,
}) {
  if (sesiones.isEmpty) return const [];

  final diaHoy = DateTime(hoy.year, hoy.month, hoy.day);
  final grupos = <DateTime, List<Session>>{};
  for (final s in sesiones) {
    if (s.dia.isAfter(diaHoy)) continue;
    grupos.putIfAbsent(_inicioDe(s.dia, tipo), () => []).add(s);
  }
  if (grupos.isEmpty) return const [];

  final primero = grupos.keys.reduce((a, b) => a.isBefore(b) ? a : b);
  final periodos = <TotalesPeriodo>[];
  var i = _inicioDe(diaHoy, tipo);
  while (!i.isBefore(primero)) {
    final g = grupos[i] ?? const <Session>[];
    final sig = _siguiente(i, tipo);
    periodos.add(
      TotalesPeriodo(
        inicio: i,
        fin: DateTime(sig.year, sig.month, sig.day - 1),
        distancia: g.fold(0, (a, s) => a + s.distancia),
        tiempo: g.fold(Duration.zero, (a, s) => a + s.tiempo),
        calorias: g.fold(0, (a, s) => a + s.calorias),
        sesiones: g.length,
        dias: g.map((s) => s.dia).toSet().length,
      ),
    );
    i = _anterior(i, tipo);
  }
  return periodos;
}
