# Project memory

## Product intent & audience

- **GAN.Impulso**: network/MLM-style application for managing associates (asociados) and sponsor relationships (invitador → patrocinador).
- Core domain: binary-tree positioning where each associate has a sponsor, a level, and a position under their parent.

## Brand personality & voice

- User communicates in Spanish; technical diagnostics delivered in Spanish with clear pass/fail conclusions.
- Values: precision, explicit non-destructive verification, clear separation between diagnosis and action.

## Visual design & UX direction

- No UI/visual direction inferred yet this turn.

## Decisions, constraints & rationale

- **Stack**: Vite + React; Supabase as sole backend/database (`@supabase/supabase-js`).
- **Single Supabase client**: `src/lib/supabase.ts` reads `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`. No hardcoded URLs, no fallbacks, no second client.
- **No `.env` files on disk** (`.env`, `.env.local`, `.env.production` absent); env vars injected by Bolt into Vite runtime. No `supabase/config.toml`.
- **Database**: PostgreSQL 17.11, db `postgres`, user `postgres`. 5 migrations tracked in repo.
- **Confirmed tables/functions**:
  - `asociados` table (sample row: Elia, `id_empresa=10623`, `estado=activo`).
  - RPC `buscar_invitador(p_id_empresa text)` → `id_interno uuid, id_empresa text, nombre text, estado text`.
  - RPC `calcular_patrocinador(p_id_invitador text)` → `id_interno uuid, id_empresa text, nombre text, nivel int, posicion int`.
- **Strict non-destructive policy**: do not create databases, do not use Bolt Database, do not change credentials, do not run migrations, do not modify tables/functions/relations/RLS. Verification only unless explicitly asked otherwise.
- **Frontend confirmed connected to independent Supabase project**, not Bolt Database.

## Open questions & assumptions

- No `.env` file committed; assumes Bolt will keep injecting `VITE_SUPABASE_URL` / `VITE_SUPABASE_ANON_KEY` at build/runtime. For local dev outside Bolt, a `.env.local` may be needed.
- Visual design, routing, and component architecture not yet explored.
- Full schema beyond `asociados` and the two RPCs not yet documented.