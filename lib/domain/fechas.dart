/// Utilidades de fechas sin hora, usadas por el progreso y la vista de
/// semana. Siempre construyen fechas con (año, mes, día) para no depender de
/// cambios de horario.
class Fechas {
  static DateTime dia(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime sumarDias(DateTime d, int n) =>
      DateTime(d.year, d.month, d.day + n);

  /// Lunes de la semana de [d] (las semanas van de lunes a domingo).
  static DateTime inicioSemana(DateTime d) =>
      DateTime(d.year, d.month, d.day - (d.weekday - 1));

  static bool mismoDia(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
