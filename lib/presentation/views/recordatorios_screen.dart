import 'package:flutter/material.dart';

import '../../domain/entities/preferencias_recordatorios.dart';
import '../theme/colores.dart';
import '../utils/formato.dart';
import '../viewmodels/recordatorios_view_model.dart';
import '../utils/navegacion.dart';
import '../widgets/boton_volver.dart';

/// Pantalla 11 · Recordatorios.
class RecordatoriosScreen extends StatelessWidget {
  final RecordatoriosViewModel recordatorios;

  const RecordatoriosScreen({super.key, required this.recordatorios});

  static IconData _icono(TipoRecordatorio t) => switch (t) {
    TipoRecordatorio.resumenManana => Icons.wb_sunny_outlined,
    TipoRecordatorio.antesDeTarea => Icons.schedule,
    TipoRecordatorio.cierreDelDia => Icons.check_circle_outline,
    TipoRecordatorio.resumenSemanal => Icons.event_note_outlined,
  };

  Future<void> _editarSilencio(
    BuildContext context,
    PreferenciasRecordatorios p,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final elegido = await showDialog<(int, int)>(
      context: context,
      builder: (_) =>
          _DialogoSilencio(desde: p.sinAvisosDesde, hasta: p.sinAvisosHasta),
    );
    if (elegido == null) return;
    final error = await recordatorios.cambiarSilencio(elegido.$1, elegido.$2);
    messenger.showSnackBar(
      SnackBar(content: Text(error ?? 'Horario sin avisos guardado')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colores.blanco,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: recordatorios,
          builder: (context, _) {
            final p = recordatorios.preferencias;
            final editable = recordatorios.puedeEditar;
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                const BotonVolver('Perfil'),
                const SizedBox(height: 4),
                const Text(
                  'Recordatorios',
                  style: TextStyle(
                    color: Colores.marino,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Elige cuándo quieres que Recuerda Más te avise',
                  style: TextStyle(color: Colores.textoSuave, fontSize: 14),
                ),
                const SizedBox(height: 14),
                if (!editable)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Tu rol es de solo lectura: no puedes cambiar los avisos.',
                      style: TextStyle(color: Colores.coral, fontSize: 12),
                    ),
                  ),
                if (recordatorios.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      recordatorios.error!,
                      style: const TextStyle(
                        color: Colores.coral,
                        fontSize: 12,
                      ),
                    ),
                  ),
                if (p.recordatorios.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No tienes recordatorios. Crea el primero.',
                      key: Key('sin_recordatorios'),
                      style: TextStyle(color: Colores.textoSuave, fontSize: 14),
                    ),
                  ),
                for (final r in p.recordatorios)
                  InkWell(
                    key: Key('recordatorio_${r.id}'),
                    onTap: editable
                        ? () => abrirFormularioRecordatorio(
                            context,
                            recordatorios,
                            recordatorio: r,
                          )
                        : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Color(0xFFE3E9F0)),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: Colores.superficie,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(
                              _icono(r.tipo),
                              size: 18,
                              color: Colores.marino,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.tipo.nombre,
                                  style: const TextStyle(
                                    color: Colores.marino,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  Formato.recordatorio(r) +
                                      (p.sonaria(r) || !r.activo
                                          ? ''
                                          : ' · en horario sin avisos'),
                                  style: const TextStyle(
                                    color: Colores.textoSuave,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            key: Key('switch_${r.id}'),
                            value: r.activo,
                            activeTrackColor: Colores.verdeAzulado,
                            onChanged: editable
                                ? (_) => recordatorios.alternar(r.id)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                if (editable) ...[
                  const SizedBox(height: 12),
                  TextButton.icon(
                    key: const Key('boton_nuevo_recordatorio'),
                    onPressed: () =>
                        abrirFormularioRecordatorio(context, recordatorios),
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text('Nuevo recordatorio'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colores.coral,
                      textStyle: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                InkWell(
                  key: const Key('horario_silencio_card'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: editable ? () => _editarSilencio(context, p) : null,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4DC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Horario sin avisos',
                          style: TextStyle(
                            color: Colores.marino,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'De ${Formato.hora(p.sinAvisosDesde)} a '
                          '${Formato.hora(p.sinAvisosHasta)} no recibes nada.',
                          key: const Key('horario_sin_avisos'),
                          style: const TextStyle(
                            color: Color(0xFF9A6B00),
                            fontSize: 12,
                          ),
                        ),
                        if (editable)
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Text(
                              'Toca para cambiar el horario',
                              style: TextStyle(
                                color: Color(0xFF9A6B00),
                                fontSize: 11,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Tus preferencias quedan guardadas en tu cuenta. Los avisos '
                  'en el teléfono se activarán en una próxima versión.',
                  style: TextStyle(color: Colores.textoSuave, fontSize: 12),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DialogoSilencio extends StatefulWidget {
  final int desde;
  final int hasta;

  const _DialogoSilencio({required this.desde, required this.hasta});

  @override
  State<_DialogoSilencio> createState() => _DialogoSilencioState();
}

class _DialogoSilencioState extends State<_DialogoSilencio> {
  late int _desde = widget.desde;
  late int _hasta = widget.hasta;

  Future<int?> _elegir(int actual) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: actual ~/ 60, minute: actual % 60),
    );
    return t == null ? null : t.hour * 60 + t.minute;
  }

  @override
  Widget build(BuildContext context) {
    final cruza = _desde > _hasta;
    return AlertDialog(
      backgroundColor: Colores.blanco,
      title: const Text(
        'Horario sin avisos',
        style: TextStyle(
          color: Colores.marino,
          fontWeight: FontWeight.w800,
          fontSize: 18,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            key: const Key('silencio_desde'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Desde'),
            trailing: Text(
              Formato.hora(_desde),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            onTap: () async {
              final m = await _elegir(_desde);
              if (m != null) setState(() => _desde = m);
            },
          ),
          ListTile(
            key: const Key('silencio_hasta'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Hasta'),
            trailing: Text(
              Formato.hora(_hasta),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            onTap: () async {
              final m = await _elegir(_hasta);
              if (m != null) setState(() => _hasta = m);
            },
          ),
          Text(
            cruza
                ? 'Cruza la medianoche: sin avisos desde las '
                      '${Formato.hora(_desde)} hasta las ${Formato.hora(_hasta)} '
                      'del día siguiente.'
                : 'Sin avisos entre las ${Formato.hora(_desde)} y las '
                      '${Formato.hora(_hasta)}.',
            style: const TextStyle(color: Colores.textoSuave, fontSize: 12),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('dialogo_cancelar'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        TextButton(
          key: const Key('silencio_guardar'),
          onPressed: () => Navigator.of(context).pop((_desde, _hasta)),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
