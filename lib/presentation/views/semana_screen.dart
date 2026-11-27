import 'package:flutter/material.dart';

import '../../domain/entities/area_vida.dart';
import '../../domain/fechas.dart';
import '../theme/colores.dart';
import '../utils/formato.dart';
import '../utils/navegacion.dart';
import '../viewmodels/tareas_view_model.dart';
import '../widgets/boton_volver.dart';
import '../widgets/metrica.dart';

/// Pantalla 08 · Vista de semana.
class SemanaScreen extends StatefulWidget {
  final TareasViewModel tareas;

  const SemanaScreen({super.key, required this.tareas});

  @override
  State<SemanaScreen> createState() => _SemanaScreenState();
}

class _SemanaScreenState extends State<SemanaScreen> {
  late DateTime _dia = Fechas.dia(widget.tareas.ahora);

  void _moverSemana(int semanas) =>
      setState(() => _dia = Fechas.sumarDias(_dia, 7 * semanas));

  @override
  Widget build(BuildContext context) {
    final tareas = widget.tareas;
    final lunes = Fechas.inicioSemana(_dia);
    final hoy = Fechas.dia(tareas.ahora);
    return Scaffold(
      backgroundColor: Colores.blanco,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: tareas,
          builder: (context, _) {
            final delDia = tareas.deLaFecha(_dia);
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                const BotonVolver('Tareas'),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Formato.mes(_dia),
                            key: const Key('semana_mes'),
                            style: const TextStyle(
                              color: Colores.marino,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Formato.rangoSemana(lunes),
                            style: const TextStyle(
                              color: Colores.textoSuave,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const Key('semana_anterior'),
                      tooltip: 'Semana anterior',
                      onPressed: () => _moverSemana(-1),
                      icon: const Icon(Icons.chevron_left),
                      color: Colores.marino,
                    ),
                    IconButton(
                      key: const Key('semana_siguiente'),
                      tooltip: 'Semana siguiente',
                      onPressed: () => _moverSemana(1),
                      icon: const Icon(Icons.chevron_right),
                      color: Colores.marino,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: _CeldaDia(
                          key: Key('dia_$i'),
                          inicial: Formato.inicialesDias[i],
                          fecha: Fechas.sumarDias(lunes, i),
                          seleccionado: Fechas.mismoDia(
                            Fechas.sumarDias(lunes, i),
                            _dia,
                          ),
                          esHoy: Fechas.mismoDia(
                            Fechas.sumarDias(lunes, i),
                            hoy,
                          ),
                          areas: {
                            for (final t in tareas.deLaFecha(
                              Fechas.sumarDias(lunes, i),
                            ))
                              t.area,
                          },
                          onTap: () =>
                              setState(() => _dia = Fechas.sumarDias(lunes, i)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                if (delDia.isEmpty)
                  const EstadoVacio('No hay tareas este día.')
                else
                  for (final t in delDia)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 48,
                            child: Text(
                              t.minutos == null
                                  ? 'Sin hora'
                                  : Formato.hora(t.minutos!),
                              style: const TextStyle(
                                color: Colores.textoSuave,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Material(
                              color: Colores.superficie,
                              borderRadius: BorderRadius.circular(10),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                key: Key('semana_tarea_${t.id}'),
                                onTap: () =>
                                    abrirDetalleTarea(context, tareas, t.id),
                                child: IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Container(
                                        width: 4,
                                        color: Color(t.area.colorTema),
                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 12,
                                          ),
                                          child: Text(
                                            t.titulo,
                                            style: TextStyle(
                                              color: t.hecha
                                                  ? Colores.textoSuave
                                                  : Colores.marino,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              decoration: t.hecha
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CeldaDia extends StatelessWidget {
  final String inicial;
  final DateTime fecha;
  final bool seleccionado;
  final bool esHoy;
  final Set<AreaVida> areas;
  final VoidCallback onTap;

  const _CeldaDia({
    super.key,
    required this.inicial,
    required this.fecha,
    required this.seleccionado,
    required this.esHoy,
    required this.areas,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            inicial,
            style: const TextStyle(color: Colores.textoSuave, fontSize: 11),
          ),
          const SizedBox(height: 6),
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: seleccionado ? Colores.marino : Colors.transparent,
              shape: BoxShape.circle,
              border: esHoy && !seleccionado
                  ? Border.all(color: Colores.marino)
                  : null,
            ),
            child: Text(
              '${fecha.day}',
              style: TextStyle(
                color: seleccionado ? Colores.blanco : Colores.marino,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 6,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final a in areas)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: Color(a.colorTema),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
