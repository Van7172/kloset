# Auditoría integral de la base de datos Kloset

**Fecha de inspección:** 2026-11-23
**Base examinada:** instancia local `kloset_bd` en XAMPP
**Alcance:** auditoría de solo lectura del estado real; no se modificaron código, esquema ni datos.

## 1. Resumen ejecutivo

La base actual tiene una estructura relacional útil para catálogo, variantes, bolsa, pedidos, pagos simulados, postventa y trazabilidad de inventario. La inspección encontró **38 tablas InnoDB, 311 columnas, 59 claves foráneas, 121 índices y una restricción CHECK**. No hay triggers.

El sistema de tallas todavía no está modelado en MySQL:

- La guía de pecho, cintura, cadera y estatura vive como constantes en [fit.ts](../frontend/src/lib/fit.ts) y se muestra en [AvatarPage.tsx](../frontend/src/pages/AvatarPage.tsx).
- No hay tablas de guías corporales ni dimensiones físicas de prendas.
- La base guarda medidas del cliente y una talla recomendada sin asociarla a una guía, categoría o versión.
- El probador deriva dimensiones estimadas de la guía estática y de holguras codificadas; no compara contra fichas técnicas por producto.

La mayor limitación para certificar el estado de migraciones es que `sistema_migraciones` tiene **cero registros**. La base contiene objetos del ledger `kls_fase32_objetos` y rutinas de reversión, pero no se puede cotejar el esquema contra hashes de migración aplicados. El worktree también contiene archivos modificados y migraciones sin seguimiento; se dejaron intactos.

**No recomiendo poblar una guía corporativa con los números actuales sin validar su fuente.** Tampoco recomiendo una limpieza de índices, cambios en variantes o ajustes de reglas de pedidos hasta autorizar migraciones y comprobar compatibilidad.

## 2. Método y límites de la auditoría

- Se consultaron `SHOW CREATE TABLE` e `information_schema` de la base local, además de consultas `SELECT` para relaciones y conteos agregados.
- No se consultaron valores de perfiles, direcciones, pedidos o pagos individuales.
- Los conteos de filas aproximados que expone `information_schema.TABLES` no se usaron como conteos exactos.
- El [diccionario de datos](./diccionario-datos-kloset-2026-11-23.md) contiene el esquema observado: tipos, nulabilidad, valores predeterminados, índices, claves foráneas y acciones referenciales.
- El [diagrama ER](./modelo-er-kloset-2026-11-23.mmd) representa las relaciones presentes en la base.
- No se ejecutaron migraciones, pruebas destructivas ni operaciones de escritura.

## 3. Inventario por módulos

