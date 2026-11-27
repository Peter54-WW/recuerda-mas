import 'package:flutter/material.dart';

import '../theme/colores.dart';

/// Pantalla de arranque: logo con fundido mientras se restaura la sesión.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colores.marino,
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOut,
          builder: (context, valor, hijo) => Opacity(
            opacity: valor,
            child: Transform.scale(scale: 0.85 + 0.15 * valor, child: hijo),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: Colores.coral,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.check, color: Colores.blanco, size: 42),
              ),
              const SizedBox(height: 20),
              const Text(
                'Recuerda Más',
                style: TextStyle(
                  color: Colores.blanco,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tu día, ordenado por áreas',
                style: TextStyle(color: Color(0xFFB4C1D0), fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
