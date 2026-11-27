import '../entities/usuario.dart';
import '../errors/auth_exception.dart';
import '../repositories/auth_repository.dart';
import '../validaciones.dart';

class IniciarSesion {
  final AuthRepository auth;

  IniciarSesion(this.auth);

  Future<Usuario> call({required String correo, required String contrasena}) {
    final error =
        Validaciones.correo(correo) ?? Validaciones.contrasenaLogin(contrasena);
    if (error != null) throw AuthException(error);
    return auth.iniciarSesion(correo: correo.trim(), contrasena: contrasena);
  }
}
