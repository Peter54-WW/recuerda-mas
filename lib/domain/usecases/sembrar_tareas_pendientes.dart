import '../entities/usuario.dart';
import '../repositories/auth_repository.dart';
import '../repositories/tareas_repository.dart';
import 'semilla_tareas.dart';

/// Al entrar, siembra las tareas de ejemplo si la cuenta todavía no las
/// recibió (ver [AuthRepository.reclamarTareasEjemplo]).
class SembrarTareasPendientes {
  final AuthRepository auth;
  final TareasRepository tareas;

  SembrarTareasPendientes(this.auth, this.tareas);

  Future<void> call(Usuario usuario, DateTime ahora) async {
    if (!usuario.rol.puedeEditarTareas) return;
    if (!await auth.reclamarTareasEjemplo()) return;
    for (final tarea in SemillaTareas.para(usuario.perfil, ahora)) {
      await tareas.guardarTarea(usuario.id, tarea);
    }
  }
}
