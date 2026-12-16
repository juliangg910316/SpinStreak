/// Funciones puras que generan el contenido de la copia de seguridad.
///
/// El formato de los archivos es fijo (no depende del idioma del móvil), por
/// eso no se usa `intl`. Todas ordenan las sesiones por fecha y, si coincide,
/// por id (orden de registro).
library;

import 'dart:convert';

import 'models/formato_copia.dart';
import 'models/session.dart';

const String _cabeceraCsv =
    'Fecha;Hora;Tiempo;Distancia (km);Calorías (kcal);Odómetro (km);'
    'Velocidad máxima (km/h);Pulso máximo (ppm);Nota';

/// Nombre del archivo: `rueda-viva-AAAA-MM-DD.csv|json` con la fecha local.
String nombreArchivoCopia(FormatoCopia formato, DateTime hoy) {
  final extension = switch (formato) {
    .csv => 'csv',
    .json => 'json',
  };
  return 'rueda-viva-${_fecha(hoy, '-')}.$extension';
}

/// CSV para Excel en español: BOM UTF-8, `;` como separador, coma decimal y
/// `\r\n` al final de cada línea.
String generarCsv(List<Session> sesiones) {
  final salida = StringBuffer('\uFEFF$_cabeceraCsv\r\n');
  for (final s in _ordenar(sesiones)) {
    final campos = [
      _fecha(s.fecha, '/', diaPrimero: true),
      _hora(s.fecha),
      _duracion(s.tiempo),
      _decimal(s.distancia),
      s.calorias.toString(),
      _decimal(s.odometro),
      s.velocidadMax?.toString() ?? '',
      s.pulsoMax?.toString() ?? '',
      _escapar(s.nota ?? ''),
    ];
    salida.write('${campos.join(';')}\r\n');
  }
  return salida.toString();
}

/// JSON legible con la identificación de la copia y las sesiones ordenadas.
/// Las fechas van en ISO 8601 local con desfase horario.
String generarJson(List<Session> sesiones, {required DateTime exportado}) {
  final mapa = <String, Object?>{
    'app': 'Rueda Viva',
    'formato': 1,
    'exportado': _iso(exportado),
    'sesiones': [
      for (final s in _ordenar(sesiones))
        <String, Object?>{
          'fecha': _iso(s.fecha),
          'dia': _fecha(s.dia, '-'),
          'tiempoSegundos': s.tiempo.inSeconds,
          'distanciaKm': _numero(s.distancia),
          'calorias': s.calorias,
          'odometroKm': _numero(s.odometro),
          'velocidadMaxKmh': s.velocidadMax,
          'pulsoMax': s.pulsoMax,
          'nota': s.nota,
        },
    ],
  };
  return const JsonEncoder.withIndent('  ').convert(mapa);
}

/// Entero si no tiene decimales (`10`, no `10.0`); si no, el valor tal cual.
num _numero(double d) => d == d.truncateToDouble() ? d.toInt() : d;

/// `yyyy-MM-ddTHH:mm:ss` más el desfase de la fecha (`+hh:mm`, `+00:00` si 0).
String _iso(DateTime d) {
  final offset = d.timeZoneOffset;
  final signo = offset.isNegative ? '-' : '+';
  final minutos = offset.inMinutes.abs();
  final desfase = '$signo${_dos(minutos ~/ 60)}:${_dos(minutos % 60)}';
  return '${_fecha(d, '-')}T${_dos(d.hour)}:${_dos(d.minute)}:'
      '${_dos(d.second)}$desfase';
}

List<Session> _ordenar(List<Session> sesiones) {
  return [...sesiones]..sort((a, b) {
    final porFecha = a.fecha.compareTo(b.fecha);
    return porFecha != 0 ? porFecha : a.id.compareTo(b.id);
  });
}

String _dos(int n) => n.toString().padLeft(2, '0');

String _fecha(DateTime d, String sep, {bool diaPrimero = false}) {
  final anio = d.year.toString().padLeft(4, '0');
  return diaPrimero
      ? '${_dos(d.day)}$sep${_dos(d.month)}$sep$anio'
      : '$anio$sep${_dos(d.month)}$sep${_dos(d.day)}';
}

String _hora(DateTime d) => '${d.hour}:${_dos(d.minute)}';

String _duracion(Duration t) {
  final horas = t.inHours;
  final minutos = t.inMinutes.remainder(60);
  final segundos = t.inSeconds.remainder(60);
  return '$horas:${_dos(minutos)}:${_dos(segundos)}';
}

/// Hasta 2 decimales, sin ceros sobrantes, coma decimal y sin miles.
String _decimal(double x) {
  final redondeado = x.toStringAsFixed(2);
  final sinCeros = redondeado.contains('.')
      ? redondeado.replaceFirst(RegExp(r'\.?0+$'), '')
      : redondeado;
  return sinCeros.replaceAll('.', ',');
}

String _escapar(String t) {
  final necesita =
      t.contains(';') ||
      t.contains('"') ||
      t.contains('\n') ||
      t.contains('\r');
  return necesita ? '"${t.replaceAll('"', '""')}"' : t;
}
