import '../autorizacion.dart';
import '../entities/tarea.dart';
import '../repositories/auth_repository.dart';
import '../repositories/tareas_repository.dart';

/// Crea o actualiza una tarea (incluye marcarla hecha o tachar un paso).
/// Solo lo puede hacer un rol que modifica tareas (Cliente): el Operador es
/// de solo lectura y el Administrador solo supervisa.
class GuardarTarea {
  final TareasRepository repository;
  final AuthRepository auth;

  GuardarTarea(this.repository, this.auth);

  Future<void> call(String usuarioId, Tarea tarea) async {
    await Autorizacion.exigirPuedeModificarTareas(auth, usuarioId);
    await repository.guardarTarea(usuarioId, tarea);
  }
}
