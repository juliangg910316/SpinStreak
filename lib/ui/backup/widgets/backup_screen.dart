/// Pantalla de exportar copia de seguridad (spec 008).
///
/// Solo pinta el estado de [BackupCubit]; el `BlocProvider` lo crea el
/// router. Ofrece exportar en CSV o JSON y avisa si falla (RF-6).
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/formato_copia.dart';
import '../../../utils/formatters.dart';
import '../../core/themes/dimens.dart';
import '../../core/ui/aviso.dart';
import '../../core/ui/estado_error.dart';
import '../../core/ui/tarjeta_aviso.dart';
import '../view_model/backup_cubit.dart';
import '../view_model/backup_state.dart';

const _textoError = 'No se pudo exportar la copia. Inténtalo de nuevo.';

class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<BackupCubit, BackupState>(
      listenWhen: (previo, actual) =>
          actual.aviso != null && previo.aviso != actual.aviso,
      listener: (context, state) {
        if (state.aviso == AvisoBackup.error) {
          mostrarAviso(
            ScaffoldMessenger.of(context),
            _textoError,
            icono: Icons.error_outline_rounded,
          );
        }
        context.read<BackupCubit>().limpiarAviso();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Exportar copia')),
        body: BlocBuilder<BackupCubit, BackupState>(
          builder: (context, state) => switch (state.status) {
            BackupStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            BackupStatus.error => const EstadoError(_textoError),
            BackupStatus.ready => _Contenido(state: state),
          },
        ),
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({required this.state});

  final BackupState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BackupCubit>();
    final activo = state.numSesiones > 0 && !state.exportando;
    final estiloAyuda = Theme.of(context).textTheme.bodyMedium;
    return ListView(
      padding: const EdgeInsets.all(Dimens.margen),
      children: [
        if (state.numSesiones == 0)
          const TarjetaAviso(
            icono: Icons.download_rounded,
            texto:
                'Aún no hay sesiones que exportar. Registra tu primera '
                'sesión con «Registrar sesión» en el inicio.',
          )
        else
          Text(
            formatearSesiones(state.numSesiones),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: activo ? () => cubit.exportar(FormatoCopia.csv) : null,
          icon: const Icon(Icons.table_chart_rounded),
          label: const Text('Exportar CSV'),
        ),
        const SizedBox(height: 8),
        Text('Para abrirlo en una hoja de cálculo.', style: estiloAyuda),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: activo ? () => cubit.exportar(FormatoCopia.json) : null,
          icon: const Icon(Icons.data_object_rounded),
          label: const Text('Exportar JSON'),
        ),
        const SizedBox(height: 8),
        Text(
          'Copia completa para restaurarla en el futuro.',
          style: estiloAyuda,
        ),
      ],
    );
  }
}
