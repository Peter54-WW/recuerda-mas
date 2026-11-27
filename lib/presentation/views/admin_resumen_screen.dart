import 'package:flutter/material.dart';

import '../../domain/entities/area_vida.dart';
import '../../domain/entities/rol_usuario.dart';
import '../theme/colores.dart';
import '../viewmodels/admin_view_model.dart';
import '../widgets/encabezado_inicio.dart';
import '../widgets/etiqueta_rol.dart';
import '../widgets/metrica.dart';

/// Pestaña Resumen del administrador: métricas globales y parámetros del
/// sistema.
class AdminResumenScreen extends StatelessWidget {
  final String nombreAdmin;
  final AdminViewModel admin;

  const AdminResumenScreen({
    super.key,
    required this.nombreAdmin,
    required this.admin,
  });

  void _aviso(BuildContext context, String mensaje) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> _cambiar(
    BuildContext context,
    Future<bool> Function() cambio,
  ) async {
    final ok = await cambio();
    if (!ok && context.mounted) {
      _aviso(context, admin.error ?? 'No se pudo guardar el cambio');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: admin,
      builder: (context, _) {
        if (admin.cargando) {
          return const Center(child: CircularProgressIndicator());
        }
        final p = admin.panorama;
        final config = admin.configuracion;
        return ListView(
          key: const Key('admin_resumen'),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          children: [
            EncabezadoInicio(
              nombre: nombreAdmin,
              subtitulo: 'Supervisión global de la plataforma',
              etiquetaRol: 'ADMINISTRADOR',
            ),
            if (admin.error != null && p.usuarios.isEmpty) ...[
              const SizedBox(height: 12),
              Text(
                admin.error!,
                style: const TextStyle(color: Color(0xFFC4442B), fontSize: 13),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Metrica(
                    valor: '${p.usuarios.length}',
                    etiqueta: 'Usuarios',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Metrica(
                    valor: '${p.totalTareas}',
                    etiqueta: 'Tareas en total',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Metrica(
                    valor: '${(p.tasaCompletado * 100).round()}%',
                    etiqueta: 'Completadas',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Metrica(
                    valor: '${p.altaPrioridadPendiente}',
                    etiqueta: 'Alta prioridad pendiente',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const TituloSeccion('Usuarios por rol'),
            for (final rol in RolUsuario.values)
              Padding(
                key: Key('resumen_rol_${rol.name}'),
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    EtiquetaRol(rol),
                    const Spacer(),
                    Text(
                      '${p.usuariosConRol(rol)}',
                      style: const TextStyle(
                        color: Colores.marino,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            const TituloSeccion('Pendientes por área'),
            for (final area in AreaVida.values)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Color(area.colorTema),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      area.nombre,
                      style: const TextStyle(
                        color: Colores.marino,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${p.pendientesEn(area)}',
                      style: const TextStyle(
                        color: Colores.marino,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            const TituloSeccion('Configuración del sistema'),
            // Material (no Container con color): así el efecto al tocar los
            // interruptores se ve sobre el fondo.
            Material(
              color: Colores.superficie,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SwitchListTile(
                    key: const Key('switch_registro'),
                    value: config.permitirRegistro,
                    activeThumbColor: Colores.verdeAzulado,
                    title: const Text(
                      'Permitir registro de cuentas nuevas',
                      style: TextStyle(color: Colores.marino, fontSize: 14),
                    ),
                    onChanged: (v) => _cambiar(
                      context,
                      () => admin.cambiarConfiguracion(
                        config.copyWith(permitirRegistro: v),
                      ),
                    ),
                  ),
                  SwitchListTile(
                    key: const Key('switch_semilla'),
                    value: config.sembrarTareasEjemplo,
                    activeThumbColor: Colores.verdeAzulado,
                    title: const Text(
                      'Tareas de ejemplo en cuentas nuevas',
                      style: TextStyle(color: Colores.marino, fontSize: 14),
                    ),
                    onChanged: (v) => _cambiar(
                      context,
                      () => admin.cambiarConfiguracion(
                        config.copyWith(sembrarTareasEjemplo: v),
                      ),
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
