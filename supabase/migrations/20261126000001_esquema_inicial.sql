-- Recuerda Más · Fase 1: tablas.
-- Los ids de áreas y tareas los genera la app (texto: 'trabajo', 't1732...'),
-- por eso su clave primaria es (usuario_id, id).

create schema if not exists private;

-- Perfil de cada cuenta de Supabase Auth.
create table public.perfiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  nombre      text not null check (char_length(nombre) between 1 and 80),
  correo      text not null,
  rol         text not null default 'cliente'
              check (rol in ('administrador', 'cliente', 'operador')),
  perfil      text not null default 'personal'
              check (perfil in ('profesional', 'estudiante', 'personal')),
  creado_en   timestamptz not null default now()
);

-- Áreas de vida de cada usuario.
create table public.areas (
  usuario_id  uuid not null references public.perfiles (id) on delete cascade,
  id          text not null check (char_length(id) between 1 and 64),
  nombre      text not null check (char_length(nombre) between 1 and 40),
  color_tema  bigint not null check (color_tema between 0 and 4294967295), -- ARGB
  archivada   boolean not null default false,
  orden       integer not null default 0,
  primary key (usuario_id, id)
);

-- Tareas. Pasos y sesiones de enfoque viven dentro de la tarea como JSON:
--   pasos:    [{"titulo": "...", "hecho": false}]
--   enfoques: [{"fecha": "<ISO fin>", "minutos": 25, "inicio": "<ISO>|null"}]
create table public.tareas (
  usuario_id     uuid not null references public.perfiles (id) on delete cascade,
  id             text not null check (char_length(id) between 1 and 64),
  titulo         text not null check (char_length(titulo) between 1 and 200),
  area_id        text not null,
  fecha          date not null,
  minutos        integer check (minutos between 0 and 1439), -- null = sin hora
  prioridad      text not null default 'media'
                 check (prioridad in ('alta', 'media', 'baja')),
  hecha          boolean not null default false,
  nota           text not null default '',
  pasos          jsonb not null default '[]'::jsonb check (jsonb_typeof(pasos) = 'array'),
  completada_en  timestamptz,
  creada_en      timestamptz not null default now(),
  archivada      boolean not null default false,
  enfoques       jsonb not null default '[]'::jsonb check (jsonb_typeof(enfoques) = 'array'),
  actualizada_en timestamptz not null default now(),
  primary key (usuario_id, id),
  -- Un área con tareas no se puede borrar (hay que archivarla).
  foreign key (usuario_id, area_id)
    references public.areas (usuario_id, id) on delete restrict
);

create index tareas_usuario_fecha_idx on public.tareas (usuario_id, fecha);
create index tareas_usuario_area_idx  on public.tareas (usuario_id, area_id);

-- Avisos y horario sin avisos de cada usuario.
create table public.preferencias_recordatorios (
  usuario_id        uuid primary key references public.perfiles (id) on delete cascade,
  recordatorios     jsonb not null default '[]'::jsonb
                    check (jsonb_typeof(recordatorios) = 'array'),
  sin_avisos_desde  integer not null default 1320 check (sin_avisos_desde between 0 and 1439),
  sin_avisos_hasta  integer not null default 420  check (sin_avisos_hasta between 0 and 1439)
);

-- Parámetros generales (una sola fila).
create table public.configuracion_sistema (
  id                      boolean primary key default true check (id),
  permitir_registro       boolean not null default true,
  sembrar_tareas_ejemplo  boolean not null default true
);
insert into public.configuracion_sistema (id) values (true);

-- Mantener actualizada_en al día.
create function private.tocar_actualizada_en()
returns trigger language plpgsql set search_path = '' as $$
begin
  new.actualizada_en := now();
  return new;
end $$;

create trigger tareas_actualizada_en
  before update on public.tareas
  for each row execute function private.tocar_actualizada_en();
