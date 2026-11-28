import 'package:flutter/material.dart';

import '../../domain/entities/area_vida.dart';
import '../../domain/entities/paso.dart';
import '../../domain/entities/prioridad.dart';
import '../../domain/entities/tarea.dart';
import '../../domain/validaciones.dart';
import '../theme/colores.dart';
import '../utils/formato.dart';
import '../viewmodels/tareas_view_model.dart';
import '../widgets/campo_texto.dart';
import '../widgets/chip_opcion.dart';
import '../widgets/dialogos.dart';

/// Pantalla 05 · Crear tarea y formulario de edición.
///
/// Con [tarea] nula crea una tarea nueva; con una tarea existente la edita y
/// ofrece archivarla o eliminarla (con confirmación). Al archivar o eliminar
/// se cierra devolviendo 'archivada' o 'eliminada', para que el detalle que
/// quedó debajo también se cierre.
class FormularioTareaScreen extends StatefulWidget {
  final TareasViewModel tareas;
  final Tarea? tarea;
  final AreaVida? areaInicial;

  const FormularioTareaScreen({
    super.key,
    required this.tareas,
    this.tarea,
    this.areaInicial,
  });

  @override
  State<FormularioTareaScreen> createState() => _FormularioTareaScreenState();
}

class _FormularioTareaScreenState extends State<FormularioTareaScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _titulo = TextEditingController(
    text: widget.tarea?.titulo ?? '',
  );
  late final TextEditingController _nota = TextEditingController(
    text: widget.tarea?.nota ?? '',
  );
  final _nuevoPaso = TextEditingController();
  late AreaVida _area =
      widget.tarea?.area ??
      widget.areaInicial ??
      (widget.tareas.areasActivas.isNotEmpty
          ? widget.tareas.areasActivas.first
          : AreaVida.trabajo);
  late DateTime _fecha = widget.tarea?.fecha ?? _soloFecha(widget.tareas.ahora);
  late int? _minutos = widget.tarea == null ? 9 * 60 : widget.tarea!.minutos;
  late DateTime? _vence = widget.tarea?.venceEn;
  late Prioridad _prioridad = widget.tarea?.prioridad ?? Prioridad.media;
  late List<Paso> _pasos = [...?widget.tarea?.pasos];
  bool _guardando = false;
  String? _errorFecha;
  String? _errorPaso;

  bool get _editando => widget.tarea != null;

  static DateTime _soloFecha(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void dispose() {
    _titulo.dispose();
    _nota.dispose();
    _nuevoPaso.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = _soloFecha(widget.tareas.ahora);
    final original = widget.tarea?.fecha;
    // Una tarea vencida puede conservar su fecha, así que el calendario
    // empieza en ella; para tareas nuevas, en hoy.
    final primera = (original != null && _soloFecha(original).isBefore(hoy))
        ? _soloFecha(original)
        : hoy;
    final ultima = DateTime(hoy.year + 2, hoy.month, hoy.day);
    var inicial = _fecha;
    if (inicial.isBefore(primera)) inicial = primera;
    if (inicial.isAfter(ultima)) inicial = ultima;
    final elegida = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: primera,
      lastDate: ultima,
    );
    if (elegida != null) {
      setState(() {
        _fecha = _soloFecha(elegida);
        _errorFecha = null;
      });
    }
  }

  Future<void> _elegirHora() async {
    final actual = _minutos ?? 9 * 60;
    final elegida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: actual ~/ 60, minute: actual % 60),
    );
    if (elegida != null) {
      setState(() => _minutos = elegida.hour * 60 + elegida.minute);
    }
  }

  /// Propone como fecha límite una hora después del inicio de la tarea.
  void _agregarVencimiento() {
    final inicio = (_minutos ?? 9 * 60) + 60;
    setState(() {
      _vence = DateTime(
        _fecha.year,
        _fecha.month,
        _fecha.day,
        0,
        inicio.clamp(0, 24 * 60 - 1),
      );
    });
  }

  Future<void> _elegirFechaVencimiento() async {
    final actual = _vence!;
    final hoy = _soloFecha(widget.tareas.ahora);
    final primera = _soloFecha(actual).isBefore(hoy) ? _soloFecha(actual) : hoy;
    final elegida = await showDatePicker(
      context: context,
      initialDate: _soloFecha(actual),
      firstDate: primera,
      lastDate: DateTime(hoy.year + 2, hoy.month, hoy.day),
    );
    if (elegida != null) {
      setState(() {
        _vence = DateTime(
          elegida.year,
          elegida.month,
          elegida.day,
          actual.hour,
          actual.minute,
        );
      });
    }
  }

  Future<void> _elegirHoraVencimiento() async {
    final actual = _vence!;
    final elegida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: actual.hour, minute: actual.minute),
    );
    if (elegida != null) {
      setState(() {
        _vence = DateTime(
          actual.year,
          actual.month,
          actual.day,
          elegida.hour,
          elegida.minute,
        );
      });
    }
  }

  void _agregarPaso() {
    final texto = _nuevoPaso.text;
    if (texto.trim().isEmpty) {
      setState(() => _errorPaso = null);
      return;
    }
    final error = Validaciones.paso(texto);
    if (error != null) {
      setState(() => _errorPaso = error);
      return;
    }
    setState(() {
      _pasos = [..._pasos, Paso(titulo: texto.trim())];
      _nuevoPaso.clear();
      _errorPaso = null;
    });
  }

  Future<void> _editarPaso(int i) async {
    final texto = await pedirTexto(
      context,
      titulo: 'Editar paso',
      etiqueta: 'Paso',
      inicial: _pasos[i].titulo,
      validator: Validaciones.paso,
    );
    if (texto == null || !mounted) return;
    setState(() {
      _pasos = [..._pasos]..[i] = Paso(titulo: texto, hecho: _pasos[i].hecho);
    });
  }

  Future<void> _quitarPaso(int i) async {
    final ok = await confirmarAccion(
      context,
      titulo: '¿Eliminar este paso?',
      mensaje: '«${_pasos[i].titulo}» se quitará de la tarea.',
    );
    if (!ok || !mounted) return;
    setState(() => _pasos = [..._pasos]..removeAt(i));
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    // Si quedó un paso escrito sin agregar, se agrega antes de guardar.
    if (_nuevoPaso.text.trim().isNotEmpty) _agregarPaso();
    if (_errorPaso != null) return;
    final formularioValido = _form.currentState!.validate();
    final errorFecha = Validaciones.fechaTarea(
      _fecha,
      hoy: widget.tareas.ahora,
      original: widget.tarea?.fecha,
    );
    setState(() => _errorFecha = errorFecha);
    if (!formularioValido || errorFecha != null) return;

    setState(() => _guardando = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final String? error;
    if (_editando) {
      error = await widget.tareas.editar(
        widget.tarea!.id,
        titulo: _titulo.text,
        area: _area,
        fecha: _fecha,
        minutos: _minutos,
        venceEn: _vence,
        prioridad: _prioridad,
        nota: _nota.text,
        pasos: _pasos,
      );
    } else {
      error = await widget.tareas.crear(
        titulo: _titulo.text,
        area: _area,
        fecha: _fecha,
        minutos: _minutos,
        venceEn: _vence,
        prioridad: _prioridad,
        nota: _nota.text,
        pasos: _pasos,
      );
    }
    if (error != null) {
      if (mounted) setState(() => _guardando = false);
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(_editando ? 'Cambios guardados' : 'Tarea guardada'),
      ),
    );
  }

  Future<void> _archivarORestaurar() async {
    final tarea = widget.tarea!;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (tarea.archivada) {
      await widget.tareas.restaurar(tarea.id);
      navigator.pop('restaurada');
      messenger.showSnackBar(const SnackBar(content: Text('Tarea restaurada')));
      return;
    }
    final ok = await confirmarAccion(
      context,
      titulo: '¿Archivar esta tarea?',
      mensaje:
          'Saldrá de tus listas, pero conserva su historial. Podrás '
          'restaurarla desde el filtro «Archivadas».',
      confirmar: 'Archivar',
      destructiva: false,
    );
    if (!ok) return;
    await widget.tareas.archivar(tarea.id);
    navigator.pop('archivada');
    messenger.showSnackBar(const SnackBar(content: Text('Tarea archivada')));
  }

  Future<void> _eliminar() async {
    final tarea = widget.tarea!;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmarAccion(
      context,
      titulo: '¿Eliminar esta tarea?',
      mensaje:
          '«${tarea.titulo}» se eliminará para siempre. Esta acción no '
          'se puede deshacer.',
    );
    if (!ok) return;
    final error = await widget.tareas.borrar(tarea.id);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    navigator.pop('eliminada');
    messenger.showSnackBar(const SnackBar(content: Text('Tarea eliminada')));
  }

  @override
  Widget build(BuildContext context) {
    final ahora = widget.tareas.ahora;
    final areas = [...widget.tareas.areasActivas];
    // Si la tarea está en un área archivada, se sigue mostrando para no
    // cambiarla sin querer.
    if (!areas.contains(_area)) areas.add(widget.tareas.areaDe(_area));
    final tarea = widget.tarea;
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
                      key: const Key('boton_cancelar_tarea'),
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: Colores.textoSuave,
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      key: const Key('boton_guardar_tarea'),
                      onPressed: _guardar,
                      style: TextButton.styleFrom(
                        foregroundColor: Colores.coral,
                        padding: EdgeInsets.zero,
                        textStyle: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      child: const Text('Guardar'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _editando ? 'Editar tarea' : 'Nueva tarea',
                  style: const TextStyle(
                    color: Colores.marino,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _editando
                      ? 'Cambia lo que necesites y guarda'
                      : 'Elige un área para no perderla de vista',
                  style: const TextStyle(
                    color: Colores.textoSuave,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                CampoTexto(
                  key: const Key('campo_titulo_tarea'),
                  controller: _titulo,
                  etiqueta: 'Tarea',
                  pista: '¿Qué necesitas hacer?',
                  validator: Validaciones.tituloTarea,
                ),
                const SizedBox(height: 14),
                CampoTexto(
                  key: const Key('campo_nota_tarea'),
                  controller: _nota,
                  etiqueta: 'Nota (opcional)',
                  maxLines: 3,
                  validator: Validaciones.notaTarea,
                ),
                const SizedBox(height: 20),
                const _Etiqueta('ÁREA'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final a in areas)
                      ChipOpcion(
                        key: Key('area_${a.id}'),
                        texto: a.archivada
                            ? '${a.nombre} (archivada)'
                            : a.nombre,
                        seleccionado: _area == a,
                        color: Color(a.colorTema),
                        onTap: () => setState(() => _area = a),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _CajaValor(
                        key: const Key('caja_fecha'),
                        etiqueta: 'FECHA',
                        valor: Formato.fechaCorta(_fecha, ahora),
                        onTap: _elegirFecha,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CajaValor(
                        key: const Key('caja_hora'),
                        etiqueta: 'HORA',
                        valor: _minutos == null
                            ? 'Sin hora'
                            : Formato.hora(_minutos!),
                        onTap: _elegirHora,
                      ),
                    ),
                  ],
                ),
                if (_errorFecha != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _errorFecha!,
                      key: const Key('error_fecha'),
                      style: const TextStyle(
                        color: Color(0xFFC4442B),
                        fontSize: 12,
                      ),
                    ),
                  ),
                if (_minutos != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      key: const Key('boton_sin_hora'),
                      onPressed: () => setState(() => _minutos = null),
                      style: TextButton.styleFrom(
                        foregroundColor: Colores.textoSuave,
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text('Quitar la hora'),
                    ),
                  ),
                const SizedBox(height: 14),
                const _Etiqueta('FECHA LÍMITE (OPCIONAL)'),
                if (_vence == null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      key: const Key('boton_agregar_vencimiento'),
                      onPressed: _agregarVencimiento,
                      icon: const Icon(Icons.event_busy_outlined, size: 18),
                      label: const Text('Agregar fecha límite'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colores.marino,
                      ),
                    ),
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: _CajaValor(
                          key: const Key('caja_vence_fecha'),
                          etiqueta: 'VENCE EL',
                          valor: Formato.fechaCorta(_vence!, ahora),
                          onTap: _elegirFechaVencimiento,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _CajaValor(
                          key: const Key('caja_vence_hora'),
                          etiqueta: 'A LAS',
                          valor: Formato.hora(
                            _vence!.hour * 60 + _vence!.minute,
                          ),
                          onTap: _elegirHoraVencimiento,
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'Te avisamos 15 minutos antes y cuando se venza.',
                      style: TextStyle(color: Colores.textoSuave, fontSize: 12),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      key: const Key('boton_quitar_vencimiento'),
                      onPressed: () => setState(() => _vence = null),
                      style: TextButton.styleFrom(
                        foregroundColor: Colores.textoSuave,
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text('Quitar fecha límite'),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                const _Etiqueta('PRIORIDAD'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final p in Prioridad.values)
                      ChipOpcion(
                        key: Key('prioridad_${p.name}'),
                        texto: p.nombre,
                        seleccionado: _prioridad == p,
                        onTap: () => setState(() => _prioridad = p),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                const _Etiqueta('PASOS'),
                for (var i = 0; i < _pasos.length; i++)
                  Row(
                    key: Key('form_paso_$i'),
                    children: [
                      Icon(
                        _pasos[i].hecho
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        size: 20,
                        color: _pasos[i].hecho
                            ? Colores.verdeAzulado
                            : const Color(0xFFB8C5D3),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _pasos[i].titulo,
                          style: const TextStyle(
                            color: Colores.marino,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        key: Key('form_paso_editar_$i'),
                        tooltip: 'Editar paso',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        color: Colores.textoSuave,
                        onPressed: () => _editarPaso(i),
                      ),
                      IconButton(
                        key: Key('form_paso_quitar_$i'),
                        tooltip: 'Eliminar paso',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close, size: 18),
                        color: Colores.textoSuave,
                        onPressed: () => _quitarPaso(i),
                      ),
                    ],
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CampoTexto(
                        key: const Key('campo_nuevo_paso'),
                        controller: _nuevoPaso,
                        etiqueta: 'Agregar un paso',
                        accion: TextInputAction.done,
                        onSubmitted: (_) => _agregarPaso(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: IconButton.filled(
                        key: const Key('boton_agregar_paso'),
                        tooltip: 'Agregar paso',
                        onPressed: _agregarPaso,
                        style: IconButton.styleFrom(
                          backgroundColor: Colores.marino,
                          foregroundColor: Colores.blanco,
                        ),
                        icon: const Icon(Icons.add),
                      ),
                    ),
                  ],
                ),
                if (_errorPaso != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _errorPaso!,
                      key: const Key('error_paso'),
                      style: const TextStyle(
                        color: Color(0xFFC4442B),
                        fontSize: 12,
                      ),
                    ),
                  ),
                if (tarea != null) ...[
                  const SizedBox(height: 28),
                  const Divider(color: Color(0xFFE3E9F0)),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const Key('boton_archivar_tarea'),
                    onPressed: _archivarORestaurar,
                    icon: Icon(
                      tarea.archivada
                          ? Icons.unarchive_outlined
                          : Icons.archive_outlined,
                      size: 20,
                    ),
                    label: Text(
                      tarea.archivada ? 'Restaurar tarea' : 'Archivar tarea',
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
                  const SizedBox(height: 8),
                  if (tarea.sePuedeEliminar)
                    TextButton.icon(
                      key: const Key('boton_eliminar_tarea'),
                      onPressed: _eliminar,
                      icon: const Icon(Icons.delete_outline, size: 20),
                      label: const Text('Eliminar tarea'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFC4442B),
                        minimumSize: const Size.fromHeight(44),
                      ),
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        'Las tareas hechas o con sesiones de enfoque solo se '
                        'archivan, para conservar tu historial.',
                        key: Key('nota_solo_archivar'),
                        style: TextStyle(
                          color: Colores.textoSuave,
                          fontSize: 12,
                        ),
                      ),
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

class _Etiqueta extends StatelessWidget {
  final String texto;

  const _Etiqueta(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        texto,
        style: const TextStyle(
          color: Colores.textoSuave,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _CajaValor extends StatelessWidget {
  final String etiqueta;
  final String valor;
  final VoidCallback onTap;

  const _CajaValor({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colores.superficie,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                etiqueta,
                style: const TextStyle(
                  color: Colores.textoSuave,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                valor,
                style: const TextStyle(
                  color: Colores.marino,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
