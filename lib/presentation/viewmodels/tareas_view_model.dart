import 'package:flutter/foundation.dart';

import '../../domain/ids.dart';
import '../../domain/entities/area_vida.dart';
import '../../domain/entities/historial_enfoque.dart';
import '../../domain/entities/paso.dart';
import '../../domain/entities/prioridad.dart';
import '../../domain/entities/progreso.dart';
import '../../domain/entities/resumen_inicio.dart';
import '../../domain/entities/sesion_enfoque.dart';
import '../../domain/entities/tarea.dart';
import '../../domain/errors/auth_exception.dart';
import '../../domain/errors/regla_exception.dart';
import '../../domain/fechas.dart';
import '../../domain/usecases/eliminar_area.dart';
import '../../domain/usecases/eliminar_tarea.dart';
import '../../domain/usecases/guardar_area.dart';
import '../../domain/usecases/guardar_tarea.dart';
import '../../domain/usecases/obtener_areas.dart';
import '../../domain/usecases/obtener_tareas.dart';
import '../../domain/validaciones.dart';

enum FiltroTareas {
  hoy('Hoy'),
  semana('Semana'),
  todas('Todas'),
  hechas('Hechas'),
  archivadas('Archivadas');

  final String nombre;

  const FiltroTareas(this.nombre);
}

/// Única fuente de verdad de las tareas y las áreas del usuario. Inicio,
/// Tareas, Detalle, Áreas y Progreso leen de aquí, así todo queda
/// sincronizado.
///
/// Las funciones de eliminar tareas y de gestionar áreas son opcionales: sin
/// ellas el ViewModel trabaja con las cuatro áreas de fábrica.
class TareasViewModel extends ChangeNotifier {
  final ObtenerTareas obtenerTareas;
  final GuardarTarea guardarTarea;
  final EliminarTarea? eliminarTarea;
  final ObtenerAreas? obtenerAreas;
  final GuardarArea? guardarArea;
  final EliminarArea? eliminarArea;
  final DateTime Function() _ahora;

  TareasViewModel({
    required this.obtenerTareas,
    required this.guardarTarea,
    this.eliminarTarea,
    this.obtenerAreas,
    this.guardarArea,
    this.eliminarArea,
    DateTime Function()? ahora,
  }) : _ahora = ahora ?? DateTime.now;

  String? _usuarioId;
  bool _puedeEditar = true;
  List<Tarea> _tareas = const [];
  List<AreaVida> _areas = AreaVida.base;
  bool _cargando = false;
  String? _error;
  FiltroTareas _filtro = FiltroTareas.hoy;

  DateTime get ahora => _ahora();
  bool get cargando => _cargando;

  /// Todas las tareas cargadas (incluye hechas y archivadas).
  List<Tarea> get todas => _tareas;

  /// Usuario cuyas tareas se cargaron bien (null si no hay o falló).
  String? get cargadoPara => _cargadoPara;
  String? _cargadoPara;

  /// false para el rol Operador/Invitado: puede consultar pero no modificar.
  bool get puedeEditar => _puedeEditar;

  /// Puede crear, editar, archivar y eliminar áreas.
  bool get puedeGestionarAreas => _puedeEditar && guardarArea != null;
  String? get error => _error;
  FiltroTareas get filtro => _filtro;

  Future<void> cargar(String usuarioId, {bool puedeEditar = true}) async {
    _usuarioId = usuarioId;
    _puedeEditar = puedeEditar;
    _cargando = true;
    _error = null;
    _cargadoPara = null;
    try {
      final cargadas = await obtenerTareas(usuarioId);
      final areas = obtenerAreas;
      _areas = areas == null ? AreaVida.base : await areas(usuarioId);
      _tareas = _conAreasActuales(cargadas);
      _cargadoPara = usuarioId;
    } catch (_) {
      _tareas = const [];
      _areas = AreaVida.base;
      _error = 'No se pudieron cargar tus tareas';
    }
    _cargando = false;
    notifyListeners();
  }

  void cambiarFiltro(FiltroTareas filtro) {
    _filtro = filtro;
    notifyListeners();
  }

  // ---- Áreas ----

  /// Todas las áreas del usuario, activas y archivadas.
  List<AreaVida> get areas => _areas;

  /// Áreas que se ofrecen al crear tareas y se ven en Mis áreas.
  List<AreaVida> get areasActivas => [
    for (final a in _areas)
      if (!a.archivada) a,
  ];

  List<AreaVida> get areasArchivadas => [
    for (final a in _areas)
      if (a.archivada) a,
  ];

