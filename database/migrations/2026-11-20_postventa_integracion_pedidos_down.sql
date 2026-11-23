DELIMITER $$

DROP PROCEDURE IF EXISTS kls_revertir_integracion_postventa_pedidos$$

CREATE PROCEDURE kls_revertir_integracion_postventa_pedidos()
BEGIN
  DECLARE pedidos_reembolsados INT DEFAULT 0;
  DECLARE tipos_reembolso INT DEFAULT 0;

  SELECT COUNT(*) INTO pedidos_reembolsados
  FROM pedidos
  WHERE estado_pedido = 'reembolsado';

  IF pedidos_reembolsados > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Reversión detenida: existen pedidos con estado reembolsado';
  END IF;

  SELECT COUNT(*) INTO tipos_reembolso
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'reembolsos_postventa'
    AND column_name = 'tipo_reembolso';

  IF tipos_reembolso = 1 THEN
    SELECT COUNT(*) INTO tipos_reembolso
    FROM reembolsos_postventa
    WHERE tipo_reembolso IS NOT NULL OR tipo_reembolso IS NULL;

    IF tipos_reembolso > 0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Reversión detenida: existen registros de reembolsos con clasificación tipo_reembolso';
    END IF;

    ALTER TABLE reembolsos_postventa
      DROP COLUMN tipo_reembolso;
  END IF;

  ALTER TABLE pedidos
    MODIFY estado_pedido ENUM(
      'pagado','en_preparacion','enviado','en_reparto','entregado','cancelado'
    ) NOT NULL DEFAULT 'pagado';
END$$

CALL kls_revertir_integracion_postventa_pedidos()$$
DROP PROCEDURE kls_revertir_integracion_postventa_pedidos$$

DELIMITER ;
