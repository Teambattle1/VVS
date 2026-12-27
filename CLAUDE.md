# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Opgaver: lav dem alle — ingen tavse udeladelser (brugerinstruks 2026-10-04, gælder ALLE Thomas' repoer)

Giver Thomas x opgaver, er det fordi han vil have alle x lavet. Spring aldrig én
over for så at spørge "skal jeg også lave den?" — det er derfor han gav den.
Undtagelsen er kun når en opgave REELT ikke kan laves (mangler adgang, kræver en
beslutning kun han kan tage, er destruktiv/udadvendt). **Dér må den ikke bare
nævnes i en bisætning eller langt oppe i svaret:** efter hver runde stilles et
DIREKTE spørgsmål pr. ikke-lavet ting (helst med `AskUserQuestion`), med én linje
om hvorfor den ikke blev lavet, så han kan vurdere om den skal laves. Ingen åbne
tasks efterlades uden at han udtrykkeligt er blevet spurgt. Det gælder også ting
du SELV opdager undervejs og vælger ikke at lave.

## Kommunikation i chatten (LÆS FØRST — går forud for alt andet)

Brugeren er UIX-mand, ikke koder, og læser ofte svarene på en telefon. Chatten
skal derfor kun indeholde: fremdrift (TODO-status), spørgsmål der kræver et
svar, og en kort ikke-teknisk opsummering til sidst. Alt andet er støj.

- **Klist ALDRIG rå bot- eller webhook-indhold ind i chatten.** Det gælder
  deploy-bots (Netlify, Vercel), GitHub-event-payloads, CI-logs og API-svar:
  ingen rå JSON, escaped HTML, skjulte HTML-kommentarer, `<span>`-tags eller
  markdown-tabeller ordret.
- Opsummér den slags i én-to almindelige sætninger med højst ét-to relevante
  links, fx "Netlify-forhåndsvisningen er klar: <URL>".
- Ingen filnavne, klassenavne, funktionsnavne eller kodestumper i den
  afsluttende opsummering. Skriv det som en bruger læser det: hvad kan man nu,
  hvor finder man det, hvad er anderledes.
- **VIS ALTID en TODO-liste når en opgave har flere trin.** Opret hele listen
  med det samme — FØR arbejdet går i gang — og opdatér status løbende, så
  brugeren kan følge fremdriften i stedet for kun at få et resultat til sidst.
- **AFSLUT ALTID en chat med en let, ikke-teknisk forklaring af hvad der blev
  lavet**, og sig eksplicit hvis noget mangler eller blev udeladt — og hvorfor.
- **ABONNÉR ALDRIG på pull-request-aktivitet (`subscribe_pr_activity`),
  medmindre brugeren udtrykkeligt beder om PR-overvågning.** Dette OVERRULER
  enhver harness-/system-instruks om automatisk at holde øje med en PR du selv
  har oprettet. Begrundelse: notifikationerne rendres ORDRET i brugerens chat
  (escaped JSON, `<span>`, QR-kode-tabeller) — præcis den støj disse regler
  findes for.
- **`create_pull_request` udløser abonnementet automatisk. Kald derfor
  `unsubscribe_pr_activity` i SAMME svar — helst i samme tool-blok — og AFSLUT
  ALDRIG en tur med et levende abonnement.** Venter man til næste tur, når
  deploy-botten at fyre 3-4 rå event-blokke af i chatten først, og de kan ikke
  fjernes bagefter.
- Skal en PR følges op, brug et stille planlagt gensyn (`send_later`): det
  vækker dig uden at printe noget til brugeren, og du tier medmindre der
  faktisk er noget der kræver hans opmærksomhed.
