import 'package:flutter/material.dart';

import '../../domain/entities/tarea.dart';
import '../theme/colores.dart';
import '../utils/formato.dart';
import '../utils/navegacion.dart';
import '../viewmodels/tareas_view_model.dart';
import '../../domain/validaciones.dart';
import '../widgets/dialogos.dart';

/// Pantalla 04 · Detalle de tarea.
class DetalleTareaScreen extends StatelessWidget {
  final TareasViewModel tareas;
  final String tareaId;

  const DetalleTareaScreen({
    super.key,
    required this.tareas,
    required this.tareaId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colores.blanco,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: tareas,
          builder: (context, _) {
            final tarea = tareas.porId(tareaId);
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Flexible: en pantallas angostas o con letra grande el
                    // texto se acorta en vez de desbordar la fila.
                    Flexible(
                      child: TextButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.chevron_left, size: 20),
                        label: const Text(
                          'Volver a Tareas',
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: Colores.textoSuave,
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (tarea != null && tareas.puedeEditar)
                      TextButton.icon(
                        key: const Key('boton_editar_tarea'),
                        onPressed: () => _editar(context, tarea),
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
                if (tarea == null)
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: Text('Esta tarea ya no existe.'),
                  )
                else
                  ..._contenido(context, tarea),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _editar(BuildContext context, Tarea tarea) async {
    final navigator = Navigator.of(context);
    final resultado = await abrirEditarTarea(context, tareas, tarea);
    // Si se archivó o eliminó desde el formulario, este detalle ya no aplica.
    if (resultado == 'archivada' || resultado == 'eliminada') {
      navigator.pop();
    }
  }

  Future<void> _agregarPaso(BuildContext context, Tarea tarea) async {
    final texto = await pedirTexto(
      context,
      titulo: 'Nuevo paso',
      etiqueta: 'Paso',
      validator: Validaciones.paso,
    );
    if (texto != null) await tareas.agregarPaso(tarea.id, texto);
  }

  Future<void> _editarPaso(BuildContext context, Tarea tarea, int i) async {
    final texto = await pedirTexto(
      context,
      titulo: 'Editar paso',
      etiqueta: 'Paso',
      inicial: tarea.pasos[i].titulo,
      validator: Validaciones.paso,
    );
    if (texto != null) await tareas.editarPaso(tarea.id, i, texto);
  }

  Future<void> _eliminarPaso(BuildContext context, Tarea tarea, int i) async {
    final ok = await confirmarAccion(
      context,
      titulo: '¿Eliminar este paso?',
      mensaje: '«${tarea.pasos[i].titulo}» se quitará de la tarea.',
    );
    if (ok) await tareas.eliminarPaso(tarea.id, i);
  }

  List<Widget> _contenido(BuildContext context, Tarea tarea) {
    final color = Color(tarea.area.colorTema);
    return [
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            tarea.area.nombre,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      if (tarea.archivada) ...[
        const SizedBox(height: 8),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Archivada · no aparece en tus listas',
            key: Key('detalle_archivada'),
            style: TextStyle(color: Colores.textoSuave, fontSize: 12),
          ),
        ),
      ],
      const SizedBox(height: 12),
      Text(
        tarea.titulo,
        style: TextStyle(
          color: Colores.marino,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          decoration: tarea.hecha ? TextDecoration.lineThrough : null,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        Formato.cabeceraDetalle(tarea, tareas.ahora),
        style: const TextStyle(color: Colores.textoSuave, fontSize: 13),
      ),
      if (tarea.venceEn != null || tarea.vencidaEn(tareas.ahora)) ...[
        const SizedBox(height: 6),
        Row(
          key: const Key('detalle_vencimiento'),
          children: [
            Icon(
              Icons.event_busy_outlined,
              size: 16,
              color: tarea.vencidaEn(tareas.ahora)
                  ? const Color(0xFFC4442B)
                  : Colores.textoSuave,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                tarea.venceEn != null
                    ? Formato.vencimiento(tarea.venceEn!, tareas.ahora)
                    : 'Vencida',
                style: TextStyle(
                  color: tarea.vencidaEn(tareas.ahora)
                      ? const Color(0xFFC4442B)
                      : Colores.textoSuave,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
      if (tarea.minutosEnfocados > 0) ...[
        const SizedBox(height: 4),
        Text(
          'Enfocado: ${Formato.duracion(tarea.minutosEnfocados)}',
          key: const Key('detalle_enfocado'),
          style: const TextStyle(color: Colores.verdeAzulado, fontSize: 12),
        ),
      ],
      const SizedBox(height: 18),
      if (tarea.pasos.isNotEmpty || tareas.puedeEditar) ...[
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          decoration: BoxDecoration(
            color: Colores.superficie,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PASOS',
                style: TextStyle(
                  color: Colores.textoSuave,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              for (var i = 0; i < tarea.pasos.length; i++)
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        key: Key('paso_$i'),
                        onTap: tareas.puedeEditar
                            ? () => tareas.alternarPaso(tarea.id, i)
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Icon(
                                tarea.pasos[i].hecho
                                    ? Icons.check_box
                                    : Icons.check_box_outline_blank,
                                size: 22,
                                color: tarea.pasos[i].hecho
                                    ? Colores.verdeAzulado
                                    : const Color(0xFFB8C5D3),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  tarea.pasos[i].titulo,
                                  style: TextStyle(
                                    color: Colores.marino,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    decoration: tarea.pasos[i].hecho
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (tareas.puedeEditar) ...[
                      IconButton(
                        key: Key('paso_editar_$i'),
                        tooltip: 'Editar paso',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        color: Colores.textoSuave,
                        onPressed: () => _editarPaso(context, tarea, i),
                      ),
                      IconButton(
                        key: Key('paso_eliminar_$i'),
                        tooltip: 'Eliminar paso',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close, size: 18),
                        color: Colores.textoSuave,
                        onPressed: () => _eliminarPaso(context, tarea, i),
                      ),
                    ],
                  ],
                ),
              if (tareas.puedeEditar)
                TextButton.icon(
                  key: const Key('boton_agregar_paso_detalle'),
                  onPressed: () => _agregarPaso(context, tarea),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Agregar paso'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colores.marino,
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
      ],
      if (tarea.nota.isNotEmpty) ...[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD5DEE8)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'NOTA',
                style: TextStyle(
                  color: Colores.textoSuave,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                tarea.nota,
                style: const TextStyle(color: Colores.marino, fontSize: 14),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
      ],
      const SizedBox(height: 4),
      if (tareas.puedeEditar && !tarea.hecha && !tarea.archivada) ...[
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            key: const Key('boton_enfoque'),
            onPressed: () => abrirEnfoque(context, tareas, tarea.id),
            icon: const Icon(Icons.timer_outlined, size: 20),
            label: const Text('Iniciar enfoque'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colores.marino,
              side: const BorderSide(color: Color(0xFFD5DEE8)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
      if (tareas.puedeEditar && tarea.archivada)
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            key: const Key('boton_restaurar_tarea'),
            onPressed: () => tareas.restaurar(tarea.id),
            style: FilledButton.styleFrom(
              backgroundColor: Colores.marino,
              foregroundColor: Colores.blanco,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Text('Restaurar tarea'),
          ),
        )
      else if (tareas.puedeEditar)
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            key: const Key('boton_marcar_hecha'),
            onPressed: () => tareas.alternarHecha(tarea.id),
            style: FilledButton.styleFrom(
              backgroundColor: Colores.marino,
              foregroundColor: Colores.blanco,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(
              tarea.hecha ? 'Marcar como pendiente' : 'Marcar como hecha',
            ),
          ),
        ),
    ];
  }
}
