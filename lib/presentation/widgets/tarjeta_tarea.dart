import 'package:flutter/material.dart';

import '../../domain/entities/tarea.dart';
import '../theme/colores.dart';

class TarjetaTarea extends StatelessWidget {
  final Tarea tarea;

  /// Texto secundario, ej. "Hoy · Alta prioridad".
  final String detalle;
  final VoidCallback? onTap;

  const TarjetaTarea({
    super.key,
    required this.tarea,
    required this.detalle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(tarea.area.colorTema);
    return Material(
      color: Colores.superficie,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 5, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tarea.area.nombre.toUpperCase(),
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tarea.titulo,
                        style: const TextStyle(
                          color: Colores.marino,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        detalle,
                        style: const TextStyle(
                          color: Colores.textoSuave,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
