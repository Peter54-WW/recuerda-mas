/// Rol de seguridad: define QUÉ puede hacer una cuenta dentro de la app.
/// (El tipo de dashboard que ve se define aparte en [PerfilUso].)
///
///  - [administrador]: control total y máxima jerarquía.
///  - [cliente]: usuario final; gestiona sus propias tareas y su perfil.
///  - [operador]: invitado / soporte; solo lectura.
enum RolUsuario {
  administrador(
    'Administrador',
    'Control total: usuarios, tareas globales y sistema',
  ),
  cliente('Cliente', 'Gestiona sus propias tareas, categorías, notas y perfil'),
  operador(
    'Operador / Invitado',
    'Solo lectura: consulta paneles y listados sin modificar',
  );

  final String nombre;
  final String descripcion;

  const RolUsuario(this.nombre, this.descripcion);

  bool get esAdministrador => this == administrador;

  bool get esSoloLectura => this == operador;

  /// Cambiar roles, editar o eliminar a cualquier usuario.
  bool get puedeGestionarUsuarios => this == administrador;

  /// Ver todas las tareas de la plataforma y las métricas globales.
  bool get puedeSupervisarGlobal => this == administrador;

  /// Cambiar los parámetros generales del sistema.
  bool get puedeConfigurarSistema => this == administrador;

  /// Editar nombre y correo de su propia cuenta.
  bool get puedeEditarPerfil => this == administrador || this == cliente;

  /// Eliminar su propia cuenta. El Administrador no puede (siempre debe haber
  /// uno) y el Operador es de solo lectura.
  bool get puedeEliminarCuenta => this == cliente;

  /// Crear, editar y completar tareas propias.
  bool get puedeEditarTareas => this == cliente;

  /// Usa los dashboards Profesional / Estudiante / Personal.
  bool get usaDashboards => this != administrador;
}
