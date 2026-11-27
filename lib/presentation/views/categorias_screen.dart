import 'package:flutter/material.dart';

import '../theme/colores.dart';
import '../utils/formato.dart';
import '../utils/navegacion.dart';
import '../viewmodels/tareas_view_model.dart';

/// Pantalla 06 · Mis áreas.
class CategoriasScreen extends StatelessWidget {
  final TareasViewModel tareas;

  const CategoriasScreen({super.key, required this.tareas});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tareas,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
        children: [
          const Text(
            'Mis áreas',
            style: TextStyle(
              color: Colores.marino,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Todos tus pendientes por categoría',
            style: TextStyle(color: Colores.textoSuave, fontSize: 14),
          ),
          const SizedBox(height: 18),
          for (final area in tareas.areasActivas) ...[
            Material(
              key: Key('area_fila_${area.id}'),
              color: Colores.superficie,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => abrirArea(context, tareas, area),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: Color(area.colorTema),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              area.nombre,
                              style: const TextStyle(
                                color: Colores.marino,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              Formato.pendientes(tareas.pendientesEn(area)),
                              style: const TextStyle(
                                color: Colores.textoSuave,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: Colores.textoSuave,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 4),
          if (tareas.puedeGestionarAreas)
            SizedBox(
              height: 48,
              child: TextButton(
                key: const Key('boton_crear_area'),
                onPressed: () => abrirFormularioArea(context, tareas),
                style: TextButton.styleFrom(
                  backgroundColor: Colores.superficie,
                  foregroundColor: Colores.marino,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(fontWeight: FontWeight.w700),
                ),
                child: const Text('Crear nueva área'),
              ),
            ),
          if (tareas.areasArchivadas.isNotEmpty) ...[
            const SizedBox(height: 22),
            const Text(
              'ARCHIVADAS',
              style: TextStyle(
                color: Colores.textoSuave,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            for (final area in tareas.areasArchivadas)
              ListTile(
                key: Key('area_archivada_${area.id}'),
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Color(area.colorTema).withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                ),
                title: Text(
                  area.nombre,
                  style: const TextStyle(
                    color: Colores.textoSuave,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                trailing: tareas.puedeGestionarAreas
                    ? const Text(
                        'Restaurar',
                        style: TextStyle(
                          color: Colores.coral,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : null,
                onTap: tareas.puedeGestionarAreas
                    ? () => abrirFormularioArea(context, tareas, area: area)
                    : null,
              ),
          ],
        ],
      ),
    );
  }
}
