import '../entities/tema_app.dart';
import '../repositories/tema_repository.dart';

class ObtenerTema {
  final TemaRepository repository;

  ObtenerTema(this.repository);

  Future<TemaApp> call() => repository.obtener();
}
