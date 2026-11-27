import 'package:flutter/material.dart';

import '../theme/colores.dart';
import 'chip_opcion.dart';

/// Hoja inferior para elegir cuánto durará la sesión de enfoque (5 a 120
/// minutos). Devuelve los minutos elegidos, o null si se cierra.
class SelectorDuracionEnfoque extends StatefulWidget {
  final int inicial;

  const SelectorDuracionEnfoque({super.key, this.inicial = 25});

  static const minimo = 5;
  static const maximo = 120;
  static const sugeridas = [15, 25, 45, 60];

  @override
  State<SelectorDuracionEnfoque> createState() =>
      _SelectorDuracionEnfoqueState();
}

class _SelectorDuracionEnfoqueState extends State<SelectorDuracionEnfoque> {
  late int _minutos = widget.inicial;

  void _cambiar(int delta) => setState(() {
    _minutos = (_minutos + delta).clamp(
      SelectorDuracionEnfoque.minimo,
      SelectorDuracionEnfoque.maximo,
    );
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Duración de la sesión',
              style: TextStyle(
                color: Colores.marino,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in SelectorDuracionEnfoque.sugeridas)
                  ChipOpcion(
                    key: Key('duracion_$m'),
                    texto: '$m min',
                    seleccionado: _minutos == m,
                    onTap: () => setState(() => _minutos = m),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.outlined(
                  key: const Key('duracion_menos'),
                  tooltip: 'Menos tiempo',
                  onPressed: _minutos > SelectorDuracionEnfoque.minimo
                      ? () => _cambiar(-5)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    '$_minutos min',
                    key: const Key('duracion_valor'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colores.marino,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton.outlined(
                  key: const Key('duracion_mas'),
                  tooltip: 'Más tiempo',
                  onPressed: _minutos < SelectorDuracionEnfoque.maximo
                      ? () => _cambiar(5)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                key: const Key('enfoque_comenzar'),
                onPressed: () => Navigator.of(context).pop(_minutos),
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
                child: const Text('Comenzar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
