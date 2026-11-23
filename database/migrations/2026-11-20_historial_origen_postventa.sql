ALTER TABLE historial_estados_pedidos
  ADD COLUMN IF NOT EXISTS origen_historial_estado_pedido VARCHAR(30) NULL AFTER estado_historial_estado_pedido,
  ADD COLUMN IF NOT EXISTS id_solicitud_postventa INT UNSIGNED NULL AFTER origen_historial_estado_pedido;
