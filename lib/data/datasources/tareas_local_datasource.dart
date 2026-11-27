import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/tarea.dart';
import '../models/tarea_model.dart';

/// Guarda las tareas de cada usuario en el almacenamiento local
/// (una lista JSON por usuario).
class TareasLocalDataSource {
  static const _prefijo = 'recuerda_mas.tareas.';

  final SharedPreferences prefs;

  TareasLocalDataSource(this.prefs);

  String _clave(String usuarioId) => '$_prefijo$usuarioId';

  List<Tarea> obtener(String usuarioId) {
    final raw = prefs.getString(_clave(usuarioId));
    if (raw == null) return [];
    final lista = jsonDecode(raw) as List<dynamic>;
    return [
      for (final e in lista)
        TareaModel.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  }

  /// Tareas de todos los usuarios, indexadas por id de usuario.
  Map<String, List<Tarea>> obtenerTodas() {
    final todas = <String, List<Tarea>>{};
    for (final clave in prefs.getKeys()) {
      if (!clave.startsWith(_prefijo)) continue;
      final usuarioId = clave.substring(_prefijo.length);
      todas[usuarioId] = obtener(usuarioId);
    }
    return todas;
  }

  Future<void> guardar(String usuarioId, Tarea tarea) async {
    final lista = obtener(usuarioId);
    final i = lista.indexWhere((t) => t.id == tarea.id);
    if (i >= 0) {
      lista[i] = tarea;
    } else {
      lista.add(tarea);
    }
    await prefs.setString(
      _clave(usuarioId),
      jsonEncode([for (final t in lista) TareaModel.toJson(t)]),
    );
  }

  Future<void> eliminar(String usuarioId, String tareaId) async {
    final lista = obtener(usuarioId)..removeWhere((t) => t.id == tareaId);
    await prefs.setString(
      _clave(usuarioId),
      jsonEncode([for (final t in lista) TareaModel.toJson(t)]),
    );
  }

  Future<void> eliminarDeUsuario(String usuarioId) async {
    await prefs.remove(_clave(usuarioId));
  }
}
