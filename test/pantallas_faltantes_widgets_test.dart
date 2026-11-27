// Flujos de interfaz de las pantallas que faltaban. Requieren el motor de
// Flutter: ejecútalos con `flutter test`.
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

Future<void> _registrar(WidgetTester tester, SharedPreferences prefs) async {
  await _abrir(tester, prefs);
  await _tocar(tester, find.text('Crear cuenta'));
  await _escribir(tester, 'registro_nombre', 'Camila');
  await _escribir(tester, 'registro_correo', 'camila@correo.com');
  await _escribir(tester, 'registro_contrasena', 'abc123');
  await _escribir(tester, 'registro_confirmar', 'abc123');
  await _tocar(tester, find.byKey(const Key('registro_enviar')));
}

Future<void> _crearTarea(WidgetTester tester, String titulo) async {
  await _tocar(tester, find.byKey(const Key('boton_nueva_tarea')));
  await _escribir(tester, 'campo_titulo_tarea', titulo);
  await _tocar(tester, find.byKey(const Key('area_hogar')));
  await _tocar(tester, find.byKey(const Key('boton_guardar_tarea')));
}

void main() {
  testWidgets('Editar una tarea y luego archivarla con confirmación', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _registrar(tester, prefs);
    await _crearTarea(tester, 'Regar plantas');
    await _tocar(tester, find.text('Tareas'));
    await _tocar(tester, find.text('Regar plantas'));

    await _tocar(tester, find.byKey(const Key('boton_editar_tarea')));
    await _escribir(tester, 'campo_titulo_tarea', 'Regar el jardín');
    await _tocar(tester, find.byKey(const Key('boton_guardar_tarea')));
    expect(find.text('Regar el jardín'), findsWidgets);

    await _tocar(tester, find.byKey(const Key('boton_editar_tarea')));
    await _tocar(tester, find.byKey(const Key('boton_archivar_tarea')));
    await _tocar(tester, find.byKey(const Key('dialogo_confirmar')));
    // El detalle se cierra y la tarea ya no está en la lista.
    expect(find.byKey(const Key('boton_editar_tarea')), findsNothing);
    expect(find.text('Regar el jardín'), findsNothing);
  });

  testWidgets('Crear un área nueva desde Mis áreas', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _registrar(tester, prefs);
    await _tocar(tester, find.text('Perfil'));
    await _tocar(tester, find.byKey(const Key('menu_areas')));
    await _tocar(tester, find.byKey(const Key('boton_crear_area')));
    await _escribir(tester, 'campo_nombre_area', 'Salud');
    await _tocar(tester, find.byKey(const Key('boton_guardar_area')));
    expect(find.text('Salud'), findsWidgets);
  });

  testWidgets('Crear un recordatorio nuevo', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _registrar(tester, prefs);
    await _tocar(tester, find.text('Perfil'));
    await _tocar(tester, find.byKey(const Key('menu_recordatorios')));
    await _tocar(tester, find.byKey(const Key('boton_nuevo_recordatorio')));
    // Los 4 avisos de fábrica ya existen y la app no deja duplicarlos:
    // se crea uno distinto (30 min antes de cada tarea).
    await _tocar(tester, find.byKey(const Key('tipo_antesDeTarea')));
    await _tocar(tester, find.byKey(const Key('antes_30')));
    await _tocar(tester, find.byKey(const Key('boton_guardar_recordatorio')));
    expect(find.text('Recordatorio creado'), findsOneWidget);
  });

  testWidgets('Cambiar la apariencia a oscuro', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _registrar(tester, prefs);
    await _tocar(tester, find.text('Perfil'));
    await _tocar(tester, find.byKey(const Key('menu_apariencia')));
    await _tocar(tester, find.byKey(const Key('opcion_tema_oscuro')));
    expect(prefs.getString('recuerda_mas.tema'), 'oscuro');
  });

  testWidgets('Recuperar acceso desde el inicio de sesión', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _registrar(tester, prefs);
    await _tocar(tester, find.text('Perfil'));
    await _tocar(tester, find.byKey(const Key('boton_cerrar_sesion')));
    await _tocar(tester, find.text('Ya tengo cuenta'));
    await _tocar(tester, find.byKey(const Key('login_olvide')));
    await _escribir(tester, 'recuperar_correo', 'camila@correo.com');
    await _tocar(tester, find.byKey(const Key('recuperar_pedir')));
    expect(find.byKey(const Key('recuperar_codigo_visible')), findsOneWidget);
  });
}
