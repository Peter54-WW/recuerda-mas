/// Datos públicos del proyecto Supabase "recuerda-mas".
///
/// La clave publicable puede ir dentro de la app: la seguridad la dan las
/// reglas RLS de la base de datos. La clave secreta (service_role) NUNCA
/// debe ponerse aquí.
///
/// Se pueden sobreescribir al compilar:
///   flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_KEY=...
class SupabaseConfig {
  /// Algunas redes bloquean *.supabase.co, así que la app no se conecta
  /// directo: pasa por un intermediario en Cloudflare Workers que reenvía a
  /// https://ahktgvaeaebgciodmdya.supabase.co (código en cloudflare/worker.js).
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://recuerda-mas.1225100316-pgm.workers.dev',
  );

  /// ID de cliente OAuth de tipo "Aplicación web" de Google Cloud (el mismo
  /// que se pega en Supabase > Authentication > Providers > Google). Es
  /// público. Vacío = no se muestra "Continuar con Google".
  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );

  static const clavePublica = String.fromEnvironment(
    'SUPABASE_KEY',
    defaultValue: 'sb_publishable_xgNYYB5O_q0oPuiNy-IOwQ_VSqJsBUI',
  );
}
