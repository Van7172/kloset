-- Kloset · Fase 3.2 · distribución de reembolsos y recepciones físicas.
-- Aplicar en mantenimiento, sin operaciones concurrentes de inventario,
-- sin DDL concurrente y con una copia de seguridad reciente verificada.
-- No realiza backfill de reembolsos ni de eventos históricos.
-- La aplicación de esta migración no realiza movimientos de inventario.
-- Ejecutar el archivo completo con un cliente MariaDB que procese DELIMITER;
-- database/preparar_entrega.php solo ejecuta la migración local consolidada.

DELIMITER $$

DROP PROCEDURE IF EXISTS kls_aplicar_postventa_reembolsos_inventario_32$$

CREATE PROCEDURE kls_aplicar_postventa_reembolsos_inventario_32()
BEGIN
  DECLARE v_count INT DEFAULT 0;
  DECLARE v_ok INT DEFAULT 0;
  DECLARE v_named INT DEFAULT 0;
  DECLARE v_owned INT DEFAULT 0;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.tables
  WHERE table_schema=DATABASE()
    AND table_name IN (
      'solicitudes_postventa','solicitudes_postventa_items','reembolsos_postventa',
      'cambios_postventa','inventario_eventos','productos_variantes','pedidos',
      'pedidos_items','sistema_usuarios'
    )
    AND engine='InnoDB';
  IF v_count <> 9 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: faltan tablas InnoDB requeridas';
  END IF;

  SELECT COUNT(*) INTO v_ok
  FROM information_schema.columns
  WHERE table_schema=DATABASE()
    AND (
      (table_name='solicitudes_postventa' AND column_name='id_solicitud_postventa'
        AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
      OR (table_name='solicitudes_postventa' AND column_name='id_pedido'
        AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
      OR (table_name='solicitudes_postventa_items' AND column_name='id_item_postventa'
        AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
      OR (table_name='solicitudes_postventa_items' AND column_name='id_solicitud_postventa'
        AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
      OR (table_name='solicitudes_postventa_items' AND column_name='id_pedido_item'
        AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
      OR (table_name='solicitudes_postventa_items' AND column_name='id_variante'
        AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
      OR (table_name='solicitudes_postventa_items' AND column_name='cantidad'
        AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
      OR (table_name='solicitudes_postventa_items' AND column_name='importe_item'
        AND column_type='decimal(10,2)' AND is_nullable='NO')
      OR (table_name='reembolsos_postventa' AND column_name='id_solicitud_postventa'
        AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO')
      OR (table_name='reembolsos_postventa' AND column_name='importe_reembolso'
        AND column_type='decimal(10,2)' AND is_nullable='NO')
      OR (table_name='productos_variantes' AND column_name='id_variante'
        AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
      OR (table_name='productos_variantes' AND column_name='stock_variante'
        AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
      OR (table_name='pedidos' AND column_name='id_pedido'
        AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
      OR (table_name='pedidos_items' AND column_name='id_pedido_item'
        AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
      OR (table_name='pedidos_items' AND column_name='id_variante'
        AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
      OR (table_name='inventario_eventos' AND column_name='id_variante'
        AND data_type='int' AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
      OR (table_name='inventario_eventos' AND column_name='id_solicitud_postventa'
        AND data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='YES')
      OR (table_name='inventario_eventos' AND column_name='id_operacion'
        AND column_type='varchar(160)' AND is_nullable='YES')
    );
  IF v_ok <> 18 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: tipos o nulabilidad incompatibles en tablas base';
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE()
    AND constraint_name IN (
      'fk_inv_evt_item_postventa_32','fk_retorno_pedido_32',
      'fk_retorno_registro_32','fk_retorno_verificacion_32',
      'fk_retorno_postventa_32','fk_retorno_item_retorno_32',
      'fk_retorno_item_pedido_32','fk_retorno_item_variante_32',
      'fk_retorno_recepcion_item_32','fk_retorno_recepcion_admin_32'
    )
    AND NOT (
      (constraint_name='fk_inv_evt_item_postventa_32' AND table_name='inventario_eventos')
      OR (constraint_name IN ('fk_retorno_pedido_32','fk_retorno_registro_32',
          'fk_retorno_verificacion_32','fk_retorno_postventa_32')
          AND table_name='pedidos_retorno_fisico')
      OR (constraint_name IN ('fk_retorno_item_retorno_32','fk_retorno_item_pedido_32',
          'fk_retorno_item_variante_32') AND table_name='pedidos_retorno_fisico_items')
      OR (constraint_name IN ('fk_retorno_recepcion_item_32','fk_retorno_recepcion_admin_32')
          AND table_name='pedidos_retorno_fisico_recepciones')
    );
  IF v_named>0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: un nombre de FK propuesto ya se usa en otra tabla';
  END IF;

  SELECT COUNT(*) INTO v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE()
    AND table_name='reembolsos_postventa'
    AND index_name='uq_reembolso_solicitud'
    AND non_unique=0
    AND seq_in_index=1
    AND column_name='id_solicitud_postventa';
  IF v_ok <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: falta uq_reembolso_solicitud';
  END IF;

  SELECT COUNT(*), COALESCE(SUM(
      non_unique=0 AND seq_in_index=1 AND column_name='id_operacion'
    ),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE()
    AND table_name='inventario_eventos'
    AND index_name='uq_inventario_operacion';
  IF v_count <> 1 OR v_ok <> 1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: uq_inventario_operacion no tiene la definición requerida';
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.tables
  WHERE table_schema=DATABASE() AND table_name='kls_fase32_objetos'
    AND engine='InnoDB'
    AND table_comment='Kloset Fase 3.2 object ownership ledger';
  IF v_count=0 THEN
    SELECT COUNT(*) INTO v_ok
    FROM information_schema.tables
    WHERE table_schema=DATABASE() AND table_name='kls_fase32_objetos';
    IF v_ok>0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: kls_fase32_objetos existe con otra procedencia';
    END IF;
    CREATE TABLE kls_fase32_objetos (
      objeto VARCHAR(190) NOT NULL,
      PRIMARY KEY (objeto)
    ) ENGINE=InnoDB COMMENT='Kloset Fase 3.2 object ownership ledger';
  END IF;

  SELECT COUNT(*) INTO v_ok
  FROM information_schema.columns
  WHERE table_schema=DATABASE() AND table_name='kls_fase32_objetos'
    AND column_name='objeto' AND column_type='varchar(190)' AND is_nullable='NO';
  SELECT COUNT(*) INTO v_count
  FROM information_schema.columns
  WHERE table_schema=DATABASE() AND table_name='kls_fase32_objetos';
  IF v_ok<>1 OR v_count<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: estructura del registro de procedencia incompatible';
  END IF;
  SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1 AND column_name='objeto'),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='kls_fase32_objetos'
    AND index_name='PRIMARY';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: clave del registro de procedencia incompatible';
  END IF;
  SELECT COUNT(*) INTO v_count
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
  IF v_count>0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: hay objetos de procedencia desconocida en el registro';
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.columns
  WHERE table_schema=DATABASE()
    AND (
      (table_name='solicitudes_postventa_items' AND column_name='cantidad_reembolsada'
        AND NOT (data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='YES'))
      OR (table_name='solicitudes_postventa_items' AND column_name='importe_reembolsado'
        AND NOT (column_type='decimal(10,2)' AND is_nullable='YES'))
      OR (table_name='inventario_eventos' AND column_name='id_item_postventa'
        AND NOT (data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='YES'))
      OR (table_name='pedidos_retorno_fisico' AND column_name='id_solicitud_postventa'
        AND NOT (data_type='int' AND locate('unsigned',lower(column_type))>0 AND is_nullable='YES'))
    );
  IF v_count>0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: una columna nueva existente tiene una definición incompatible';
  END IF;

  SELECT COUNT(*),COALESCE(SUM(non_unique=1 AND seq_in_index=1
    AND column_name='id_item_postventa'),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='idx_inv_evt_item_postventa_32';
  IF v_count>0 AND (v_count<>1 OR v_ok<>1) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: idx_inv_evt_item_postventa_32 ya existe con otra definición';
  END IF;

  SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1
    AND column_name='id_solicitud_postventa'),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
    AND index_name='uq_retorno_solicitud_postventa_32';
  IF v_count>0 AND (v_count<>1 OR v_ok<>1) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: uq_retorno_solicitud_postventa_32 ya existe con otra definición';
  END IF;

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
      SET MESSAGE_TEXT='Fase 3.2 detenida: fk_inv_evt_item_postventa_32 ya existe con otra definición';
  END IF;
  SELECT COUNT(*) INTO v_count
  FROM information_schema.key_column_usage
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND column_name='id_item_postventa' AND referenced_table_name IS NOT NULL
    AND constraint_name<>'fk_inv_evt_item_postventa_32';
  IF v_count>0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: id_item_postventa ya tiene una FK con otro nombre';
  END IF;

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
      SET MESSAGE_TEXT='Fase 3.2 detenida: fk_retorno_postventa_32 ya existe con otra definición';
  END IF;
  SELECT COUNT(*) INTO v_count
  FROM information_schema.key_column_usage
  WHERE constraint_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
    AND column_name='id_solicitud_postventa' AND referenced_table_name IS NOT NULL
    AND constraint_name<>'fk_retorno_postventa_32';
  IF v_count>0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: el retorno postventa ya tiene una FK con otro nombre';
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.columns
  WHERE table_schema=DATABASE()
    AND table_name='solicitudes_postventa_items'
    AND column_name='cantidad_reembolsada';
  IF v_count=0 THEN
    INSERT IGNORE INTO kls_fase32_objetos (objeto)
      VALUES ('COLUMN:solicitudes_postventa_items:cantidad_reembolsada');
    ALTER TABLE solicitudes_postventa_items
      ADD COLUMN cantidad_reembolsada INT UNSIGNED NULL AFTER cantidad;
  ELSE
    SELECT COUNT(*) INTO v_ok
    FROM information_schema.columns
    WHERE table_schema=DATABASE() AND table_name='solicitudes_postventa_items'
      AND column_name='cantidad_reembolsada'
      AND data_type='int' AND locate('unsigned',lower(column_type))>0
      AND is_nullable='YES';
    IF v_ok<>1 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: cantidad_reembolsada tiene una definición incompatible';
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.columns
  WHERE table_schema=DATABASE()
    AND table_name='solicitudes_postventa_items'
    AND column_name='importe_reembolsado';
  IF v_count=0 THEN
    INSERT IGNORE INTO kls_fase32_objetos (objeto)
      VALUES ('COLUMN:solicitudes_postventa_items:importe_reembolsado');
    ALTER TABLE solicitudes_postventa_items
      ADD COLUMN importe_reembolsado DECIMAL(10,2) NULL AFTER importe_item;
  ELSE
    SELECT COUNT(*) INTO v_ok
    FROM information_schema.columns
    WHERE table_schema=DATABASE() AND table_name='solicitudes_postventa_items'
      AND column_name='importe_reembolsado'
      AND column_type='decimal(10,2)' AND is_nullable='YES';
    IF v_ok<>1 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: importe_reembolsado tiene una definición incompatible';
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.columns
  WHERE table_schema=DATABASE()
    AND table_name='inventario_eventos'
    AND column_name='id_item_postventa';
  IF v_count=0 THEN
    INSERT IGNORE INTO kls_fase32_objetos (objeto)
      VALUES ('COLUMN:inventario_eventos:id_item_postventa');
    ALTER TABLE inventario_eventos
      ADD COLUMN id_item_postventa INT UNSIGNED NULL AFTER id_solicitud_postventa;
  ELSE
    SELECT COUNT(*) INTO v_ok
    FROM information_schema.columns
    WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
      AND column_name='id_item_postventa'
      AND data_type='int' AND locate('unsigned',lower(column_type))>0
      AND is_nullable='YES';
    IF v_ok<>1 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: id_item_postventa del evento tiene una definición incompatible';
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE()
    AND constraint_name='fk_inv_evt_item_postventa_32'
    AND table_name<>'inventario_eventos';
  IF v_named>0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: el nombre fk_inv_evt_item_postventa_32 ya se usa en otra tabla';
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
    AND index_name='idx_inv_evt_item_postventa_32';
  IF v_count=0 THEN
    INSERT IGNORE INTO kls_fase32_objetos (objeto)
      VALUES ('INDEX:inventario_eventos:idx_inv_evt_item_postventa_32');
    ALTER TABLE inventario_eventos
      ADD INDEX idx_inv_evt_item_postventa_32 (id_item_postventa);
  ELSE
    SELECT COUNT(*),COALESCE(SUM(non_unique=1 AND seq_in_index=1 AND column_name='id_item_postventa'),0)
      INTO v_count,v_ok
    FROM information_schema.statistics
    WHERE table_schema=DATABASE() AND table_name='inventario_eventos'
      AND index_name='idx_inv_evt_item_postventa_32';
    IF v_count<>1 OR v_ok<>1 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: idx_inv_evt_item_postventa_32 tiene una definición incompatible';
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
    AND constraint_name='fk_inv_evt_item_postventa_32';
  IF v_count=0 THEN
    SELECT COUNT(*) INTO v_ok
    FROM information_schema.key_column_usage
    WHERE constraint_schema=DATABASE() AND table_name='inventario_eventos'
      AND column_name='id_item_postventa' AND referenced_table_name IS NOT NULL;
    IF v_ok>0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: id_item_postventa ya tiene una relación con otro nombre';
    END IF;
    INSERT IGNORE INTO kls_fase32_objetos (objeto)
      VALUES ('FOREIGN_KEY:inventario_eventos:fk_inv_evt_item_postventa_32');
    ALTER TABLE inventario_eventos
      ADD CONSTRAINT fk_inv_evt_item_postventa_32
      FOREIGN KEY (id_item_postventa)
      REFERENCES solicitudes_postventa_items(id_item_postventa)
      ON DELETE RESTRICT ON UPDATE RESTRICT;
  ELSE
    SELECT COUNT(*),COALESCE(SUM(
        rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
        AND k.column_name='id_item_postventa' AND k.ordinal_position=1
        AND k.referenced_table_schema=DATABASE()
        AND k.referenced_table_name='solicitudes_postventa_items'
        AND k.referenced_column_name='id_item_postventa'
      ),0)
      INTO v_count,v_ok
    FROM information_schema.referential_constraints rc
    JOIN information_schema.key_column_usage k
      ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
     AND k.constraint_name=rc.constraint_name
    WHERE rc.constraint_schema=DATABASE() AND rc.table_name='inventario_eventos'
      AND rc.constraint_name='fk_inv_evt_item_postventa_32';
    IF v_count<>1 OR v_ok<>1 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: FK de ítem postventa del evento incompatible';
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.tables
  WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico';
  IF v_count=0 THEN
    INSERT IGNORE INTO kls_fase32_objetos (objeto)
      VALUES ('TABLE:pedidos_retorno_fisico');
    CREATE TABLE pedidos_retorno_fisico (
      id_retorno INT UNSIGNED NOT NULL AUTO_INCREMENT,
      id_pedido INT NOT NULL,
      id_solicitud_postventa INT UNSIGNED NULL,
      estado_retorno ENUM('pendiente','completado') NOT NULL DEFAULT 'pendiente',
      id_usuario_registro INT NULL,
      id_usuario_verificacion INT NULL,
      fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
      fecha_completado DATETIME NULL,
      PRIMARY KEY (id_retorno),
      UNIQUE KEY uq_retorno_pedido (id_pedido),
      UNIQUE KEY uq_retorno_solicitud_postventa_32 (id_solicitud_postventa),
      CONSTRAINT fk_retorno_pedido_32 FOREIGN KEY (id_pedido)
        REFERENCES pedidos(id_pedido) ON DELETE RESTRICT ON UPDATE RESTRICT,
      CONSTRAINT fk_retorno_registro_32 FOREIGN KEY (id_usuario_registro)
        REFERENCES sistema_usuarios(id_usuario_sistema) ON DELETE SET NULL ON UPDATE RESTRICT,
      CONSTRAINT fk_retorno_verificacion_32 FOREIGN KEY (id_usuario_verificacion)
        REFERENCES sistema_usuarios(id_usuario_sistema) ON DELETE SET NULL ON UPDATE RESTRICT,
      CONSTRAINT fk_retorno_postventa_32 FOREIGN KEY (id_solicitud_postventa)
        REFERENCES solicitudes_postventa(id_solicitud_postventa) ON DELETE RESTRICT ON UPDATE RESTRICT
    ) ENGINE=InnoDB COMMENT='Kloset Fase 3.2 created table';
  ELSE
    SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
      WHERE objeto='TABLE:pedidos_retorno_fisico';
    IF v_owned=1 THEN
      SELECT COUNT(*) INTO v_ok FROM information_schema.tables
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
          AND table_comment='Kloset Fase 3.2 created table';
      IF v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Fase 3.2 detenida: la procedencia de pedidos_retorno_fisico cambió';
      END IF;
    END IF;
    SELECT COUNT(*) INTO v_ok
    FROM information_schema.tables
    WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
      AND engine='InnoDB';
    IF v_ok<>1 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: pedidos_retorno_fisico no usa InnoDB';
    END IF;

    SELECT COUNT(*) INTO v_ok
    FROM information_schema.columns
    WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
      AND (
        (column_name='id_retorno' AND data_type='int'
          AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO'
          AND locate('auto_increment',lower(extra))>0)
        OR (column_name='id_pedido' AND data_type='int'
          AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
        OR (column_name='estado_retorno'
          AND column_type="enum('pendiente','completado')" AND is_nullable='NO')
        OR (column_name='id_usuario_registro' AND data_type='int'
          AND locate('unsigned',lower(column_type))=0 AND is_nullable='YES')
        OR (column_name='id_usuario_verificacion' AND data_type='int'
          AND locate('unsigned',lower(column_type))=0 AND is_nullable='YES')
        OR (column_name='fecha_creacion' AND data_type='datetime' AND is_nullable='NO')
        OR (column_name='fecha_completado' AND data_type='datetime' AND is_nullable='YES')
      );
    IF v_ok<>7 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: columnas existentes de pedidos_retorno_fisico incompatibles';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM information_schema.columns
    WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
      AND column_name='id_solicitud_postventa';
    IF v_count=0 THEN
      INSERT IGNORE INTO kls_fase32_objetos (objeto)
        VALUES ('COLUMN:pedidos_retorno_fisico:id_solicitud_postventa');
      ALTER TABLE pedidos_retorno_fisico
        ADD COLUMN id_solicitud_postventa INT UNSIGNED NULL AFTER id_pedido;
    ELSE
      SELECT COUNT(*) INTO v_ok
      FROM information_schema.columns
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
        AND column_name='id_solicitud_postventa'
        AND data_type='int' AND locate('unsigned',lower(column_type))>0
        AND is_nullable='YES';
      IF v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Fase 3.2 detenida: id_solicitud_postventa del retorno incompatible';
      END IF;
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM information_schema.statistics
    WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
      AND index_name='uq_retorno_solicitud_postventa_32';
    IF v_count=0 THEN
      INSERT IGNORE INTO kls_fase32_objetos (objeto)
        VALUES ('INDEX:pedidos_retorno_fisico:uq_retorno_solicitud_postventa_32');
      ALTER TABLE pedidos_retorno_fisico
        ADD UNIQUE KEY uq_retorno_solicitud_postventa_32 (id_solicitud_postventa);
    ELSE
      SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1
        AND column_name='id_solicitud_postventa'),0)
        INTO v_count,v_ok
      FROM information_schema.statistics
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
        AND index_name='uq_retorno_solicitud_postventa_32';
      IF v_count<>1 OR v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Fase 3.2 detenida: índice uq_retorno_solicitud_postventa_32 incompatible';
      END IF;
    END IF;

    SELECT COUNT(*) INTO v_named
    FROM information_schema.referential_constraints
    WHERE constraint_schema=DATABASE()
      AND constraint_name='fk_retorno_postventa_32'
      AND table_name<>'pedidos_retorno_fisico';
    IF v_named>0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: fk_retorno_postventa_32 ya se usa en otra tabla';
    END IF;
    SELECT COUNT(*) INTO v_count
    FROM information_schema.referential_constraints
    WHERE constraint_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
      AND constraint_name='fk_retorno_postventa_32';
    IF v_count=0 THEN
      SELECT COUNT(*) INTO v_ok
      FROM information_schema.key_column_usage
      WHERE constraint_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
        AND column_name='id_solicitud_postventa' AND referenced_table_name IS NOT NULL;
      IF v_ok>0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Fase 3.2 detenida: id_solicitud_postventa del retorno ya tiene otra FK';
      END IF;
      INSERT IGNORE INTO kls_fase32_objetos (objeto)
        VALUES ('FOREIGN_KEY:pedidos_retorno_fisico:fk_retorno_postventa_32');
      ALTER TABLE pedidos_retorno_fisico
        ADD CONSTRAINT fk_retorno_postventa_32
        FOREIGN KEY (id_solicitud_postventa)
        REFERENCES solicitudes_postventa(id_solicitud_postventa)
        ON DELETE RESTRICT ON UPDATE RESTRICT;
    ELSE
      SELECT COUNT(*),COALESCE(SUM(
          rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
          AND k.column_name='id_solicitud_postventa' AND k.ordinal_position=1
          AND k.referenced_table_schema=DATABASE()
          AND k.referenced_table_name='solicitudes_postventa'
          AND k.referenced_column_name='id_solicitud_postventa'
        ),0)
        INTO v_count,v_ok
      FROM information_schema.referential_constraints rc
      JOIN information_schema.key_column_usage k
        ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
       AND k.constraint_name=rc.constraint_name
      WHERE rc.constraint_schema=DATABASE() AND rc.table_name='pedidos_retorno_fisico'
        AND rc.constraint_name='fk_retorno_postventa_32';
      IF v_count<>1 OR v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Fase 3.2 detenida: FK de retorno a postventa incompatible';
      END IF;
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_ok
  FROM information_schema.columns
  WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
    AND (
      (column_name='id_retorno' AND data_type='int'
        AND locate('unsigned',lower(column_type))>0 AND is_nullable='NO'
        AND locate('auto_increment',lower(extra))>0)
      OR (column_name='id_pedido' AND data_type='int'
        AND locate('unsigned',lower(column_type))=0 AND is_nullable='NO')
      OR (column_name='id_solicitud_postventa' AND data_type='int'
        AND locate('unsigned',lower(column_type))>0 AND is_nullable='YES')
      OR (column_name='estado_retorno'
        AND column_type="enum('pendiente','completado')" AND is_nullable='NO')
      OR (column_name='id_usuario_registro' AND data_type='int'
        AND locate('unsigned',lower(column_type))=0 AND is_nullable='YES')
      OR (column_name='id_usuario_verificacion' AND data_type='int'
        AND locate('unsigned',lower(column_type))=0 AND is_nullable='YES')
      OR (column_name='fecha_creacion' AND data_type='datetime' AND is_nullable='NO')
      OR (column_name='fecha_completado' AND data_type='datetime' AND is_nullable='YES')
    );
  IF v_ok<>8 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: alguna columna de pedidos_retorno_fisico es incompatible';
  END IF;

  SELECT COUNT(*),COALESCE(SUM(seq_in_index=1 AND column_name='id_retorno'),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
    AND index_name='PRIMARY';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: clave primaria de retorno físico incompatible';
  END IF;
  SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1 AND column_name='id_pedido'),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico'
    AND index_name='uq_retorno_pedido';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: el índice único de pedido del retorno es incompatible';
  END IF;

  SELECT COUNT(*),COALESCE(SUM(
      rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.column_name='id_pedido' AND k.ordinal_position=1
      AND k.referenced_table_schema=DATABASE()
      AND k.referenced_table_name='pedidos' AND k.referenced_column_name='id_pedido'
    ),0) INTO v_count,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='pedidos_retorno_fisico'
    AND k.column_name='id_pedido';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: FK del pedido en retorno físico incompatible';
  END IF;

  SELECT COUNT(*),COALESCE(SUM(
      rc.delete_rule='SET NULL' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.column_name='id_usuario_registro' AND k.ordinal_position=1
      AND k.referenced_table_schema=DATABASE()
      AND k.referenced_table_name='sistema_usuarios'
      AND k.referenced_column_name='id_usuario_sistema'
    ),0) INTO v_count,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='pedidos_retorno_fisico'
    AND k.column_name='id_usuario_registro';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: FK de registro del retorno incompatible';
  END IF;

  SELECT COUNT(*),COALESCE(SUM(
      rc.delete_rule='SET NULL' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.column_name='id_usuario_verificacion' AND k.ordinal_position=1
      AND k.referenced_table_schema=DATABASE()
      AND k.referenced_table_name='sistema_usuarios'
      AND k.referenced_column_name='id_usuario_sistema'
    ),0) INTO v_count,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='pedidos_retorno_fisico'
    AND k.column_name='id_usuario_verificacion';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: FK de verificación del retorno incompatible';
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.tables
  WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_items';
  IF v_count=0 THEN
    INSERT IGNORE INTO kls_fase32_objetos (objeto)
      VALUES ('TABLE:pedidos_retorno_fisico_items');
    CREATE TABLE pedidos_retorno_fisico_items (
      id_retorno_item INT UNSIGNED NOT NULL AUTO_INCREMENT,
      id_retorno INT UNSIGNED NOT NULL,
      id_pedido_item INT NOT NULL,
      id_variante INT NOT NULL,
      cantidad_esperada INT UNSIGNED NOT NULL,
      cantidad_apta INT UNSIGNED NULL,
      cantidad_no_apta INT UNSIGNED NULL,
      fecha_verificacion DATETIME NULL,
      PRIMARY KEY (id_retorno_item),
      UNIQUE KEY uq_retorno_item (id_retorno,id_pedido_item),
      CONSTRAINT fk_retorno_item_retorno_32 FOREIGN KEY (id_retorno)
        REFERENCES pedidos_retorno_fisico(id_retorno) ON DELETE RESTRICT ON UPDATE RESTRICT,
      CONSTRAINT fk_retorno_item_pedido_32 FOREIGN KEY (id_pedido_item)
        REFERENCES pedidos_items(id_pedido_item) ON DELETE RESTRICT ON UPDATE RESTRICT,
      CONSTRAINT fk_retorno_item_variante_32 FOREIGN KEY (id_variante)
        REFERENCES productos_variantes(id_variante) ON DELETE RESTRICT ON UPDATE RESTRICT
    ) ENGINE=InnoDB COMMENT='Kloset Fase 3.2 created table';
  ELSE
    SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
      WHERE objeto='TABLE:pedidos_retorno_fisico_items';
    IF v_owned=1 THEN
      SELECT COUNT(*) INTO v_ok FROM information_schema.tables
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_items'
          AND table_comment='Kloset Fase 3.2 created table';
      IF v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Fase 3.2 detenida: la procedencia de pedidos_retorno_fisico_items cambió';
      END IF;
    END IF;
    SELECT COUNT(*) INTO v_ok
    FROM information_schema.tables
    WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_items'
      AND engine='InnoDB';
    IF v_ok<>1 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: pedidos_retorno_fisico_items no usa InnoDB';
    END IF;
    SELECT COUNT(*) INTO v_ok
    FROM information_schema.columns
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
    IF v_ok<>8 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: columnas de pedidos_retorno_fisico_items incompatibles';
    END IF;
  END IF;

  SELECT COUNT(*),COALESCE(SUM(seq_in_index=1 AND column_name='id_retorno_item'),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_items'
    AND index_name='PRIMARY';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: clave primaria de ítems de retorno incompatible';
  END IF;
  SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND (
        (seq_in_index=1 AND column_name='id_retorno')
        OR (seq_in_index=2 AND column_name='id_pedido_item')
    )),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_items'
    AND index_name='uq_retorno_item';
  IF v_count<>2 OR v_ok<>2 THEN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: uq_retorno_item tiene una definición incompatible';
  END IF;

  SELECT COUNT(*),COALESCE(SUM(
        rc.delete_rule IN ('RESTRICT','CASCADE')
        AND rc.update_rule IN ('RESTRICT','NO ACTION')
        AND k.column_name='id_retorno' AND k.ordinal_position=1
        AND k.referenced_table_schema=DATABASE()
        AND k.referenced_table_name='pedidos_retorno_fisico'
        AND k.referenced_column_name='id_retorno'
    ),0) INTO v_count,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='pedidos_retorno_fisico_items'
    AND k.column_name='id_retorno';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: FK de cabecera en ítems de retorno incompatible';
  END IF;

  SELECT COUNT(*),COALESCE(SUM(
        rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
        AND k.column_name='id_pedido_item' AND k.ordinal_position=1
        AND k.referenced_table_schema=DATABASE()
        AND k.referenced_table_name='pedidos_items'
        AND k.referenced_column_name='id_pedido_item'
    ),0) INTO v_count,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='pedidos_retorno_fisico_items'
    AND k.column_name='id_pedido_item';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: FK de línea de pedido en retorno incompatible';
  END IF;

  SELECT COUNT(*),COALESCE(SUM(
        rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
        AND k.column_name='id_variante' AND k.ordinal_position=1
        AND k.referenced_table_schema=DATABASE()
        AND k.referenced_table_name='productos_variantes'
        AND k.referenced_column_name='id_variante'
    ),0) INTO v_count,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE() AND rc.table_name='pedidos_retorno_fisico_items'
    AND k.column_name='id_variante';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: FK de variante en retorno incompatible';
  END IF;

  SELECT COUNT(*) INTO v_named
  FROM information_schema.referential_constraints
  WHERE constraint_schema=DATABASE()
    AND constraint_name IN (
      'fk_retorno_recepcion_item_32','fk_retorno_recepcion_admin_32'
    )
    AND table_name<>'pedidos_retorno_fisico_recepciones';
  IF v_named>0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: nombres de FK de recepción ya utilizados en otra tabla';
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.tables
  WHERE table_schema=DATABASE()
    AND table_name='pedidos_retorno_fisico_recepciones';
  IF v_count=0 THEN
    INSERT IGNORE INTO kls_fase32_objetos (objeto)
      VALUES ('TABLE:pedidos_retorno_fisico_recepciones');
    CREATE TABLE pedidos_retorno_fisico_recepciones (
      id_recepcion INT UNSIGNED NOT NULL AUTO_INCREMENT,
      id_retorno_item INT UNSIGNED NOT NULL,
      cantidad_recibida INT UNSIGNED NOT NULL,
      cantidad_apta INT UNSIGNED NOT NULL,
      cantidad_no_apta INT UNSIGNED NOT NULL,
      estado_inspeccion ENUM('apta','no_apta','mixta') NOT NULL,
      fecha_recepcion DATETIME NOT NULL,
      observaciones VARCHAR(1000) NULL,
      id_usuario_verificacion INT NULL,
      id_operacion VARCHAR(160) NULL,
      fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
      PRIMARY KEY (id_recepcion),
      KEY idx_retorno_recepcion_item_fecha_32 (id_retorno_item,fecha_recepcion),
      KEY idx_retorno_recepcion_admin_32 (id_usuario_verificacion),
      UNIQUE KEY uq_retorno_recepcion_operacion (id_operacion),
      CONSTRAINT fk_retorno_recepcion_item_32 FOREIGN KEY (id_retorno_item)
        REFERENCES pedidos_retorno_fisico_items(id_retorno_item)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
      CONSTRAINT fk_retorno_recepcion_admin_32 FOREIGN KEY (id_usuario_verificacion)
        REFERENCES sistema_usuarios(id_usuario_sistema)
        ON DELETE SET NULL ON UPDATE RESTRICT
    ) ENGINE=InnoDB COMMENT='Kloset Fase 3.2 created table';
  ELSE
    SELECT COUNT(*) INTO v_owned FROM kls_fase32_objetos
      WHERE objeto='TABLE:pedidos_retorno_fisico_recepciones';
    IF v_owned=1 THEN
      SELECT COUNT(*) INTO v_ok FROM information_schema.tables
        WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
          AND table_comment='Kloset Fase 3.2 created table';
      IF v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Fase 3.2 detenida: la procedencia de la tabla de recepciones cambió';
      END IF;
    END IF;
    SELECT COUNT(*) INTO v_ok
    FROM information_schema.tables
    WHERE table_schema=DATABASE()
      AND table_name='pedidos_retorno_fisico_recepciones'
      AND engine='InnoDB';
    IF v_ok<>1 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: pedidos_retorno_fisico_recepciones no usa InnoDB';
    END IF;
    SELECT COUNT(*) INTO v_count
    FROM information_schema.columns
    WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
      AND column_name='id_operacion';
    IF v_count=0 THEN
      INSERT IGNORE INTO kls_fase32_objetos (objeto)
        VALUES ('COLUMN:pedidos_retorno_fisico_recepciones:id_operacion');
      ALTER TABLE pedidos_retorno_fisico_recepciones
        ADD COLUMN id_operacion VARCHAR(160) NULL AFTER id_usuario_verificacion;
    ELSE
      SELECT COUNT(*) INTO v_ok
      FROM information_schema.columns
      WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
        AND column_name='id_operacion'
        AND column_type='varchar(160)' AND is_nullable='YES';
      IF v_ok<>1 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT='Fase 3.2 detenida: id_operacion de recepción tiene una definición incompatible';
      END IF;
    END IF;
    SELECT COUNT(*),COALESCE(SUM(non_unique=0 AND seq_in_index=1
      AND column_name='id_operacion'),0)
      INTO v_count,v_ok
    FROM information_schema.statistics
    WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
      AND index_name='uq_retorno_recepcion_operacion';
    IF v_count=0 THEN
      INSERT IGNORE INTO kls_fase32_objetos (objeto)
        VALUES ('INDEX:pedidos_retorno_fisico_recepciones:uq_retorno_recepcion_operacion');
      ALTER TABLE pedidos_retorno_fisico_recepciones
        ADD UNIQUE KEY uq_retorno_recepcion_operacion (id_operacion);
    ELSEIF v_count<>1 OR v_ok<>1 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: uq_retorno_recepcion_operacion tiene una definición incompatible';
    END IF;
    SELECT COUNT(*) INTO v_ok
    FROM information_schema.columns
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
    IF v_ok<>11 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Fase 3.2 detenida: columnas de recepciones incompatibles';
    END IF;
  END IF;

  SELECT COUNT(*),COALESCE(SUM(
      non_unique=1 AND (
        (seq_in_index=1 AND column_name='id_retorno_item')
        OR (seq_in_index=2 AND column_name='fecha_recepcion')
      )
    ),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
    AND index_name='idx_retorno_recepcion_item_fecha_32';
  IF v_count<>2 OR v_ok<>2 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: índice de recepción por ítem incompatible';
  END IF;

  SELECT COUNT(*),COALESCE(SUM(
      non_unique=1 AND seq_in_index=1 AND column_name='id_usuario_verificacion'
    ),0)
    INTO v_count,v_ok
  FROM information_schema.statistics
  WHERE table_schema=DATABASE() AND table_name='pedidos_retorno_fisico_recepciones'
    AND index_name='idx_retorno_recepcion_admin_32';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: índice de administrador de recepción incompatible';
  END IF;

  SELECT COUNT(*),COALESCE(SUM(
      rc.delete_rule='RESTRICT' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.column_name='id_retorno_item' AND k.ordinal_position=1
      AND k.referenced_table_schema=DATABASE()
      AND k.referenced_table_name='pedidos_retorno_fisico_items'
      AND k.referenced_column_name='id_retorno_item'
    ),0)
    INTO v_count,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE()
    AND rc.table_name='pedidos_retorno_fisico_recepciones'
    AND rc.constraint_name='fk_retorno_recepcion_item_32';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: FK de recepción al retorno incompatible';
  END IF;

  SELECT COUNT(*),COALESCE(SUM(
      rc.delete_rule='SET NULL' AND rc.update_rule IN ('RESTRICT','NO ACTION')
      AND k.column_name='id_usuario_verificacion' AND k.ordinal_position=1
      AND k.referenced_table_schema=DATABASE()
      AND k.referenced_table_name='sistema_usuarios'
      AND k.referenced_column_name='id_usuario_sistema'
    ),0)
    INTO v_count,v_ok
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
   AND k.constraint_name=rc.constraint_name
  WHERE rc.constraint_schema=DATABASE()
    AND rc.table_name='pedidos_retorno_fisico_recepciones'
    AND rc.constraint_name='fk_retorno_recepcion_admin_32';
  IF v_count<>1 OR v_ok<>1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: FK de responsable de recepción incompatible';
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM information_schema.key_column_usage
  WHERE constraint_schema=DATABASE()
    AND table_name='inventario_eventos'
    AND column_name='id_item_postventa'
    AND referenced_table_name IS NOT NULL
    AND constraint_name<>'fk_inv_evt_item_postventa_32';
  IF v_count>0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Fase 3.2 detenida: existe otra relación sobre id_item_postventa en inventario_eventos';
  END IF;
END$$

CALL kls_aplicar_postventa_reembolsos_inventario_32()$$
DROP PROCEDURE kls_aplicar_postventa_reembolsos_inventario_32$$

DELIMITER ;
