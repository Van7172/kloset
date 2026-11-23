# Diccionario de datos ACTUAL de kloset_bd

Este documento describe exclusivamente el esquema observado en la instancia local `kloset_bd` el 2026-11-23: 38 tablas, 311 columnas, 59 claves foráneas y 121 índices. No incorpora entidades, columnas ni relaciones propuestas. No contiene filas de clientes, pedidos ni otros datos de negocio.

Las columnas, índices, claves foráneas, acciones referenciales y motores se consultaron en `information_schema`. Todas las tablas observadas usan InnoDB. Las intercalaciones observadas se mezclan entre `utf8mb4_general_ci` y `utf8mb4_unicode_ci`; no se normalizaron durante esta auditoría.

## `avatares_3d`

**Propósito:** Configuración de avatar guardada por usuario; `parametros_avatar_3d` se valida como JSON.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_avatar_3d` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_usuario_sistema` | `int(11)` | NO | `(NULL)` | UNI |  |
| `url_modelo_base_avatar_3d` | `varchar(500)` | YES | `NULL` |  |  |
| `parametros_avatar_3d` | `longtext` | YES | `NULL` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |

**Índices:**
- `PRIMARY` (UNIQUE): id_avatar_3d
- `uq_usuario_avatar_3d` (UNIQUE): id_usuario_sistema

**Claves foráneas:**
- `fk_avatar_3d_usuario` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE CASCADE`, `ON UPDATE CASCADE`.

**CHECK:**
- `parametros_avatar_3d`: ``json_valid(`parametros_avatar_3d`)``

## `cambios_postventa`

**Propósito:** Reemplazos de variantes por cada artículo de una solicitud de cambio.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_cambio_postventa` | `int(10) unsigned` | NO | `(NULL)` | PRI | auto_increment |
| `id_solicitud_postventa` | `int(10) unsigned` | NO | `(NULL)` | MUL |  |
| `id_item_postventa` | `int(10) unsigned` | NO | `(NULL)` | UNI |  |
| `id_variante_original` | `int(11)` | NO | `(NULL)` | MUL |  |
| `id_variante_reemplazo` | `int(11)` | NO | `(NULL)` | MUL |  |
| `cantidad` | `int(10) unsigned` | NO | `(NULL)` |  |  |
| `codigo_confirmacion_hash` | `varchar(255)` | YES | `NULL` |  |  |
| `codigo_confirmacion_cifrado` | `text` | YES | `NULL` |  |  |
| `codigo_confirmacion_intentos` | `tinyint(3) unsigned` | NO | `0` |  |  |
| `codigo_confirmacion_usado_en` | `datetime` | YES | `NULL` |  |  |
| `estado_cambio` | `enum('aprobado','en_proceso','completado')` | NO | `'aprobado'` |  |  |
| `fecha_preparacion` | `datetime` | YES | `NULL` |  |  |
| `fecha_reparto` | `datetime` | YES | `NULL` |  |  |
| `fecha_completado` | `datetime` | YES | `NULL` |  |  |

**Índices:**
- `fk_cambio_postventa_original` (INDEX): id_variante_original
- `fk_cambio_postventa_reemplazo` (INDEX): id_variante_reemplazo
- `fk_cambio_postventa_solicitud` (INDEX): id_solicitud_postventa
- `PRIMARY` (UNIQUE): id_cambio_postventa
- `uq_cambio_item` (UNIQUE): id_item_postventa

**Claves foráneas:**
- `fk_cambio_postventa_item` (id_item_postventa) → `solicitudes_postventa_items` (id_item_postventa); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_cambio_postventa_original` (id_variante_original) → `productos_variantes` (id_variante); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_cambio_postventa_reemplazo` (id_variante_reemplazo) → `productos_variantes` (id_variante); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_cambio_postventa_solicitud` (id_solicitud_postventa) → `solicitudes_postventa` (id_solicitud_postventa); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.

## `carritos`

**Propósito:** Carrito único por usuario.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_carrito` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_usuario_sistema` | `int(11)` | NO | `(NULL)` | UNI |  |
| `estado_carrito` | `enum('activo','convertido')` | NO | `'activo'` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |

**Índices:**
- `PRIMARY` (UNIQUE): id_carrito
- `uq_usuario_carrito` (UNIQUE): id_usuario_sistema

**Claves foráneas:**
- `fk_carrito_usuario` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE CASCADE`, `ON UPDATE CASCADE`.

## `carritos_items`

**Propósito:** Cantidades de variantes en cada carrito.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_carrito_item` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_carrito` | `int(11)` | NO | `(NULL)` | MUL |  |
| `id_variante` | `int(11)` | NO | `(NULL)` | MUL |  |
| `cantidad_carrito_item` | `int(11)` | NO | `1` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |

**Índices:**
- `fk_carrito_item_variante` (INDEX): id_variante
- `idx_carrito_item_carrito` (INDEX): id_carrito
- `PRIMARY` (UNIQUE): id_carrito_item
- `uq_carrito_variante` (UNIQUE): id_carrito, id_variante

**Claves foráneas:**
- `fk_carrito_item_carrito` (id_carrito) → `carritos` (id_carrito); `ON DELETE CASCADE`, `ON UPDATE CASCADE`.
- `fk_carrito_item_variante` (id_variante) → `productos_variantes` (id_variante); `ON DELETE RESTRICT`, `ON UPDATE CASCADE`.

## `categorias`