  /// Versión actual de un área (con su nombre y color de ahora). Si ya no
  /// existe devuelve la misma que se le pasó.
  AreaVida areaDe(AreaVida area) {
    for (final a in _areas) {
      if (a.id == area.id) return a;
    }
    return area;
  }

  /// Cuántas tareas tiene un área en total (hechas, pendientes y archivadas).
  int totalTareasEn(AreaVida area) =>
      _tareas.where((t) => t.area.id == area.id).length;

  List<Tarea> _conAreasActuales(List<Tarea> tareas) => [
    for (final t in tareas) t.copyWith(area: areaDe(t.area)),
  ];

  // ---- Consultas ----

  /// Busca por id, incluidas las archivadas.
  Tarea? porId(String id) {
    for (final t in _tareas) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Tareas que no están archivadas.
  List<Tarea> get _activas => [
    for (final t in _tareas)
      if (!t.archivada) t,
  ];

  List<Tarea> _ordenar(Iterable<Tarea> tareas) {
    final lista = tareas.toList();
    lista.sort((a, b) {
      if (a.hecha != b.hecha) return a.hecha ? 1 : -1;
      return a.momento.compareTo(b.momento);
    });
    return lista;
  }

  /// Tareas que muestra la pantalla Tareas según el filtro activo.
  List<Tarea> get visibles {
    final hoy = ahora;
    final inicio = DateTime(hoy.year, hoy.month, hoy.day);
    final fin = DateTime(hoy.year, hoy.month, hoy.day + 7);
    final activas = _activas;
    return _ordenar(switch (_filtro) {
      FiltroTareas.hoy => activas.where((t) => t.esDelDia(hoy)),
      FiltroTareas.semana => activas.where(
        (t) => !t.fecha.isBefore(inicio) && t.fecha.isBefore(fin),
      ),
      FiltroTareas.todas => activas,
      FiltroTareas.hechas => activas.where((t) => t.hecha),
      FiltroTareas.archivadas => _tareas.where((t) => t.archivada),
    });
  }

  List<Tarea> get pendientes => _ordenar(_activas.where((t) => !t.hecha));

  int get pendientesTotal => _activas.where((t) => !t.hecha).length;

  int pendientesEn(AreaVida area) =>
      _activas.where((t) => !t.hecha && t.area == area).length;

  /// Próximas tareas pendientes, opcionalmente solo de ciertas áreas.
  List<Tarea> proximas({Set<AreaVida>? areas, int limite = 3}) => pendientes
      .where((t) => areas == null || areas.contains(t.area))
      .take(limite)
      .toList();

  /// Tareas de un día concreto, ordenadas por hora (Vista de semana).
  List<Tarea> deLaFecha(DateTime dia) =>
      _ordenar(_activas.where((t) => t.esDelDia(dia)));

  /// Tareas de un área, pendientes primero (Dentro de un área).
  List<Tarea> deArea(AreaVida area) =>
      _ordenar(_activas.where((t) => t.area == area));

  /// Tareas del área completadas durante la semana actual.
  int hechasEstaSemanaEn(AreaVida area) {
    final lunes = Fechas.inicioSemana(ahora);
    final siguiente = Fechas.sumarDias(lunes, 7);
    return _tareas
        .where(
          (t) =>
              t.hecha &&
              t.area == area &&
              !t.diaCompletada.isBefore(lunes) &&
              t.diaCompletada.isBefore(siguiente),
        )
        .length;
  }

  /// El progreso se calcula siempre a partir de las tareas: nunca se edita.
  /// Las tareas hechas conservan su historial aunque estén archivadas; una
  /// pendiente archivada ya no cuenta.
  Progreso get progreso => Progreso.desde([
    for (final t in _tareas)
      if (!t.archivada || t.hecha) t,
  ], ahora);

  ResumenInicio resumen(String nombreUsuario) => ResumenInicio.desde(
    nombreUsuario: nombreUsuario,
    tareas: _activas,
    ahora: ahora,
  );

  /// Sesiones de enfoque de todas las tareas (también las archivadas).
  HistorialEnfoque get historialEnfoque =>
      HistorialEnfoque.desde(_tareas, ahora);

  // ---- Acciones (actualizan en memoria y guardan en disco) ----

  /// Valida los datos de una tarea. [original] es la fecha que ya tenía (al
  /// editar): una tarea vencida puede conservar su fecha.
  String? _validar({
    required String titulo,
    required DateTime fecha,
    required int? minutos,
    DateTime? venceEn,
    DateTime? venceOriginal,
    required String nota,
    required List<Paso> pasos,
    DateTime? original,
  }) {
    final error =
        Validaciones.tituloTarea(titulo) ??
        Validaciones.notaTarea(nota) ??
        Validaciones.fechaTarea(fecha, hoy: ahora, original: original) ??
        Validaciones.horaTarea(minutos) ??
        Validaciones.vencimientoTarea(
          venceEn,
          fecha: fecha,
          minutos: minutos,
          ahora: ahora,
          original: venceOriginal,
        );
    if (error != null) return error;
    for (final p in pasos) {
      final e = Validaciones.paso(p.titulo);
      if (e != null) return e;
    }
    return null;
  }

  /// Crea una tarea. Devuelve el mensaje de error, o null si salió bien.
  Future<String?> crear({
    required String titulo,
    required AreaVida area,
    required DateTime fecha,
    int? minutos,
    DateTime? venceEn,
    required Prioridad prioridad,
    String nota = '',
    List<Paso> pasos = const [],
  }) async {
    final uid = _usuarioId;
    if (uid == null || !_puedeEditar) return 'Tu rol es de solo lectura';
    final error = _validar(
      titulo: titulo,
      fecha: fecha,
      minutos: minutos,
      venceEn: venceEn,
      nota: nota,
      pasos: pasos,
    );
    if (error != null) return error;
    final tarea = Tarea(
      id: Ids.nuevo('t'),
      titulo: titulo.trim(),
      area: areaDe(area),
      fecha: Fechas.dia(fecha),
      minutos: minutos,
      prioridad: prioridad,
      nota: nota.trim(),
      pasos: [
        for (final p in pasos) Paso(titulo: p.titulo.trim(), hecho: p.hecho),
      ],
      creadaEn: ahora,
      venceEn: venceEn,
    );
    _tareas = [..._tareas, tarea];
    notifyListeners();
    await _persistir(uid, tarea);
    return null;
  }

  /// Edita una tarea existente. Conserva si está hecha, cuándo se completó y
  /// sus sesiones de enfoque. Devuelve el mensaje de error, o null.
  Future<String?> editar(
    String id, {
    required String titulo,
    required AreaVida area,
    required DateTime fecha,
    int? minutos,
    DateTime? venceEn,
    required Prioridad prioridad,
    String nota = '',
    required List<Paso> pasos,
  }) async {
    final uid = _usuarioId;
    final actual = porId(id);
    if (uid == null || !_puedeEditar) return 'Tu rol es de solo lectura';
    if (actual == null) return 'Esta tarea ya no existe';
    final error = _validar(
      titulo: titulo,
      fecha: fecha,
      minutos: minutos,
      venceEn: venceEn,
      venceOriginal: actual.venceEn,
      nota: nota,
      pasos: pasos,
      original: actual.fecha,
    );
    if (error != null) return error;
    await _actualizar(
      id,
      (t) => t.copyWith(
        titulo: titulo.trim(),
        area: areaDe(area),
        fecha: Fechas.dia(fecha),
        minutos: minutos,
        quitarHora: minutos == null,
        venceEn: venceEn,
        quitarVencimiento: venceEn == null,
        prioridad: prioridad,
        nota: nota.trim(),
        pasos: [
          for (final p in pasos) Paso(titulo: p.titulo.trim(), hecho: p.hecho),
        ],
      ),
    );
    return null;
  }

  Future<void> archivar(String id) =>
      _actualizar(id, (t) => t.copyWith(archivada: true));

  Future<void> restaurar(String id) =>
      _actualizar(id, (t) => t.copyWith(archivada: false));

  /// Elimina una tarea. Solo las pendientes y sin sesiones de enfoque: las
  /// demás se archivan. Devuelve el mensaje de error, o null.
  Future<String?> borrar(String id) async {
    final uid = _usuarioId;
    final eliminar = eliminarTarea;
    if (uid == null || !_puedeEditar) return 'Tu rol es de solo lectura';
    if (eliminar == null) return 'No se puede eliminar en este momento';
    try {
      await eliminar(uid, id);
    } on AuthException catch (e) {
      return e.mensaje;
    } on ReglaException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'No se pudo eliminar la tarea';
    }
    _tareas = [
      for (final t in _tareas)
        if (t.id != id) t,
    ];
    notifyListeners();
    return null;
  }

