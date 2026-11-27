/// Genera identificadores únicos con un prefijo ('t' tarea, 'a' área...).
///
/// Antes se usaba solo la hora en microsegundos, pero en Windows el reloj
/// puede devolver el mismo valor en dos llamadas seguidas y dos elementos
/// terminaban con el mismo id (uno pisaba al otro). Aquí el valor nunca se
/// repite dentro de la ejecución: si el reloj no avanzó, se suma uno.
class Ids {
  static int _ultimo = 0;

  static String nuevo(String prefijo) {
    final ahora = DateTime.now().microsecondsSinceEpoch;
    _ultimo = ahora > _ultimo ? ahora : _ultimo + 1;
    return '$prefijo$_ultimo';
  }
}
