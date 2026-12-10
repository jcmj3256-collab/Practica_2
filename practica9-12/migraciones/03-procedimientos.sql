CREATE OR REPLACE PROCEDURE sp_registrar_cita_validada(
  p_codigo_mascota INTEGER,
  p_codigo_cita INTEGER,
  p_fecha DATE,
  p_hora TIME,
  p_diagnostico TEXT,
  p_codigo_veterinario INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
  v_existe_mascota BOOLEAN;
BEGIN
  IF p_fecha < CURRENT_DATE THEN
    RAISE EXCEPTION 'Validacion fallida: la fecha de la cita (%) no puede ser anterior a hoy.', p_fecha;
  END IF;

  IF p_diagnostico IS NULL OR btrim(p_diagnostico) = '' THEN
    RAISE EXCEPTION 'Validacion fallida: el diagnostico no puede estar vacio.';
  END IF;

  SELECT EXISTS(SELECT 1 FROM mascota WHERE codigo_mascota = p_codigo_mascota)
  INTO v_existe_mascota;

  IF NOT v_existe_mascota THEN
    RAISE EXCEPTION 'Validacion fallida: la mascota % no existe.', p_codigo_mascota;
  END IF;

  INSERT INTO cita (
    codigo_mascota,
    codigo_cita,
    fecha,
    hora,
    diagnostico,
    codigo_veterinario
  )
  VALUES (
    p_codigo_mascota,
    p_codigo_cita,
    p_fecha,
    p_hora,
    btrim(p_diagnostico),
    p_codigo_veterinario
  );

  UPDATE mascota
  SET activo = TRUE
  WHERE codigo_mascota = p_codigo_mascota;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_recalcular_totales_citas()
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE mascota m
  SET total_citas = COALESCE(sub.cnt, 0)
  FROM (
    SELECT codigo_mascota, COUNT(*)::INTEGER AS cnt
    FROM cita
    GROUP BY codigo_mascota
  ) sub
  WHERE m.codigo_mascota = sub.codigo_mascota;

  UPDATE mascota
  SET total_citas = 0
  WHERE codigo_mascota NOT IN (SELECT DISTINCT codigo_mascota FROM cita);
END;
$$;
