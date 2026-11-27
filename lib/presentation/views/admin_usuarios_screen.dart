import 'package:flutter/material.dart';

import '../../domain/entities/rol_usuario.dart';
import '../../domain/entities/usuario.dart';
import '../theme/colores.dart';
import '../viewmodels/admin_view_model.dart';
import '../viewmodels/sesion_view_model.dart';
import '../widgets/dialogo_datos_usuario.dart';
import '../widgets/etiqueta_rol.dart';
import '../widgets/opcion_seleccion.dart';

/// Pestaña Usuarios del administrador: ver todas las cuentas, cambiar el
/// rol, modificar sus datos o eliminarlas.
class AdminUsuariosScreen extends StatelessWidget {
  final SesionViewModel sesion;
  final AdminViewModel admin;

  const AdminUsuariosScreen({
    super.key,
    required this.sesion,
    required this.admin,
  });

  void _aviso(BuildContext context, String mensaje) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> _cambiarRol(
    BuildContext context,
    Usuario u,
    RolUsuario rol,
  ) async {
    final ok = await admin.cambiarRol(u.id, rol);
    if (!context.mounted) return;
    _aviso(
      context,
      ok ? 'Rol actualizado' : admin.error ?? 'No se pudo cambiar el rol',
    );
  }

  Future<void> _editar(BuildContext context, Usuario u, bool esYo) {
    return mostrarDialogoDatosUsuario(
      context,
      titulo: esYo ? 'Mis datos' : 'Datos de ${u.nombre}',
      nombreInicial: u.nombre,
      correoInicial: u.correo,
      alGuardar: (nombre, correo) async {
        if (esYo) {
          // Se pasa por la sesión para que el nombre en pantalla se actualice.
          final error = await sesion.actualizarMisDatos(
            nombre: nombre,
            correo: correo,
          );
          if (error == null) await admin.cargar(u.id);
          return error;
        }
        final ok = await admin.editarDatos(u.id, nombre, correo);
        return ok ? null : admin.error;
      },
    );
  }

  Future<void> _eliminar(BuildContext context, Usuario u) async {
    final tareas = admin.panorama.tareasDe(u.id);
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        backgroundColor: Colores.blanco,
        title: Text('¿Eliminar a ${u.nombre}?'),
        content: Text(
          'Se borrarán su cuenta y sus $tareas '
          '${tareas == 1 ? 'tarea' : 'tareas'}. No se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogo).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('confirmar_eliminar'),
            onPressed: () => Navigator.of(dialogo).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colores.coral),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;
    final ok = await admin.eliminar(u.id);
    if (!context.mounted) return;
    _aviso(
      context,
      ok ? 'Cuenta eliminada' : admin.error ?? 'No se pudo eliminar',
    );
  }

  void _abrirAcciones(BuildContext context, Usuario u, bool esYo) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colores.blanco,
      builder: (hoja) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                u.nombre,
                style: const TextStyle(
                  color: Colores.marino,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                u.correo,
                style: const TextStyle(color: Colores.textoSuave, fontSize: 13),
              ),
              const SizedBox(height: 18),
              const Text(
                'ROL',
                style: TextStyle(
                  color: Colores.textoSuave,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              for (final rol in RolUsuario.values) ...[
                OpcionSeleccion(
                  key: Key('rol_opcion_${rol.name}'),
                  titulo: rol.nombre,
                  descripcion: rol.descripcion,
                  seleccionado: u.rol == rol,
                  onTap: (esYo || u.rol == rol)
                      ? null
                      : () {
                          Navigator.of(hoja).pop();
                          _cambiarRol(context, u, rol);
                        },
                ),
                const SizedBox(height: 10),
              ],
              if (esYo)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                    'No puedes cambiar tu propio rol ni eliminar tu cuenta.',
                    style: TextStyle(color: Colores.textoSuave, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('accion_editar'),
                  onPressed: () {
                    Navigator.of(hoja).pop();
                    _editar(context, u, esYo);
                  },
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Editar datos'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colores.marino,
                    side: const BorderSide(color: Color(0xFFD5DEE8)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  key: const Key('accion_eliminar'),
                  onPressed: esYo
                      ? null
                      : () {
                          Navigator.of(hoja).pop();
                          _eliminar(context, u);
                        },
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Eliminar cuenta'),
                  style: TextButton.styleFrom(foregroundColor: Colores.coral),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([admin, sesion]),
      builder: (context, _) {
        final miId = sesion.usuario?.id;
        final usuarios = admin.panorama.usuarios;
        return ListView(
          key: const Key('admin_usuarios'),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          children: [
            const Text(
              'Usuarios',
              style: TextStyle(
                color: Colores.marino,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${usuarios.length} ${usuarios.length == 1 ? 'cuenta' : 'cuentas'}'
              ' · toca una para gestionarla',
              style: const TextStyle(color: Colores.textoSuave, fontSize: 14),
            ),
            const SizedBox(height: 16),
            for (final u in usuarios) ...[
              _FilaUsuario(
                usuario: u,
                esYo: u.id == miId,
                tareas: admin.panorama.tareasDe(u.id),
                onTap: () => _abrirAcciones(context, u, u.id == miId),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }
}

class _FilaUsuario extends StatelessWidget {
  final Usuario usuario;
  final bool esYo;
  final int tareas;
  final VoidCallback onTap;

  const _FilaUsuario({
    required this.usuario,
    required this.esYo,
    required this.tareas,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colores.superficie,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: Key('usuario_${usuario.correo}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: EtiquetaRol.colorDe(usuario.rol),
                child: Text(
                  usuario.nombre.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: Colores.blanco,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      esYo ? '${usuario.nombre} (tú)' : usuario.nombre,
                      style: const TextStyle(
                        color: Colores.marino,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      usuario.correo,
                      style: const TextStyle(
                        color: Colores.textoSuave,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Wrap: si la etiqueta del rol y el conteo no caben en
                    // una línea (pantalla angosta), el conteo baja.
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        EtiquetaRol(usuario.rol),
                        Text(
                          '$tareas ${tareas == 1 ? 'tarea' : 'tareas'}',
                          style: const TextStyle(
                            color: Colores.textoSuave,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colores.textoSuave),
            ],
          ),
        ),
      ),
    );
  }
}
