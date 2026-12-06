import 'package:flutter/foundation.dart';

import '../../domain/entities/perfil_uso.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/errors/auth_exception.dart';
import '../../domain/usecases/actualizar_datos_usuario.dart';
import '../../domain/usecases/actualizar_perfil_uso.dart';
import '../../domain/usecases/cerrar_sesion.dart';
import '../../domain/usecases/confirmar_correo.dart';
import '../../domain/usecases/eliminar_mi_cuenta.dart';
import '../../domain/usecases/iniciar_sesion.dart';
import '../../domain/usecases/iniciar_sesion_google.dart';
import '../../domain/usecases/recuperar_acceso.dart';
import '../../domain/usecases/registrar_usuario.dart';
import '../../domain/usecases/restaurar_sesion.dart';
import '../../domain/usecases/sembrar_cuentas_base.dart';
import '../../domain/usecases/sembrar_tareas_pendientes.dart';

enum EstadoSesion { cargando, sinSesion, activa }

/// Estado global de sesión: quién es el usuario, su rol y su dashboard.
class SesionViewModel extends ChangeNotifier {
  final RestaurarSesion restaurarSesion;
  final RegistrarUsuario registrarUsuario;
  final IniciarSesion iniciarSesionUseCase;
  final CerrarSesion cerrarSesionUseCase;
  final ActualizarPerfilUso actualizarPerfilUso;
  final ActualizarDatosUsuario actualizarDatosUsuario;

  /// Cuentas de fábrica (admin e invitado). Null con Supabase: allí las
  /// cuentas se crean registrándose y el rol de admin se da en la base.
  final SembrarCuentasBase? sembrarCuentasBase;
  final EliminarMiCuenta eliminarMiCuentaUseCase;
  final RecuperacionAcceso recuperarAcceso;

  /// Confirmar la cuenta con el código del correo (solo con servidor).
  final ConfirmarCorreo? confirmarCorreoUseCase;

  /// "Continuar con Google" (solo con servidor y en Android).
  final IniciarSesionGoogle? iniciarSesionGoogleUseCase;

  /// Siembra las tareas de ejemplo al primer ingreso (solo con servidor).
  final SembrarTareasPendientes? sembrarTareasPendientes;
  final DateTime Function() _ahora;

  /// Tiempo mínimo que se ve el splash.
  final Duration duracionSplash;

  SesionViewModel({
    required this.restaurarSesion,
    required this.registrarUsuario,
    required this.iniciarSesionUseCase,
    required this.cerrarSesionUseCase,
    required this.actualizarPerfilUso,
    required this.actualizarDatosUsuario,
    this.sembrarCuentasBase,
    required this.eliminarMiCuentaUseCase,
    required this.recuperarAcceso,
    this.confirmarCorreoUseCase,
    this.iniciarSesionGoogleUseCase,
    this.sembrarTareasPendientes,
    this.duracionSplash = const Duration(milliseconds: 1800),
    DateTime Function()? ahora,
  }) : _ahora = ahora ?? DateTime.now;

  EstadoSesion _estado = EstadoSesion.cargando;
  EstadoSesion get estado => _estado;

  Usuario? _usuario;
  Usuario? get usuario => _usuario;

  bool _ocupado = false;
  bool get ocupado => _ocupado;

  String? _error;
  String? get error => _error;

  /// Se llama una vez al abrir la app: garantiza que exista un administrador
  /// y restaura la sesión guardada.
  Future<void> arrancar() async {
    final espera = Future<void>.delayed(duracionSplash);
    Usuario? guardado;
    try {
      await sembrarCuentasBase?.asegurarAdministrador();
      guardado = await restaurarSesion();
      if (guardado != null) await _preparar(guardado);
    } catch (_) {
      guardado = null;
    }
    await espera;
    _usuario = guardado;
    _estado = guardado == null ? EstadoSesion.sinSesion : EstadoSesion.activa;
    notifyListeners();
  }

  /// Limpia el mensaje de error sin notificar (se usa al abrir una pantalla).
  void reiniciarError() => _error = null;

