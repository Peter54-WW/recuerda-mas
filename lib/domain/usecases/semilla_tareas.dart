import '../entities/area_vida.dart';
import '../entities/paso.dart';
import '../entities/prioridad.dart';
import '../entities/perfil_uso.dart';
import '../entities/tarea.dart';

/// Tareas de ejemplo con las que arranca una cuenta nueva (las de las
/// maquetas). Cada perfil suma un par de tareas futuras propias.
class SemillaTareas {
  static List<Tarea> para(PerfilUso perfil, DateTime ahora) {
    DateTime dia(int offset) =>
        DateTime(ahora.year, ahora.month, ahora.day + offset);

    final base = [
      Tarea(
        id: 'sem_1',
        titulo: 'Enviar propuesta a cliente',
        area: AreaVida.trabajo,
        fecha: dia(0),
        minutos: 9 * 60,
        prioridad: Prioridad.alta,
        nota: 'Mencionar el descuento por pago anticipado.',
        pasos: const [
          Paso(titulo: 'Revisar alcance', hecho: true),
          Paso(titulo: 'Ajustar cotización'),
          Paso(titulo: 'Ajustar contrato'),
        ],
      ),
      Tarea(
        id: 'sem_2',
        titulo: 'Llamar a proveedor',
        area: AreaVida.trabajo,
        fecha: dia(0),
        minutos: 11 * 60 + 30,
      ),
      Tarea(
        id: 'sem_3',
        titulo: 'Pagar servicios',
        area: AreaVida.hogar,
        fecha: dia(0),
      ),
      Tarea(
        id: 'sem_4',
        titulo: 'Leer capítulo 5',
        area: AreaVida.estudio,
        fecha: dia(0),
        minutos: 19 * 60,
        prioridad: Prioridad.baja,
      ),
      Tarea(
        id: 'sem_5',
        titulo: 'Revisar presupuesto',
        area: AreaVida.finanzas,
        fecha: dia(0),
        minutos: 8 * 60 + 15,
        hecha: true,
      ),
      Tarea(
        id: 'sem_6',
        titulo: 'Responder correos',
        area: AreaVida.trabajo,
        fecha: dia(0),
        minutos: 8 * 60 + 40,
        prioridad: Prioridad.baja,
        hecha: true,
      ),
    ];

    final extras = switch (perfil) {
      PerfilUso.profesional => [
        Tarea(
          id: 'sem_7',
          titulo: 'Preparar junta de equipo',
          area: AreaVida.trabajo,
          fecha: dia(1),
          minutos: 10 * 60,
          prioridad: Prioridad.alta,
        ),
        Tarea(
          id: 'sem_8',
          titulo: 'Cerrar reporte mensual',
          area: AreaVida.finanzas,
          fecha: dia(3),
        ),
      ],
      PerfilUso.estudiante => [
        Tarea(
          id: 'sem_7',
          titulo: 'Entregar ensayo de historia',
          area: AreaVida.estudio,
          fecha: dia(1),
          minutos: 13 * 60,
          prioridad: Prioridad.alta,
        ),
        Tarea(
          id: 'sem_8',
          titulo: 'Repasar apuntes de química',
          area: AreaVida.estudio,
          fecha: dia(2),
          minutos: 17 * 60,
        ),
      ],
      PerfilUso.personal => [
        Tarea(
          id: 'sem_7',
          titulo: 'Comprar víveres',
          area: AreaVida.hogar,
          fecha: dia(1),
          minutos: 18 * 60,
        ),
        Tarea(
          id: 'sem_8',
          titulo: 'Pagar tarjeta',
          area: AreaVida.finanzas,
          fecha: dia(2),
          prioridad: Prioridad.alta,
        ),
      ],
    };

    return [...base, ...extras];
  }
}
