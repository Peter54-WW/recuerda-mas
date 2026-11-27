import '../autorizacion.dart';
import '../entities/area_vida.dart';
import '../errors/regla_exception.dart';
import '../repositories/areas_repository.dart';
import '../repositories/auth_repository.dart';
import '../validaciones.dart';

/// Guarda la lista de áreas del usuario (crear, editar, archivar o restaurar
/// se resuelven cambiando la lista). Solo un rol que modifica datos (Cliente).
///
/// Reglas: nombres válidos y distintos entre sí, y siempre al menos un área
/// activa (si no, no se podría crear ninguna tarea).
class GuardarArea {
  final AreasRepository repository;
  final AuthRepository auth;

  GuardarArea(this.repository, this.auth);

  Future<void> call(String usuarioId, List<AreaVida> areas) async {
    await Autorizacion.exigirPuedeModificarTareas(auth, usuarioId);
    for (final a in areas) {
      final otras = [
        for (final o in areas)
          if (o.id != a.id) o.nombre,
      ];
      final error = Validaciones.nombreArea(a.nombre, existentes: otras);
      if (error != null) throw ReglaException(error);
    }
    if (areas.every((a) => a.archivada)) {
      throw const ReglaException('Debe quedar al menos un área activa');
    }
    await repository.guardar(usuarioId, areas);
  }
}
