import 'package:flutter/material.dart';

import '../../domain/entities/perfil_uso.dart';
import '../../domain/entities/tema_app.dart';
import '../theme/colores.dart';
import '../utils/navegacion.dart';
import '../viewmodels/recordatorios_view_model.dart';
import '../viewmodels/sesion_view_model.dart';
import '../viewmodels/tema_view_model.dart';
import 'formulario_perfil_screen.dart';
import '../viewmodels/tareas_view_model.dart';
import '../widgets/dialogo_datos_usuario.dart';
import '../widgets/etiqueta_rol.dart';
import '../widgets/metrica.dart';
import '../widgets/opcion_seleccion.dart';

/// Perfil: datos de la cuenta, rol, dashboard y cierre de sesión.
/// Lo que se puede editar depende del rol:
///  - Administrador y Cliente: modifican su nombre y correo.
///  - Cliente y Operador: eligen su dashboard (Profesional/Estudiante/Personal).
///  - Operador: solo consulta.
class PerfilScreen extends StatelessWidget {
  final SesionViewModel sesion;

  /// Solo para quien usa dashboards: habilitan estadísticas, Mis áreas,
  /// Mi progreso y Recordatorios. El administrador no los recibe.
  final TareasViewModel? tareas;
  final RecordatoriosViewModel? recordatorios;
  final TemaViewModel tema;

  const PerfilScreen({
    super.key,
    required this.sesion,
    required this.tema,
    this.tareas,
    this.recordatorios,
  });

