import 'package:flutter/material.dart';

import '../theme/colores.dart';
import '../utils/formato.dart';
import '../viewmodels/enfoque_view_model.dart';
import '../viewmodels/tareas_view_model.dart';
import '../widgets/boton_volver.dart';

/// Pantalla 09 · Modo enfoque: cuenta regresiva para una tarea.
/// Al terminar guarda los minutos enfocados en la tarea.
class EnfoqueScreen extends StatefulWidget {
  final TareasViewModel tareas;
  final String tareaId;
  final int duracionSegundos;

  const EnfoqueScreen({
    super.key,
    required this.tareas,
    required this.tareaId,
    this.duracionSegundos = 25 * 60,
  });

  @override
  State<EnfoqueScreen> createState() => _EnfoqueScreenState();
}

class _EnfoqueScreenState extends State<EnfoqueScreen> {
  late final EnfoqueViewModel _enfoque;
  late final DateTime _inicio = widget.tareas.ahora;

  @override
  void initState() {
    super.initState();
    _enfoque = EnfoqueViewModel(duracionSegundos: widget.duracionSegundos)
      ..iniciar();
  }

  @override
  void dispose() {
    _enfoque.dispose();
    super.dispose();
  }

  Future<void> _terminar() async {
    final navegador = Navigator.of(context);
    final mensajes = ScaffoldMessenger.of(context);
    final minutos = _enfoque.terminar();
    await widget.tareas.registrarEnfoque(
      widget.tareaId,
      minutos,
      inicio: _inicio,
    );
    navegador.pop();
    mensajes.showSnackBar(
      SnackBar(
        content: Text(
          minutos > 0
              ? 'Sesión guardada: $minutos min de enfoque'
              : 'Sesión terminada (menos de 1 minuto)',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tarea = widget.tareas.porId(widget.tareaId);
    final color = tarea == null ? Colores.coral : Color(tarea.area.colorTema);
    return Scaffold(
      backgroundColor: Colores.blanco,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: ListenableBuilder(
            listenable: _enfoque,
            builder: (context, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BotonVolver('Cancelar'),
                  const Text(
                    'Enfoque',
                    style: TextStyle(
                      color: Colores.marino,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sesión de ${widget.duracionSegundos ~/ 60} minutos',
                    style: const TextStyle(
                      color: Colores.textoSuave,
                      fontSize: 14,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: SizedBox(
                        width: 190,
                        height: 190,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 190,
                              height: 190,
                              child: CircularProgressIndicator(
                                value: _enfoque.fraccionRestante,
                                strokeWidth: 12,
                                backgroundColor: Colores.superficie,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  color,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  Formato.reloj(_enfoque.restanteSegundos),
                                  key: const Key('enfoque_reloj'),
                                  style: const TextStyle(
                                    color: Colores.marino,
                                    fontSize: 38,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'serif',
                                  ),
                                ),
                                Text(
                                  _enfoque.completada
                                      ? '¡sesión completa!'
                                      : 'minutos',
                                  style: const TextStyle(
                                    color: Colores.textoSuave,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (tarea != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Material(
                        color: Colores.superficie,
                        borderRadius: BorderRadius.circular(12),
                        clipBehavior: Clip.antiAlias,
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(width: 4, color: color),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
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
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: TextButton(
                            key: const Key('enfoque_pausar'),
                            onPressed: _enfoque.completada
                                ? null
                                : (_enfoque.corriendo
                                      ? _enfoque.pausar
                                      : _enfoque.iniciar),
                            style: TextButton.styleFrom(
                              backgroundColor: Colores.superficie,
                              foregroundColor: Colores.marino,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: Text(
                              _enfoque.corriendo ? 'Pausar' : 'Reanudar',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: FilledButton(
                            key: const Key('enfoque_terminar'),
                            onPressed: _terminar,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colores.marino,
                              foregroundColor: Colores.blanco,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: const Text('Terminar'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
