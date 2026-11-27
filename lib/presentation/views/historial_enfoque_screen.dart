import 'package:flutter/material.dart';

import '../../domain/entities/historial_enfoque.dart';
import '../theme/colores.dart';
import '../utils/formato.dart';
import '../viewmodels/tareas_view_model.dart';
import '../widgets/boton_volver.dart';
import '../widgets/metrica.dart';

/// Historial de sesiones de Modo enfoque: totales y la lista de sesiones
/// (tarea, día, hora de inicio y término, duración), de la más reciente a la
/// más antigua. Incluye las tareas archivadas.
class HistorialEnfoqueScreen extends StatelessWidget {
  final TareasViewModel tareas;

  const HistorialEnfoqueScreen({super.key, required this.tareas});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colores.blanco,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: tareas,
          builder: (context, _) {
            final h = tareas.historialEnfoque;
            final ahora = tareas.ahora;
            final filas = <Widget>[];
            String? diaActual;
            for (final s in h.sesiones) {
              final dia = Formato.diaLargo(s.sesion.fin, ahora);
              if (dia != diaActual) {
                diaActual = dia;
                filas.add(
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 6),
                    child: Text(
                      dia.toUpperCase(),
                      style: const TextStyle(
                        color: Colores.textoSuave,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                );
              }
              filas.add(_FilaSesion(sesion: s));
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                const BotonVolver('Progreso'),
                const SizedBox(height: 4),
                const Text(
                  'Historial de enfoque',
                  style: TextStyle(
                    color: Colores.marino,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Metrica(
                        valor: Formato.duracion(h.minutosHoy),
                        etiqueta: 'Hoy',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Metrica(
                        valor: Formato.duracion(h.minutosSemana),
                        etiqueta: 'Esta semana',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Metrica(
                        valor: '${h.sesiones.length}',
                        etiqueta: 'Sesiones',
                      ),
                    ),
                  ],
                ),
                if (h.sesiones.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: EstadoVacio(
                      'Aún no tienes sesiones. Abre una tarea y toca '
                      '«Iniciar enfoque».',
                    ),
                  )
                else
                  ...filas,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FilaSesion extends StatelessWidget {
  final SesionDeHistorial sesion;

  const _FilaSesion({required this.sesion});

  @override
  Widget build(BuildContext context) {
    final s = sesion.sesion;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE3E9F0))),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: Color(sesion.area.colorTema),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sesion.tareaTitulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colores.marino,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${sesion.area.nombre} · '
                  '${Formato.rangoHoras(s.inicio, s.fin)}',
                  style: const TextStyle(
                    color: Colores.textoSuave,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${s.minutos} min',
            style: const TextStyle(
              color: Colores.marino,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
