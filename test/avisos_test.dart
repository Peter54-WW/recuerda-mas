import 'package:flutter_test/flutter_test.dart';
import 'package:recuerda_mas/domain/avisos.dart';
import 'package:recuerda_mas/domain/entities/area_vida.dart';
import 'package:recuerda_mas/domain/entities/preferencias_recordatorios.dart';
import 'package:recuerda_mas/domain/entities/tarea.dart';

void main() {
  // Miércoles 25 de noviembre de 2026, 7:30.
  final ahora = DateTime(2026, 11, 25, 7, 30);
  final hoy = DateTime(2026, 11, 25);

  Tarea tarea(String id, DateTime fecha, {int? minutos, bool hecha = false}) =>
      Tarea(
        id: id,
        titulo: 'Tarea $id',
        area: AreaVida.trabajo,
        fecha: fecha,
        minutos: minutos,
        hecha: hecha,
      );

  PreferenciasRecordatorios solo(
    TipoRecordatorio tipo,
    int minutos, {
    int desde = 22 * 60,
    int hasta = 7 * 60,
  }) => PreferenciasRecordatorios(
    recordatorios: [Recordatorio(id: tipo.name, tipo: tipo, minutos: minutos)],
    sinAvisosDesde: desde,
    sinAvisosHasta: hasta,
  );

  List<Aviso> planificar(PreferenciasRecordatorios p, List<Tarea> t) =>
      PlanificadorAvisos.planificar(preferencias: p, tareas: t, ahora: ahora);

  test('resumen de la mañana: un aviso por día con las tareas de ese día', () {
    final avisos = planificar(solo(TipoRecordatorio.resumenManana, 8 * 60), [
      tarea('a', hoy, minutos: 600),
      tarea('b', hoy),
      tarea('c', hoy, hecha: true),
    ]);
    expect(avisos, hasLength(7));
    expect(avisos.first.cuando, DateTime(2026, 11, 25, 8));
    expect(avisos.first.cuerpo, 'Hoy tienes 2 tareas: Tarea a, Tarea b');
    expect(avisos[1].cuerpo, 'Hoy no tienes tareas pendientes.');
  });

  test('no programa avisos que ya pasaron', () {
    final avisos = planificar(solo(TipoRecordatorio.resumenManana, 7 * 60), []);
    expect(avisos.first.cuando, DateTime(2026, 11, 26, 7));
    expect(avisos, hasLength(6));
  });

  test('antes de cada tarea: solo tareas pendientes con hora', () {
    final avisos = planificar(solo(TipoRecordatorio.antesDeTarea, 15), [
      tarea('a', hoy, minutos: 9 * 60),
      tarea('b', hoy),
      tarea('c', hoy, minutos: 10 * 60, hecha: true),
    ]);
    expect(avisos, hasLength(1));
    expect(avisos.single.cuando, DateTime(2026, 11, 25, 8, 45));
    expect(avisos.single.titulo, 'Tarea a');
    expect(avisos.single.cuerpo, 'Empieza en 15 min · Trabajo');
  });

  test('respeta el horario sin avisos', () {
    final avisos = planificar(solo(TipoRecordatorio.antesDeTarea, 30), [
      tarea('noche', hoy, minutos: 22 * 60 + 45), // aviso 22:15: en silencio
      tarea('tarde', hoy, minutos: 21 * 60), // aviso 20:30: suena
    ]);
    expect(avisos.map((a) => a.titulo), ['Tarea tarde']);
  });

  test('resumen semanal: solo los lunes', () {
    final avisos = planificar(solo(TipoRecordatorio.resumenSemanal, 9 * 60), [
      tarea('a', DateTime(2026, 11, 30)),
      tarea('b', DateTime(2026, 12, 6)),
      tarea('fuera', DateTime(2026, 12, 7)),
    ]);
    expect(avisos, hasLength(1));
    expect(avisos.single.cuando, DateTime(2026, 11, 30, 9));
    expect(avisos.single.cuerpo, 'Esta semana tienes 2 tareas pendientes.');
  });

  test('los recordatorios inactivos no programan nada', () {
    final p = PreferenciasRecordatorios(
      recordatorios: const [
        Recordatorio(
          id: 'x',
          tipo: TipoRecordatorio.cierreDelDia,
          minutos: 21 * 60,
          activo: false,
        ),
      ],
    );
    expect(planificar(p, []), isEmpty);
  });

  test('ordena por hora, ids únicos y respeta el máximo', () {
    final muchas = [
      for (var i = 0; i < 100; i++) tarea('$i', hoy, minutos: 8 * 60 + i),
    ];
    final avisos = planificar(
      const PreferenciasRecordatorios(), // los 4 de fábrica
      muchas,
    );
    expect(avisos, hasLength(PlanificadorAvisos.maximo));
    expect(avisos.map((a) => a.id).toSet(), hasLength(avisos.length));
    for (var i = 1; i < avisos.length; i++) {
      expect(avisos[i].cuando.isBefore(avisos[i - 1].cuando), isFalse);
    }
  });
}
