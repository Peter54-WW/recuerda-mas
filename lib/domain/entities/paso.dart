/// Subtarea dentro de una tarea (sección PASOS del detalle).
class Paso {
  final String titulo;
  final bool hecho;

  const Paso({required this.titulo, this.hecho = false});

  Paso copyWith({bool? hecho}) =>
      Paso(titulo: titulo, hecho: hecho ?? this.hecho);
}
