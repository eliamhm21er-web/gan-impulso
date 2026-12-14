# Project memory

## Product intent & audience

- **GAN.Impulso**: network/MLM-style application for managing associates (asociados) and sponsor relationships (invitador → patrocinador).
- Core domain: binary-tree positioning where each associate has a sponsor, a level, and a position under their parent.

## Brand personality & voice

- User communicates in Spanish; expects diagnostics in Spanish with clear, numbered pass/fail conclusions.
- Values: precision, explicit non-destructive verification, clear separation between diagnosis and action.

## Visual design & UX direction

- No UI/visual direction inferred yet.

## Decisions, constraints & rationale

- **Stack**: Vite + React; Supabase as sole backend (`@supabase/supabase-js`).
- **Single Supabase client**: `src/lib/supabase.ts` reads `VITE_SUPABASE_URL` / `VITE_SUPABASE_ANON_KEY`, creates one client with `persistSession: false`. No hardcoded URLs or second client. Minor cosmetic issue: the missing-env error message mentions `VITE_SUPABASE_PUBLISHABLE_KEY`, but the variables actually read are correct.
- **Target Supabase project hostname**: `dcnvrnxsinfuwksitjvo.supabase.co` (independent Supabase project, not Bolt Database).
- **`.env` saga (recurring blocker)**: Bolt's explorer-layer `.env` is inaccessible from the build sandbox, and a hand-created on-disk `.env` was lost after a sandbox restart. Confirmed twice: bundle contains `undefined` for both variables and lacks the hostname. Resolution path established: user must supply the env vars via the Bolt editor/UI (or connect the Supabase project in Bolt's database panel to auto-generate `.env`). Keys are never stored in memory or shown — only the variable names.
- **Post-fix state**: Vite build no longer emits `undefined` or the missing-env error; bundle contains the URL `dcnvrnxsinfuwksitjvo.supabase.co`, matching the independent Supabase project. Remaining blocker: real anon key still placeholder until user edits the file.
- **Database**: PostgreSQL 17.11, 5 migrations tracked in repo. Confirmed objects: `asociados` table (root row: Elia, `id_empresa=10623`, `estado=activo`, `nivel=0`, `posicion=0`); RPCs `buscar_invitador(p_id_empresa)` and `calcular_patrocinador(p_id_invitador)` returning id_interno/id_empresa/nombre (+ nivel/posicion).
- **RLS verified**: policy `anon_select_asociados` (USING true) allows anon SELECT on `asociados`; DB is alive and reachable via anon role.
- **Strict non-destructive policy**: no creating databases, no Bolt Database, no credential changes, no migrations, no modifications to tables/functions/RLS/config. Verification only unless explicitly asked otherwise.
- **`.gitignore`** contains `node_modules/` and `.env` — `.env` correctly excluded from Git.

## Open questions & assumptions

- Once the user provides the env vars through Bolt's editor/UI, the app should connect fully; verify end-to-end then (bundle contains hostname, client reaches DB, anon SELECT succeeds).
- Unknown whether Bolt's explorer-layer `.env` can ever sync to disk; sandbox-recreated files may not survive restarts — treat user-managed env config as the reliable source.
- Full schema beyond `asociados` and the two RPCs not yet documented; visual design, routing, and component architecture unexplored.