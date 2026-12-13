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
- **Single Supabase client**: `src/lib/supabase.ts` reads `VITE_SUPABASE_URL` / `VITE_SUPABASE_ANON_KEY`, throws "Faltan variables de entorno de Supabase" if missing. No hardcoded URLs or second client.
- **`.env` saga resolved (partially)**: Bolt's explorer-layer `.env` is inaccessible from the build sandbox — confirmed absent from disk, Bolt bootstrap, and Bolt's internal git baseline. Resolution: created a real `.env` at project root on disk containing `VITE_SUPABASE_URL` (public project URL) and `VITE_SUPABASE_ANON_KEY` with a placeholder marker. User must paste the real anon key into the file via the editor themselves — key values never stored in memory or shared.
- **Post-fix state**: Vite build no longer emits `undefined` or the missing-env error; bundle contains the URL `dcnvrnxsinfuwksitjvo.supabase.co`, matching the independent Supabase project. Remaining blocker: real anon key still placeholder until user edits the file.
- **Target Supabase project hostname**: `dcnvrnxsinfuwksitjvo.supabase.co` (independent Supabase project, not Bolt Database).
- **Database**: PostgreSQL 17.11, 5 migrations tracked in repo. Confirmed objects: `asociados` table (e.g. Elia, `id_empresa=10623`, `estado=activo`); RPCs `buscar_invitador(p_id_empresa)` and `calcular_patrocinador(p_id_invitador)` returning id_interno/id_empresa/nombre (+ nivel/posicion).
- **Strict non-destructive policy**: no creating databases, no Bolt Database, no credential changes, no migrations, no modifications to tables/functions/RLS/config. Verification only unless explicitly asked otherwise.
- **`.gitignore`** contains `node_modules/` and `.env` — `.env` correctly excluded from Git.

## Open questions & assumptions

- Once the user pastes the real anon key into `.env`, the app should connect fully; verify end-to-end at that point.
- Unknown whether Bolt's explorer-layer `.env` (with the user's original values) can ever be synced to disk; the on-disk `.env` is now the source of truth.
- Full schema beyond `asociados` and the two RPCs not yet documented; visual design, routing, and component architecture unexplored.