import 'dart:math';

import '../entities/usuario.dart';
import '../errors/auth_exception.dart';
import '../repositories/auth_repository.dart';
import '../validaciones.dart';

/// Recuperación de acceso en dos pasos: se pide un código para el correo y
/// luego se elige una contraseña nueva con ese código.
abstract interface class RecuperacionAcceso {
  /// Paso 1. Devuelve el código si hay que mostrarlo en pantalla, o null si
  /// se envió por correo.
  Future<String?> solicitarCodigo(String correo);

  /// Paso 2. Lanza [AuthException] si el código o la contraseña no sirven.
  Future<void> restablecer({
    required String correo,
    required String codigo,
    required String contrasenaNueva,
  });
}

/// Versión sin servidor (todo en el dispositivo): no hay correo, así que
/// [solicitarCodigo] devuelve el código para que la pantalla lo muestre.
///
/// Solo se recuperan cuentas de rol Cliente: la del Administrador y la de
/// Invitado (demo) no, porque cualquiera con el teléfono podría quedarse con
/// ellas.
class RecuperarAcceso implements RecuperacionAcceso {
  static const vigencia = Duration(minutes: 10);
  static const maxIntentos = 5;

  final AuthRepository auth;
  final DateTime Function() _ahora;
  final Random _azar;
  final Map<String, _Codigo> _pendientes = {};

  RecuperarAcceso(this.auth, {DateTime Function()? ahora, Random? azar})
    : _ahora = ahora ?? DateTime.now,
      _azar = azar ?? Random.secure();

  @override
  Future<String> solicitarCodigo(String correo) async {
    final error = Validaciones.correo(correo);
    if (error != null) throw AuthException(error);
    final clave = correo.trim().toLowerCase();
    final usuario = await _buscar(clave);
    if (usuario == null) {
      throw const AuthException('No encontramos una cuenta con ese correo');
    }
    if (!usuario.rol.puedeEliminarCuenta) {
      throw const AuthException(
        'Esta cuenta no se puede recuperar desde la app',
      );
    }
    final codigo = (100000 + _azar.nextInt(900000)).toString();
    _pendientes[clave] = _Codigo(codigo, _ahora().add(vigencia));
    return codigo;
  }

  @override
  Future<void> restablecer({
    required String correo,
    required String codigo,
    required String contrasenaNueva,
  }) async {
    final errorContrasena = Validaciones.contrasena(contrasenaNueva);
    if (errorContrasena != null) throw AuthException(errorContrasena);
    final clave = correo.trim().toLowerCase();
    final pendiente = _pendientes[clave];
    if (pendiente == null) {
      throw const AuthException('Primero pide un código de verificación');
    }
    if (_ahora().isAfter(pendiente.vence)) {
      _pendientes.remove(clave);
      throw const AuthException('El código venció. Pide uno nuevo');
    }
    if (pendiente.codigo != codigo.trim()) {
      pendiente.intentos++;
      if (pendiente.intentos >= maxIntentos) {
        _pendientes.remove(clave);
        throw const AuthException('Demasiados intentos. Pide un código nuevo');
      }
      throw const AuthException('El código no es correcto');
    }
    final usuario = await _buscar(clave);
    if (usuario == null) throw const AuthException('La cuenta ya no existe');
    await auth.restablecerContrasena(usuario.id, contrasenaNueva);
    _pendientes.remove(clave);
  }

  Future<Usuario?> _buscar(String correoNormalizado) async {
    for (final u in await auth.listarUsuarios()) {
      if (u.correo.toLowerCase() == correoNormalizado) return u;
    }
    return null;
  }
}

class _Codigo {
  final String codigo;
  final DateTime vence;
  int intentos = 0;

  _Codigo(this.codigo, this.vence);
}
