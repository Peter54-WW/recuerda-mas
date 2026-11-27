import '../entities/perfil_uso.dart';
import '../entities/rol_usuario.dart';
import '../repositories/auth_repository.dart';
import '../repositories/tareas_repository.dart';
import 'semilla_tareas.dart';

/// Cuentas que la app garantiza para poder usarse y demostrarse:
///  - un administrador (si no existe ninguno), y
///  - la cuenta de Invitado (rol Operador, solo lectura).
class SembrarCuentasBase {
  static const correoAdmin = 'admin@recuerdamas.app';
  static const contrasenaAdmin = 'Admin123';

  static const correoInvitado = 'invitado@recuerdamas.app';
  static const contrasenaInvitado = 'Invitado123';

  final AuthRepository auth;
  final TareasRepository tareas;

  SembrarCuentasBase(this.auth, this.tareas);

  /// Crea el administrador por defecto solo si no hay ningún administrador.
  Future<void> asegurarAdministrador() async {
    final usuarios = await auth.listarUsuarios();
    if (usuarios.any((u) => u.rol.esAdministrador)) return;
    final yaExisteCorreo = usuarios.any(
      (u) => u.correo == correoAdmin.toLowerCase(),
    );
    if (yaExisteCorreo) {
      // El correo está tomado por otra cuenta: se le sube el rol.
      final u = usuarios.firstWhere((u) => u.correo == correoAdmin);
      await auth.actualizarUsuario(u.id, rol: RolUsuario.administrador);
      return;
    }
    await auth.crearUsuario(
      nombre: 'Administrador',
      correo: correoAdmin,
      contrasena: contrasenaAdmin,
      perfil: PerfilUso.profesional,
      rol: RolUsuario.administrador,
    );
  }

  /// Crea la cuenta de invitado si falta y renueva sus tareas de ejemplo para
  /// que las fechas queden alrededor de hoy (es solo lectura, así que
  /// reiniciarlas no pierde nada).
  Future<void> asegurarInvitado(DateTime ahora) async {
    final usuarios = await auth.listarUsuarios();
    var invitado = usuarios
        .where((u) => u.correo == correoInvitado)
        .firstOrNull;
    invitado ??= await auth.crearUsuario(
      nombre: 'Invitado',
      correo: correoInvitado,
      contrasena: contrasenaInvitado,
      perfil: PerfilUso.profesional,
      rol: RolUsuario.operador,
    );
    for (final tarea in SemillaTareas.para(invitado.perfil, ahora)) {
      await tareas.guardarTarea(invitado.id, tarea);
    }
  }
}