  Future<void> alternarHecha(String id) =>
      _actualizar(id, (t) => t.conHecha(!t.hecha, ahora));

  /// Guarda una sesión de Modo enfoque en la tarea. [inicio] es el momento en
  /// que empezó la sesión (el fin es ahora).
  Future<void> registrarEnfoque(String id, int minutos, {DateTime? inicio}) {
    if (minutos <= 0) return Future.value();
    return _actualizar(
      id,
      (t) => t.conEnfoque(
        SesionEnfoque(fecha: ahora, minutos: minutos, inicioReal: inicio),
      ),
    );
  }

  Future<void> alternarPaso(String id, int indice) {
    return _actualizar(id, (t) {
      if (indice < 0 || indice >= t.pasos.length) return t;
      final pasos = [...t.pasos];
      pasos[indice] = pasos[indice].copyWith(hecho: !pasos[indice].hecho);
      return t.copyWith(pasos: pasos);
    });
  }

  /// Agrega un paso al final de la tarea. Devuelve el error, o null.
  Future<String?> agregarPaso(String id, String titulo) async {
    final error = Validaciones.paso(titulo);
    if (error != null) return error;
    await _actualizar(
      id,
      (t) => t.copyWith(
        pasos: [
          ...t.pasos,
          Paso(titulo: titulo.trim()),
        ],
      ),
    );
    return null;
  }

