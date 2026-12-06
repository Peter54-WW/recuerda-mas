import 'package:flutter/material.dart';

import '../theme/colores.dart';
import '../widgets/boton_google.dart';
import '../viewmodels/sesion_view_model.dart';
import 'login_screen.dart';
import 'registro_screen.dart';

/// Pantalla 01 · Bienvenida.
class BienvenidaScreen extends StatelessWidget {
  final SesionViewModel sesion;

  const BienvenidaScreen({super.key, required this.sesion});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colores.marino,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colores.coral,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.check, color: Colores.blanco, size: 28),
              ),
              const Spacer(),
              const Text(
                'Tu día, ordenado\npor áreas',
                style: TextStyle(
                  color: Colores.blanco,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Trabajo, hogar, estudio y finanzas en un solo lugar. '
                'Ves qué sigue sin abrir cuatro listas distintas.',
                style: TextStyle(
                  color: Color(0xFFB4C1D0),
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RegistroScreen(sesion: sesion),
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colores.coral,
                    foregroundColor: Colores.blanco,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Crear cuenta'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => LoginScreen(sesion: sesion),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colores.blanco,
                    side: const BorderSide(color: Color(0xFF4A5E75)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Ya tengo cuenta'),
                ),
              ),
              if (sesion.permiteGoogle) ...[
                const SizedBox(height: 12),
                BotonGoogle(sesion: sesion),
              ],
              const SizedBox(height: 4),
              if (sesion.permiteInvitado)
                ListenableBuilder(
                  listenable: sesion,
                  builder: (context, _) => SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: TextButton(
                      key: const Key('boton_invitado'),
                      onPressed: sesion.ocupado
                          ? null
                          : () async {
                              final ok = await sesion.entrarComoInvitado();
                              if (!ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      sesion.error ?? 'No se pudo entrar',
                                    ),
                                  ),
                                );
                              }
                            },
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFB4C1D0),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Entrar como invitado (solo lectura)'),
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
