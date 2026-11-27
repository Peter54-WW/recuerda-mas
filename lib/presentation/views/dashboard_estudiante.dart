import 'package:flutter/material.dart';

import '../../domain/entities/area_vida.dart';
import '../../domain/entities/usuario.dart';
import '../utils/formato.dart';
import '../utils/navegacion.dart';
import '../viewmodels/tareas_view_model.dart';
import '../widgets/avance_de_hoy.dart';
import '../widgets/encabezado_inicio.dart';
import '../widgets/metrica.dart';
import '../widgets/tarjeta_tarea.dart';

/// Dashboard del perfil Estudiante: lo que toca estudiar y la próxima entrega.
class DashboardEstudiante extends StatelessWidget {
  final Usuario usuario;
  final TareasViewModel tareas;

  const DashboardEstudiante({
    super.key,
    required this.usuario,
    required this.tareas,
  });

  @override
  Widget build(BuildContext context) {
    final resumen = tareas.resumen(usuario.nombre);
    final ahora = tareas.ahora;
    final estudio = tareas.proximas(areas: {AreaVida.estudio});
    final proxima = estudio.isEmpty ? null : estudio.first;

    return ListView(
      key: const Key('dashboard_estudiante'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
      children: [
        EncabezadoInicio(
          nombre: usuario.nombre,
          subtitulo: 'Hoy tienes ${Formato.pendientes(resumen.pendientesHoy)}',
          etiquetaRol: 'PERFIL ESTUDIANTE',
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Metrica(
                valor: '${tareas.pendientesEn(AreaVida.estudio)}',
                etiqueta: 'Por estudiar',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Metrica(
                valor: proxima == null
                    ? '—'
                    : Formato.fechaCorta(proxima.fecha, ahora),
                etiqueta: 'Próxima entrega',
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const TituloSeccion('Por estudiar'),
        if (estudio.isEmpty)
          const EstadoVacio(
            'No tienes pendientes de estudio. Descansa un poco.',
          )
        else
          for (final t in estudio) ...[
            TarjetaTarea(
              tarea: t,
              detalle: Formato.detalle(t, ahora),
              onTap: () => abrirDetalleTarea(context, tareas, t.id),
            ),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 4),
        AvanceDeHoy(
          hechas: resumen.hechas,
          total: resumen.total,
          progreso: resumen.progreso,
        ),
      ],
    );
  }
}
