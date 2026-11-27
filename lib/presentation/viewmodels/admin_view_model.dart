import 'package:flutter/foundation.dart';

import '../../domain/entities/configuracion_sistema.dart';
import '../../domain/entities/panorama_global.dart';
import '../../domain/entities/rol_usuario.dart';
import '../../domain/errors/auth_exception.dart';
import '../../domain/usecases/actualizar_datos_usuario.dart';
import '../../domain/usecases/actualizar_rol.dart';
import '../../domain/usecases/eliminar_usuario.dart';
import '../../domain/usecases/guardar_configuracion.dart';
import '../../domain/usecases/obtener_configuracion.dart';
import '../../domain/usecases/obtener_panorama_global.dart';

/// Estado del panel de administración: usuarios, tareas globales y
/// configuración del sistema. Cada acción vuelve a validar el rol en el
/// dominio, así que aunque este objeto se usara mal no saltaría los permisos.
class AdminViewModel extends ChangeNotifier {
  final ObtenerPanoramaGlobal obtenerPanorama;
  final ObtenerConfiguracion obtenerConfiguracion;
  final GuardarConfiguracion guardarConfiguracion;
  final ActualizarRol actualizarRol;
  final ActualizarDatosUsuario actualizarDatos;
  final EliminarUsuario eliminarUsuario;

  AdminViewModel({
    required this.obtenerPanorama,
    required this.obtenerConfiguracion,
    required this.guardarConfiguracion,
    required this.actualizarRol,
    required this.actualizarDatos,
    required this.eliminarUsuario,
  });

  String? _actorId;
  PanoramaGlobal _panorama = PanoramaGlobal.vacio;
  ConfiguracionSistema _configuracion = const ConfiguracionSistema();
  bool _cargando = false;
  String? _error;

  String? get actorId => _actorId;
  PanoramaGlobal get panorama => _panorama;
  ConfiguracionSistema get configuracion => _configuracion;
  bool get cargando => _cargando;
  String? get error => _error;

  Future<void> cargar(String actorId) async {
    _actorId = actorId;
    _cargando = true;
    _error = null;
    notifyListeners();
    await _correr(() async {
      _panorama = await obtenerPanorama(actorId);
      _configuracion = await obtenerConfiguracion();
    });
    _cargando = false;
    notifyListeners();
  }

  /// Ejecuta una acción y guarda el mensaje si falla. Devuelve true si salió bien.
  Future<bool> _correr(Future<void> Function() accion) async {
    try {
      await accion();
      return true;
    } on AuthException catch (e) {
      _error = e.mensaje;
    } catch (_) {
      _error = 'Algo salió mal. Inténtalo de nuevo.';
    }
    return false;
  }

  Future<bool> _accion(Future<void> Function(String actorId) cambio) async {
    final actor = _actorId;
    if (actor == null) return false;
    _error = null;
    final ok = await _correr(() async {
      await cambio(actor);
      _panorama = await obtenerPanorama(actor);
    });
    notifyListeners();
    return ok;
  }

  Future<bool> cambiarRol(String usuarioId, RolUsuario rol) => _accion(
    (actor) => actualizarRol(actorId: actor, usuarioId: usuarioId, rol: rol),
  );

  Future<bool> editarDatos(String usuarioId, String nombre, String correo) =>
      _accion(
        (actor) => actualizarDatos(
          actorId: actor,
          usuarioId: usuarioId,
          nombre: nombre,
          correo: correo,
        ),
      );

  Future<bool> eliminar(String usuarioId) =>
      _accion((actor) => eliminarUsuario(actorId: actor, usuarioId: usuarioId));

  Future<bool> cambiarConfiguracion(ConfiguracionSistema nueva) async {
    final actor = _actorId;
    if (actor == null) return false;
    _error = null;
    final ok = await _correr(() async {
      await guardarConfiguracion(actor, nueva);
      _configuracion = nueva;
    });
    notifyListeners();
    return ok;
  }

  void limpiarError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }
}
