import '../../domain/entities/preferencias_recordatorios.dart';
import '../../domain/repositories/recordatorios_repository.dart';
import '../datasources/recordatorios_local_datasource.dart';

class RecordatoriosRepositoryImpl implements RecordatoriosRepository {
  final RecordatoriosLocalDataSource dataSource;

  RecordatoriosRepositoryImpl(this.dataSource);

  @override
  Future<PreferenciasRecordatorios> obtener(String usuarioId) async =>
      dataSource.obtener(usuarioId);

  @override
  Future<void> guardar(String usuarioId, PreferenciasRecordatorios prefs) =>
      dataSource.guardar(usuarioId, prefs);

  @override
  Future<void> eliminarDeUsuario(String usuarioId) =>
      dataSource.eliminarDeUsuario(usuarioId);
}
