import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/tema_app.dart';

/// Guarda la apariencia elegida. Es una preferencia del dispositivo: así
/// también se aplica en el inicio de sesión, antes de saber quién entra.
class TemaLocalDataSource {
  static const _clave = 'recuerda_mas.tema';

  final SharedPreferences prefs;

  TemaLocalDataSource(this.prefs);

  TemaApp obtener() => TemaApp.desdeNombre(prefs.getString(_clave));

  Future<void> guardar(TemaApp tema) async {
    await prefs.setString(_clave, tema.name);
  }
}