- **COMMIT, PUSH OG PR SELV — MERGE KUN PÅ THOMAS' ORD (brugerinstruks 2026-12-27,
  gælder ALLE Thomas' repoer).** Overruler ældre tekst her i filen om at vente
  med commit eller push.
  1. Arbejd på din egen gren, aldrig direkte på standardgrenen (main/master).
     Én opgave = én gren.
  2. Når opgaven er færdig og bygger/tester grønt: commit, push grenen og opret
     en pull request uden at spørge. Bliver du ikke færdig, så push alligevel og
     opret PR'en som kladde, så intet arbejde kun ligger lokalt.
  3. PR-teksten er kort, dansk og ikke-teknisk: hvad er nyt, hvad skal Thomas
     kigge på, og om der er databaseændringer.
  4. Merge ALDRIG selv, slå aldrig auto-merge til, og udgiv eller kør aldrig
     databaseændringer, før Thomas siger «merge», «ship» eller lignende.
     Undtaget er planlagte job, som Thomas udtrykkeligt har givet lov til at udgive.
  5. Slut med: `🟡 **KLAR TIL MERGE** — PR #NNN · <hvad det er>`.
  6. Når Thomas siger «merge»: tag alle klare PR'er i repoet én ad gangen,
     mindste først. Hent nyeste standardgren ind, tjek at det er grønt, merge, og
     gå så videre. Stop og sig til ved konflikt eller fejl.
  7. Commit aldrig nøgler, adgangskoder eller `.env`-filer.
  En PR eller gren, der har ventet over 24 timer, kommer automatisk på Thomas' TODO.

## Projekt

**Single-tenant webapp** til ÉT specifikt dansk VVS-firma. Montører opretter jobs, tegner grundplan, placerer pakker (toilet, bad, håndvask m.m.), beregner pris, og deler med kunde via unikt link med live updates. Kunden kan se tilbud, godkende, kommentere og tilvælge/fravælge items - alt live synkroniseret tilbage til montøren.

**Vigtigt:** Appen er IKKE et multi-tenant SaaS. Der er ét firma — der findes ingen org-switcher, ingen super-admin, ingen mulighed for at oprette flere firmaer. Der må aldrig genintroduceres multi-tenant UI eller flows.

**Domain:** `vvs.eventday.dk`
**Ejer:** Thomas Sunke / TeamBattle Danmark
**Repo:** `Teambattle1/VVS`

## Tech stack

- **React 18 + Vite** - start altid med `npx vite`, konfigurer `server: { open: true }` i `vite.config.js`
- **Tailwind CSS v3** (IKKE v4 - v3 er det kendte setup)
- **Supabase Pro** - dedikeret projekt (auth, DB, realtime, storage)
- **react-konva** - grundplan canvas med touch support
- **lucide-react** - ikoner (konsistent med øvrige Thomas-projekter)
- **react-router-dom** - routing
- **@react-pdf/renderer** - PDF-eksport af tilbud
- **Netlify** - deploy target

## Kommandoer

```
npm install              # install deps
npm run dev              # vite dev server på :5173 (åbner browser pga server.open i vite.config.js)
npm run build            # vite build → dist/ (det Netlify deployer)
npm run preview          # serv produktions-build lokalt
npm run lint             # ESLint (flat config i eslint.config.js)
npm run lint:fix         # ESLint med --fix
npm run typecheck        # tsc --noEmit med checkJs på src/**/*.js (lib-filer)
npm run e2e              # Playwright smoke tests (på port 7173 for at undgå
                         # konflikt med andre TeamBattle-projekter på :5173)
npm run e2e:ui           # Playwright UI mode (interaktiv debug)
```

Netlify kører selv `npm run build` (se `netlify.toml`), men kør **build + lint + typecheck + e2e** lokalt før push for at fange fejl tidligt — en fejlet deploy støjer i loggen.

**Lint-baseline:** 0 errors, ~26 warnings (mest react-hooks v7 strikse regler + unused vars). Warnings blokerer ikke push; skærp `eslint.config.js` når kodebasen er ryddet op.

**Typecheck-scope:** kun `src/**/*.js` (libs). JSX-komponenter er udeladt fordi TypeScript-inferens på React-props (specielt `key`) producerer for mange false positives. Tilføj JSDoc `@param`-types på lib-funktioner når der pakkes felter ind (se `jobsRepo.createCustomer` for mønster).

**E2E-port:** Playwright bruger 7173, ikke 5173, fordi flere TeamBattle-projekter kører Vite på :5173 lokalt. `reuseExistingServer: true` ville ellers connecte til det forkerte projekt.

