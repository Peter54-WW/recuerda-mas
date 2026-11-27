/// Área de vida de una persona (Trabajo, Hogar, Estudio, Finanzas u otras
/// que ella cree). Las cuatro primeras vienen de fábrica; todas se pueden
/// editar y archivar.
///
/// Dos áreas son la misma si comparten [id]: así una tarea sigue apuntando
/// al área correcta aunque se le cambie el nombre o el color.
class AreaVida {
  /// Identificador estable. En las áreas de fábrica es 'trabajo', 'hogar',
  /// 'estudio' y 'finanzas' (igual que antes, para no perder datos guardados).
  final String id;
  final String nombre;

  /// Color de acento del área en formato ARGB.
  final int colorTema;

  /// Un área archivada no se ofrece al crear tareas, pero conserva sus tareas
  /// hechas y su historial.
  final bool archivada;

  const AreaVida({
    required this.id,
    required this.nombre,
    required this.colorTema,
    this.archivada = false,
  });

  static const trabajo = AreaVida(
    id: 'trabajo',
    nombre: 'Trabajo',
    colorTema: 0xFFF47C62,
  );
  static const hogar = AreaVida(
    id: 'hogar',
    nombre: 'Hogar',
    colorTema: 0xFFF2B33D,
  );
  static const estudio = AreaVida(
    id: 'estudio',
    nombre: 'Estudio',
    colorTema: 0xFF1B7F7F,
  );
  static const finanzas = AreaVida(
    id: 'finanzas',
    nombre: 'Finanzas',
    colorTema: 0xFF0F2238,
  );

  /// Áreas con las que empieza toda cuenta.
  static const List<AreaVida> base = [trabajo, hogar, estudio, finanzas];

  /// Igual que [base] (nombre histórico, cuando las áreas eran un enum).
  static const List<AreaVida> values = base;

  /// Colores que se pueden elegir al crear o editar un área.
  static const List<int> paleta = [
    0xFFF47C62, // coral
    0xFFF2B33D, // ámbar
    0xFF1B7F7F, // verde azulado
    0xFF0F2238, // marino
    0xFF7B5EA7, // violeta
    0xFF3D7DD8, // azul
    0xFFD9588A, // rosa
    0xFF4FA35B, // verde
  ];

  /// Alias de [id], por compatibilidad con cuando era un enum.
  String get name => id;

  bool get esDeFabrica => base.any((a) => a.id == id);

  AreaVida copyWith({String? nombre, int? colorTema, bool? archivada}) =>
      AreaVida(
        id: id,
        nombre: nombre ?? this.nombre,
        colorTema: colorTema ?? this.colorTema,
        archivada: archivada ?? this.archivada,
      );

  @override
  bool operator ==(Object other) => other is AreaVida && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'AreaVida($id)';
}
