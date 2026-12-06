-- Recuerda Más: al entrar con Google, el nombre del perfil se toma de la
-- cuenta de Google (full_name / name). Lo demás del alta no cambia.
create or replace function private.al_crear_usuario()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  v_perfil text := coalesce(new.raw_user_meta_data ->> 'perfil', 'personal');
  v_nombre text := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'nombre'), ''),
    nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''),
    nullif(trim(new.raw_user_meta_data ->> 'name'), ''),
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
    (new.id, 'trabajo',  'Trabajo',  4294212706, 0),
    (new.id, 'hogar',    'Hogar',    4294095677, 1),
    (new.id, 'estudio',  'Estudio',  4279992191, 2),
    (new.id, 'finanzas', 'Finanzas', 4279181880, 3);

  insert into public.preferencias_recordatorios (usuario_id, recordatorios)
  values (new.id, '[
    {"id": "resumenManana",  "tipo": "resumenManana",  "minutos": 480,  "activo": true},
    {"id": "antesDeTarea",   "tipo": "antesDeTarea",   "minutos": 15,   "activo": true},
    {"id": "cierreDelDia",   "tipo": "cierreDelDia",   "minutos": 1260, "activo": false},
    {"id": "resumenSemanal", "tipo": "resumenSemanal", "minutos": 540,  "activo": true}
  ]'::jsonb);

  return new;
end $$;
