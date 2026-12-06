import 'package:flutter/material.dart';

import '../../domain/entities/perfil_uso.dart';
import '../../domain/validaciones.dart';
import '../theme/colores.dart';
import '../viewmodels/sesion_view_model.dart';
import '../widgets/boton_google.dart';
import '../widgets/boton_coral.dart';
import '../widgets/campo_texto.dart';
import '../widgets/opcion_seleccion.dart';
import 'confirmar_correo_screen.dart';
import 'login_screen.dart';

class RegistroScreen extends StatefulWidget {
  final SesionViewModel sesion;

  const RegistroScreen({super.key, required this.sesion});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  final _confirmar = TextEditingController();
  PerfilUso _perfil = PerfilUso.profesional;

  @override
  void initState() {
    super.initState();
    widget.sesion.reiniciarError();
  }

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _contrasena.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_form.currentState!.validate()) return;
    final ok = await widget.sesion.registrar(
      nombre: _nombre.text,
      correo: _correo.text,
      contrasena: _contrasena.text,
      perfil: _perfil,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else if (widget.sesion.correoPorConfirmar != null) {
      // Cuenta creada: falta el código del correo para entrar.
      Navigator.of(context).pushReplacement(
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
                  'Crea tu cuenta',
                  style: TextStyle(
                    color: Colores.marino,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tarda menos de un minuto.',
                  style: TextStyle(color: Colores.textoSuave, fontSize: 14),
                ),
                const SizedBox(height: 24),
                CampoTexto(
                  key: const Key('registro_nombre'),
                  controller: _nombre,
                  etiqueta: 'Nombre',
                  accion: TextInputAction.next,
                  validator: Validaciones.nombre,
                ),
                const SizedBox(height: 14),
                CampoTexto(
                  key: const Key('registro_correo'),
                  controller: _correo,
                  etiqueta: 'Correo',
                  tipo: TextInputType.emailAddress,
                  accion: TextInputAction.next,
                  validator: Validaciones.correo,
                ),
                const SizedBox(height: 14),
                CampoTexto(
                  key: const Key('registro_contrasena'),
                  controller: _contrasena,
                  etiqueta: 'Contraseña',
                  pista: 'Mínimo 6, con letras y números',
                  oculto: true,
                  accion: TextInputAction.next,
                  validator: Validaciones.contrasena,
                ),
                const SizedBox(height: 14),
                CampoTexto(
                  key: const Key('registro_confirmar'),
                  controller: _confirmar,
                  etiqueta: 'Repite la contraseña',
                  oculto: true,
                  accion: TextInputAction.done,
                  validator: (v) =>
                      Validaciones.confirmacion(v, _contrasena.text),
                ),
                const SizedBox(height: 24),
                const Text(
                  '¿CÓMO VAS A USAR RECUERDA MÁS?',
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
                    key: Key('perfil_${perfil.name}'),
                    titulo: perfil.nombre,
                    descripcion: perfil.descripcion,
                    seleccionado: _perfil == perfil,
                    onTap: () => setState(() => _perfil = perfil),
                  ),
                  const SizedBox(height: 10),
                ],
                const Text(
                  'Tu cuenta se crea con el rol Cliente.',
                  style: TextStyle(color: Colores.textoSuave, fontSize: 12),
                ),
                const SizedBox(height: 12),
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
                            style: const TextStyle(
                              color: Color(0xFFC4442B),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      BotonCoral(
                        key: const Key('registro_enviar'),
                        texto: 'Crear mi cuenta',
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
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => LoginScreen(sesion: widget.sesion),
                      ),
                    ),
                    child: const Text(
                      '¿Ya tienes cuenta? Inicia sesión',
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
