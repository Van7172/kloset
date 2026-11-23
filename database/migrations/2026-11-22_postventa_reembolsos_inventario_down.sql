-- Kloset · Fase 3.2 · reversión protegida.
-- Ejecutar solo en mantenimiento, sin escrituras ni DDL concurrentes y con respaldo verificado.
-- Solo revierte objetos registrados como creados por la UP; no elimina datos existentes.
-- Ejecutar el archivo completo con un cliente MariaDB que procese DELIMITER.

DELIMITER $$

DROP PROCEDURE IF EXISTS kls_revert_postventa_reembolsos_inventario_32$$

CREATE PROCEDURE kls_revert_postventa_reembolsos_inventario_32()
revert: BEGIN
  DECLARE v_count INT DEFAULT 0;
  DECLARE v_ok INT DEFAULT 0;
  DECLARE v_bad INT DEFAULT 0;
  DECLARE v_owned INT DEFAULT 0;
  DECLARE v_table INT DEFAULT 0;
  DECLARE v_rows BIGINT DEFAULT 0;

  SELECT COUNT(*) INTO v_table
  FROM information_schema.tables
  WHERE table_schema=DATABASE() AND table_name='kls_fase32_objetos';
  IF v_table=0 THEN
    LEAVE revert;
  END IF;

  SELECT COUNT(*) INTO v_ok
  FROM information_schema.tables
  WHERE table_schema=DATABASE() AND table_name='kls_fase32_objetos'
    AND engine='InnoDB'
    AND table_comment='Kloset Fase 3.2 object ownership ledger';
  IF v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: el registro de procedencia no es el de Fase 3.2';
  END IF;
  SELECT COUNT(*) INTO v_count
  FROM information_schema.columns
  WHERE table_schema=DATABASE() AND table_name='kls_fase32_objetos';
  SELECT COUNT(*) INTO v_ok
  FROM information_schema.columns
  WHERE table_schema=DATABASE() AND table_name='kls_fase32_objetos'
    AND column_name='objeto' AND column_type='varchar(190)' AND is_nullable='NO';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: estructura del registro de procedencia incompatible';
  END IF;
  SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1 AND column_name='objeto'),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='kls_fase32_objetos'
    AND index_name='PRIMARY';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: clave del registro de procedencia incompatible';
  END IF;

  SELECT COUNT(*) INTO v_bad
  FROM kls_fase32_objetos
  WHERE objeto NOT IN (
    'TABLE:pedidos_retorno_fisico',
    'TABLE:pedidos_retorno_fisico_items',
    'TABLE:pedidos_retorno_fisico_recepciones',
    'COLUMN:solicitudes_postventa_items:cantidad_reembolsada',
    'COLUMN:solicitudes_postventa_items:importe_reembolsado',
    'COLUMN:inventario_eventos:id_item_postventa',
    'COLUMN:pedidos_retorno_fisico:id_solicitud_postventa',
    'COLUMN:pedidos_retorno_fisico_recepciones:id_operacion',
    'INDEX:inventario_eventos:idx_inv_evt_item_postventa_32',
    'INDEX:pedidos_retorno_fisico:uq_retorno_solicitud_postventa_32',
    'INDEX:pedidos_retorno_fisico_recepciones:uq_retorno_recepcion_operacion',
    'FOREIGN_KEY:inventario_eventos:fk_inv_evt_item_postventa_32',
    'FOREIGN_KEY:pedidos_retorno_fisico:fk_retorno_postventa_32'
  );
  IF v_bad>0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: hay objetos de procedencia desconocida en el registro';
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='COLUMN:solicitudes_postventa_items:cantidad_reembolsada';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_table FROM information_schema.tables
      WHERE table_schema=DATABASE() AND table_name='solicitudes_postventa_items';
    IF v_table=1 THEN
      SELECT COUNT(*) INTO v_count FROM information_schema.columns
        WHERE table_schema=DATABASE() AND table_name='solicitudes_postventa_items'
          AND column_name='cantidad_reembolsada';
      IF v_count=1 THEN
        SELECT COUNT(*) INTO v_ok FROM information_schema.columns
          WHERE table_schema=DATABASE() AND table_name='solicitudes_postventa_items'
            AND column_name='cantidad_reembolsada' AND data_type='int'
            AND locate('unsigned',lower(column_type))>0 AND is_nullable='YES';
        IF v_ok<>1 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: cantidad_reembolsada tiene una definición incompatible';
        END IF;
        SELECT COUNT(*) INTO v_rows FROM solicitudes_postventa_items
          WHERE cantidad_reembolsada IS NOT NULL;
        IF v_rows>0 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: existen cantidades reembolsadas que deben conservarse';
        END IF;
        SELECT COUNT(*) INTO v_bad FROM information_schema.statistics
          WHERE table_schema=DATABASE() AND table_name='solicitudes_postventa_items'
            AND column_name='cantidad_reembolsada';
        IF v_bad>0 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: cantidad_reembolsada tiene índices no registrados';
        END IF;
      END IF;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='COLUMN:solicitudes_postventa_items:importe_reembolsado';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_table FROM information_schema.tables
      WHERE table_schema=DATABASE() AND table_name='solicitudes_postventa_items';
    IF v_table=1 THEN
      SELECT COUNT(*) INTO v_count FROM information_schema.columns
        WHERE table_schema=DATABASE() AND table_name='solicitudes_postventa_items'
          AND column_name='importe_reembolsado';
      IF v_count=1 THEN
        SELECT COUNT(*) INTO v_ok FROM information_schema.columns
          WHERE table_schema=DATABASE() AND table_name='solicitudes_postventa_items'
            AND column_name='importe_reembolsado'
            AND column_type='decimal(10,2)' AND is_nullable='YES';
        IF v_ok<>1 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: importe_reembolsado tiene una definición incompatible';
        END IF;
        SELECT COUNT(*) INTO v_rows FROM solicitudes_postventa_items
          WHERE importe_reembolsado IS NOT NULL;
        IF v_rows>0 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: existen importes reembolsados que deben conservarse';
        END IF;
        SELECT COUNT(*) INTO v_bad FROM information_schema.statistics
          WHERE table_schema=DATABASE() AND table_name='solicitudes_postventa_items'
            AND column_name='importe_reembolsado';
        IF v_bad>0 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: importe_reembolsado tiene índices no registrados';
        END IF;
      END IF;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='COLUMN:inventario_eventos:id_item_postventa';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_table FROM information_schema.tables
      WHERE table_schema=DATABASE() AND table_name='inventario_eventos';
    IF v_table=1 THEN
      SELECT COUNT(*) INTO v_count FROM information_schema.columns
        WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
          AND column_name='id_item_postventa';
      IF v_count=1 THEN
        SELECT COUNT(*) INTO v_ok FROM information_schema.columns
          WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
            AND column_name='id_item_postventa' AND data_type='int'
            AND locate('unsigned',lower(column_type))>0 AND is_nullable='YES';
        IF v_ok<>1 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: id_item_postventa tiene una definición incompatible';
        END IF;
        SELECT COUNT(*) INTO v_rows FROM inventario_eventos
          WHERE id_item_postventa IS NOT NULL;
        IF v_rows>0 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: existen eventos vinculados a ítems reembolsados';
        END IF;
        SELECT COUNT(*) INTO v_bad FROM information_schema.key_column_usage
          WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
            AND column_name='id_item_postventa' AND referenced_table_name IS NOT NULL
            AND constraint_name<>'fk_inv_evt_item_postventa_32';
        IF v_bad>0 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: id_item_postventa tiene una FK no registrada';
        END IF;
        SELECT COUNT(*) INTO v_bad FROM information_schema.statistics
          WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
            AND column_name='id_item_postventa'
            AND index_name<>'idx_inv_evt_item_postventa_32';
        IF v_bad>0 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: id_item_postventa tiene índices no registrados';
        END IF;
      END IF;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='COLUMN:pedidos_retorno_fisico:id_solicitud_postventa';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_table FROM information_schema.tables
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico';
    IF v_table=1 THEN
      SELECT COUNT(*) INTO v_count FROM information_schema.columns
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
          AND column_name='id_solicitud_postventa';
      IF v_count=1 THEN
        SELECT COUNT(*) INTO v_ok FROM information_schema.columns
          WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
            AND column_name='id_solicitud_postventa' AND data_type='int'
            AND locate('unsigned',lower(column_type))>0 AND is_nullable='YES';
        IF v_ok<>1 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: id_solicitud_postventa tiene una definición incompatible';
        END IF;
        SELECT COUNT(*) INTO v_rows FROM pedidos_retorno_fisico
          WHERE id_solicitud_postventa IS NOT NULL;
        IF v_rows>0 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: existen retornos vinculados a solicitudes postventa';
        END IF;
        SELECT COUNT(*) INTO v_bad FROM information_schema.key_column_usage
          WHERE constraint_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
            AND column_name='id_solicitud_postventa' AND referenced_table_name IS NOT NULL
            AND constraint_name<>'fk_retorno_postventa_32';
        IF v_bad>0 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: id_solicitud_postventa tiene una FK no registrada';
        END IF;
        SELECT COUNT(*) INTO v_bad FROM information_schema.statistics
          WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
            AND column_name='id_solicitud_postventa'
            AND index_name<>'uq_retorno_solicitud_postventa_32';
        IF v_bad>0 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: id_solicitud_postventa tiene índices no registrados';
        END IF;
      END IF;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='COLUMN:pedidos_retorno_fisico_recepciones:id_operacion';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_table FROM information_schema.tables
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones';
    IF v_table=1 THEN
      SELECT COUNT(*) INTO v_count FROM information_schema.columns
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
          AND column_name='id_operacion';
      IF v_count=1 THEN
        SELECT COUNT(*) INTO v_ok FROM information_schema.columns
          WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
            AND column_name='id_operacion' AND column_type='varchar(160)'
            AND is_nullable='YES';
        IF v_ok<>1 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: id_operacion de recepción tiene una definición incompatible';
        END IF;
        SELECT COUNT(*) INTO v_rows FROM pedidos_retorno_fisico_recepciones
          WHERE id_operacion IS NOT NULL;
        IF v_rows>0 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: existen operaciones de recepción que deben conservarse';
        END IF;
        SELECT COUNT(*) INTO v_bad FROM information_schema.statistics
          WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
            AND column_name='id_operacion'
            AND index_name<>'uq_retorno_recepcion_operacion';
        IF v_bad>0 THEN
          SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Reversión detenida: id_operacion de recepción tiene índices no registrados';
        END IF;
      END IF;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='INDEX:inventario_eventos:idx_inv_evt_item_postventa_32';
  IF v_owned=1 THEN
    SELECT COUNT(*),COALESCE(SUM(non_unique=1 AND seq_in_index=1
      AND column_name='id_item_postventa'),0) INTO v_count,v_ok
    FROM information_schema.statistics
    WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
      AND index_name='idx_inv_evt_item_postventa_32';
    IF v_count>0 AND (v_count<>1 OR v_ok<>1) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Reversión detenida: idx_inv_evt_item_postventa_32 tiene una definición incompatible';
    END IF;
  END IF;
  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='INDEX:pedidos_retorno_fisico:uq_retorno_solicitud_postventa_32';
  IF v_owned=1 THEN
    SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1
      AND column_name='id_solicitud_postventa'),0) INTO v_count,v_ok
    FROM information_schema.statistics
    WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
      AND index_name='uq_retorno_solicitud_postventa_32';
    IF v_count>0 AND (v_count<>1 OR v_ok<>1) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Reversión detenida: uq_retorno_solicitud_postventa_32 tiene una definición incompatible';
    END IF;
  END IF;
  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='INDEX:pedidos_retorno_fisico_recepciones:uq_retorno_recepcion_operacion';
  IF v_owned=1 THEN
    SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1
      AND column_name='id_operacion'),0) INTO v_count,v_ok
    FROM information_schema.statistics
    WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
      AND index_name='uq_retorno_recepcion_operacion';
    IF v_count>0 AND (v_count<>1 OR v_ok<>1) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Reversión detenida: uq_retorno_recepcion_operacion tiene una definición incompatible';
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='FOREIGN_KEY:inventario_eventos:fk_inv_evt_item_postventa_32';
  IF v_owned=1 THEN
    SELECT COUNT(*),COALESCE(SUM(
      rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.column_name='id_item_postventa' AND k.ordinal_position=1
      AND k.referenced_table_schema=DATABASE()
      AND k.referenced_table_name='solicitudes_postventa_items'
      AND k.referenced_column_name='id_item_postventa'
    ),0) INTO v_count,v_ok
    FROM information_schema.referential_constraints rc
    JOIN information_schema.key_column_usage k
      ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
     AND k.constraint_name=rc.constraint_name
    WHERE rc.constraint_schema=DATABASE() AND rc.table_name='inventario_eventos'
      AND rc.constraint_name='fk_inv_evt_item_postventa_32';
    IF v_count>0 AND (v_count<>1 OR v_ok<>1) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Reversión detenida: FK de inventario al ítem postventa incompatible';
    END IF;
  END IF;
  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='FOREIGN_KEY:pedidos_retorno_fisico:fk_retorno_postventa_32';
  IF v_owned=1 THEN
    SELECT COUNT(*),COALESCE(SUM(
      rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.column_name='id_solicitud_postventa' AND k.ordinal_position=1
      AND k.referenced_table_schema=DATABASE()
      AND k.referenced_table_name='solicitudes_postventa'
      AND k.referenced_column_name='id_solicitud_postventa'
    ),0) INTO v_count,v_ok
    FROM information_schema.referential_constraints rc
    JOIN information_schema.key_column_usage k
      ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
     AND k.constraint_name=rc.constraint_name
    WHERE rc.constraint_schema=DATABASE() AND rc.table_name='pedidos_retorno_fisico'
      AND rc.constraint_name='fk_retorno_postventa_32';
    IF v_count>0 AND (v_count<>1 OR v_ok<>1) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Reversión detenida: FK de retorno a postventa incompatible';
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='TABLE:pedidos_retorno_fisico_recepciones';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_table FROM information_schema.tables
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones';
    IF v_table=1 THEN
      SELECT COUNT(*) INTO v_ok FROM information_schema.tables
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
          AND engine='InnoDB' AND table_comment='Kloset Fase 3.2 created table';
      IF v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: la tabla de recepciones no coincide con la procedencia registrada';
      END IF;
      SELECT COUNT(*) INTO v_rows FROM pedidos_retorno_fisico_recepciones;
      IF v_rows>0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: existen recepciones físicas que deben conservarse';
      END IF;
      SELECT COUNT(*) INTO v_count FROM information_schema.columns
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones';
      SELECT COUNT(*) INTO v_ok FROM information_schema.columns
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
          AND (
            (column_name='id_recepcion' AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
            OR (column_name='id_retorno_item' AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
            OR (column_name='cantidad_recibida' AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
            OR (column_name='cantidad_apta' AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
            OR (column_name='cantidad_no_apta' AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
            OR (column_name='estado_inspeccion' AND column_type="enum('apta','no_apta','mixta')" AND is_nullable='NO')
            OR (column_name='fecha_recepcion' AND data_type='datetime' AND is_nullable='NO')
            OR (column_name='observaciones' AND column_type='varchar(1000)' AND is_nullable='YES')
            OR (column_name='id_usuario_verificacion' AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='YES')
            OR (column_name='id_operacion' AND column_type='varchar(160)' AND is_nullable='YES')
            OR (column_name='fecha_creacion' AND data_type='datetime' AND is_nullable='NO')
          );
      IF v_count<>11 OR v_ok<>11 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: estructura de la tabla de recepciones incompatible';
      END IF;
      SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1 AND column_name='id_recepcion'),0)
        INTO v_count,v_ok
      FROM information_schema.statistics
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
        AND index_name='PRIMARY';
      IF v_count<>1 OR v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: clave primaria de recepciones incompatible';
      END IF;
      SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1 AND column_name='id_operacion'),0)
        INTO v_count,v_ok
      FROM information_schema.statistics
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
        AND index_name='uq_retorno_recepcion_operacion';
      IF v_count<>1 OR v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: índice único de id_operacion incompatible';
      END IF;
      SELECT COUNT(*),COALESCE(SUM(non_unique=1 AND (
        (index_name='idx_retorno_recepcion_item_fecha_32' AND
          ((seq_in_index=1 AND column_name='id_retorno_item')
           OR (seq_in_index=2 AND column_name='fecha_recepcion')))
        OR (index_name='idx_retorno_recepcion_admin_32'
          AND seq_in_index=1 AND column_name='id_usuario_verificacion')
      )),0) INTO v_count,v_ok
      FROM information_schema.statistics
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
        AND index_name IN ('idx_retorno_recepcion_item_fecha_32','idx_retorno_recepcion_admin_32');
      IF v_count<>3 OR v_ok<>3 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: índices de la tabla de recepciones incompatibles';
      END IF;
      SELECT COUNT(*),COALESCE(SUM(
        (rc.constraint_name='fk_retorno_recepcion_item_32'
          AND rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
          AND k.column_name='id_retorno_item'
          AND k.referenced_table_name='pedidos_retorno_fisico_items'
          AND k.referenced_column_name='id_retorno_item')
        OR (rc.constraint_name='fk_retorno_recepcion_admin_32'
          AND rc.delete_rule='SET NULL' AND rc.update_rule IN ('RESTRICT','NO ACTION')
          AND k.column_name='id_usuario_verificacion'
          AND k.referenced_table_name='sistema_usuarios'
          AND k.referenced_column_name='id_usuario_sistema')
      ),0) INTO v_count,v_ok
      FROM information_schema.referential_constraints rc
      JOIN information_schema.key_column_usage k
        ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
       AND k.constraint_name=rc.constraint_name
      WHERE rc.constraint_schema=DATABASE()
        AND rc.table_name='pedidos_retorno_fisico_recepciones'
        AND rc.constraint_name IN ('fk_retorno_recepcion_item_32','fk_retorno_recepcion_admin_32');
      IF v_count<>2 OR v_ok<>2 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: claves foráneas de recepciones incompatibles';
      END IF;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='TABLE:pedidos_retorno_fisico_items';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_table FROM information_schema.tables
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_items';
    IF v_table=1 THEN
      SELECT COUNT(*) INTO v_ok FROM information_schema.tables
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_items'
          AND engine='InnoDB' AND table_comment='Kloset Fase 3.2 created table';
      IF v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: tabla de ítems no coincide con la procedencia registrada';
      END IF;
      SELECT COUNT(*) INTO v_rows FROM pedidos_retorno_fisico_items;
      IF v_rows>0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: existen ítems de retorno que deben conservarse';
      END IF;
      SELECT COUNT(*) INTO v_count FROM information_schema.columns
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_items';
      SELECT COUNT(*) INTO v_ok FROM information_schema.columns
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_items'
          AND (
            (column_name='id_retorno_item' AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
            OR (column_name='id_retorno' AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
            OR (column_name='id_pedido_item' AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
            OR (column_name='id_variante' AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
            OR (column_name='cantidad_esperada' AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
            OR (column_name='cantidad_apta' AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='YES')
            OR (column_name='cantidad_no_apta' AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='YES')
            OR (column_name='fecha_verificacion' AND data_type='datetime' AND is_nullable='YES')
          );
      IF v_count<>8 OR v_ok<>8 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: estructura de ítems de retorno incompatible';
      END IF;
      SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1 AND column_name='id_retorno_item'),0)
        INTO v_count,v_ok
      FROM information_schema.statistics
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_items'
        AND index_name='PRIMARY';
      IF v_count<>1 OR v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: clave primaria de ítems incompatible';
      END IF;
      SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND (
        (seq_in_index=1 AND column_name='id_retorno')
        OR (seq_in_index=2 AND column_name='id_pedido_item')
      )),0) INTO v_count,v_ok
      FROM information_schema.statistics
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_items'
        AND index_name='uq_retorno_item';
      IF v_count<>2 OR v_ok<>2 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: índice único de ítems de retorno incompatible';
      END IF;
      SELECT COUNT(*),COALESCE(SUM(
        (rc.constraint_name='fk_retorno_item_retorno_32'
          AND rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
          AND k.column_name='id_retorno'
          AND k.referenced_table_name='pedidos_retorno_fisico'
          AND k.referenced_column_name='id_retorno')
        OR (rc.constraint_name='fk_retorno_item_pedido_32'
          AND rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
          AND k.column_name='id_pedido_item'
          AND k.referenced_table_name='pedidos_items'
          AND k.referenced_column_name='id_pedido_item')
        OR (rc.constraint_name='fk_retorno_item_variante_32'
          AND rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
          AND k.column_name='id_variante'
          AND k.referenced_table_name='productos_variantes'
          AND k.referenced_column_name='id_variante')
      ),0) INTO v_count,v_ok
      FROM information_schema.referential_constraints rc
      JOIN information_schema.key_column_usage k
        ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
       AND k.constraint_name=rc.constraint_name
      WHERE rc.constraint_schema=DATABASE()
        AND rc.table_name='pedidos_retorno_fisico_items'
        AND rc.constraint_name IN (
          'fk_retorno_item_retorno_32','fk_retorno_item_pedido_32',
          'fk_retorno_item_variante_32'
        );
      IF v_count<>3 OR v_ok<>3 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: claves foráneas de ítems incompatibles';
      END IF;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='TABLE:pedidos_retorno_fisico';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_table FROM information_schema.tables
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico';
    IF v_table=1 THEN
      SELECT COUNT(*) INTO v_ok FROM information_schema.tables
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
          AND engine='InnoDB' AND table_comment='Kloset Fase 3.2 created table';
      IF v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: tabla de retorno no coincide con la procedencia registrada';
      END IF;
      SELECT COUNT(*) INTO v_rows FROM pedidos_retorno_fisico;
      IF v_rows>0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: existen retornos físicos que deben conservarse';
      END IF;
      SELECT COUNT(*) INTO v_count FROM information_schema.columns
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico';
      SELECT COUNT(*) INTO v_ok FROM information_schema.columns
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
          AND (
            (column_name='id_retorno' AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
            OR (column_name='id_pedido' AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
            OR (column_name='id_solicitud_postventa' AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='YES')
            OR (column_name='estado_retorno' AND column_type="enum('pendiente','completado')" AND is_nullable='NO')
            OR (column_name='id_usuario_registro' AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='YES')
            OR (column_name='id_usuario_verificacion' AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='YES')
            OR (column_name='fecha_creacion' AND data_type='datetime' AND is_nullable='NO')
            OR (column_name='fecha_completado' AND data_type='datetime' AND is_nullable='YES')
          );
      IF v_count<>8 OR v_ok<>8 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: estructura de retorno físico incompatible';
      END IF;
      SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1 AND column_name='id_retorno'),0)
        INTO v_count,v_ok
      FROM information_schema.statistics
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
        AND index_name='PRIMARY';
      IF v_count<>1 OR v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: clave primaria de retorno incompatible';
      END IF;
      SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1 AND column_name='id_pedido'),0)
        INTO v_count,v_ok
      FROM information_schema.statistics
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
        AND index_name='uq_retorno_pedido';
      IF v_count<>1 OR v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: índice único de pedido incompatible';
      END IF;
      SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1
        AND column_name='id_solicitud_postventa'),0) INTO v_count,v_ok
      FROM information_schema.statistics
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
        AND index_name='uq_retorno_solicitud_postventa_32';
      IF v_count<>1 OR v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: índice único de solicitud de retorno incompatible';
      END IF;
      SELECT COUNT(*),COALESCE(SUM(
        (rc.constraint_name='fk_retorno_pedido_32'
          AND rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
          AND k.column_name='id_pedido' AND k.referenced_table_name='pedidos'
          AND k.referenced_column_name='id_pedido')
        OR (rc.constraint_name='fk_retorno_registro_32'
          AND rc.delete_rule='SET NULL' AND rc.update_rule IN ('RESTRICT','NO ACTION')
          AND k.column_name='id_usuario_registro' AND k.referenced_table_name='sistema_usuarios'
          AND k.referenced_column_name='id_usuario_sistema')
        OR (rc.constraint_name='fk_retorno_verificacion_32'
          AND rc.delete_rule='SET NULL' AND rc.update_rule IN ('RESTRICT','NO ACTION')
          AND k.column_name='id_usuario_verificacion' AND k.referenced_table_name='sistema_usuarios'
          AND k.referenced_column_name='id_usuario_sistema')
        OR (rc.constraint_name='fk_retorno_postventa_32'
          AND rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
          AND k.column_name='id_solicitud_postventa' AND k.referenced_table_name='solicitudes_postventa'
          AND k.referenced_column_name='id_solicitud_postventa')
      ),0) INTO v_count,v_ok
      FROM information_schema.referential_constraints rc
      JOIN information_schema.key_column_usage k
        ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
       AND k.constraint_name=rc.constraint_name
      WHERE rc.constraint_schema=DATABASE()
        AND rc.table_name='pedidos_retorno_fisico'
        AND rc.constraint_name IN (
          'fk_retorno_pedido_32','fk_retorno_registro_32',
          'fk_retorno_verificacion_32','fk_retorno_postventa_32'
        );
      IF v_count<>4 OR v_ok<>4 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Reversión detenida: claves foráneas de retorno incompatibles';
      END IF;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_bad
  FROM information_schema.key_column_usage k
  WHERE k.constraint_schema=DATABASE()
    AND k.referenced_table_schema=DATABASE()
    AND (
      (k.referenced_table_name='pedidos_retorno_fisico'
        AND NOT (k.table_name='pedidos_retorno_fisico_items'
          AND k.constraint_name='fk_retorno_item_retorno_32'
          AND EXISTS (SELECT 1 FROM kls_fase32_objetos
            WHERE objeto='TABLE:pedidos_retorno_fisico_items')))
      OR (k.referenced_table_name='pedidos_retorno_fisico_items'
        AND NOT (k.table_name='pedidos_retorno_fisico_recepciones'
          AND k.constraint_name='fk_retorno_recepcion_item_32'
          AND EXISTS (SELECT 1 FROM kls_fase32_objetos
            WHERE objeto='TABLE:pedidos_retorno_fisico_recepciones')))
    )
    AND k.referenced_column_name IS NOT NULL;
  IF v_bad>0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: hay claves foráneas externas hacia tablas que se eliminarían';
  END IF;

  SELECT COUNT(*) INTO v_bad
  FROM information_schema.key_column_usage
  WHERE referenced_table_schema=DATABASE()
    AND referenced_table_name='pedidos_retorno_fisico_recepciones'
    AND referenced_column_name IS NOT NULL
    AND NOT (
      constraint_schema=DATABASE()
      AND table_name='pedidos_retorno_fisico_recepciones'
    );
  IF v_bad>0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Reversión detenida: hay claves foráneas externas hacia la tabla de recepciones físicas';
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='FOREIGN_KEY:inventario_eventos:fk_inv_evt_item_postventa_32';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_count FROM information_schema.referential_constraints
      WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
        AND constraint_name='fk_inv_evt_item_postventa_32';
    IF v_count=1 THEN
      ALTER TABLE inventario_eventos DROP FOREIGN KEY fk_inv_evt_item_postventa_32;
    END IF;
  END IF;
  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='FOREIGN_KEY:pedidos_retorno_fisico:fk_retorno_postventa_32';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_count FROM information_schema.referential_constraints
      WHERE constraint_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
        AND constraint_name='fk_retorno_postventa_32';
    IF v_count=1 THEN
      ALTER TABLE pedidos_retorno_fisico DROP FOREIGN KEY fk_retorno_postventa_32;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='INDEX:inventario_eventos:idx_inv_evt_item_postventa_32';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_count FROM information_schema.statistics
      WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
        AND index_name='idx_inv_evt_item_postventa_32';
    IF v_count>0 THEN
      ALTER TABLE inventario_eventos DROP INDEX idx_inv_evt_item_postventa_32;
    END IF;
  END IF;
  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='INDEX:pedidos_retorno_fisico:uq_retorno_solicitud_postventa_32';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_count FROM information_schema.statistics
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
        AND index_name='uq_retorno_solicitud_postventa_32';
    IF v_count>0 THEN
      ALTER TABLE pedidos_retorno_fisico DROP INDEX uq_retorno_solicitud_postventa_32;
    END IF;
  END IF;
  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='INDEX:pedidos_retorno_fisico_recepciones:uq_retorno_recepcion_operacion';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_count FROM information_schema.statistics
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
        AND index_name='uq_retorno_recepcion_operacion';
    IF v_count>0 THEN
      ALTER TABLE pedidos_retorno_fisico_recepciones
        DROP INDEX uq_retorno_recepcion_operacion;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='COLUMN:solicitudes_postventa_items:cantidad_reembolsada';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_count FROM information_schema.columns
      WHERE table_schema=DATABASE() AND table_name='solicitudes_postventa_items'
        AND column_name='cantidad_reembolsada';
    IF v_count=1 THEN
      ALTER TABLE solicitudes_postventa_items DROP COLUMN cantidad_reembolsada;
    END IF;
  END IF;
  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='COLUMN:solicitudes_postventa_items:importe_reembolsado';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_count FROM information_schema.columns
      WHERE table_schema=DATABASE() AND table_name='solicitudes_postventa_items'
        AND column_name='importe_reembolsado';
    IF v_count=1 THEN
      ALTER TABLE solicitudes_postventa_items DROP COLUMN importe_reembolsado;
    END IF;
  END IF;
  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='COLUMN:inventario_eventos:id_item_postventa';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_count FROM information_schema.columns
      WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
        AND column_name='id_item_postventa';
    IF v_count=1 THEN
      ALTER TABLE inventario_eventos DROP COLUMN id_item_postventa;
    END IF;
  END IF;
  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='COLUMN:pedidos_retorno_fisico:id_solicitud_postventa';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_count FROM information_schema.columns
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
        AND column_name='id_solicitud_postventa';
    IF v_count=1 THEN
      ALTER TABLE pedidos_retorno_fisico DROP COLUMN id_solicitud_postventa;
    END IF;
  END IF;
  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='COLUMN:pedidos_retorno_fisico_recepciones:id_operacion';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_count FROM information_schema.columns
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
        AND column_name='id_operacion';
    IF v_count=1 THEN
      ALTER TABLE pedidos_retorno_fisico_recepciones DROP COLUMN id_operacion;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='TABLE:pedidos_retorno_fisico_recepciones';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_count FROM information_schema.tables
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones';
    IF v_count=1 THEN
      DROP TABLE pedidos_retorno_fisico_recepciones;
    END IF;
  END IF;
  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='TABLE:pedidos_retorno_fisico_items';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_count FROM information_schema.tables
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_items';
    IF v_count=1 THEN
      DROP TABLE pedidos_retorno_fisico_items;
    END IF;
  END IF;
  SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
    WHERE objeto='TABLE:pedidos_retorno_fisico';
  IF v_owned=1 THEN
    SELECT COUNT(*) INTO v_count FROM information_schema.tables
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico';
    IF v_count=1 THEN
      DROP TABLE pedidos_retorno_fisico;
    END IF;
  END IF;

  DROP TABLE kls_fase32_objetos;
END$$

CALL kls_revert_postventa_reembolsos_inventario_32()$$
DROP PROCEDURE kls_revert_postventa_reembolsos_inventario_32$$

DELIMITER ;
