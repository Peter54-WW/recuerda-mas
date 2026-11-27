import '../autorizacion.dart';
import '../entities/preferencias_recordatorios.dart';
import '../repositories/auth_repository.dart';
import '../repositories/recordatorios_repository.dart';

/// Cambia las preferencias de avisos. Igual que las tareas, el Operador es
/// de solo lectura y no puede modificarlas.
class GuardarRecordatorios {
  final RecordatoriosRepository repository;
  final AuthRepository auth;

  GuardarRecordatorios(this.repository, this.auth);

  Future<void> call(String usuarioId, PreferenciasRecordatorios prefs) async {
    await Autorizacion.exigirPuedeModificarTareas(auth, usuarioId);
    await repository.guardar(usuarioId, prefs);
  }
}
