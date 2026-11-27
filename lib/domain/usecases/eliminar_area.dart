import '../autorizacion.dart';
import '../errors/regla_exception.dart';
import '../repositories/areas_repository.dart';
import '../repositories/auth_repository.dart';
import '../repositories/tareas_repository.dart';

/// Elimina un área. Solo se puede si no tiene ninguna tarea (ni siquiera
/// hechas o archivadas): archivar un área conserva sus tareas y su
/// historial, eliminarla los borraría.
class EliminarArea {
  final AreasRepository areas;
  final TareasRepository tareas;
  final AuthRepository auth;

  EliminarArea(this.areas, this.tareas, this.auth);

  Future<void> call(String usuarioId, String areaId) async {
    await Autorizacion.exigirPuedeModificarTareas(auth, usuarioId);
    final delArea = (await tareas.obtenerTareas(usuarioId))
        .where((t) => t.area.id == areaId)
        .length;
    if (delArea > 0) {
      throw const ReglaException(
        'Esta área tiene tareas. Archívala para conservar su historial.',
      );
    }
    final actuales = await areas.obtener(usuarioId);
    final quedan = [
      for (final a in actuales)
        if (a.id != areaId) a,
    ];
    if (quedan.length == actuales.length) return;
    if (quedan.every((a) => a.archivada)) {
      throw const ReglaException('Debe quedar al menos un área activa');
    }
    await areas.guardar(usuarioId, quedan);
  }
}
