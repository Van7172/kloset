-- Kloset · reversión de trazabilidad de inventario
-- Ejecutar solo en mantenimiento, sin escrituras concurrentes de inventario.
-- Requiere que todas las columnas nuevas estén vacías y con sus definiciones esperadas.
-- Ejecutar después de 2026-11-23_inventario_eventos_retencion_down.sql.
-- Ejecutar este archivo completo con un cliente MariaDB que procese DELIMITER.

DELIMITER $$

DROP PROCEDURE IF EXISTS kls_revertir_inventario_eventos_trazabilidad$$

CREATE PROCEDURE kls_revertir_inventario_eventos_trazabilidad()
BEGIN
  DECLARE v_count INT DEFAULT 0;
  DECLARE v_rows INT DEFAULT 0;
  DECLARE v_ok INT DEFAULT 0;
  DECLARE v_data INT DEFAULT 0;
  DECLARE v_alt INT DEFAULT 0;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.tables
  WHERE table_schema=DATABASE()
    AND table_name IN ('inventario_eventos','productos_variantes','pedidos','solicitudes_postventa','sistema_usuarios')
    AND engine='InnoDB';
  IF v_count <> 5 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: faltan tablas InnoDB requeridas';
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.columns
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND column_name IN ('cantidad','stock_anterior','stock_posterior','motivo','id_pedido','id_solicitud_postventa','id_operacion');
  SELECT COUNT(*) INTO v_ok
  FROM information_schema.columns
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND ((column_name IN ('cantidad','stock_anterior','stock_posterior')
          AND data_type='int' AND locate('unsigned',lower(column_type))>0
          AND is_nullable='YES' AND column_default IS NULL)
      OR (column_name='motivo' AND data_type='varchar' AND character_maximum_length=255
          AND is_nullable='YES' AND column_default IS NULL
          AND collation_name=(SELECT table_collation FROM information_schema.tables
                              WHERE table_schema=DATABASE() AND table_name='inventario_eventos'))
      OR (column_name='id_pedido' AND data_type='int' AND locate('unsigned',lower(column_type))=0
          AND is_nullable='YES' AND column_default IS NULL)
      OR (column_name='id_solicitud_postventa' AND data_type='int' AND locate('unsigned',lower(column_type))>0
          AND is_nullable='YES' AND column_default IS NULL)
      OR (column_name='id_operacion' AND data_type='varchar' AND character_maximum_length=160
          AND is_nullable='YES' AND column_default IS NULL
          AND collation_name=(SELECT table_collation FROM information_schema.tables
                              WHERE table_schema=DATABASE() AND table_name='inventario_eventos')));
  IF v_count <> 7 OR v_ok <> 7 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: columnas de trazabilidad ausentes o incompatibles';
  END IF;

  SELECT COUNT(*) INTO v_rows
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='uq_inventario_operacion';
  SELECT COUNT(*), COALESCE(SUM(column_name='id_operacion' AND seq_in_index=1 AND non_unique=0),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='uq_inventario_operacion';
  IF v_rows=0 OR v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: uq_inventario_operacion ausente o incompatible';
  END IF;

  SELECT COUNT(*) INTO v_rows
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='idx_inventario_pedido';
  SELECT COUNT(*), COALESCE(SUM(column_name='id_pedido' AND seq_in_index=1 AND non_unique=1),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='idx_inventario_pedido';
  IF v_rows=0 OR v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: idx_inventario_pedido ausente o incompatible';
  END IF;

  SELECT COUNT(*) INTO v_rows
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='idx_inventario_solicitud';
  SELECT COUNT(*), COALESCE(SUM(column_name='id_solicitud_postventa' AND seq_in_index=1 AND non_unique=1),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='idx_inventario_solicitud';
  IF v_rows=0 OR v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: idx_inventario_solicitud ausente o incompatible';
  END IF;

  SELECT COUNT(DISTINCT index_name) INTO v_alt
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND column_name IN ('cantidad','stock_anterior','stock_posterior','motivo','id_pedido','id_solicitud_postventa','id_operacion')
    AND index_name NOT IN ('uq_inventario_operacion','idx_inventario_pedido','idx_inventario_solicitud');
  IF v_alt > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: hay índices adicionales sobre columnas nuevas';
  END IF;

  SELECT COUNT(*) INTO v_rows
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name='fk_inventario_evento_variante';
  SELECT COUNT(*), COALESCE(SUM(
      rc.delete_rule='CASCADE' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.referenced_table_schema=DATABASE()
      AND k.column_name='id_variante' AND k.ordinal_position=1
      AND k.referenced_table_name='productos_variantes' AND k.referenced_column_name='id_variante'
    ),0)
    INTO v_count,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='inventario_eventos'
    AND rc.constraint_name='fk_inventario_evento_variante';
  IF v_rows<>1 OR v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: primero restaure la FK de variante';
  END IF;
  SELECT COUNT(DISTINCT constraint_name) INTO v_alt
  FROM information_schema.key_column_usage
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND column_name='id_variante' AND referenced_table_name IS NOT NULL
    AND constraint_name<>'fk_inventario_evento_variante';
  IF v_alt > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: hay FKs adicionales sobre id_variante';
  END IF;

  SELECT COUNT(*) INTO v_rows
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name='fk_inventario_evento_usuario';
  SELECT COUNT(*), COALESCE(SUM(
      rc.delete_rule='SET NULL' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.referenced_table_schema=DATABASE()
      AND k.column_name='id_usuario_sistema' AND k.ordinal_position=1
      AND k.referenced_table_name='sistema_usuarios' AND k.referenced_column_name='id_usuario_sistema'
    ),0)
    INTO v_count,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='inventario_eventos'
    AND rc.constraint_name='fk_inventario_evento_usuario';
  IF v_rows<>1 OR v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: FK de usuario debe conservar SET NULL';
  END IF;
  SELECT COUNT(DISTINCT constraint_name) INTO v_alt
  FROM information_schema.key_column_usage
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND column_name='id_usuario_sistema' AND referenced_table_name IS NOT NULL
    AND constraint_name<>'fk_inventario_evento_usuario';
  IF v_alt > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: hay FKs adicionales sobre id_usuario_sistema';
  END IF;

  SELECT COUNT(*) INTO v_rows
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name='fk_inventario_evento_pedido';
  SELECT COUNT(*), COALESCE(SUM(
      rc.delete_rule='SET NULL' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.referenced_table_schema=DATABASE()
      AND k.column_name='id_pedido' AND k.ordinal_position=1
      AND k.referenced_table_name='pedidos' AND k.referenced_column_name='id_pedido'
    ),0)
    INTO v_count,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='inventario_eventos'
    AND rc.constraint_name='fk_inventario_evento_pedido';
  IF v_rows<>1 OR v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: FK de pedido ausente o incompatible';
  END IF;

  SELECT COUNT(*) INTO v_rows
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name='fk_inventario_evento_solicitud';
  SELECT COUNT(*), COALESCE(SUM(
      rc.delete_rule='SET NULL' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.referenced_table_schema=DATABASE()
      AND k.column_name='id_solicitud_postventa' AND k.ordinal_position=1
      AND k.referenced_table_name='solicitudes_postventa'
      AND k.referenced_column_name='id_solicitud_postventa'
    ),0)
    INTO v_count,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='inventario_eventos'
    AND rc.constraint_name='fk_inventario_evento_solicitud';
  IF v_rows<>1 OR v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: FK de solicitud ausente o incompatible';
  END IF;

  SELECT COUNT(DISTINCT constraint_name) INTO v_alt
  FROM information_schema.key_column_usage
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND column_name IN ('id_pedido','id_solicitud_postventa')
    AND referenced_table_name IS NOT NULL
    AND constraint_name NOT IN ('fk_inventario_evento_pedido','fk_inventario_evento_solicitud');
  IF v_alt > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: hay FKs adicionales sobre columnas nuevas';
  END IF;

  SELECT COUNT(*) INTO v_data
  FROM inventario_eventos
  WHERE cantidad IS NOT NULL OR stock_anterior IS NOT NULL
     OR stock_posterior IS NOT NULL OR motivo IS NOT NULL
     OR id_pedido IS NOT NULL OR id_solicitud_postventa IS NOT NULL
     OR id_operacion IS NOT NULL;
  IF v_data > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: hay trazabilidad nueva que se perdería';
  END IF;

  ALTER TABLE inventario_eventos
    DROP FOREIGN KEY fk_inventario_evento_pedido,
    DROP FOREIGN KEY fk_inventario_evento_solicitud,
    DROP INDEX uq_inventario_operacion,
    DROP INDEX idx_inventario_pedido,
    DROP INDEX idx_inventario_solicitud,
    DROP COLUMN cantidad,
    DROP COLUMN stock_anterior,
    DROP COLUMN stock_posterior,
    DROP COLUMN motivo,
    DROP COLUMN id_pedido,
    DROP COLUMN id_solicitud_postventa,
    DROP COLUMN id_operacion;
END$$

CALL kls_revertir_inventario_eventos_trazabilidad()$$
DROP PROCEDURE kls_revertir_inventario_eventos_trazabilidad$$

DELIMITER ;
