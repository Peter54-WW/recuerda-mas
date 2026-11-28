import 'entities/preferencias_recordatorios.dart';
import 'entities/tarea.dart';
import 'fechas.dart';

/// Una notificación concreta que el teléfono debe mostrar en [cuando].
class Aviso {
  final int id;
  final DateTime cuando;
  final String titulo;
  final String cuerpo;

  const Aviso({
    required this.id,
    required this.cuando,
    required this.titulo,
    required this.cuerpo,
  });

  @override
  String toString() => 'Aviso($cuando, $titulo)';
}

/// Muestra (programa) avisos en el dispositivo. Cada llamada a [programar]
/// reemplaza todos los avisos anteriores.
abstract interface class ProgramadorAvisos {
  Future<void> programar(List<Aviso> avisos);

  Future<void> cancelarTodos();
}

/// Para plataformas sin notificaciones (web, pruebas).
class ProgramadorAvisosNulo implements ProgramadorAvisos {
  const ProgramadorAvisosNulo();

  @override
  Future<void> programar(List<Aviso> avisos) async {}

  @override
  Future<void> cancelarTodos() async {}
}

/// Convierte las preferencias de recordatorios y las tareas en la lista de
/// avisos de los próximos [dias] días. Es puro (no toca el dispositivo) para
/// poder probarlo.
///
///  - Resumen de la mañana y Cierre del día: cada día a su hora.
///  - Resumen semanal: los lunes a su hora.
///  - Antes de cada tarea: N minutos antes de cada tarea pendiente con hora,
///    otro a la hora exacta y, si no tiene fecha límite, otro 30 minutos
///    después por si sigue pendiente.
///  - Fecha límite: 15 minutos antes y al vencer.
///  - El resumen de la mañana también cuenta las tareas vencidas.
///
/// Respeta el horario sin avisos y se queda con los [maximo] más próximos
/// (Android limita cuántas alarmas puede tener una app).
class PlanificadorAvisos {
  static const dias = 7;
  static const maximo = 60;

  /// Minutos antes de la fecha límite en que se avisa.
  static const antesDeVencer = 15;

  /// Minutos después de su hora en que se avisa que una tarea sin fecha
  /// límite sigue pendiente.
  static const despuesDeVencer = 30;

