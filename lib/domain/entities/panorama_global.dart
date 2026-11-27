import 'area_vida.dart';
import 'prioridad.dart';
import 'rol_usuario.dart';
import 'tarea.dart';
import 'usuario.dart';

/// Foto global de la plataforma: todos los usuarios y todas sus tareas.
/// Solo la ve el administrador.
class PanoramaGlobal {
  final List<Usuario> usuarios;

  /// Tareas de cada usuario, indexadas por id de usuario.
  final Map<String, List<Tarea>> tareasPorUsuario;

  const PanoramaGlobal({
    required this.usuarios,
    required this.tareasPorUsuario,
  });

  static const vacio = PanoramaGlobal(usuarios: [], tareasPorUsuario: {});

  Usuario? usuarioPorId(String id) {
    for (final u in usuarios) {
      if (u.id == id) return u;
    }
    return null;
  }

  /// Todas las tareas con su dueño, de la más próxima a la más lejana.
  List<({Usuario? dueno, Tarea tarea})> get tareas {
    final lista = <({Usuario? dueno, Tarea tarea})>[
      for (final e in tareasPorUsuario.entries)
        for (final t in e.value) (dueno: usuarioPorId(e.key), tarea: t),
    ];
    lista.sort((a, b) {
      if (a.tarea.hecha != b.tarea.hecha) return a.tarea.hecha ? 1 : -1;
      return a.tarea.momento.compareTo(b.tarea.momento);
    });
    return lista;
  }

  int usuariosConRol(RolUsuario rol) =>
      usuarios.where((u) => u.rol == rol).length;

  int get totalTareas =>
      tareasPorUsuario.values.fold(0, (suma, l) => suma + l.length);

  int get tareasHechas => tareasPorUsuario.values.fold(
    0,
    (suma, l) => suma + l.where((t) => t.hecha).length,
  );

  int get tareasPendientes => totalTareas - tareasHechas;

  /// Porcentaje de tareas completadas entre 0.0 y 1.0.
  double get tasaCompletado =>
      totalTareas == 0 ? 0 : tareasHechas / totalTareas;

  int get altaPrioridadPendiente => tareasPorUsuario.values.fold(
    0,
    (suma, l) =>
        suma + l.where((t) => !t.hecha && t.prioridad == Prioridad.alta).length,
  );

  int pendientesEn(AreaVida area) => tareasPorUsuario.values.fold(
    0,
    (suma, l) => suma + l.where((t) => !t.hecha && t.area == area).length,
  );

  int tareasDe(String usuarioId) => tareasPorUsuario[usuarioId]?.length ?? 0;
}
