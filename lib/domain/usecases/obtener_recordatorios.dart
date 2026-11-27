import '../entities/preferencias_recordatorios.dart';
import '../repositories/recordatorios_repository.dart';

class ObtenerRecordatorios {
  final RecordatoriosRepository repository;

  ObtenerRecordatorios(this.repository);

  Future<PreferenciasRecordatorios> call(String usuarioId) =>
      repository.obtener(usuarioId);
}