**Propósito:** Categorías de catálogo.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_categoria` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `nombre_categoria` | `varchar(80)` | NO | `(NULL)` | UNI |  |
| `url_categoria` | `varchar(120)` | NO | `(NULL)` | UNI |  |
| `descripcion_categoria` | `text` | YES | `NULL` |  |  |
| `url_imagen_categoria` | `varchar(255)` | YES | `NULL` |  |  |
| `estado_categoria` | `enum('activo','inactivo')` | NO | `'activo'` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |

**Índices:**
- `PRIMARY` (UNIQUE): id_categoria
- `uq_nombre_categoria` (UNIQUE): nombre_categoria
- `uq_url_categoria` (UNIQUE): url_categoria

## `codigos_verificacion`

**Propósito:** Códigos y datos temporales de registro/recuperación.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_codigo_verificacion` | `bigint(20) unsigned` | NO | `(NULL)` | PRI | auto_increment |
| `tipo_codigo` | `enum('recuperacion','registro')` | NO | `(NULL)` | MUL |  |
| `id_usuario_sistema` | `int(11)` | YES | `NULL` | MUL |  |
| `nombre_registro` | `varchar(120)` | YES | `NULL` |  |  |
| `correo_codigo` | `varchar(150)` | NO | `(NULL)` |  |  |
| `contrasena_hash` | `varchar(255)` | YES | `NULL` |  |  |
| `codigo_hash` | `varchar(255)` | NO | `(NULL)` |  |  |
| `expira_en` | `datetime` | NO | `(NULL)` |  |  |
| `intentos` | `tinyint(3) unsigned` | NO | `0` |  |  |
| `solicitado_en` | `datetime` | NO | `current_timestamp()` |  |  |
| `usado_en` | `datetime` | YES | `NULL` |  |  |

**Índices:**
- `idx_codigo_usuario` (INDEX): id_usuario_sistema, tipo_codigo, solicitado_en
- `PRIMARY` (UNIQUE): id_codigo_verificacion
- `uq_codigo_tipo_correo` (UNIQUE): tipo_codigo, correo_codigo

**Claves foráneas:**
- `fk_codigo_usuario` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE CASCADE`, `ON UPDATE RESTRICT`.

## `contactos`

**Propósito:** Consultas externas y respuestas de contacto.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_contacto` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `tema_contacto` | `enum('talla','pedido','otro')` | NO | `(NULL)` |  |  |
| `nombre_contacto` | `varchar(120)` | NO | `(NULL)` |  |  |
| `correo_contacto` | `varchar(150)` | NO | `(NULL)` | MUL |  |
| `telefono_contacto` | `varchar(30)` | YES | `NULL` |  |  |
| `mensaje_contacto` | `text` | NO | `(NULL)` |  |  |
| `respuesta_contacto` | `text` | YES | `NULL` |  |  |
| `fecha_respuesta` | `datetime` | YES | `NULL` |  |  |
| `estado_contacto` | `enum('pendiente','atendida')` | NO | `'pendiente'` | MUL |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` | MUL |  |

**Índices:**
- `idx_contactos_correo` (INDEX): correo_contacto
- `idx_contactos_estado_fecha` (INDEX): estado_contacto, fecha_creacion
- `idx_contactos_fecha` (INDEX): fecha_creacion
- `PRIMARY` (UNIQUE): id_contacto

## `direcciones_envio_clientes`

**Propósito:** Direcciones de entrega guardadas por cliente.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_direccion_envio` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_usuario_sistema` | `int(11)` | NO | `(NULL)` | MUL |  |
| `nombre_direccion_cliente` | `varchar(80)` | NO | `'Dirección'` |  |  |
| `tipo_direccion_cliente` | `varchar(30)` | NO | `'Casa'` |  |  |
| `direccion_envio_cliente` | `varchar(255)` | NO | `(NULL)` |  |  |
| `ciudad_envio_cliente` | `varchar(100)` | NO | `(NULL)` |  |  |
| `departamento_envio_cliente` | `varchar(80)` | NO | `'Lima Metropolitana'` |  |  |
| `referencia_envio_cliente` | `varchar(255)` | YES | `NULL` |  |  |
| `telefono_envio_cliente` | `varchar(30)` | YES | `NULL` |  |  |
| `predeterminada_envio_cliente` | `tinyint(1)` | NO | `0` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |
| `activa_envio_cliente` | `tinyint(1)` | NO | `1` |  |  |

**Índices:**
- `idx_direccion_usuario` (INDEX): id_usuario_sistema
- `PRIMARY` (UNIQUE): id_direccion_envio

**Claves foráneas:**
- `fk_direccion_envio_usuario` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE CASCADE`, `ON UPDATE CASCADE`.

## `favoritos_clientes`

**Propósito:** Relación de productos favoritos por cliente.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_usuario_sistema` | `int(11)` | NO | `(NULL)` | PRI |  |
| `id_producto` | `int(11)` | NO | `(NULL)` | PRI |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |

**Índices:**
- `idx_favoritos_producto` (INDEX): id_producto
- `PRIMARY` (UNIQUE): id_usuario_sistema, id_producto

**Claves foráneas:**
- `fk_favoritos_producto` (id_producto) → `productos` (id_producto); `ON DELETE CASCADE`, `ON UPDATE RESTRICT`.
- `fk_favoritos_usuario` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE CASCADE`, `ON UPDATE RESTRICT`.

## `historial_estados_pedidos`

**Propósito:** Eventos de estado de pedidos.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_historial_estado_pedido` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_pedido` | `int(11)` | NO | `(NULL)` | MUL |  |
| `id_usuario_sistema` | `int(11)` | YES | `NULL` | MUL |  |
| `estado_anterior_historial` | `varchar(30)` | YES | `NULL` |  |  |
| `estado_historial_estado_pedido` | `varchar(30)` | NO | `(NULL)` |  |  |
| `origen_historial_estado_pedido` | `varchar(30)` | YES | `NULL` |  |  |
| `id_solicitud_postventa` | `int(10) unsigned` | YES | `NULL` |  |  |
| `comentario_historial_estado_pedido` | `varchar(255)` | YES | `NULL` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |

