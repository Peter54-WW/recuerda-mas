import 'package:flutter/material.dart';

import '../../domain/entities/progreso.dart';
import '../theme/colores.dart';
import '../utils/formato.dart';
import '../utils/navegacion.dart';
import '../viewmodels/tareas_view_model.dart';
import '../widgets/boton_volver.dart';
import '../widgets/metrica.dart';

/// Pantalla 10 · Progreso de la semana.
class ProgresoScreen extends StatelessWidget {
  final TareasViewModel tareas;
  final String nombre;

  const ProgresoScreen({super.key, required this.tareas, required this.nombre});

  static String saludo(Progreso p) {
    if (p.considerados == 0) return 'Empieza tu semana';
    if (p.porcentaje >= 80) return 'Vas muy bien';
    if (p.porcentaje >= 50) return 'Vas bien';
    return 'Sigue adelante';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colores.blanco,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: tareas,
          builder: (context, _) {
            final p = tareas.progreso;
            final maximo = p.hechasPorDia.fold<int>(1, (a, b) => b > a ? b : a);
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                const BotonVolver('Perfil'),
                const SizedBox(height: 4),
                Text(
                  '${saludo(p)}, $nombre',
                  style: const TextStyle(
                    color: Colores.marino,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tu semana',
                  style: TextStyle(color: Colores.textoSuave, fontSize: 14),
                ),
                const SizedBox(height: 16),
                Container(
                  key: const Key('progreso_tarjeta'),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 22),
                  decoration: BoxDecoration(
                    color: Colores.marino,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${p.porcentaje}%',
                        style: const TextStyle(
                          color: Colores.ambar,
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.considerados == 0
                            ? 'Aún no hay tareas vencidas esta semana'
                            : '${p.aTiempo} de ${p.considerados} pendientes '
                                  'a tiempo',
                        style: const TextStyle(
                          color: Colores.blanco,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Metrica(
                        valor: '${p.racha}',
                        etiqueta: p.racha == 1
                            ? 'día seguido'
                            : 'días seguidos',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Metrica(
                        valor: Formato.duracion(p.minutosEnfoque),
                        etiqueta: 'tiempo enfocado',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Hechas por día',
                  style: TextStyle(
                    color: Colores.marino,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (p.hechasPorDia[i] > 0)
                                Text(
                                  '${p.hechasPorDia[i]}',
                                  style: const TextStyle(
                                    color: Colores.textoSuave,
                                    fontSize: 11,
                                  ),
                                ),
                              Container(
                                key: Key('barra_$i'),
                                height: p.hechasPorDia[i] == 0
                                    ? 6
                                    : 10 + 70 * p.hechasPorDia[i] / maximo,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: p.areaPorDia[i] == null
                                      ? Colores.superficie
                                      : Color(p.areaPorDia[i]!.colorTema),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                Formato.inicialesDias[i],
                                style: const TextStyle(
                                  color: Colores.textoSuave,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  key: const Key('progreso_historial'),
                  onPressed: () => abrirHistorialEnfoque(context, tareas),
                  icon: const Icon(Icons.history, size: 20),
                  label: const Text('Ver historial de enfoque'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colores.marino,
                    side: const BorderSide(color: Color(0xFFD5DEE8)),
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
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