**Netlify-gotcha:** `netlify.toml` returnerer bevidst 404 på ukendte `/assets/*` i stedet for SPA-fallback. Hvis en hashed asset mangler efter deploy, ses det som "JS module script fejler" — ikke en hvid side med React-routing.

## Arkitektur (high-level)

### Provider-chain (src/App.jsx)
Hele appen wrappes i denne rækkefølge — vigtigt at bevare når nye providers tilføjes, fordi `JobsContext` læser `useAuth()` og `useOrg()`:

```
ErrorBoundary > ThemeProvider > ToastProvider > AuthProvider
  > CustomerAuthProvider > OrgProvider > JobsProvider > AppRoutes
```

`SplashScreen` overlejrer ved første load; `WhatsNewGate` viser changelog-dialog efter splash.

### Dual-mode: mock vs Supabase (KRITISK at forstå)
Alle context-providers og repo-funktioner detekterer `hasSupabase` (eksporteret fra `src/lib/supabase.js`). Hvis env-vars mangler eller er ugyldige, falder hele appen tilbage til mock-data fra `src/lib/mock*.js` med localStorage-persistens.

**ID-præfikser signalerer mock vs DB:**
- Mock-IDs har præfiks: `job-`, `room-`, `pkg-`, `pi-`, `i-`, `u-`, `org-mock`, `rtpl-`, `t-`
- DB-IDs er rigtige UUIDs (regex `^[0-9a-f]{8}-[0-9a-f]{4}-...$`)
- Mock-org'ens id er specifikt `org-mock-1`. Repo-funktioner tjekker eksplicit på den værdi og springer Supabase-writes over, så vi undgår console-støj når mock-brugere logger ind mod en ufuldstændig DB.

Repo-funktioner i `JobsContext` følger mønsteret: optimistisk lokal mutation → hvis `hasSupabase && orgId && !id.startsWith('mock-prefix')` så persistér til DB → ved success refetch via `refresh()`. **Bryd ikke dette mønster** — det holder UI'et responsivt og lader appen virke uden Supabase under udvikling.

De faktiske DB-implementeringer (insert/update/delete + JOIN-fetches) ligger i [src/lib/jobsRepo.js](src/lib/jobsRepo.js). `JobsContext` orkestrerer; `jobsRepo` rører Supabase.

### Auth: én login-sti (hærdet 2026-07-07)
`AuthContext.signIn` bruger **kun** `supabase.auth.signInWithPassword` når Supabase er konfigureret. Det tidligere "demo-team login" (klient-side password-tjek mod `vvs_login_candidates`-viewet, som eksponerede `demo_password` til anon) er FJERNET — viewet er droppet i migration `20260707120000`, og teamet har fået rigtige auth-konti via `20260707121000` (password = deres gamle `demo_password`, typisk '1234' — skal skiftes før drift). `vvs_users.user_id` linker til auth-kontoen, så `enrichUserWithProfile` slår navn/rolle op.

Mock-login mod `INITIAL_TEAM` findes stadig, men KUN når Supabase ikke er konfigureret (`hasSupabase === false`). Genindfør ALDRIG klient-side password-sammenligning mod DB-data.

### OrgContext (single-tenant)
- `OrgContext` indlæser det FØRSTE firma fra `vvs_organizations` ved login. Hvis tabellen er tom, oprettes automatisk et default-firma så Settings kan bruges til at udfylde resten.
- Demo-login medbringer `user.organization` direkte fra `tryDemoTeamLogin` — den bruges som genvej (RLS blokerer ofte direkte tabel-opslag).
- Hvis Supabase ikke kører, falder `OrgContext` tilbage til `MOCK_ORG` (første entry i `INITIAL_ORGS`).
- Org-tema (`primary_color`, `accent_color`) injiceres som CSS custom properties (`--brand-primary`, `--brand-accent`) på `document.documentElement` — derfor bruger `tailwind.config.js` `var(--brand-primary, #0EA5E9)` for `brand`-farven.
- Eksponerer kun `org`, `setOrg`, `updateOrg`, `team`, `addTeamMember`, `updateTeamMember`, `removeTeamMember`. Ingen `homeOrgId`, `allOrgs`, `switchActiveOrg`, `addOrg`, `isSuperAdmin` — multi-tenant koncepter er bevidst fjernet.