  Future<bool> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
    required PerfilUso perfil,
  }) {
    return _ejecutar(
      () async => _preparar(
        await registrarUsuario(
          nombre: nombre,
          correo: correo,
          contrasena: contrasena,
          perfil: perfil,
          ahora: _ahora(),
        ),
      ),
    );
  }

  /// Deja lista la cuenta antes de mostrarla (tareas de ejemplo pendientes).
  /// Si falla no impide entrar.
  Future<Usuario> _preparar(Usuario usuario) async {
    try {
      await sembrarTareasPendientes?.call(usuario, _ahora());
    } catch (_) {}
    return usuario;
  }

  /// Correo de la cuenta recién creada (o sin confirmar) que espera el
  /// código. Null si no hay ninguna pendiente.
  String? get correoPorConfirmar => _correoPorConfirmar;
  String? _correoPorConfirmar;

  /// Confirma la cuenta con el código del correo y entra a la app.
  Future<bool> confirmarCorreo(String codigo) async {
    final correo = _correoPorConfirmar;
    final confirmar = confirmarCorreoUseCase;
    if (correo == null || confirmar == null) return false;
    final ok = await _ejecutar(
      () async => _preparar(await confirmar(correo: correo, codigo: codigo)),
    );
    if (ok) _correoPorConfirmar = null;
    return ok;
  }

  /// Vuelve a mandar el código. Devuelve el error, o null si se envió.
  Future<String?> reenviarCodigoConfirmacion() async {
    final correo = _correoPorConfirmar;
    final confirmar = confirmarCorreoUseCase;
    if (correo == null || confirmar == null) return 'No hay cuenta pendiente';
    try {
      await confirmar.reenviar(correo);
      return null;
    } on AuthException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'No se pudo reenviar el código';
    }
  }

  /// ¿Se muestra el botón "Continuar con Google"?
  bool get permiteGoogle => iniciarSesionGoogleUseCase?.disponible ?? false;

  /// Entra con Google (crea la cuenta si es la primera vez). Si la persona
  /// cierra la ventana de Google devuelve false sin mensaje de error.
  Future<bool> iniciarSesionConGoogle() {
    final google = iniciarSesionGoogleUseCase;
    if (google == null) return Future.value(false);
    return _ejecutar(() async => _preparar(await google()));
  }

  Future<bool> iniciarSesion({
    required String correo,
    required String contrasena,
  }) {
    return _ejecutar(
      () async => _preparar(
        await iniciarSesionUseCase(correo: correo, contrasena: contrasena),
      ),
    );
  }

  /// ¿Se ofrece "Entrar como invitado"? Solo si hay cuentas de fábrica.
  bool get permiteInvitado => sembrarCuentasBase != null;

  /// Entra sin escribir credenciales con la cuenta de Invitado (Operador,
  /// solo lectura) para ver la app con datos de ejemplo.
  Future<bool> entrarComoInvitado() {
    final sembrar = sembrarCuentasBase;
    if (sembrar == null) return Future.value(false);
    return _ejecutar(() async {
      await sembrar.asegurarInvitado(_ahora());
      return iniciarSesionUseCase(
        correo: SembrarCuentasBase.correoInvitado,
        contrasena: SembrarCuentasBase.contrasenaInvitado,
      );
    });
  }

  Future<bool> _ejecutar(Future<Usuario> Function() accion) async {
    _ocupado = true;
    _error = null;
    notifyListeners();
    try {
      _usuario = await accion();
      _estado = EstadoSesion.activa;
      _ocupado = false;
      notifyListeners();
      return true;
    } on InicioCanceladoException {
      // Cerró la ventana de Google: no hay nada que avisar.
    } on CorreoSinConfirmarException catch (e) {
      // No es un error para mostrar: la pantalla abre Confirmar correo.
      _correoPorConfirmar = e.correo;
    } on AuthException catch (e) {
      _error = e.mensaje;
    } catch (_) {
      _error = 'Algo salió mal. Inténtalo de nuevo.';
    }
    _ocupado = false;
    notifyListeners();
    return false;
  }

  /// Cambia el dashboard del usuario (Profesional / Estudiante / Personal).
  Future<void> cambiarPerfil(PerfilUso perfil) async {
    final actual = _usuario;
    if (actual == null || actual.perfil == perfil) return;
    _error = null;
    try {
      _usuario = await actualizarPerfilUso(actual.id, perfil);
    } on AuthException catch (e) {
      _error = e.mensaje;
    } catch (_) {
      _error = 'No se pudo cambiar el dashboard';
    }
    notifyListeners();
  }

  /// Modifica el nombre y el correo de la cuenta en sesión.
  /// Devuelve el mensaje de error, o null si salió bien.
  Future<String?> actualizarMisDatos({
    required String nombre,
    required String correo,
  }) async {
    final actual = _usuario;
    if (actual == null) return 'No hay sesión activa';
    try {
      _usuario = await actualizarDatosUsuario(
        actorId: actual.id,
        usuarioId: actual.id,
        nombre: nombre,
        correo: correo,
      );
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'No se pudieron guardar los cambios';
    }
  }

  Future<void> cerrarSesion() async {
    await cerrarSesionUseCase();
    _usuario = null;
    _estado = EstadoSesion.sinSesion;
    notifyListeners();
  }

  /// Elimina la cuenta en sesión con todo lo suyo. Pide la contraseña como
  /// confirmación. Devuelve el mensaje de error, o null si salió bien (y
  /// entonces la sesión queda cerrada).
  Future<String?> eliminarMiCuenta(String contrasena) async {
    final actual = _usuario;
    if (actual == null) return 'No hay sesión activa';
    try {
      await eliminarMiCuentaUseCase(
        usuarioId: actual.id,
        contrasena: contrasena,
      );
    } on AuthException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'No se pudo eliminar la cuenta';
    }
    _usuario = null;
    _estado = EstadoSesion.sinSesion;
    notifyListeners();
    return null;
  }

  /// Último código de recuperación para mostrar en pantalla (solo en la
  /// versión sin servidor). Null si no hay, o si se envió por correo.
  String? get codigoRecuperacion => _codigoRecuperacion;
  String? _codigoRecuperacion;

  /// Paso 1 de recuperar acceso. Devuelve el error, o null si se generó el
  /// código (queda en [codigoRecuperacion]).
  Future<String?> solicitarCodigoRecuperacion(String correo) async {
    try {
      _codigoRecuperacion = await recuperarAcceso.solicitarCodigo(correo);
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'No se pudo enviar el código';
    }
  }

  /// Paso 2: elige una contraseña nueva con el código. Devuelve el error, o
  /// null si salió bien.
  Future<String?> restablecerContrasena({
    required String correo,
    required String codigo,
    required String contrasena,
  }) async {
    try {
      await recuperarAcceso.restablecer(
        correo: correo,
        codigo: codigo,
        contrasenaNueva: contrasena,
      );
      _codigoRecuperacion = null;
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'No se pudo cambiar la contraseña';
    }
  }

  /// Limpia el código de recuperación al salir de esa pantalla.
  void descartarRecuperacion() => _codigoRecuperacion = null;
}