  /// Cambia el texto de un paso conservando si estaba hecho.
  Future<String?> editarPaso(String id, int indice, String titulo) async {
    final error = Validaciones.paso(titulo);
    if (error != null) return error;
    await _actualizar(id, (t) {
      if (indice < 0 || indice >= t.pasos.length) return t;
      final pasos = [...t.pasos];
      pasos[indice] = Paso(titulo: titulo.trim(), hecho: pasos[indice].hecho);
      return t.copyWith(pasos: pasos);
    });
    return null;
  }

  Future<void> eliminarPaso(String id, int indice) {
    return _actualizar(id, (t) {
      if (indice < 0 || indice >= t.pasos.length) return t;
      return t.copyWith(pasos: [...t.pasos]..removeAt(indice));
    });
  }

  // ---- Áreas ----

  Future<String?> crearArea({required String nombre, required int color}) {
    final nueva = AreaVida(
      id: Ids.nuevo('a'),
      nombre: nombre.trim(),
      colorTema: color,
    );
    return _guardarAreas([..._areas, nueva]);
  }

  Future<String?> editarArea(String id, {String? nombre, int? color}) {
    return _guardarAreas([
      for (final a in _areas)
        if (a.id == id)
          a.copyWith(nombre: nombre?.trim(), colorTema: color)
        else
          a,
    ]);
  }

  /// Oculta el área. Sus tareas hechas y su historial se conservan.
  Future<String?> archivarArea(String id) => _guardarAreas([
    for (final a in _areas)
      if (a.id == id) a.copyWith(archivada: true) else a,
  ]);

  Future<String?> restaurarArea(String id) => _guardarAreas([
    for (final a in _areas)
      if (a.id == id) a.copyWith(archivada: false) else a,
  ]);

  /// Elimina un área. Solo si no tiene ninguna tarea. Devuelve el error, o
  /// null.
  Future<String?> borrarArea(String id) async {
    final uid = _usuarioId;
    final eliminar = eliminarArea;
    if (uid == null || eliminar == null || !_puedeEditar) {
      return 'No puedes modificar las áreas';
    }
    try {
      await eliminar(uid, id);
    } on AuthException catch (e) {
      return e.mensaje;
    } on ReglaException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'No se pudo eliminar el área';
    }
    _areas = [
      for (final a in _areas)
        if (a.id != id) a,
    ];
    notifyListeners();
    return null;
  }

  Future<String?> _guardarAreas(List<AreaVida> nuevas) async {
    final uid = _usuarioId;
    final guardar = guardarArea;
    if (uid == null || guardar == null || !_puedeEditar) {
      return 'No puedes modificar las áreas';
    }
    try {
      await guardar(uid, nuevas);
    } on AuthException catch (e) {
      return e.mensaje;
    } on ReglaException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'No se pudo guardar el área';
    }
    _areas = nuevas;
    _tareas = _conAreasActuales(_tareas);
    notifyListeners();
    return null;
  }

  Future<void> _actualizar(String id, Tarea Function(Tarea) cambio) async {
    final uid = _usuarioId;
    final i = _tareas.indexWhere((t) => t.id == id);
    if (uid == null || i < 0 || !_puedeEditar) return;
    final nueva = cambio(_tareas[i]);
    _tareas = [..._tareas]..[i] = nueva;
    notifyListeners();
    await _persistir(uid, nueva);
  }

  Future<void> _persistir(String uid, Tarea tarea) async {
    try {
      await guardarTarea(uid, tarea);
    } catch (_) {
      _error = 'No se pudo guardar el cambio';
      notifyListeners();
    }
  }
}
