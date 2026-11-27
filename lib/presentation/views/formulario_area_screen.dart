import 'package:flutter/material.dart';

import '../../domain/entities/area_vida.dart';
import '../../domain/validaciones.dart';
import '../theme/colores.dart';
import '../viewmodels/tareas_view_model.dart';
import '../widgets/campo_texto.dart';
import '../widgets/dialogos.dart';

/// Formulario de área: crear una nueva o editar una existente (nombre y
/// color). Al editar permite archivarla (conserva tareas hechas e historial)
/// o eliminarla (solo si no tiene tareas), siempre con confirmación.
///
/// Se cierra devolviendo 'archivada' o 'eliminada' cuando el área sale de
/// Mis áreas, para que el detalle del área que quedó debajo también se cierre.
class FormularioAreaScreen extends StatefulWidget {
  final TareasViewModel tareas;
  final AreaVida? area;

  const FormularioAreaScreen({super.key, required this.tareas, this.area});

  @override
  State<FormularioAreaScreen> createState() => _FormularioAreaScreenState();
}

class _FormularioAreaScreenState extends State<FormularioAreaScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nombre = TextEditingController(
    text: widget.area?.nombre ?? '',
  );
  late int _color = widget.area?.colorTema ?? _colorSugerido();
  bool _guardando = false;

  bool get _editando => widget.area != null;

  int _colorSugerido() {
    final usados = {for (final a in widget.tareas.areas) a.colorTema};
    return AreaVida.paleta.firstWhere(
      (c) => !usados.contains(c),
      orElse: () => AreaVida.paleta.first,
    );
  }

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  String? _validarNombre(String? v) => Validaciones.nombreArea(
    v,
    existentes: [
      for (final a in widget.tareas.areas)
        if (a.id != widget.area?.id) a.nombre,
    ],
  );

  Future<void> _guardar() async {
    if (_guardando || !_form.currentState!.validate()) return;
    setState(() => _guardando = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final error = _editando
        ? await widget.tareas.editarArea(
            widget.area!.id,
            nombre: _nombre.text,
            color: _color,
          )
        : await widget.tareas.crearArea(nombre: _nombre.text, color: _color);
    if (error != null) {
      if (mounted) setState(() => _guardando = false);
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(_editando ? 'Área actualizada' : 'Área creada')),
    );
  }

  Future<void> _archivarORestaurar() async {
    final area = widget.area!;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (area.archivada) {
      final error = await widget.tareas.restaurarArea(area.id);
      if (error != null) {
        messenger.showSnackBar(SnackBar(content: Text(error)));
        return;
      }
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Área restaurada')));
      return;
    }
    final ok = await confirmarAccion(
      context,
      titulo: '¿Archivar «${area.nombre}»?',
      mensaje:
          'El área se ocultará, pero sus tareas hechas y su historial '
          'se conservan. Podrás restaurarla cuando quieras.',
      confirmar: 'Archivar',
      destructiva: false,
    );
    if (!ok) return;
    final error = await widget.tareas.archivarArea(area.id);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    navigator.pop('archivada');
    messenger.showSnackBar(const SnackBar(content: Text('Área archivada')));
  }

  Future<void> _eliminar() async {
    final area = widget.area!;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmarAccion(
      context,
      titulo: '¿Eliminar «${area.nombre}»?',
      mensaje:
          'El área se eliminará para siempre. Esta acción no se puede '
          'deshacer.',
    );
    if (!ok) return;
    final error = await widget.tareas.borrarArea(area.id);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    navigator.pop('eliminada');
    messenger.showSnackBar(const SnackBar(content: Text('Área eliminada')));
  }

  @override
  Widget build(BuildContext context) {
    final area = widget.area;
    final tieneTareas = area != null && widget.tareas.totalTareasEn(area) > 0;
    return Scaffold(
      backgroundColor: Colores.blanco,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      key: const Key('boton_cancelar_area'),
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: Colores.textoSuave,
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      key: const Key('boton_guardar_area'),
                      onPressed: _guardar,
                      style: TextButton.styleFrom(
                        foregroundColor: Colores.coral,
                        padding: EdgeInsets.zero,
                        textStyle: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      child: Text(_editando ? 'Guardar' : 'Crear'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _editando ? 'Editar área' : 'Nueva área',
                  style: const TextStyle(
                    color: Colores.marino,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Agrupa tus tareas con un nombre y un color',
                  style: TextStyle(color: Colores.textoSuave, fontSize: 14),
                ),
                const SizedBox(height: 20),
                CampoTexto(
                  key: const Key('campo_nombre_area'),
                  controller: _nombre,
                  etiqueta: 'Nombre',
                  pista: 'Por ejemplo: Salud',
                  validator: _validarNombre,
                  accion: TextInputAction.done,
                  onSubmitted: (_) => _guardar(),
                ),
                const SizedBox(height: 20),
                const Text(
                  'COLOR',
                  style: TextStyle(
                    color: Colores.textoSuave,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (var i = 0; i < AreaVida.paleta.length; i++)
                      GestureDetector(
                        key: Key('color_$i'),
                        onTap: () =>
                            setState(() => _color = AreaVida.paleta[i]),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Color(AreaVida.paleta[i]),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _color == AreaVida.paleta[i]
                                  ? Colores.marino
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: _color == AreaVida.paleta[i]
                              ? const Icon(
                                  Icons.check,
                                  color: Colores.blanco,
                                  size: 20,
                                )
                              : null,
                        ),
                      ),
                  ],
                ),
                if (area != null) ...[
                  const SizedBox(height: 28),
                  const Divider(color: Color(0xFFE3E9F0)),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const Key('boton_archivar_area'),
                    onPressed: _archivarORestaurar,
                    icon: Icon(
                      area.archivada
                          ? Icons.unarchive_outlined
                          : Icons.archive_outlined,
                      size: 20,
                    ),
                    label: Text(
                      area.archivada ? 'Restaurar área' : 'Archivar área',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colores.marino,
                      side: const BorderSide(color: Color(0xFFD5DEE8)),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Archivar no borra las tareas hechas ni su historial.',
                    style: TextStyle(color: Colores.textoSuave, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  if (!tieneTareas)
                    TextButton.icon(
                      key: const Key('boton_eliminar_area'),
                      onPressed: _eliminar,
                      icon: const Icon(Icons.delete_outline, size: 20),
                      label: const Text('Eliminar área'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFC4442B),
                        minimumSize: const Size.fromHeight(44),
                      ),
                    )
                  else
                    const Text(
                      'Esta área tiene tareas, así que solo se puede '
                      'archivar.',
                      key: Key('nota_area_con_tareas'),
                      style: TextStyle(color: Colores.textoSuave, fontSize: 12),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
