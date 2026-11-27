import 'perfil_uso.dart';
import 'rol_usuario.dart';

class Usuario {
  final String id;
  final String nombre;
  final String correo;

  /// Qué puede hacer (permisos).
  final RolUsuario rol;

  /// Qué dashboard ve (Profesional, Estudiante o Personal).
  final PerfilUso perfil;

  const Usuario({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.perfil,
  });

  Usuario copyWith({
    String? nombre,
    String? correo,
    RolUsuario? rol,
    PerfilUso? perfil,
  }) => Usuario(
    id: id,
    nombre: nombre ?? this.nombre,
    correo: correo ?? this.correo,
    rol: rol ?? this.rol,
    perfil: perfil ?? this.perfil,
  );
}
