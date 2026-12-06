import 'package:flutter/material.dart';

import '../theme/colores.dart';
import '../viewmodels/sesion_view_model.dart';
import '../widgets/boton_coral.dart';
import '../widgets/boton_volver.dart';
import '../widgets/campo_texto.dart';

/// Después de crear la cuenta: se escribe el código que llegó por correo y
/// se entra directo a la app. Reemplaza al enlace del correo, que en algunas
/// redes no abre y que, aunque abra, no regresa a la app.
class ConfirmarCorreoScreen extends StatefulWidget {
  final SesionViewModel sesion;

  const ConfirmarCorreoScreen({super.key, required this.sesion});

  @override
  State<ConfirmarCorreoScreen> createState() => _ConfirmarCorreoScreenState();
}

class _ConfirmarCorreoScreenState extends State<ConfirmarCorreoScreen> {
  final _form = GlobalKey<FormState>();
  final _codigo = TextEditingController();
  bool _reenviando = false;

  @override
  void initState() {
    super.initState();
    widget.sesion.reiniciarError();
  }

  @override
  void dispose() {
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _confirmar() async {
    if (widget.sesion.ocupado || !_form.currentState!.validate()) return;
    // Se quitan los avisos abiertos antes de entrar: si no, quedarían
    // duplicados entre la pantalla que se va y la app que aparece.
    ScaffoldMessenger.of(context).clearSnackBars();
    final ok = await widget.sesion.confirmarCorreo(_codigo.text);
    // Con la sesión iniciada la raíz ya muestra la app: se cierran las
    // pantallas de registro e inicio de sesión apiladas encima.
    if (!ok || !mounted) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _reenviar() async {
    if (_reenviando) return;
    setState(() => _reenviando = true);
    final messenger = ScaffoldMessenger.of(context);
    final error = await widget.sesion.reenviarCodigoConfirmacion();
    if (!mounted) return;
    setState(() => _reenviando = false);
    messenger.showSnackBar(
      SnackBar(content: Text(error ?? 'Te enviamos un código nuevo')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final correo = widget.sesion.correoPorConfirmar ?? 'tu correo';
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
                const BotonVolver('Volver'),
                const SizedBox(height: 4),
                const Text(
                  'Confirma tu correo',
                  style: TextStyle(
                    color: Colores.marino,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Te enviamos un código a $correo. Escríbelo aquí para '
                  'entrar. Revisa también la carpeta de spam.',
                  key: const Key('confirmar_instrucciones'),
                  style: const TextStyle(
                    color: Colores.textoSuave,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                CampoTexto(
                  key: const Key('confirmar_codigo'),
                  controller: _codigo,
                  etiqueta: 'Código del correo',
                  tipo: TextInputType.number,
                  accion: TextInputAction.done,
                  validator: (v) =>
                      RegExp(r'^\d{6,10}$').hasMatch((v ?? '').trim())
                      ? null
                      : 'Escribe el código completo',
                  onSubmitted: (_) => _confirmar(),
                ),
                const SizedBox(height: 14),
                ListenableBuilder(
                  listenable: widget.sesion,
                  builder: (context, _) => Column(
                    children: [
                      if (widget.sesion.error != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDE9E4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            widget.sesion.error!,
                            key: const Key('confirmar_error'),
                            style: const TextStyle(
                              color: Color(0xFFC4442B),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      BotonCoral(
                        key: const Key('confirmar_enviar'),
                        texto: 'Confirmar y entrar',
                        cargando: widget.sesion.ocupado,
                        onPressed: _confirmar,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    key: const Key('confirmar_reenviar'),
                    onPressed: _reenviando ? null : _reenviar,
                    child: Text(
                      _reenviando
                          ? 'Enviando…'
                          : '¿No te llegó? Reenviar código',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
