import '../autorizacion.dart';
import '../entities/usuario.dart';
import '../repositories/auth_repository.dart';

class ListarUsuarios {
  final AuthRepository auth;

  ListarUsuarios(this.auth);

  Future<List<Usuario>> call(String actorId) async {
    await Autorizacion.exigirAdministrador(auth, actorId);
    return auth.listarUsuarios();
  }
}
