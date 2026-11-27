import 'package:flutter_test/flutter_test.dart';
import 'package:recuerda_mas/domain/validaciones.dart';

void main() {
  test('correo', () {
    expect(Validaciones.correo(''), isNotNull);
    expect(Validaciones.correo('camila'), isNotNull);
    expect(Validaciones.correo('camila@correo'), isNotNull);
    expect(Validaciones.correo('camila@correo.com'), isNull);
  });

  test('contraseña de registro exige 6+, letras y números', () {
    expect(Validaciones.contrasena('abc12'), isNotNull);
    expect(Validaciones.contrasena('abcdefg'), isNotNull);
    expect(Validaciones.contrasena('1234567'), isNotNull);
    expect(Validaciones.contrasena('abc123'), isNull);
  });

  test('confirmación y nombre', () {
    expect(Validaciones.confirmacion('x', 'y'), isNotNull);
    expect(Validaciones.confirmacion('abc123', 'abc123'), isNull);
    expect(Validaciones.nombre(' '), isNotNull);
    expect(Validaciones.nombre('Camila'), isNull);
  });

  test('título de tarea', () {
    expect(Validaciones.tituloTarea('  '), isNotNull);
    expect(Validaciones.tituloTarea('Pagar luz'), isNull);
  });
}
