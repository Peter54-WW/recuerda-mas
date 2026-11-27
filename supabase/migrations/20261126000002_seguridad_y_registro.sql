-- Recuerda Más · Fase 1: seguridad (RLS) y alta automática de cuentas.
--
-- Roles (igual que RolUsuario en la app):
--   administrador: lee todo, cambia roles y la configuración.
--   cliente:       lee y edita solo lo suyo.
--   operador:      invitado, solo lectura de lo suyo.

-- ── Funciones auxiliares (schema private: no se exponen por la API) ──────
create function private.rol_actual()
returns text language sql stable security definer set search_path = '' as $$
  select rol from public.perfiles where id = (select auth.uid())
$$;

create function private.es_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select coalesce((select private.rol_actual()) = 'administrador', false)
$$;

create function private.puede_editar()
returns boolean language sql stable security definer set search_path = '' as $$
  select coalesce((select private.rol_actual()) = 'cliente', false)
$$;

grant usage on schema private to authenticated;
grant execute on all functions in schema private to authenticated;

-- ── Permisos de tabla ───────────────────────────────────────────────────
revoke all on public.perfiles, public.areas, public.tareas,
              public.preferencias_recordatorios, public.configuracion_sistema
  from anon;
grant select, insert, update, delete on public.areas, public.tareas,
  public.preferencias_recordatorios to authenticated;
grant select, update on public.perfiles to authenticated;
grant select, update on public.configuracion_sistema to authenticated;
-- La pantalla de registro necesita saber si está abierto antes de iniciar sesión.
grant select on public.configuracion_sistema to anon;

alter table public.perfiles                   enable row level security;
alter table public.areas                      enable row level security;
alter table public.tareas                     enable row level security;
alter table public.preferencias_recordatorios enable row level security;
alter table public.configuracion_sistema      enable row level security;

-- ── perfiles ────────────────────────────────────────────────────────────
create policy "perfiles: ver el propio o admin ve todos"
  on public.perfiles for select to authenticated
  using (id = (select auth.uid()) or (select private.es_admin()));

create policy "perfiles: editar el propio (no operador) o admin"
  on public.perfiles for update to authenticated
  using (
    (id = (select auth.uid()) and (select private.rol_actual()) <> 'operador')
    or (select private.es_admin())
  )
  with check (
    (id = (select auth.uid()) and (select private.rol_actual()) <> 'operador')
    or (select private.es_admin())
  );

-- Solo un administrador cambia roles, y siempre debe quedar al menos uno.
-- Desde la app (roles anon/authenticated) se exige ser admin; desde el panel
-- de Supabase o el servidor (postgres/service_role) se permite.
create function private.proteger_rol()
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

create trigger perfiles_proteger_rol
  before update on public.perfiles
  for each row execute function private.proteger_rol();

-- ── areas ───────────────────────────────────────────────────────────────
create policy "areas: ver las propias o admin"
  on public.areas for select to authenticated
  using (usuario_id = (select auth.uid()) or (select private.es_admin()));

create policy "areas: crear las propias (cliente)"
  on public.areas for insert to authenticated
  with check (usuario_id = (select auth.uid()) and (select private.puede_editar()));

create policy "areas: editar las propias (cliente)"
  on public.areas for update to authenticated
  using (usuario_id = (select auth.uid()) and (select private.puede_editar()))
  with check (usuario_id = (select auth.uid()) and (select private.puede_editar()));

create policy "areas: borrar las propias (cliente)"
  on public.areas for delete to authenticated
  using (usuario_id = (select auth.uid()) and (select private.puede_editar()));

-- ── tareas ──────────────────────────────────────────────────────────────
create policy "tareas: ver las propias o admin"
  on public.tareas for select to authenticated
  using (usuario_id = (select auth.uid()) or (select private.es_admin()));

create policy "tareas: crear las propias (cliente)"
  on public.tareas for insert to authenticated
  with check (usuario_id = (select auth.uid()) and (select private.puede_editar()));

create policy "tareas: editar las propias (cliente)"
  on public.tareas for update to authenticated
  using (usuario_id = (select auth.uid()) and (select private.puede_editar()))
  with check (usuario_id = (select auth.uid()) and (select private.puede_editar()));

