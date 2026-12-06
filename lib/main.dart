import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config/supabase_config.dart';
import 'data/repositories/auth_repository_supabase.dart';
import 'data/repositories/recuperacion_supabase.dart';
import 'data/repositories/repositorios_supabase.dart';
import 'data/notificaciones_locales.dart';
import 'domain/avisos.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.clavePublica,
  );
  final prefs = await SharedPreferences.getInstance();
  final cliente = Supabase.instance.client;
  final auth = AuthRepositorySupabase(
    cliente,
    googleWebClientId: SupabaseConfig.googleWebClientId,
  );
  // Notificaciones programadas solo en Android (en web no pueden sonar con
  // la página cerrada).
  final avisos = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? NotificacionesLocales()
      : const ProgramadorAvisosNulo() as ProgramadorAvisos;
  runApp(
    crearRecuerdaMasApp(
      prefs,
      avisos: avisos,
      almacen: Almacen(
        auth: auth,
        recuperacion: RecuperacionSupabase(auth),
        tareas: TareasRepositorySupabase(cliente),
        areas: AreasRepositorySupabase(cliente),
        recordatorios: RecordatoriosRepositorySupabase(cliente),
        configuracion: ConfiguracionRepositorySupabase(cliente),
      ),
    ),
  );
}