| Módulo | Tablas actuales | Diagnóstico |
|---|---|---|
| A. Usuarios, autenticación, roles y permisos | `sistema_usuarios`, `sistema_roles`, `sistema_modulos`, `sistema_secciones`, `usuarios_secciones`, `codigos_verificacion` | Usuarios y roles están relacionados; el acceso por sección es por usuario. El correo de usuario es único. Los códigos tienen hash, expiración e intentos. No hay una tabla de permisos por rol. |
| B. Perfiles y datos personales | `perfiles_corporales`, `avatares_3d`, `direcciones_envio_clientes` | Perfil y avatar son opcionales y únicos por usuario; direcciones pueden ser varias. La BD no garantiza que haya una sola dirección predeterminada por cliente. |
| C. Productos y categorías | `productos`, `categorias` | Producto apunta opcionalmente a categoría. No existe relación a guía, fabricante, corte comercial fijo ni medidas físicas. |
| D. Imágenes | `productos_colores`, `productos_imagenes` | Cada imagen queda ligada al producto y a un color mediante FK compuesta; protege que el color pertenezca al producto. `id_producto` también se guarda en la imagen, aunque puede derivarse de `id_color`; se conserva como apoyo de integridad/consulta, no se recomienda quitarlo sin medir impacto. |
| E. Tallas, cortes y variantes | `productos_variantes` | La variante contiene talla, corte, color, SKU y stock. Una clave única impide duplicar la misma combinación producto/color/talla/corte. La talla y el corte son ENUM limitados. |
| F. Inventario | `inventario_eventos` | Hay eventos con variante, actor y referencias opcionales a pedido/postventa, además de identificador idempotente. `stock_variante` es `INT` con signo y no tiene CHECK de no negatividad; la protección depende del flujo PHP y su guard atómico existente. |
| G. Guías y probador 3D | No hay tablas específicas; existen `perfiles_corporales` y `avatares_3d` | El perfil guarda medidas del cliente, no estándares de tallaje ni medidas de ropa. `avatares_3d.parametros_avatar_3d` sí tiene CHECK de JSON válido; la tienda actual usa avatar paramétrico en frontend. |
| H. Bolsa y guardados | `carritos`, `carritos_items`, `favoritos_clientes`, `prendas_guardadas_clientes` | El carrito es único por usuario; un ítem por variante y carrito; favoritos por usuario/producto; guardados posteriores por usuario/variante. |
| I. Pedidos y detalles | `pedidos`, `pedidos_items`, `secuencias_pedidos` | Los ítems capturan precio, nombre, color, talla, corte y SKU como snapshot histórico, lo cual es valioso. El pedido conserva una FK a dirección, pero no un snapshot de sus campos. |
| J. Historial de pedidos | `historial_estados_pedidos` | El pedido y actor tienen FK. `id_solicitud_postventa` es nullable pero no tiene FK; la consulta de huérfanos en la base local devolvió cero. |
| K. Pagos | `pagos` | Un pago por pedido por índice único; el ID de transacción también es único cuando se informa. Estados y métodos son `VARCHAR`, por lo que su validación es de aplicación. Los pagos Kloset son simulados. |
| L–M. Direcciones y envíos | `direcciones_envio_clientes`; campos de envío en `pedidos` | Transportista y fecha estimada están en la cabecera del pedido. No hay entidad de envío/paquetes independiente; es suficiente para un único envío simple, pero no modela múltiples paquetes. |
| N–O. Cancelaciones, cambios y reembolsos | `solicitudes_postventa`, `solicitudes_postventa_items`, `solicitudes_postventa_evidencias`, `historial_solicitudes_postventa`, `cambios_postventa`, `reembolsos_postventa`, `pedidos_retorno_fisico`, `pedidos_retorno_fisico_items`, `pedidos_retorno_fisico_recepciones` | Hay trazabilidad de solicitud, artículos, evidencia, cambios, reembolsos y retorno físico. La solicitud es única por pedido y el reembolso único por solicitud. Las reglas entre tipo de solicitud y estados se validan en PHP, no por el ENUM de BD. |
| P. Notificaciones | `notificaciones` | Avisos internos pueden relacionarse con pedido o contacto. No es una bitácora general de correo. |
| Q. Contacto | `contactos` | Conserva consulta y respuesta; no se liga a una cuenta, lo que permite consultas de visitantes. |
| R. Configuración | `sistema_configuraciones` | Modelo clave/valor con valor `TEXT`; la aplicación valida valores específicos. `tallas.tolerancia_cm` existe como una tolerancia global, no como una guía. |
| S. Auditoría administrativa y migraciones | `inventario_eventos`, `historial_estados_pedidos`, `historial_solicitudes_postventa`, `sistema_migraciones`, `kls_fase32_objetos` | Hay auditoría de dominios concretos, pero no una bitácora genérica de cambios de productos, configuración o ACL. El ledger estándar de migraciones está vacío; el ledger de Fase 3.2 contiene ocho nombres de objetos. |

El catálogo local contiene tres categorías (`Camisetas`, `Shorts`, `Pantalones`) con ocho productos cada una. La Camiseta Aero Dry tiene XS–XXL y corte `Regular`. En los datos actuales cada producto presenta un solo corte distinto; cuatro shorts conservan `No aplica`. Esto es el estado de los registros locales, no una regla que la estructura imponga.

El repositorio también contiene modelos PHP heredados para módulos como banners, blogs, páginas y widgets que consultan tablas ausentes de `kloset_bd`. No aparecen en la lista de secciones permitidas de [MenuAdmin.php](../app/model/MenuAdmin.php). No se deben crear esas tablas por inferencia: primero debe confirmarse si esos módulos aún se soportan.

## 4. Integridad, restricciones e índices

### Integridad observada

- Las 38 tablas son InnoDB. Hay 59 claves foráneas y una CHECK (`JSON_VALID(parametros_avatar_3d)`).
- No hay triggers. La instancia conserva tres procedimientos `kls_revertir_*` asociados a scripts de reversión que en el repositorio se autodestruyen al terminar; su procedencia local requiere aclaración.
- Las consultas de consistencia ejecutadas devolvieron cero discrepancias para: propietario de dirección/pedido, propietario de solicitud/pedido, enlace de solicitud a pedido, coherencia entre artículo de postventa y artículo/variante de pedido, enlace de cambios a sus artículos, artículos de retorno con pedido/variante correctos, retorno y solicitud del mismo pedido, notificación y propietario del pedido y múltiples direcciones predeterminadas. Esto no sustituye pruebas de integridad para relaciones que no se consultaron.
- Las FKs impiden huérfanos en sus columnas referenciadas; no cubren todos los vínculos compuestos de negocio.

### Riesgos de integridad que conviene tratar

