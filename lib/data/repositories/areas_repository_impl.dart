import '../../domain/entities/area_vida.dart';
import '../../domain/repositories/areas_repository.dart';
import '../datasources/areas_local_datasource.dart';

class AreasRepositoryImpl implements AreasRepository {
  final AreasLocalDataSource dataSource;

  AreasRepositoryImpl(this.dataSource);

  @override
  Future<List<AreaVida>> obtener(String usuarioId) async =>
      dataSource.obtener(usuarioId);

  @override
  Future<void> guardar(String usuarioId, List<AreaVida> areas) =>
      dataSource.guardar(usuarioId, areas);

  @override
  Future<void> eliminarDeUsuario(String usuarioId) =>
      dataSource.eliminarDeUsuario(usuarioId);
}
