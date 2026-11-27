/// Apariencia de la app. Conjunto cerrado de valores permitidos.
enum TemaApp {
  claro('Claro'),
  oscuro('Oscuro'),
  sistema('Automático');

  final String nombre;

  const TemaApp(this.nombre);

  /// Valor guardado -> tema. Si no existe, [claro].
  static TemaApp desdeNombre(String? nombre) => TemaApp.values.firstWhere(
    (t) => t.name == nombre,
    orElse: () => TemaApp.claro,
  );
}
