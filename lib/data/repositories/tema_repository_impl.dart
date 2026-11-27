import '../../domain/entities/tema_app.dart';
import '../../domain/repositories/tema_repository.dart';
import '../datasources/tema_local_datasource.dart';

class TemaRepositoryImpl implements TemaRepository {
  final TemaLocalDataSource dataSource;

  TemaRepositoryImpl(this.dataSource);

  @override
  Future<TemaApp> obtener() async => dataSource.obtener();

  @override
  Future<void> guardar(TemaApp tema) => dataSource.guardar(tema);
}
