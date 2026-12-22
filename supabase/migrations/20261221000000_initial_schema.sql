-- Tumbao: initial schema for the pilot.
-- Everyone can read the agenda; only admins can write. There are no end-user accounts.

-- ---------------------------------------------------------------------------
-- Admins
-- ---------------------------------------------------------------------------

-- Users allowed to manage content. Rows are added by hand from the Supabase SQL editor.
create table public.admins (
  user_id uuid primary key references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);

-- No policies on purpose: nobody can read or change this table through the API.
alter table public.admins enable row level security;

-- Runs with the owner's rights so policies can check `admins` even though the table is locked.
create function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.admins where user_id = (select auth.uid())
  );
$$;

-- ---------------------------------------------------------------------------
-- Content tables
-- ---------------------------------------------------------------------------

-- Dance styles (bachata, salsa...). A table, not a fixed list, so new ones are added from the admin.
create table public.styles (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name_es text not null,
  name_en text not null,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

create table public.venues (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  address text,
  zone text,
  municipality text,
  latitude double precision,
  longitude double precision,
  instagram text,
  whatsapp text,
  created_at timestamptz not null default now()
);

-- Academies, teachers and event organizers share one table.
create table public.organizers (
  id uuid primary key default gen_random_uuid(),
  type text not null check (type in ('academy', 'teacher', 'event_organizer')),
  name text not null,
  description_es text,
  description_en text,
  instagram text,
  whatsapp text,
  website text,
  created_at timestamptz not null default now()
);

-- An event is the "template" (what, where, how to get in). Its dates live in `occurrences`.
create table public.events (
  id uuid primary key default gen_random_uuid(),
  organizer_id uuid not null references public.organizers (id) on delete restrict,
  venue_id uuid references public.venues (id) on delete restrict,
  type text not null check (type in ('social', 'class', 'course', 'intensive')),
  title_es text not null,
  title_en text,
  description_es text,
  description_en text,
  level text check (level in ('all', 'beginner', 'intermediate', 'advanced')),
  needs_partner boolean,
  access_type text not null check (access_type in ('free', 'pay_at_door', 'booking')),
  -- Free text because prices come in combos ("$18.000 class + social, $13.000 social only").
  price_note_es text,
  price_note_en text,
  booking_url text,
  whatsapp text,
  -- Paths inside the `flyers` storage bucket: small for lists, large for the detail screen.
  flyer_small_path text,
  flyer_large_path text,
  created_at timestamptz not null default now()
);

-- An event can mix several styles; the substyle is optional ("en línea", "sensual").
create table public.event_styles (
  event_id uuid not null references public.events (id) on delete cascade,
  style_id uuid not null references public.styles (id) on delete restrict,
  substyle text,
  primary key (event_id, style_id)
);

-- Who teaches the event. Avoids listing the same class twice (academy and teacher).
create table public.event_teachers (
  event_id uuid not null references public.events (id) on delete cascade,
  organizer_id uuid not null references public.organizers (id) on delete restrict,
  primary key (event_id, organizer_id)
);

-- One row per concrete date. "What's on today?" is a query on `starts_at`.
create table public.occurrences (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events (id) on delete cascade,
  starts_at timestamptz not null,
  ends_at timestamptz,
  status text not null default 'scheduled' check (status in ('scheduled', 'cancelled', 'moved')),
  note_es text,
  note_en text,
  -- Weekly events often get a new flyer each week; when empty, the event's flyer is used.
  flyer_small_path text,
  flyer_large_path text,
  created_at timestamptz not null default now(),
  check (ends_at is null or ends_at > starts_at)
);

create index occurrences_starts_at_idx on public.occurrences (starts_at);
create index occurrences_event_id_idx on public.occurrences (event_id);
create index events_organizer_id_idx on public.events (organizer_id);
create index events_venue_id_idx on public.events (venue_id);

-- ---------------------------------------------------------------------------
-- Pilot measurement
-- ---------------------------------------------------------------------------

-- One row per phone per day of use. `device_id` is a random id created on the phone, not personal data.
create table public.usage_days (
  device_id uuid not null,
  day date not null,
  created_at timestamptz not null default now(),
  primary key (device_id, day)
);

-- ---------------------------------------------------------------------------
-- Row level security
-- ---------------------------------------------------------------------------

alter table public.styles enable row level security;
alter table public.venues enable row level security;
alter table public.organizers enable row level security;
alter table public.events enable row level security;
alter table public.event_styles enable row level security;
alter table public.event_teachers enable row level security;
alter table public.occurrences enable row level security;
alter table public.usage_days enable row level security;

-- Content: anyone reads, only admins write.
create policy "Anyone can read styles" on public.styles
  for select to anon, authenticated using (true);
create policy "Admins manage styles" on public.styles
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "Anyone can read venues" on public.venues
  for select to anon, authenticated using (true);
create policy "Admins manage venues" on public.venues
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "Anyone can read organizers" on public.organizers
  for select to anon, authenticated using (true);
create policy "Admins manage organizers" on public.organizers
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "Anyone can read events" on public.events
  for select to anon, authenticated using (true);
create policy "Admins manage events" on public.events
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "Anyone can read event styles" on public.event_styles
  for select to anon, authenticated using (true);
create policy "Admins manage event styles" on public.event_styles
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "Anyone can read event teachers" on public.event_teachers
  for select to anon, authenticated using (true);
create policy "Admins manage event teachers" on public.event_teachers
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "Anyone can read occurrences" on public.occurrences
  for select to anon, authenticated using (true);
create policy "Admins manage occurrences" on public.occurrences
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Usage: phones can only add rows; only admins can read them.
-- A second visit on the same day fails with a duplicate-key error, which the app ignores.
create policy "Anyone can record a visit" on public.usage_days
  for insert to anon, authenticated with check (true);
create policy "Admins read usage" on public.usage_days
  for select to authenticated using (public.is_admin());

-- ---------------------------------------------------------------------------
-- Flyer storage
-- ---------------------------------------------------------------------------

-- Public bucket: flyers are served by URL without signing in.
insert into storage.buckets (id, name, public)
values ('flyers', 'flyers', true);

-- Viewing a flyer by its public URL needs no policy; this one lets admins list and replace files.
create policy "Admins read flyers" on storage.objects
  for select to authenticated using (bucket_id = 'flyers' and public.is_admin());
create policy "Admins upload flyers" on storage.objects
  for insert to authenticated with check (bucket_id = 'flyers' and public.is_admin());
create policy "Admins update flyers" on storage.objects
  for update to authenticated
  using (bucket_id = 'flyers' and public.is_admin())
  with check (bucket_id = 'flyers' and public.is_admin());
create policy "Admins delete flyers" on storage.objects
  for delete to authenticated using (bucket_id = 'flyers' and public.is_admin());

-- ---------------------------------------------------------------------------
-- Starting styles
-- ---------------------------------------------------------------------------

insert into public.styles (slug, name_es, name_en, sort_order) values
  ('bachata', 'Bachata', 'Bachata', 1),
  ('salsa', 'Salsa', 'Salsa', 2),
  ('zouk', 'Zouk', 'Zouk', 3),
  ('bachazouk', 'Bachazouk', 'Bachazouk', 4),
  ('porro', 'Porro', 'Porro', 5);