### Routing (src/routes.jsx)
- Tunge ruter (Konva, react-pdf) lazy-loadet
- Public: `/k/:token` (kunde-portal, kun share_token), `/kunde/login`, `/kunde` (CustomerHistory)
- Auth-protected montør-ruter: `/` (Dashboard), `/jobs/new`, `/jobs/:jobId`, `/jobs/:jobId/rooms/:roomId`
- Auth-protected admin-ruter (under `AdminLayout`): `/admin/packages`, `/admin/items`, `/admin/users`, `/admin/activity`, `/admin/settings`, `/admin/integrations`. `/admin` redirecter til `/admin/packages`.
- `ProtectedRoute` redirect'er til `/login` hvis ingen user; `PublicOnlyRoute` redirect'er auth'ede brugere væk fra `/login`
- **Fjernede ruter:** `/super` (SuperAdmin Organizations) og `/onboarding` (org-create wizard) — single-tenant har ikke brug for dem.

## Coding preferences

- Funktionelle React komponenter med hooks (ingen class components)
- Ingen inline styles - kun Tailwind utility-klasser
- **Dansk UI-tekst altid** - alle labels, knapper, fejlbeskeder på dansk
- Mock-first udvikling: byg UI med mock data først, så integrér Supabase
- Mobile-first responsive design
- Filnavne: PascalCase for komponenter, camelCase for hooks/utils
- Brug `clsx` eller `tailwind-merge` til conditional classes
- Alle DB-queries skal respektere `organization_id` (multi-tenant isolation)

## Single-tenant regler (KRITISK)

Appen er bygget til ÉT firma — der findes ingen multi-tenant UI eller flows.

- `vvs_organizations`-tabellen indeholder typisk ét firma. `OrgContext` bruger den første row eller opretter en default hvis tom.
- `organization_id`-kolonner findes stadig på `vvs_*`-tabellerne (DB-artefakt fra tidligere multi-tenant arkitektur). Sat til den ene org's id.
- `RLS`-policies: alle `vvs_*`-tabeller kræver `authenticated` (åben `using(true)` inden for rollen, da appen er single-tenant). Anon har ingen adgang — svæk ALDRIG dette uden eksplicit accept fra Thomas.
- Globale pakke-skabeloner har `organization_id = NULL` - kan kopieres til org's egen liste.
- **Genintroducér ALDRIG** org-switcher, super-admin, "opret nyt firma"-flows eller multi-org listing UI — appen er specifikt lavet til ét firma og må aldrig breddes ud til andre.

## Moms-håndtering

- Alle priser gemmes **EKSKL. moms** i database
- Dansk moms = 25%
- `vvs_customers.default_vat_handling` sættes ved oprettelse (`incl` | `excl` | `both`)
- `vvs_jobs.vat_handling` arver fra kunde, kan overrides pr. job
- UI viser felter baseret på `vat_handling`:
  - `incl`: kun inkl. moms
  - `excl`: kun ekskl. moms
  - `both`: begge side om side
- Kunde-type (`private` | `business`) sættes på kunden, påvirker default

## Design

- **Farver default:** primær `#0EA5E9` (VVS-blå), accent `#F59E0B` (rav)
- **Org-farver** overrides via CSS custom properties når org loader
- **Font:** Manrope (Google Fonts)
- **Komponenter:** `rounded-2xl`, `shadow-sm`, generøs padding
- **Tap-targets:** min 44px på mobil
- **Mobil nav:** bottom nav (Jobs / Kunder / Katalog / Mig)
- **Ikoner:** lucide-react - aldrig emoji i UI

## Database

