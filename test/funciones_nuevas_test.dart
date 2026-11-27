import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recuerda_mas/app.dart';
import 'package:recuerda_mas/data/datasources/recordatorios_local_datasource.dart';
import 'package:recuerda_mas/data/datasources/usuarios_local_datasource.dart';
import 'package:recuerda_mas/data/models/tarea_model.dart';
import 'package:recuerda_mas/data/repositories/auth_repository_impl.dart';
import 'package:recuerda_mas/data/repositories/recordatorios_repository_impl.dart';
import 'package:recuerda_mas/domain/entities/area_vida.dart';
import 'package:recuerda_mas/domain/entities/perfil_uso.dart';
import 'package:recuerda_mas/domain/entities/preferencias_recordatorios.dart';
import 'package:recuerda_mas/domain/entities/progreso.dart';
import 'package:recuerda_mas/domain/entities/rol_usuario.dart';
import 'package:recuerda_mas/domain/entities/sesion_enfoque.dart';
import 'package:recuerda_mas/domain/entities/tarea.dart';
import 'package:recuerda_mas/domain/errors/auth_exception.dart';
import 'package:recuerda_mas/domain/usecases/guardar_recordatorios.dart';
import 'package:recuerda_mas/presentation/utils/formato.dart';
import 'package:recuerda_mas/presentation/viewmodels/enfoque_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Viernes 18 de septiembre de 2026; la semana va del lunes 14 al domingo 20.
final _ahora = DateTime(2026, 9, 18, 10);

Tarea _t(
  String id, {
  required int dia,
  AreaVida area = AreaVida.trabajo,
  DateTime? hechaEl,
  List<SesionEnfoque> enfoques = const [],
}) => Tarea(
  id: id,
  titulo: 'Tarea $id',
  area: area,
  fecha: DateTime(2026, 9, dia),
  hecha: hechaEl != null,
  completadaEn: hechaEl,
  enfoques: enfoques,
);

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

