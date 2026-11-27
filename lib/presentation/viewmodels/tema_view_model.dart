import 'package:flutter/foundation.dart';

import '../../domain/entities/tema_app.dart';
import '../../domain/usecases/guardar_tema.dart';
import '../../domain/usecases/obtener_tema.dart';

/// Apariencia elegida (claro, oscuro o automático).
class TemaViewModel extends ChangeNotifier {
  final ObtenerTema obtenerTema;
  final GuardarTema guardarTema;

  TemaViewModel({required this.obtenerTema, required this.guardarTema});

  TemaApp _tema = TemaApp.claro;

  TemaApp get tema => _tema;

  Future<void> cargar() async {
    try {
      _tema = await obtenerTema();
    } catch (_) {
      _tema = TemaApp.claro;
    }
    notifyListeners();
  }

  Future<void> cambiar(TemaApp nuevo) async {
    if (nuevo == _tema) return;
    _tema = nuevo;
    notifyListeners();
    try {
      await guardarTema(nuevo);
    } catch (_) {
      // Si no se pudo guardar, la elección sigue valiendo en esta sesión.
    }
  }
}
