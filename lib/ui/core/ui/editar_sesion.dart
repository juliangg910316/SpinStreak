/// Abre una sesión en el formulario de edición (spec 001, RF-13) desde
/// cualquier pantalla: el historial y el calendario (spec 003, RF-11).
library;

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/session.dart';
import '../../../routing/route_names.dart';
import '../../session_form/view_model/session_form_state.dart';
import 'aviso.dart';

/// Abre [sesion] en el formulario y, al volver, muestra "Sesión actualizada"
/// o "Sesión borrada".
///
/// Devuelve el resultado del formulario (`null` si se vuelve sin guardar)
/// para que la pantalla que llama recargue sus datos.
Future<SessionFormStatus?> editarSesion(
  BuildContext context,
  Session sesion,
) async {
  final messenger = ScaffoldMessenger.of(context);

  final resultado = (await Navigator.of(context).pushNamed<ResultadoFormulario>(
    RouteNames.sessionForm,
    arguments: sesion,
  ))?.status;

  // Spec 005, RF-19: check al actualizar, papelera al borrar.
  final aviso = switch (resultado) {
    SessionFormStatus.actualizada => (
      'Sesión actualizada',
      Icons.check_circle_rounded,
    ),
    SessionFormStatus.borrada => (
      'Sesión borrada',
      Icons.delete_outline_rounded,
    ),
    _ => null,
  };
  if (aviso case (final mensaje, final icono)) {
    mostrarAviso(messenger, mensaje, icono: icono);
  }
  return resultado;
}
