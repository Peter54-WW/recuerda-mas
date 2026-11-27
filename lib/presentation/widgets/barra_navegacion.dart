import 'package:flutter/material.dart';

import '../theme/colores.dart';

/// Barra inferior. [activo] resalta la pestaña y [onTap] avisa cuál se tocó.
class BarraNavegacion extends StatelessWidget {
  final int activo;
  final ValueChanged<int>? onTap;

  /// Pestañas (icono y texto). Por defecto las del usuario normal.
  final List<(IconData, String)> items;

  const BarraNavegacion({
    super.key,
    this.activo = 0,
    this.onTap,
    this.items = itemsUsuario,
  });

  static const itemsUsuario = [
    (Icons.home_outlined, 'Inicio'),
    (Icons.check, 'Tareas'),
    (Icons.crop_square, 'Categorías'),
    (Icons.circle_outlined, 'Perfil'),
  ];

  static const itemsAdmin = [
    (Icons.insights_outlined, 'Resumen'),
    (Icons.group_outlined, 'Usuarios'),
    (Icons.check, 'Tareas'),
    (Icons.circle_outlined, 'Perfil'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colores.blanco,
        border: Border(top: BorderSide(color: Color(0xFFE3E9F0))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: onTap == null ? null : () => onTap!(i),
                    borderRadius: BorderRadius.circular(10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: i == activo
                                ? Colores.superficie
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            items[i].$1,
                            size: 22,
                            color: i == activo
                                ? Colores.marino
                                : Colores.textoSuave,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          items[i].$2,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: i == activo
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: i == activo
                                ? Colores.marino
                                : Colores.textoSuave,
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
