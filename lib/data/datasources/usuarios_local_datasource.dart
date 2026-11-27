import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/usuario_model.dart';

/// Guarda cuentas y la sesión activa en el almacenamiento local.
class UsuariosLocalDataSource {
  static const _kUsuarios = 'recuerda_mas.usuarios';
  static const _kSesion = 'recuerda_mas.sesion';

  final SharedPreferences prefs;

  UsuariosLocalDataSource(this.prefs);

  List<UsuarioModel> listar() {
    final raw = prefs.getString(_kUsuarios);
    if (raw == null) return [];
    final lista = jsonDecode(raw) as List<dynamic>;
    return [
      for (final e in lista)
        UsuarioModel.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  }

  Future<void> _escribir(List<UsuarioModel> usuarios) async {
    await prefs.setString(
      _kUsuarios,
      jsonEncode([for (final u in usuarios) u.toJson()]),
    );
  }

  UsuarioModel? buscarPorCorreo(String correo) {
    final c = correo.trim().toLowerCase();
    for (final u in listar()) {
      if (u.correo == c) return u;
    }
    return null;
  }

  UsuarioModel? buscarPorId(String id) {
    for (final u in listar()) {
      if (u.id == id) return u;
    }
    return null;
  }

  Future<void> guardar(UsuarioModel usuario) async {
    final lista = listar();
    final i = lista.indexWhere((u) => u.id == usuario.id);
    if (i >= 0) {
      lista[i] = usuario;
    } else {
      lista.add(usuario);
    }
    await _escribir(lista);
  }

  /// Borra la cuenta; si era la de la sesión activa, también la sesión.
  Future<void> eliminar(String id) async {
    final lista = listar()..removeWhere((u) => u.id == id);
    await _escribir(lista);
    if (leerSesion() == id) await borrarSesion();
  }

  String? leerSesion() => prefs.getString(_kSesion);

  Future<void> guardarSesion(String usuarioId) async {
    await prefs.setString(_kSesion, usuarioId);
  }

  Future<void> borrarSesion() async {
    await prefs.remove(_kSesion);
  }
}
