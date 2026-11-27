import '../autorizacion.dart';
import '../errors/regla_exception.dart';
import '../repositories/auth_repository.dart';
import '../repositories/tareas_repository.dart';

/// Elimina una tarea pendiente y sin sesiones de enfoque. Las hechas o con
/// enfoque solo se archivan, para no perder el historial del progreso.
class EliminarTarea {
  final TareasRepository repository;
  final AuthRepository auth;

  EliminarTarea(this.repository, this.auth);

  Future<void> call(String usuarioId, String tareaId) async {
    await Autorizacion.exigirPuedeModificarTareas(auth, usuarioId);
    final tareas = await repository.obtenerTareas(usuarioId);
    final tarea = tareas.where((t) => t.id == tareaId).firstOrNull;
    if (tarea == null) return;
    if (!tarea.sePuedeEliminar) {
      throw const ReglaException(
        'Las tareas hechas o con enfoque se archivan para conservar tu '
        'historial.',
      );
    }
    await repository.eliminarTarea(usuarioId, tareaId);
  }
}
