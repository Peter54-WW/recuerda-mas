import '../entities/configuracion_sistema.dart';

abstract class ConfiguracionRepository {
  Future<ConfiguracionSistema> obtener();

  Future<void> guardar(ConfiguracionSistema configuracion);
}
