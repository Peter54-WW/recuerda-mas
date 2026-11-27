import '../entities/perfil_uso.dart';
import '../entities/usuario.dart';
import '../errors/auth_exception.dart';
import '../repositories/auth_repository.dart';
import '../repositories/configuracion_repository.dart';
import '../repositories/tareas_repository.dart';
import '../validaciones.dart';
import 'semilla_tareas.dart';

/// Autorregistro. Toda cuenta nueva nace con rol Cliente; los demás roles
/// los asigna un administrador. Respeta la configuración del sistema.
class RegistrarUsuario {
  final AuthRepository auth;
  final TareasRepository tareas;
  final ConfiguracionRepository? configuracion;

  RegistrarUsuario(this.auth, this.tareas, [this.configuracion]);

  Future<Usuario> call({
    required String nombre,
    required String correo,
    required String contrasena,
    required PerfilUso perfil,
    required DateTime ahora,
  }) async {
    final error =
        Validaciones.nombre(nombre) ??
        Validaciones.correo(correo) ??
        Validaciones.contrasena(contrasena);
    if (error != null) throw AuthException(error);

    final config = await configuracion?.obtener();
    if (config != null && !config.permitirRegistro) {
      throw const AuthException(
        'El registro de cuentas nuevas está desactivado',
      );
    }

    final usuario = await auth.registrar(
      nombre: nombre.trim(),
      correo: correo.trim(),
      contrasena: contrasena,
      perfil: perfil,
    );
    if (config == null || config.sembrarTareasEjemplo) {
      for (final tarea in SemillaTareas.para(perfil, ahora)) {
        await tareas.guardarTarea(usuario.id, tarea);
      }
    }
    return usuario;
  }
}
