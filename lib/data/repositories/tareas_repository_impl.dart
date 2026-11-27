import '../../domain/entities/tarea.dart';
import '../../domain/repositories/tareas_repository.dart';
import '../datasources/tareas_local_datasource.dart';

class TareasRepositoryImpl implements TareasRepository {
  final TareasLocalDataSource dataSource;

  TareasRepositoryImpl(this.dataSource);

  @override
  Future<List<Tarea>> obtenerTareas(String usuarioId) async =>
      dataSource.obtener(usuarioId);

  @override
  Future<Map<String, List<Tarea>>> obtenerTodas() async =>
      dataSource.obtenerTodas();

  @override
  Future<void> guardarTarea(String usuarioId, Tarea tarea) =>
      dataSource.guardar(usuarioId, tarea);

  @override
  Future<void> eliminarTarea(String usuarioId, String tareaId) =>
      dataSource.eliminar(usuarioId, tareaId);

  @override
  Future<void> eliminarTareasDeUsuario(String usuarioId) =>
      dataSource.eliminarDeUsuario(usuarioId);
}