  Future<void> _elegirTema(BuildContext context) async {
    final elegido = await showDialog<TemaApp>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: Colores.blanco,
        title: const Text(
          'Apariencia',
          style: TextStyle(
            color: Colores.marino,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        children: [
          for (final t in TemaApp.values)
            SimpleDialogOption(
              key: Key('opcion_tema_${t.name}'),
              onPressed: () => Navigator.of(ctx).pop(t),
              child: Row(
                children: [
                  Icon(
                    tema.tema == t
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: Colores.coral,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    t.nombre,
                    style: const TextStyle(color: Colores.marino, fontSize: 15),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    if (elegido != null) await tema.cambiar(elegido);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([sesion, tareas, tema]),
      builder: (context, _) {
        final usuario = sesion.usuario;
        if (usuario == null) return const SizedBox.shrink();
        final rol = usuario.rol;
        final tareasVm = rol.usaDashboards ? tareas : null;
        final recordatoriosVm = rol.usaDashboards ? recordatorios : null;
        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          children: [
            Center(
              child: CircleAvatar(
                radius: 28,
                backgroundColor: Colores.verdeAzulado,
                child: Text(
                  usuario.nombre.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: Colores.blanco,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                usuario.nombre,
                style: const TextStyle(
                  color: Colores.marino,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Center(
              child: Text(
                usuario.correo,
                style: const TextStyle(color: Colores.textoSuave, fontSize: 13),
              ),
            ),
            const SizedBox(height: 8),
            Center(child: EtiquetaRol(rol)),
            const SizedBox(height: 6),
            Center(
              child: Text(
                rol.descripcion,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colores.textoSuave, fontSize: 12),
              ),
            ),
            if (tareasVm != null) ...[
              const SizedBox(height: 18),
              _Estadisticas(
                tareas: tareasVm,
                alTocar: () => abrirProgreso(context, tareasVm, usuario.nombre),
              ),
            ],
            const SizedBox(height: 12),
            if (tareasVm != null) ...[
              _FilaMenu(
                key: const Key('menu_areas'),
                icono: Icons.crop_square,
                titulo: 'Mis áreas',
                onTap: () => abrirMisAreas(context, tareasVm),
              ),
              _FilaMenu(
                key: const Key('menu_historial'),
                icono: Icons.history,
                titulo: 'Historial de enfoque',
                onTap: () => abrirHistorialEnfoque(context, tareasVm),
              ),
              _FilaMenu(
                key: const Key('menu_progreso'),
                icono: Icons.show_chart,
                titulo: 'Mi progreso',
                onTap: () => abrirProgreso(context, tareasVm, usuario.nombre),
              ),
            ],
            if (recordatoriosVm != null)
              _FilaMenu(
                key: const Key('menu_recordatorios'),
                icono: Icons.notifications_none,
                titulo: 'Recordatorios',
                onTap: () => abrirRecordatorios(context, recordatoriosVm),
              ),
            _FilaMenu(
              key: const Key('menu_apariencia'),
              icono: Icons.wb_sunny_outlined,
              titulo: 'Apariencia',
              subtitulo: tema.tema.nombre,
              onTap: () => _elegirTema(context),
            ),
            _FilaMenu(
              key: const Key('menu_cuenta'),
              icono: Icons.shield_outlined,
              titulo: 'Cuenta y privacidad',
              onTap: () => abrirCuenta(context, sesion),
            ),
            if (rol.puedeEditarPerfil)
              _FilaMenu(
                key: const Key('menu_perfil'),
                icono: Icons.person_outline,
                titulo: 'Editar perfil',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        FormularioPerfilScreen(sesion: sesion, tema: tema),
                  ),
                ),
              ),
            if (rol.puedeEditarPerfil) ...[
              const SizedBox(height: 14),
              Center(
                child: OutlinedButton.icon(
                  key: const Key('boton_editar_datos'),
                  onPressed: () => mostrarDialogoDatosUsuario(
                    context,
                    titulo: 'Mis datos',
                    nombreInicial: usuario.nombre,
                    correoInicial: usuario.correo,
                    alGuardar: (nombre, correo) => sesion.actualizarMisDatos(
                      nombre: nombre,
                      correo: correo,
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Editar mis datos'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colores.marino,
                    side: const BorderSide(color: Color(0xFFD5DEE8)),
                  ),
                ),
              ),
            ],
            if (rol.usaDashboards) ...[
              const SizedBox(height: 26),
              const Text(
                'DASHBOARD',
                style: TextStyle(
                  color: Colores.textoSuave,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              for (final perfil in PerfilUso.values) ...[
                OpcionSeleccion(
                  key: Key('perfil_uso_${perfil.name}'),
                  titulo: perfil.nombre,
                  descripcion: perfil.descripcion,
                  seleccionado: usuario.perfil == perfil,
                  onTap: () => sesion.cambiarPerfil(perfil),
                ),
                const SizedBox(height: 10),
              ],
            ],
            const SizedBox(height: 14),
            Center(
              child: TextButton(
                key: const Key('boton_cerrar_sesion'),
                onPressed: sesion.cerrarSesion,
                style: TextButton.styleFrom(foregroundColor: Colores.coral),
                child: const Text(
                  'Cerrar sesión',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Estadisticas extends StatelessWidget {
  final TareasViewModel tareas;
  final VoidCallback alTocar;

  const _Estadisticas({required this.tareas, required this.alTocar});

  @override
  Widget build(BuildContext context) {
    final p = tareas.progreso;
    return GestureDetector(
      key: const Key('perfil_estadisticas'),
      onTap: alTocar,
      child: Row(
        children: [
          Expanded(
            child: Metrica(
              valor: '${p.totalHechas}',
              etiqueta: 'tareas hechas',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Metrica(
              valor: '${p.racha}',
              etiqueta: p.racha == 1 ? 'día seguido' : 'días seguidos',
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaMenu extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String? subtitulo;
  final VoidCallback onTap;

  const _FilaMenu({
    super.key,
    required this.icono,
    required this.titulo,
    this.subtitulo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE3E9F0))),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colores.superficie,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icono, size: 17, color: Colores.marino),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      color: Colores.marino,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitulo != null)
                    Text(
                      subtitulo!,
                      style: const TextStyle(
                        color: Colores.textoSuave,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colores.textoSuave),
          ],
        ),
      ),
    );
  }
}
