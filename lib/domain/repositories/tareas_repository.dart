import '../entities/tarea.dart';

abstract class TareasRepository {
  Future<List<Tarea>> obtenerTareas(String usuarioId);

  /// Tareas de todos los usuarios, indexadas por id de usuario.
  Future<Map<String, List<Tarea>>> obtenerTodas();

  /// Crea la tarea o la reemplaza si ya existe una con el mismo id.
  Future<void> guardarTarea(String usuarioId, Tarea tarea);

  /// Borra una tarea del usuario.
  Future<void> eliminarTarea(String usuarioId, String tareaId);

  /// Borra todas las tareas de un usuario (al eliminar su cuenta).
  Future<void> eliminarTareasDeUsuario(String usuarioId);
}
