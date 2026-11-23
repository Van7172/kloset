DELIMITER $$

DROP PROCEDURE IF EXISTS kls_revertir_historial_origen_postventa$$

CREATE PROCEDURE kls_revertir_historial_origen_postventa()
BEGIN
  DECLARE origenes INT DEFAULT 0;
  DECLARE solicitudes INT DEFAULT 0;

  SELECT COUNT(*) INTO origenes
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'historial_estados_pedidos'
    AND column_name = 'origen_historial_estado_pedido';

  SELECT COUNT(*) INTO solicitudes
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'historial_estados_pedidos'
    AND column_name = 'id_solicitud_postventa';

  IF origenes = 1 THEN
    SET @kl_origen = (
      SELECT COUNT(*)
      FROM historial_estados_pedidos
      WHERE origen_historial_estado_pedido IS NOT NULL
         OR origen_historial_estado_pedido <> ''
    );
    IF @kl_origen > 0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Reversión detenida: existen registros con origen_historial_estado_pedido';
    END IF;
  END IF;

  IF solicitudes = 1 THEN
    SET @kl_solicitud = (
      SELECT COUNT(*)
      FROM historial_estados_pedidos
      WHERE id_solicitud_postventa IS NOT NULL
    );
    IF @kl_solicitud > 0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Reversión detenida: existen registros con id_solicitud_postventa';
    END IF;
  END IF;

  ALTER TABLE historial_estados_pedidos
    DROP COLUMN IF EXISTS id_solicitud_postventa,
    DROP COLUMN IF EXISTS origen_historial_estado_pedido;
END$$

CALL kls_revertir_historial_origen_postventa()$$
DROP PROCEDURE kls_revertir_historial_origen_postventa$$

DELIMITER ;
