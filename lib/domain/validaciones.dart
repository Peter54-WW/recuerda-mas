import 'entities/preferencias_recordatorios.dart';
import 'fechas.dart';

/// Reglas de validación compartidas por formularios y casos de uso.
/// Cada función devuelve el mensaje de error o null si es válido.
class Validaciones {
  static final _correoRe = RegExp(r'^[\w.+\-]+@[\w\-]+(\.[\w\-]+)+$');
  static final _letra = RegExp(r'[A-Za-zÁ-ÿ]');
  static final _digito = RegExp(r'\d');

  static String? nombre(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Escribe tu nombre';
    if (t.length < 2) return 'Mínimo 2 caracteres';
    if (t.length > 40) return 'Máximo 40 caracteres';
    return null;
  }

  static String? correo(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Escribe tu correo';
    if (!_correoRe.hasMatch(t)) return 'Correo no válido';
    return null;
  }

  /// Regla al crear la cuenta.
  static String? contrasena(String? v) {
    final t = v ?? '';
    if (t.isEmpty) return 'Crea una contraseña';
    if (t.length < 6) return 'Mínimo 6 caracteres';
    if (!_letra.hasMatch(t) || !_digito.hasMatch(t)) {
      return 'Incluye letras y números';
    }
    return null;
  }

  /// Al iniciar sesión solo se exige que no esté vacía.
  static String? contrasenaLogin(String? v) =>
      (v ?? '').isEmpty ? 'Escribe tu contraseña' : null;

  static String? confirmacion(String? v, String original) {
    if ((v ?? '').isEmpty) return 'Repite la contraseña';
    if (v != original) return 'Las contraseñas no coinciden';
    return null;
  }

  static String? tituloTarea(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Escribe qué necesitas hacer';
    if (t.length > 80) return 'Máximo 80 caracteres';
    return null;
  }

  static String? notaTarea(String? v) =>
      (v ?? '').trim().length > 500 ? 'Máximo 500 caracteres' : null;

  static String? paso(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Escribe el paso';
    if (t.length > 80) return 'Máximo 80 caracteres';
    return null;
  }

  /// Hora de una tarea en minutos desde medianoche. Null = sin hora (válido).
  /// Fecha límite de una tarea (opcional). Debe ser posterior al inicio de
  /// la tarea y no puede estar en el pasado, salvo que no se haya cambiado
  /// ([original]): una tarea ya vencida puede conservarla al editarse.
  static String? vencimientoTarea(
    DateTime? vence, {
    required DateTime fecha,
    required int? minutos,
    required DateTime ahora,
    DateTime? original,
  }) {
    if (vence == null) return null;
    final inicio = DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
      0,
      minutos ?? 0,
    );
    if (!vence.isAfter(inicio)) {
      return 'La fecha límite debe ser después del inicio de la tarea';
    }
    if (vence != original && !vence.isAfter(ahora)) {
      return 'La fecha límite ya pasó';
    }
    return null;
  }

  static String? horaTarea(int? minutos) {
    if (minutos == null) return null;
    if (minutos < 0 || minutos >= 24 * 60) return 'Hora no válida';
    return null;
  }

  /// Fecha de una tarea. Al crear no puede ser anterior a hoy. Al editar una
  /// tarea ya vencida se permite conservar su fecha ([original]) pero no
  /// moverla a otro día pasado.
  static String? fechaTarea(
    DateTime? fecha, {
    required DateTime hoy,
    DateTime? original,
  }) {
    if (fecha == null) return 'Elige una fecha';
    final dia = Fechas.dia(fecha);
    final hoyDia = Fechas.dia(hoy);
    final conservaOriginal =
        original != null && Fechas.mismoDia(dia, Fechas.dia(original));
    if (dia.isBefore(hoyDia) && !conservaOriginal) {
      return 'La fecha no puede ser anterior a hoy';
    }
    final limite = DateTime(hoyDia.year + 2, hoyDia.month, hoyDia.day);
    if (dia.isAfter(limite)) return 'Elige una fecha dentro de 2 años';
    return null;
  }

  /// Nombre de un área: 2 a 24 caracteres y distinto al de las demás.
  /// [existentes] son los nombres de las otras áreas (sin la que se edita).
  static String? nombreArea(
    String? v, {
    Iterable<String> existentes = const [],
  }) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Escribe un nombre';
    if (t.length < 2) return 'Mínimo 2 caracteres';
    if (t.length > 24) return 'Máximo 24 caracteres';
    final minuscula = t.toLowerCase();
    if (existentes.any((e) => e.trim().toLowerCase() == minuscula)) {
      return 'Ya tienes un área con ese nombre';
    }
    return null;
  }

  /// Hora del día (0:00 a 23:59) en minutos desde medianoche.
  static String? horaDelDia(int? minutos) {
    if (minutos == null) return 'Elige una hora';
    if (minutos < 0 || minutos >= 24 * 60) return 'Hora no válida';
    return null;
  }

  /// Minutos de anticipación de "Antes de cada tarea": de 5 a 180.
  static String? minutosAntes(int? minutos) {
    if (minutos == null) return 'Elige cuántos minutos antes';
    if (minutos < 5 || minutos > 180) return 'Entre 5 y 180 minutos';
    return null;
  }

  /// Un recordatorio: valor válido según su tipo y sin duplicar a otro igual
  /// (mismo tipo y misma hora). [otros] son los demás recordatorios.
  static String? recordatorio(Recordatorio r, Iterable<Recordatorio> otros) {
    final error = r.tipo.usaHoraDelDia
        ? horaDelDia(r.minutos)
        : minutosAntes(r.minutos);
    if (error != null) return error;
    final repetido = otros.any(
      (o) => o.id != r.id && o.tipo == r.tipo && o.minutos == r.minutos,
    );
    if (repetido) return 'Ya tienes un recordatorio igual';
    return null;
  }

  /// Horario de silencio: ambas horas válidas y distintas.
  static String? horarioSilencio(int desde, int hasta) {
    final e = horaDelDia(desde) ?? horaDelDia(hasta);
    if (e != null) return e;
    if (desde == hasta) return 'El inicio y el fin deben ser distintos';
    return null;
  }
}
