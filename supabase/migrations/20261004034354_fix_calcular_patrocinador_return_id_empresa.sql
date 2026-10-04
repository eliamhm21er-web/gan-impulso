/*
# Fix calcular_patrocinador to return id_empresa, nombre, and correct nivel

1. Changes
- `calcular_patrocinador` now returns id_interno (uuid), id_empresa (text), nombre (text), nivel (int), posicion (int).
- The nivel returned is the NEW associate's level (sponsor's nivel + 1), not the sponsor's level.
- The function no longer requires a second query from the frontend to resolve id_empresa.

2. Algorithm (unchanged 4x∞ BFS)
- BFS from the inviter to find the first associate with < 4 direct children.
- Positions fill left-to-right (1, 2, 3, 4).
- When all 4 positions are full, continue to the next level via BFS.
- The new associate's nivel = sponsor's nivel + 1.
- The new associate's posicion = sponsor's child count + 1.

3. Notes
- No table structure changes.
- No data changes.
- No RLS changes.
- buscar_invitador is NOT modified.
- The function is designed without hardcoding any company name (GANAMEX) or assuming a single-tree system,
  so it remains compatible with the future EMPRESAS → REDES → ÁRBOLES → ASOCIADOS architecture.
*/

DROP FUNCTION IF EXISTS calcular_patrocinador(text);

CREATE FUNCTION calcular_patrocinador(p_id_invitador text)
RETURNS TABLE (
  id_interno uuid,
  id_empresa text,
  nombre text,
  nivel int,
  posicion int
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_current       uuid;
  v_nivel         int;
  v_child_count   int;
  v_next_pos      int;
  v_queue         uuid[] := ARRAY[]::uuid[];
  v_head_idx      int := 1;
  v_child_row     record;
  v_inviter_interno uuid;
  v_sponsor_empresa text;
  v_sponsor_nombre  text;
BEGIN
  -- Resolve the inviter's internal UUID from their id_empresa
  SELECT a.id_interno INTO v_inviter_interno
  FROM asociados a
  WHERE a.id_empresa = p_id_invitador AND a.estado = 'activo'
  LIMIT 1;

  IF v_inviter_interno IS NULL THEN
    RETURN;
  END IF;

  -- Start BFS from the inviter
  v_queue := array_append(v_queue, v_inviter_interno);

  WHILE v_head_idx <= array_length(v_queue, 1) LOOP
    v_current := v_queue[v_head_idx];
    v_head_idx := v_head_idx + 1;

    -- Count direct children of this candidate
    SELECT count(*) INTO v_child_count
    FROM asociados
    WHERE asociados.id_patrocinador = v_current;

    IF v_child_count < 4 THEN
      -- This candidate has room: return their info
      SELECT a.id_empresa, a.nombre, a.nivel
      INTO v_sponsor_empresa, v_sponsor_nombre, v_nivel
      FROM asociados a
      WHERE a.id_interno = v_current
      LIMIT 1;

      v_next_pos := v_child_count + 1;

      RETURN QUERY SELECT
        v_current,
        v_sponsor_empresa,
        v_sponsor_nombre,
        v_nivel + 1,
        v_next_pos;
      RETURN;
    END IF;

    -- No room: enqueue children in BFS order (left to right by posicion)
    FOR v_child_row IN
      SELECT a.id_interno FROM asociados a
      WHERE a.id_patrocinador = v_current
      ORDER BY a.posicion
    LOOP
      v_queue := array_append(v_queue, v_child_row.id_interno);
    END LOOP;
  END LOOP;

  -- Fallback (should not happen in 4x∞)
  SELECT a.id_empresa, a.nombre, a.nivel
  INTO v_sponsor_empresa, v_sponsor_nombre, v_nivel
  FROM asociados a
  WHERE a.id_interno = v_inviter_interno
  LIMIT 1;

  RETURN QUERY SELECT v_inviter_interno, v_sponsor_empresa, v_sponsor_nombre, v_nivel + 1, 1;
END;
$$;
