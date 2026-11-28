-- Recuerda Más: fecha y hora límite opcional de cada tarea.
alter table public.tareas add column vence_en timestamptz;
comment on column public.tareas.vence_en is 'Fecha y hora límite opcional. La app avisa 15 min antes y al vencer.';
