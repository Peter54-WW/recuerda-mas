import '../entities/perfil_uso.dart';
import '../entities/rol_usuario.dart';
import '../entities/usuario.dart';

abstract class AuthRepository {
  /// Autorregistro: crea una cuenta con rol Cliente y deja la sesión iniciada.
  /// Lanza [AuthException] si el correo ya existe.
  Future<Usuario> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
    required PerfilUso perfil,
  });

  /// Crea una cuenta con el rol indicado SIN iniciar sesión (cuentas base,
  /// administración). Lanza [AuthException] si el correo ya existe.
  Future<Usuario> crearUsuario({
    required String nombre,
    required String correo,
    required String contrasena,
    required PerfilUso perfil,
    required RolUsuario rol,
  });

  /// Confirma el correo de una cuenta recién creada con el código que llegó
  /// por correo y deja la sesión iniciada.
  Future<Usuario> confirmarCorreo({
    required String correo,
    required String codigo,
  });

  /// Vuelve a enviar el código de confirmación de la cuenta.
  Future<void> reenviarCodigoConfirmacion(String correo);

  /// ¿Se ofrece "Continuar con Google"?
  bool get admiteGoogle;

  /// Entra (o crea la cuenta) con la cuenta de Google del dispositivo.
  /// Lanza [InicioCanceladoException] si la persona cierra la ventana.
  Future<Usuario> iniciarSesionConGoogle();

  /// Lanza [AuthException] si las credenciales no coinciden, o
  /// [CorreoSinConfirmarException] si falta confirmar el correo.
  Future<Usuario> iniciarSesion({
    required String correo,
    required String contrasena,
  });

  /// Usuario de la sesión guardada, o null si no hay.
  Future<Usuario?> restaurarSesion();

  Future<void> cerrarSesion();

  Future<Usuario?> obtenerUsuario(String usuarioId);

  Future<List<Usuario>> listarUsuarios();

  /// Cambia solo los campos indicados. Lanza [AuthException] si la cuenta no
  /// existe o si el nuevo correo ya lo usa otra cuenta.
  Future<Usuario> actualizarUsuario(
    String usuarioId, {
    String? nombre,
    String? correo,
    PerfilUso? perfil,
    RolUsuario? rol,
  });

  Future<void> eliminarUsuario(String usuarioId);

  /// ¿La contraseña corresponde a esa cuenta? Se usa para confirmar acciones
  /// delicadas (como eliminar la cuenta).
  Future<bool> verificarContrasena(String usuarioId, String contrasena);

  /// Reemplaza la contraseña de la cuenta (se guarda como hash con sal).
  /// Lanza [AuthException] si la cuenta no existe.
  Future<void> restablecerContrasena(String usuarioId, String contrasenaNueva);

  /// ¿Hay que sembrar ahora las tareas de ejemplo de la cuenta en sesión?
  /// Devuelve true una sola vez por cuenta. Con servidor se siembran al
  /// primer inicio de sesión (al registrarse puede no haber sesión todavía
  /// si hay que confirmar el correo). Sin servidor siempre es false: se
  /// siembran al registrarse.
  Future<bool> reclamarTareasEjemplo();
}
