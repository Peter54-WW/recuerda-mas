import '../fechas.dart';
import 'area_vida.dart';
import 'sesion_enfoque.dart';
import 'tarea.dart';

/// Una sesión de enfoque junto con la tarea a la que pertenece.
class SesionDeHistorial {
  final SesionEnfoque sesion;
  final String tareaId;
  final String tareaTitulo;
  final AreaVida area;

  const SesionDeHistorial({
    required this.sesion,
    required this.tareaId,
    required this.tareaTitulo,
    required this.area,
  });
}

/// Historial de sesiones de enfoque, de la más reciente a la más antigua,
/// con sus totales. Incluye las tareas archivadas.
class HistorialEnfoque {
  final List<SesionDeHistorial> sesiones;
  final int minutosHoy;
  final int minutosSemana;
  final int minutosTotal;

  const HistorialEnfoque({
    required this.sesiones,
    required this.minutosHoy,
    required this.minutosSemana,
    required this.minutosTotal,
  });

  factory HistorialEnfoque.desde(List<Tarea> tareas, DateTime ahora) {
    final hoy = Fechas.dia(ahora);
    final lunes = Fechas.inicioSemana(hoy);
    final siguiente = Fechas.sumarDias(lunes, 7);
    final lista = [
      for (final t in tareas)
        for (final s in t.enfoques)
          SesionDeHistorial(
            sesion: s,
            tareaId: t.id,
            tareaTitulo: t.titulo,
            area: t.area,
          ),
    ]..sort((a, b) => b.sesion.fin.compareTo(a.sesion.fin));

    var h = 0, s = 0, total = 0;
    for (final x in lista) {
      final dia = Fechas.dia(x.sesion.fin);
      total += x.sesion.minutos;
      if (!dia.isBefore(lunes) && dia.isBefore(siguiente))
        s += x.sesion.minutos;
      if (Fechas.mismoDia(dia, hoy)) h += x.sesion.minutos;
    }
    return HistorialEnfoque(
      sesiones: lista,
      minutosHoy: h,
      minutosSemana: s,
      minutosTotal: total,
    );
  }
}
