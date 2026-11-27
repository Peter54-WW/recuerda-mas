import 'package:flutter/material.dart';

import '../../domain/entities/area_vida.dart';
import '../../domain/entities/preferencias_recordatorios.dart';
import '../../domain/entities/tarea.dart';
import '../theme/colores.dart';
import '../viewmodels/recordatorios_view_model.dart';
import '../viewmodels/sesion_view_model.dart';
import '../viewmodels/tareas_view_model.dart';
import '../views/area_screen.dart';
import '../views/categorias_screen.dart';
import '../views/cuenta_screen.dart';
import '../views/detalle_tarea_screen.dart';
import '../views/enfoque_screen.dart';
import '../views/formulario_area_screen.dart';
import '../views/historial_enfoque_screen.dart';
import '../widgets/selector_duracion_enfoque.dart';
import '../views/formulario_recordatorio_screen.dart';
import '../views/formulario_tarea_screen.dart';
import '../views/progreso_screen.dart';
import '../views/recordatorios_screen.dart';
import '../views/semana_screen.dart';
import '../widgets/boton_volver.dart';

Future<void> abrirDetalleTarea(
  BuildContext context,
  TareasViewModel tareas,
  String tareaId,
) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DetalleTareaScreen(tareas: tareas, tareaId: tareaId),
    ),
  );
}

Future<void> abrirCrearTarea(
  BuildContext context,
  TareasViewModel tareas, {
  AreaVida? area,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => FormularioTareaScreen(tareas: tareas, areaInicial: area),
    ),
  );
}

/// Abre el formulario de edición de una tarea. Devuelve 'archivada' o
/// 'eliminada' si la tarea salió de las listas desde ahí (para que el
/// detalle que quedó debajo se cierre), o null.
Future<String?> abrirEditarTarea(
  BuildContext context,
  TareasViewModel tareas,
  Tarea tarea,
) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute<String>(
      fullscreenDialog: true,
      builder: (_) => FormularioTareaScreen(tareas: tareas, tarea: tarea),
    ),
  );
}

/// Formulario de área (crear si [area] es nula, si no editar). Devuelve
/// 'archivada' o 'eliminada' si el área salió de Mis áreas.
Future<String?> abrirFormularioArea(
  BuildContext context,
  TareasViewModel tareas, {
  AreaVida? area,
}) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute<String>(
      fullscreenDialog: true,
      builder: (_) => FormularioAreaScreen(tareas: tareas, area: area),
    ),
  );
}

Future<void> abrirArea(
  BuildContext context,
  TareasViewModel tareas,
  AreaVida area,
) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => AreaScreen(tareas: tareas, area: area),
    ),
  );
}

/// Mis áreas como pantalla secundaria (desde Perfil).
Future<void> abrirMisAreas(BuildContext context, TareasViewModel tareas) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        backgroundColor: Colores.blanco,
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 16),
                child: BotonVolver('Perfil'),
              ),
              Expanded(child: CategoriasScreen(tareas: tareas)),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> abrirSemana(BuildContext context, TareasViewModel tareas) {
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => SemanaScreen(tareas: tareas)));
}

/// Pregunta cuánto durará la sesión (15, 25, 45, 60 o a medida) y abre el
/// Modo enfoque con esa duración.
Future<void> abrirEnfoque(
  BuildContext context,
  TareasViewModel tareas,
  String tareaId,
) async {
  final navigator = Navigator.of(context);
  final minutos = await showModalBottomSheet<int>(
    context: context,
    backgroundColor: Colores.blanco,
    isScrollControlled: true,
    builder: (_) => const SelectorDuracionEnfoque(),
  );
  if (minutos == null) return;
  await navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => EnfoqueScreen(
        tareas: tareas,
        tareaId: tareaId,
        duracionSegundos: minutos * 60,
      ),
    ),
  );
}

Future<void> abrirHistorialEnfoque(
  BuildContext context,
  TareasViewModel tareas,
) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => HistorialEnfoqueScreen(tareas: tareas),
    ),
  );
}

Future<void> abrirProgreso(
  BuildContext context,
  TareasViewModel tareas,
  String nombre,
) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ProgresoScreen(tareas: tareas, nombre: nombre),
    ),
  );
}

Future<void> abrirRecordatorios(
  BuildContext context,
  RecordatoriosViewModel recordatorios,
) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => RecordatoriosScreen(recordatorios: recordatorios),
    ),
  );
}

Future<void> abrirFormularioRecordatorio(
  BuildContext context,
  RecordatoriosViewModel recordatorios, {
  Recordatorio? recordatorio,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => FormularioRecordatorioScreen(
        recordatorios: recordatorios,
        recordatorio: recordatorio,
      ),
    ),
  );
}

Future<void> abrirCuenta(BuildContext context, SesionViewModel sesion) {
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => CuentaScreen(sesion: sesion)));
}
