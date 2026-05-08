-- ============================================================================
-- Migration : prix signalés par les producteurs + validation automatique
-- ============================================================================
-- À exécuter après schema.sql.
-- ============================================================================

-- 1. TABLE PRIX_OFFICIELS (moyennes hebdomadaires officielles — source OCPV-CI)
-- ----------------------------------------------------------------------------
create table if not exists public.prix_officiels (
  id uuid primary key default gen_random_uuid(),
  produit text not null,
  marche text not null,
  semaine date not null,
  prix_moyen numeric(10,2) not null check (prix_moyen > 0),
  unite text not null default 'FCFA/kg',
  source text not null default 'OCPV-CI',
  created_at timestamptz not null default now(),
  unique (produit, marche, semaine)
);

create index if not exists prix_officiels_produit_idx on public.prix_officiels(produit);
create index if not exists prix_officiels_semaine_idx on public.prix_officiels(semaine desc);

alter table public.prix_officiels enable row level security;

drop policy if exists "prix_officiels_select_all" on public.prix_officiels;
create policy "prix_officiels_select_all"
  on public.prix_officiels for select
  using (true);

-- Insertion réservée au back-office (via service_role, bypass RLS).
-- Aucune policy insert/update/delete côté client.

-- 2. TABLE PRIX_SIGNALES (remontées producteurs)
-- ----------------------------------------------------------------------------
create table if not exists public.prix_signales (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  produit text not null,
  marche text not null,
  lieu text not null,
  prix numeric(10,2) not null check (prix > 0),
  unite text not null default 'FCFA/kg',
  observation text,
  semaine date not null default date_trunc('week', now())::date,
  status text not null default 'en_attente'
    check (status in ('en_attente','valide','ecart')),
  ecart_pct numeric(6,2),
  prix_officiel numeric(10,2),
  created_at timestamptz not null default now()
);

create index if not exists prix_signales_user_id_idx on public.prix_signales(user_id);
create index if not exists prix_signales_produit_idx on public.prix_signales(produit);
create index if not exists prix_signales_semaine_idx on public.prix_signales(semaine desc);

alter table public.prix_signales enable row level security;

drop policy if exists "prix_signales_select_all" on public.prix_signales;
create policy "prix_signales_select_all"
  on public.prix_signales for select
  using (true);

drop policy if exists "prix_signales_insert_self" on public.prix_signales;
create policy "prix_signales_insert_self"
  on public.prix_signales for insert
  with check (auth.uid() = user_id);

-- Pas d'update/delete : les signalements sont immuables une fois soumis.

-- 3. FONCTION DE VALIDATION (comparaison à la moyenne officielle de la semaine)
-- ----------------------------------------------------------------------------
-- Seuil : écart absolu ≤ 15 % → 'valide', sinon 'ecart'.
-- Si aucune moyenne officielle pour (produit, semaine) → 'en_attente'.
create or replace function public.validate_prix_signale()
returns trigger
language plpgsql
as $$
declare
  avg_price numeric(10,2);
  pct numeric(6,2);
begin
  select avg(prix_moyen) into avg_price
    from public.prix_officiels
    where produit = new.produit
      and semaine = new.semaine;

  if avg_price is null then
    new.status := 'en_attente';
    new.ecart_pct := null;
    new.prix_officiel := null;
  else
    pct := round(((new.prix - avg_price) / avg_price) * 100, 2);
    new.prix_officiel := avg_price;
    new.ecart_pct := pct;
    if abs(pct) <= 15 then
      new.status := 'valide';
    else
      new.status := 'ecart';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_validate_prix_signale on public.prix_signales;
create trigger trg_validate_prix_signale
  before insert on public.prix_signales
  for each row execute function public.validate_prix_signale();

-- 4. FONCTION DE RE-VALIDATION (quand une moyenne officielle est ajoutée a posteriori)
-- ----------------------------------------------------------------------------
-- Recalcule le statut des signalements 'en_attente' pour la même semaine/produit.
create or replace function public.recompute_prix_on_official()
returns trigger
language plpgsql
as $$
declare
  pct numeric(6,2);
begin
  update public.prix_signales
     set prix_officiel = new.prix_moyen,
         ecart_pct = round(((prix - new.prix_moyen) / new.prix_moyen) * 100, 2),
         status = case
           when abs(((prix - new.prix_moyen) / new.prix_moyen) * 100) <= 15 then 'valide'
           else 'ecart'
         end
   where produit = new.produit
     and semaine = new.semaine
     and status = 'en_attente';
  return new;
end;
$$;

drop trigger if exists trg_recompute_prix on public.prix_officiels;
create trigger trg_recompute_prix
  after insert on public.prix_officiels
  for each row execute function public.recompute_prix_on_official();