create policy "tareas: borrar las propias (cliente)"
  on public.tareas for delete to authenticated
  using (usuario_id = (select auth.uid()) and (select private.puede_editar()));

-- ── preferencias_recordatorios ──────────────────────────────────────────
create policy "recordatorios: ver los propios"
  on public.preferencias_recordatorios for select to authenticated
  using (usuario_id = (select auth.uid()));

create policy "recordatorios: crear los propios (no operador)"
  on public.preferencias_recordatorios for insert to authenticated
  with check (usuario_id = (select auth.uid()) and (select private.rol_actual()) <> 'operador');

create policy "recordatorios: editar los propios (no operador)"
  on public.preferencias_recordatorios for update to authenticated
  using (usuario_id = (select auth.uid()) and (select private.rol_actual()) <> 'operador')
  with check (usuario_id = (select auth.uid()) and (select private.rol_actual()) <> 'operador');

create policy "recordatorios: borrar los propios (no operador)"
  on public.preferencias_recordatorios for delete to authenticated
  using (usuario_id = (select auth.uid()) and (select private.rol_actual()) <> 'operador');

-- ── configuracion_sistema ───────────────────────────────────────────────
create policy "configuracion: todos la leen"
  on public.configuracion_sistema for select to anon, authenticated
  using (true);

create policy "configuracion: solo admin la cambia"
  on public.configuracion_sistema for update to authenticated
  using ((select private.es_admin()))
  with check ((select private.es_admin()));

-- ── Alta automática al registrarse en Supabase Auth ─────────────────────
-- Crea perfil (siempre rol 'cliente': el rol nunca se toma de lo que envía
-- la app), las 4 áreas de fábrica y los recordatorios por defecto.
-- Rechaza el registro si el administrador lo cerró.
create function private.al_crear_usuario()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  v_perfil text := coalesce(new.raw_user_meta_data ->> 'perfil', 'personal');
  v_nombre text := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'nombre'), ''),
    split_part(new.email, '@', 1)
  );
begin
  if not (select permitir_registro from public.configuracion_sistema where id) then
    raise exception 'El registro de cuentas nuevas está cerrado';
  end if;
  if v_perfil not in ('profesional', 'estudiante', 'personal') then
    v_perfil := 'personal';
  end if;

  insert into public.perfiles (id, nombre, correo, perfil)
  values (new.id, left(v_nombre, 80), lower(new.email), v_perfil);

  insert into public.areas (usuario_id, id, nombre, color_tema, orden) values
    (new.id, 'trabajo',  'Trabajo',  4294212706, 0), -- 0xFFF47C62
    (new.id, 'hogar',    'Hogar',    4294095677, 1), -- 0xFFF2B33D
    (new.id, 'estudio',  'Estudio',  4279992191, 2), -- 0xFF1B7F7F
    (new.id, 'finanzas', 'Finanzas', 4279181880, 3); -- 0xFF0F2238

  insert into public.preferencias_recordatorios (usuario_id, recordatorios)
  values (new.id, '[
    {"id": "resumenManana",  "tipo": "resumenManana",  "minutos": 480,  "activo": true},
    {"id": "antesDeTarea",   "tipo": "antesDeTarea",   "minutos": 15,   "activo": true},
    {"id": "cierreDelDia",   "tipo": "cierreDelDia",   "minutos": 1260, "activo": false},
    {"id": "resumenSemanal", "tipo": "resumenSemanal", "minutos": 540,  "activo": true}
  ]'::jsonb);

  return new;
end $$;

create trigger al_crear_usuario
  after insert on auth.users
  for each row execute function private.al_crear_usuario();

-- Mantener el correo del perfil igual al de Auth si el usuario lo cambia.
create function private.al_cambiar_correo()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  update public.perfiles set correo = lower(new.email) where id = new.id;
  return new;
end $$;

create trigger al_cambiar_correo
  after update of email on auth.users
  for each row when (new.email is distinct from old.email)
  execute function private.al_cambiar_correo();
