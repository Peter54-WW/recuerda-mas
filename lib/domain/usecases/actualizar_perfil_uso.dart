import '../entities/perfil_uso.dart';
import '../entities/usuario.dart';
import '../errors/auth_exception.dart';
import '../repositories/auth_repository.dart';

/// Cambia el dashboard (Profesional / Estudiante / Personal) de una cuenta.
/// Lo puede hacer quien usa dashboards: Cliente y Operador (solo cambia lo
/// que ve, no modifica registros). El administrador no usa dashboards.
class ActualizarPerfilUso {
  final AuthRepository auth;

  ActualizarPerfilUso(this.auth);

  Future<Usuario> call(String usuarioId, PerfilUso perfil) async {
    final actual = await auth.obtenerUsuario(usuarioId);
    if (actual == null) throw const AuthException('La cuenta ya no existe');
    if (!actual.rol.usaDashboards) {
      throw const AuthException('Tu rol no usa dashboards');
    }
    return auth.actualizarUsuario(usuarioId, perfil: perfil);
  }
}
