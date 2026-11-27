import '../errors/auth_exception.dart';
import '../repositories/areas_repository.dart';
import '../repositories/auth_repository.dart';
import '../repositories/recordatorios_repository.dart';
import '../repositories/tareas_repository.dart';

/// La persona elimina su propia cuenta junto con todo lo suyo (tareas, áreas
/// y recordatorios). Pide la contraseña como confirmación. Solo el rol
/// Cliente puede: el Administrador no (siempre debe haber uno) y el Operador
/// es de solo lectura.
class EliminarMiCuenta {
  final AuthRepository auth;
  final TareasRepository tareas;
  final RecordatoriosRepository recordatorios;
  final AreasRepository areas;

  EliminarMiCuenta(this.auth, this.tareas, this.recordatorios, this.areas);

  Future<void> call({
    required String usuarioId,
    required String contrasena,
  }) async {
    final usuario = await auth.obtenerUsuario(usuarioId);
    if (usuario == null) throw const AuthException('La cuenta ya no existe');
    if (!usuario.rol.puedeEliminarCuenta) {
      throw const AuthException('Tu rol no permite eliminar la cuenta');
    }
    if (!await auth.verificarContrasena(usuarioId, contrasena)) {
      throw const AuthException('La contraseña no es correcta');
    }
    await auth.eliminarUsuario(usuarioId);
    await tareas.eliminarTareasDeUsuario(usuarioId);
    await recordatorios.eliminarDeUsuario(usuarioId);
    await areas.eliminarDeUsuario(usuarioId);
  }
}
