ALTER TABLE mascota ADD COLUMN IF NOT EXISTS total_citas INTEGER NOT NULL DEFAULT 0;

UPDATE mascota m
SET total_citas = sub.cnt
FROM (
  SELECT codigo_mascota, COUNT(*)::INTEGER AS cnt
  FROM cita
  GROUP BY codigo_mascota
) sub
WHERE m.codigo_mascota = sub.codigo_mascota;

CREATE TABLE IF NOT EXISTS auditoria_clinica (
  id_auditoria SERIAL PRIMARY KEY,
  tabla_afectada TEXT NOT NULL,
  operacion TEXT NOT NULL,
  registro_id TEXT NOT NULL,
  usuario_bd TEXT NOT NULL DEFAULT current_user,
  fecha_evento TIMESTAMPTZ NOT NULL DEFAULT now(),
  detalle TEXT
);

CREATE OR REPLACE FUNCTION fn_validar_cita_before()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.fecha < CURRENT_DATE THEN
    RAISE EXCEPTION 'Regla de negocio: no se puede registrar una cita en una fecha pasada (%).', NEW.fecha;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_validar_cita_before ON cita;
CREATE TRIGGER trg_validar_cita_before
BEFORE INSERT OR UPDATE ON cita
FOR EACH ROW
EXECUTE FUNCTION fn_validar_cita_before();

CREATE OR REPLACE FUNCTION fn_auditar_mascota_after()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_OP = 'UPDATE' THEN
    INSERT INTO auditoria_clinica (tabla_afectada, operacion, registro_id, detalle)
    VALUES (
      'mascota',
      'UPDATE',
      OLD.codigo_mascota::TEXT,
      format('edad: %s -> %s, activo: %s -> %s', OLD.edad, NEW.edad, OLD.activo, NEW.activo)
    );
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    INSERT INTO auditoria_clinica (tabla_afectada, operacion, registro_id, detalle)
    VALUES (
      'mascota',
      'DELETE',
      OLD.codigo_mascota::TEXT,
      format('eliminada mascota %s (%s)', OLD.nombre, OLD.especie)
    );
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_auditar_mascota_after ON mascota;
CREATE TRIGGER trg_auditar_mascota_after
AFTER UPDATE OR DELETE ON mascota
FOR EACH ROW
EXECUTE FUNCTION fn_auditar_mascota_after();

CREATE OR REPLACE FUNCTION fn_mantener_total_citas()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    UPDATE mascota
    SET total_citas = total_citas + 1
    WHERE codigo_mascota = NEW.codigo_mascota;
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    UPDATE mascota
    SET total_citas = GREATEST(total_citas - 1, 0)
    WHERE codigo_mascota = OLD.codigo_mascota;
    RETURN OLD;
  ELSIF TG_OP = 'UPDATE' THEN
    IF NEW.codigo_mascota IS DISTINCT FROM OLD.codigo_mascota THEN
      UPDATE mascota
      SET total_citas = GREATEST(total_citas - 1, 0)
      WHERE codigo_mascota = OLD.codigo_mascota;

      UPDATE mascota
      SET total_citas = total_citas + 1
      WHERE codigo_mascota = NEW.codigo_mascota;
    END IF;
    RETURN NEW;
  END IF;
  RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_mantener_total_citas ON cita;
CREATE TRIGGER trg_mantener_total_citas
AFTER INSERT OR UPDATE OR DELETE ON cita
FOR EACH ROW
EXECUTE FUNCTION fn_mantener_total_citas();
