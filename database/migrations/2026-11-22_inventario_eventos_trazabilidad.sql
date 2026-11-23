-- Kloset · Fase 3.1 · trazabilidad de inventario
-- Aplicar en mantenimiento, sin operaciones de inventario y con respaldo reciente verificado.
-- Ejecutar este archivo completo con un cliente MariaDB que procese DELIMITER.
-- Orden: aplicar antes de 2026-11-23_inventario_eventos_retencion.sql.

DELIMITER $$

DROP PROCEDURE IF EXISTS kls_aplicar_inventario_eventos_trazabilidad$$

CREATE PROCEDURE kls_aplicar_inventario_eventos_trazabilidad()
BEGIN
  DECLARE v_count INT DEFAULT 0;
  DECLARE v_ok INT DEFAULT 0;
  DECLARE v_cols INT DEFAULT 0;
  DECLARE v_named INT DEFAULT 0;
  DECLARE v_rows INT DEFAULT 0;
  DECLARE v_alt INT DEFAULT 0;
  DECLARE v_orphans INT DEFAULT 0;
  DECLARE v_duplicates INT DEFAULT 0;
  DECLARE v_sql VARCHAR(4096) DEFAULT 'ALTER TABLE inventario_eventos';
  DECLARE v_has_ddl TINYINT DEFAULT 0;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.tables
  WHERE table_schema=DATABASE()
    AND table_name IN ('inventario_eventos','productos_variantes','pedidos','solicitudes_postventa','sistema_usuarios')
    AND engine='InnoDB';
  IF v_count <> 5 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: faltan tablas InnoDB requeridas';
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.columns
  WHERE table_schema=DATABASE()
    AND table_name='inventario_eventos'
    AND column_name IN ('id_variante','id_usuario_sistema','tipo_evento');
  IF v_count <> 3 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: esquema base de inventario_eventos incompatible';
  END IF;

  SELECT COUNT(*) INTO v_ok
  FROM information_schema.columns
  WHERE table_schema=DATABASE()
    AND table_name='inventario_eventos'
    AND ((column_name='id_variante' AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
      OR (column_name='id_usuario_sistema' AND data_type='int'
          AND locate('unsigned',lower(column_type))=0 AND is_nullable='YES')
      OR (column_name='tipo_evento' AND data_type='varchar'
          AND character_maximum_length=30 AND is_nullable='NO'));
  IF v_ok <> 3 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: tipos de columnas base incompatibles';
  END IF;

  SELECT COUNT(*) INTO v_ok
  FROM information_schema.columns
  WHERE table_schema=DATABASE()
    AND ((table_name='productos_variantes' AND column_name='id_variante'
          AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO' AND column_key='PRI')
      OR (table_name='pedidos' AND column_name='id_pedido'
          AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO' AND column_key='PRI')
      OR (table_name='solicitudes_postventa' AND column_name='id_solicitud_postventa'
          AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO' AND column_key='PRI')
      OR (table_name='sistema_usuarios' AND column_name='id_usuario_sistema'
          AND data_type='int' AND locate('unsigned',lower(column_type))=0
          AND is_nullable='NO' AND column_key='PRI'));
  IF v_ok <> 4 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: tipos de claves referenciadas incompatibles';
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.columns
  WHERE table_schema=DATABASE()
    AND table_name='inventario_eventos'
    AND column_name IN ('cantidad','stock_anterior','stock_posterior','motivo','id_pedido','id_solicitud_postventa','id_operacion');
  SELECT COUNT(*) INTO v_ok
  FROM information_schema.columns
  WHERE table_schema=DATABASE()
    AND table_name='inventario_eventos'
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
  IF v_ok <> v_count THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: columna nueva existente con tipo incompatible';
  END IF;
  SET v_cols = v_count;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='uq_inventario_operacion';
  SELECT COUNT(*), COALESCE(SUM(column_name='id_operacion' AND seq_in_index=1 AND non_unique=0),0)
    INTO v_rows,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='uq_inventario_operacion';
  IF v_named > 0 AND (v_rows <> 1 OR v_ok <> 1) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: uq_inventario_operacion tiene una definición incompatible';
  END IF;
  SELECT COUNT(*) INTO v_alt
  FROM (
    SELECT index_name
    FROM information_schema.statistics
    WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
      AND non_unique=0 AND index_name<>'uq_inventario_operacion'
    GROUP BY index_name
    HAVING COUNT(*)=1 AND SUM(column_name='id_operacion' AND seq_in_index=1)=1
  ) AS indices_operacion;
  IF v_alt > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: id_operacion ya tiene otro índice UNIQUE';
  END IF;
  IF v_named=0 THEN
    SELECT COUNT(*) INTO v_count
    FROM information_schema.columns
    WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
      AND column_name='id_operacion';
    IF v_count=1 THEN
      SELECT COUNT(*) INTO v_duplicates
      FROM (
        SELECT id_operacion
        FROM inventario_eventos
        WHERE id_operacion IS NOT NULL
        GROUP BY id_operacion
        HAVING COUNT(*)>1
      ) AS duplicados_operacion;
      IF v_duplicates > 0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Trazabilidad detenida: hay id_operacion duplicados';
      END IF;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='idx_inventario_pedido';
  SELECT COUNT(*), COALESCE(SUM(column_name='id_pedido' AND seq_in_index=1 AND non_unique=1),0)
    INTO v_rows,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='idx_inventario_pedido';
  IF v_named > 0 AND (v_rows <> 1 OR v_ok <> 1) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: idx_inventario_pedido tiene una definición incompatible';
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='idx_inventario_solicitud';
  SELECT COUNT(*), COALESCE(SUM(column_name='id_solicitud_postventa' AND seq_in_index=1 AND non_unique=1),0)
    INTO v_rows,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='idx_inventario_solicitud';
  IF v_named > 0 AND (v_rows <> 1 OR v_ok <> 1) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: idx_inventario_solicitud tiene una definición incompatible';
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name='fk_inventario_evento_variante';
  SELECT COUNT(*), COALESCE(SUM(
      rc.delete_rule='CASCADE' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.referenced_table_schema=DATABASE()
      AND k.column_name='id_variante' AND k.ordinal_position=1
      AND k.referenced_table_name='productos_variantes' AND k.referenced_column_name='id_variante'
    ),0)
    INTO v_rows,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='inventario_eventos'
    AND rc.constraint_name='fk_inventario_evento_variante';
  IF v_named <> 1 OR v_rows <> 1 OR v_ok <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: FK de variante incompatible';
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name='fk_inventario_evento_usuario';
  SELECT COUNT(*), COALESCE(SUM(
      rc.delete_rule='SET NULL' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.referenced_table_schema=DATABASE()
      AND k.column_name='id_usuario_sistema' AND k.ordinal_position=1
      AND k.referenced_table_name='sistema_usuarios' AND k.referenced_column_name='id_usuario_sistema'
    ),0)
    INTO v_rows,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='inventario_eventos'
    AND rc.constraint_name='fk_inventario_evento_usuario';
  IF v_named <> 1 OR v_rows <> 1 OR v_ok <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: FK de usuario incompatible o ausente';
  END IF;

  SELECT COUNT(DISTINCT constraint_name) INTO v_alt
  FROM information_schema.key_column_usage
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND column_name='id_variante' AND referenced_table_name IS NOT NULL
    AND constraint_name<>'fk_inventario_evento_variante';
  IF v_alt > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: relación duplicada sobre id_variante';
  END IF;
  SELECT COUNT(DISTINCT constraint_name) INTO v_alt
  FROM information_schema.key_column_usage
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND column_name='id_usuario_sistema' AND referenced_table_name IS NOT NULL
    AND constraint_name<>'fk_inventario_evento_usuario';
  IF v_alt > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: relación duplicada sobre id_usuario_sistema';
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name='fk_inventario_evento_pedido';
  SELECT COUNT(*), COALESCE(SUM(
      rc.delete_rule='SET NULL' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.referenced_table_schema=DATABASE()
      AND k.column_name='id_pedido' AND k.ordinal_position=1
      AND k.referenced_table_name='pedidos' AND k.referenced_column_name='id_pedido'
    ),0)
    INTO v_rows,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='inventario_eventos'
    AND rc.constraint_name='fk_inventario_evento_pedido';
  IF v_named > 0 AND (v_rows <> 1 OR v_ok <> 1) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: FK de pedido incompatible';
  END IF;
  SELECT COUNT(DISTINCT constraint_name) INTO v_alt
  FROM information_schema.key_column_usage
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND column_name='id_pedido' AND referenced_table_name IS NOT NULL
    AND constraint_name<>'fk_inventario_evento_pedido';
  IF v_alt > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: existe otra FK sobre id_pedido';
  END IF;

  SELECT COUNT(*) INTO v_named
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
    INTO v_rows,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='inventario_eventos'
    AND rc.constraint_name='fk_inventario_evento_solicitud';
  IF v_named > 0 AND (v_rows <> 1 OR v_ok <> 1) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: FK de solicitud incompatible';
  END IF;
  SELECT COUNT(DISTINCT constraint_name) INTO v_alt
  FROM information_schema.key_column_usage
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND column_name='id_solicitud_postventa' AND referenced_table_name IS NOT NULL
    AND constraint_name<>'fk_inventario_evento_solicitud';
  IF v_alt > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Trazabilidad detenida: existe otra FK sobre id_solicitud_postventa';
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name='fk_inventario_evento_pedido';
  IF v_named=0 THEN
    SELECT COUNT(*) INTO v_count
    FROM information_schema.columns
    WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
      AND column_name='id_pedido';
    IF v_count=1 THEN
      SELECT COUNT(*) INTO v_orphans
      FROM inventario_eventos e
      LEFT JOIN pedidos p ON p.id_pedido=e.id_pedido
      WHERE e.id_pedido IS NOT NULL AND p.id_pedido IS NULL;
      IF v_orphans > 0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Trazabilidad detenida: id_pedido contiene referencias inexistentes';
      END IF;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name='fk_inventario_evento_solicitud';
  IF v_named=0 THEN
    SELECT COUNT(*) INTO v_count
    FROM information_schema.columns
    WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
      AND column_name='id_solicitud_postventa';
    IF v_count=1 THEN
      SELECT COUNT(*) INTO v_orphans
      FROM inventario_eventos e
      LEFT JOIN solicitudes_postventa s
        ON s.id_solicitud_postventa=e.id_solicitud_postventa
      WHERE e.id_solicitud_postventa IS NOT NULL
        AND s.id_solicitud_postventa IS NULL;
      IF v_orphans > 0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Trazabilidad detenida: id_solicitud_postventa contiene referencias inexistentes';
      END IF;
    END IF;
  END IF;

  IF v_cols < 7 THEN
    SET v_sql=CONCAT(v_sql,
      ' ADD COLUMN IF NOT EXISTS cantidad INT UNSIGNED NULL',
      ', ADD COLUMN IF NOT EXISTS stock_anterior INT UNSIGNED NULL',
      ', ADD COLUMN IF NOT EXISTS stock_posterior INT UNSIGNED NULL',
      ', ADD COLUMN IF NOT EXISTS motivo VARCHAR(255) NULL',
      ', ADD COLUMN IF NOT EXISTS id_pedido INT NULL',
      ', ADD COLUMN IF NOT EXISTS id_solicitud_postventa INT UNSIGNED NULL',
      ', ADD COLUMN IF NOT EXISTS id_operacion VARCHAR(160) NULL');
    SET v_has_ddl=1;
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='uq_inventario_operacion';
  IF v_named=0 THEN
    SET v_sql=CONCAT(v_sql,IF(v_has_ddl=1,', ', ' '),
      'ADD UNIQUE KEY uq_inventario_operacion (id_operacion)');
    SET v_has_ddl=1;
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='idx_inventario_pedido';
  IF v_named=0 THEN
    SET v_sql=CONCAT(v_sql,IF(v_has_ddl=1,', ', ' '),
      'ADD INDEX idx_inventario_pedido (id_pedido)');
    SET v_has_ddl=1;
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='idx_inventario_solicitud';
  IF v_named=0 THEN
    SET v_sql=CONCAT(v_sql,IF(v_has_ddl=1,', ', ' '),
      'ADD INDEX idx_inventario_solicitud (id_solicitud_postventa)');
    SET v_has_ddl=1;
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name='fk_inventario_evento_pedido';
  IF v_named=0 THEN
    SET v_sql=CONCAT(v_sql,IF(v_has_ddl=1,', ', ' '),
      'ADD CONSTRAINT fk_inventario_evento_pedido FOREIGN KEY (id_pedido) ',
      'REFERENCES pedidos(id_pedido) ON DELETE SET NULL ON UPDATE RESTRICT');
    SET v_has_ddl=1;
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name='fk_inventario_evento_solicitud';
  IF v_named=0 THEN
    SET v_sql=CONCAT(v_sql,IF(v_has_ddl=1,', ', ' '),
      'ADD CONSTRAINT fk_inventario_evento_solicitud FOREIGN KEY (id_solicitud_postventa) ',
      'REFERENCES solicitudes_postventa(id_solicitud_postventa) ON DELETE SET NULL ON UPDATE RESTRICT');
    SET v_has_ddl=1;
  END IF;

  IF v_has_ddl=1 THEN
    SET @kls_sql=v_sql;
    PREPARE kls_stmt FROM @kls_sql;
    EXECUTE kls_stmt;
    DEALLOCATE PREPARE kls_stmt;
  END IF;
END$$

CALL kls_aplicar_inventario_eventos_trazabilidad()$$
DROP PROCEDURE kls_aplicar_inventario_eventos_trazabilidad$$

DELIMITER ;
