import '../autorizacion.dart';
import '../entities/rol_usuario.dart';
import '../entities/usuario.dart';
import '../errors/auth_exception.dart';
import '../repositories/auth_repository.dart';

/// Un administrador cambia el rol de una cuenta. No puede quitarse a sí
/// mismo el rol de administrador (así nunca se queda la app sin uno).
class ActualizarRol {
  final AuthRepository auth;

  ActualizarRol(this.auth);

  Future<Usuario> call({
    required String actorId,
    required String usuarioId,
    required RolUsuario rol,
  }) async {
    await Autorizacion.exigirAdministrador(auth, actorId);
    if (actorId == usuarioId && !rol.esAdministrador) {
      throw const AuthException(
        'No puedes quitarte tu propio rol de administrador',
      );
    }
    return auth.actualizarUsuario(usuarioId, rol: rol);
  }
}