**Índices:**
- `fk_historial_usuario_admin` (INDEX): id_usuario_sistema
- `idx_historial_pedido` (INDEX): id_pedido
- `PRIMARY` (UNIQUE): id_historial_estado_pedido

**Claves foráneas:**
- `fk_historial_pedido` (id_pedido) → `pedidos` (id_pedido); `ON DELETE CASCADE`, `ON UPDATE CASCADE`.
- `fk_historial_usuario_admin` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE SET NULL`, `ON UPDATE CASCADE`.

## `historial_solicitudes_postventa`

**Propósito:** Eventos de estado de postventa.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_historial_postventa` | `int(10) unsigned` | NO | `(NULL)` | PRI | auto_increment |
| `id_solicitud_postventa` | `int(10) unsigned` | NO | `(NULL)` | MUL |  |
| `id_usuario_sistema` | `int(11)` | YES | `NULL` | MUL |  |
| `estado_anterior` | `varchar(30)` | YES | `NULL` |  |  |
| `estado_nuevo` | `varchar(30)` | NO | `(NULL)` |  |  |
| `comentario` | `text` | YES | `NULL` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |

**Índices:**
- `fk_historial_postventa_usuario` (INDEX): id_usuario_sistema
- `idx_historial_postventa_solicitud` (INDEX): id_solicitud_postventa, fecha_creacion
- `PRIMARY` (UNIQUE): id_historial_postventa

**Claves foráneas:**
- `fk_historial_postventa_solicitud` (id_solicitud_postventa) → `solicitudes_postventa` (id_solicitud_postventa); `ON DELETE CASCADE`, `ON UPDATE RESTRICT`.
- `fk_historial_postventa_usuario` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE SET NULL`, `ON UPDATE RESTRICT`.

## `inventario_eventos`

**Propósito:** Trazabilidad de movimientos de inventario.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_evento` | `bigint(20) unsigned` | NO | `(NULL)` | PRI | auto_increment |
| `id_variante` | `int(11)` | NO | `(NULL)` | MUL |  |
| `tipo_evento` | `varchar(30)` | NO | `(NULL)` |  |  |
| `id_usuario_sistema` | `int(11)` | YES | `NULL` | MUL |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` | MUL |  |
| `cantidad` | `int(10) unsigned` | YES | `NULL` |  |  |
| `stock_anterior` | `int(10) unsigned` | YES | `NULL` |  |  |
| `stock_posterior` | `int(10) unsigned` | YES | `NULL` |  |  |
| `motivo` | `varchar(255)` | YES | `NULL` |  |  |
| `id_pedido` | `int(11)` | YES | `NULL` | MUL |  |
| `id_solicitud_postventa` | `int(10) unsigned` | YES | `NULL` | MUL |  |
| `id_item_postventa` | `int(10) unsigned` | YES | `NULL` | MUL |  |
| `id_operacion` | `varchar(160)` | YES | `NULL` | UNI |  |

**Índices:**
- `fk_inv_evt_variante_retencion` (INDEX): id_variante
- `fk_inventario_evento_usuario` (INDEX): id_usuario_sistema
- `idx_inv_evt_item_postventa_32` (INDEX): id_item_postventa
- `idx_inventario_evento_fecha` (INDEX): fecha_creacion
- `idx_inventario_pedido` (INDEX): id_pedido
- `idx_inventario_solicitud` (INDEX): id_solicitud_postventa
- `PRIMARY` (UNIQUE): id_evento
- `uq_inventario_operacion` (UNIQUE): id_operacion

**Claves foráneas:**
- `fk_inv_evt_item_postventa_32` (id_item_postventa) → `solicitudes_postventa_items` (id_item_postventa); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_inv_evt_pedido_retencion` (id_pedido) → `pedidos` (id_pedido); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_inv_evt_solicitud_retencion` (id_solicitud_postventa) → `solicitudes_postventa` (id_solicitud_postventa); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_inv_evt_variante_retencion` (id_variante) → `productos_variantes` (id_variante); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_inventario_evento_usuario` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE SET NULL`, `ON UPDATE RESTRICT`.

## `kls_fase32_objetos`

**Propósito:** Ledger auxiliar de objetos asociados a una migración de Fase 3.2.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `objeto` | `varchar(190)` | NO | `(NULL)` | PRI |  |

**Índices:**
- `PRIMARY` (UNIQUE): objeto

## `notificaciones`

**Propósito:** Notificaciones internas asociadas opcionalmente a pedido o contacto.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_notificacion` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_usuario_sistema` | `int(11)` | NO | `(NULL)` | MUL |  |
| `id_pedido` | `int(11)` | YES | `NULL` | MUL |  |
| `mensaje_notificacion` | `varchar(255)` | NO | `(NULL)` |  |  |
| `leido_notificacion` | `tinyint(1)` | NO | `0` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `id_contacto` | `int(11)` | YES | `NULL` | MUL |  |

**Índices:**
- `fk_notificacion_pedido` (INDEX): id_pedido
- `idx_notificacion_contacto` (INDEX): id_contacto
- `idx_notificacion_usuario` (INDEX): id_usuario_sistema
- `PRIMARY` (UNIQUE): id_notificacion

