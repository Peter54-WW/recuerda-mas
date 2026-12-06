import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recuerda_mas/app.dart';
import 'package:recuerda_mas/data/repositories/auth_repository_impl.dart';
import 'package:recuerda_mas/data/datasources/usuarios_local_datasource.dart';
import 'package:recuerda_mas/domain/entities/perfil_uso.dart';
import 'package:recuerda_mas/domain/entities/usuario.dart';
import 'package:recuerda_mas/domain/errors/auth_exception.dart';
import 'package:recuerda_mas/domain/usecases/recuperar_acceso.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Simula Supabase con "Confirmar correo" activado: registrarse no inicia
/// sesión y pide el código; el código correcto es 123456.
class _AuthConConfirmacion extends AuthRepositoryImpl {
  _AuthConConfirmacion(super.dataSource);

  final pendientes = <String>{};
  int reenvios = 0;

  @override
  Future<Usuario> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
    required PerfilUso perfil,
  }) async {
    await super.registrar(
      nombre: nombre,
      correo: correo,
      contrasena: contrasena,
      perfil: perfil,
    );
    await cerrarSesion();
    pendientes.add(correo.toLowerCase());
    throw CorreoSinConfirmarException(correo.toLowerCase());
  }

  @override
  Future<Usuario> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    if (pendientes.contains(correo.toLowerCase())) {
      throw CorreoSinConfirmarException(correo.toLowerCase());
    }
    return super.iniciarSesion(correo: correo, contrasena: contrasena);
  }

  @override
  Future<Usuario> confirmarCorreo({
    required String correo,
    required String codigo,
  }) async {
    if (codigo != '123456') {
      throw const AuthException('El código venció o no es correcto');
    }
    pendientes.remove(correo);
    final u = (await listarUsuarios()).firstWhere((u) => u.correo == correo);
    await dataSource.guardarSesion(u.id);
    return u;
  }

  @override
  Future<void> reenviarCodigoConfirmacion(String correo) async => reenvios++;
}

Future<void> _tocar(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _escribir(WidgetTester tester, String clave, String texto) async {
  final campo = find.byKey(Key(clave));
  await tester.ensureVisible(campo);
  await tester.pumpAndSettle();
  await tester.enterText(
    find.descendant(of: campo, matching: find.byType(TextFormField)),
    texto,
  );
}

void main() {
  testWidgets('crear cuenta -> código del correo -> entra directo a la app', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final auth = _AuthConConfirmacion(UsuariosLocalDataSource(prefs));
    final local = Almacen.local(prefs);
    await tester.pumpWidget(
      crearRecuerdaMasApp(
        prefs,
        almacen: Almacen(
          auth: auth,
          recuperacion: RecuperarAcceso(auth),
          tareas: local.tareas,
          areas: local.areas,
          recordatorios: local.recordatorios,
          configuracion: local.configuracion,
        ),
        duracionSplash: const Duration(milliseconds: 100),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    await _tocar(tester, find.text('Crear cuenta'));
    await _escribir(tester, 'registro_nombre', 'Camila');
    await _escribir(tester, 'registro_correo', 'camila@correo.com');
    await _escribir(tester, 'registro_contrasena', 'abc123');
    await _escribir(tester, 'registro_confirmar', 'abc123');
    await _tocar(tester, find.byKey(const Key('registro_enviar')));

    // Pantalla de confirmación con el correo.
    expect(find.text('Confirma tu correo'), findsOneWidget);
    expect(find.textContaining('camila@correo.com'), findsOneWidget);

    // Reenviar código.
    await _tocar(tester, find.byKey(const Key('confirmar_reenviar')));
    expect(auth.reenvios, 1);
    expect(find.text('Te enviamos un código nuevo'), findsOneWidget);

    // Código equivocado: error y sigue en la pantalla.
    await _escribir(tester, 'confirmar_codigo', '000000');
    await _tocar(tester, find.byKey(const Key('confirmar_enviar')));
    expect(find.byKey(const Key('confirmar_error')), findsOneWidget);

    // Código correcto: entra directo a la app.
    await _escribir(tester, 'confirmar_codigo', '123456');
    await _tocar(tester, find.byKey(const Key('confirmar_enviar')));
    expect(find.text('Confirma tu correo'), findsNothing);
    expect(find.text('Hola, Camila'), findsOneWidget);
  });
}
