-- ============================================================================
-- AgroLink - Schéma Supabase
-- ============================================================================
-- À exécuter dans l'éditeur SQL Supabase (SQL Editor) après création du projet.
-- ============================================================================

-- 1. TABLE PROFILES (liée à auth.users)
-- ----------------------------------------------------------------------------
-- Note : seuls les producteurs s'authentifient et créent un profil.
-- Les acheteurs consultent le marché en mode invité (pas de compte).
-- Le rôle 'acheteur' est conservé dans la contrainte pour évolution future.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  nom text not null,
  email text,
  telephone text,
  role text not null default 'producteur' check (role in ('producteur','acheteur')),
  adresse text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

drop policy if exists "profiles_select_all" on public.profiles;
create policy "profiles_select_all"
  on public.profiles for select
  using (true);

drop policy if exists "profiles_insert_self" on public.profiles;
create policy "profiles_insert_self"
  on public.profiles for insert
  with check (auth.uid() = id);

drop policy if exists "profiles_update_self" on public.profiles;
create policy "profiles_update_self"
  on public.profiles for update
  using (auth.uid() = id);

-- 2. TABLE ANNONCES
-- ----------------------------------------------------------------------------
create table if not exists public.annonces (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  nom text not null,
  categorie text not null check (categorie in ('fruits','legumes','cereales','tubercules','autre')),
  prix numeric(10,2) not null check (prix > 0),
  stock numeric(10,2) not null check (stock > 0),
  description text default '',
  lieu text not null,
  region text,
  telephone text not null,
  latitude double precision,
  longitude double precision,
  photos text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Migration: ajouter les colonnes photos et region sur bases existantes
alter table public.annonces add column if not exists photos text[] not null default '{}';
alter table public.annonces add column if not exists region text;

create index if not exists annonces_user_id_idx on public.annonces(user_id);
create index if not exists annonces_categorie_idx on public.annonces(categorie);
create index if not exists annonces_region_idx on public.annonces(region);
create index if not exists annonces_created_at_idx on public.annonces(created_at desc);

-- Bucket de stockage pour les photos d'annonces (à créer une seule fois)
-- Lecture publique, écriture réservée aux utilisateurs authentifiés sur leur propre dossier.
insert into storage.buckets (id, name, public)
  values ('annonces-photos', 'annonces-photos', true)
  on conflict (id) do nothing;

drop policy if exists "annonces_photos_read" on storage.objects;
create policy "annonces_photos_read"
  on storage.objects for select
  using (bucket_id = 'annonces-photos');

drop policy if exists "annonces_photos_insert_self" on storage.objects;
create policy "annonces_photos_insert_self"
  on storage.objects for insert
  with check (
    bucket_id = 'annonces-photos'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

drop policy if exists "annonces_photos_delete_self" on storage.objects;
create policy "annonces_photos_delete_self"
  on storage.objects for delete
  using (
    bucket_id = 'annonces-photos'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

alter table public.annonces enable row level security;

drop policy if exists "annonces_select_all" on public.annonces;
create policy "annonces_select_all"
  on public.annonces for select
  using (true);

drop policy if exists "annonces_insert_self" on public.annonces;
create policy "annonces_insert_self"
  on public.annonces for insert
  with check (auth.uid() = user_id);

drop policy if exists "annonces_update_self" on public.annonces;
create policy "annonces_update_self"
  on public.annonces for update
  using (auth.uid() = user_id);

drop policy if exists "annonces_delete_self" on public.annonces;
create policy "annonces_delete_self"
  on public.annonces for delete
  using (auth.uid() = user_id);

-- 3. TABLE DIAGNOSTICS (historique IA)
-- ----------------------------------------------------------------------------
create table if not exists public.diagnostics (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  maladie text not null,
  confiance numeric(5,2) not null,
  image_url text,
  notes text,
  created_at timestamptz not null default now()
);

create index if not exists diagnostics_user_id_idx on public.diagnostics(user_id);

alter table public.diagnostics enable row level security;

drop policy if exists "diagnostics_select_self" on public.diagnostics;
create policy "diagnostics_select_self"
  on public.diagnostics for select
  using (auth.uid() = user_id);

drop policy if exists "diagnostics_insert_self" on public.diagnostics;
create policy "diagnostics_insert_self"
  on public.diagnostics for insert
  with check (auth.uid() = user_id);

-- 4. TRIGGER : créer automatiquement un profil après sign-up
-- ----------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, nom, email, telephone, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'nom', 'Utilisateur'),
    new.email,
    coalesce(new.raw_user_meta_data->>'telephone', ''),
    coalesce(new.raw_user_meta_data->>'role', 'producteur')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
