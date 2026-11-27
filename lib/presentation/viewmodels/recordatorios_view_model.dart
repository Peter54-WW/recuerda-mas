import 'package:flutter/foundation.dart';

import '../../domain/ids.dart';
import '../../domain/entities/preferencias_recordatorios.dart';
import '../../domain/errors/auth_exception.dart';
import '../../domain/errors/regla_exception.dart';
import '../../domain/usecases/guardar_recordatorios.dart';
import '../../domain/usecases/obtener_recordatorios.dart';
import '../../domain/validaciones.dart';

/// Estado de la pantalla Recordatorios y de su formulario.
class RecordatoriosViewModel extends ChangeNotifier {
  final ObtenerRecordatorios obtenerRecordatorios;
  final GuardarRecordatorios guardarRecordatorios;

  RecordatoriosViewModel({
    required this.obtenerRecordatorios,
    required this.guardarRecordatorios,
  });

  String? _usuarioId;
  bool _puedeEditar = true;
  PreferenciasRecordatorios _preferencias = const PreferenciasRecordatorios();
  String? _error;

  PreferenciasRecordatorios get preferencias => _preferencias;

  /// Usuario cuyas preferencias se cargaron bien (null si no hay o falló).
  String? get cargadoPara => _cargadoPara;
  String? _cargadoPara;

  /// false para el Operador: ve sus avisos pero no los cambia.
  bool get puedeEditar => _puedeEditar;
  String? get error => _error;

  Future<void> cargar(String usuarioId, {bool puedeEditar = true}) async {
    _usuarioId = usuarioId;
    _puedeEditar = puedeEditar;
    _error = null;
    _cargadoPara = null;
    try {
      _preferencias = await obtenerRecordatorios(usuarioId);
      _cargadoPara = usuarioId;
    } catch (_) {
      _preferencias = const PreferenciasRecordatorios();
      _error = 'No se pudieron cargar tus recordatorios';
    }
    notifyListeners();
  }

  /// Identificador para un recordatorio nuevo.
  String nuevoId() => Ids.nuevo('r');

  /// Activa o desactiva un recordatorio.
  Future<void> alternar(String id) async {
    if (_preferencias.porId(id) == null) return;
    await _guardar(_preferencias.alternarPorId(id));
  }

  /// Crea el recordatorio o, si ya existe uno con ese id, lo edita.
  /// Devuelve el mensaje de error, o null si salió bien.
  Future<String?> guardar(Recordatorio recordatorio) async {
    final error = Validaciones.recordatorio(
      recordatorio,
      _preferencias.recordatorios,
    );
    if (error != null) return error;
    return _guardar(_preferencias.guardar(recordatorio));
  }

  Future<String?> eliminar(String id) => _guardar(_preferencias.eliminar(id));

  /// Cambia el horario de silencio (puede cruzar la medianoche).
  Future<String?> cambiarSilencio(int desde, int hasta) async {
    final error = Validaciones.horarioSilencio(desde, hasta);
    if (error != null) return error;
    return _guardar(_preferencias.conSilencio(desde, hasta));
  }

  Future<String?> _guardar(PreferenciasRecordatorios nuevas) async {
    final uid = _usuarioId;
    if (uid == null || !_puedeEditar) return 'Tu rol es de solo lectura';
    final anteriores = _preferencias;
    _preferencias = nuevas;
    _error = null;
    notifyListeners();
    try {
      await guardarRecordatorios(uid, nuevas);
      return null;
    } on AuthException catch (e) {
      _preferencias = anteriores;
      _error = e.mensaje;
    } on ReglaException catch (e) {
      _preferencias = anteriores;
      _error = e.mensaje;
    } catch (_) {
      _preferencias = anteriores;
      _error = 'No se pudo guardar el cambio';
    }
    notifyListeners();
    return _error;
  }
}
