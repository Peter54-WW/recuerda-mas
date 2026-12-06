import '../entities/usuario.dart';
import '../repositories/auth_repository.dart';

/// "Continuar con Google": entra con la cuenta de Google del dispositivo y,
/// si es la primera vez, crea la cuenta (rol Cliente).
class IniciarSesionGoogle {
  final AuthRepository auth;

  IniciarSesionGoogle(this.auth);

  bool get disponible => auth.admiteGoogle;

  Future<Usuario> call() => auth.iniciarSesionConGoogle();
}
