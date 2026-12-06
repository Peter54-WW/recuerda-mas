import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recuerda_mas/app.dart';
import 'package:recuerda_mas/data/datasources/usuarios_local_datasource.dart';
import 'package:recuerda_mas/data/repositories/auth_repository_impl.dart';
import 'package:recuerda_mas/domain/entities/perfil_uso.dart';
import 'package:recuerda_mas/domain/entities/usuario.dart';
import 'package:recuerda_mas/domain/errors/auth_exception.dart';
import 'package:recuerda_mas/domain/usecases/recuperar_acceso.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Simula "Continuar con Google": la primera vez se cancela la ventana y la
/// segunda se entra con la cuenta de Google.
class _AuthConGoogle extends AuthRepositoryImpl {
  _AuthConGoogle(super.dataSource);

  bool cancelar = true;

  @override
  bool get admiteGoogle => true;

  @override
  Future<Usuario> iniciarSesionConGoogle() async {
    if (cancelar) throw const InicioCanceladoException();
    return registrar(
      nombre: 'Ana García',
      correo: 'ana@gmail.com',
      contrasena: 'google123',
      perfil: PerfilUso.personal,
    );
  }
}

void main() {
  testWidgets('Continuar con Google: cancelar no muestra error; aceptar entra', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final auth = _AuthConGoogle(UsuariosLocalDataSource(prefs));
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

    // En la bienvenida está el botón.
    final boton = find.byKey(const Key('boton_google'));
    expect(boton, findsOneWidget);

    // Cancelar la ventana de Google: sigue en la bienvenida y sin avisos.
    await tester.ensureVisible(boton);
    await tester.tap(boton);
    await tester.pumpAndSettle();
    expect(find.text('Ya tengo cuenta'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    // También aparece en "Ya tengo cuenta" y desde ahí entra.
    await tester.tap(find.text('Ya tengo cuenta'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('boton_google')), findsOneWidget);
    auth.cancelar = false;
    await tester.ensureVisible(find.byKey(const Key('boton_google')));
    await tester.tap(find.byKey(const Key('boton_google')));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Ana García'), findsOneWidget);
  });
}
