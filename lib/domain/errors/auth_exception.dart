/// Error de autenticación con un mensaje listo para mostrarse al usuario.
class AuthException implements Exception {
  final String mensaje;

  const AuthException(this.mensaje);

  @override
  String toString() => mensaje;
}

/// La persona cerró la ventana (p. ej. la de elegir cuenta de Google): no
/// es un error que haya que mostrar.
class InicioCanceladoException extends AuthException {
  const InicioCanceladoException() : super('');
}

/// La cuenta existe pero falta confirmar el correo: hay que pedir el código
/// que llegó a [correo] (pantalla Confirmar correo).
class CorreoSinConfirmarException extends AuthException {
  final String correo;

  const CorreoSinConfirmarException(this.correo)
    : super('Te enviamos un código a tu correo para confirmar tu cuenta');
}
