/// Parámetros generales de la app. Solo el administrador puede cambiarlos.
class ConfiguracionSistema {
  /// Si es false, nadie nuevo puede crear una cuenta.
  final bool permitirRegistro;

  /// Si es true, las cuentas nuevas arrancan con tareas de ejemplo.
  final bool sembrarTareasEjemplo;

  const ConfiguracionSistema({
    this.permitirRegistro = true,
    this.sembrarTareasEjemplo = true,
  });

  ConfiguracionSistema copyWith({
    bool? permitirRegistro,
    bool? sembrarTareasEjemplo,
  }) => ConfiguracionSistema(
    permitirRegistro: permitirRegistro ?? this.permitirRegistro,
    sembrarTareasEjemplo: sembrarTareasEjemplo ?? this.sembrarTareasEjemplo,
  );
}
