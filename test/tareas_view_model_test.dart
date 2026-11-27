import 'package:flutter_test/flutter_test.dart';
import 'package:recuerda_mas/domain/entities/area_vida.dart';
import 'package:recuerda_mas/domain/entities/prioridad.dart';
import 'package:recuerda_mas/data/datasources/usuarios_local_datasource.dart';
import 'package:recuerda_mas/data/repositories/auth_repository_impl.dart';
import 'package:recuerda_mas/domain/entities/perfil_uso.dart';
import 'package:recuerda_mas/domain/entities/rol_usuario.dart';
import 'package:recuerda_mas/domain/entities/tarea.dart';
import 'package:recuerda_mas/domain/repositories/tareas_repository.dart';
import 'package:recuerda_mas/domain/usecases/guardar_tarea.dart';
import 'package:recuerda_mas/domain/usecases/obtener_tareas.dart';
import 'package:recuerda_mas/domain/usecases/semilla_tareas.dart';
import 'package:recuerda_mas/presentation/viewmodels/tareas_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RepoEnMemoria implements TareasRepository {
  final List<Tarea> datos;

  _RepoEnMemoria(this.datos);

  @override
  Future<List<Tarea>> obtenerTareas(String usuarioId) async => [...datos];

  @override
  Future<Map<String, List<Tarea>>> obtenerTodas() async => {
    'u1': [...datos],
  };

  @override
  Future<void> eliminarTarea(String usuarioId, String tareaId) async =>
      datos.removeWhere((t) => t.id == tareaId);

  @override
  Future<void> eliminarTareasDeUsuario(String usuarioId) async => datos.clear();

  @override
  Future<void> guardarTarea(String usuarioId, Tarea tarea) async {
    final i = datos.indexWhere((t) => t.id == tarea.id);
    if (i >= 0) {
      datos[i] = tarea;
    } else {
      datos.add(tarea);
    }
  }
}

void main() {
  final ahora = DateTime(2026, 9, 18, 10);
  late _RepoEnMemoria repo;
  late TareasViewModel vm;
  late String clienteId;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final auth = AuthRepositoryImpl(UsuariosLocalDataSource(prefs));
    final cliente = await auth.crearUsuario(
      nombre: 'Camila',
      correo: 'camila@correo.com',
      contrasena: 'abc123',
      perfil: PerfilUso.profesional,
      rol: RolUsuario.cliente,
    );
    clienteId = cliente.id;
    repo = _RepoEnMemoria(SemillaTareas.para(PerfilUso.profesional, ahora));
    vm = TareasViewModel(
      obtenerTareas: ObtenerTareas(repo),
      guardarTarea: GuardarTarea(repo, auth),
      ahora: () => ahora,
    );
    await vm.cargar(clienteId);
  });

  test('resumen de hoy: 4 pendientes y avance 2 de 6', () {
    final r = vm.resumen('Camila');
    expect(r.pendientesHoy, 4);
    expect(r.hechas, 2);
    expect(r.total, 6);
    expect(r.progreso, closeTo(1 / 3, 0.0001));
    expect(r.tareas.length, 3);
    expect(r.tareas.first.titulo, 'Enviar propuesta a cliente');
  });

  test('filtros', () {
    expect(vm.visibles.length, 6); // hoy
    expect(vm.visibles.last.hecha, isTrue); // hechas al final
    vm.cambiarFiltro(FiltroTareas.hechas);
    expect(vm.visibles.length, 2);
    vm.cambiarFiltro(FiltroTareas.todas);
    expect(vm.visibles.length, 8);
    vm.cambiarFiltro(FiltroTareas.semana);
    expect(vm.visibles.length, 8);
  });

  test('crear guarda en el repositorio y actualiza los conteos', () async {
    final antes = vm.pendientesEn(AreaVida.hogar);
    await vm.crear(
      titulo: '  Cambiar foco  ',
      area: AreaVida.hogar,
      fecha: ahora,
      minutos: 540,
      prioridad: Prioridad.baja,
    );
    expect(vm.pendientesEn(AreaVida.hogar), antes + 1);
    expect(repo.datos.last.titulo, 'Cambiar foco');
  });

  test('alternar hecha y pasos persiste', () async {
    await vm.alternarHecha('sem_3');
    expect(vm.porId('sem_3')!.hecha, isTrue);
    expect(repo.datos.firstWhere((t) => t.id == 'sem_3').hecha, isTrue);

    await vm.alternarPaso('sem_1', 1);
    expect(vm.porId('sem_1')!.pasos[1].hecho, isTrue);
    expect(
      repo.datos.firstWhere((t) => t.id == 'sem_1').pasos[1].hecho,
      isTrue,
    );
  });

  test('marcar hecha guarda cuándo se completó y desmarcar lo borra', () async {
    await vm.alternarHecha('sem_3');
    expect(vm.porId('sem_3')!.completadaEn, ahora);
    await vm.alternarHecha('sem_3');
    expect(vm.porId('sem_3')!.completadaEn, isNull);
  });

  test('registrarEnfoque suma minutos, persiste e ignora 0', () async {
    await vm.registrarEnfoque('sem_1', 25);
    await vm.registrarEnfoque('sem_1', 10);
    await vm.registrarEnfoque('sem_1', 0);
    expect(vm.porId('sem_1')!.minutosEnfocados, 35);
    expect(repo.datos.firstWhere((t) => t.id == 'sem_1').minutosEnfocados, 35);
    expect(vm.progreso.minutosEnfoque, 35);
  });

  test('deArea y deLaFecha filtran y ordenan', () {
    final trabajo = vm.deArea(AreaVida.trabajo);
    expect(trabajo, isNotEmpty);
    expect(trabajo.every((t) => t.area == AreaVida.trabajo), isTrue);
    final hoy = vm.deLaFecha(ahora);
    expect(hoy.every((t) => t.esDelDia(ahora)), isTrue);
  });

  test('hechasEstaSemanaEn cuenta lo completado esta semana', () async {
    final antes = vm.hechasEstaSemanaEn(AreaVida.trabajo);
    final pendiente = vm.deArea(AreaVida.trabajo).firstWhere((t) => !t.hecha);
    await vm.alternarHecha(pendiente.id);
    expect(vm.hechasEstaSemanaEn(AreaVida.trabajo), antes + 1);
  });
}
