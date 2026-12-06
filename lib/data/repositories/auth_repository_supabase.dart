import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../domain/entities/perfil_uso.dart';
import '../../domain/entities/rol_usuario.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/errors/auth_exception.dart';
import '../../domain/repositories/auth_repository.dart';

/// Cuentas con Supabase Auth. El perfil (nombre, rol, dashboard) vive en la
/// tabla `perfiles`, que crea un trigger al registrarse; las reglas RLS
/// deciden quién ve y cambia qué.
class AuthRepositorySupabase implements AuthRepository {
  final sb.SupabaseClient cliente;

  /// ID de cliente web de Google (ver SupabaseConfig.googleWebClientId).
  /// Vacío = sin inicio con Google.
  final String googleWebClientId;

  AuthRepositorySupabase(this.cliente, {this.googleWebClientId = ''});

  bool _googleListo = false;

  sb.GoTrueClient get _auth => cliente.auth;

  static Usuario _aUsuario(Map<String, dynamic> fila) => Usuario(
    id: fila['id'] as String,
    nombre: fila['nombre'] as String,
    correo: fila['correo'] as String,
    rol: RolUsuario.values.byName(fila['rol'] as String),
    perfil: PerfilUso.values.byName(fila['perfil'] as String),
  );

  Future<Usuario> _perfil(String id) async {
    final fila = await _ejecutar(
      () => cliente.from('perfiles').select().eq('id', id).maybeSingle(),
    );
    if (fila == null) throw const AuthException('La cuenta ya no existe');
    return _aUsuario(fila);
  }

  /// Traduce los errores de Supabase a mensajes para la persona.
  static Future<T> _ejecutar<T>(Future<T> Function() accion) async {
    try {
      return await accion();
    } on AuthException {
      rethrow;
    } on sb.AuthException catch (e) {
      throw AuthException(_mensajeAuth(e));
    } on sb.PostgrestException catch (e) {
      throw AuthException(_mensajeBaseDatos(e.message));
    } on Exception {
      throw const AuthException(
        'No hay conexión con el servidor. Revisa tu internet.',
      );
    }
  }

  static String _mensajeAuth(sb.AuthException e) {
    // Fallo de red (sin internet, conexión cortada o bloqueada): Supabase lo
    // entrega como AuthRetryableFetchException con el texto técnico.
    if (e is sb.AuthRetryableFetchException) {
      return 'No se pudo conectar con el servidor. Revisa tu internet o '
          'prueba con otra red (por ejemplo, datos móviles).';
    }
    switch (e.code) {
      case 'invalid_credentials':
        return 'Correo o contraseña incorrectos';
      case 'user_already_exists':
      case 'email_exists':
        return 'Ese correo ya tiene una cuenta';
      case 'email_not_confirmed':
        return 'Primero confirma tu correo con el enlace que te enviamos';
      case 'weak_password':
        return 'La contraseña es muy débil';
      case 'over_email_send_rate_limit':
      case 'over_request_rate_limit':
        return 'Demasiados intentos. Espera unos minutos';
      case 'otp_expired':
        return 'El código venció o no es correcto. Pide uno nuevo';
      case 'same_password':
        return 'La contraseña nueva debe ser distinta a la anterior';
    }
    // El trigger de alta falla si el administrador cerró el registro.
    if (e.message.contains('Database error saving new user')) {
      return 'El registro de cuentas nuevas está desactivado';
    }
    return e.message;
  }

  static String _mensajeBaseDatos(String mensaje) {
    const conocidos = [
      'Solo un administrador puede cambiar roles',
      'Debe quedar al menos un administrador',
      'Solo un administrador puede eliminar cuentas',
      'No puedes eliminar tu propia cuenta',
      'Tu rol no permite eliminar la cuenta',
      'No hay sesión activa',
    ];
    for (final c in conocidos) {
      if (mensaje.contains(c)) return c;
    }
    return 'No se pudo completar la operación';
  }

