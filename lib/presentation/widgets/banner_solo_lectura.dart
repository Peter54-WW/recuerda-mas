import 'package:flutter/material.dart';


/// Aviso fijo para el rol Operador/Invitado.
class BannerSoloLectura extends StatelessWidget {
  const BannerSoloLectura({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('banner_solo_lectura'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFFFFF3D6),
      child: const Row(
        children: [
          Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF8A6100)),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Modo solo lectura: puedes consultar, no modificar.',
              style: TextStyle(
                color: Color(0xFF8A6100),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