void main() {
  group('Progreso', () {
    test('porcentaje a tiempo, racha, barras y enfoque de la semana', () {
      final tareas = [
        _t('a', dia: 14, hechaEl: DateTime(2026, 9, 14, 9)),
        _t('b', dia: 15, area: AreaVida.hogar, hechaEl: DateTime(2026, 9, 16)),
        _t('c', dia: 16), // vencida y sin hacer
        _t(
          'd',
          dia: 18,
          enfoques: [
            SesionEnfoque(fecha: DateTime(2026, 9, 18, 8), minutos: 25),
            SesionEnfoque(
              fecha: DateTime(2026, 9, 10),
              minutos: 40,
            ), // otra semana
          ],
        ),
        _t('e', dia: 17, hechaEl: DateTime(2026, 9, 17)),
        _t('f', dia: 20, hechaEl: DateTime(2026, 9, 18)), // adelantada
      ];
      final p = Progreso.desde(tareas, _ahora);

      expect(p.totalHechas, 4);
      expect(p.considerados, 5); // a, b, c, e, f
      expect(p.aTiempo, 3); // a, e, f (b se completó tarde)
      expect(p.porcentaje, 60);
      expect(p.hechasPorDia, [1, 0, 1, 1, 1, 0, 0]);
      expect(p.areaPorDia[0], AreaVida.trabajo);
      expect(p.areaPorDia[1], isNull);
      expect(p.areaPorDia[2], AreaVida.hogar);
      expect(p.racha, 3); // 16, 17 y 18
      expect(p.minutosEnfoque, 25);
    });

    test('la racha sigue viva si hoy aún no hay nada hecho', () {
      final p = Progreso.desde([
        _t('a', dia: 16, hechaEl: DateTime(2026, 9, 16)),
        _t('b', dia: 17, hechaEl: DateTime(2026, 9, 17)),
      ], _ahora);
      expect(p.racha, 2);
    });

    test('sin tareas todo es cero', () {
      final p = Progreso.desde(const [], _ahora);
      expect(p.porcentaje, 0);
      expect(p.racha, 0);
      expect(p.totalHechas, 0);
    });

    test('una tarea hecha sin fecha de completado cuenta en su día', () {
      final p = Progreso.desde([
        Tarea(
          id: 'x',
          titulo: 'x',
          area: AreaVida.hogar,
          fecha: DateTime(2026, 9, 15),
          hecha: true,
        ),
      ], _ahora);
      expect(p.hechasPorDia[1], 1);
    });
  });

  group('Datos nuevos de la tarea', () {
    test('conHecha registra y borra el momento de completado', () {
      final t = _t('a', dia: 18);
      final hecha = t.conHecha(true, _ahora);
      expect(hecha.hecha, isTrue);
      expect(hecha.completadaEn, _ahora);
      expect(hecha.conHecha(false, _ahora).completadaEn, isNull);
    });

    test('JSON conserva completadaEn y enfoques; el viejo sigue leyéndose', () {
      final t = _t(
        'a',
        dia: 18,
        hechaEl: _ahora,
        enfoques: [SesionEnfoque(fecha: _ahora, minutos: 25)],
      );
      final vuelta = TareaModel.fromJson(TareaModel.toJson(t));
      expect(vuelta.completadaEn, _ahora);
      expect(vuelta.enfoques.single.minutos, 25);

      final viejo = TareaModel.toJson(_t('b', dia: 18))
        ..remove('completadaEn')
        ..remove('enfoques');
      final leida = TareaModel.fromJson(viejo);
      expect(leida.completadaEn, isNull);
      expect(leida.enfoques, isEmpty);
    });
  });

  group('Formato', () {
    test('rango de semana, duración y reloj', () {
      expect(Formato.rangoSemana(DateTime(2026, 9, 14)), 'Semana del 14 al 20');
      expect(
        Formato.rangoSemana(DateTime(2026, 9, 28)),
        'Semana del 28 al 4 de oct',
      );
      expect(Formato.mes(DateTime(2026, 9, 18)), 'Septiembre');
      expect(Formato.duracion(250), '4h 10m');
      expect(Formato.duracion(45), '45m');
      expect(Formato.reloj(1104), '18:24');
    });
  });

  group('EnfoqueViewModel', () {
    test('cuenta regresiva, pausa y minutos completos', () {
      final vm = EnfoqueViewModel(duracionSegundos: 25 * 60);
      expect(vm.restanteSegundos, 1500);
      vm.tick(); // sin iniciar no avanza
      expect(vm.restanteSegundos, 1500);

      vm.iniciar();
      expect(vm.corriendo, isTrue);
      for (var i = 0; i < 90; i++) {
        vm.tick();
      }
      expect(vm.restanteSegundos, 1410);
      vm.pausar();
      vm.tick();
      expect(vm.restanteSegundos, 1410);
      expect(vm.terminar(), 1); // 90 s = 1 minuto completo
      vm.dispose();
    });

    test('al llegar a cero se detiene sola', () {
      final vm = EnfoqueViewModel(duracionSegundos: 3)..iniciar();
      vm.tick();
      vm.tick();
      vm.tick();
      expect(vm.completada, isTrue);
      expect(vm.corriendo, isFalse);
      expect(vm.fraccionRestante, 0);
      vm.dispose();
    });
  });

  group('Recordatorios', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test('valores por defecto, alternar y persistir por usuario', () async {
      final repo = RecordatoriosRepositoryImpl(
        RecordatoriosLocalDataSource(prefs),
      );
      final inicial = await repo.obtener('u1');
      expect(inicial.estaActivo(TipoRecordatorio.resumenManana), isTrue);
      expect(inicial.estaActivo(TipoRecordatorio.cierreDelDia), isFalse);

      await repo.guardar(
        'u1',
        inicial
            .alternar(TipoRecordatorio.cierreDelDia)
            .alternar(TipoRecordatorio.resumenManana),
      );
      final guardado = await repo.obtener('u1');
      expect(guardado.estaActivo(TipoRecordatorio.cierreDelDia), isTrue);
      expect(guardado.estaActivo(TipoRecordatorio.resumenManana), isFalse);
      expect(
        (await repo.obtener('u2')).estaActivo(TipoRecordatorio.resumenManana),
        isTrue,
      );
    });

    test('el Operador no puede guardar preferencias', () async {
      final auth = AuthRepositoryImpl(UsuariosLocalDataSource(prefs));
      final repo = RecordatoriosRepositoryImpl(
        RecordatoriosLocalDataSource(prefs),
      );
      Future<String> id(String correo, RolUsuario rol) async =>
          (await auth.crearUsuario(
            nombre: 'Persona',
            correo: correo,
            contrasena: 'abc123',
            perfil: PerfilUso.personal,
            rol: rol,
          )).id;
      final cliente = await id('c@x.com', RolUsuario.cliente);
      final operador = await id('o@x.com', RolUsuario.operador);
      final guardar = GuardarRecordatorios(repo, auth);

      await guardar(
        cliente,
        const PreferenciasRecordatorios(recordatorios: []),
      );
      expect((await repo.obtener(cliente)).activos, isEmpty);
      expect(
        () => guardar(
          operador,
          const PreferenciasRecordatorios(recordatorios: []),
        ),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('Pantallas nuevas', () {
    testWidgets('Cliente: semana, área, progreso, recordatorios y cuenta', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await _registrar(tester, prefs);

      // 08 · Vista de semana (desde Tareas)
      await _tocar(tester, find.text('Tareas'));
      await _tocar(tester, find.byKey(const Key('boton_semana')));
      expect(find.byKey(const Key('semana_mes')), findsOneWidget);
      for (var i = 0; i < 7; i++) {
        expect(find.byKey(Key('dia_$i')), findsOneWidget);
      }
      await _tocar(tester, find.byKey(const Key('dia_3')));
      await _tocar(tester, find.byKey(const Key('semana_siguiente')));
      await _tocar(tester, find.byKey(const Key('semana_anterior')));
      await _tocar(tester, find.byKey(const Key('boton_volver')));

      // 07 · Dentro de un área (desde Mis áreas)
      await _tocar(tester, find.text('Categorías'));
      await _tocar(tester, find.byKey(const Key('area_fila_trabajo')));
      expect(find.byKey(const Key('area_cabecera')), findsOneWidget);
      expect(find.byKey(const Key('area_agregar_tarea')), findsOneWidget);
      await _tocar(tester, find.byKey(const Key('boton_volver')));

      // 12 · Perfil con estadísticas y menú
      await _tocar(tester, find.text('Perfil'));
      expect(find.byKey(const Key('perfil_estadisticas')), findsOneWidget);
      expect(find.text('tareas hechas'), findsOneWidget);

      // 10 · Progreso
      await _tocar(tester, find.byKey(const Key('menu_progreso')));
      expect(find.byKey(const Key('progreso_tarjeta')), findsOneWidget);
      expect(find.byKey(const Key('barra_0')), findsOneWidget);
      expect(find.text('Hechas por día'), findsOneWidget);
      await _tocar(tester, find.byKey(const Key('boton_volver')));

      // 11 · Recordatorios: alternar un aviso y que se conserve
      await _tocar(tester, find.byKey(const Key('menu_recordatorios')));
      Switch interruptor() =>
          tester.widget<Switch>(find.byKey(const Key('switch_cierreDelDia')));
      expect(interruptor().value, isFalse);
      await _tocar(tester, find.byKey(const Key('switch_cierreDelDia')));
      expect(interruptor().value, isTrue);
      expect(find.byKey(const Key('horario_sin_avisos')), findsOneWidget);
      await _tocar(tester, find.byKey(const Key('boton_volver')));
      await _tocar(tester, find.byKey(const Key('menu_recordatorios')));
      expect(interruptor().value, isTrue);
      await _tocar(tester, find.byKey(const Key('boton_volver')));

      // Cuenta y privacidad
      await _tocar(tester, find.byKey(const Key('menu_cuenta')));
      expect(find.byKey(const Key('cuenta_privacidad')), findsOneWidget);
      expect(find.byKey(const Key('cuenta_editar_datos')), findsOneWidget);
      await _tocar(tester, find.byKey(const Key('boton_volver')));
    });

    testWidgets('09 · Modo enfoque desde el detalle de una tarea', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await _registrar(tester, prefs);

      await _tocar(tester, find.byKey(const Key('boton_nueva_tarea')));
      await _escribir(tester, 'campo_titulo_tarea', 'Regar plantas');
      await _tocar(tester, find.byKey(const Key('area_hogar')));
      await _tocar(tester, find.byKey(const Key('boton_guardar_tarea')));
      await _tocar(tester, find.text('Tareas'));
      await _tocar(tester, find.text('Regar plantas'));

      await _tocar(tester, find.byKey(const Key('boton_enfoque')));
      // Primero se elige la duración (25 min por defecto).
      await _tocar(tester, find.byKey(const Key('enfoque_comenzar')));
      final reloj = find.byKey(const Key('enfoque_reloj'));
      expect(reloj, findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      final textoAntes = tester.widget<Text>(reloj).data!;
      expect(textoAntes.startsWith('24:'), isTrue);

      await _tocar(tester, find.byKey(const Key('enfoque_pausar')));
      expect(find.text('Reanudar'), findsOneWidget);
      final congelado = tester.widget<Text>(reloj).data;
      await tester.pump(const Duration(seconds: 5));
      expect(tester.widget<Text>(reloj).data, congelado);

      await _tocar(tester, find.byKey(const Key('enfoque_terminar')));
      expect(find.byKey(const Key('enfoque_reloj')), findsNothing);
      expect(find.text('Sesión terminada (menos de 1 minuto)'), findsOneWidget);
    });

    testWidgets('Invitado: no puede enfocar ni cambiar recordatorios', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await _abrir(tester, prefs);
      await _tocar(tester, find.byKey(const Key('boton_invitado')));

      await _tocar(tester, find.text('Tareas'));
      await _tocar(tester, find.text('Enviar propuesta a cliente'));
      expect(find.byKey(const Key('boton_enfoque')), findsNothing);
      await _tocar(tester, find.text('Volver a Tareas'));

      await _tocar(tester, find.text('Perfil'));
      await _tocar(tester, find.byKey(const Key('menu_recordatorios')));
      expect(
        tester
            .widget<Switch>(find.byKey(const Key('switch_resumenManana')))
            .onChanged,
        isNull,
      );
    });
  });
}
