-- Migración 04: Permisos de vista de seguridad (Ej. 2.2) y procedimientos SECURITY DEFINER (Ej. 4.4)

-- Asegurar que los roles existan también en entornos limpios (Docker / GitHub Actions)
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_app') THEN
    CREATE ROLE rol_app NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_consulta') THEN
    CREATE ROLE rol_consulta NOLOGIN;
  END IF;
END $$;

GRANT USAGE ON SCHEMA public TO rol_app, rol_consulta;

-- Ejercicio 2.2: rol_consulta lee la vista sin datos de contacto, pero NO la tabla dueno
GRANT SELECT ON mascota, veterinario, cita, tratamiento TO rol_consulta;
REVOKE SELECT ON dueno FROM rol_consulta;
GRANT SELECT ON vw_duenos_sin_contacto TO rol_consulta;

-- Ejercicio 4.4: el procedimiento se ejecuta con permisos de su dueño (SECURITY DEFINER)
ALTER PROCEDURE sp_registrar_cita_validada(
  INTEGER, INTEGER, DATE, TIME, TEXT, INTEGER
) SECURITY DEFINER;

ALTER PROCEDURE sp_registrar_cita_validada(
  INTEGER, INTEGER, DATE, TIME, TEXT, INTEGER
) SET search_path = public, pg_temp;

-- Retirar escritura directa sobre cita a rol_app y otorgarle EXECUTE sobre el procedimiento
GRANT SELECT ON dueno, mascota, veterinario, cita, tratamiento TO rol_app;
REVOKE INSERT, UPDATE, DELETE ON cita FROM rol_app;
GRANT EXECUTE ON PROCEDURE sp_registrar_cita_validada(
  INTEGER, INTEGER, DATE, TIME, TEXT, INTEGER
) TO rol_app;