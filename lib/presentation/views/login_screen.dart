import 'package:flutter/material.dart';

import '../../domain/validaciones.dart';
import '../theme/colores.dart';
import '../viewmodels/sesion_view_model.dart';
import '../widgets/boton_google.dart';
import '../widgets/boton_coral.dart';
import '../widgets/campo_texto.dart';
import 'confirmar_correo_screen.dart';
import 'recuperar_acceso_screen.dart';
import 'registro_screen.dart';

class LoginScreen extends StatefulWidget {
  final SesionViewModel sesion;

  const LoginScreen({super.key, required this.sesion});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.sesion.reiniciarError();
  }

  @override
  void dispose() {
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_form.currentState!.validate()) return;
    final ok = await widget.sesion.iniciarSesion(
      correo: _correo.text,
      contrasena: _contrasena.text,
    );
    // Al iniciar sesión la raíz cambia a la app; solo hay que cerrar
    // las pantallas de autenticación apiladas encima.
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else if (widget.sesion.correoPorConfirmar != null) {
      // La cuenta existe pero falta confirmarla: se pide el código.
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ConfirmarCorreoScreen(sesion: widget.sesion),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colores.blanco,
      appBar: AppBar(
        backgroundColor: Colores.blanco,
        foregroundColor: Colores.marino,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Inicia sesión',
                  style: TextStyle(
                    color: Colores.marino,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Qué bueno verte de nuevo.',
                  style: TextStyle(color: Colores.textoSuave, fontSize: 14),
                ),
                const SizedBox(height: 24),
                CampoTexto(
                  key: const Key('login_correo'),
                  controller: _correo,
                  etiqueta: 'Correo',
                  tipo: TextInputType.emailAddress,
                  accion: TextInputAction.next,
                  validator: Validaciones.correo,
                ),
                const SizedBox(height: 14),
                CampoTexto(
                  key: const Key('login_contrasena'),
                  controller: _contrasena,
                  etiqueta: 'Contraseña',
                  oculto: true,
                  accion: TextInputAction.done,
                  onSubmitted: (_) => _enviar(),
                  validator: Validaciones.contrasenaLogin,
                ),
                const SizedBox(height: 18),
                ListenableBuilder(
                  listenable: widget.sesion,
                  builder: (context, _) => Column(
                    children: [
                      if (widget.sesion.error != null) ...[
                        _CajaError(widget.sesion.error!),
                        const SizedBox(height: 14),
                      ],
                      BotonCoral(
                        key: const Key('login_enviar'),
                        texto: 'Entrar',
                        cargando: widget.sesion.ocupado,
                        onPressed: _enviar,
                      ),
                    ],
                  ),
                ),
                if (widget.sesion.permiteGoogle) ...[
                  const SizedBox(height: 12),
                  BotonGoogle(sesion: widget.sesion),
                ],
                const SizedBox(height: 4),
                Center(
                  child: TextButton(
                    key: const Key('login_olvide'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RecuperarAccesoScreen(
                          sesion: widget.sesion,
                          correoInicial: _correo.text,
                        ),
                      ),
                    ),
                    child: const Text(
                      '¿Olvidaste tu contraseña?',
                      style: TextStyle(color: Colores.textoSuave),
                    ),
                  ),
                ),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => RegistroScreen(sesion: widget.sesion),
                      ),
                    ),
                    child: const Text(
                      '¿No tienes cuenta? Crear cuenta',
                      style: TextStyle(color: Colores.marino),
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

class _CajaError extends StatelessWidget {
  final String mensaje;

  const _CajaError(this.mensaje);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDE9E4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        mensaje,
        style: const TextStyle(color: Color(0xFFC4442B), fontSize: 13),
      ),
    );
  }
}
