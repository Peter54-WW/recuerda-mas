import '../entities/tema_app.dart';

abstract class TemaRepository {
  Future<TemaApp> obtener();

  Future<void> guardar(TemaApp tema);
}
