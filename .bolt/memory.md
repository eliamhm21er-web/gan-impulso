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
- **No `.env` files on disk**; previously assumed Bolt injected env vars at build time — **disproven**: compiling the project showed both variables replaced with `undefined` in the bundle. Vite does NOT currently receive them.
- **Target Supabase project hostname**: `dcnvrnxsinfuwksitjvo.supabase.co` (independent Supabase project, not Bolt Database). Cannot verify match until variables exist.
- **Database**: PostgreSQL 17.11, 5 migrations tracked in repo. Confirmed objects: `asociados` table (e.g. Elia, `id_empresa=10623`, `estado=activo`); RPCs `buscar_invitador(p_id_empresa)` and `calcular_patrocinador(p_id_invitador)` returning id_interno/id_empresa/nombre (+ nivel/posicion).
- **Strict non-destructive policy**: no creating databases, no Bolt Database, no credential changes, no migrations, no modifications to tables/functions/RLS/config. Verification only unless explicitly asked otherwise.
- **Verification method validated by user**: compile the project and inspect the bundle to confirm whether Vite reads env vars (effective when runtime env injection is uncertain).

## Open questions & assumptions

- **Blocking issue**: app cannot connect until env vars are provided. Options presented to user: (a) connect the Supabase project via Bolt's database panel (Advanced → Connect, requires Pro/Teams plan) so Bolt generates `.env`; or (b) user manually creates a `.env` with the URL and anon key (key value never to be stored in memory).
- Unknown whether Bolt env injection worked at some earlier point or never worked; connection status unresolvable until variables exist.
- Full schema beyond `asociados` and the two RPCs not yet documented; visual design, routing, and component architecture unexplored.