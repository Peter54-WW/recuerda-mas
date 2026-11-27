import 'package:flutter_test/flutter_test.dart';
import 'package:recuerda_mas/data/datasources/tareas_local_datasource.dart';
import 'package:recuerda_mas/data/datasources/usuarios_local_datasource.dart';
import 'package:recuerda_mas/data/repositories/auth_repository_impl.dart';
import 'package:recuerda_mas/data/repositories/tareas_repository_impl.dart';
import 'package:recuerda_mas/domain/entities/area_vida.dart';
import 'package:recuerda_mas/domain/entities/prioridad.dart';
import 'package:recuerda_mas/domain/entities/perfil_uso.dart';
import 'package:recuerda_mas/domain/entities/rol_usuario.dart';
import 'package:recuerda_mas/domain/entities/tarea.dart';
import 'package:recuerda_mas/domain/errors/auth_exception.dart';
import 'package:recuerda_mas/domain/usecases/registrar_usuario.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late AuthRepositoryImpl auth;
  late TareasRepositoryImpl tareas;
  final ahora = DateTime(2026, 9, 18, 10);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    auth = AuthRepositoryImpl(UsuariosLocalDataSource(prefs));
    tareas = TareasRepositoryImpl(TareasLocalDataSource(prefs));
  });

  test(
    'registrar siembra tareas y deja sesión; sobrevive a un reinicio',
    () async {
      final u = await RegistrarUsuario(auth, tareas)(
        nombre: 'Camila',
        correo: 'Camila@Correo.com',
        contrasena: 'abc123',
        perfil: PerfilUso.estudiante,
        ahora: ahora,
      );
      expect(u.correo, 'camila@correo.com');
      expect((await tareas.obtenerTareas(u.id)).length, 8);

      // "Reiniciar": repositorios nuevos sobre las mismas preferencias.
      final auth2 = AuthRepositoryImpl(UsuariosLocalDataSource(prefs));
      final restaurado = await auth2.restaurarSesion();
      expect(restaurado?.id, u.id);
      expect(restaurado?.perfil, PerfilUso.estudiante);
      expect(
        restaurado?.rol,
        RolUsuario.cliente,
      ); // el autorregistro es Cliente
    },
  );

  test(
    'correo duplicado y contraseña incorrecta lanzan AuthException',
    () async {
      await RegistrarUsuario(auth, tareas)(
        nombre: 'Camila',
        correo: 'c@correo.com',
        contrasena: 'abc123',
        perfil: PerfilUso.personal,
        ahora: ahora,
      );
      expect(
        () => auth.registrar(
          nombre: 'Otra',
          correo: 'C@correo.com',
          contrasena: 'abc123',
          perfil: PerfilUso.personal,
        ),
        throwsA(isA<AuthException>()),
      );
      expect(
        () => auth.iniciarSesion(correo: 'c@correo.com', contrasena: 'mala999'),
        throwsA(isA<AuthException>()),
      );
      final ok = await auth.iniciarSesion(
        correo: 'c@correo.com',
        contrasena: 'abc123',
      );
      expect(ok.nombre, 'Camila');
    },
  );

  test('la contraseña no se guarda en claro', () async {
    await auth.registrar(
      nombre: 'Camila',
      correo: 'c@correo.com',
      contrasena: 'abc123',
      perfil: PerfilUso.personal,
    );
    final guardado = prefs.getString('recuerda_mas.usuarios')!;
    expect(guardado.contains('abc123'), isFalse);
  });

  test('actualizar perfil y tareas con pasos se guardan y se leen', () async {
    final u = await auth.registrar(
      nombre: 'Camila',
      correo: 'c@correo.com',
      contrasena: 'abc123',
      perfil: PerfilUso.personal,
    );
    await auth.actualizarUsuario(u.id, perfil: PerfilUso.profesional);
    expect((await auth.restaurarSesion())!.perfil, PerfilUso.profesional);

    await tareas.guardarTarea(
      u.id,
      Tarea(
        id: 'x',
        titulo: 'Probar',
        area: AreaVida.finanzas,
        fecha: DateTime(2026, 9, 20),
        minutos: 600,
        prioridad: Prioridad.alta,
        nota: 'hola',
      ),
    );
    final leida = (await tareas.obtenerTareas(u.id)).single;
    expect(leida.titulo, 'Probar');
    expect(leida.area, AreaVida.finanzas);
    expect(leida.prioridad, Prioridad.alta);
    expect(leida.minutos, 600);
    expect(leida.nota, 'hola');
  });
}