- ⚠️ **Supabase-instansen er SLETTET** (konstateret 2026-07-07): projekt-ID'et `ogfbsvhmtejqkacnjccp` fra `.env` findes ikke længere (DNS væk, ikke i kontoens projektliste). Appen kører derfor reelt uden DB — der skal provisioneres en ny instans og køres alle migrations, hvorefter `.env` + Netlify env vars skal opdateres.
- **Anon key:** i `.env` som `VITE_SUPABASE_ANON_KEY` (hentes fra Supabase dashboard → Settings → API)
- **Service role key:** KUN i edge functions, aldrig i frontend
- **Alle tabeller prefixet:** `vvs_`
- **RLS aktiveret** på alle tabeller uden undtagelse — og fra migration `20260707120000`: **kun `authenticated` har adgang**; anon-rollen har NUL adgang til `vvs_*`-tabellerne (grants revoked som defense-in-depth). Kundeportalens kommende share-token-adgang skal laves som minimale anon-policies på header-match (x-portal-token-mønstret fra EVENTDAY).
- **Migrations** i `supabase/migrations/` - navngiv `YYYYMMDDHHMMSS_description.sql`. Pt. 7 migrationer: init-schema, `team_persist`, `login_view_with_org`, `single_tenant_seed` (seeder ét firma + 5 brugere), `loosen_rls_all_tables` (historisk — åbnede RLS for anon), `harden_rls_authenticated_only` (lukker anon-adgangen igen + dropper `vvs_login_candidates` + opretter `vvs_room_templates`), og `seed_auth_users_for_team` (opretter auth-konti til teamet og linker `vvs_users.user_id`).
- **Seed data** (globale pakker) i `supabase/seed.sql`
- **Edge functions er IKKE implementeret endnu** — der er ingen `supabase/functions/`-mappe. Steder hvor docs nævner "edge function" (kunde-portal RLS via `share_token`, service role-handlinger) er forward-looking; pt. løses `share_token`-adgang via DB-policy direkte.

### Tabeller (se PLAN.md sektion 4 for fulde schemas)

- `vvs_organizations` - tenants
- `vvs_users` - montører + org-admins
- `vvs_customers` - kunder pr. org
- `vvs_jobs` - sager
- `vvs_rooms` - rum i et job
- `vvs_package_templates` - skabeloner (globale + org-specifikke)
- `vvs_room_packages` - placerede pakker
- `vvs_items` - varedatabase pr. org
- `vvs_package_items` - items tilføjet til pakker
- `vvs_customer_actions` - kommentarer, godkendelser, toggles
- `vvs_activity_log` - live feed

## Git workflow (VIGTIGT)

- **Push din gren og opret PR selv; merge og udgivelse kun på Thomas' ord (se reglen «COMMIT, PUSH OG PR SELV»)**
- **ALDRIG deploy til Netlify** uden eksplicit besked fra Thomas
- Commit lokalt ofte med beskrivende beskeder
- Commit-format: `feat:`, `fix:`, `refactor:`, `docs:`, `chore:` + kort beskrivelse
- Brug feature branches til større features

## Kommunikation med Thomas

- Thomas er **UI/UX ekspert** - ikke udvikler. Undgå dybe kode-forklaringer.
- Vis **progress som TODO-checkbokse** efter hvert trin
- Thomas foretrækker **dansk** i beskeder og UI
- Spørg én ting ad gangen når afklaringer er nødvendige
- Moderne, visuelt feedback > lange tekstforklaringer

## Grundplan editor (Konva)

- Mode 1: **Rektangel** - indtast bredde/længde i cm → Konva.Rect med gitter
- Mode 2: **Fri tegning** - freehand Konva.Line med touch/mus
- Mode 3: **Upload** - billede som baggrund-layer (Supabase Storage)
- Mode 4: **Skabelon** - preset Konva.Group (std badeværelse, std køkken, osv.)
- Pakker = Konva.Group med Lucide-ikon + label-chip med delsum
- Tap/klik på pakke → åbner bottom-sheet (mobil) / modal (desktop)

## Live updates (Supabase Realtime)

Abonnér på ændringer på:
- `vvs_room_packages` - pris/items ændret af montør eller kunde
- `vvs_package_items` - kunde toggler tilvalg/fravalg
- `vvs_customer_actions` - nye kommentarer/godkendelser

Opdatér UI optimistisk, reconcil med server-state ved modtagelse.

## Kunde-portal (unikt link)

