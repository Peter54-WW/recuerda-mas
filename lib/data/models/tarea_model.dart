import '../../domain/entities/area_vida.dart';
import '../../domain/entities/paso.dart';
import '../../domain/entities/prioridad.dart';
import '../../domain/entities/sesion_enfoque.dart';
import '../../domain/entities/tarea.dart';

/// Conversión Tarea <-> JSON para guardarla en disco.
class TareaModel {
  static Map<String, dynamic> toJson(Tarea t) => {
    'id': t.id,
    'titulo': t.titulo,
    'area': t.area.name,
    'fecha': t.fecha.toIso8601String(),
    'minutos': t.minutos,
    'prioridad': t.prioridad.name,
    'hecha': t.hecha,
    'nota': t.nota,
    'pasos': [
      for (final p in t.pasos) {'titulo': p.titulo, 'hecho': p.hecho},
    ],
    'completadaEn': t.completadaEn?.toIso8601String(),
    'creadaEn': t.creadaEn?.toIso8601String(),
    'archivada': t.archivada,
    'venceEn': t.venceEn?.toIso8601String(),
    'enfoques': [
      for (final e in t.enfoques)
        {
          'fecha': e.fecha.toIso8601String(),
          'minutos': e.minutos,
          'inicio': e.inicioReal?.toIso8601String(),
        },
    ],
  };

  static Tarea fromJson(Map<String, dynamic> json) => Tarea(
    id: json['id'] as String,
    titulo: json['titulo'] as String,
    area: _area(json['area'] as String?),
    fecha: DateTime.parse(json['fecha'] as String),
    minutos: json['minutos'] as int?,
    prioridad: Prioridad.values.firstWhere(
      (p) => p.name == json['prioridad'],
      orElse: () => Prioridad.media,
    ),
    hecha: json['hecha'] as bool? ?? false,
    nota: json['nota'] as String? ?? '',
    pasos: [
      for (final p in (json['pasos'] as List<dynamic>? ?? const []))
        Paso(
          titulo: (p as Map)['titulo'] as String,
          hecho: p['hecho'] as bool? ?? false,
        ),
    ],
    completadaEn: json['completadaEn'] == null
        ? null
        : DateTime.parse(json['completadaEn'] as String),
    creadaEn: json['creadaEn'] == null
        ? null
        : DateTime.parse(json['creadaEn'] as String),
    archivada: json['archivada'] as bool? ?? false,
    venceEn: json['venceEn'] == null
        ? null
        : DateTime.parse(json['venceEn'] as String),
    enfoques: [
      for (final e in (json['enfoques'] as List<dynamic>? ?? const []))
        SesionEnfoque(
          fecha: DateTime.parse((e as Map)['fecha'] as String),
          minutos: e['minutos'] as int,
          inicioReal: e['inicio'] == null
              ? null
              : DateTime.parse(e['inicio'] as String),
        ),
    ],
  );

  /// La tarea guarda solo el id del área. Las áreas de fábrica se reconocen
  /// aquí; las creadas por la persona salen como un área provisional que el
  /// ViewModel sustituye por la real (con su nombre y color actuales).
  static AreaVida _area(String? id) {
    for (final a in AreaVida.base) {
      if (a.id == id) return a;
    }
    final clave = id ?? AreaVida.trabajo.id;
    return AreaVida(id: clave, nombre: clave, colorTema: 0xFF7A8CA0);
  }
}
