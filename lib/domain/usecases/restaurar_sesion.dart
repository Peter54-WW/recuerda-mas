import '../entities/usuario.dart';
import '../repositories/auth_repository.dart';

class RestaurarSesion {
  final AuthRepository auth;

  RestaurarSesion(this.auth);

  Future<Usuario?> call() => auth.restaurarSesion();
}
