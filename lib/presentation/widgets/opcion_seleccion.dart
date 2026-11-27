import 'package:flutter/material.dart';

import '../theme/colores.dart';

/// Tarjeta seleccionable con título y descripción. Sirve para elegir el
/// dashboard (registro y perfil) y el rol de un usuario (panel de admin).
class OpcionSeleccion extends StatelessWidget {
  final String titulo;
  final String descripcion;
  final bool seleccionado;
  final VoidCallback? onTap;

  const OpcionSeleccion({
    super.key,
    required this.titulo,
    required this.descripcion,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: seleccionado ? Colores.superficie : Colores.blanco,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: seleccionado ? Colores.marino : const Color(0xFFD5DEE8),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        color: Colores.marino,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      descripcion,
                      style: const TextStyle(
                        color: Colores.textoSuave,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                seleccionado ? Icons.check_circle : Icons.circle_outlined,
                color: seleccionado ? Colores.verdeAzulado : Colores.textoSuave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
