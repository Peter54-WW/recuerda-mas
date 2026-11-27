import 'package:flutter/material.dart';

import '../../domain/entities/area_vida.dart';
import '../../domain/entities/perfil_uso.dart';
import '../../domain/entities/usuario.dart';
import '../utils/formato.dart';
import '../utils/navegacion.dart';
import '../viewmodels/tareas_view_model.dart';
import '../widgets/avance_de_hoy.dart';
import '../widgets/encabezado_inicio.dart';
import '../widgets/metrica.dart';
import '../widgets/tarjeta_tarea.dart';

/// Dashboard del perfil Personal: hogar y finanzas del día a día.
class DashboardPersonal extends StatelessWidget {
  final Usuario usuario;
  final TareasViewModel tareas;

  const DashboardPersonal({
    super.key,
    required this.usuario,
    required this.tareas,
  });

  @override
  Widget build(BuildContext context) {
    final resumen = tareas.resumen(usuario.nombre);
    final ahora = tareas.ahora;
    final enCasa = tareas.proximas(areas: PerfilUso.personal.areasFoco.toSet());

    return ListView(
      key: const Key('dashboard_personal'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
      children: [
        EncabezadoInicio(
          nombre: usuario.nombre,
          subtitulo: 'Hoy tienes ${Formato.pendientes(resumen.pendientesHoy)}',
          etiquetaRol: 'PERFIL PERSONAL',
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Metrica(
                valor: '${tareas.pendientesEn(AreaVida.hogar)}',
                etiqueta: 'En el hogar',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Metrica(
                valor: '${tareas.pendientesEn(AreaVida.finanzas)}',
                etiqueta: 'En finanzas',
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const TituloSeccion('Casa y cuentas'),
        if (enCasa.isEmpty)
          const EstadoVacio('Todo en orden en casa y en tus cuentas.')
        else
          for (final t in enCasa) ...[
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
