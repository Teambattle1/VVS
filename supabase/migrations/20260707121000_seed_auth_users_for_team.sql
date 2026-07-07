-- ============================================================
-- Opret rigtige Supabase Auth-konti for teamet.
--
-- Baggrund: de 5 seedede team-medlemmer (20260507120000_single_tenant_seed)
-- fandtes KUN i vvs_users (user_id = null) og loggede ind via et
-- klient-side password-tjek mod vvs_login_candidates-viewet. Efter
-- RLS-hærdningen (20260707120000) kræver al dataadgang en rigtig
-- Supabase Auth-session, så teamet skal have auth-konti.
--
-- Denne migration:
--   * Opretter en auth.users + auth.identities-række for hver aktiv
--     vvs_users med email og uden user_id. Password = demo_password
--     (typisk '1234' — SKAL skiftes til rigtige passwords før drift,
--     fx via Supabase Dashboard → Authentication → Users).
--   * Linker vvs_users.user_id til auth-kontoen, så
--     AuthContext.enrichUserWithProfile og JobsContext-opslag virker.
--
-- Idempotent: springer brugere over der allerede har user_id, og
-- genbruger eksisterende auth-konto hvis emailen allerede findes.
-- Fejl på én bruger stopper ikke de øvrige (raise notice).
-- ============================================================

do $$
declare
  u record;
  auth_id uuid;
begin
  for u in
    select id, name, role, email, coalesce(demo_password, '1234') as pw
    from public.vvs_users
    where email is not null
      and active = true
      and user_id is null
  loop
    begin
      -- Findes der allerede en auth-konto med denne email?
      select id into auth_id
      from auth.users
      where lower(email) = lower(u.email)
      limit 1;

      if auth_id is null then
        auth_id := gen_random_uuid();

        insert into auth.users (
          instance_id, id, aud, role, email, encrypted_password,
          email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
          created_at, updated_at,
          confirmation_token, recovery_token, email_change_token_new, email_change
        ) values (
          '00000000-0000-0000-0000-000000000000',
          auth_id,
          'authenticated',
          'authenticated',
          lower(u.email),
          extensions.crypt(u.pw, extensions.gen_salt('bf')),
          now(),
          '{"provider":"email","providers":["email"]}'::jsonb,
          jsonb_build_object('name', u.name, 'role', u.role),
          now(), now(),
          '', '', '', ''
        );

        insert into auth.identities (
          id, user_id, identity_data, provider, provider_id,
          last_sign_in_at, created_at, updated_at
        ) values (
          gen_random_uuid(),
          auth_id,
          jsonb_build_object('sub', auth_id::text, 'email', lower(u.email), 'email_verified', true),
          'email',
          auth_id::text,
          now(), now(), now()
        );
      end if;

      update public.vvs_users set user_id = auth_id where id = u.id;
      raise notice 'Auth-konto klar for % (%)', u.name, u.email;
    exception when others then
      raise notice 'Kunne ikke oprette auth-bruger for %: %', u.email, sqlerrm;
    end;
  end loop;
end $$;
