import 'package:flutter/material.dart';

import '../../domain/entities/perfil_uso.dart';
import '../viewmodels/sesion_view_model.dart';
import '../viewmodels/tareas_view_model.dart';
import 'dashboard_estudiante.dart';
import 'dashboard_personal.dart';
import 'dashboard_profesional.dart';

/// Pantalla 02 · Inicio. Muestra el dashboard que corresponde al perfil.
class InicioScreen extends StatelessWidget {
  final SesionViewModel sesion;
  final TareasViewModel tareas;

  const InicioScreen({super.key, required this.sesion, required this.tareas});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([sesion, tareas]),
      builder: (context, _) {
        final usuario = sesion.usuario;
        if (usuario == null || tareas.cargando) {
          return const Center(child: CircularProgressIndicator());
        }
        return switch (usuario.perfil) {
          PerfilUso.profesional => DashboardProfesional(
            usuario: usuario,
            tareas: tareas,
          ),
          PerfilUso.estudiante => DashboardEstudiante(
            usuario: usuario,
            tareas: tareas,
          ),
          PerfilUso.personal => DashboardPersonal(
            usuario: usuario,
            tareas: tareas,
          ),
        };
      },
    );
  }
}
