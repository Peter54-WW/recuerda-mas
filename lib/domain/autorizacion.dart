import 'entities/usuario.dart';
import 'errors/auth_exception.dart';
import 'repositories/auth_repository.dart';

/// Comprobaciones de permisos en el dominio. La interfaz oculta botones,
/// pero la regla real vive aquí: aunque alguien llegara a llamar el caso de
/// uso, sin el rol adecuado no se ejecuta.
class Autorizacion {
  /// Lee al actor desde el almacenamiento (su rol pudo cambiar) y exige
  /// que sea administrador.
  static Future<Usuario> exigirAdministrador(
    AuthRepository auth,
    String actorId,
  ) async {
    final actor = await auth.obtenerUsuario(actorId);
    if (actor == null || !actor.rol.puedeGestionarUsuarios) {
      throw const AuthException('Solo un administrador puede hacer esto');
    }
    return actor;
  }

  /// Exige un rol que pueda crear, editar o completar tareas (Cliente).
  static Future<Usuario> exigirPuedeModificarTareas(
    AuthRepository auth,
    String actorId,
  ) async {
    final actor = await auth.obtenerUsuario(actorId);
    if (actor == null) throw const AuthException('La cuenta ya no existe');
    if (!actor.rol.puedeEditarTareas) {
      throw const AuthException('Tu rol es de solo lectura');
    }
    return actor;
  }
}
