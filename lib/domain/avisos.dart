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
///    y otro a la hora exacta de la tarea.
///
/// Respeta el horario sin avisos y se queda con los [maximo] más próximos
/// (Android limita cuántas alarmas puede tener una app).
class PlanificadorAvisos {
  static const dias = 7;
  static const maximo = 60;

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
            agregar(
              aLaHora,
              'Buenos días',
              lista.isEmpty
                  ? 'Hoy no tienes tareas pendientes.'
                  : 'Hoy tienes ${_tareas(lista.length)}: ${_titulos(lista)}',
            );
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
    // menos anticipación que la configurada.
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
        }
      }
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

  /// Hasta 3 títulos y "y N más".
  static String _titulos(List<Tarea> lista) {
    final primeras = lista.take(3).map((t) => t.titulo).join(', ');
    final resto = lista.length - 3;
    return resto > 0 ? '$primeras y $resto más' : primeras;
  }
}
