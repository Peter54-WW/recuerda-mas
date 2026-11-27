-- Recuerda Más · Fase 3: tareas de ejemplo una sola vez por cuenta.
-- Con "Confirmar correo" la cuenta no tiene sesión al registrarse, así que
-- la app siembra las tareas de ejemplo al primer inicio de sesión. Esta
-- función marca la cuenta para que nunca se siembren dos veces.

alter table public.perfiles
  add column tareas_ejemplo_reclamadas boolean not null default false;

-- Devuelve true solo la primera vez, solo a un Cliente y solo si el
-- administrador tiene activadas las tareas de ejemplo.
create function public.reclamar_tareas_ejemplo()
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  v_reclamo boolean;
begin
  update public.perfiles
     set tareas_ejemplo_reclamadas = true
   where id = (select auth.uid())
     and rol = 'cliente'
     and not tareas_ejemplo_reclamadas
  returning true into v_reclamo;

  if v_reclamo is null then
    return false;
  end if;
  return coalesce(
    (select sembrar_tareas_ejemplo from public.configuracion_sistema where id),
    true
  );
end $$;

revoke execute on function public.reclamar_tareas_ejemplo() from public, anon;
grant execute on function public.reclamar_tareas_ejemplo() to authenticated;
