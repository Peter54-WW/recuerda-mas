/// Se rompió una regla de negocio o de validación (por ejemplo, intentar
/// eliminar un área con tareas). El mensaje está listo para mostrarse.
class ReglaException implements Exception {
  final String mensaje;

  const ReglaException(this.mensaje);

  @override
  String toString() => mensaje;
}
