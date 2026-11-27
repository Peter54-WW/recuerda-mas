import 'package:flutter/material.dart';

import '../theme/colores.dart';

/// Saludo de los dashboards, con una etiqueta que indica el rol.
class EncabezadoInicio extends StatelessWidget {
  final String nombre;
  final String subtitulo;
  final String etiquetaRol;

  const EncabezadoInicio({
    super.key,
    required this.nombre,
    required this.subtitulo,
    required this.etiquetaRol,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colores.superficie,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            etiquetaRol,
            style: const TextStyle(
              color: Colores.verdeAzulado,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Hola, $nombre',
          style: const TextStyle(
            color: Colores.marino,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitulo,
          style: const TextStyle(color: Colores.textoSuave, fontSize: 14),
        ),
      ],
    );
  }
}

class TituloSeccion extends StatelessWidget {
  final String texto;

  const TituloSeccion(this.texto, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        texto,
        style: const TextStyle(
          color: Colores.marino,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
