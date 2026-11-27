import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/area_vida.dart';

/// Guarda las áreas de cada usuario (una lista JSON por usuario).
class AreasLocalDataSource {
  static const _prefijo = 'recuerda_mas.areas.';

  final SharedPreferences prefs;

  AreasLocalDataSource(this.prefs);

  String _clave(String usuarioId) => '$_prefijo$usuarioId';

  List<AreaVida> obtener(String usuarioId) {
    final raw = prefs.getString(_clave(usuarioId));
    if (raw == null) return AreaVida.base;
    final lista = [
      for (final e in jsonDecode(raw) as List<dynamic>)
        _leer(Map<String, dynamic>.from(e as Map)),
    ];
    return lista.isEmpty ? AreaVida.base : lista;
  }

  static AreaVida _leer(Map<String, dynamic> json) => AreaVida(
    id: json['id'] as String,
    nombre: json['nombre'] as String,
    colorTema: json['color'] as int,
    archivada: json['archivada'] as bool? ?? false,
  );

  Future<void> guardar(String usuarioId, List<AreaVida> areas) async {
    await prefs.setString(
      _clave(usuarioId),
      jsonEncode([
        for (final a in areas)
          {
            'id': a.id,
            'nombre': a.nombre,
            'color': a.colorTema,
            'archivada': a.archivada,
          },
      ]),
    );
  }

  Future<void> eliminarDeUsuario(String usuarioId) async {
    await prefs.remove(_clave(usuarioId));
  }
}
