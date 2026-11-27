import '../../domain/entities/perfil_uso.dart';
import '../../domain/entities/rol_usuario.dart';
import '../../domain/entities/usuario.dart';

/// Usuario tal como se guarda en disco (incluye hash de la contraseña).
class UsuarioModel {
  final String id;
  final String nombre;
  final String correo;
  final String rol;
  final String perfil;
  final String hash;

  const UsuarioModel({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.perfil,
    required this.hash,
  });

  factory UsuarioModel.fromJson(Map<String, dynamic> json) {
    var rol = json['rol'] as String;
    var perfil = json['perfil'] as String?;
    // Migración: antes "rol" guardaba el tipo de dashboard
    // (profesional / estudiante / personal). Esas cuentas pasan a ser
    // Cliente y conservan su dashboard como perfil.
    final esRolViejo = !RolUsuario.values.any((r) => r.name == rol);
    if (esRolViejo) {
      perfil ??= rol;
      rol = RolUsuario.cliente.name;
    }
    return UsuarioModel(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      correo: json['correo'] as String,
      rol: rol,
      perfil: perfil ?? PerfilUso.personal.name,
      hash: json['hash'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nombre': nombre,
    'correo': correo,
    'rol': rol,
    'perfil': perfil,
    'hash': hash,
  };

  UsuarioModel copyWith({
    String? nombre,
    String? correo,
    RolUsuario? rol,
    PerfilUso? perfil,
    String? hash,
  }) => UsuarioModel(
    id: id,
    nombre: nombre ?? this.nombre,
    correo: correo ?? this.correo,
    rol: rol?.name ?? this.rol,
    perfil: perfil?.name ?? this.perfil,
    hash: hash ?? this.hash,
  );

  Usuario toEntity() => Usuario(
    id: id,
    nombre: nombre,
    correo: correo,
    rol: RolUsuario.values.firstWhere(
      (r) => r.name == rol,
      orElse: () => RolUsuario.operador,
    ),
    perfil: PerfilUso.values.firstWhere(
      (p) => p.name == perfil,
      orElse: () => PerfilUso.personal,
    ),
  );
}
