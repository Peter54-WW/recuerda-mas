import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../domain/ids.dart';
import '../../domain/entities/perfil_uso.dart';
import '../../domain/entities/rol_usuario.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/errors/auth_exception.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/usuarios_local_datasource.dart';
import '../models/usuario_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final UsuariosLocalDataSource dataSource;

  AuthRepositoryImpl(this.dataSource);

  /// Hash con sal por usuario: la contraseña nunca se guarda en claro.
  static String _hash(String sal, String contrasena) =>
      sha256.convert(utf8.encode('$sal:$contrasena')).toString();

  Future<UsuarioModel> _crear({
    required String nombre,
    required String correo,
    required String contrasena,
    required PerfilUso perfil,
    required RolUsuario rol,
  }) async {
    final correoNorm = correo.trim().toLowerCase();
    if (dataSource.buscarPorCorreo(correoNorm) != null) {
      throw const AuthException('Ese correo ya tiene una cuenta');
    }
    final id = Ids.nuevo('u');
    final modelo = UsuarioModel(
      id: id,
      nombre: nombre.trim(),
      correo: correoNorm,
      rol: rol.name,
      perfil: perfil.name,
      hash: _hash(id, contrasena),
    );
    await dataSource.guardar(modelo);
    return modelo;
  }

  @override
  Future<Usuario> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
    required PerfilUso perfil,
  }) async {
    final modelo = await _crear(
      nombre: nombre,
      correo: correo,
      contrasena: contrasena,
      perfil: perfil,
      rol: RolUsuario.cliente,
    );
    await dataSource.guardarSesion(modelo.id);
    return modelo.toEntity();
  }

  @override
  Future<Usuario> crearUsuario({
    required String nombre,
    required String correo,
    required String contrasena,
    required PerfilUso perfil,
    required RolUsuario rol,
  }) async {
    final modelo = await _crear(
      nombre: nombre,
      correo: correo,
      contrasena: contrasena,
      perfil: perfil,
      rol: rol,
    );
    return modelo.toEntity();
  }

  @override
  Future<Usuario> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    final modelo = dataSource.buscarPorCorreo(correo);
    if (modelo == null || modelo.hash != _hash(modelo.id, contrasena)) {
      throw const AuthException('Correo o contraseña incorrectos');
    }
    await dataSource.guardarSesion(modelo.id);
    return modelo.toEntity();
  }

  @override
  Future<Usuario?> restaurarSesion() async {
    final id = dataSource.leerSesion();
    if (id == null) return null;
    return dataSource.buscarPorId(id)?.toEntity();
  }

  @override
  Future<void> cerrarSesion() => dataSource.borrarSesion();

  @override
  Future<Usuario?> obtenerUsuario(String usuarioId) async =>
      dataSource.buscarPorId(usuarioId)?.toEntity();

  @override
  Future<List<Usuario>> listarUsuarios() async => [
    for (final u in dataSource.listar()) u.toEntity(),
  ];

  @override
  Future<Usuario> actualizarUsuario(
    String usuarioId, {
    String? nombre,
    String? correo,
    PerfilUso? perfil,
    RolUsuario? rol,
  }) async {
    final modelo = dataSource.buscarPorId(usuarioId);
    if (modelo == null) {
      throw const AuthException('La cuenta ya no existe');
    }
    final correoNorm = correo?.trim().toLowerCase();
    if (correoNorm != null) {
      final otro = dataSource.buscarPorCorreo(correoNorm);
      if (otro != null && otro.id != usuarioId) {
        throw const AuthException('Ese correo ya tiene una cuenta');
      }
    }
    final nuevo = modelo.copyWith(
      nombre: nombre?.trim(),
      correo: correoNorm,
      perfil: perfil,
      rol: rol,
    );
    await dataSource.guardar(nuevo);
    return nuevo.toEntity();
  }

  @override
  Future<void> eliminarUsuario(String usuarioId) =>
      dataSource.eliminar(usuarioId);

  @override
  Future<bool> verificarContrasena(String usuarioId, String contrasena) async {
    final modelo = dataSource.buscarPorId(usuarioId);
    return modelo != null && modelo.hash == _hash(modelo.id, contrasena);
  }

  /// Sin servidor no hay correos: las cuentas nacen confirmadas.
  @override
  Future<Usuario> confirmarCorreo({
    required String correo,
    required String codigo,
  }) async => throw const AuthException('Esta versión no confirma correos');

  @override
  Future<void> reenviarCodigoConfirmacion(String correo) async {}

  /// Sin servidor no hay inicio con Google.
  @override
  bool get admiteGoogle => false;

  @override
  Future<Usuario> iniciarSesionConGoogle() async =>
      throw const AuthException('Esta versión no inicia sesión con Google');

  /// Sin servidor las tareas de ejemplo se siembran al registrarse.
  @override
  Future<bool> reclamarTareasEjemplo() async => false;

  @override
  Future<void> restablecerContrasena(
    String usuarioId,
    String contrasenaNueva,
  ) async {
    final modelo = dataSource.buscarPorId(usuarioId);
    if (modelo == null) throw const AuthException('La cuenta ya no existe');
    await dataSource.guardar(
      modelo.copyWith(hash: _hash(modelo.id, contrasenaNueva)),
    );
  }
}
