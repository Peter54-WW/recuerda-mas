import '../entities/usuario.dart';
import '../errors/auth_exception.dart';
import '../repositories/auth_repository.dart';
import '../validaciones.dart';

/// Modifica nombre y correo. Cada quien edita los suyos si su rol lo permite
/// (Administrador y Cliente); el administrador puede editar los de cualquiera.
class ActualizarDatosUsuario {
  final AuthRepository auth;

  ActualizarDatosUsuario(this.auth);

  Future<Usuario> call({
    required String actorId,
    required String usuarioId,
    required String nombre,
    required String correo,
  }) async {
    final error = Validaciones.nombre(nombre) ?? Validaciones.correo(correo);
    if (error != null) throw AuthException(error);

    final actor = await auth.obtenerUsuario(actorId);
    if (actor == null) throw const AuthException('La cuenta ya no existe');
    final esPropio = actorId == usuarioId;
    final permitido = esPropio
        ? actor.rol.puedeEditarPerfil
        : actor.rol.puedeGestionarUsuarios;
    if (!permitido) {
      throw const AuthException('Tu rol no permite modificar estos datos');
    }
    return auth.actualizarUsuario(
      usuarioId,
      nombre: nombre.trim(),
      correo: correo.trim(),
    );
  }
}
