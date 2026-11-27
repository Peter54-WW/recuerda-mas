import '../entities/tarea.dart';
import '../repositories/tareas_repository.dart';

class ObtenerTareas {
  final TareasRepository repository;

  ObtenerTareas(this.repository);

  Future<List<Tarea>> call(String usuarioId) =>
      repository.obtenerTareas(usuarioId);
}
