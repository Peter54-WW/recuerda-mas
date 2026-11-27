import '../entities/preferencias_recordatorios.dart';

abstract class RecordatoriosRepository {
  Future<PreferenciasRecordatorios> obtener(String usuarioId);

  Future<void> guardar(String usuarioId, PreferenciasRecordatorios prefs);

  /// Borra los recordatorios de un usuario (al eliminar su cuenta).
  Future<void> eliminarDeUsuario(String usuarioId);
}