  static List<Aviso> planificar({
    required PreferenciasRecordatorios preferencias,
    required List<Tarea> tareas,
    required DateTime ahora,
  }) {
    final hoy = Fechas.dia(ahora);
    final pendientes = [
      for (final t in tareas)
        if (!t.hecha && !t.archivada) t,
    ];
    List<Tarea> delDia(DateTime d) => [
      for (final t in pendientes)
        if (Fechas.mismoDia(t.fecha, d)) t,
    ]..sort((a, b) => (a.minutos ?? 24 * 60).compareTo(b.minutos ?? 24 * 60));

    final avisos = <({DateTime cuando, String titulo, String cuerpo})>[];
    void agregar(DateTime cuando, String titulo, String cuerpo) {
      if (!cuando.isAfter(ahora)) return;
      if (preferencias.enSilencio(cuando.hour * 60 + cuando.minute)) return;
      avisos.add((cuando: cuando, titulo: titulo, cuerpo: cuerpo));
    }

    for (final r in preferencias.recordatorios) {
      if (!r.activo) continue;
      for (var i = 0; i < dias; i++) {
        final dia = Fechas.sumarDias(hoy, i);
        // Con el constructor (no con add) para que un cambio de horario
        // de verano no corra la hora.
        DateTime enMinuto(int m) =>
            DateTime(dia.year, dia.month, dia.day, 0, m);
        final aLaHora = enMinuto(r.minutos);
        switch (r.tipo) {
          case TipoRecordatorio.resumenManana:
            final lista = delDia(dia);
            // Vencidas de días anteriores (o cuya fecha límite ya pasó a la
            // hora del resumen), para que no se olviden.
            final vencidas = [
              for (final t in pendientes)
                if (!lista.contains(t) && t.vencidaEn(aLaHora)) t,
            ]..sort((a, b) => a.limite.compareTo(b.limite));
            agregar(aLaHora, 'Buenos días', _resumenManana(lista, vencidas));
          case TipoRecordatorio.cierreDelDia:
            final lista = delDia(dia);
            agregar(
              aLaHora,
              'Cierre del día',
              lista.isEmpty
                  ? 'Completaste todo lo de hoy. ¡Bien hecho!'
                  : 'Te quedan ${_tareas(lista.length)} de hoy: '
                        '${_titulos(lista)}',
            );
          case TipoRecordatorio.resumenSemanal:
            if (dia.weekday != DateTime.monday) continue;
            final fin = Fechas.sumarDias(dia, 7);
            final n = pendientes
                .where((t) => !t.fecha.isBefore(dia) && t.fecha.isBefore(fin))
                .length;
            agregar(
              aLaHora,
              'Tu semana',
              n == 0
                  ? 'No tienes tareas pendientes esta semana.'
                  : 'Esta semana tienes ${_tareas(n)} pendientes.',
            );
          case TipoRecordatorio.antesDeTarea:
            for (final t in delDia(dia)) {
              final m = t.minutos;
              if (m == null) continue;
              agregar(
                enMinuto(m - r.minutos),
                t.titulo,
                'Empieza en ${r.minutos} min · ${t.area.nombre}',
              );
            }
        }
      }
    }

    // Además del aviso anticipado, uno a la hora exacta de cada tarea (una
    // sola vez por tarea). Así también avisa cuando la tarea se crea con
    // menos anticipación que la configurada. Y si la tarea no tiene fecha
    // límite, otro [despuesDeVencer] minutos después de su hora por si sigue
    // pendiente (al completarla se reprograma y desaparece).
    if (preferencias.estaActivo(TipoRecordatorio.antesDeTarea)) {
      for (var i = 0; i < dias; i++) {
        final dia = Fechas.sumarDias(hoy, i);
        for (final t in delDia(dia)) {
          final m = t.minutos;
          if (m == null) continue;
          agregar(
            DateTime(dia.year, dia.month, dia.day, 0, m),
            t.titulo,
            'Es hora · ${t.area.nombre}',
          );
          if (t.venceEn == null) {
            agregar(
              DateTime(dia.year, dia.month, dia.day, 0, m + despuesDeVencer),
              '⚠️ ${t.titulo}',
              'Vencida hace $despuesDeVencer min · ${t.area.nombre}',
            );
          }
        }
      }
    }

    // Fecha límite: aviso [antesDeVencer] minutos antes y otro al vencer.
    // No depende de los recordatorios: la persona la puso a propósito.
    final finVentana = Fechas.sumarDias(hoy, dias);
    for (final t in pendientes) {
      final vence = t.venceEn;
      if (vence == null || !vence.isBefore(finVentana)) continue;
      agregar(
        vence.subtract(const Duration(minutes: antesDeVencer)),
        t.titulo,
        'Vence en $antesDeVencer min · ${t.area.nombre}',
      );
      agregar(vence, '⚠️ ${t.titulo}', 'Se venció · ${t.area.nombre}');
    }

    avisos.sort((a, b) => a.cuando.compareTo(b.cuando));
    return [
      for (var i = 0; i < avisos.length && i < maximo; i++)
        Aviso(
          id: i + 1,
          cuando: avisos[i].cuando,
          titulo: avisos[i].titulo,
          cuerpo: avisos[i].cuerpo,
        ),
    ];
  }

  static String _tareas(int n) => n == 1 ? '1 tarea' : '$n tareas';

  static String _vencidas(int n) => n == 1 ? '1 vencida' : '$n vencidas';

  static String _resumenManana(List<Tarea> hoy, List<Tarea> vencidas) {
    if (hoy.isEmpty && vencidas.isEmpty) {
      return 'Hoy no tienes tareas pendientes.';
    }
    if (vencidas.isEmpty) {
      return 'Hoy tienes ${_tareas(hoy.length)}: ${_titulos(hoy)}';
    }
    if (hoy.isEmpty) {
      return 'Tienes ${_tareas(vencidas.length)} '
          '${vencidas.length == 1 ? 'vencida' : 'vencidas'}: '
          '${_titulos(vencidas)}';
    }
    return 'Hoy tienes ${_tareas(hoy.length)} y ${_vencidas(vencidas.length)}: '
        '${_titulos([...hoy, ...vencidas])}';
  }

  /// Hasta 3 títulos y "y N más".
  static String _titulos(List<Tarea> lista) {
    final primeras = lista.take(3).map((t) => t.titulo).join(', ');
    final resto = lista.length - 3;
    return resto > 0 ? '$primeras y $resto más' : primeras;
  }
}