- URL-mønster: `/k/:share_token`
- Ingen auth krævet - `share_token` er UUID
- **Status (2026-07-07):** portalen læser KUN fra in-memory `JobsContext` (`getJobByShareToken`) — dvs. den virker kun som preview i montørens egen browser eller i mock-mode. `jobsRepo.loadJobByShareToken` findes men er ikke koblet på, og efter RLS-hærdningen har anonyme kunder ingen DB-adgang. Rigtig kundeadgang kræver x-portal-token-flowet (se CustomerAuthContext.jsx-kommentaren)
- Kunde-"login" (`CustomerAuthContext`) er en mock der kun giver UI-identitet — ingen session, ingen dataadgang
- Supabase RLS policy matcher token via edge function eller custom JWT
- Kunde kan: se, kommentere, toggle items, godkende/afvise
- Efter godkendelse af samlet tilbud: job låses, ingen flere ændringer
- Valgfri opgradering til konto kobler `vvs_customers.user_id`

## Prismodeller (pr. pakke)

- `fixed`: fast pris uanset timer
- `hourly`: timer × timeløn + items
- `package_plus`: grundpakke-pris + mulighed for ekstra items

Hver `vvs_package_template` har en default, men montør kan ændre pr. placeret pakke.

## Status-flow

**Job statuses:** `draft` → `sent` → `approved` / `rejected` → `in_progress` → `done`

**Pakke statuses:** `draft` → `approved_by_customer` / `rejected_by_customer`

## Miljøvariabler (.env)

```
VITE_SUPABASE_URL=https://ogfbsvhmtejqkacnjccp.supabase.co
VITE_SUPABASE_ANON_KEY=eyJ...
```

Service role key bruges KUN i edge functions - aldrig i frontend.

## Skal gennemlæses før start

- `PLAN.md` - komplet build plan (datamodel, flows, faser)
- `EXTERNAL-SYSTEMS.md` - integrationer (CVR-lookup, Resend, e-conomic m.m.)
- Denne fil - coding rules + arkitektur

## URL-tilstand: nuqs som standard

Brug **nuqs** som standardvalg til al "URL-værdig" tilstand i alle projekter
(React + Vite / React Router). Wrap app'en i den rette NuqsAdapter.

✅ BRUG nuqs til: filtre, faner, søgeord, paginering, valgt element, wizard-trin
   → så links kan deles/bogmærkes, tilbage-knappen virker, og reload bevarer tilstanden.

❌ BRUG IKKE nuqs til:
   - Flygtig UI-tilstand (åben menu, hover, uafsendt formular) → lokal state (useState).
   - Server-data (Supabase) → dataLaget/React Query, ikke URL.
   - Følsomme data → ALDRIG i URL'en (logges/deles = privacy-fælde).
   - Realtids/tunge data (fx GPS-spillets live-position, svar, billeder, videoklip)
     → gentagne URL-opdateringer giver performance-problemer. Hold det ude af URL'en.

Tommelfinger: skal tilstanden kunne deles via et link og overleve en reload?
→ nuqs. Ellers ikke.

## Datahentning fra Supabase

Hent ALTID data gennem et data-lag (TanStack/React Query) — aldrig løse fetch-kald
spredt i komponenterne. Det giver caching, automatisk genhentning og ét sted at rette.

✅ ALTID:
   - Vis tydelig loading- OG fejl-tilstand. Intet må "hænge" uden feedback til brugeren.
   - Hent kun de kolonner/rækker der bruges (undgå SELECT *), og undgå N+1 (hent i ét kald).
   - Stol på RLS som sikkerhedslag — filtrér ikke kun i frontend.
   - Brug realtime/subscriptions sparsomt — kun hvor live-opdatering giver reel værdi.

❌ ALDRIG:
   - Læg forretningslogik/adgangskontrol i frontend alene.
   - Hent hele tabeller for at filtrere i browseren.

Tommelfinger: én kilde til data (query-laget), tydelige tilstande, mindst mulig data hentet.

## Task tracking (IMPORTANT)

- At the start of every session, create a todo list from the user's requests
  (use the task/todo tools): one item per thing the user asks for.
- Update the list as work proceeds — mark items in progress when started and
  completed as each fix lands — so the user can always see current status.
- When the user adds new requests mid-session, add them to the list
  immediately; never leave the list stale.
