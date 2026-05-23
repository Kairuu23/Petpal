-- PetPal Supabase schema + RLS policies
-- Run this in Supabase SQL editor.

create extension if not exists pgcrypto;

-- ----------
-- Profiles
-- ----------
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text,
  role text not null default 'user' check (role in ('user', 'admin')),
  created_at timestamptz not null default now()
);

create index if not exists profiles_role_idx on public.profiles (role);

-- Automatically create a profile row for each newly registered auth user.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, role)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data ->> 'role', 'user')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

-- ----------
-- Pets
-- ----------
create table if not exists public.pets (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users (id) on delete cascade,
  name text not null,
  age integer not null default 0 check (age >= 0),
  breed text,
  image_path text,
  notes text,
  created_at timestamptz not null default now()
);

create index if not exists pets_owner_id_idx on public.pets (owner_id);

-- ----------
-- Appointments
-- ----------
create table if not exists public.appointments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  pet_id uuid references public.pets (id) on delete set null,
  service text not null check (service in ('vet', 'grooming')),
  clinic text not null,
  date_time timestamptz not null,
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected', 'canceled', 'completed')),
  notes text,
  created_at timestamptz not null default now()
);

create index if not exists appointments_user_id_idx on public.appointments (user_id);
create index if not exists appointments_datetime_idx on public.appointments (date_time);

-- ----------
-- Reminders
-- ----------
create table if not exists public.reminders (
  id bigint generated always as identity primary key,
  owner_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  body text not null,
  scheduled_at timestamptz not null,
  delivered boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists reminders_owner_id_idx on public.reminders (owner_id);
create index if not exists reminders_scheduled_at_idx on public.reminders (scheduled_at);

-- ----------
-- History records
-- ----------
create table if not exists public.history_records (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users (id) on delete cascade,
  type text not null check (type in ('medical', 'grooming')),
  title text not null,
  date_time timestamptz not null,
  notes text,
  created_at timestamptz not null default now()
);

create index if not exists history_records_owner_id_idx on public.history_records (owner_id);
create index if not exists history_records_date_time_idx on public.history_records (date_time);

-- ----------
-- RLS helpers
-- ----------
create or replace function public.is_admin(uid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = uid and p.role = 'admin'
  );
$$;

-- ----------
-- Enable RLS
-- ----------
alter table public.profiles enable row level security;
alter table public.pets enable row level security;
alter table public.appointments enable row level security;
alter table public.reminders enable row level security;
alter table public.history_records enable row level security;

-- ----------
-- Profiles policies
-- ----------
drop policy if exists "profiles_select_own_or_admin" on public.profiles;
create policy "profiles_select_own_or_admin"
on public.profiles
for select
using (auth.uid() = id or public.is_admin(auth.uid()));

drop policy if exists "profiles_update_own_or_admin" on public.profiles;
create policy "profiles_update_own_or_admin"
on public.profiles
for update
using (auth.uid() = id or public.is_admin(auth.uid()))
with check (auth.uid() = id or public.is_admin(auth.uid()));

drop policy if exists "profiles_insert_own_or_admin" on public.profiles;
create policy "profiles_insert_own_or_admin"
on public.profiles
for insert
with check (auth.uid() = id or public.is_admin(auth.uid()));

-- ----------
-- Pets policies
-- ----------
drop policy if exists "pets_select_own_or_admin" on public.pets;
create policy "pets_select_own_or_admin"
on public.pets
for select
using (owner_id = auth.uid() or public.is_admin(auth.uid()));

drop policy if exists "pets_insert_own_or_admin" on public.pets;
create policy "pets_insert_own_or_admin"
on public.pets
for insert
with check (owner_id = auth.uid() or public.is_admin(auth.uid()));

drop policy if exists "pets_update_own_or_admin" on public.pets;
create policy "pets_update_own_or_admin"
on public.pets
for update
using (owner_id = auth.uid() or public.is_admin(auth.uid()))
with check (owner_id = auth.uid() or public.is_admin(auth.uid()));

drop policy if exists "pets_delete_own_or_admin" on public.pets;
create policy "pets_delete_own_or_admin"
on public.pets
for delete
using (owner_id = auth.uid() or public.is_admin(auth.uid()));

-- ----------
-- Appointments policies
-- ----------
drop policy if exists "appointments_select_own_or_admin" on public.appointments;
create policy "appointments_select_own_or_admin"
on public.appointments
for select
using (user_id = auth.uid() or public.is_admin(auth.uid()));

drop policy if exists "appointments_insert_own_or_admin" on public.appointments;
create policy "appointments_insert_own_or_admin"
on public.appointments
for insert
with check (user_id = auth.uid() or public.is_admin(auth.uid()));

drop policy if exists "appointments_update_own_or_admin" on public.appointments;
create policy "appointments_update_own_or_admin"
on public.appointments
for update
using (user_id = auth.uid() or public.is_admin(auth.uid()))
with check (user_id = auth.uid() or public.is_admin(auth.uid()));

drop policy if exists "appointments_delete_own_or_admin" on public.appointments;
create policy "appointments_delete_own_or_admin"
on public.appointments
for delete
using (user_id = auth.uid() or public.is_admin(auth.uid()));

-- ----------
-- Reminders policies
-- ----------
drop policy if exists "reminders_select_own_or_admin" on public.reminders;
create policy "reminders_select_own_or_admin"
on public.reminders
for select
using (owner_id = auth.uid() or public.is_admin(auth.uid()));

drop policy if exists "reminders_insert_own_or_admin" on public.reminders;
create policy "reminders_insert_own_or_admin"
on public.reminders
for insert
with check (owner_id = auth.uid() or public.is_admin(auth.uid()));

drop policy if exists "reminders_update_own_or_admin" on public.reminders;
create policy "reminders_update_own_or_admin"
on public.reminders
for update
using (owner_id = auth.uid() or public.is_admin(auth.uid()))
with check (owner_id = auth.uid() or public.is_admin(auth.uid()));

drop policy if exists "reminders_delete_own_or_admin" on public.reminders;
create policy "reminders_delete_own_or_admin"
on public.reminders
for delete
using (owner_id = auth.uid() or public.is_admin(auth.uid()));

-- ----------
-- History policies
-- ----------
drop policy if exists "history_select_own_or_admin" on public.history_records;
create policy "history_select_own_or_admin"
on public.history_records
for select
using (owner_id = auth.uid() or public.is_admin(auth.uid()));

drop policy if exists "history_insert_own_or_admin" on public.history_records;
create policy "history_insert_own_or_admin"
on public.history_records
for insert
with check (owner_id = auth.uid() or public.is_admin(auth.uid()));

drop policy if exists "history_update_own_or_admin" on public.history_records;
create policy "history_update_own_or_admin"
on public.history_records
for update
using (owner_id = auth.uid() or public.is_admin(auth.uid()))
with check (owner_id = auth.uid() or public.is_admin(auth.uid()));

drop policy if exists "history_delete_own_or_admin" on public.history_records;
create policy "history_delete_own_or_admin"
on public.history_records
for delete
using (owner_id = auth.uid() or public.is_admin(auth.uid()));
