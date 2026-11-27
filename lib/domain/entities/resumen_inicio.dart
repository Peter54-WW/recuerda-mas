import 'tarea.dart';

class ResumenInicio {
  final String nombreUsuario;
  final int pendientesHoy;
  final List<Tarea> tareas;
  final int hechas;
  final int total;

  const ResumenInicio({
    required this.nombreUsuario,
    required this.pendientesHoy,
    required this.tareas,
    required this.hechas,
    required this.total,
  });

  /// Calcula el resumen a partir de todas las tareas del usuario.
  /// [tareas] del resultado = las próximas [limite] pendientes.
  factory ResumenInicio.desde({
    required String nombreUsuario,
    required List<Tarea> tareas,
    required DateTime ahora,
    int limite = 3,
  }) {
    final deHoy = tareas.where((t) => t.esDelDia(ahora)).toList();
    final pendientes = tareas.where((t) => !t.hecha).toList()
      ..sort((a, b) => a.momento.compareTo(b.momento));
    return ResumenInicio(
      nombreUsuario: nombreUsuario,
      pendientesHoy: deHoy.where((t) => !t.hecha).length,
      tareas: pendientes.take(limite).toList(),
      hechas: deHoy.where((t) => t.hecha).length,
      total: deHoy.length,
    );
  }

  /// Avance del día entre 0.0 y 1.0.
  double get progreso => total == 0 ? 0 : hechas / total;
}
