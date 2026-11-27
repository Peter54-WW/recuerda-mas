enum TipoRecordatorio {
  resumenManana('Resumen de la mañana'),
  antesDeTarea('Antes de cada tarea'),
  cierreDelDia('Cierre del día'),
  resumenSemanal('Resumen semanal');

  final String nombre;

  const TipoRecordatorio(this.nombre);

  /// true: el valor es la hora del día (minutos desde medianoche).
  /// false ([antesDeTarea]): el valor son los minutos de anticipación.
  bool get usaHoraDelDia => this != antesDeTarea;

  /// Hora (o anticipación) con la que se propone al crear uno nuevo.
  int get valorPorDefecto => switch (this) {
    TipoRecordatorio.resumenManana => 8 * 60,
    TipoRecordatorio.antesDeTarea => 15,
    TipoRecordatorio.cierreDelDia => 21 * 60,
    TipoRecordatorio.resumenSemanal => 9 * 60,
  };
}

/// Un aviso que la persona programa: de qué tipo es, a qué hora y si está
/// activo.
class Recordatorio {
  /// Los cuatro de fábrica usan el nombre del tipo como id.
  final String id;
  final TipoRecordatorio tipo;

  /// Hora del día en minutos desde medianoche (9:00 = 540) o, si el tipo es
  /// [TipoRecordatorio.antesDeTarea], minutos de anticipación.
  final int minutos;
  final bool activo;

  const Recordatorio({
    required this.id,
    required this.tipo,
    required this.minutos,
    this.activo = true,
  });

  Recordatorio copyWith({TipoRecordatorio? tipo, int? minutos, bool? activo}) =>
      Recordatorio(
        id: id,
        tipo: tipo ?? this.tipo,
        minutos: minutos ?? this.minutos,
        activo: activo ?? this.activo,
      );
}

/// Cuándo quiere recibir avisos la persona (pantalla Recordatorios).
class PreferenciasRecordatorios {
  /// Avisos con los que empieza una cuenta nueva.
  static const List<Recordatorio> porDefecto = [
    Recordatorio(
      id: 'resumenManana',
      tipo: TipoRecordatorio.resumenManana,
      minutos: 8 * 60,
    ),
    Recordatorio(
      id: 'antesDeTarea',
      tipo: TipoRecordatorio.antesDeTarea,
      minutos: 15,
    ),
    Recordatorio(
      id: 'cierreDelDia',
      tipo: TipoRecordatorio.cierreDelDia,
      minutos: 21 * 60,
      activo: false,
    ),
    Recordatorio(
      id: 'resumenSemanal',
      tipo: TipoRecordatorio.resumenSemanal,
      minutos: 9 * 60,
    ),
  ];

  static const horarioSilencioDesde = 22 * 60;
  static const horarioSilencioHasta = 7 * 60;

  final List<Recordatorio> recordatorios;

  /// Horario sin avisos (minutos desde medianoche). Por defecto 22:00 a 07:00.
  final int sinAvisosDesde;
  final int sinAvisosHasta;

  const PreferenciasRecordatorios({
    this.recordatorios = porDefecto,
    this.sinAvisosDesde = horarioSilencioDesde,
    this.sinAvisosHasta = horarioSilencioHasta,
  });

  /// Tipos que tienen al menos un aviso activo.
  Set<TipoRecordatorio> get activos => {
    for (final r in recordatorios)
      if (r.activo) r.tipo,
  };

  bool estaActivo(TipoRecordatorio tipo) =>
      recordatorios.any((r) => r.tipo == tipo && r.activo);

  Recordatorio? porId(String id) {
    for (final r in recordatorios) {
      if (r.id == id) return r;
    }
    return null;
  }

  PreferenciasRecordatorios _con({
    List<Recordatorio>? recordatorios,
    int? sinAvisosDesde,
    int? sinAvisosHasta,
  }) => PreferenciasRecordatorios(
    recordatorios: recordatorios ?? this.recordatorios,
    sinAvisosDesde: sinAvisosDesde ?? this.sinAvisosDesde,
    sinAvisosHasta: sinAvisosHasta ?? this.sinAvisosHasta,
  );

  /// Activa o desactiva el aviso de fábrica de ese tipo.
  PreferenciasRecordatorios alternar(TipoRecordatorio tipo) =>
      alternarPorId(tipo.name);

  PreferenciasRecordatorios alternarPorId(String id) => _con(
    recordatorios: [
      for (final r in recordatorios)
        if (r.id == id) r.copyWith(activo: !r.activo) else r,
    ],
  );

  /// Agrega el aviso o, si ya existe uno con ese id, lo reemplaza.
  PreferenciasRecordatorios guardar(Recordatorio nuevo) {
    final existe = recordatorios.any((r) => r.id == nuevo.id);
    return _con(
      recordatorios: existe
          ? [
              for (final r in recordatorios)
                if (r.id == nuevo.id) nuevo else r,
            ]
          : [...recordatorios, nuevo],
    );
  }

  PreferenciasRecordatorios eliminar(String id) => _con(
    recordatorios: [
      for (final r in recordatorios)
        if (r.id != id) r,
    ],
  );

  PreferenciasRecordatorios conSilencio(int desde, int hasta) =>
      _con(sinAvisosDesde: desde, sinAvisosHasta: hasta);

  /// ¿La hora [minutosDelDia] cae dentro del horario sin avisos?
  /// El horario puede cruzar la medianoche (22:00 a 07:00): en ese caso es
  /// silencio desde las 22:00 hasta el final del día y desde las 00:00 hasta
  /// las 07:00. Si inicio y fin son iguales no hay horario de silencio.
  bool enSilencio(int minutosDelDia) {
    final m = minutosDelDia % (24 * 60);
    if (sinAvisosDesde == sinAvisosHasta) return false;
    if (sinAvisosDesde < sinAvisosHasta) {
      return m >= sinAvisosDesde && m < sinAvisosHasta;
    }
    return m >= sinAvisosDesde || m < sinAvisosHasta;
  }

  /// ¿Este aviso sonaría? Está activo y su hora no cae en el silencio.
  /// "Antes de cada tarea" depende de la hora de la tarea, así que se
  /// comprueba aparte con [enSilencio] al programarlo.
  bool sonaria(Recordatorio r) {
    if (!r.activo) return false;
    if (!r.tipo.usaHoraDelDia) return true;
    return !enSilencio(r.minutos);
  }
}
