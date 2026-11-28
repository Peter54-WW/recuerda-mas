import 'package:flutter_test/flutter_test.dart';
import 'package:recuerda_mas/domain/avisos.dart';
import 'package:recuerda_mas/domain/entities/area_vida.dart';
import 'package:recuerda_mas/domain/entities/preferencias_recordatorios.dart';
import 'package:recuerda_mas/domain/entities/tarea.dart';

void main() {
  // Miércoles 25 de noviembre de 2026, 7:30.
  final ahora = DateTime(2026, 11, 25, 7, 30);
  final hoy = DateTime(2026, 11, 25);

  Tarea tarea(
    String id,
    DateTime fecha, {
    int? minutos,
    bool hecha = false,
    DateTime? vence,
  }) => Tarea(
    id: id,
    titulo: 'Tarea $id',
    area: AreaVida.trabajo,
    fecha: fecha,
    minutos: minutos,
    hecha: hecha,
    venceEn: vence,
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
    // Al día siguiente, las de hoy que sigan pendientes salen como vencidas.
    expect(avisos[1].cuerpo, 'Tienes 2 tareas vencidas: Tarea a, Tarea b');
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
    // Uno anticipado, otro a la hora exacta y otro 30 min después.
    expect(avisos, hasLength(3));
    expect(avisos[0].cuando, DateTime(2026, 11, 25, 8, 45));
    expect(avisos[0].titulo, 'Tarea a');
    expect(avisos[0].cuerpo, 'Empieza en 15 min · Trabajo');
    expect(avisos[1].cuando, DateTime(2026, 11, 25, 9));
    expect(avisos[1].cuerpo, 'Es hora · Trabajo');
    expect(avisos[2].cuando, DateTime(2026, 11, 25, 9, 30));
    expect(avisos[2].titulo, '⚠️ Tarea a');
    expect(avisos[2].cuerpo, 'Vencida hace 30 min · Trabajo');
  });

  test('tarea creada con menos anticipación: igual avisa a su hora', () {
    // Son las 7:30 y la tarea es a las 7:35: el aviso de 15 min antes
    // (7:20) ya pasó, pero el de la hora exacta sí se programa.
    final avisos = planificar(solo(TipoRecordatorio.antesDeTarea, 15), [
      tarea('ya', hoy, minutos: 7 * 60 + 35),
    ]);
    expect(avisos.first.cuando, DateTime(2026, 11, 25, 7, 35));
    expect(avisos.first.cuerpo, 'Es hora · Trabajo');
  });

  test('respeta el horario sin avisos', () {
    final avisos = planificar(solo(TipoRecordatorio.antesDeTarea, 30), [
      // Avisos a las 22:15, 22:45 y 23:15: todos en silencio.
      tarea('noche', hoy, minutos: 22 * 60 + 45),
      // Avisos a las 20:30, 21:00 y 21:30: suenan.
      tarea('tarde', hoy, minutos: 21 * 60),
    ]);
    expect(avisos.map((a) => a.titulo), [
      'Tarea tarde',
      'Tarea tarde',
      '⚠️ Tarea tarde',
    ]);
  });

  test('fecha límite: avisa 15 min antes y al vencer', () {
    final avisos = planificar(
      // Sin recordatorios activos: la fecha límite avisa igual.
      const PreferenciasRecordatorios(recordatorios: []),
      [tarea('informe', hoy, vence: DateTime(2026, 11, 26, 18))],
    );
    expect(avisos, hasLength(2));
    expect(avisos[0].cuando, DateTime(2026, 11, 26, 17, 45));
    expect(avisos[0].titulo, 'Tarea informe');
    expect(avisos[0].cuerpo, 'Vence en 15 min · Trabajo');
    expect(avisos[1].cuando, DateTime(2026, 11, 26, 18));
    expect(avisos[1].titulo, '⚠️ Tarea informe');
    expect(avisos[1].cuerpo, 'Se venció · Trabajo');
  });

  test('con fecha límite no se repite el aviso de 30 min después', () {
    final avisos = planificar(solo(TipoRecordatorio.antesDeTarea, 15), [
      tarea('a', hoy, minutos: 9 * 60, vence: DateTime(2026, 11, 25, 12)),
    ]);
    expect(avisos.map((a) => a.cuerpo), [
      'Empieza en 15 min · Trabajo', // 8:45
      'Es hora · Trabajo', // 9:00
      'Vence en 15 min · Trabajo', // 11:45
      'Se venció · Trabajo', // 12:00
    ]);
  });

  test('una tarea hecha no avisa de su vencimiento', () {
    final avisos = planificar(const PreferenciasRecordatorios(), [
      tarea('lista', hoy, hecha: true, vence: DateTime(2026, 11, 25, 12)),
    ]);
    expect(avisos.where((a) => a.titulo.contains('lista')), isEmpty);
  });

  test('el resumen de la mañana incluye las tareas vencidas', () {
    final avisos = planificar(solo(TipoRecordatorio.resumenManana, 8 * 60), [
      tarea('hoy', hoy, minutos: 10 * 60),
      tarea('ayer', DateTime(2026, 11, 24)), // de ayer, sin hacer
      tarea('vieja', DateTime(2026, 11, 20), minutos: 9 * 60),
      tarea('hecha', DateTime(2026, 11, 23), hecha: true),
    ]);
    expect(
      avisos.first.cuerpo,
      'Hoy tienes 1 tarea y 2 vencidas: Tarea hoy, Tarea vieja, Tarea ayer',
    );
  });

  test('resumen de la mañana solo con vencidas', () {
    final avisos = planificar(solo(TipoRecordatorio.resumenManana, 8 * 60), [
      tarea('ayer', DateTime(2026, 11, 24)),
    ]);
    expect(avisos.first.cuerpo, 'Tienes 1 tarea vencida: Tarea ayer');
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
