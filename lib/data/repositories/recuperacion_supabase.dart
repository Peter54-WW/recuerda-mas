import '../../domain/errors/auth_exception.dart';
import '../../domain/usecases/recuperar_acceso.dart';
import '../../domain/validaciones.dart';
import 'auth_repository_supabase.dart';

/// Recuperar acceso con Supabase: el código llega por correo (plantilla
/// "Reset password" del proyecto, que debe incluir {{ .Token }}).
class RecuperacionSupabase implements RecuperacionAcceso {
  final AuthRepositorySupabase auth;

  RecuperacionSupabase(this.auth);

  @override
  Future<String?> solicitarCodigo(String correo) async {
    final error = Validaciones.correo(correo);
    if (error != null) throw AuthException(error);
    await auth.enviarCodigoRecuperacion(correo);
    return null; // Se envió por correo: no hay nada que mostrar.
  }

  @override
  Future<void> restablecer({
    required String correo,
    required String codigo,
    required String contrasenaNueva,
  }) async {
    final error = Validaciones.contrasena(contrasenaNueva);
    if (error != null) throw AuthException(error);
    if (codigo.trim().isEmpty) {
      throw const AuthException('Escribe el código que te llegó al correo');
    }
    await auth.restablecerConCodigo(
      correo: correo,
      codigo: codigo,
      contrasenaNueva: contrasenaNueva,
    );
  }
}
