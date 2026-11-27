import '../autorizacion.dart';
import '../entities/configuracion_sistema.dart';
import '../repositories/auth_repository.dart';
import '../repositories/configuracion_repository.dart';

/// Cambia los parámetros generales; solo un administrador puede hacerlo.
class GuardarConfiguracion {
  final AuthRepository auth;
  final ConfiguracionRepository repository;

  GuardarConfiguracion(this.auth, this.repository);

  Future<void> call(String actorId, ConfiguracionSistema configuracion) async {
    await Autorizacion.exigirAdministrador(auth, actorId);
    await repository.guardar(configuracion);
  }
}
