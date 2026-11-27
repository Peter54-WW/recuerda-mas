-- Recuerda Más · Fase 2: eliminar cuentas desde la app.
-- Borrar de auth.users requiere permisos de servidor, así que se hace con
-- funciones SECURITY DEFINER que validan quién llama. El borrado arrastra
-- (on delete cascade) perfil, áreas, tareas y recordatorios.

-- La persona elimina su propia cuenta. Solo rol Cliente (igual que la app).
create function public.eliminar_mi_cuenta()
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then
    raise exception 'No hay sesión activa';
  end if;
  if (select private.rol_actual()) is distinct from 'cliente' then
    raise exception 'Tu rol no permite eliminar la cuenta';
  end if;
  delete from auth.users where id = v_uid;
end $$;

-- Un administrador elimina otra cuenta.
create function public.eliminar_usuario(p_usuario_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not (select private.es_admin()) then
    raise exception 'Solo un administrador puede eliminar cuentas';
  end if;
  if p_usuario_id = (select auth.uid()) then
    raise exception 'No puedes eliminar tu propia cuenta';
  end if;
  delete from auth.users where id = p_usuario_id;
end $$;

revoke execute on function public.eliminar_mi_cuenta() from public, anon;
revoke execute on function public.eliminar_usuario(uuid) from public, anon;
grant execute on function public.eliminar_mi_cuenta() to authenticated;
grant execute on function public.eliminar_usuario(uuid) to authenticated;
