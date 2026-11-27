import '../fechas.dart';
import 'area_vida.dart';
import 'tarea.dart';

/// Estadísticas de la semana actual (lunes a domingo) y rachas.
class Progreso {
  /// Tareas hechas en total.
  final int totalHechas;

  /// Días seguidos, hasta hoy (o ayer si hoy aún no hay nada hecho), con al
  /// menos una tarea completada.
  final int racha;

  /// De las tareas de la semana que ya vencieron o están hechas
  /// ([considerados]), cuántas se completaron a tiempo.
  final int aTiempo;
  final int considerados;

  /// Minutos de Modo enfoque de la semana.
  final int minutosEnfoque;

  /// Tareas hechas por día, de lunes (0) a domingo (6).
  final List<int> hechasPorDia;

  /// Área con más tareas hechas cada día; null si no hubo ninguna.
  final List<AreaVida?> areaPorDia;

  final DateTime inicioSemana;

  const Progreso({
    required this.totalHechas,
    required this.racha,
    required this.aTiempo,
    required this.considerados,
    required this.minutosEnfoque,
    required this.hechasPorDia,
    required this.areaPorDia,
    required this.inicioSemana,
  });

  int get porcentaje =>
      considerados == 0 ? 0 : (aTiempo * 100 / considerados).round();

  factory Progreso.desde(List<Tarea> tareas, DateTime ahora) {
    final hoy = Fechas.dia(ahora);
    final lunes = Fechas.inicioSemana(hoy);
    final siguiente = Fechas.sumarDias(lunes, 7);
    final hechas = [
      for (final t in tareas)
        if (t.hecha) t,
    ];

    final diasConHechas = {for (final t in hechas) t.diaCompletada};
    var cursor = diasConHechas.contains(hoy) ? hoy : Fechas.sumarDias(hoy, -1);
    var racha = 0;
    while (diasConHechas.contains(cursor)) {
      racha++;
      cursor = Fechas.sumarDias(cursor, -1);
    }

    final porDia = <int>[];
    final areas = <AreaVida?>[];
    for (var i = 0; i < 7; i++) {
      final dia = Fechas.sumarDias(lunes, i);
      final delDia = [
        for (final t in hechas)
          if (Fechas.mismoDia(t.diaCompletada, dia)) t,
      ];
      porDia.add(delDia.length);
      AreaVida? dominante;
      var mejor = 0;
      for (final area in AreaVida.values) {
        final n = delDia.where((t) => t.area == area).length;
        if (n > mejor) {
          mejor = n;
          dominante = area;
        }
      }
      areas.add(dominante);
    }

    final semana = [
      for (final t in tareas)
        if (!Fechas.dia(t.fecha).isBefore(lunes) &&
            Fechas.dia(t.fecha).isBefore(siguiente))
          t,
    ];
    final considerados = [
      for (final t in semana)
        if (t.hecha || Fechas.dia(t.fecha).isBefore(hoy)) t,
    ];
    final aTiempo = considerados
        .where((t) => t.hecha && !t.diaCompletada.isAfter(Fechas.dia(t.fecha)))
        .length;

    var minutos = 0;
    for (final t in tareas) {
      for (final s in t.enfoques) {
        final dia = Fechas.dia(s.fecha);
        if (!dia.isBefore(lunes) && dia.isBefore(siguiente)) {
          minutos += s.minutos;
        }
      }
    }

    return Progreso(
      totalHechas: hechas.length,
      racha: racha,
      aTiempo: aTiempo,
      considerados: considerados.length,
      minutosEnfoque: minutos,
      hechasPorDia: porDia,
      areaPorDia: areas,
      inicioSemana: lunes,
    );
  }
}
