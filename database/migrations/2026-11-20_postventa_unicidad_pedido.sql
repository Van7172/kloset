DELIMITER $$

DROP PROCEDURE IF EXISTS kls_postventa_unicidad_pedido$$

CREATE PROCEDURE kls_postventa_unicidad_pedido()
BEGIN
  IF EXISTS (
    SELECT 1
    FROM solicitudes_postventa
    GROUP BY id_pedido
    HAVING COUNT(*) > 1
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'No se puede crear uq_postventa_pedido: existen pedidos con varias solicitudes';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.statistics
    WHERE table_schema = DATABASE()
      AND table_name = 'solicitudes_postventa'
      AND index_name = 'uq_postventa_pedido'
  ) THEN
    ALTER TABLE solicitudes_postventa
      ADD CONSTRAINT uq_postventa_pedido UNIQUE (id_pedido);
  END IF;
END$$

CALL kls_postventa_unicidad_pedido()$$
DROP PROCEDURE kls_postventa_unicidad_pedido$$

DELIMITER ;
