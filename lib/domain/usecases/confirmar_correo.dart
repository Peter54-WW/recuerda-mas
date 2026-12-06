import '../entities/usuario.dart';
import '../errors/auth_exception.dart';
import '../repositories/auth_repository.dart';

/// Confirma una cuenta nueva con el código que llegó por correo (en vez del
/// enlace, que en algunas redes no abre) y deja la sesión iniciada.
class ConfirmarCorreo {
  final AuthRepository auth;

  ConfirmarCorreo(this.auth);

  Future<Usuario> call({required String correo, required String codigo}) {
    final limpio = codigo.trim();
    if (!RegExp(r'^\d{6,10}$').hasMatch(limpio)) {
      throw const AuthException('Escribe el código completo que te llegó');
    }
    return auth.confirmarCorreo(correo: correo, codigo: limpio);
  }

  Future<void> reenviar(String correo) =>
      auth.reenviarCodigoConfirmacion(correo);
}
