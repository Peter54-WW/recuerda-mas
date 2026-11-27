import '../entities/tema_app.dart';
import '../repositories/tema_repository.dart';

class GuardarTema {
  final TemaRepository repository;

  GuardarTema(this.repository);

  Future<void> call(TemaApp tema) => repository.guardar(tema);
}