1. `pedidos.id_direccion_envio` referencia una dirección mutable y la FK usa `RESTRICT`, pero el pedido no conserva dirección, ciudad y referencia como snapshot. Editar una dirección puede cambiar el dato que se presenta para pedidos históricos. Añadir snapshot solo mejora pedidos futuros; no recupera el contenido histórico ya sobrescrito.
2. `pedidos` y `solicitudes_postventa` referencian por separado usuario y dirección/pedido. La BD no garantiza por sí sola que ambos pertenezcan al mismo usuario. Los datos locales consultados sí fueron consistentes; puede evaluarse una FK compuesta tras revisar migración/código.
3. `historial_estados_pedidos.id_solicitud_postventa` no tiene FK. La consulta local no encontró huérfanos, pero no se garantiza integridad futura.
4. `pedidos_items` e historial de pedidos usan `ON DELETE CASCADE` desde pedido. Para conservar evidencia histórica, es preferible impedir el borrado físico de pedidos con historia y desactivar/retener, en lugar de depender de que el endpoint no borre.
5. Postventa guarda simultáneamente solicitud, artículo de pedido, variante y snapshots. Los datos consultados coincidían; la BD no exige todas las correspondencias entre ellos mediante FK compuestas.
6. La BD no impone rango positivo a stock/cantidades/montos ni límite de una sola dirección predeterminada. Se aplica validación de negocio; no se propone sustituir los guardas de inventario actuales.

### Índices potencialmente redundantes

Los siguientes casos son candidatos a evaluación con `EXPLAIN`, no órdenes para borrarlos:

- `productos_variantes.uq_sku_variante` y `uq_variante_sku` son índices UNIQUE sobre el mismo `sku_variante`.
- `productos_variantes.idx_variante_producto` es prefijo de `uq_variante_combinacion`.
- `carritos_items.idx_carrito_item_carrito` es prefijo de `uq_carrito_variante`.
- `solicitudes_postventa.idx_postventa_pedido` duplica la columna de `uq_postventa_pedido`.
- `productos_imagenes.idx_producto_imagen_producto` es prefijo de la FK/índice compuesto `(id_producto,id_color)`.

La base mezcla `utf8mb4_general_ci` y `utf8mb4_unicode_ci`. No bloquea las relaciones numéricas actuales, pero las tablas nuevas deberían seguir una intercalación acordada y las cadenas relacionadas deben usar tipos/intercalaciones compatibles.

## 5. Guías de tallas y probador

Los valores actuales —en cm— son constantes de TypeScript en [GUIA_TALLAS](../frontend/src/lib/fit.ts). No hay guías separadas para pantalones o shorts en el código ni en MySQL. La misma tabla se muestra para cualquier producto en el probador.

| Talla | Pecho | Cintura | Cadera | Estatura |
|---|---:|---:|---:|---:|
| XS | 82–88 | 68–74 | 84–90 | 160–168 |
| S | 88–96 | 74–82 | 90–98 | 166–174 |
| M | 96–104 | 82–90 | 98–106 | 172–180 |
| L | 104–112 | 90–98 | 106–114 | 178–186 |
| XL | 112–120 | 98–106 | 114–122 | 182–192 |
| XXL | 120–128 | 106–114 | 122–130 | 186–198 |

**Procedencia:** el encabezado de `fit.ts` alude a una portada/prototipo `Kloset.dc.html`, que no está en el repositorio inspeccionado. No hay metadatos de fabricante, ficha técnica, versión ni aprobación. Los números actuales deben considerarse datos heredados no verificados, no un estándar oficial confirmado.

El backend [PerfilesCorporales.php](../app/model/PerfilesCorporales.php) mantiene otra lista de límites de pecho (88, 96, 104, 112, 120), aplica la tolerancia de `sistema_configuraciones` (2.5 cm en esta BD) y guarda una talla recomendada. Esa función recibe corte pero no lo usa y no admite tipo de prenda. En frontend, [tallaRecomendada](../frontend/src/lib/fit.ts) cambia a cadera para inferiores; la ficha [ProductPage.tsx](../frontend/src/pages/ProductPage.tsx) invoca el caso por defecto de prenda superior. Hay, por tanto, recomendaciones inconsistentes entre ficha, probador y valor guardado para perfiles.

El ajuste del avatar usa máximos del rango corporal más holguras fijas por corte (`Slim`, `Regular`, `Oversize`) y fórmulas de largo. [prenda.ts](../frontend/src/components/avatar3d/prenda.ts) usa esas cifras para construir la malla. No son dimensiones medidas de Aero Dry u otra prenda. Shorts, mallas y pantalones se agrupan como `inferior`; no existe tabla corporal específica para pantalones ni para shorts.

