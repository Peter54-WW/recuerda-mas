-- Recuerda Más · Fase 1: ajustes tras las pruebas.

-- Cambiar roles desde el panel de Supabase o el servidor (sin sesión de app)
-- debe estar permitido; desde la app solo un administrador puede.
-- (Ya incluido en 20261126000002; se repite para dejar igual el historial
-- aplicado en el proyecto.)
create or replace function private.proteger_rol()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if new.rol is distinct from old.rol then
    if (select auth.role()) in ('anon', 'authenticated')
       and not private.es_admin() then
      raise exception 'Solo un administrador puede cambiar roles';
    end if;
    if old.rol = 'administrador' and not exists (
      select 1 from public.perfiles
      where rol = 'administrador' and id <> old.id
    ) then
      raise exception 'Debe quedar al menos un administrador';
    end if;
  end if;
  return new;
end $$;

-- Función que crea Supabase para "Habilitar RLS automáticamente": la usa un
-- event trigger, no hace falta que la API pueda llamarla.
revoke execute on function public.rls_auto_enable() from public, anon, authenticated;
