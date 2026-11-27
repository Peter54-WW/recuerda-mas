import '../autorizacion.dart';
import '../entities/panorama_global.dart';
import '../repositories/auth_repository.dart';
import '../repositories/tareas_repository.dart';

/// Usuarios y tareas de toda la plataforma (supervisión global).
class ObtenerPanoramaGlobal {
  final AuthRepository auth;
  final TareasRepository tareas;

  ObtenerPanoramaGlobal(this.auth, this.tareas);

  Future<PanoramaGlobal> call(String actorId) async {
    await Autorizacion.exigirAdministrador(auth, actorId);
    return PanoramaGlobal(
      usuarios: await auth.listarUsuarios(),
      tareasPorUsuario: await tareas.obtenerTodas(),
    );
  }
}
