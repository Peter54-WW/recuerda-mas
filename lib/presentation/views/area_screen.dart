import 'package:flutter/material.dart';

import '../../domain/entities/area_vida.dart';
import '../../domain/entities/tarea.dart';
import '../theme/colores.dart';
import '../utils/formato.dart';
import '../utils/navegacion.dart';
import '../viewmodels/tareas_view_model.dart';
import '../widgets/boton_volver.dart';
import '../widgets/metrica.dart';

/// Pantalla 07 · Dentro de un área.
class AreaScreen extends StatelessWidget {
  final TareasViewModel tareas;
  final AreaVida area;

  const AreaScreen({super.key, required this.tareas, required this.area});

  Future<void> _editar(BuildContext context, AreaVida actual) async {
    final navigator = Navigator.of(context);
    final resultado = await abrirFormularioArea(context, tareas, area: actual);
    if (resultado == 'archivada' || resultado == 'eliminada') navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colores.blanco,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: tareas,
          builder: (context, _) {
            final area = tareas.areaDe(this.area);
            final lista = tareas.deArea(area);
            final hechas = lista.where((t) => t.hecha).length;
            final fraccion = lista.isEmpty ? 0.0 : hechas / lista.length;
            final semana = tareas.hechasEstaSemanaEn(area);
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                Row(
                  children: [
                    const Expanded(child: BotonVolver('Mis áreas')),
                    if (tareas.puedeGestionarAreas)
                      TextButton.icon(
                        key: const Key('area_editar'),
                        onPressed: () => _editar(context, area),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Editar'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colores.coral,
                          padding: EdgeInsets.zero,
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  key: const Key('area_cabecera'),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Color(area.colorTema),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        area.nombre,
                        style: const TextStyle(
                          color: Colores.blanco,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${Formato.pendientes(tareas.pendientesEn(area))} · '
                        '${semana == 1 ? '1 hecha' : '$semana hechas'} '
                        'esta semana',
                        style: const TextStyle(
                          color: Colores.blanco,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: fraccion,
                          minHeight: 6,
                          backgroundColor: Colores.blanco.withValues(
                            alpha: 0.35,
                          ),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colores.blanco,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (lista.isEmpty)
                  const EstadoVacio('Aún no hay tareas en esta área.')
                else
                  for (final t in lista)
                    _FilaAreaTarea(
                      tarea: t,
                      cuando: Formato.cuando(t, tareas.ahora),
                      editable: tareas.puedeEditar,
                      onToggle: () => tareas.alternarHecha(t.id),
                      onTap: () => abrirDetalleTarea(context, tareas, t.id),
                    ),
                if (tareas.puedeEditar) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    key: const Key('area_agregar_tarea'),
                    onPressed: () =>
                        abrirCrearTarea(context, tareas, area: area),
                    style: TextButton.styleFrom(
                      foregroundColor: Colores.marino,
                      backgroundColor: Colores.superficie,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    child: Text('Agregar tarea a ${area.nombre}'),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FilaAreaTarea extends StatelessWidget {
  final Tarea tarea;
  final String cuando;
  final bool editable;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const _FilaAreaTarea({
    required this.tarea,
    required this.cuando,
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
                      cuando,
                      style: const TextStyle(
                        color: Colores.textoSuave,
                        fontSize: 12,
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
