import '../../domain/entities/configuracion_sistema.dart';
import '../../domain/repositories/configuracion_repository.dart';
import '../datasources/configuracion_local_datasource.dart';

class ConfiguracionRepositoryImpl implements ConfiguracionRepository {
  final ConfiguracionLocalDataSource dataSource;

  ConfiguracionRepositoryImpl(this.dataSource);

  @override
  Future<ConfiguracionSistema> obtener() async => dataSource.obtener();

  @override
  Future<void> guardar(ConfiguracionSistema configuracion) =>
      dataSource.guardar(configuracion);
}
