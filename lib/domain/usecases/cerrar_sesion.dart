import '../repositories/auth_repository.dart';

class CerrarSesion {
  final AuthRepository auth;

  CerrarSesion(this.auth);

  Future<void> call() => auth.cerrarSesion();
}
