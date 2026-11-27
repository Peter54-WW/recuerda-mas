import '../autorizacion.dart';
import '../errors/auth_exception.dart';
import '../repositories/auth_repository.dart';
import '../repositories/tareas_repository.dart';

/// Un administrador elimina otra cuenta junto con todas sus tareas.
class EliminarUsuario {
  final AuthRepository auth;
  final TareasRepository tareas;

  EliminarUsuario(this.auth, this.tareas);

  Future<void> call({
    required String actorId,
    required String usuarioId,
  }) async {
    await Autorizacion.exigirAdministrador(auth, actorId);
    if (actorId == usuarioId) {
      throw const AuthException('No puedes eliminar tu propia cuenta');
    }
    await auth.eliminarUsuario(usuarioId);
    await tareas.eliminarTareasDeUsuario(usuarioId);
  }
}
