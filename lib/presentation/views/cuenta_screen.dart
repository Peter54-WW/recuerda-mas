import 'package:flutter/material.dart';

import '../theme/colores.dart';
import '../viewmodels/sesion_view_model.dart';
import '../widgets/boton_volver.dart';
import '../widgets/dialogo_datos_usuario.dart';
import '../widgets/etiqueta_rol.dart';

/// Cuenta y privacidad: datos de la cuenta, qué puede hacer el rol y dónde
/// se guarda la información.
class CuentaScreen extends StatelessWidget {
  final SesionViewModel sesion;

  const CuentaScreen({super.key, required this.sesion});

  Widget _fila(String etiqueta, Widget valor) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            etiqueta,
            style: const TextStyle(color: Colores.textoSuave, fontSize: 13),
          ),
        ),
        Expanded(child: valor),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colores.blanco,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: sesion,
          builder: (context, _) {
            final usuario = sesion.usuario;
            if (usuario == null) return const SizedBox.shrink();
            final rol = usuario.rol;
            const estilo = TextStyle(
              color: Colores.marino,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            );
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                const BotonVolver('Perfil'),
                const SizedBox(height: 4),
                const Text(
                  'Cuenta y privacidad',
                  style: TextStyle(
                    color: Colores.marino,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colores.superficie,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _fila('Nombre', Text(usuario.nombre, style: estilo)),
                      _fila('Correo', Text(usuario.correo, style: estilo)),
                      _fila(
                        'Rol',
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            EtiquetaRol(rol),
                            const SizedBox(height: 4),
                            Text(
                              rol.descripcion,
                              style: const TextStyle(
                                color: Colores.textoSuave,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (rol.usaDashboards)
                        _fila(
                          'Dashboard',
                          Text(usuario.perfil.nombre, style: estilo),
                        ),
                    ],
                  ),
                ),
                if (rol.puedeEditarPerfil) ...[
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    key: const Key('cuenta_editar_datos'),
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
                      minimumSize: const Size.fromHeight(46),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                const Text(
                  'PRIVACIDAD',
                  style: TextStyle(
                    color: Colores.textoSuave,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  key: const Key('cuenta_privacidad'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD5DEE8)),
                  ),
                  child: const Text(
                    'Tu cuenta y tus tareas se guardan solo en este '
                    'dispositivo. La contraseña no se guarda en texto plano: '
                    'solo se conserva un hash con sal.',
                    style: TextStyle(color: Colores.marino, fontSize: 13),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
