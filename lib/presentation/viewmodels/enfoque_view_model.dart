import 'dart:async';

import 'package:flutter/foundation.dart';

/// Cuenta regresiva del Modo enfoque (por defecto 25 minutos).
/// [tick] avanza un segundo; un Timer lo llama cada segundo mientras corre.
class EnfoqueViewModel extends ChangeNotifier {
  final int duracionSegundos;

  EnfoqueViewModel({this.duracionSegundos = 25 * 60})
    : _restante = duracionSegundos;

  int _restante;
  bool _corriendo = false;
  Timer? _timer;

  int get restanteSegundos => _restante;
  bool get corriendo => _corriendo;
  bool get completada => _restante <= 0;
  int get transcurridoSegundos => duracionSegundos - _restante;

  /// Fracción que falta (1 = recién iniciada, 0 = terminada).
  double get fraccionRestante =>
      duracionSegundos == 0 ? 0 : _restante / duracionSegundos;

  void iniciar() {
    if (_corriendo || completada) return;
    _corriendo = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    notifyListeners();
  }

  void pausar() {
    if (!_corriendo) return;
    _detener();
    notifyListeners();
  }

  void tick() {
    if (!_corriendo) return;
    _restante--;
    if (_restante <= 0) {
      _restante = 0;
      _detener();
    }
    notifyListeners();
  }

  /// Detiene la sesión y devuelve los minutos completos enfocados.
  int terminar() {
    _detener();
    notifyListeners();
    return transcurridoSegundos ~/ 60;
  }

  void _detener() {
    _timer?.cancel();
    _timer = null;
    _corriendo = false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
