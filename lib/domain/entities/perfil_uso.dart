import 'area_vida.dart';

/// Tipo de dashboard que usa un usuario (Profesional, Estudiante o Personal).
/// No define permisos: eso lo hace [RolUsuario].
enum PerfilUso {
  profesional('Profesional', 'Trabajo y finanzas al frente', [
    AreaVida.trabajo,
    AreaVida.finanzas,
  ]),
  estudiante('Estudiante', 'Estudio y hogar al frente', [
    AreaVida.estudio,
    AreaVida.hogar,
  ]),
  personal('Personal', 'Hogar y finanzas al frente', [
    AreaVida.hogar,
    AreaVida.finanzas,
  ]);

  final String nombre;
  final String descripcion;

  /// Áreas que su dashboard destaca.
  final List<AreaVida> areasFoco;

  const PerfilUso(this.nombre, this.descripcion, this.areasFoco);
}
