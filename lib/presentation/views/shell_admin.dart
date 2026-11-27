import 'package:flutter/material.dart';

import '../theme/colores.dart';
import '../viewmodels/admin_view_model.dart';
import '../viewmodels/tema_view_model.dart';
import '../viewmodels/sesion_view_model.dart';
import '../widgets/barra_navegacion.dart';
import 'admin_resumen_screen.dart';
import 'admin_tareas_screen.dart';
import 'admin_usuarios_screen.dart';
import 'perfil_screen.dart';

/// Contenedor de la app para el Administrador: Resumen, Usuarios, Tareas
/// globales y Perfil.
class ShellAdmin extends StatefulWidget {
  final SesionViewModel sesion;
  final AdminViewModel admin;
  final TemaViewModel tema;

  const ShellAdmin({
    super.key,
    required this.sesion,
    required this.admin,
    required this.tema,
  });

  @override
  State<ShellAdmin> createState() => _ShellAdminState();
}

class _ShellAdminState extends State<ShellAdmin> {
  int _pestana = 0;

  @override
  void initState() {
    super.initState();
    widget.admin.cargar(widget.sesion.usuario!.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colores.blanco,
      body: SafeArea(
        child: IndexedStack(
          index: _pestana,
          children: [
            ListenableBuilder(
              listenable: widget.sesion,
              builder: (context, _) => AdminResumenScreen(
                nombreAdmin: widget.sesion.usuario?.nombre ?? '',
                admin: widget.admin,
              ),
            ),
            AdminUsuariosScreen(sesion: widget.sesion, admin: widget.admin),
            AdminTareasScreen(admin: widget.admin),
            PerfilScreen(sesion: widget.sesion, tema: widget.tema),
          ],
        ),
      ),
      bottomNavigationBar: BarraNavegacion(
        items: BarraNavegacion.itemsAdmin,
        activo: _pestana,
        onTap: (i) => setState(() => _pestana = i),
      ),
    );
  }
}
