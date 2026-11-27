import 'package:flutter/material.dart';

import '../theme/colores.dart';

/// Chip seleccionable (área, prioridad, filtros).
class ChipOpcion extends StatelessWidget {
  final String texto;
  final bool seleccionado;
  final VoidCallback onTap;

  /// Color del chip seleccionado; por defecto marino con texto blanco.
  final Color? color;

  const ChipOpcion({
    super.key,
    required this.texto,
    required this.seleccionado,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final Color fondo;
    final Color letra;
    if (!seleccionado) {
      fondo = Colores.superficie;
      letra = Colores.textoSuave;
    } else if (color != null) {
      fondo = color!.withValues(alpha: 0.18);
      letra = color!;
    } else {
      fondo = Colores.marino;
      letra = Colores.blanco;
    }
    return Material(
      color: fondo,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            texto,
            style: TextStyle(
              color: letra,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
