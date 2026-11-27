import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/avisos.dart';
import 'recordatorios_view_model.dart';
import 'sesion_view_model.dart';
import 'tareas_view_model.dart';

/// Mantiene las notificaciones del teléfono al día: cada vez que cambian
/// las tareas o los recordatorios de la persona en sesión, recalcula los
/// avisos de los próximos días y los vuelve a programar. Al cerrar sesión
/// los cancela.
class AvisosCoordinador {
  final SesionViewModel sesion;
  final TareasViewModel tareas;
  final RecordatoriosViewModel recordatorios;
  final ProgramadorAvisos programador;
  final DateTime Function() _ahora;

  bool _pendiente = false;
  bool _cerrado = false;
  String? _ultimaHuella;

  AvisosCoordinador({
    required this.sesion,
    required this.tareas,
    required this.recordatorios,
    required this.programador,
    DateTime Function()? ahora,
  }) : _ahora = ahora ?? DateTime.now {
    sesion.addListener(_alCambiar);
    tareas.addListener(_alCambiar);
    recordatorios.addListener(_alCambiar);
  }

  /// Junta los cambios de un mismo instante en una sola reprogramación
  /// (microtarea: sin temporizadores que queden pendientes). Si los avisos
  /// no cambiaron, la huella evita volver a programarlos.
  void _alCambiar() {
    if (_pendiente || _cerrado) return;
    _pendiente = true;
    scheduleMicrotask(() {
      _pendiente = false;
      if (!_cerrado) unawaited(_actualizar());
    });
  }

  Future<void> _actualizar() async {
    final usuario = sesion.usuario;
    try {
      if (usuario == null || !usuario.rol.usaDashboards) {
        if (_ultimaHuella != null) {
          _ultimaHuella = null;
          await programador.cancelarTodos();
        }
        return;
      }
      // Solo con los datos de esta persona ya cargados (si falló la carga
      // se dejan los avisos que había).
      if (tareas.cargadoPara != usuario.id ||
          recordatorios.cargadoPara != usuario.id) {
        return;
      }
      final avisos = PlanificadorAvisos.planificar(
        preferencias: recordatorios.preferencias,
        tareas: tareas.todas,
        ahora: _ahora(),
      );
      final huella = [
        usuario.id,
        for (final a in avisos) '${a.cuando}|${a.titulo}|${a.cuerpo}',
      ].join('\n');
      if (huella == _ultimaHuella) return;
      _ultimaHuella = huella;
      await programador.programar(avisos);
    } catch (e) {
      // Un fallo de notificaciones nunca debe romper la app.
      _ultimaHuella = null;
      debugPrint('No se pudieron programar los avisos: $e');
    }
  }

  void dispose() {
    _cerrado = true;
    sesion.removeListener(_alCambiar);
    tareas.removeListener(_alCambiar);
    recordatorios.removeListener(_alCambiar);
  }
}
