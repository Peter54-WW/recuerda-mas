import 'package:flutter/material.dart';

import '../../domain/entities/rol_usuario.dart';
import '../theme/colores.dart';

/// Pastilla con el nombre del rol, coloreada según su nivel de privilegio.
class EtiquetaRol extends StatelessWidget {
  final RolUsuario rol;

  const EtiquetaRol(this.rol, {super.key});

  static Color colorDe(RolUsuario rol) => switch (rol) {
    RolUsuario.administrador => Colores.coral,
    RolUsuario.cliente => Colores.verdeAzulado,
    RolUsuario.operador => Colores.ambar,
  };

  @override
  Widget build(BuildContext context) {
    final color = colorDe(rol);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        rol.nombre.toUpperCase(),
        style: TextStyle(
          color: rol == RolUsuario.operador ? const Color(0xFF8A6100) : color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
