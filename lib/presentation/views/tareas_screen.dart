import 'package:flutter/material.dart';

import '../../domain/entities/tarea.dart';
import '../theme/colores.dart';
import '../utils/formato.dart';
import '../utils/navegacion.dart';
import '../viewmodels/tareas_view_model.dart';
import '../widgets/chip_opcion.dart';
import '../widgets/metrica.dart';

/// Pantalla 03 · Lista de tareas.
class TareasScreen extends StatelessWidget {
  final TareasViewModel tareas;

  const TareasScreen({super.key, required this.tareas});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tareas,
      builder: (context, _) {
        final lista = tareas.visibles;
        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tareas',
                        style: TextStyle(
                          color: Colores.marino,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${Formato.pendientes(tareas.pendientesTotal)} en total',
                        style: const TextStyle(
                          color: Colores.textoSuave,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('boton_semana'),
                  tooltip: 'Vista de semana',
                  onPressed: () => abrirSemana(context, tareas),
                  icon: const Icon(Icons.calendar_month_outlined),
                  color: Colores.marino,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in FiltroTareas.values)
                  ChipOpcion(
                    key: Key('filtro_${f.name}'),
                    texto: f.nombre,
                    seleccionado: tareas.filtro == f,
                    onTap: () => tareas.cambiarFiltro(f),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (lista.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: EstadoVacio('No hay tareas en esta vista.'),
              )
            else
              for (final t in lista)
                _FilaTarea(
                  tarea: t,
                  editable: tareas.puedeEditar,
                  onToggle: () => tareas.alternarHecha(t.id),
                  onTap: () => abrirDetalleTarea(context, tareas, t.id),
                ),
          ],
        );
      },
    );
  }
}

class _FilaTarea extends StatelessWidget {
  final Tarea tarea;
  final bool editable;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const _FilaTarea({
    required this.tarea,
    required this.editable,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE3E9F0))),
      ),
      child: Row(
        children: [
          Checkbox(
            value: tarea.hecha,
            onChanged: editable ? (_) => onToggle() : null,
            activeColor: Colores.verdeAzulado,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
            side: const BorderSide(color: Color(0xFFB8C5D3), width: 1.5),
          ),
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tarea.titulo,
                            style: TextStyle(
                              color: tarea.hecha
                                  ? Colores.textoSuave
                                  : Colores.marino,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              decoration: tarea.hecha
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            Formato.filaLista(tarea),
                            style: const TextStyle(
                              color: Colores.textoSuave,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 9,
                      height: 9,
                      margin: const EdgeInsets.only(left: 8, right: 4),
                      decoration: BoxDecoration(
                        color: Color(tarea.area.colorTema),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
