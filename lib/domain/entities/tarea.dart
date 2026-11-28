import '../fechas.dart';
import 'area_vida.dart';
import 'paso.dart';
import 'prioridad.dart';
import 'sesion_enfoque.dart';

class Tarea {
  final String id;
  final String titulo;
  final AreaVida area;

  /// Día de la tarea (solo fecha, sin hora).
  final DateTime fecha;

  /// Hora como minutos desde medianoche (9:00 = 540). Null = sin hora.
  final int? minutos;
  final Prioridad prioridad;
  final bool hecha;
  final String nota;
  final List<Paso> pasos;

  /// Cuándo se marcó como hecha. Null si está pendiente o si se guardó antes
  /// de que existiera este dato (en ese caso se usa [fecha]).
  final DateTime? completadaEn;

  /// Cuándo se creó. Null en tareas guardadas antes de que existiera este
  /// dato (en ese caso se usa [fecha]).
  final DateTime? creadaEn;

  /// Una tarea archivada sale de las listas pero conserva su historial
  /// (cuenta en el progreso y en el historial de enfoque).
  final bool archivada;

  /// Sesiones de Modo enfoque dedicadas a esta tarea.
  final List<SesionEnfoque> enfoques;

  /// Fecha y hora límite (opcional). Se avisa 15 minutos antes y cuando se
  /// vence. Si no hay, la tarea se considera vencida al pasar su hora (o su
  /// día, si no tiene hora).
  final DateTime? venceEn;

  const Tarea({
    required this.id,
    required this.titulo,
    required this.area,
    required this.fecha,
    this.minutos,
    this.prioridad = Prioridad.media,
    this.hecha = false,
    this.nota = '',
    this.pasos = const [],
    this.completadaEn,
    this.creadaEn,
    this.archivada = false,
    this.enfoques = const [],
    this.venceEn,
  });

  /// Copia con los campos indicados. Para quitar la hora usa
  /// `quitarHora: true` (pasar `minutos: null` significa "no cambiar").
  /// Igual para el vencimiento: `quitarVencimiento: true`.
  /// No toca [completadaEn] ni [enfoques]: para eso están [conHecha] y
  /// [conEnfoque].
  Tarea copyWith({
    String? titulo,
    AreaVida? area,
    DateTime? fecha,
    int? minutos,
    bool quitarHora = false,
    Prioridad? prioridad,
    bool? hecha,
    String? nota,
    List<Paso>? pasos,
    bool? archivada,
    DateTime? venceEn,
    bool quitarVencimiento = false,
  }) => Tarea(
    id: id,
    titulo: titulo ?? this.titulo,
    area: area ?? this.area,
    fecha: fecha ?? this.fecha,
    minutos: quitarHora ? null : (minutos ?? this.minutos),
    prioridad: prioridad ?? this.prioridad,
    hecha: hecha ?? this.hecha,
    nota: nota ?? this.nota,
    pasos: pasos ?? this.pasos,
    completadaEn: completadaEn,
    creadaEn: creadaEn,
    archivada: archivada ?? this.archivada,
    enfoques: enfoques,
    venceEn: quitarVencimiento ? null : (venceEn ?? this.venceEn),
  );

  /// Marca o desmarca la tarea y registra el momento en que se completó.
  Tarea conHecha(bool valor, DateTime ahora) => Tarea(
    id: id,
    titulo: titulo,
    area: area,
    fecha: fecha,
    minutos: minutos,
    prioridad: prioridad,
    hecha: valor,
    nota: nota,
    pasos: pasos,
    completadaEn: valor ? ahora : null,
    creadaEn: creadaEn,
    archivada: archivada,
    enfoques: enfoques,
    venceEn: venceEn,
  );

  Tarea conEnfoque(SesionEnfoque sesion) => Tarea(
    id: id,
    titulo: titulo,
    area: area,
    fecha: fecha,
    minutos: minutos,
    prioridad: prioridad,
    hecha: hecha,
    nota: nota,
    pasos: pasos,
    completadaEn: completadaEn,
    creadaEn: creadaEn,
    archivada: archivada,
    enfoques: [...enfoques, sesion],
    venceEn: venceEn,
  );

  bool esDelDia(DateTime dia) =>
      fecha.year == dia.year &&
      fecha.month == dia.month &&
      fecha.day == dia.day;

  /// Día en que se completó (solo fecha). Si no se guardó, cuenta el día de
  /// la tarea.
  DateTime get diaCompletada => Fechas.dia(completadaEn ?? fecha);

  /// Cuándo se creó, con el día de la tarea como respaldo.
  DateTime get creada => creadaEn ?? fecha;

  /// Minutos totales de enfoque dedicados a esta tarea.
  int get minutosEnfocados => enfoques.fold(0, (suma, s) => suma + s.minutos);

  /// Una tarea hecha o con sesiones de enfoque no se elimina del todo: se
  /// archiva, para no perder el historial que alimenta el progreso.
  bool get sePuedeEliminar => !hecha && enfoques.isEmpty;

  /// Momento a partir del cual la tarea cuenta como vencida: su fecha
  /// límite si tiene; si no, su hora; si tampoco, el final de su día.
  DateTime get limite =>
      venceEn ??
      (minutos != null
          ? DateTime(fecha.year, fecha.month, fecha.day, 0, minutos!)
          : DateTime(fecha.year, fecha.month, fecha.day + 1));

  /// Pendiente (ni hecha ni archivada) y con su [limite] ya pasado.
  bool vencidaEn(DateTime ahora) =>
      !hecha && !archivada && !limite.isAfter(ahora);

  /// Instante usado para ordenar. Las tareas sin hora van al final del día.
  DateTime get momento => DateTime(
    fecha.year,
    fecha.month,
    fecha.day,
  ).add(Duration(minutes: minutos ?? 24 * 60 - 1));
}
