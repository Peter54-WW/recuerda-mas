import '../entities/area_vida.dart';
import '../repositories/areas_repository.dart';

class ObtenerAreas {
  final AreasRepository repository;

  ObtenerAreas(this.repository);

  Future<List<AreaVida>> call(String usuarioId) =>
      repository.obtener(usuarioId);
}