La ficha de producto deriva los cortes de variantes. El probador muestra siempre los tres botones de corte y, si no encuentra variante exacta, puede usar otra variante de la misma talla. Esto permite que corte visual, disponibilidad e ítem comprado no representen la misma combinación. El corte está actualmente en `productos_variantes.corte_variante`, incluido en el SKU/índice único; no se debe crear una guía corporal por cada corte.

## 6. Normalización

- **1FN:** columnas de negocio son mayormente atómicas. `parametros_avatar_3d` es JSON y está validado; `sistema_configuraciones` es un almacén clave/valor deliberadamente flexible.
- **2FN:** tablas de relación como `usuarios_secciones`, `favoritos_clientes`, `prendas_guardadas_clientes` y `carritos_items` usan claves compuestas/únicas adecuadas.
- **3FN:** catálogo, colores, variantes, pedidos y postventa están separados por entidad. Los nombres, SKU, talla y corte en `pedidos_items` y `solicitudes_postventa_items` son snapshots deliberados para preservar la compra; no deben sustituirse por el estado actual del catálogo.
- `perfiles_corporales.talla_recomendada_perfil_corporal` es derivable y carece de contexto de guía/versión/categoría; puede quedar obsoleta. Mantenerla temporalmente por compatibilidad y dejar de tratarla como recomendación universal.
- `productos_variantes` y `productos_imagenes` repiten `id_producto` junto a `id_color`; las FK compuestas usan esa repetición para impedir asociaciones cruzadas. No se recomienda retirarla sin revisar consultas y FKs.
- No se propone consolidar tablas de negocio existentes. Los datos históricos y las tablas de retorno son entidades distintas con propósitos y ciclos de vida distintos.

## 7. Modelo conceptual y cardinalidades actuales

- Un rol tiene muchos usuarios; un usuario tiene cero/una ficha corporal y cero/una fila de avatar.
- Una categoría contiene cero/muchos productos; un producto contiene colores, imágenes y variantes.
- Un usuario tiene cero/una bolsa; una bolsa contiene variantes y cantidades. Favoritos relaciona usuarios con productos; guardados relaciona usuarios con variantes.
- Un usuario crea pedidos; cada pedido tiene dirección y uno/muchos ítems; un ítem referencia una variante. El pedido tiene cero/uno pago por UNIQUE.
- Pedidos y solicitudes tienen historiales; cada pedido permite como máximo una solicitud de postventa por UNIQUE actual.
- Una solicitud puede tener artículos, evidencias, cambios y cero/uno reembolso; un retorno físico tiene artículos y recepciones.
- Notificaciones pertenecen a usuario y pueden apuntar opcionalmente a pedido/contacto. Consultas de contacto son independientes de usuarios.
## 8. Reconciliación de migraciones observada

- `sistema_migraciones` no tiene filas, por lo que no se pueden comparar hashes aplicados con el directorio.
- `kls_fase32_objetos` tiene ocho identificadores de objetos de Fase 3.2; es un ledger auxiliar, no sustituye el registro de migraciones.
- La BD tiene tres procedimientos `kls_revertir_*`; los scripts `_down.sql` homónimos del repositorio los eliminan al terminar, así que la discrepancia debe revisarse antes de preparar una entrega.
- `preparar_entrega.php` procesa una migración local concreta; no permite concluir que todos los SQL actuales estén aplicados.
- Hay migraciones sin seguimiento y otros archivos del worktree modificados. No se atribuye el esquema observado a una revisión/commit concreto.

## 9. Problemas pendientes y decisiones necesarias

1. Confirmar fuente y aprobación de los rangos actuales antes de tratarlos como estándar oficial.
2. Obtener las medidas físicas reales de las prendas si se requieren para certificar el ajuste; no están en la base actual.
3. Mantener sin reinterpretar los cuatro shorts con corte `No aplica`.
4. Decidir si una solicitud de postventa por pedido es una regla intencional o debe permitirse más de una por pedido.
5. Confirmar si direcciones guardadas pueden cambiar después de usar una en un pedido y qué snapshot debe conservarse.
6. Resolver el registro vacío de migraciones y los procedimientos locales antes de comparar/aplicar cambios.
7. Confirmar si los modelos PHP heredados de CMS deben seguir soportándose; no inferir tablas sin alcance confirmado.

## 10. Verificación

- Solo se realizaron lecturas de esquema y consultas de conteo/coherencia local.
- Las comprobaciones compuestas descritas en la sección 4 devolvieron cero inconsistencias en la instancia consultada.
- No se ejecutaron tests ni build: no hubo cambios en código.
- No se modificó base de datos ni se ejecutaron migraciones.
- El diccionario y el diagrama son documentación generada para esta auditoría; el diccionario refleja metadatos del esquema local, no datos de producción.
