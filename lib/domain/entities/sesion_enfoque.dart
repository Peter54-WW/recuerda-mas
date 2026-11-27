/// Una sesión de Modo enfoque dedicada a una tarea.
///
/// Guarda cuándo empezó y cuándo terminó, para poder consultar el historial
/// y calcular el progreso. La relación con el usuario es implícita: las
/// sesiones viven dentro de las tareas de cada usuario.
class SesionEnfoque {
  /// Momento en que terminó la sesión (fecha y hora de término).
  final DateTime fecha;

  /// Minutos completos enfocados.
  final int minutos;

  /// Momento en que empezó, si se registró. Las sesiones guardadas antes de
  /// que existiera este dato lo calculan a partir de [fecha] y [minutos].
  final DateTime? inicioReal;

  const SesionEnfoque({
    required this.fecha,
    required this.minutos,
    this.inicioReal,
  });

  DateTime get fin => fecha;

  DateTime get inicio =>
      inicioReal ?? fecha.subtract(Duration(minutes: minutos));
}
