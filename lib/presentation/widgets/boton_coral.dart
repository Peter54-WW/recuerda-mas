import 'package:flutter/material.dart';

import '../theme/colores.dart';

class BotonCoral extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final bool cargando;

  const BotonCoral({
    super.key,
    required this.texto,
    required this.onPressed,
    this.cargando = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: cargando ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: Colores.coral,
          foregroundColor: Colores.blanco,
          disabledBackgroundColor: Colores.coral.withValues(alpha: 0.6),
          disabledForegroundColor: Colores.blanco,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        child: cargando
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colores.blanco,
                ),
              )
            : Text(texto),
      ),
    );
  }
}
