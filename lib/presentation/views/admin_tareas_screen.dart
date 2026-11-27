import 'package:flutter/material.dart';

import '../theme/colores.dart';
import '../viewmodels/admin_view_model.dart';
import '../widgets/metrica.dart';

/// Pestaña Tareas del administrador: todas las tareas de la plataforma, con
/// su dueño. Es supervisión: se consulta, no se edita.
class AdminTareasScreen extends StatelessWidget {
  final AdminViewModel admin;

  const AdminTareasScreen({super.key, required this.admin});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: admin,
      builder: (context, _) {
        final p = admin.panorama;
        final lista = p.tareas;
        return ListView(
          key: const Key('admin_tareas'),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          children: [
            const Text(
              'Tareas',
              style: TextStyle(
                color: Colores.marino,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${p.tareasPendientes} pendientes · ${p.tareasHechas} hechas '
              'en toda la plataforma',
              style: const TextStyle(color: Colores.textoSuave, fontSize: 14),
            ),
            const SizedBox(height: 16),
            if (lista.isEmpty)
              const EstadoVacio('Todavía no hay tareas en la plataforma.')
            else
              for (final e in lista)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFE3E9F0)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.tarea.titulo,
                              style: TextStyle(
                                color: e.tarea.hecha
                                    ? Colores.textoSuave
                                    : Colores.marino,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                decoration: e.tarea.hecha
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${e.dueno?.nombre ?? 'Cuenta eliminada'}'
                              ' · ${e.tarea.area.nombre}'
                              '${e.tarea.hecha ? ' · Hecha' : ''}',
                              style: const TextStyle(
                                color: Colores.textoSuave,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 9,
                        height: 9,
                        margin: const EdgeInsets.only(left: 8, right: 4),
                        decoration: BoxDecoration(
                          color: Color(e.tarea.area.colorTema),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        );
      },
    );
  }
}
