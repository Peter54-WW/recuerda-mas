import 'package:flutter/material.dart';

import '../theme/colores.dart';

/// Botón "‹ Texto" de las pantallas secundarias.
class BotonVolver extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;

  const BotonVolver(this.texto, {super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        key: const Key('boton_volver'),
        onPressed: onPressed ?? () => Navigator.of(context).pop(),
        icon: const Icon(Icons.chevron_left, size: 20),
        label: Text(texto),
        style: TextButton.styleFrom(
          foregroundColor: Colores.textoSuave,
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
