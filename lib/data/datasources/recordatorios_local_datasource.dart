import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/preferencias_recordatorios.dart';

/// Guarda los recordatorios de cada usuario.
///
/// Formato actual: una lista de recordatorios (id, tipo, minutos, activo) y el
/// horario de silencio. Las cuentas guardadas con el formato anterior (solo
/// los tipos activos y una anticipación) se migran al leerlas.
class RecordatoriosLocalDataSource {
  static const _prefijo = 'recuerda_mas.recordatorios.';

  final SharedPreferences prefs;

  RecordatoriosLocalDataSource(this.prefs);

  PreferenciasRecordatorios obtener(String usuarioId) {
    final raw = prefs.getString('$_prefijo$usuarioId');
    if (raw == null) return const PreferenciasRecordatorios();
    final json = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    const base = PreferenciasRecordatorios();
    final desde = json['sinAvisosDesde'] as int? ?? base.sinAvisosDesde;
    final hasta = json['sinAvisosHasta'] as int? ?? base.sinAvisosHasta;

    final lista = json['recordatorios'];
    if (lista is List) {
      return PreferenciasRecordatorios(
        recordatorios: [
          for (final e in lista)
            if (_leer(Map<String, dynamic>.from(e as Map)) case final r?) r,
        ],
        sinAvisosDesde: desde,
        sinAvisosHasta: hasta,
      );
    }

    // Formato anterior.
    final activos = {
      for (final nombre in (json['activos'] as List<dynamic>? ?? const []))
        nombre as String,
    };
    final antes = json['minutosAntes'] as int? ?? 15;
    return PreferenciasRecordatorios(
      recordatorios: [
        for (final tipo in TipoRecordatorio.values)
          Recordatorio(
            id: tipo.name,
            tipo: tipo,
            minutos: tipo == TipoRecordatorio.antesDeTarea
                ? antes
                : tipo.valorPorDefecto,
            activo: activos.contains(tipo.name),
          ),
      ],
      sinAvisosDesde: desde,
      sinAvisosHasta: hasta,
    );
  }

  static Recordatorio? _leer(Map<String, dynamic> json) {
    final tipo = TipoRecordatorio.values
        .where((t) => t.name == json['tipo'])
        .firstOrNull;
    final id = json['id'] as String?;
    if (tipo == null || id == null) return null;
    return Recordatorio(
      id: id,
      tipo: tipo,
      minutos: json['minutos'] as int? ?? tipo.valorPorDefecto,
      activo: json['activo'] as bool? ?? true,
    );
  }

  Future<void> guardar(String usuarioId, PreferenciasRecordatorios p) async {
    await prefs.setString(
      '$_prefijo$usuarioId',
      jsonEncode({
        'recordatorios': [
          for (final r in p.recordatorios)
            {
              'id': r.id,
              'tipo': r.tipo.name,
              'minutos': r.minutos,
              'activo': r.activo,
            },
        ],
        'sinAvisosDesde': p.sinAvisosDesde,
        'sinAvisosHasta': p.sinAvisosHasta,
      }),
    );
  }

  Future<void> eliminarDeUsuario(String usuarioId) async {
    await prefs.remove('$_prefijo$usuarioId');
  }
}