**Claves foráneas:**
- `fk_notificacion_contacto` (id_contacto) → `contactos` (id_contacto); `ON DELETE SET NULL`, `ON UPDATE RESTRICT`.
- `fk_notificacion_pedido` (id_pedido) → `pedidos` (id_pedido); `ON DELETE SET NULL`, `ON UPDATE CASCADE`.
- `fk_notificacion_usuario` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE CASCADE`, `ON UPDATE CASCADE`.

## `pagos`

**Propósito:** Registro de pagos simulados asociados a pedidos.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_pago` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_pedido` | `int(11)` | NO | `(NULL)` | UNI |  |
| `metodo_pago` | `varchar(30)` | NO | `(NULL)` |  |  |
| `marca_pago` | `varchar(20)` | YES | `NULL` |  |  |
| `ultimos_digitos_pago` | `varchar(4)` | YES | `NULL` |  |  |
| `monto_pago` | `decimal(10,2)` | NO | `(NULL)` |  |  |
| `estado_pago` | `varchar(20)` | NO | `(NULL)` |  |  |
| `id_transaccion_pasarela_pago` | `varchar(100)` | YES | `NULL` | UNI |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |

**Índices:**
- `PRIMARY` (UNIQUE): id_pago
- `uq_pago_transaccion` (UNIQUE): id_transaccion_pasarela_pago
- `uq_pedido_pago` (UNIQUE): id_pedido

**Claves foráneas:**
- `fk_pago_pedido` (id_pedido) → `pedidos` (id_pedido); `ON DELETE RESTRICT`, `ON UPDATE CASCADE`.

## `pedidos`

**Propósito:** Cabecera de pedido, estado, envío y códigos de entrega/anulación.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_pedido` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `codigo_pedido` | `varchar(30)` | YES | `NULL` | UNI |  |
| `id_usuario_sistema` | `int(11)` | NO | `(NULL)` | MUL |  |
| `id_direccion_envio` | `int(11)` | NO | `(NULL)` | MUL |  |
| `estado_pedido` | `enum('pagado','en_preparacion','enviado','en_reparto','entregado','reembolsado','cancelado')` | NO | `'pagado'` | MUL |  |
| `subtotal_pedido` | `decimal(10,2)` | NO | `(NULL)` |  |  |
| `total_pedido` | `decimal(10,2)` | NO | `(NULL)` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_pago_aprobado` | `datetime` | YES | `NULL` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |
| `transportista_pedido` | `varchar(120)` | YES | `NULL` |  |  |
| `entrega_estimada_pedido` | `date` | YES | `NULL` |  |  |
| `codigo_entrega_hash` | `varchar(255)` | YES | `NULL` |  |  |
| `codigo_entrega_cifrado` | `varchar(255)` | YES | `NULL` |  |  |
| `codigo_entrega_intentos` | `tinyint(3) unsigned` | NO | `0` |  |  |
| `codigo_entrega_usado_en` | `datetime` | YES | `NULL` |  |  |
| `codigo_anulacion_hash` | `varchar(255)` | YES | `NULL` |  |  |
| `codigo_anulacion_cifrado` | `varchar(255)` | YES | `NULL` |  |  |
| `codigo_anulacion_intentos` | `tinyint(3) unsigned` | NO | `0` |  |  |
| `codigo_anulacion_usado_en` | `datetime` | YES | `NULL` |  |  |

**Índices:**
- `fk_pedido_direccion_envio` (INDEX): id_direccion_envio
- `idx_pedido_estado` (INDEX): estado_pedido
- `idx_pedido_usuario` (INDEX): id_usuario_sistema
- `PRIMARY` (UNIQUE): id_pedido
- `uq_pedido_codigo_visible` (UNIQUE): codigo_pedido

**Claves foráneas:**
- `fk_pedido_direccion_envio` (id_direccion_envio) → `direcciones_envio_clientes` (id_direccion_envio); `ON DELETE RESTRICT`, `ON UPDATE CASCADE`.
- `fk_pedido_usuario` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE RESTRICT`, `ON UPDATE CASCADE`.

## `pedidos_items`

**Propósito:** Detalle de pedido con snapshots comerciales históricos.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_pedido_item` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_pedido` | `int(11)` | NO | `(NULL)` | MUL |  |
| `id_variante` | `int(11)` | NO | `(NULL)` | MUL |  |
| `cantidad_pedido_item` | `int(11)` | NO | `(NULL)` |  |  |
| `precio_unitario_pedido_item` | `decimal(10,2)` | NO | `(NULL)` |  |  |
| `nombre_producto_compra` | `varchar(150)` | YES | `NULL` |  |  |
| `nombre_color_compra` | `varchar(100)` | YES | `NULL` |  |  |
| `talla_compra` | `varchar(10)` | YES | `NULL` |  |  |
| `corte_compra` | `varchar(20)` | YES | `NULL` |  |  |
| `sku_compra` | `varchar(50)` | YES | `NULL` |  |  |

**Índices:**
- `fk_pedido_item_variante` (INDEX): id_variante
- `idx_pedido_item_pedido` (INDEX): id_pedido
- `PRIMARY` (UNIQUE): id_pedido_item

**Claves foráneas:**
- `fk_pedido_item_pedido` (id_pedido) → `pedidos` (id_pedido); `ON DELETE CASCADE`, `ON UPDATE CASCADE`.
- `fk_pedido_item_variante` (id_variante) → `productos_variantes` (id_variante); `ON DELETE RESTRICT`, `ON UPDATE CASCADE`.

## `pedidos_retorno_fisico`

**Propósito:** Cabecera de retorno físico de pedido/postventa.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_retorno` | `int(10) unsigned` | NO | `(NULL)` | PRI | auto_increment |
| `id_pedido` | `int(11)` | NO | `(NULL)` | UNI |  |
| `id_solicitud_postventa` | `int(10) unsigned` | YES | `NULL` | UNI |  |
| `estado_retorno` | `enum('pendiente','completado')` | NO | `'pendiente'` |  |  |
| `id_usuario_registro` | `int(11)` | YES | `NULL` | MUL |  |
| `id_usuario_verificacion` | `int(11)` | YES | `NULL` | MUL |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_completado` | `datetime` | YES | `NULL` |  |  |

