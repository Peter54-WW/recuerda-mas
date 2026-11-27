import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/configuracion_sistema.dart';

/// Guarda los parámetros generales de la app en el almacenamiento local.
class ConfiguracionLocalDataSource {
  static const _clave = 'recuerda_mas.configuracion';

  final SharedPreferences prefs;

  ConfiguracionLocalDataSource(this.prefs);

  ConfiguracionSistema obtener() {
    final raw = prefs.getString(_clave);
    if (raw == null) return const ConfiguracionSistema();
    final json = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    return ConfiguracionSistema(
      permitirRegistro: json['permitirRegistro'] as bool? ?? true,
      sembrarTareasEjemplo: json['sembrarTareasEjemplo'] as bool? ?? true,
    );
  }

  Future<void> guardar(ConfiguracionSistema c) async {
    await prefs.setString(
      _clave,
      jsonEncode({
        'permitirRegistro': c.permitirRegistro,
        'sembrarTareasEjemplo': c.sembrarTareasEjemplo,
      }),
    );
  }
}
