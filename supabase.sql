-- Esquema de la app del equipo (horarios + documentos).
-- Se ejecuta una vez en el SQL Editor del proyecto de Supabase.
-- Acceso sin login: la clave pública (anon) puede leer y escribir solo estas tablas y el bucket "documentos".

create table if not exists public.disponibilidad (
  persona     text        not null,
  semana      date        not null,             -- lunes de la semana
  bloqueos    jsonb       not null default '[]', -- horas UTC OCUPADAS (epoch en horas); el resto de la cuadrícula es disponible
  actualizado timestamptz not null default now(),
  primary key (persona, semana)
);

create table if not exists public.documentos (
  id             uuid primary key default gen_random_uuid(),
  creado         timestamptz not null default now(),
  nombre         text not null,
  objetivo       text,
  autor          text,
  archivo        text not null,   -- ruta en el bucket
  archivo_nombre text,
  tamano         bigint
);

-- v2: también enlaces (videos, páginas), quién lo compartió y cuándo
alter table public.documentos alter column archivo drop not null;
alter table public.documentos add column if not exists enlace  text;
alter table public.documentos add column if not exists enviado date;
alter table public.documentos drop constraint if exists documentos_archivo_o_enlace;
alter table public.documentos add constraint documentos_archivo_o_enlace check (archivo is not null or enlace is not null);
-- v3: origen del documento: lo entrega el equipo consultor o lo envía COSAC (SEP)
alter table public.documentos add column if not exists origen text not null default 'equipo';
alter table public.documentos drop constraint if exists documentos_origen_ok;
alter table public.documentos add constraint documentos_origen_ok check (origen in ('equipo','cosac'));

create table if not exists public.comentarios (
  id           uuid primary key default gen_random_uuid(),
  documento_id uuid not null references public.documentos(id) on delete cascade,
  autor        text,
  texto        text not null,
  creado       timestamptz not null default now()
);
create index if not exists comentarios_doc_idx on public.comentarios(documento_id);

alter table public.disponibilidad enable row level security;
alter table public.documentos     enable row level security;
alter table public.comentarios    enable row level security;

grant select, insert, update, delete on public.disponibilidad, public.documentos, public.comentarios to anon, authenticated;

drop policy if exists equipo_todo on public.disponibilidad;
drop policy if exists equipo_todo on public.documentos;
drop policy if exists equipo_todo on public.comentarios;
create policy equipo_todo on public.disponibilidad for all to anon, authenticated using (true) with check (true);
create policy equipo_todo on public.documentos     for all to anon, authenticated using (true) with check (true);
create policy equipo_todo on public.comentarios    for all to anon, authenticated using (true) with check (true);

-- Bucket público de archivos (50 MB por archivo, el máximo del plan gratis)
insert into storage.buckets (id, name, public, file_size_limit)
values ('documentos', 'documentos', true, 52428800)
on conflict (id) do update set public = true, file_size_limit = 52428800;

drop policy if exists equipo_docs_leer   on storage.objects;
drop policy if exists equipo_docs_subir  on storage.objects;
drop policy if exists equipo_docs_borrar on storage.objects;
create policy equipo_docs_leer   on storage.objects for select to anon, authenticated using (bucket_id = 'documentos');
create policy equipo_docs_subir  on storage.objects for insert to anon, authenticated with check (bucket_id = 'documentos');
create policy equipo_docs_borrar on storage.objects for delete to anon, authenticated using (bucket_id = 'documentos');