**Índices:**
- `fk_retorno_registro_32` (INDEX): id_usuario_registro
- `fk_retorno_verificacion_32` (INDEX): id_usuario_verificacion
- `PRIMARY` (UNIQUE): id_retorno
- `uq_retorno_pedido` (UNIQUE): id_pedido
- `uq_retorno_solicitud_postventa_32` (UNIQUE): id_solicitud_postventa

**Claves foráneas:**
- `fk_retorno_pedido_32` (id_pedido) → `pedidos` (id_pedido); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_retorno_postventa_32` (id_solicitud_postventa) → `solicitudes_postventa` (id_solicitud_postventa); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_retorno_registro_32` (id_usuario_registro) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE SET NULL`, `ON UPDATE RESTRICT`.
- `fk_retorno_verificacion_32` (id_usuario_verificacion) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE SET NULL`, `ON UPDATE RESTRICT`.

## `pedidos_retorno_fisico_items`

**Propósito:** Artículos y cantidades esperadas/verificadas del retorno.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_retorno_item` | `int(10) unsigned` | NO | `(NULL)` | PRI | auto_increment |
| `id_retorno` | `int(10) unsigned` | NO | `(NULL)` | MUL |  |
| `id_pedido_item` | `int(11)` | NO | `(NULL)` | MUL |  |
| `id_variante` | `int(11)` | NO | `(NULL)` | MUL |  |
| `cantidad_esperada` | `int(10) unsigned` | NO | `(NULL)` |  |  |
| `cantidad_apta` | `int(10) unsigned` | YES | `NULL` |  |  |
| `cantidad_no_apta` | `int(10) unsigned` | YES | `NULL` |  |  |
| `fecha_verificacion` | `datetime` | YES | `NULL` |  |  |

**Índices:**
- `fk_retorno_item_pedido_32` (INDEX): id_pedido_item
- `fk_retorno_item_variante_32` (INDEX): id_variante
- `PRIMARY` (UNIQUE): id_retorno_item
- `uq_retorno_item` (UNIQUE): id_retorno, id_pedido_item

**Claves foráneas:**
- `fk_retorno_item_pedido_32` (id_pedido_item) → `pedidos_items` (id_pedido_item); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_retorno_item_retorno_32` (id_retorno) → `pedidos_retorno_fisico` (id_retorno); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_retorno_item_variante_32` (id_variante) → `productos_variantes` (id_variante); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.

## `pedidos_retorno_fisico_recepciones`

**Propósito:** Recepciones e inspecciones de artículos retornados.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_recepcion` | `int(10) unsigned` | NO | `(NULL)` | PRI | auto_increment |
| `id_retorno_item` | `int(10) unsigned` | NO | `(NULL)` | MUL |  |
| `cantidad_recibida` | `int(10) unsigned` | NO | `(NULL)` |  |  |
| `cantidad_apta` | `int(10) unsigned` | NO | `(NULL)` |  |  |
| `cantidad_no_apta` | `int(10) unsigned` | NO | `(NULL)` |  |  |
| `estado_inspeccion` | `enum('apta','no_apta','mixta')` | NO | `(NULL)` |  |  |
| `fecha_recepcion` | `datetime` | NO | `(NULL)` |  |  |
| `observaciones` | `varchar(1000)` | YES | `NULL` |  |  |
| `id_usuario_verificacion` | `int(11)` | YES | `NULL` | MUL |  |
| `id_operacion` | `varchar(160)` | YES | `NULL` | UNI |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |

**Índices:**
- `idx_retorno_recepcion_admin_32` (INDEX): id_usuario_verificacion
- `idx_retorno_recepcion_item_fecha_32` (INDEX): id_retorno_item, fecha_recepcion
- `PRIMARY` (UNIQUE): id_recepcion
- `uq_retorno_recepcion_operacion` (UNIQUE): id_operacion

**Claves foráneas:**
- `fk_retorno_recepcion_admin_32` (id_usuario_verificacion) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE SET NULL`, `ON UPDATE RESTRICT`.
- `fk_retorno_recepcion_item_32` (id_retorno_item) → `pedidos_retorno_fisico_items` (id_retorno_item); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.

## `perfiles_corporales`

**Propósito:** Medidas corporales guardadas por cliente y talla recomendada almacenada.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_perfil_corporal` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_usuario_sistema` | `int(11)` | NO | `(NULL)` | UNI |  |
| `estatura_perfil_corporal` | `decimal(5,2)` | NO | `(NULL)` |  |  |
| `pecho_perfil_corporal` | `decimal(5,2)` | NO | `(NULL)` |  |  |
| `cintura_perfil_corporal` | `decimal(5,2)` | NO | `(NULL)` |  |  |
| `cadera_perfil_corporal` | `decimal(5,2)` | NO | `(NULL)` |  |  |
| `talla_recomendada_perfil_corporal` | `varchar(10)` | YES | `NULL` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |

**Índices:**
- `PRIMARY` (UNIQUE): id_perfil_corporal
- `uq_usuario_perfil_corporal` (UNIQUE): id_usuario_sistema

**Claves foráneas:**
- `fk_perfil_corporal_usuario` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE CASCADE`, `ON UPDATE CASCADE`.

## `prendas_guardadas_clientes`

**Propósito:** Variantes guardadas para después por cliente.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_usuario_sistema` | `int(11)` | NO | `(NULL)` | PRI |  |
| `id_variante` | `int(11)` | NO | `(NULL)` | PRI |  |
| `cantidad` | `int(11)` | NO | `1` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |

**Índices:**
- `fk_guardados_variante` (INDEX): id_variante
- `PRIMARY` (UNIQUE): id_usuario_sistema, id_variante

**Claves foráneas:**
- `fk_guardados_usuario` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE CASCADE`, `ON UPDATE RESTRICT`.
- `fk_guardados_variante` (id_variante) → `productos_variantes` (id_variante); `ON DELETE CASCADE`, `ON UPDATE RESTRICT`.

