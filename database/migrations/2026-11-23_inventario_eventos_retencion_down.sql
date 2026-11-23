-- Kloset · reversión de retención de eventos de inventario
-- Ejecutar solo en mantenimiento, sin escrituras concurrentes de inventario.
-- Requiere que inventario_eventos esté vacío; conserva deliberadamente cualquier evento.
-- Ejecutar este archivo completo con un cliente MariaDB que procese DELIMITER.

DELIMITER $$

DROP PROCEDURE IF EXISTS kls_revertir_inventario_eventos_retencion$$

CREATE PROCEDURE kls_revertir_inventario_eventos_retencion()
BEGIN
  DECLARE v_count INT DEFAULT 0;
  DECLARE v_rows INT DEFAULT 0;
  DECLARE v_ok INT DEFAULT 0;
  DECLARE v_named INT DEFAULT 0;
  DECLARE v_alt INT DEFAULT 0;
  DECLARE v_variante_name VARCHAR(64);
  DECLARE v_pedido_name VARCHAR(64);
  DECLARE v_solicitud_name VARCHAR(64);
  DECLARE v_variante_delete VARCHAR(20);
  DECLARE v_pedido_delete VARCHAR(20);
  DECLARE v_solicitud_delete VARCHAR(20);

  SELECT COUNT(*) INTO v_count FROM inventario_eventos;
  IF v_count > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: existen eventos que requieren conservación';
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.tables
  WHERE table_schema=DATABASE()
    AND table_name IN ('inventario_eventos','productos_variantes','pedidos','solicitudes_postventa','sistema_usuarios')
    AND engine='InnoDB';
  IF v_count <> 5 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: faltan tablas InnoDB requeridas';
  END IF;

  SELECT COUNT(*) INTO v_alt
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE()
    AND constraint_name IN (
      'fk_inv_evt_variante_retencion',
      'fk_inv_evt_pedido_retencion',
      'fk_inv_evt_solicitud_retencion'
    )
    AND table_name<>'inventario_eventos';
  IF v_alt > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: los nombres nuevos de FK se usan en otra tabla';
  END IF;

  SELECT COUNT(*) INTO v_ok
  FROM information_schema.columns
  WHERE table_schema=DATABASE()
    AND ((table_name='inventario_eventos' AND column_name='id_variante'
          AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
      OR (table_name='inventario_eventos' AND column_name='id_pedido'
          AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='YES')
      OR (table_name='inventario_eventos' AND column_name='id_solicitud_postventa'
          AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='YES')
      OR (table_name='inventario_eventos' AND column_name='id_usuario_sistema'
          AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='YES')
      OR (table_name='productos_variantes' AND column_name='id_variante'
          AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO' AND column_key='PRI')
      OR (table_name='pedidos' AND column_name='id_pedido'
          AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO' AND column_key='PRI')
      OR (table_name='solicitudes_postventa' AND column_name='id_solicitud_postventa'
          AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO' AND column_key='PRI')
      OR (table_name='sistema_usuarios' AND column_name='id_usuario_sistema'
          AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO' AND column_key='PRI'));
  IF v_ok <> 8 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: columnas o tipos referenciados incompatibles';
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
      SET MESSAGE_TEXT='Reversión detenida: FK de usuario debe conservar SET NULL';
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name IN ('fk_inventario_evento_variante','fk_inv_evt_variante_retencion');
  SELECT COUNT(*), COALESCE(SUM(
      ((rc.constraint_name='fk_inventario_evento_variante'
          AND rc.delete_rule IN ('CASCADE','RESTRICT'))
        OR (rc.constraint_name='fk_inv_evt_variante_retencion'
          AND rc.delete_rule='RESTRICT'))
      AND rc.update_rule IN ('RESTRICT','NO ACTION')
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
     AND rc.constraint_name IN ('fk_inventario_evento_variante','fk_inv_evt_variante_retencion');
  IF v_named <> 1 OR v_rows <> 1 OR v_ok <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: FK de variante incompatible o ausente';
  END IF;
  SELECT constraint_name,delete_rule INTO v_variante_name,v_variante_delete
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
     AND constraint_name IN ('fk_inventario_evento_variante','fk_inv_evt_variante_retencion');
  SELECT COUNT(DISTINCT constraint_name) INTO v_alt
  FROM information_schema.key_column_usage
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND column_name='id_variante' AND referenced_table_name IS NOT NULL
     AND constraint_name NOT IN ('fk_inventario_evento_variante','fk_inv_evt_variante_retencion');
  IF v_alt > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: relación duplicada sobre id_variante';
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name IN ('fk_inventario_evento_pedido','fk_inv_evt_pedido_retencion');
  SELECT COUNT(*), COALESCE(SUM(
      ((rc.constraint_name='fk_inventario_evento_pedido'
          AND rc.delete_rule IN ('SET NULL','RESTRICT'))
        OR (rc.constraint_name='fk_inv_evt_pedido_retencion'
          AND rc.delete_rule='RESTRICT'))
      AND rc.update_rule IN ('RESTRICT','NO ACTION')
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
     AND rc.constraint_name IN ('fk_inventario_evento_pedido','fk_inv_evt_pedido_retencion');
  IF v_named <> 1 OR v_rows <> 1 OR v_ok <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: FK de pedido incompatible o ausente';
  END IF;
  SELECT constraint_name,delete_rule INTO v_pedido_name,v_pedido_delete
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
     AND constraint_name IN ('fk_inventario_evento_pedido','fk_inv_evt_pedido_retencion');
  SELECT COUNT(DISTINCT constraint_name) INTO v_alt
  FROM information_schema.key_column_usage
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND column_name='id_pedido' AND referenced_table_name IS NOT NULL
     AND constraint_name NOT IN ('fk_inventario_evento_pedido','fk_inv_evt_pedido_retencion');
  IF v_alt > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: relación duplicada sobre id_pedido';
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name IN ('fk_inventario_evento_solicitud','fk_inv_evt_solicitud_retencion');
  SELECT COUNT(*), COALESCE(SUM(
      ((rc.constraint_name='fk_inventario_evento_solicitud'
          AND rc.delete_rule IN ('SET NULL','RESTRICT'))
        OR (rc.constraint_name='fk_inv_evt_solicitud_retencion'
          AND rc.delete_rule='RESTRICT'))
      AND rc.update_rule IN ('RESTRICT','NO ACTION')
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
     AND rc.constraint_name IN ('fk_inventario_evento_solicitud','fk_inv_evt_solicitud_retencion');
  IF v_named <> 1 OR v_rows <> 1 OR v_ok <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: FK de solicitud incompatible o ausente';
  END IF;
  SELECT constraint_name,delete_rule INTO v_solicitud_name,v_solicitud_delete
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
     AND constraint_name IN ('fk_inventario_evento_solicitud','fk_inv_evt_solicitud_retencion');
  SELECT COUNT(DISTINCT constraint_name) INTO v_alt
  FROM information_schema.key_column_usage
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND column_name='id_solicitud_postventa' AND referenced_table_name IS NOT NULL
     AND constraint_name NOT IN ('fk_inventario_evento_solicitud','fk_inv_evt_solicitud_retencion');
  IF v_alt > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: relación duplicada sobre id_solicitud_postventa';
  END IF;

  IF v_variante_name='fk_inv_evt_variante_retencion'
     AND v_pedido_name='fk_inv_evt_pedido_retencion'
     AND v_solicitud_name='fk_inv_evt_solicitud_retencion'
     AND v_variante_delete='RESTRICT' AND v_pedido_delete='RESTRICT'
     AND v_solicitud_delete='RESTRICT' THEN
    SELECT COUNT(*) INTO v_alt
    FROM information_schema.referential_constraints
    WHERE constraint_schema=DATABASE()
      AND constraint_name IN (
        'fk_inventario_evento_variante',
        'fk_inventario_evento_pedido',
        'fk_inventario_evento_solicitud'
      );
    IF v_alt > 0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Reversión detenida: los nombres originales de FK no están disponibles';
    END IF;
    -- Se restauran nombres distintos a los que se eliminan en este ALTER.
    ALTER TABLE inventario_eventos
      DROP FOREIGN KEY fk_inv_evt_variante_retencion,
      DROP FOREIGN KEY fk_inv_evt_pedido_retencion,
      DROP FOREIGN KEY fk_inv_evt_solicitud_retencion,
      ADD CONSTRAINT fk_inventario_evento_variante
        FOREIGN KEY (id_variante) REFERENCES productos_variantes(id_variante)
        ON DELETE CASCADE ON UPDATE RESTRICT,
      ADD CONSTRAINT fk_inventario_evento_pedido
        FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido)
        ON DELETE SET NULL ON UPDATE RESTRICT,
      ADD CONSTRAINT fk_inventario_evento_solicitud
        FOREIGN KEY (id_solicitud_postventa)
        REFERENCES solicitudes_postventa(id_solicitud_postventa)
        ON DELETE SET NULL ON UPDATE RESTRICT;
  ELSEIF v_variante_name='fk_inventario_evento_variante'
     AND v_pedido_name='fk_inventario_evento_pedido'
     AND v_solicitud_name='fk_inventario_evento_solicitud'
     AND v_variante_delete='CASCADE' AND v_pedido_delete='SET NULL'
     AND v_solicitud_delete='SET NULL' THEN
    SET v_count=0;
  ELSE
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: las tres FKs están en estados mixtos o incompatibles';
  END IF;
END$$

CALL kls_revertir_inventario_eventos_retencion()$$
DROP PROCEDURE kls_revertir_inventario_eventos_retencion$$

DELIMITER ;
