import 'package:flutter/material.dart';

import '../theme/colores.dart';

class AvanceDeHoy extends StatelessWidget {
  final int hechas;
  final int total;
  final double progreso;

  const AvanceDeHoy({
    super.key,
    required this.hechas,
    required this.total,
    required this.progreso,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colores.superficie,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Avance de hoy',
                style: TextStyle(
                  color: Colores.marino,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '$hechas de $total',
                style: const TextStyle(color: Colores.textoSuave, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progreso,
              minHeight: 6,
              backgroundColor: const Color(0xFFCBD6E2),
              color: Colores.verdeAzulado,
            ),
          ),
        ],
      ),
    );
  }
}
