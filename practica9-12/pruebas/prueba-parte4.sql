-- Pruebas automáticas de vistas (Ej. 2.2), disparadores (Ej. 4.2),
-- procedimientos (Ej. 4.3) y permisos SECURITY DEFINER (Ej. 4.4).
-- Termina con error si cualquier verificación falla.

BEGIN;

DO $$
DECLARE
  v_mascota INTEGER;
  v_mascota_inexistente INTEGER;
  v_vet INTEGER;
  v_cita_nueva INTEGER;
  v_citas_antes INTEGER;
  v_citas_despues INTEGER;
  v_total_antes INTEGER;
  v_total_despues INTEGER;
  v_audit_antes INTEGER;
  v_audit_despues INTEGER;
  v_fallo BOOLEAN;
BEGIN
  SELECT MIN(codigo_mascota) INTO v_mascota FROM vw_mascotas_activas;
  IF v_mascota IS NULL THEN
    SELECT MIN(codigo_mascota) INTO v_mascota FROM mascota;
  END IF;
  SELECT COALESCE(MAX(codigo_mascota), 0) + 9999 INTO v_mascota_inexistente FROM mascota;
  SELECT MIN(codigo_veterinario) INTO v_vet FROM veterinario;
  SELECT COALESCE(MAX(codigo_cita), 0) + 100 INTO v_cita_nueva FROM cita;

  -- 1. Trigger BEFORE: rechazar cita en fecha pasada
  v_fallo := FALSE;
  BEGIN
    INSERT INTO cita (codigo_mascota, codigo_cita, fecha, hora, diagnostico, codigo_veterinario)
    VALUES (v_mascota, v_cita_nueva, CURRENT_DATE - 1, '09:00', 'Prueba fecha pasada', v_vet);
  EXCEPTION WHEN raise_exception THEN
    v_fallo := TRUE;
  END;
  IF NOT v_fallo THEN
    RAISE EXCEPTION 'FAIL: trg_validar_cita_before no rechazó fecha pasada';
  END IF;
  RAISE NOTICE 'OK [1/6]: trg_validar_cita_before rechazó fecha pasada.';

  -- 2. Trigger AFTER auditoría + Trigger dato derivado + Procedimiento exitoso
  SELECT COUNT(*) INTO v_citas_antes FROM cita;
  SELECT COUNT(*) INTO v_audit_antes FROM auditoria_clinica;
  SELECT total_citas INTO v_total_antes FROM mascota WHERE codigo_mascota = v_mascota;

  CALL sp_registrar_cita_validada(
    v_mascota, v_cita_nueva, CURRENT_DATE + 10, '10:00', 'Revision de control', v_vet
  );

  SELECT COUNT(*) INTO v_citas_despues FROM cita;
  SELECT COUNT(*) INTO v_audit_despues FROM auditoria_clinica;
  SELECT total_citas INTO v_total_despues FROM mascota WHERE codigo_mascota = v_mascota;

  IF v_citas_despues <> v_citas_antes + 1 THEN
    RAISE EXCEPTION 'FAIL: citas antes=%, después=%', v_citas_antes, v_citas_despues;
  END IF;
  IF v_total_despues <> v_total_antes + 1 THEN
    RAISE EXCEPTION 'FAIL: total_citas antes=%, después=%', v_total_antes, v_total_despues;
  END IF;
  IF v_audit_despues <= v_audit_antes THEN
    RAISE EXCEPTION 'FAIL: trg_auditar_mascota_after no registró auditoría';
  END IF;
  RAISE NOTICE 'OK [2/6]: procedimiento exitoso (citas % -> %, total_citas % -> %, auditoría % -> %).',
    v_citas_antes, v_citas_despues, v_total_antes, v_total_despues, v_audit_antes, v_audit_despues;

  -- 3. Procedimiento rechazado (mascota inexistente) no modifica conteos
  SELECT COUNT(*) INTO v_citas_antes FROM cita;
  v_fallo := FALSE;
  BEGIN
    CALL sp_registrar_cita_validada(
      v_mascota_inexistente, v_cita_nueva + 1, CURRENT_DATE + 10, '11:00', 'Prueba rechazada', v_vet
    );
  EXCEPTION WHEN raise_exception THEN
    v_fallo := TRUE;
  END;
  SELECT COUNT(*) INTO v_citas_despues FROM cita;
  IF NOT v_fallo OR v_citas_despues <> v_citas_antes THEN
    RAISE EXCEPTION 'FAIL: llamada rechazada no preservó el estado (citas % -> %)', v_citas_antes, v_citas_despues;
  END IF;
  RAISE NOTICE 'OK [3/6]: procedimiento rechazado sin cambios (citas % -> %).', v_citas_antes, v_citas_despues;

  -- 4. Vista actualizable (Ej. 2.2)
  UPDATE vw_mascotas_activas SET edad = edad WHERE codigo_mascota = v_mascota;
  RAISE NOTICE 'OK [4/6]: UPDATE sobre vw_mascotas_activas aceptado por PostgreSQL.';

  -- 5. Vista de seguridad (Ej. 2.2): rol_consulta lee la vista, NO la tabla dueno
  SET LOCAL ROLE rol_consulta;
  PERFORM * FROM vw_duenos_sin_contacto LIMIT 1;
  v_fallo := FALSE;
  BEGIN
    PERFORM * FROM dueno LIMIT 1;
  EXCEPTION WHEN insufficient_privilege THEN
    v_fallo := TRUE;
  END;
  RESET ROLE;
  IF NOT v_fallo THEN
    RAISE EXCEPTION 'FAIL: rol_consulta pudo leer la tabla dueno directamente';
  END IF;
  RAISE NOTICE 'OK [5/6]: rol_consulta lee vw_duenos_sin_contacto y tiene bloqueada la tabla dueno.';

  -- 6. Permisos SECURITY DEFINER (Ej. 4.4): rol_app NO inserta directo en cita, SÍ llama al SP
  SET LOCAL ROLE rol_app;
  v_fallo := FALSE;
  BEGIN
    INSERT INTO cita (codigo_mascota, codigo_cita, fecha, hora, diagnostico, codigo_veterinario)
    VALUES (v_mascota, v_cita_nueva + 2, CURRENT_DATE + 12, '12:00', 'Insercion directa', v_vet);
  EXCEPTION WHEN insufficient_privilege THEN
    v_fallo := TRUE;
  END;
  IF NOT v_fallo THEN
    RESET ROLE;
    RAISE EXCEPTION 'FAIL: rol_app pudo insertar directamente en cita';
  END IF;

  CALL sp_registrar_cita_validada(
    v_mascota, v_cita_nueva + 2, CURRENT_DATE + 12, '12:00', 'Cita autorizada por SP', v_vet
  );
  RESET ROLE;
  RAISE NOTICE 'OK [6/6]: rol_app bloqueado en INSERT directo a cita y autorizado vía sp_registrar_cita_validada.';
END $$;

ROLLBACK;