  @override
  Future<Usuario> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
    required PerfilUso perfil,
  }) => _ejecutar(() async {
    final r = await _auth.signUp(
      email: correo.trim().toLowerCase(),
      password: contrasena,
      data: {'nombre': nombre.trim(), 'perfil': perfil.name},
    );
    final usuario = r.user;
    if (usuario == null) {
      throw const AuthException('No se pudo crear la cuenta');
    }
    // Con "Confirmar correo" activado en Supabase no hay sesión hasta que la
    // persona escribe en la app el código que le llegó por correo.
    if (r.session == null) {
      throw CorreoSinConfirmarException(correo.trim().toLowerCase());
    }
    return _perfil(usuario.id);
  });

  @override
  Future<Usuario> confirmarCorreo({
    required String correo,
    required String codigo,
  }) => _ejecutar(() async {
    final r = await _auth.verifyOTP(
      email: correo.trim().toLowerCase(),
      token: codigo.trim(),
      type: sb.OtpType.signup,
    );
    final usuario = r.user;
    if (usuario == null) {
      throw const AuthException('El código no es correcto. Pide uno nuevo');
    }
    return _perfil(usuario.id);
  });

  /// Solo en Android: allí la cuenta se elige en la ventana del sistema, sin
  /// abrir páginas de supabase.co (que algunas redes bloquean).
  @override
  bool get admiteGoogle =>
      googleWebClientId.isNotEmpty &&
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<Usuario> iniciarSesionConGoogle() => _ejecutar(() async {
    final google = GoogleSignIn.instance;
    if (!_googleListo) {
      await google.initialize(serverClientId: googleWebClientId);
      _googleListo = true;
    }
    final String? idToken;
    try {
      final cuenta = await google.authenticate();
      idToken = cuenta.authentication.idToken;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        throw const InicioCanceladoException();
      }
      throw AuthException(
        'No se pudo iniciar sesión con Google (${e.code.name})',
      );
    }
    if (idToken == null) {
      throw const AuthException('Google no devolvió los datos de la cuenta');
    }
    // Supabase valida el comprobante con Google y crea la cuenta si es
    // nueva (el trigger de alta toma el nombre de la cuenta de Google).
    final r = await _auth.signInWithIdToken(
      provider: sb.OAuthProvider.google,
      idToken: idToken,
    );
    return _perfil(r.user!.id);
  });

  @override
  Future<void> reenviarCodigoConfirmacion(String correo) => _ejecutar(
    () => _auth.resend(
      type: sb.OtpType.signup,
      email: correo.trim().toLowerCase(),
    ),
  );

  @override
  Future<Usuario> crearUsuario({
    required String nombre,
    required String correo,
    required String contrasena,
    required PerfilUso perfil,
    required RolUsuario rol,
  }) async {
    // Crear cuentas ajenas requiere la clave de servidor, que no va en la
    // app. Las cuentas se crean registrándose; los roles los da un admin.
    throw const AuthException(
      'Las cuentas nuevas se crean desde la pantalla de registro',
    );
  }

  @override
  Future<Usuario> iniciarSesion({
    required String correo,
    required String contrasena,
  }) => _ejecutar(() async {
    final email = correo.trim().toLowerCase();
    try {
      final r = await _auth.signInWithPassword(
        email: email,
        password: contrasena,
      );
      return await _perfil(r.user!.id);
    } on sb.AuthException catch (e) {
      // Cuenta creada pero sin confirmar: se manda un código nuevo y la app
      // abre la pantalla para escribirlo.
      if (e.code == 'email_not_confirmed') {
        try {
          await _auth.resend(type: sb.OtpType.signup, email: email);
        } catch (_) {
          // Si se pidió hace poco, el código anterior sigue sirviendo.
        }
        throw CorreoSinConfirmarException(email);
      }
      rethrow;
    }
  });

  @override
  Future<Usuario?> restaurarSesion() async {
    final usuario = _auth.currentUser;
    if (_auth.currentSession == null || usuario == null) return null;
    try {
      return await _perfil(usuario.id);
    } on AuthException {
      // Sesión de una cuenta que ya no existe: se descarta.
      await _auth.signOut();
      return null;
    }
  }

  @override
  Future<void> cerrarSesion() async {
    try {
      await _auth.signOut();
    } catch (_) {
      // Sin conexión igual se borra la sesión local.
    }
    // Para que la próxima vez se pueda elegir otra cuenta de Google.
    if (_googleListo) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
  }

  @override
  Future<Usuario?> obtenerUsuario(String usuarioId) => _ejecutar(() async {
    final fila = await cliente
        .from('perfiles')
        .select()
        .eq('id', usuarioId)
        .maybeSingle();
    return fila == null ? null : _aUsuario(fila);
  });

  /// Con RLS: un administrador recibe todas las cuentas; los demás, la suya.
  @override
  Future<List<Usuario>> listarUsuarios() => _ejecutar(() async {
    final filas = await cliente.from('perfiles').select().order('creado_en');
    return [for (final f in filas) _aUsuario(f)];
  });

  @override
  Future<Usuario> actualizarUsuario(
    String usuarioId, {
    String? nombre,
    String? correo,
    PerfilUso? perfil,
    RolUsuario? rol,
  }) => _ejecutar(() async {
    final actual = await _perfil(usuarioId);
    final correoNuevo = correo?.trim().toLowerCase();
    if (correoNuevo != null && correoNuevo != actual.correo) {
      if (usuarioId != _auth.currentUser?.id) {
        throw const AuthException(
          'Solo la persona dueña de la cuenta puede cambiar su correo',
        );
      }
      // Supabase envía un enlace al correo nuevo; el perfil se actualiza
      // solo cuando se confirma (trigger al_cambiar_correo).
      await _auth.updateUser(sb.UserAttributes(email: correoNuevo));
    }
    final cambios = <String, dynamic>{
      if (nombre != null) 'nombre': nombre.trim(),
      if (perfil != null) 'perfil': perfil.name,
      if (rol != null) 'rol': rol.name,
    };
    if (cambios.isEmpty) return _perfil(usuarioId);
    final fila = await cliente
        .from('perfiles')
        .update(cambios)
        .eq('id', usuarioId)
        .select()
        .maybeSingle();
    if (fila == null) {
      throw const AuthException('No tienes permiso para cambiar esta cuenta');
    }
    return _aUsuario(fila);
  });

  @override
  Future<void> eliminarUsuario(String usuarioId) => _ejecutar(() async {
    if (usuarioId == _auth.currentUser?.id) {
      await cliente.rpc('eliminar_mi_cuenta');
      await cerrarSesion();
    } else {
      await cliente.rpc(
        'eliminar_usuario',
        params: {'p_usuario_id': usuarioId},
      );
    }
  });

  /// Confirma la contraseña de la cuenta en sesión volviendo a iniciar
  /// sesión con ella.
  @override
  Future<bool> verificarContrasena(String usuarioId, String contrasena) async {
    final usuario = _auth.currentUser;
    if (usuario == null || usuario.id != usuarioId || usuario.email == null) {
      return false;
    }
    try {
      await _auth.signInWithPassword(
        email: usuario.email!,
        password: contrasena,
      );
      return true;
    } on sb.AuthException {
      return false;
    }
  }

  /// Cambia la contraseña de la cuenta en sesión.
  @override
  Future<void> restablecerContrasena(
    String usuarioId,
    String contrasenaNueva,
  ) => _ejecutar(() async {
    if (usuarioId != _auth.currentUser?.id) {
      throw const AuthException('Solo puedes cambiar tu propia contraseña');
    }
    await _auth.updateUser(sb.UserAttributes(password: contrasenaNueva));
  });

  @override
  Future<bool> reclamarTareasEjemplo() => _ejecutar(() async {
    final r = await cliente.rpc<dynamic>('reclamar_tareas_ejemplo');
    return r == true;
  });

  // ── Recuperar acceso por correo ─────────────────────────────────────────

  /// Envía el código de recuperación al correo. Por seguridad no se revela
  /// si el correo tiene cuenta.
  Future<void> enviarCodigoRecuperacion(String correo) =>
      _ejecutar(() => _auth.resetPasswordForEmail(correo.trim().toLowerCase()));

  /// Valida el código del correo, cambia la contraseña y cierra la sesión
  /// temporal para que la persona entre con la nueva.
  Future<void> restablecerConCodigo({
    required String correo,
    required String codigo,
    required String contrasenaNueva,
  }) => _ejecutar(() async {
    await _auth.verifyOTP(
      email: correo.trim().toLowerCase(),
      token: codigo.trim(),
      type: sb.OtpType.recovery,
    );
    await _auth.updateUser(sb.UserAttributes(password: contrasenaNueva));
    await _auth.signOut();
  });
}