## `productos`

**Propósito:** Catálogo de productos.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_producto` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_categoria` | `int(11)` | YES | `NULL` | MUL |  |
| `nombre_producto` | `varchar(150)` | NO | `(NULL)` |  |  |
| `url_producto` | `varchar(180)` | NO | `(NULL)` | UNI |  |
| `descripcion_producto` | `text` | YES | `NULL` |  |  |
| `precio_producto` | `decimal(10,2)` | NO | `(NULL)` |  |  |
| `estado_producto` | `enum('activo','inactivo')` | NO | `'activo'` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |

**Índices:**
- `idx_producto_categoria` (INDEX): id_categoria
- `PRIMARY` (UNIQUE): id_producto
- `uq_url_producto` (UNIQUE): url_producto

**Claves foráneas:**
- `fk_producto_categoria` (id_categoria) → `categorias` (id_categoria); `ON DELETE SET NULL`, `ON UPDATE CASCADE`.

## `productos_colores`

**Propósito:** Colores y claves de color por producto.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_color` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_producto` | `int(11)` | NO | `(NULL)` | MUL |  |
| `nombre_color` | `varchar(100)` | NO | `(NULL)` |  |  |
| `abreviatura_color` | `varchar(16)` | NO | `(NULL)` |  |  |
| `nombre_clave` | `varchar(100)` | NO | `(NULL)` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |

**Índices:**
- `PRIMARY` (UNIQUE): id_color
- `uq_color_producto_abreviatura` (UNIQUE): id_producto, abreviatura_color
- `uq_color_producto_id` (UNIQUE): id_producto, id_color
- `uq_color_producto_nombre` (UNIQUE): id_producto, nombre_clave

**Claves foráneas:**
- `fk_color_producto` (id_producto) → `productos` (id_producto); `ON DELETE CASCADE`, `ON UPDATE RESTRICT`.

## `productos_imagenes`

**Propósito:** Imágenes asociadas a producto y color.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_imagen` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_producto` | `int(11)` | NO | `(NULL)` | MUL |  |
| `id_color` | `int(11)` | NO | `(NULL)` | MUL |  |
| `url_imagen` | `varchar(500)` | NO | `(NULL)` |  |  |
| `orden_imagen` | `smallint(6)` | NO | `1` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `principal_imagen` | `tinyint(1)` | NO | `0` |  |  |

**Índices:**
- `fk_imagen_color_producto` (INDEX): id_producto, id_color
- `idx_imagen_color_orden` (INDEX): id_color, principal_imagen, orden_imagen
- `idx_producto_imagen_producto` (INDEX): id_producto
- `PRIMARY` (UNIQUE): id_imagen

**Claves foráneas:**
- `fk_imagen_color_producto` (id_producto, id_color) → `productos_colores` (id_producto, id_color); `ON DELETE CASCADE`, `ON UPDATE RESTRICT`.
- `fk_producto_imagen_producto` (id_producto) → `productos` (id_producto); `ON DELETE CASCADE`, `ON UPDATE CASCADE`.

## `productos_variantes`

**Propósito:** Combinaciones de color/talla/corte con SKU y stock.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_variante` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_producto` | `int(11)` | NO | `(NULL)` | MUL |  |
| `id_color` | `int(11)` | NO | `(NULL)` |  |  |
| `talla_variante` | `enum('XS','S','M','L','XL','XXL')` | NO | `(NULL)` |  |  |
| `corte_variante` | `enum('No aplica','Slim','Regular','Oversize')` | NO | `'No aplica'` |  |  |
| `sku_variante` | `varchar(50)` | NO | `(NULL)` | UNI |  |
| `stock_variante` | `int(11)` | NO | `0` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |

**Índices:**
- `idx_variante_producto` (INDEX): id_producto
- `PRIMARY` (UNIQUE): id_variante
- `uq_sku_variante` (UNIQUE): sku_variante
- `uq_variante_combinacion` (UNIQUE): id_producto, id_color, talla_variante, corte_variante
- `uq_variante_sku` (UNIQUE): sku_variante

**Claves foráneas:**
- `fk_variante_color_producto` (id_producto, id_color) → `productos_colores` (id_producto, id_color); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_variante_producto` (id_producto) → `productos` (id_producto); `ON DELETE CASCADE`, `ON UPDATE CASCADE`.

## `reembolsos_postventa`

**Propósito:** Registro de reembolso por solicitud de postventa.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_reembolso_postventa` | `int(10) unsigned` | NO | `(NULL)` | PRI | auto_increment |
| `id_solicitud_postventa` | `int(10) unsigned` | NO | `(NULL)` | UNI |  |
| `importe_reembolso` | `decimal(10,2)` | NO | `(NULL)` |  |  |
| `tipo_reembolso` | `enum('total','parcial')` | NO | `'total'` |  |  |
| `estado_reembolso` | `enum('aprobado','en_proceso','completado')` | NO | `'aprobado'` |  |  |
| `referencia_reembolso` | `varchar(100)` | YES | `NULL` |  |  |
| `fecha_completado` | `datetime` | YES | `NULL` |  |  |

**Índices:**
- `PRIMARY` (UNIQUE): id_reembolso_postventa
- `uq_reembolso_solicitud` (UNIQUE): id_solicitud_postventa

**Claves foráneas:**
- `fk_reembolso_postventa_solicitud` (id_solicitud_postventa) → `solicitudes_postventa` (id_solicitud_postventa); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.

## `secuencias_pedidos`

