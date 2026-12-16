/// Evolución semanal y mensual (spec 009).
///
/// Solo pinta el estado de [EvolutionCubit]; el `BlocProvider` lo crea el
/// router. Selector de semanas o meses y una tarjeta con los totales de cada
/// periodo; los periodos sin sesiones se atenúan (RF-5).
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/evolution_calculator.dart';
import '../../../domain/models/totales_periodo.dart';
import '../../../utils/formatters.dart';
import '../../core/themes/dimens.dart';
import '../../core/ui/estado_error.dart';
import '../../core/ui/tarjeta_aviso.dart';
import '../view_model/evolution_cubit.dart';
import '../view_model/evolution_state.dart';

class EvolutionScreen extends StatelessWidget {
  const EvolutionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Evolución')),
      body: BlocBuilder<EvolutionCubit, EvolutionState>(
        builder: (context, state) => switch (state.status) {
          EvolutionStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          // RF-10.
          EvolutionStatus.error => const EstadoError(
            'No se pudo cargar la evolución.',
          ),
          EvolutionStatus.ready => _Contenido(state: state),
        },
      ),
    );
  }
}

/// Selector de tipo de periodo y lista de tarjetas.
class _Contenido extends StatelessWidget {
  const _Contenido({required this.state});

  final EvolutionState state;

  @override
  Widget build(BuildContext context) {
    final periodos = switch (state.tipo) {
      TipoPeriodo.semana => state.semanas,
      TipoPeriodo.mes => state.meses,
    };
    final hoy = state.hoy ?? DateTime.now();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Dimens.margen,
            8,
            Dimens.margen,
            12,
          ),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<TipoPeriodo>(
              segments: const [
                ButtonSegment(
                  value: TipoPeriodo.semana,
                  label: Text('Semanas'),
                ),
                ButtonSegment(value: TipoPeriodo.mes, label: Text('Meses')),
              ],
              selected: {state.tipo},
              onSelectionChanged: (seleccion) =>
                  context.read<EvolutionCubit>().cambiarTipo(seleccion.first),
            ),
          ),
        ),
        // RF-9: el mensaje sustituye a la lista; el selector se mantiene.
        if (state.sinSesiones)
          const Padding(
            padding: EdgeInsets.all(Dimens.margen),
            child: TarjetaAviso(
              icono: Icons.insights_rounded,
              texto:
                  'Aún no hay evolución que mostrar. Registra tu primera '
                  'sesión con «Registrar sesión» en el inicio.',
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                Dimens.margen,
                0,
                Dimens.margen,
                24,
              ),
              itemCount: periodos.length,
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _TarjetaPeriodo(
                  periodo: periodos[i],
                  titulo: tituloPeriodo(
                    periodos[i],
                    tipo: state.tipo,
                    hoy: hoy,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Totales de un periodo; atenuada si no tiene sesiones (RF-5).
class _TarjetaPeriodo extends StatelessWidget {
  const _TarjetaPeriodo({required this.periodo, required this.titulo});

  final TotalesPeriodo periodo;
  final String titulo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final secundario = tema.textTheme.bodyMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    return Opacity(
      opacity: periodo.sesiones == 0 ? 0.55 : 1,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(Dimens.margen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: tema.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                formatearKmTotal(periodo.distancia),
                style: tema.textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(formatearTiempo(periodo.tiempo), style: secundario),
              Text(formatearKcal(periodo.calorias), style: secundario),
              Text(formatearSesiones(periodo.sesiones), style: secundario),
              Text(formatearDias(periodo.dias), style: secundario),
            ],
          ),
        ),
      ),
    );
  }
}
