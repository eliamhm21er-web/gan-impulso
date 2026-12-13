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
- **`.env` visibility discrepancy (recurring theme)**: user's file explorer shows a `.env` in project root containing both variables (values never read/stored), but filesystem checks in the execution sandbox (`ls -la`, `stat`, `find`) show it does not exist on disk, and the compiled bundle contains `undefined` for both variables. Working hypothesis: Bolt's explorer operates on a virtual/UI layer not synced to the build sandbox. Compile-and-inspect-bundle remains the definitive verification method (validated by user).
- **Target Supabase project hostname**: `dcnvrnxsinfuwksitjvo.supabase.co` (independent Supabase project, not Bolt Database). Cannot verify match until variables reach Vite.
- **Database**: PostgreSQL 17.11, 5 migrations tracked in repo. Confirmed objects: `asociados` table (e.g. Elia, `id_empresa=10623`, `estado=activo`); RPCs `buscar_invitador(p_id_empresa)` and `calcular_patrocinador(p_id_invitador)` returning id_interno/id_empresa/nombre (+ nivel/posicion).
- **Strict non-destructive policy**: no creating databases, no Bolt Database, no credential changes, no migrations, no modifications to tables/functions/RLS/config. Verification only unless explicitly asked otherwise.
- **`.gitignore`** contains `node_modules/` and `.env` — `.env` correctly excluded from Git if it ever materializes.

## Open questions & assumptions

- **Blocking issue**: app cannot connect until Vite actually receives env vars. Options: (a) verify in Bolt's explorer whether `.env` is a real project file and force re-save/re-sync to materialize it on disk; (b) connect the Supabase project via Bolt's database panel (Advanced → Connect, requires Pro/Teams plan); (c) user creates the `.env` themselves on disk — key values never to be stored in memory or requested to be shared beyond the file.
- Unknown whether Bolt's `.env` is a virtual artifact of its secret management; unresolved until it materializes in the sandbox.
- Full schema beyond `asociados` and the two RPCs not yet documented; visual design, routing, and component architecture unexplored.