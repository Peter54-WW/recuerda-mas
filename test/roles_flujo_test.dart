import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recuerda_mas/app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recuerda_mas/presentation/widgets/barra_navegacion.dart';

Future<void> _abrir(WidgetTester tester, SharedPreferences prefs) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    crearRecuerdaMasApp(
      prefs,
      duracionSplash: const Duration(milliseconds: 100),
    ),
  );
  await tester.pumpAndSettle(const Duration(milliseconds: 300));
}

/// Las listas largas (ListView) no construyen lo que está fuera de la
/// pantalla: si el elemento todavía no existe, baja por la lista visible
/// hasta encontrarlo (primero hacia abajo y, si no aparece, hacia arriba).
Future<void> _hacerVisible(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    final lista = find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .hitTestable();
    if (lista.evaluate().isNotEmpty) {
      try {
        await tester.scrollUntilVisible(f, 200, scrollable: lista.first);
      } on StateError {
        await tester.scrollUntilVisible(f, -200, scrollable: lista.first);
      }
    }
  }
  await tester.ensureVisible(f);
}

/// Pestaña de la barra inferior (el mismo texto puede aparecer en la
/// pantalla, p. ej. la métrica "Usuarios" del resumen).
Finder _pestana(String texto) => find.descendant(
  of: find.byType(BarraNavegacion),
  matching: find.text(texto),
);

Future<void> _escribir(WidgetTester tester, String clave, String texto) async {
  final campo = find.byKey(Key(clave));
  await _hacerVisible(tester, campo);
  // Esperar a que termine el desplazamiento y las animaciones del
  // formulario (p. ej. errores que desaparecen): si no, el toque cae en
  // la posición vieja.
  await tester.pumpAndSettle();
  await tester.enterText(
    find.descendant(of: campo, matching: find.byType(TextFormField)),
    texto,
  );
}

Future<void> _tocar(WidgetTester tester, Finder f) async {
  await _hacerVisible(tester, f);
  // Esperar a que termine el desplazamiento y las animaciones del
  // formulario (p. ej. errores que desaparecen): si no, el toque cae en
  // la posición vieja.
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Invitado (Operador): ve todo pero no puede modificar', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _abrir(tester, prefs);

    await _tocar(tester, find.byKey(const Key('boton_invitado')));
    expect(find.byKey(const Key('banner_solo_lectura')), findsOneWidget);
    expect(find.byKey(const Key('boton_nueva_tarea')), findsNothing);

    await _tocar(tester, _pestana('Tareas'));
    expect(find.text('Enviar propuesta a cliente'), findsOneWidget);
    final checks = tester.widgetList<Checkbox>(find.byType(Checkbox));
    expect(checks.every((c) => c.onChanged == null), isTrue);

    await _tocar(tester, _pestana('Perfil'));
    expect(find.byKey(const Key('boton_editar_datos')), findsNothing);
  });

  testWidgets('Administrador: ve el panel y puede gestionar usuarios', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _abrir(tester, prefs);

    // Entra el admin por defecto.
    await _tocar(tester, find.text('Ya tengo cuenta'));
    await _escribir(tester, 'login_correo', 'admin@recuerdamas.app');
    await _escribir(tester, 'login_contrasena', 'Admin123');
    await _tocar(tester, find.byKey(const Key('login_enviar')));

    expect(find.byKey(const Key('admin_resumen')), findsOneWidget);
    expect(find.byKey(const Key('boton_nueva_tarea')), findsNothing);

    await _tocar(tester, _pestana('Usuarios'));
    expect(find.byKey(const Key('admin_usuarios')), findsOneWidget);
    expect(
      find.byKey(const Key('usuario_admin@recuerdamas.app')),
      findsOneWidget,
    );

    await _tocar(tester, _pestana('Tareas'));
    expect(find.byKey(const Key('admin_tareas')), findsOneWidget);
  });

  testWidgets('Cliente nuevo: puede crear tareas y no ve el panel admin', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _abrir(tester, prefs);

    await _tocar(tester, find.text('Crear cuenta'));
    await _escribir(tester, 'registro_nombre', 'Camila');
    await _escribir(tester, 'registro_correo', 'camila@correo.com');
    await _escribir(tester, 'registro_contrasena', 'abc123');
    await _escribir(tester, 'registro_confirmar', 'abc123');
    await _tocar(tester, find.byKey(const Key('registro_enviar')));

    expect(find.byKey(const Key('boton_nueva_tarea')), findsOneWidget);
    expect(find.byKey(const Key('banner_solo_lectura')), findsNothing);
    expect(find.byKey(const Key('admin_resumen')), findsNothing);
  });
}
