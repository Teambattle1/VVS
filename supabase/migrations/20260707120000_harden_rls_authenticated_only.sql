-- ============================================================
-- SIKKERHEDS-HÆRDNING (GENNEMGANG-TODO #17):
-- Luk anon-adgangen til alle vvs_*-tabeller.
--
-- FØR (fra 20260507120000_single_tenant_seed + 20260507130000_loosen_rls):
--   * Alle 10 data-tabeller + vvs_users + vvs_organizations havde
--     policies "for select/insert/update/delete using(true)" UDEN
--     rolle-begrænsning → enhver med den offentlige anon-nøgle kunne
--     læse/skrive/slette AL kundedata (inkl. PII) uden login.
--   * vvs_login_candidates-viewet eksponerede demo_password til anon.
--
-- EFTER:
--   * Samme åbne using(true)-policies, men KUN "to authenticated" —
--     personale logget ind via Supabase Auth har fuld adgang (appen
--     er single-tenant, så org-scoping er ikke nødvendig), anon har
--     INGEN adgang.
--   * vvs_login_candidates droppes helt (login går nu gennem
--     supabase.auth.signInWithPassword — se AuthContext.jsx).
--   * Direkte table-grants til anon revokes som defense-in-depth.
--
-- Kundeportalens fremtidige share-token-adgang (x-portal-token-header,
-- samme mønster som EVENTDAY) tilføjes som separate, minimale
-- anon-policies når portalen kobles på DB — se GENNEMGANG-RLS-PLAN.md.
--
-- Idempotent — kan køres flere gange. Skipper tabeller der ikke
-- findes (vvs_room_templates oprettes nedenfor hvis den mangler).
-- ============================================================

-- 0. vvs_room_templates blev oprindeligt oprettet ad hoc i Studio og
--    findes ikke i nogen migration. Opret den her så migration-kæden
--    er komplet på en frisk instans (skema matcher jobsRepo.js).
create table if not exists public.vvs_room_templates (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid references public.vvs_organizations(id) on delete cascade,
  name text not null,
  room_type text,
  width_cm integer,
  length_cm integer,
  packages jsonb not null default '[]'::jsonb,
  created_by uuid,
  created_at timestamptz not null default now()
);
alter table public.vvs_room_templates enable row level security;

-- 1. Drop ALLE eksisterende policies og opret authenticated-only CRUD
do $$
declare
  t text;
  tables text[] := array[
    'vvs_organizations',
    'vvs_users',
    'vvs_customers',
    'vvs_jobs',
    'vvs_rooms',
    'vvs_room_packages',
    'vvs_package_templates',
    'vvs_items',
    'vvs_package_items',
    'vvs_customer_actions',
    'vvs_activity_log',
    'vvs_room_templates'
  ];
  pol record;
begin
  foreach t in array tables loop
    -- Skip tabeller der (endnu) ikke findes
    continue when to_regclass('public.' || t) is null;

    -- Sørg for at RLS er slået til
    execute format('alter table public.%I enable row level security', t);

    -- Drop alle eksisterende policies på tabellen (inkl. de åbne
    -- *_anon-policies og evt. gamle org-scope-policies fra init)
    for pol in
      select policyname from pg_policies
      where schemaname = 'public' and tablename = t
    loop
      execute format('drop policy if exists %I on public.%I', pol.policyname, t);
    end loop;

    -- Opret 4 policies der KUN gælder authenticated
    execute format('create policy "%s_select_authenticated" on public.%I for select to authenticated using (true)', t, t);
    execute format('create policy "%s_insert_authenticated" on public.%I for insert to authenticated with check (true)', t, t);
    execute format('create policy "%s_update_authenticated" on public.%I for update to authenticated using (true) with check (true)', t, t);
    execute format('create policy "%s_delete_authenticated" on public.%I for delete to authenticated using (true)', t, t);

    -- Defense-in-depth: fjern direkte grants til anon
    execute format('revoke all on public.%I from anon', t);
  end loop;
end $$;

-- 2. Fjern demo_password-eksponeringen: viewet bruges ikke længere
--    (login går gennem Supabase Auth — se 20260707121000-migrationen
--    der opretter auth-konti for teamet).
drop view if exists public.vvs_login_candidates;
