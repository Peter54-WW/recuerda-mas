/// Datos públicos del proyecto Supabase "recuerda-mas".
///
/// La clave publicable puede ir dentro de la app: la seguridad la dan las
/// reglas RLS de la base de datos. La clave secreta (service_role) NUNCA
/// debe ponerse aquí.
///
/// Se pueden sobreescribir al compilar:
///   flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_KEY=...
class SupabaseConfig {
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ahktgvaeaebgciodmdya.supabase.co',
  );

  static const clavePublica = String.fromEnvironment(
    'SUPABASE_KEY',
    defaultValue: 'sb_publishable_xgNYYB5O_q0oPuiNy-IOwQ_VSqJsBUI',
  );
}
