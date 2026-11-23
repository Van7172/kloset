ALTER TABLE solicitudes_postventa
  MODIFY estado_solicitud ENUM(
    'pendiente_revision',
    'en_revision',
    'aprobada',
    'en_proceso',
    'completada',
    'rechazada',
    'reembolso_en_proceso',
    'reembolso_realizado',
    'cambio_en_preparacion',
    'cambio_enviado',
    'cambio_en_reparto'
  ) NOT NULL DEFAULT 'pendiente_revision';