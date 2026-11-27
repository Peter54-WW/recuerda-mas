import '../entities/configuracion_sistema.dart';
import '../repositories/configuracion_repository.dart';

class ObtenerConfiguracion {
  final ConfiguracionRepository repository;

  ObtenerConfiguracion(this.repository);

  Future<ConfiguracionSistema> call() => repository.obtener();
}
