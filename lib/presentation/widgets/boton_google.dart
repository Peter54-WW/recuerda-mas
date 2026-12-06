import 'package:flutter/material.dart';

import '../theme/colores.dart';
import '../viewmodels/sesion_view_model.dart';

/// "Continuar con Google". Solo aparece donde está disponible (Android con
/// servidor). Al entrar, cierra las pantallas de acceso apiladas encima.
class BotonGoogle extends StatelessWidget {
  final SesionViewModel sesion;

  const BotonGoogle({super.key, required this.sesion});

  Future<void> _entrar(BuildContext context) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await sesion.iniciarSesionConGoogle();
    if (ok) {
      navigator.popUntil((r) => r.isFirst);
    } else if (sesion.error != null) {
      messenger.showSnackBar(SnackBar(content: Text(sesion.error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!sesion.permiteGoogle) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: sesion,
      builder: (context, _) => SizedBox(
        width: double.infinity,
        height: 52,
        child: OutlinedButton(
          key: const Key('boton_google'),
          onPressed: sesion.ocupado ? null : () => _entrar(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colores.marino,
            backgroundColor: Colores.blanco,
            side: const BorderSide(color: Color(0xFFCBD6E2)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LetraG(),
              SizedBox(width: 10),
              Flexible(
                child: Text(
                  'Continuar con Google',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "G" con los colores de Google, sin depender de imágenes.
class _LetraG extends StatelessWidget {
  const _LetraG();

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (r) => const SweepGradient(
        colors: [
          Color(0xFF4285F4),
          Color(0xFF34A853),
          Color(0xFFFBBC05),
          Color(0xFFEA4335),
          Color(0xFF4285F4),
        ],
      ).createShader(r),
      child: const Text(
        'G',
        style: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
