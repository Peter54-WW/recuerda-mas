import 'package:flutter/material.dart';

import '../../domain/validaciones.dart';
import '../theme/colores.dart';
import '../viewmodels/sesion_view_model.dart';
import '../widgets/boton_coral.dart';
import '../widgets/boton_volver.dart';
import '../widgets/campo_texto.dart';

/// Recuperar acceso en dos pasos: 1) correo -> código; 2) código + contraseña
/// nueva.
///
/// Con Supabase el código llega por correo. En la versión sin servidor (la
/// que usan las pruebas) se muestra en pantalla.
class RecuperarAccesoScreen extends StatefulWidget {
  final SesionViewModel sesion;
  final String correoInicial;

  const RecuperarAccesoScreen({
    super.key,
    required this.sesion,
    this.correoInicial = '',
  });

  @override
  State<RecuperarAccesoScreen> createState() => _RecuperarAccesoScreenState();
}

class _RecuperarAccesoScreenState extends State<RecuperarAccesoScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _correo = TextEditingController(
    text: widget.correoInicial,
  );
  final _codigo = TextEditingController();
  final _contrasena = TextEditingController();
  final _confirmacion = TextEditingController();
  bool _paso2 = false;
  bool _ocupado = false;
  String? _error;

  @override
  void dispose() {
    widget.sesion.descartarRecuperacion();
    _correo.dispose();
    _codigo.dispose();
    _contrasena.dispose();
    _confirmacion.dispose();
    super.dispose();
  }

  Future<void> _pedirCodigo() async {
    if (_ocupado || Validaciones.correo(_correo.text) != null) {
      _form.currentState!.validate();
      return;
    }
    setState(() {
      _ocupado = true;
      _error = null;
    });
    final error = await widget.sesion.solicitarCodigoRecuperacion(_correo.text);
    if (!mounted) return;
    setState(() {
      _ocupado = false;
      _error = error;
      _paso2 = error == null;
    });
  }

  Future<void> _restablecer() async {
    if (_ocupado || !_form.currentState!.validate()) return;
    setState(() {
      _ocupado = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final error = await widget.sesion.restablecerContrasena(
      correo: _correo.text,
      codigo: _codigo.text,
      contrasena: _contrasena.text,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _ocupado = false;
        _error = error;
      });
      return;
    }
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Contraseña cambiada. Ya puedes iniciar sesión'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                const BotonVolver('Iniciar sesión'),
                const SizedBox(height: 4),
                const Text(
                  'Recuperar acceso',
                  style: TextStyle(
                    color: Colores.marino,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _paso2 ? 'Escribe el código y elige una contraseña nueva' : 'Escribe tu correo y te damos un código de verificación',
                  style: const TextStyle(
                    color: Colores.textoSuave,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                CampoTexto(
                  key: const Key('recuperar_correo'),
                  controller: _correo,
                  etiqueta: 'Correo',
                  tipo: TextInputType.emailAddress,
                  accion: TextInputAction.done,
                  validator: Validaciones.correo,
                  onSubmitted: (_) => _paso2 ? null : _pedirCodigo(),
                ),
                if (_paso2) ...[
                  const SizedBox(height: 14),
                  ListenableBuilder(
                    listenable: widget.sesion,
                    builder: (context, _) {
                      final codigo = widget.sesion.codigoRecuperacion;
                      if (codigo == null) {
                        // Con servidor: el código llegó por correo.
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6F2F2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Si el correo tiene una cuenta, te enviamos un '
                            'código. Revisa también la carpeta de spam.',
                            key: Key('recuperar_codigo_enviado'),
                            style: TextStyle(
                              color: Color(0xFF1B7F7F),
                              fontSize: 13,
                            ),
                          ),
                        );
                      }
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4DC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Esta versión no envía correos, así que tu código '
                          'es $codigo. Vale 10 minutos.',
                          key: const Key('recuperar_codigo_visible'),
                          style: const TextStyle(
                            color: Color(0xFF9A6B00),
                            fontSize: 13,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  CampoTexto(
                    key: const Key('recuperar_codigo'),
                    controller: _codigo,
                    etiqueta: 'Código de verificación',
                    tipo: TextInputType.number,
                    accion: TextInputAction.next,
                    // Supabase usa códigos de 6 a 10 dígitos según el proyecto.
                    validator: (v) =>
                        RegExp(r'^\d{6,10}$').hasMatch((v ?? '').trim())
                        ? null
                        : 'Escribe el código completo',
                  ),
                  const SizedBox(height: 14),
                  CampoTexto(
                    key: const Key('recuperar_contrasena'),
                    controller: _contrasena,
                    etiqueta: 'Contraseña nueva',
                    oculto: true,
                    accion: TextInputAction.next,
                    validator: Validaciones.contrasena,
                  ),
                  const SizedBox(height: 14),
                  CampoTexto(
                    key: const Key('recuperar_confirmacion'),
                    controller: _confirmacion,
                    etiqueta: 'Repite la contraseña',
                    oculto: true,
                    accion: TextInputAction.done,
                    onSubmitted: (_) => _restablecer(),
                    validator: (v) =>
                        Validaciones.confirmacion(v, _contrasena.text),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    _error!,
                    key: const Key('recuperar_error'),
                    style: const TextStyle(
                      color: Color(0xFFC4442B),
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                BotonCoral(
                  key: Key(_paso2 ? 'recuperar_cambiar' : 'recuperar_pedir'),
                  texto: _paso2 ? 'Cambiar contraseña' : 'Enviarme un código',
                  cargando: _ocupado,
                  onPressed: _paso2 ? _restablecer : _pedirCodigo,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
