import '../entities/area_vida.dart';

abstract class AreasRepository {
  /// Áreas del usuario (activas y archivadas). Si todavía no guardó ninguna,
  /// las cuatro de fábrica.
  Future<List<AreaVida>> obtener(String usuarioId);

  /// Reemplaza la lista completa de áreas del usuario.
  Future<void> guardar(String usuarioId, List<AreaVida> areas);

  /// Borra las áreas guardadas de un usuario (al eliminar su cuenta).
  Future<void> eliminarDeUsuario(String usuarioId);
}
