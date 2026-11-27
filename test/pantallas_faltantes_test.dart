// Pruebas de lógica de las pantallas que faltaban (edición de tarea, áreas,
// recordatorios, historial de enfoque, perfil, recuperar acceso y tema).
// No montan widgets: se ejecutan rápido y no dependen de la interfaz.
import 'package:flutter_test/flutter_test.dart';
import 'package:recuerda_mas/data/datasources/areas_local_datasource.dart';
import 'package:recuerda_mas/data/datasources/recordatorios_local_datasource.dart';
import 'package:recuerda_mas/data/datasources/tareas_local_datasource.dart';
import 'package:recuerda_mas/data/datasources/tema_local_datasource.dart';
import 'package:recuerda_mas/data/datasources/usuarios_local_datasource.dart';
import 'package:recuerda_mas/data/repositories/areas_repository_impl.dart';
import 'package:recuerda_mas/data/repositories/auth_repository_impl.dart';
import 'package:recuerda_mas/data/repositories/recordatorios_repository_impl.dart';
import 'package:recuerda_mas/data/repositories/tareas_repository_impl.dart';
import 'package:recuerda_mas/data/repositories/tema_repository_impl.dart';
import 'package:recuerda_mas/domain/entities/area_vida.dart';
import 'package:recuerda_mas/domain/entities/paso.dart';
import 'package:recuerda_mas/domain/entities/perfil_uso.dart';
import 'package:recuerda_mas/domain/entities/preferencias_recordatorios.dart';
import 'package:recuerda_mas/domain/entities/prioridad.dart';
import 'package:recuerda_mas/domain/entities/rol_usuario.dart';
import 'package:recuerda_mas/domain/entities/sesion_enfoque.dart';
import 'package:recuerda_mas/domain/entities/tarea.dart';
import 'package:recuerda_mas/domain/entities/tema_app.dart';
import 'package:recuerda_mas/domain/entities/usuario.dart';
import 'package:recuerda_mas/domain/errors/auth_exception.dart';
import 'package:recuerda_mas/domain/usecases/eliminar_area.dart';
import 'package:recuerda_mas/domain/usecases/eliminar_mi_cuenta.dart';
import 'package:recuerda_mas/domain/usecases/eliminar_tarea.dart';
import 'package:recuerda_mas/domain/usecases/guardar_area.dart';
import 'package:recuerda_mas/domain/usecases/guardar_recordatorios.dart';
import 'package:recuerda_mas/domain/usecases/guardar_tarea.dart';
import 'package:recuerda_mas/domain/usecases/obtener_areas.dart';
import 'package:recuerda_mas/domain/usecases/obtener_recordatorios.dart';
import 'package:recuerda_mas/domain/usecases/obtener_tareas.dart';
import 'package:recuerda_mas/domain/usecases/recuperar_acceso.dart';
import 'package:recuerda_mas/domain/validaciones.dart';
import 'package:recuerda_mas/presentation/viewmodels/recordatorios_view_model.dart';
import 'package:recuerda_mas/presentation/viewmodels/tareas_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final ahora = DateTime(2026, 9, 18, 10);
  late SharedPreferences prefs;
  late AuthRepositoryImpl auth;
  late TareasRepositoryImpl tareasRepo;
  late AreasRepositoryImpl areasRepo;
  late RecordatoriosRepositoryImpl recRepo;
  late Usuario cliente;
  late TareasViewModel vm;

  Future<Usuario> nuevoUsuario(String correo, RolUsuario rol) =>
      auth.crearUsuario(
        nombre: 'Camila',
        correo: correo,
        contrasena: 'abc123',
        perfil: PerfilUso.personal,
        rol: rol,
      );

  Future<String?> crearTarea({
    String titulo = 'Pagar la luz',
    AreaVida? area,
    DateTime? fecha,
    int? minutos = 540,
    List<Paso> pasos = const [],
  }) => vm.crear(
    titulo: titulo,
    area: area ?? AreaVida.hogar,
    fecha: fecha ?? DateTime(2026, 9, 18),
    minutos: minutos,
    prioridad: Prioridad.media,
    pasos: pasos,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    auth = AuthRepositoryImpl(UsuariosLocalDataSource(prefs));
    tareasRepo = TareasRepositoryImpl(TareasLocalDataSource(prefs));
    areasRepo = AreasRepositoryImpl(AreasLocalDataSource(prefs));
    recRepo = RecordatoriosRepositoryImpl(RecordatoriosLocalDataSource(prefs));
    cliente = await nuevoUsuario('camila@correo.com', RolUsuario.cliente);
    vm = TareasViewModel(
      obtenerTareas: ObtenerTareas(tareasRepo),
      guardarTarea: GuardarTarea(tareasRepo, auth),
      eliminarTarea: EliminarTarea(tareasRepo, auth),
      obtenerAreas: ObtenerAreas(areasRepo),
      guardarArea: GuardarArea(areasRepo, auth),
      eliminarArea: EliminarArea(areasRepo, tareasRepo, auth),
      ahora: () => ahora,
    );
    await vm.cargar(cliente.id);
  });

  group('Editar tarea', () {
    test(
      'cambia los datos y conserva hecha, enfoque y fecha de creación',
      () async {
        await crearTarea(pasos: [const Paso(titulo: 'Abrir la app')]);
        final id = vm.pendientes.single.id;
        await vm.registrarEnfoque(id, 25, inicio: DateTime(2026, 9, 18, 9, 30));
        final error = await vm.editar(
          id,
          titulo: 'Pagar luz y agua',
          area: AreaVida.finanzas,
          fecha: DateTime(2026, 9, 20),
          minutos: null,
          prioridad: Prioridad.alta,
          nota: 'Con tarjeta',
          pasos: [const Paso(titulo: 'Abrir la app', hecho: true)],
        );
        expect(error, isNull);
        final t = vm.porId(id)!;
        expect(t.titulo, 'Pagar luz y agua');
        expect(t.area, AreaVida.finanzas);
        expect(t.minutos, isNull);
        expect(t.prioridad, Prioridad.alta);
        expect(t.nota, 'Con tarjeta');
        expect(t.pasos.single.hecho, isTrue);
        expect(t.enfoques, hasLength(1));
        expect(t.creadaEn, ahora);
      },
    );

    test('se guarda en disco', () async {
      await crearTarea();
      final id = vm.pendientes.single.id;
      await vm.editar(
        id,
        titulo: 'Otro título',
        area: AreaVida.hogar,
        fecha: DateTime(2026, 9, 18),
        prioridad: Prioridad.baja,
        pasos: const [],
      );
      final otra = await ObtenerTareas(tareasRepo)(cliente.id);
      expect(otra.single.titulo, 'Otro título');
    });

    test('rechaza título vacío, fecha pasada y hora inválida', () async {
      expect(await crearTarea(titulo: ''), isNotNull);
      expect(await crearTarea(fecha: DateTime(2026, 9, 1)), isNotNull);
      expect(await crearTarea(minutos: 2000), isNotNull);
      expect(vm.pendientes, isEmpty);
    });

    test('una tarea vencida puede conservar su fecha, pero no pasar a otra '
        'fecha pasada', () async {
      final vencida = Tarea(
        id: 'v1',
        titulo: 'Vencida',
        area: AreaVida.hogar,
        fecha: DateTime(2026, 9, 10),
      );
      await GuardarTarea(tareasRepo, auth)(cliente.id, vencida);
      await vm.cargar(cliente.id);
      Future<String?> editar(DateTime f) => vm.editar(
        'v1',
        titulo: 'Vencida',
        area: AreaVida.hogar,
        fecha: f,
        prioridad: Prioridad.media,
        pasos: const [],
      );
      expect(await editar(DateTime(2026, 9, 10)), isNull);
      expect(await editar(DateTime(2026, 9, 12)), isNotNull);
    });
  });

  group('Pasos', () {
    test('agregar, editar y eliminar', () async {
      await crearTarea();
      final id = vm.pendientes.single.id;
      expect(await vm.agregarPaso(id, 'Uno'), isNull);
      await vm.agregarPaso(id, 'Dos');
      await vm.alternarPaso(id, 0);
      expect(await vm.editarPaso(id, 0, 'Uno editado'), isNull);
      expect(vm.porId(id)!.pasos[0].titulo, 'Uno editado');
      expect(vm.porId(id)!.pasos[0].hecho, isTrue);
      await vm.eliminarPaso(id, 1);
      expect(vm.porId(id)!.pasos, hasLength(1));
      expect(await vm.agregarPaso(id, '   '), isNotNull);
    });
  });

  group('Archivar y eliminar tareas', () {
    test(
      'archivar saca la tarea de las listas pero no del historial',
      () async {
        await crearTarea();
        final id = vm.pendientes.single.id;
        await vm.registrarEnfoque(id, 30);
        await vm.alternarHecha(id);
        await vm.archivar(id);
        expect(vm.pendientes, isEmpty);
        vm.cambiarFiltro(FiltroTareas.todas);
        expect(vm.visibles, isEmpty);
        vm.cambiarFiltro(FiltroTareas.archivadas);
        expect(vm.visibles.single.id, id);
        expect(vm.historialEnfoque.minutosTotal, 30);
        expect(vm.progreso.minutosEnfoque, 30);
        await vm.restaurar(id);
        vm.cambiarFiltro(FiltroTareas.todas);
        expect(vm.visibles, hasLength(1));
      },
    );

    test('eliminar borra una tarea pendiente sin enfoque', () async {
      await crearTarea();
      final id = vm.pendientes.single.id;
      expect(await vm.borrar(id), isNull);
      expect(vm.porId(id), isNull);
      expect(await ObtenerTareas(tareasRepo)(cliente.id), isEmpty);
    });

    test(
      'una tarea hecha o con enfoque no se elimina, solo se archiva',
      () async {
        await crearTarea();
        final id = vm.pendientes.single.id;
        await vm.registrarEnfoque(id, 10);
        expect(await vm.borrar(id), isNotNull);
        expect(vm.porId(id), isNotNull);
        await crearTarea(titulo: 'Otra');
        final hecha = vm.pendientes.firstWhere((t) => t.titulo == 'Otra').id;
        await vm.alternarHecha(hecha);
        expect(await vm.borrar(hecha), isNotNull);
      },
    );

    test('el Operador no puede eliminar', () async {
      final op = await nuevoUsuario('op@correo.com', RolUsuario.operador);
      await crearTarea();
      final id = vm.pendientes.single.id;
      expect(
        () => EliminarTarea(tareasRepo, auth)(op.id, id),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('Áreas', () {
    test('empieza con las cuatro de fábrica', () {
      expect(vm.areasActivas.map((a) => a.id).toList(), [
        'trabajo',
        'hogar',
        'estudio',
        'finanzas',
      ]);
    });

    test('crear, usar y persistir un área propia', () async {
      expect(await vm.crearArea(nombre: 'Salud', color: 0xFF4FA35B), isNull);
      final salud = vm.areasActivas.last;
      expect(salud.nombre, 'Salud');
      await crearTarea(titulo: 'Ir al médico', area: salud);
      expect(vm.deArea(salud).single.titulo, 'Ir al médico');

      // Se vuelve a cargar todo desde disco.
      await vm.cargar(cliente.id);
      expect(vm.areasActivas.last.nombre, 'Salud');
      expect(vm.pendientes.single.area.nombre, 'Salud');
      expect(vm.pendientes.single.area.colorTema, 0xFF4FA35B);
    });

    test('editar el nombre se refleja en sus tareas', () async {
      await vm.crearArea(nombre: 'Salud', color: 0xFF4FA35B);
      final salud = vm.areasActivas.last;
      await crearTarea(area: salud);
      expect(await vm.editarArea(salud.id, nombre: 'Bienestar'), isNull);
      expect(vm.pendientes.single.area.nombre, 'Bienestar');
    });

    test('valida nombre vacío, repetido y largo', () async {
      expect(await vm.crearArea(nombre: '', color: 0xFF000000), isNotNull);
      expect(await vm.crearArea(nombre: 'hogar', color: 0xFF000000), isNotNull);
      expect(
        await vm.crearArea(nombre: 'x' * 30, color: 0xFF000000),
        isNotNull,
      );
      expect(vm.areas, hasLength(4));
    });

    test('archivar oculta el área pero conserva tareas e historial', () async {
      await crearTarea(area: AreaVida.estudio);
      final id = vm.pendientes.single.id;
      await vm.alternarHecha(id);
      expect(await vm.archivarArea('estudio'), isNull);
      expect(vm.areasActivas.map((a) => a.id), isNot(contains('estudio')));
      expect(vm.areasArchivadas.single.id, 'estudio');
      expect(vm.porId(id), isNotNull);
      expect(vm.progreso.totalHechas, 1);
      expect(await vm.restaurarArea('estudio'), isNull);
      expect(vm.areasArchivadas, isEmpty);
    });

    test('no se puede archivar la última área activa', () async {
      await vm.archivarArea('trabajo');
      await vm.archivarArea('hogar');
      await vm.archivarArea('estudio');
      expect(await vm.archivarArea('finanzas'), isNotNull);
      expect(vm.areasActivas, hasLength(1));
    });

    test('eliminar solo si el área no tiene tareas', () async {
      await vm.crearArea(nombre: 'Salud', color: 0xFF4FA35B);
      final salud = vm.areasActivas.last;
      await crearTarea(area: salud);
      expect(await vm.borrarArea(salud.id), isNotNull);
      expect(vm.areas.any((a) => a.id == salud.id), isTrue);
      await vm.borrar(vm.pendientes.single.id);
      expect(await vm.borrarArea(salud.id), isNull);
      expect(vm.areas.any((a) => a.id == salud.id), isFalse);
    });

    test('el Operador no puede modificar áreas', () async {
      final op = await nuevoUsuario('op@correo.com', RolUsuario.operador);
      expect(
        () => GuardarArea(areasRepo, auth)(op.id, AreaVida.base),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('Historial de enfoque', () {
    test('ordena de la más reciente a la más antigua y suma totales', () async {
      await crearTarea(titulo: 'A');
      final id = vm.pendientes.single.id;
      await vm.registrarEnfoque(id, 25, inicio: DateTime(2026, 9, 18, 9, 35));
      final h = vm.historialEnfoque;
      expect(h.sesiones.single.tareaTitulo, 'A');
      expect(h.sesiones.single.sesion.inicio, DateTime(2026, 9, 18, 9, 35));
      expect(h.minutosHoy, 25);
      expect(h.minutosSemana, 25);
      expect(h.minutosTotal, 25);
    });

    test('una sesión sin hora de inicio la calcula a partir del fin', () {
      final s = SesionEnfoque(fecha: DateTime(2026, 9, 18, 10), minutos: 25);
      expect(s.inicio, DateTime(2026, 9, 18, 9, 35));
      expect(s.fin, DateTime(2026, 9, 18, 10));
    });
  });

  group('Recordatorios', () {
    late RecordatoriosViewModel rvm;

    setUp(() async {
      rvm = RecordatoriosViewModel(
        obtenerRecordatorios: ObtenerRecordatorios(recRepo),
        guardarRecordatorios: GuardarRecordatorios(recRepo, auth),
      );
      await rvm.cargar(cliente.id);
    });

    test('empieza con los cuatro de siempre y el cierre apagado', () {
      final p = rvm.preferencias;
      expect(p.recordatorios, hasLength(4));
      expect(p.activos, {
        TipoRecordatorio.resumenManana,
        TipoRecordatorio.antesDeTarea,
        TipoRecordatorio.resumenSemanal,
      });
    });

    test('crear, editar, desactivar y eliminar, con persistencia', () async {
      final nuevo = Recordatorio(
        id: rvm.nuevoId(),
        tipo: TipoRecordatorio.cierreDelDia,
        minutos: 20 * 60 + 30,
      );
      expect(await rvm.guardar(nuevo), isNull);
      expect(rvm.preferencias.recordatorios, hasLength(5));
      expect(await rvm.guardar(nuevo.copyWith(minutos: 19 * 60)), isNull);
      await rvm.alternar(nuevo.id);
      expect(rvm.preferencias.porId(nuevo.id)!.activo, isFalse);

      final recargado = await ObtenerRecordatorios(recRepo)(cliente.id);
      expect(recargado.porId(nuevo.id)!.minutos, 19 * 60);
      expect(recargado.porId(nuevo.id)!.activo, isFalse);

      expect(await rvm.eliminar(nuevo.id), isNull);
      expect(rvm.preferencias.recordatorios, hasLength(4));
    });

    test('valida hora, anticipación y duplicados', () async {
      const base = Recordatorio(
        id: 'x',
        tipo: TipoRecordatorio.antesDeTarea,
        minutos: 2,
      );
      expect(await rvm.guardar(base), isNotNull);
      expect(await rvm.guardar(base.copyWith(minutos: 500)), isNotNull);
      const hora = Recordatorio(
        id: 'y',
        tipo: TipoRecordatorio.resumenManana,
        minutos: 30 * 60,
      );
      expect(await rvm.guardar(hora), isNotNull);
      // Igual al de fábrica (mismo tipo y hora).
      const repetido = Recordatorio(
        id: 'z',
        tipo: TipoRecordatorio.resumenManana,
        minutos: 8 * 60,
      );
      expect(await rvm.guardar(repetido), isNotNull);
    });

    test('horario de silencio que cruza la medianoche', () {
      const p = PreferenciasRecordatorios(); // 22:00 a 07:00
      expect(p.enSilencio(23 * 60), isTrue);
      expect(p.enSilencio(0), isTrue);
      expect(p.enSilencio(6 * 60 + 59), isTrue);
      expect(p.enSilencio(7 * 60), isFalse);
      expect(p.enSilencio(12 * 60), isFalse);
      expect(p.enSilencio(22 * 60), isTrue);
    });

    test('horario de silencio dentro del mismo día', () {
      final p = const PreferenciasRecordatorios().conSilencio(13 * 60, 15 * 60);
      expect(p.enSilencio(14 * 60), isTrue);
      expect(p.enSilencio(15 * 60), isFalse);
      expect(p.enSilencio(10 * 60), isFalse);
    });

    test('un aviso en horario de silencio no sonaría', () {
      const p = PreferenciasRecordatorios();
      const noche = Recordatorio(
        id: 'n',
        tipo: TipoRecordatorio.cierreDelDia,
        minutos: 23 * 60,
      );
      const dia = Recordatorio(
        id: 'd',
        tipo: TipoRecordatorio.cierreDelDia,
        minutos: 20 * 60,
      );
      expect(p.sonaria(noche), isFalse);
      expect(p.sonaria(dia), isTrue);
      expect(p.sonaria(dia.copyWith(activo: false)), isFalse);
    });

    test('cambiar el silencio se valida y se guarda', () async {
      expect(await rvm.cambiarSilencio(600, 600), isNotNull);
      expect(await rvm.cambiarSilencio(23 * 60, 6 * 60), isNull);
      final p = await ObtenerRecordatorios(recRepo)(cliente.id);
      expect(p.sinAvisosDesde, 23 * 60);
      expect(p.sinAvisosHasta, 6 * 60);
    });

    test('migra el formato anterior (solo tipos activos)', () async {
      SharedPreferences.setMockInitialValues({
        'recuerda_mas.recordatorios.u9':
            '{"activos":["resumenManana","cierreDelDia"],"minutosAntes":30,'
            '"sinAvisosDesde":1320,"sinAvisosHasta":420}',
      });
      final p2 = await SharedPreferences.getInstance();
      final migrado = RecordatoriosLocalDataSource(p2).obtener('u9');
      expect(migrado.recordatorios, hasLength(4));
      expect(migrado.porId('resumenManana')!.activo, isTrue);
      expect(migrado.porId('cierreDelDia')!.activo, isTrue);
      expect(migrado.porId('antesDeTarea')!.activo, isFalse);
      expect(migrado.porId('antesDeTarea')!.minutos, 30);
    });

    test('el Operador no puede guardar', () async {
      final op = await nuevoUsuario('op@correo.com', RolUsuario.operador);
      expect(
        () => GuardarRecordatorios(recRepo, auth)(
          op.id,
          const PreferenciasRecordatorios(),
        ),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('Eliminar mi cuenta', () {
    test(
      'borra cuenta, tareas, áreas y recordatorios con la contraseña',
      () async {
        await crearTarea();
        await vm.crearArea(nombre: 'Salud', color: 0xFF4FA35B);
        await GuardarRecordatorios(recRepo, auth)(
          cliente.id,
          const PreferenciasRecordatorios().alternar(
            TipoRecordatorio.cierreDelDia,
          ),
        );
        final eliminar = EliminarMiCuenta(auth, tareasRepo, recRepo, areasRepo);

        expect(
          () => eliminar(usuarioId: cliente.id, contrasena: 'incorrecta'),
          throwsA(isA<AuthException>()),
        );
        expect(await auth.obtenerUsuario(cliente.id), isNotNull);

        await eliminar(usuarioId: cliente.id, contrasena: 'abc123');
        expect(await auth.obtenerUsuario(cliente.id), isNull);
        expect(await tareasRepo.obtenerTareas(cliente.id), isEmpty);
        expect((await areasRepo.obtener(cliente.id)).length, 4);
        expect(prefs.getKeys().where((k) => k.contains(cliente.id)), isEmpty);
      },
    );

    test('el Administrador y el Operador no pueden', () async {
      final admin = await nuevoUsuario(
        'a@correo.com',
        RolUsuario.administrador,
      );
      final op = await nuevoUsuario('o@correo.com', RolUsuario.operador);
      final eliminar = EliminarMiCuenta(auth, tareasRepo, recRepo, areasRepo);
      for (final u in [admin, op]) {
        expect(
          () => eliminar(usuarioId: u.id, contrasena: 'abc123'),
          throwsA(isA<AuthException>()),
        );
      }
    });
  });

  group('Recuperar acceso', () {
    late DateTime reloj;
    late RecuperarAcceso recuperar;

    setUp(() {
      reloj = ahora;
      recuperar = RecuperarAcceso(auth, ahora: () => reloj);
    });

    test(
      'con el código se cambia la contraseña y la vieja deja de servir',
      () async {
        final codigo = await recuperar.solicitarCodigo('Camila@Correo.com');
        expect(codigo, hasLength(6));
        await recuperar.restablecer(
          correo: 'camila@correo.com',
          codigo: codigo,
          contrasenaNueva: 'nueva123',
        );
        expect(await auth.verificarContrasena(cliente.id, 'nueva123'), isTrue);
        expect(await auth.verificarContrasena(cliente.id, 'abc123'), isFalse);
      },
    );

    test('código incorrecto, vencido o agotado', () async {
      final codigo = await recuperar.solicitarCodigo('camila@correo.com');
      Future<void> probar(String c) => recuperar.restablecer(
        correo: 'camila@correo.com',
        codigo: c,
        contrasenaNueva: 'nueva123',
      );
      final malo = codigo == '000000' ? '111111' : '000000';
      expect(() => probar(malo), throwsA(isA<AuthException>()));
      reloj = reloj.add(const Duration(minutes: 11));
      expect(() => probar(codigo), throwsA(isA<AuthException>()));
      expect(await auth.verificarContrasena(cliente.id, 'abc123'), isTrue);
    });

    test('tras 5 intentos fallidos el código se invalida', () async {
      final codigo = await recuperar.solicitarCodigo('camila@correo.com');
      final malo = codigo == '000000' ? '111111' : '000000';
      for (var i = 0; i < 5; i++) {
        try {
          await recuperar.restablecer(
            correo: 'camila@correo.com',
            codigo: malo,
            contrasenaNueva: 'nueva123',
          );
        } on AuthException catch (_) {}
      }
      expect(
        () => recuperar.restablecer(
          correo: 'camila@correo.com',
          codigo: codigo,
          contrasenaNueva: 'nueva123',
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('no recupera cuentas de Administrador ni de Operador, ni '
        'correos que no existen', () async {
      await nuevoUsuario('a@correo.com', RolUsuario.administrador);
      await nuevoUsuario('o@correo.com', RolUsuario.operador);
      for (final c in ['a@correo.com', 'o@correo.com', 'nadie@correo.com']) {
        expect(
          () => recuperar.solicitarCodigo(c),
          throwsA(isA<AuthException>()),
        );
      }
    });

    test('exige una contraseña nueva válida', () async {
      final codigo = await recuperar.solicitarCodigo('camila@correo.com');
      expect(
        () => recuperar.restablecer(
          correo: 'camila@correo.com',
          codigo: codigo,
          contrasenaNueva: '1',
        ),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('Tema', () {
    test(
      'se guarda y se recupera; un valor desconocido vuelve a claro',
      () async {
        final repo = TemaRepositoryImpl(TemaLocalDataSource(prefs));
        expect(await repo.obtener(), TemaApp.claro);
        await repo.guardar(TemaApp.oscuro);
        expect(await repo.obtener(), TemaApp.oscuro);
        expect(TemaApp.desdeNombre('violeta'), TemaApp.claro);
        expect(TemaApp.desdeNombre(null), TemaApp.claro);
      },
    );
  });

  group('Validaciones nuevas', () {
    test('fecha de tarea', () {
      final hoy = DateTime(2026, 9, 18);
      expect(Validaciones.fechaTarea(null, hoy: hoy), isNotNull);
      expect(
        Validaciones.fechaTarea(DateTime(2026, 9, 17), hoy: hoy),
        isNotNull,
      );
      expect(Validaciones.fechaTarea(DateTime(2026, 9, 18), hoy: hoy), isNull);
      expect(
        Validaciones.fechaTarea(DateTime(2030, 1, 1), hoy: hoy),
        isNotNull,
      );
    });

    test('hora, nota y paso', () {
      expect(Validaciones.horaTarea(null), isNull);
      expect(Validaciones.horaTarea(-1), isNotNull);
      expect(Validaciones.horaTarea(1440), isNotNull);
      expect(Validaciones.notaTarea('x' * 501), isNotNull);
      expect(Validaciones.paso(' '), isNotNull);
      expect(Validaciones.paso('Comprar pan'), isNull);
    });
  });
}
