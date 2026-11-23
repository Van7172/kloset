ALTER TABLE pedidos
  MODIFY estado_pedido ENUM(
    'pagado','en_preparacion','enviado','en_reparto','entregado','reembolsado','cancelado'
  ) NOT NULL DEFAULT 'pagado';

ALTER TABLE reembolsos_postventa
  ADD COLUMN IF NOT EXISTS tipo_reembolso ENUM('total','parcial') NOT NULL DEFAULT 'total' AFTER importe_reembolso;
