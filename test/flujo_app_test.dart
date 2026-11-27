import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recuerda_mas/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  testWidgets('splash -> bienvenida -> registro -> dashboard, y persiste', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _abrir(tester, prefs);

    // Splash
    expect(find.text('Recuerda Más'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    // Bienvenida
    expect(find.text('Ya tengo cuenta'), findsOneWidget);
    await _tocar(tester, find.text('Crear cuenta'));

    // Validación: enviar vacío muestra errores y no avanza
    await _tocar(tester, find.byKey(const Key('registro_enviar')));
    expect(find.text('Escribe tu nombre'), findsOneWidget);
    expect(find.text('Escribe tu correo'), findsOneWidget);

    await _escribir(tester, 'registro_nombre', 'Camila');
    await _escribir(tester, 'registro_correo', 'camila@correo.com');
    await _escribir(tester, 'registro_contrasena', 'abc123');
    await _escribir(tester, 'registro_confirmar', 'abc123');
    await _tocar(tester, find.byKey(const Key('perfil_estudiante')));
    await _tocar(tester, find.byKey(const Key('registro_enviar')));

    // Dashboard del estudiante
    expect(find.byKey(const Key('dashboard_estudiante')), findsOneWidget);
    expect(find.text('Hola, Camila'), findsOneWidget);
    // El avance de hoy quedó abajo del tablero: bajar hasta verlo.
    await _hacerVisible(tester, find.text('2 de 6'));
    expect(find.text('2 de 6'), findsOneWidget);

    // Crear tarea (formulario) y verla en la lista
    await _tocar(tester, find.byKey(const Key('boton_nueva_tarea')));
    await _tocar(tester, find.byKey(const Key('boton_guardar_tarea')));
    expect(find.text('Escribe qué necesitas hacer'), findsOneWidget);
    await _escribir(tester, 'campo_titulo_tarea', 'Regar plantas');
    await _tocar(tester, find.byKey(const Key('area_hogar')));
    await _tocar(tester, find.byKey(const Key('boton_guardar_tarea')));
    expect(find.text('Tarea guardada'), findsOneWidget);

    await _tocar(tester, find.text('Tareas'));
    expect(find.text('Regar plantas'), findsOneWidget);

    // El estado persiste al cambiar de pestaña
    await _tocar(tester, find.text('Categorías'));
    await _tocar(tester, find.text('Inicio'));
    expect(find.byKey(const Key('dashboard_estudiante')), findsOneWidget);

    // Cambiar el dashboard (perfil de uso) y se conserva
    await _tocar(tester, find.text('Perfil'));
    await _tocar(tester, find.byKey(const Key('perfil_uso_personal')));
    await _tocar(tester, find.text('Inicio'));
    expect(find.byKey(const Key('dashboard_personal')), findsOneWidget);

    await _tocar(tester, find.text('Perfil'));
    await _tocar(tester, find.byKey(const Key('perfil_uso_profesional')));
    await _tocar(tester, find.text('Inicio'));
    expect(find.byKey(const Key('dashboard_profesional')), findsOneWidget);

    // "Reabrir la app": la sesión, el rol y la tarea siguen ahí
    await tester.pumpWidget(const SizedBox());
    await _abrir(tester, prefs);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('dashboard_profesional')), findsOneWidget);
    await _tocar(tester, find.text('Tareas'));
    expect(find.text('Regar plantas'), findsOneWidget);
  });

  testWidgets('login: credenciales malas muestran error, buenas entran', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _abrir(tester, prefs);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    // Crear la cuenta y cerrar sesión
    await _tocar(tester, find.text('Crear cuenta'));
    await _escribir(tester, 'registro_nombre', 'Camila');
    await _escribir(tester, 'registro_correo', 'camila@correo.com');
    await _escribir(tester, 'registro_contrasena', 'abc123');
    await _escribir(tester, 'registro_confirmar', 'abc123');
    await _tocar(tester, find.byKey(const Key('registro_enviar')));
    await _tocar(tester, find.text('Perfil'));
    await _tocar(tester, find.byKey(const Key('boton_cerrar_sesion')));
    expect(find.text('Ya tengo cuenta'), findsOneWidget);

    await _tocar(tester, find.text('Ya tengo cuenta'));
    await _escribir(tester, 'login_correo', 'camila@correo.com');
    await _escribir(tester, 'login_contrasena', 'equivocada1');
    await _tocar(tester, find.byKey(const Key('login_enviar')));
    expect(find.text('Correo o contraseña incorrectos'), findsOneWidget);

    await _escribir(tester, 'login_contrasena', 'abc123');
    await _tocar(tester, find.byKey(const Key('login_enviar')));
    expect(find.text('Hola, Camila'), findsOneWidget);
  });
}
