import 'package:flutter/material.dart';

import '../theme/colores.dart';

class Metrica extends StatelessWidget {
  final String valor;
  final String etiqueta;

  const Metrica({super.key, required this.valor, required this.etiqueta});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: Colores.superficie,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            valor,
            style: const TextStyle(
              color: Colores.marino,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            etiqueta,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colores.textoSuave, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class EstadoVacio extends StatelessWidget {
  final String mensaje;

  const EstadoVacio(this.mensaje, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD5DEE8)),
      ),
      child: Text(
        mensaje,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colores.textoSuave, fontSize: 13),
      ),
    );
  }
}
