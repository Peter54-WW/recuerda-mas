/// Error de autenticación con un mensaje listo para mostrarse al usuario.
class AuthException implements Exception {
  final String mensaje;

  const AuthException(this.mensaje);

  @override
  String toString() => mensaje;
}
