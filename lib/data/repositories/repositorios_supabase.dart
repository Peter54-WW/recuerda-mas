import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../domain/entities/area_vida.dart';
import '../../domain/entities/configuracion_sistema.dart';
import '../../domain/entities/paso.dart';
import '../../domain/entities/preferencias_recordatorios.dart';
import '../../domain/entities/prioridad.dart';
import '../../domain/entities/sesion_enfoque.dart';
import '../../domain/entities/tarea.dart';
import '../../domain/repositories/areas_repository.dart';
import '../../domain/repositories/configuracion_repository.dart';
import '../../domain/repositories/recordatorios_repository.dart';
import '../../domain/repositories/tareas_repository.dart';

// Repositorios que guardan en Supabase. Las reglas RLS de la base deciden
// qué puede leer o cambiar cada rol; aquí solo se traduce entre las
// entidades de la app y las filas de las tablas.
//
// Al eliminar una cuenta, la base borra en cascada sus tareas, áreas y
// recordatorios; por eso los métodos eliminarDeUsuario no hacen nada.

/// Fecha sin hora <-> 'AAAA-MM-DD' (columna date).
String _dia(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime _leerDia(String s) {
  final p = s.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

/// Instante <-> texto ISO en UTC (columna timestamptz).
String? _instante(DateTime? d) => d?.toUtc().toIso8601String();

DateTime? _leerInstante(Object? s) =>
    s == null ? null : DateTime.parse(s as String).toLocal();

class TareasRepositorySupabase implements TareasRepository {
  final sb.SupabaseClient cliente;

  TareasRepositorySupabase(this.cliente);

  static Map<String, dynamic> _aFila(String usuarioId, Tarea t) => {
    'usuario_id': usuarioId,
    'id': t.id,
    'titulo': t.titulo,
    'area_id': t.area.id,
    'fecha': _dia(t.fecha),
    'minutos': t.minutos,
    'prioridad': t.prioridad.name,
    'hecha': t.hecha,
    'nota': t.nota,
    'pasos': [
      for (final p in t.pasos) {'titulo': p.titulo, 'hecho': p.hecho},
    ],
    'completada_en': _instante(t.completadaEn),
    if (t.creadaEn != null) 'creada_en': _instante(t.creadaEn),
    'archivada': t.archivada,
    'vence_en': _instante(t.venceEn),
    'enfoques': [
      for (final e in t.enfoques)
        {
          'fecha': _instante(e.fecha),
          'minutos': e.minutos,
          'inicio': _instante(e.inicioReal),
        },
    ],
  };

  static Tarea _aTarea(Map<String, dynamic> f) => Tarea(
    id: f['id'] as String,
    titulo: f['titulo'] as String,
    area: _areaProvisional(f['area_id'] as String),
    fecha: _leerDia(f['fecha'] as String),
    minutos: f['minutos'] as int?,
    prioridad: Prioridad.values.firstWhere(
      (p) => p.name == f['prioridad'],
      orElse: () => Prioridad.media,
    ),
    hecha: f['hecha'] as bool? ?? false,
    nota: f['nota'] as String? ?? '',
    pasos: [
      for (final p in (f['pasos'] as List<dynamic>? ?? const []))
        Paso(
          titulo: (p as Map)['titulo'] as String,
          hecho: p['hecho'] as bool? ?? false,
        ),
    ],
    completadaEn: _leerInstante(f['completada_en']),
    creadaEn: _leerInstante(f['creada_en']),
    archivada: f['archivada'] as bool? ?? false,
    venceEn: _leerInstante(f['vence_en']),
    enfoques: [
      for (final e in (f['enfoques'] as List<dynamic>? ?? const []))
        SesionEnfoque(
          fecha: _leerInstante((e as Map)['fecha'])!,
          minutos: e['minutos'] as int,
          inicioReal: _leerInstante(e['inicio']),
        ),
    ],
  );

  /// Igual que en el modelo local: las áreas de fábrica se reconocen; las
  /// demás salen provisionales y el ViewModel les pone nombre y color reales.
  static AreaVida _areaProvisional(String id) {
    for (final a in AreaVida.base) {
      if (a.id == id) return a;
    }
    return AreaVida(id: id, nombre: id, colorTema: 0xFF7A8CA0);
  }

  @override
  Future<List<Tarea>> obtenerTareas(String usuarioId) async {
    final filas = await cliente
        .from('tareas')
        .select()
        .eq('usuario_id', usuarioId)
        .order('fecha')
        .order('minutos', nullsFirst: false);
    return [for (final f in filas) _aTarea(f)];
  }

  /// Con RLS, solo un administrador recibe las de todos.
  @override
  Future<Map<String, List<Tarea>>> obtenerTodas() async {
    final filas = await cliente.from('tareas').select().order('fecha');
    final porUsuario = <String, List<Tarea>>{};
    for (final f in filas) {
      (porUsuario[f['usuario_id'] as String] ??= []).add(_aTarea(f));
    }
    return porUsuario;
  }

  @override
  Future<void> guardarTarea(String usuarioId, Tarea tarea) => cliente
      .from('tareas')
      .upsert(_aFila(usuarioId, tarea), onConflict: 'usuario_id,id');

  @override
  Future<void> eliminarTarea(String usuarioId, String tareaId) => cliente
      .from('tareas')
      .delete()
      .eq('usuario_id', usuarioId)
      .eq('id', tareaId);

  @override
  Future<void> eliminarTareasDeUsuario(String usuarioId) async {}
}

class AreasRepositorySupabase implements AreasRepository {
  final sb.SupabaseClient cliente;

  AreasRepositorySupabase(this.cliente);

  @override
  Future<List<AreaVida>> obtener(String usuarioId) async {
    final filas = await cliente
        .from('areas')
        .select()
        .eq('usuario_id', usuarioId)
        .order('orden');
    if (filas.isEmpty) return AreaVida.base;
    return [
      for (final f in filas)
        AreaVida(
          id: f['id'] as String,
          nombre: f['nombre'] as String,
          colorTema: (f['color_tema'] as num).toInt(),
          archivada: f['archivada'] as bool? ?? false,
        ),
    ];
  }

  /// Reemplaza la lista: guarda todas (con su orden) y borra las que ya no
  /// están. La base impide borrar un área que todavía tiene tareas.
  @override
  Future<void> guardar(String usuarioId, List<AreaVida> areas) async {
    await cliente.from('areas').upsert([
      for (var i = 0; i < areas.length; i++)
        {
          'usuario_id': usuarioId,
          'id': areas[i].id,
          'nombre': areas[i].nombre,
          'color_tema': areas[i].colorTema,
          'archivada': areas[i].archivada,
          'orden': i,
        },
    ], onConflict: 'usuario_id,id');

    final ids = [for (final a in areas) a.id];
    var borrar = cliente.from('areas').delete().eq('usuario_id', usuarioId);
    if (ids.isNotEmpty) {
      final lista = ids.map((id) => '"${id.replaceAll('"', '')}"').join(',');
      borrar = borrar.not('id', 'in', '($lista)');
    }
    await borrar;
  }

  @override
  Future<void> eliminarDeUsuario(String usuarioId) async {}
}

class RecordatoriosRepositorySupabase implements RecordatoriosRepository {
  final sb.SupabaseClient cliente;

  RecordatoriosRepositorySupabase(this.cliente);

  @override
  Future<PreferenciasRecordatorios> obtener(String usuarioId) async {
    final fila = await cliente
        .from('preferencias_recordatorios')
        .select()
        .eq('usuario_id', usuarioId)
        .maybeSingle();
    if (fila == null) return const PreferenciasRecordatorios();
    return PreferenciasRecordatorios(
      recordatorios: [
        for (final e in (fila['recordatorios'] as List<dynamic>))
          if (_leer(Map<String, dynamic>.from(e as Map)) case final r?) r,
      ],
      sinAvisosDesde: fila['sin_avisos_desde'] as int,
      sinAvisosHasta: fila['sin_avisos_hasta'] as int,
    );
  }

  static Recordatorio? _leer(Map<String, dynamic> j) {
    final tipo = TipoRecordatorio.values
        .where((t) => t.name == j['tipo'])
        .firstOrNull;
    if (tipo == null) return null;
    return Recordatorio(
      id: j['id'] as String? ?? tipo.name,
      tipo: tipo,
      minutos: j['minutos'] as int? ?? tipo.valorPorDefecto,
      activo: j['activo'] as bool? ?? true,
    );
  }

  @override
  Future<void> guardar(String usuarioId, PreferenciasRecordatorios prefs) =>
      cliente.from('preferencias_recordatorios').upsert({
        'usuario_id': usuarioId,
        'recordatorios': [
          for (final r in prefs.recordatorios)
            {
              'id': r.id,
              'tipo': r.tipo.name,
              'minutos': r.minutos,
              'activo': r.activo,
            },
        ],
        'sin_avisos_desde': prefs.sinAvisosDesde,
        'sin_avisos_hasta': prefs.sinAvisosHasta,
      });

  @override
  Future<void> eliminarDeUsuario(String usuarioId) async {}
}

class ConfiguracionRepositorySupabase implements ConfiguracionRepository {
  final sb.SupabaseClient cliente;

  ConfiguracionRepositorySupabase(this.cliente);

  @override
  Future<ConfiguracionSistema> obtener() async {
    final fila = await cliente
        .from('configuracion_sistema')
        .select()
        .maybeSingle();
    if (fila == null) return const ConfiguracionSistema();
    return ConfiguracionSistema(
      permitirRegistro: fila['permitir_registro'] as bool,
      sembrarTareasEjemplo: fila['sembrar_tareas_ejemplo'] as bool,
    );
  }

  /// Solo un administrador puede (RLS). Si otro rol lo intenta, la base no
  /// cambia ninguna fila y se avisa.
  @override
  Future<void> guardar(ConfiguracionSistema c) async {
    final filas = await cliente
        .from('configuracion_sistema')
        .update({
          'permitir_registro': c.permitirRegistro,
          'sembrar_tareas_ejemplo': c.sembrarTareasEjemplo,
        })
        .eq('id', true)
        .select();
    if (filas.isEmpty) {
      throw StateError('Sin permiso para cambiar la configuración');
    }
  }
}