**Propósito:** Secuencia numérica anual para códigos de pedido.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `anio` | `smallint(5) unsigned` | NO | `(NULL)` | PRI |  |
| `ultimo_secuencial` | `int(10) unsigned` | NO | `(NULL)` |  |  |

**Índices:**
- `PRIMARY` (UNIQUE): anio

## `sistema_configuraciones`

**Propósito:** Configuración clave/valor del panel y la tienda.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_configuracion` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `llave_configuracion` | `varchar(100)` | NO | `(NULL)` | UNI |  |
| `valor_configuracion` | `text` | YES | `NULL` |  |  |
| `descripcion_configuracion` | `varchar(255)` | YES | `NULL` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |

**Índices:**
- `PRIMARY` (UNIQUE): id_configuracion
- `uq_llave_configuracion` (UNIQUE): llave_configuracion

## `sistema_migraciones`

**Propósito:** Registro de archivos de migración, revisión y SHA-256.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `archivo_migracion` | `varchar(190)` | NO | `(NULL)` | PRI |  |
| `revision_migracion` | `int(11)` | NO | `1` |  |  |
| `sha256_archivo` | `char(64)` | YES | `NULL` |  |  |
| `primera_ejecucion` | `datetime` | NO | `current_timestamp()` |  |  |
| `ultima_ejecucion` | `datetime` | NO | `current_timestamp()` |  |  |
| `descripcion_migracion` | `varchar(255)` | NO | `(NULL)` |  |  |

**Índices:**
- `PRIMARY` (UNIQUE): archivo_migracion

## `sistema_modulos`

**Propósito:** Módulos del panel administrativo.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_modulo` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `nombre_modulo` | `varchar(80)` | NO | `(NULL)` | UNI |  |
| `icono_modulo` | `varchar(60)` | YES | `NULL` |  |  |
| `orden_modulo` | `smallint(6)` | NO | `1` |  |  |
| `estado_modulo` | `enum('activo','inactivo')` | NO | `'activo'` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |

**Índices:**
- `PRIMARY` (UNIQUE): id_modulo
- `uq_nombre_modulo` (UNIQUE): nombre_modulo

## `sistema_roles`

**Propósito:** Roles del sistema.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_rol` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `nombre_rol` | `varchar(60)` | NO | `(NULL)` | UNI |  |
| `descripcion_rol` | `varchar(255)` | YES | `NULL` |  |  |
| `estado_rol` | `enum('activo','inactivo')` | NO | `'activo'` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |

**Índices:**
- `PRIMARY` (UNIQUE): id_rol
- `uq_nombre_rol` (UNIQUE): nombre_rol

## `sistema_secciones`

**Propósito:** Secciones del panel relacionadas con módulos.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_seccion` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_modulo` | `int(11)` | NO | `(NULL)` | MUL |  |
| `nombre_seccion` | `varchar(80)` | NO | `(NULL)` |  |  |
| `url_seccion` | `varchar(150)` | NO | `(NULL)` | UNI |  |
| `orden_seccion` | `smallint(6)` | NO | `1` |  |  |
| `estado_seccion` | `enum('activo','inactivo')` | NO | `'activo'` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |

**Índices:**
- `idx_seccion_modulo` (INDEX): id_modulo
- `PRIMARY` (UNIQUE): id_seccion
- `uq_url_seccion` (UNIQUE): url_seccion

**Claves foráneas:**
- `fk_seccion_modulo` (id_modulo) → `sistema_modulos` (id_modulo); `ON DELETE CASCADE`, `ON UPDATE CASCADE`.

## `sistema_usuarios`

**Propósito:** Usuarios de cliente y administración.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_usuario_sistema` | `int(11)` | NO | `(NULL)` | PRI | auto_increment |
| `id_rol` | `int(11)` | NO | `(NULL)` | MUL |  |
| `nombre_usuario_sistema` | `varchar(120)` | NO | `(NULL)` |  |  |
| `correo_usuario_sistema` | `varchar(150)` | NO | `(NULL)` | UNI |  |
| `telefono_usuario_sistema` | `varchar(30)` | YES | `NULL` |  |  |
| `contrasena_usuario_sistema` | `varchar(255)` | NO | `(NULL)` |  |  |
| `estado_usuario_sistema` | `enum('activo','inactivo')` | NO | `'activo'` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |
| `avisos_pedidos_usuario` | `tinyint(1)` | NO | `1` |  |  |
| `avisos_novedades_usuario` | `tinyint(1)` | NO | `0` |  |  |
| `admin_activo_unico` | `tinyint(4)` | YES | `NULL` | UNI | VIRTUAL GENERATED |

**Índices:**
- `idx_usuario_sistema_rol` (INDEX): id_rol
- `PRIMARY` (UNIQUE): id_usuario_sistema
- `uq_admin_activo_unico` (UNIQUE): admin_activo_unico
- `uq_correo_usuario_sistema` (UNIQUE): correo_usuario_sistema

**Claves foráneas:**
- `fk_usuario_sistema_rol` (id_rol) → `sistema_roles` (id_rol); `ON DELETE RESTRICT`, `ON UPDATE CASCADE`.

## `solicitudes_postventa`

