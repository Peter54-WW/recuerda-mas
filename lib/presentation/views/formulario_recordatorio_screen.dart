import 'package:flutter/material.dart';

import '../../domain/entities/preferencias_recordatorios.dart';
import '../theme/colores.dart';
import '../utils/formato.dart';
import '../viewmodels/recordatorios_view_model.dart';
import '../widgets/chip_opcion.dart';
import '../widgets/dialogos.dart';

/// Formulario de recordatorio: crear uno nuevo o editar uno existente (tipo,
/// hora y si está activo). Al editar permite eliminarlo, con confirmación.
class FormularioRecordatorioScreen extends StatefulWidget {
  final RecordatoriosViewModel recordatorios;
  final Recordatorio? recordatorio;

  const FormularioRecordatorioScreen({
    super.key,
    required this.recordatorios,
    this.recordatorio,
  });

  @override
  State<FormularioRecordatorioScreen> createState() =>
      _FormularioRecordatorioScreenState();
}

class _FormularioRecordatorioScreenState
    extends State<FormularioRecordatorioScreen> {
  static const _anticipaciones = [5, 10, 15, 30, 60];

  late TipoRecordatorio _tipo =
      widget.recordatorio?.tipo ?? TipoRecordatorio.resumenManana;
  late int _minutos =
      widget.recordatorio?.minutos ??
      TipoRecordatorio.resumenManana.valorPorDefecto;
  late bool _activo = widget.recordatorio?.activo ?? true;
  bool _guardando = false;
  String? _error;

  bool get _editando => widget.recordatorio != null;

  void _cambiarTipo(TipoRecordatorio nuevo) {
    setState(() {
      // La hora y la anticipación no se pueden mezclar: al pasar de una a
      // otra se propone el valor habitual del nuevo tipo.
      if (nuevo.usaHoraDelDia != _tipo.usaHoraDelDia ||
          (!_editando && nuevo != _tipo)) {
        _minutos = nuevo.valorPorDefecto;
      }
      _tipo = nuevo;
      _error = null;
    });
  }

  Future<void> _elegirHora() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _minutos ~/ 60, minute: _minutos % 60),
    );
    if (t != null) setState(() => _minutos = t.hour * 60 + t.minute);
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    setState(() => _guardando = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final error = await widget.recordatorios.guardar(
      Recordatorio(
        id: widget.recordatorio?.id ?? widget.recordatorios.nuevoId(),
        tipo: _tipo,
        minutos: _minutos,
        activo: _activo,
      ),
    );
    if (error != null) {
      if (mounted) {
        setState(() {
          _guardando = false;
          _error = error;
        });
      }
      return;
    }
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _editando ? 'Recordatorio actualizado' : 'Recordatorio creado',
        ),
      ),
    );
  }

  Future<void> _eliminar() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmarAccion(
      context,
      titulo: '¿Eliminar este recordatorio?',
      mensaje: 'Dejarás de recibir «${_tipo.nombre}» a esa hora.',
    );
    if (!ok) return;
    final error = await widget.recordatorios.eliminar(widget.recordatorio!.id);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Recordatorio eliminado')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = widget.recordatorios.preferencias;
    final enSilencio = _tipo.usaHoraDelDia && prefs.enSilencio(_minutos);
    return Scaffold(
      backgroundColor: Colores.blanco,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    key: const Key('boton_cancelar_recordatorio'),
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: Colores.textoSuave,
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('Cancelar'),
                  ),
                  TextButton(
                    key: const Key('boton_guardar_recordatorio'),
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
                _editando ? 'Editar recordatorio' : 'Nuevo recordatorio',
                style: const TextStyle(
                  color: Colores.marino,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              const _Etiqueta('TIPO'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in TipoRecordatorio.values)
                    ChipOpcion(
                      key: Key('tipo_${t.name}'),
                      texto: t.nombre,
                      seleccionado: _tipo == t,
                      onTap: () => _cambiarTipo(t),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              if (_tipo.usaHoraDelDia) ...[
                const _Etiqueta('HORA'),
                Material(
                  color: Colores.superficie,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    key: const Key('recordatorio_hora'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: _elegirHora,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule, color: Colores.marino),
                          const SizedBox(width: 10),
                          Text(
                            Formato.hora(_minutos),
                            style: const TextStyle(
                              color: Colores.marino,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (enSilencio)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'Esa hora cae en tu horario sin avisos: no sonaría. '
                      'Puedes cambiar la hora o el horario sin avisos.',
                      key: Key('aviso_silencio'),
                      style: TextStyle(color: Color(0xFF9A6B00), fontSize: 12),
                    ),
                  ),
              ] else ...[
                const _Etiqueta('AVISAR CON ANTICIPACIÓN'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in _anticipaciones)
                      ChipOpcion(
                        key: Key('antes_$m'),
                        texto: '$m min',
                        seleccionado: _minutos == m,
                        onTap: () => setState(() {
                          _minutos = m;
                          _error = null;
                        }),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              SwitchListTile(
                key: const Key('recordatorio_activo'),
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Activo',
                  style: TextStyle(
                    color: Colores.marino,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                value: _activo,
                activeTrackColor: Colores.verdeAzulado,
                onChanged: (v) => setState(() => _activo = v),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _error!,
                    key: const Key('error_recordatorio'),
                    style: const TextStyle(
                      color: Color(0xFFC4442B),
                      fontSize: 12,
                    ),
                  ),
                ),
              if (_editando) ...[
                const SizedBox(height: 24),
                const Divider(color: Color(0xFFE3E9F0)),
                TextButton.icon(
                  key: const Key('boton_eliminar_recordatorio'),
                  onPressed: _eliminar,
                  icon: const Icon(Icons.delete_outline, size: 20),
                  label: const Text('Eliminar recordatorio'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFC4442B),
                    minimumSize: const Size.fromHeight(44),
                  ),
                ),
              ],
            ],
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
