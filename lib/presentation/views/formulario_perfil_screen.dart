import 'package:flutter/material.dart';

import '../../domain/entities/tema_app.dart';
import '../../domain/validaciones.dart';
import '../theme/colores.dart';
import '../viewmodels/sesion_view_model.dart';
import '../viewmodels/tema_view_model.dart';
import '../widgets/boton_volver.dart';
import '../widgets/campo_texto.dart';
import '../widgets/chip_opcion.dart';
import '../widgets/dialogos.dart';

/// Formulario de perfil: editar nombre y correo, cambiar la apariencia y,
/// si el rol lo permite, eliminar la cuenta (con confirmación y contraseña).
class FormularioPerfilScreen extends StatefulWidget {
  final SesionViewModel sesion;
  final TemaViewModel tema;

  const FormularioPerfilScreen({
    super.key,
    required this.sesion,
    required this.tema,
  });

  @override
  State<FormularioPerfilScreen> createState() => _FormularioPerfilScreenState();
}

class _FormularioPerfilScreenState extends State<FormularioPerfilScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nombre = TextEditingController(
    text: widget.sesion.usuario!.nombre,
  );
  late final TextEditingController _correo = TextEditingController(
    text: widget.sesion.usuario!.correo,
  );
  bool _guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_guardando || !_form.currentState!.validate()) return;
    setState(() => _guardando = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final error = await widget.sesion.actualizarMisDatos(
      nombre: _nombre.text,
      correo: _correo.text,
    );
    if (error != null) {
      if (mounted) setState(() => _guardando = false);
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    navigator.pop();
    messenger.showSnackBar(const SnackBar(content: Text('Perfil actualizado')));
  }

  Future<void> _eliminarCuenta() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmarAccion(
      context,
      titulo: '¿Eliminar tu cuenta?',
      mensaje:
          'Se borrarán tu cuenta, tus tareas, áreas y recordatorios. '
          'Esta acción no se puede deshacer.',
      confirmar: 'Continuar',
    );
    if (!ok || !mounted) return;
    final contrasena = await pedirTexto(
      context,
      titulo: 'Confirma tu contraseña',
      etiqueta: 'Contraseña',
      oculto: true,
      botonGuardar: 'Eliminar cuenta',
      validator: Validaciones.contrasenaLogin,
    );
    if (contrasena == null) return;
    final error = await widget.sesion.eliminarMiCuenta(contrasena);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    // La sesión se cerró: se vuelve a la bienvenida.
    navigator.popUntil((r) => r.isFirst);
    messenger.showSnackBar(const SnackBar(content: Text('Cuenta eliminada')));
  }

  @override
  Widget build(BuildContext context) {
    final puedeEliminar = widget.sesion.usuario!.rol.puedeEliminarCuenta;
    return Scaffold(
      backgroundColor: Colores.blanco,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BotonVolver('Perfil'),
                const SizedBox(height: 4),
                const Text(
                  'Editar perfil',
                  style: TextStyle(
                    color: Colores.marino,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 20),
                CampoTexto(
                  key: const Key('perfil_nombre'),
                  controller: _nombre,
                  etiqueta: 'Nombre',
                  accion: TextInputAction.next,
                  validator: Validaciones.nombre,
                ),
                const SizedBox(height: 14),
                CampoTexto(
                  key: const Key('perfil_correo'),
                  controller: _correo,
                  etiqueta: 'Correo',
                  tipo: TextInputType.emailAddress,
                  accion: TextInputAction.done,
                  validator: Validaciones.correo,
                  onSubmitted: (_) => _guardar(),
                ),
                const SizedBox(height: 22),
                const Text(
                  'APARIENCIA',
                  style: TextStyle(
                    color: Colores.textoSuave,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                ListenableBuilder(
                  listenable: widget.tema,
                  builder: (context, _) => Wrap(
                    spacing: 8,
                    children: [
                      for (final t in TemaApp.values)
                        ChipOpcion(
                          key: Key('tema_${t.name}'),
                          texto: t.nombre,
                          seleccionado: widget.tema.tema == t,
                          onTap: () => widget.tema.cambiar(t),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    key: const Key('perfil_guardar'),
                    onPressed: _guardar,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colores.coral,
                      foregroundColor: Colores.blanco,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Guardar cambios'),
                  ),
                ),
                if (puedeEliminar) ...[
                  const SizedBox(height: 28),
                  const Divider(color: Color(0xFFE3E9F0)),
                  TextButton.icon(
                    key: const Key('perfil_eliminar_cuenta'),
                    onPressed: _eliminarCuenta,
                    icon: const Icon(Icons.delete_outline, size: 20),
                    label: const Text('Eliminar mi cuenta'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFC4442B),
                      minimumSize: const Size.fromHeight(44),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
