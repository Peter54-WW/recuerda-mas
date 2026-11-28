import '../../domain/entities/preferencias_recordatorios.dart';
import '../../domain/entities/prioridad.dart';
import '../../domain/entities/tarea.dart';

/// Textos de fechas, horas y conteos en español.
class Formato {
  static const _dias = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

  static String hora(int minutos) =>
      '${minutos ~/ 60}:${(minutos % 60).toString().padLeft(2, '0')}';

  static const _meses = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  /// Iniciales de los días, de lunes a domingo.
  static const inicialesDias = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  static String mes(DateTime fecha) => _meses[fecha.month - 1];

  /// "Semana del 14 al 20" o, si cruza de mes, "Semana del 28 al 4 de oct".
  static String rangoSemana(DateTime lunes) {
    final domingo = DateTime(lunes.year, lunes.month, lunes.day + 6);
    if (domingo.month == lunes.month) {
      return 'Semana del ${lunes.day} al ${domingo.day}';
    }
    final corto = mes(domingo).substring(0, 3).toLowerCase();
    return 'Semana del ${lunes.day} al ${domingo.day} de $corto';
  }

  /// "4h 10m", "45m" o "0m".
  static String duracion(int minutos) {
    final h = minutos ~/ 60;
    final m = minutos % 60;
    if (h == 0) return '${m}m';
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  /// "18:24" para el reloj del Modo enfoque.
  static String reloj(int segundos) =>
      '${(segundos ~/ 60).toString().padLeft(2, '0')}:'
      '${(segundos % 60).toString().padLeft(2, '0')}';

  static String pendientes(int n) => n == 1 ? '1 pendiente' : '$n pendientes';

  /// "Hoy", "Mañana", "Ayer" o "Jue 12".
  static String fechaCorta(DateTime fecha, DateTime ahora) {
    final a = DateTime.utc(fecha.year, fecha.month, fecha.day);
    final b = DateTime.utc(ahora.year, ahora.month, ahora.day);
    switch (a.difference(b).inDays) {
      case 0:
        return 'Hoy';
      case 1:
        return 'Mañana';
      case -1:
        return 'Ayer';
      default:
        return '${_dias[fecha.weekday - 1]} ${fecha.day}';
    }
  }

  /// "Vence hoy 18:00" / "Venció ayer 18:00" para la fecha límite.
  static String vencimiento(DateTime vence, DateTime ahora) {
    final verbo = vence.isAfter(ahora) ? 'Vence' : 'Venció';
    final dia = fechaCorta(vence, ahora).toLowerCase();
    return '$verbo $dia ${hora(vence.hour * 60 + vence.minute)}';
  }

  static String _prioridad(Prioridad p) =>
      p == Prioridad.alta ? 'Alta prioridad' : p.nombre;

  /// Tarjetas de Inicio: "Hoy · Alta prioridad".
  static String detalle(Tarea t, DateTime ahora) =>
      '${fechaCorta(t.fecha, ahora)} · ${_prioridad(t.prioridad)}';

  /// Filas de la lista: "9:00 · Trabajo" o "Sin hora · Hogar".
  static String filaLista(Tarea t) =>
      '${t.minutos == null ? 'Sin hora' : hora(t.minutos!)} · ${t.area.nombre}';

  /// "Hoy 9:00", "Mañana 10:00" o, sin hora, solo "Vie 19".
  static String cuando(Tarea t, DateTime ahora) {
    final dia = fechaCorta(t.fecha, ahora);
    return t.minutos == null ? dia : '$dia ${hora(t.minutos!)}';
  }

  /// Cabecera del detalle: "Hoy a las 9:00 · Alta prioridad".
  static String cabeceraDetalle(Tarea t, DateTime ahora) {
    final dia = fechaCorta(t.fecha, ahora);
    final cuando = t.minutos == null ? dia : '$dia a las ${hora(t.minutos!)}';
    return '$cuando · ${_prioridad(t.prioridad)}';
  }

  /// "9:30 – 9:55" (hora de inicio y de término de una sesión).
  static String rangoHoras(DateTime inicio, DateTime fin) =>
      '${hora(inicio.hour * 60 + inicio.minute)} – '
      '${hora(fin.hour * 60 + fin.minute)}';

  /// "Hoy", "Ayer" o "Jue 12 de Septiembre" para agrupar el historial.
  static String diaLargo(DateTime fecha, DateTime ahora) {
    final corto = fechaCorta(fecha, ahora);
    if (corto == 'Hoy' || corto == 'Ayer' || corto == 'Mañana') return corto;
    return '$corto de ${mes(fecha)}';
  }

  /// Texto de un recordatorio: "Todos los días a las 8:00", "15 minutos antes".
  static String recordatorio(Recordatorio r) => switch (r.tipo) {
    TipoRecordatorio.resumenManana ||
    TipoRecordatorio.cierreDelDia => 'Todos los días a las ${hora(r.minutos)}',
    TipoRecordatorio.antesDeTarea => '${r.minutos} minutos antes',
    TipoRecordatorio.resumenSemanal => 'Domingos a las ${hora(r.minutos)}',
  };
}