**Propósito:** Solicitud de cambio o reembolso.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_solicitud_postventa` | `int(10) unsigned` | NO | `(NULL)` | PRI | auto_increment |
| `id_usuario_sistema` | `int(11)` | NO | `(NULL)` | MUL |  |
| `id_pedido` | `int(11)` | NO | `(NULL)` | UNI |  |
| `tipo_solicitud` | `enum('reembolso','cambio')` | NO | `(NULL)` |  |  |
| `estado_solicitud` | `enum('pendiente_revision','en_revision','aprobada','en_proceso','completada','rechazada','reembolso_en_proceso','reembolso_realizado','cambio_en_preparacion','cambio_enviado','cambio_en_reparto')` | NO | `'pendiente_revision'` | MUL |  |
| `motivo_solicitud` | `varchar(120)` | NO | `(NULL)` |  |  |
| `descripcion_solicitud` | `text` | NO | `(NULL)` |  |  |
| `importe_aprobado` | `decimal(10,2)` | YES | `NULL` |  |  |
| `motivo_rechazo` | `varchar(500)` | YES | `NULL` |  |  |
| `id_admin_resolucion` | `int(11)` | YES | `NULL` | MUL |  |
| `fecha_resolucion` | `datetime` | YES | `NULL` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |
| `fecha_actualizacion` | `datetime` | NO | `current_timestamp()` |  | on update current_timestamp() |

**Índices:**
- `fk_postventa_admin` (INDEX): id_admin_resolucion
- `idx_postventa_estado_fecha` (INDEX): estado_solicitud, fecha_creacion
- `idx_postventa_pedido` (INDEX): id_pedido
- `idx_postventa_usuario_fecha` (INDEX): id_usuario_sistema, fecha_creacion
- `PRIMARY` (UNIQUE): id_solicitud_postventa
- `uq_postventa_pedido` (UNIQUE): id_pedido

**Claves foráneas:**
- `fk_postventa_admin` (id_admin_resolucion) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE SET NULL`, `ON UPDATE RESTRICT`.
- `fk_postventa_pedido` (id_pedido) → `pedidos` (id_pedido); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_postventa_usuario` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.

## `solicitudes_postventa_evidencias`

**Propósito:** Rutas y tipos MIME de evidencias adjuntas.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_evidencia_postventa` | `int(10) unsigned` | NO | `(NULL)` | PRI | auto_increment |
| `id_solicitud_postventa` | `int(10) unsigned` | NO | `(NULL)` | MUL |  |
| `ruta_evidencia` | `varchar(255)` | NO | `(NULL)` |  |  |
| `tipo_mime_evidencia` | `varchar(100)` | NO | `(NULL)` |  |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |

**Índices:**
- `PRIMARY` (UNIQUE): id_evidencia_postventa
- `uq_postventa_evidencia` (UNIQUE): id_solicitud_postventa, ruta_evidencia

**Claves foráneas:**
- `fk_postventa_evidencia_solicitud` (id_solicitud_postventa) → `solicitudes_postventa` (id_solicitud_postventa); `ON DELETE CASCADE`, `ON UPDATE RESTRICT`.

## `solicitudes_postventa_items`

**Propósito:** Artículos/cantidades y snapshots vinculados a una solicitud.
**Motor/intercalación:** `InnoDB` / `utf8mb4_general_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_item_postventa` | `int(10) unsigned` | NO | `(NULL)` | PRI | auto_increment |
| `id_solicitud_postventa` | `int(10) unsigned` | NO | `(NULL)` | MUL |  |
| `id_pedido_item` | `int(11)` | NO | `(NULL)` | MUL |  |
| `id_variante` | `int(11)` | NO | `(NULL)` | MUL |  |
| `cantidad` | `int(10) unsigned` | NO | `(NULL)` |  |  |
| `cantidad_reembolsada` | `int(10) unsigned` | YES | `NULL` |  |  |
| `importe_item` | `decimal(10,2)` | NO | `(NULL)` |  |  |
| `importe_reembolsado` | `decimal(10,2)` | YES | `NULL` |  |  |
| `nombre_producto_compra` | `varchar(150)` | NO | `(NULL)` |  |  |
| `nombre_color_compra` | `varchar(100)` | NO | `(NULL)` |  |  |
| `talla_compra` | `varchar(10)` | NO | `(NULL)` |  |  |
| `corte_compra` | `varchar(20)` | NO | `(NULL)` |  |  |
| `sku_compra` | `varchar(50)` | NO | `(NULL)` |  |  |

**Índices:**
- `fk_postventa_item_variante` (INDEX): id_variante
- `idx_postventa_item_pedido` (INDEX): id_pedido_item
- `idx_postventa_item_solicitud` (INDEX): id_solicitud_postventa
- `PRIMARY` (UNIQUE): id_item_postventa

**Claves foráneas:**
- `fk_postventa_item_pedido` (id_pedido_item) → `pedidos_items` (id_pedido_item); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.
- `fk_postventa_item_solicitud` (id_solicitud_postventa) → `solicitudes_postventa` (id_solicitud_postventa); `ON DELETE CASCADE`, `ON UPDATE RESTRICT`.
- `fk_postventa_item_variante` (id_variante) → `productos_variantes` (id_variante); `ON DELETE RESTRICT`, `ON UPDATE RESTRICT`.

## `usuarios_secciones`

**Propósito:** Asignación de secciones ACL a usuarios.
**Motor/intercalación:** `InnoDB` / `utf8mb4_unicode_ci`

| Columna | Tipo SQL | NULL | DEFAULT | KEY | EXTRA |
|---|---|---|---|---|---|
| `id_usuario_sistema` | `int(11)` | NO | `(NULL)` | PRI |  |
| `id_seccion` | `int(11)` | NO | `(NULL)` | PRI |  |
| `fecha_creacion` | `datetime` | NO | `current_timestamp()` |  |  |

**Índices:**
- `fk_usuarios_secciones_seccion` (INDEX): id_seccion
- `PRIMARY` (UNIQUE): id_usuario_sistema, id_seccion

**Claves foráneas:**
- `fk_usuarios_secciones_seccion` (id_seccion) → `sistema_secciones` (id_seccion); `ON DELETE CASCADE`, `ON UPDATE CASCADE`.
- `fk_usuarios_secciones_usuario` (id_usuario_sistema) → `sistema_usuarios` (id_usuario_sistema); `ON DELETE CASCADE`, `ON UPDATE CASCADE`.
