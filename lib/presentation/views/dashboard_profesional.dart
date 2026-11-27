import 'package:flutter/material.dart';

import '../../domain/entities/area_vida.dart';
import '../../domain/entities/prioridad.dart';
import '../../domain/entities/perfil_uso.dart';
import '../../domain/entities/usuario.dart';
import '../utils/formato.dart';
import '../utils/navegacion.dart';
import '../viewmodels/tareas_view_model.dart';
import '../widgets/avance_de_hoy.dart';
import '../widgets/encabezado_inicio.dart';
import '../widgets/metrica.dart';
import '../widgets/tarjeta_tarea.dart';

/// Dashboard del perfil Profesional: agenda de trabajo y finanzas.
class DashboardProfesional extends StatelessWidget {
  final Usuario usuario;
  final TareasViewModel tareas;

  const DashboardProfesional({
    super.key,
    required this.usuario,
    required this.tareas,
  });

  @override
  Widget build(BuildContext context) {
    final resumen = tareas.resumen(usuario.nombre);
    final ahora = tareas.ahora;
    final agenda = tareas.proximas(
      areas: PerfilUso.profesional.areasFoco.toSet(),
    );
    final alta = tareas.pendientes
        .where((t) => t.prioridad == Prioridad.alta)
        .length;

    return ListView(
      key: const Key('dashboard_profesional'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
      children: [
        EncabezadoInicio(
          nombre: usuario.nombre,
          subtitulo: 'Hoy tienes ${Formato.pendientes(resumen.pendientesHoy)}',
          etiquetaRol: 'PERFIL PROFESIONAL',
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Metrica(valor: '$alta', etiqueta: 'Alta prioridad'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Metrica(
                valor: '${tareas.pendientesEn(AreaVida.trabajo)}',
                etiqueta: 'Pendientes en Trabajo',
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const TituloSeccion('Tu agenda'),
        if (agenda.isEmpty)
          const EstadoVacio(
            'Sin pendientes de trabajo ni finanzas. ¡Buen ritmo!',
          )
        else
          for (final t in agenda) ...[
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
