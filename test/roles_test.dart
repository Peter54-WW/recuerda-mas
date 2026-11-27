import 'package:flutter_test/flutter_test.dart';
import 'package:recuerda_mas/data/datasources/configuracion_local_datasource.dart';
import 'package:recuerda_mas/data/datasources/tareas_local_datasource.dart';
import 'package:recuerda_mas/data/datasources/usuarios_local_datasource.dart';
import 'package:recuerda_mas/data/repositories/auth_repository_impl.dart';
import 'package:recuerda_mas/data/repositories/configuracion_repository_impl.dart';
import 'package:recuerda_mas/data/repositories/tareas_repository_impl.dart';
import 'package:recuerda_mas/domain/entities/area_vida.dart';
import 'package:recuerda_mas/domain/entities/configuracion_sistema.dart';
import 'package:recuerda_mas/domain/entities/perfil_uso.dart';
import 'package:recuerda_mas/domain/entities/rol_usuario.dart';
import 'package:recuerda_mas/domain/entities/tarea.dart';
import 'package:recuerda_mas/domain/entities/usuario.dart';
import 'package:recuerda_mas/domain/errors/auth_exception.dart';
import 'package:recuerda_mas/domain/usecases/actualizar_datos_usuario.dart';
import 'package:recuerda_mas/domain/usecases/actualizar_perfil_uso.dart';
import 'package:recuerda_mas/domain/usecases/actualizar_rol.dart';
import 'package:recuerda_mas/domain/usecases/eliminar_usuario.dart';
import 'package:recuerda_mas/domain/usecases/guardar_configuracion.dart';
import 'package:recuerda_mas/domain/usecases/guardar_tarea.dart';
import 'package:recuerda_mas/domain/usecases/listar_usuarios.dart';
import 'package:recuerda_mas/domain/usecases/obtener_panorama_global.dart';
import 'package:recuerda_mas/domain/usecases/registrar_usuario.dart';
import 'package:recuerda_mas/domain/usecases/sembrar_cuentas_base.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late AuthRepositoryImpl auth;
  late TareasRepositoryImpl tareas;
  late ConfiguracionRepositoryImpl config;
  late Usuario admin;
  late Usuario cliente;
  late Usuario operador;
  final ahora = DateTime(2026, 9, 18, 10);

  Future<Usuario> crear(String correo, RolUsuario rol) => auth.crearUsuario(
    nombre: 'Persona',
    correo: correo,
    contrasena: 'abc123',
    perfil: PerfilUso.personal,
    rol: rol,
  );

  Tarea tarea(String id) => Tarea(
    id: id,
    titulo: 'Tarea $id',
    area: AreaVida.hogar,
    fecha: DateTime(2026, 9, 18),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    auth = AuthRepositoryImpl(UsuariosLocalDataSource(prefs));
    tareas = TareasRepositoryImpl(TareasLocalDataSource(prefs));
    config = ConfiguracionRepositoryImpl(ConfiguracionLocalDataSource(prefs));
    admin = await crear('admin@x.com', RolUsuario.administrador);
    cliente = await crear('cliente@x.com', RolUsuario.cliente);
    operador = await crear('operador@x.com', RolUsuario.operador);
  });

  group('permisos por rol', () {
    test('tabla de capacidades', () {
      expect(RolUsuario.administrador.puedeGestionarUsuarios, isTrue);
      expect(RolUsuario.administrador.usaDashboards, isFalse);
      expect(RolUsuario.cliente.puedeEditarTareas, isTrue);
      expect(RolUsuario.cliente.puedeGestionarUsuarios, isFalse);
      expect(RolUsuario.operador.puedeEditarTareas, isFalse);
      expect(RolUsuario.operador.puedeEditarPerfil, isFalse);
      expect(RolUsuario.operador.usaDashboards, isTrue);
    });

    test('solo el Cliente puede guardar tareas', () async {
      final guardar = GuardarTarea(tareas, auth);
      await guardar(cliente.id, tarea('a'));
      expect((await tareas.obtenerTareas(cliente.id)).length, 1);

      expect(
        () => guardar(operador.id, tarea('b')),
        throwsA(isA<AuthException>()),
      );
      expect(
        () => guardar(admin.id, tarea('c')),
        throwsA(isA<AuthException>()),
      );
      expect(await tareas.obtenerTareas(operador.id), isEmpty);
    });

    test('solo el Administrador lista, cambia roles y elimina', () async {
      expect((await ListarUsuarios(auth)(admin.id)).length, 3);
      expect(
        () => ListarUsuarios(auth)(cliente.id),
        throwsA(isA<AuthException>()),
      );
      expect(
        () => ActualizarRol(auth)(
          actorId: cliente.id,
          usuarioId: cliente.id,
          rol: RolUsuario.administrador,
        ),
        throwsA(isA<AuthException>()),
      );
      expect(
        () => EliminarUsuario(auth, tareas)(
          actorId: operador.id,
          usuarioId: cliente.id,
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('el administrador cambia el rol de otro y no el suyo', () async {
      final nuevo = await ActualizarRol(auth)(
        actorId: admin.id,
        usuarioId: operador.id,
        rol: RolUsuario.cliente,
      );
      expect(nuevo.rol, RolUsuario.cliente);
      expect(
        () => ActualizarRol(auth)(
          actorId: admin.id,
          usuarioId: admin.id,
          rol: RolUsuario.cliente,
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('eliminar borra la cuenta y sus tareas; no a uno mismo', () async {
      await GuardarTarea(tareas, auth)(cliente.id, tarea('a'));
      final eliminar = EliminarUsuario(auth, tareas);
      await eliminar(actorId: admin.id, usuarioId: cliente.id);
      expect(await auth.obtenerUsuario(cliente.id), isNull);
      expect(await tareas.obtenerTareas(cliente.id), isEmpty);
      expect(
        () => eliminar(actorId: admin.id, usuarioId: admin.id),
        throwsA(isA<AuthException>()),
      );
    });

    test(
      'editar datos: propios según rol, ajenos solo el administrador',
      () async {
        final editar = ActualizarDatosUsuario(auth);
        final propio = await editar(
          actorId: cliente.id,
          usuarioId: cliente.id,
          nombre: 'Nuevo Nombre',
          correo: 'nuevo@x.com',
        );
        expect(propio.correo, 'nuevo@x.com');

        expect(
          () => editar(
            actorId: operador.id,
            usuarioId: operador.id,
            nombre: 'Otro',
            correo: 'otro@x.com',
          ),
          throwsA(isA<AuthException>()),
        );
        expect(
          () => editar(
            actorId: cliente.id,
            usuarioId: operador.id,
            nombre: 'Otro',
            correo: 'otro@x.com',
          ),
          throwsA(isA<AuthException>()),
        );
        final ajeno = await editar(
          actorId: admin.id,
          usuarioId: operador.id,
          nombre: 'Editado',
          correo: 'editado@x.com',
        );
        expect(ajeno.nombre, 'Editado');
      },
    );

    test('Cliente y Operador cambian dashboard; Administrador no', () async {
      final cambiar = ActualizarPerfilUso(auth);
      expect(
        (await cambiar(operador.id, PerfilUso.estudiante)).perfil,
        PerfilUso.estudiante,
      );
      expect(
        (await cambiar(cliente.id, PerfilUso.profesional)).perfil,
        PerfilUso.profesional,
      );
      expect(
        () => cambiar(admin.id, PerfilUso.estudiante),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('supervisión y sistema', () {
    test('panorama global suma tareas de todos', () async {
      await GuardarTarea(tareas, auth)(cliente.id, tarea('a'));
      final p = await ObtenerPanoramaGlobal(auth, tareas)(admin.id);
      expect(p.usuarios.length, 3);
      expect(p.totalTareas, 1);
      expect(p.usuariosConRol(RolUsuario.cliente), 1);
      expect(
        () => ObtenerPanoramaGlobal(auth, tareas)(cliente.id),
        throwsA(isA<AuthException>()),
      );
    });

    test('la configuración solo la cambia el administrador', () async {
      const nueva = ConfiguracionSistema(permitirRegistro: false);
      await GuardarConfiguracion(auth, config)(admin.id, nueva);
      expect((await config.obtener()).permitirRegistro, isFalse);
      expect(
        () => GuardarConfiguracion(auth, config)(cliente.id, nueva),
        throwsA(isA<AuthException>()),
      );
    });

    test('con el registro desactivado no se crean cuentas', () async {
      await config.guardar(const ConfiguracionSistema(permitirRegistro: false));
      expect(
        () => RegistrarUsuario(auth, tareas, config)(
          nombre: 'Nueva',
          correo: 'nueva@x.com',
          contrasena: 'abc123',
          perfil: PerfilUso.personal,
          ahora: ahora,
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('sin siembra de ejemplo la cuenta nueva empieza vacía', () async {
      await config.guardar(
        const ConfiguracionSistema(sembrarTareasEjemplo: false),
      );
      final u = await RegistrarUsuario(auth, tareas, config)(
        nombre: 'Nueva',
        correo: 'nueva@x.com',
        contrasena: 'abc123',
        perfil: PerfilUso.personal,
        ahora: ahora,
      );
      expect(u.rol, RolUsuario.cliente);
      expect(await tareas.obtenerTareas(u.id), isEmpty);
    });
  });

  group('cuentas base y migración', () {
    test('se crean administrador e invitado (Operador)', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await SharedPreferences.getInstance();
      final a = AuthRepositoryImpl(UsuariosLocalDataSource(p));
      final t = TareasRepositoryImpl(TareasLocalDataSource(p));
      final base = SembrarCuentasBase(a, t);
      await base.asegurarAdministrador();
      await base.asegurarAdministrador(); // idempotente
      await base.asegurarInvitado(ahora);
      final usuarios = await a.listarUsuarios();
      expect(usuarios.length, 2);
      final adminBase = await a.iniciarSesion(
        correo: SembrarCuentasBase.correoAdmin,
        contrasena: SembrarCuentasBase.contrasenaAdmin,
      );
      expect(adminBase.rol, RolUsuario.administrador);
      final inv = await a.iniciarSesion(
        correo: SembrarCuentasBase.correoInvitado,
        contrasena: SembrarCuentasBase.contrasenaInvitado,
      );
      expect(inv.rol, RolUsuario.operador);
      expect((await t.obtenerTareas(inv.id)).isNotEmpty, isTrue);
    });

    test('cuentas guardadas con el modelo viejo pasan a Cliente', () async {
      SharedPreferences.setMockInitialValues({
        'recuerda_mas.usuarios': '[{"id":"u1","nombre":"Vieja","correo":"v@x.com","rol":"estudiante","hash":"h"}]',
      });
      final p = await SharedPreferences.getInstance();
      final a = AuthRepositoryImpl(UsuariosLocalDataSource(p));
      final u = (await a.listarUsuarios()).single;
      expect(u.rol, RolUsuario.cliente);
      expect(u.perfil, PerfilUso.estudiante);
    });
  });
}
