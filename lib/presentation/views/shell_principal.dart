import 'package:flutter/material.dart';

import '../theme/colores.dart';
import '../utils/navegacion.dart';
import '../viewmodels/recordatorios_view_model.dart';
import '../viewmodels/sesion_view_model.dart';
import '../viewmodels/tareas_view_model.dart';
import '../viewmodels/tema_view_model.dart';
import '../widgets/banner_solo_lectura.dart';
import '../widgets/barra_navegacion.dart';
import 'categorias_screen.dart';
import 'inicio_screen.dart';
import 'perfil_screen.dart';
import 'tareas_screen.dart';

/// Contenedor de la app para Cliente y Operador/Invitado: 4 pestañas que
/// conservan su estado. Con rol Operador la app es de solo lectura.
class ShellPrincipal extends StatefulWidget {
  final SesionViewModel sesion;
  final TareasViewModel tareas;
  final RecordatoriosViewModel recordatorios;
  final TemaViewModel tema;

  const ShellPrincipal({
    super.key,
    required this.sesion,
    required this.tareas,
    required this.recordatorios,
    required this.tema,
  });

  @override
  State<ShellPrincipal> createState() => _ShellPrincipalState();
}

class _ShellPrincipalState extends State<ShellPrincipal> {
  int _pestana = 0;

  @override
  void initState() {
    super.initState();
    final usuario = widget.sesion.usuario!;
    widget.tareas.cargar(
      usuario.id,
      puedeEditar: usuario.rol.puedeEditarTareas,
    );
    widget.recordatorios.cargar(
      usuario.id,
      puedeEditar: usuario.rol.puedeEditarTareas,
    );
  }

  @override
  Widget build(BuildContext context) {
    final soloLectura = !widget.sesion.usuario!.rol.puedeEditarTareas;
    return Scaffold(
      backgroundColor: Colores.blanco,
      body: SafeArea(
        child: Column(
          children: [
            if (soloLectura) const BannerSoloLectura(),
            Expanded(
              child: IndexedStack(
                index: _pestana,
                children: [
                  InicioScreen(sesion: widget.sesion, tareas: widget.tareas),
                  TareasScreen(tareas: widget.tareas),
                  CategoriasScreen(tareas: widget.tareas),
                  PerfilScreen(
                    sesion: widget.sesion,
                    tareas: widget.tareas,
                    recordatorios: widget.recordatorios,
                    tema: widget.tema,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: (_pestana == 3 || soloLectura)
          ? null
          : FloatingActionButton(
              key: const Key('boton_nueva_tarea'),
              tooltip: 'Nueva tarea',
              backgroundColor: Colores.coral,
              foregroundColor: Colores.blanco,
              onPressed: () => abrirCrearTarea(context, widget.tareas),
              child: const Icon(Icons.add),
            ),
      bottomNavigationBar: BarraNavegacion(
        activo: _pestana,
        onTap: (i) => setState(() => _pestana = i),
      ),
    );
  }
}
