import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdatos;
import 'package:timezone/timezone.dart' as tz;

import '../domain/avisos.dart';

/// Notificaciones programadas en el propio teléfono (Android). Suenan
/// aunque la app esté cerrada y se reprograman solas al reiniciar el
/// teléfono (receptor de arranque del AndroidManifest).
class NotificacionesLocales implements ProgramadorAvisos {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _listo = false;
  bool _permisoPedido = false;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Texto largo desplegable para que se lea la lista completa de tareas.
  static NotificationDetails _detalles(String cuerpo) => NotificationDetails(
    android: AndroidNotificationDetails(
      'recordatorios',
      'Recordatorios',
      channelDescription: 'Resúmenes del día y avisos antes de tus tareas',
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(cuerpo),
    ),
  );

  Future<void> _iniciar() async {
    if (_listo) return;
    tzdatos.initializeTimeZones();
    try {
      final zona = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zona.identifier));
    } catch (_) {
      // Zona desconocida: se queda en UTC; los avisos se calculan con
      // DateTime local y se convierten, así que solo afecta a casos raros.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _listo = true;
  }

  /// La primera vez pide permiso para mostrar notificaciones (Android 13+)
  /// y, si el sistema lo exige, para alarmas exactas (Android 14+).
  Future<void> _pedirPermisos() async {
    if (_permisoPedido) return;
    _permisoPedido = true;
    final android = _android;
    if (android == null) return;
    await android.requestNotificationsPermission();
    if (await android.canScheduleExactNotifications() == false) {
      await android.requestExactAlarmsPermission();
    }
  }

  @override
  Future<void> programar(List<Aviso> avisos) async {
    await _iniciar();
    if (avisos.isNotEmpty) await _pedirPermisos();
    await _plugin.cancelAll();
    // Sin permiso de alarmas exactas, Android puede retrasar el aviso unos
    // minutos para ahorrar batería.
    final exactas = await _android?.canScheduleExactNotifications() ?? false;
    final modo = exactas
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    for (final a in avisos) {
      await _plugin.zonedSchedule(
        id: a.id,
        scheduledDate: tz.TZDateTime.from(a.cuando, tz.local),
        notificationDetails: _detalles(a.cuerpo),
        androidScheduleMode: modo,
        title: a.titulo,
        body: a.cuerpo,
      );
    }
  }

  @override
  Future<void> cancelarTodos() async {
    await _iniciar();
    await _plugin.cancelAll();
  }
}
