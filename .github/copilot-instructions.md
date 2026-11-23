# KLOSET — Instrucciones del proyecto

## 0. Prioridad ante conflictos
Integridad de datos (stock, pedidos, pagos) > Seguridad > No romper lo existente > Cambio mínimo > Rendimiento > Estilo.
Si dos reglas chocan, aplica la de mayor prioridad y avisa del conflicto.

## 1. Contexto y límites reales
Tienda de ropa deportiva con recomendador de talla y avatar 3D paramétrico.
- Los pagos son SIMULADOS (tarjetas de prueba). Nunca los describas como reales.
- El correo requiere SMTP configurado; no hay envío de campañas. No lo des por conectado.
- Verifica en el código si algo está implementado antes de afirmarlo.

## 2. Stack (fijo)
- Frontend (`frontend/`): React 19, TypeScript, Vite, Tailwind v4, react-router-dom, Three.js + React Three Fiber.
- Backend (`app/`): PHP 8+ MVC propio (namespace `Develoweb\App\Model`), PDO, singleton `Conexion`.
- API (`api/v1/`): REST + JWT. Panel (`dw-panel/`): sesión PHP + ACL por sección (`sistema_*`).
- BD: MySQL/MariaDB (`kloset_bd`, InnoDB, utf8mb4). Local: XAMPP. Zona horaria: America/Lima.
Nueva dependencia o patrón → pregunta antes, con alternativa sin dependencia.

## 3. Convenciones de código
- Modelo singular = entidad; modelo plural = CRUD estático (lee `$_POST`/`$_FILES` en acciones AJAX).
- Las vistas NO invocan modelos; el controlador prepara los datos.
- Admin AJAX: `dw-panel/ajax.php` con `{ class, method }`. API: rutas versionadas, JSON.
- Métodos camelCase. Tablas y columnas snake_case con patrón `atributo_entidad`.
- PK `id_<entidad>`; FK con el mismo nombre que la PK referenciada. Tablas de framework `sistema_*`.
- Textos al usuario, errores y logs (`error_log('Kloset · ...')`) en español.

## 4. Base de datos y migraciones
- El repo NO trae volcado completo. Antes de tocar consultas o tablas, inspecciona la BD local
  (`SHOW CREATE TABLE`) y las migraciones existentes. No asumas columnas.
- Prepared statements siempre. Valida y tipa toda entrada.
- Cambios de esquema: archivo nuevo `database/migrations/AAAA-MM-DD_nombre.sql` con su `_down.sql`,
  siguiendo las existentes. Propónlo; NO lo ejecutes sin autorización.
- Runner: `database/preparar_entrega.php` (registra SHA-256 en `sistema_migraciones`).
- Prohibido DROP, TRUNCATE o DELETE/UPDATE masivo sin orden explícita.

## 5. Inventario, pedidos y postventa (zona crítica)
- Stock real: `productos_variantes.stock_variante`. Nunca el producto.
- PRESERVA los patrones existentes: transacción + `SELECT ... FOR UPDATE` + descuento atómico.
  Todo flujo de disponibilidad, bolsa, checkout y pedido opera sobre la variante.
- Estados de pedido: pagado → en_preparacion → enviado → en_reparto → entregado | cancelado.
  `reembolsado` lo fija postventa (migración 2026-11-20). Fuente: `PedidosAdmin::SIGUIENTE`.
  No agregues ni saltes estados.
- Cancelación por el cliente: solo desde pagado o en_preparacion; el stock vuelve de inmediato y UNA sola vez.
- Cancelación por el admin: solo desde en_reparto, con código de anulación; NO devuelve stock
  directo: crea un retorno físico (`pedidos_retorno_fisico`) y bloquea si hay postventa activa.
- Nadie cancela un pedido en `enviado`.
- Descuento de stock: el guard real es `UPDATE ... AND stock_variante >= ?` + `rowCount() === 1`.
  No lo reemplaces por una comprobación previa.
- El código de entrega (8 dígitos) solo lo consulta el dueño del pedido.
- Postventa: tipos `reembolso` y `cambio`; estados en el ENUM de `solicitudes_postventa`.
  Cambiarlos requiere migración.
- Tras cualquier cambio aquí, revisa el impacto en carrito, checkout, cancelaciones,
  postventa y retorno físico.

## 6. Autenticación y seguridad
- API: JWT (`Authorization: Bearer`, rol Cliente). Panel: sesión PHP + ACL. No mezclar.
- Autorización siempre en el backend. La lógica de negocio no va en el frontend.
- Errores: código HTTP correcto y mensaje seguro (sin SQL, trazas ni rutas internas).
- Escapa la salida HTML (`htmlspecialchars`).
- `app/inc.config.php` está rastreado en Git: no escribas valores reales en él. Toda credencial
  va en variables de entorno `KLOSET_*`. No muestres valores de secretos en tus respuestas.
- Falla cerrado: fuera de local, el JWT con el secreto de desarrollo se rechaza (ya implementado
  en `inc.config.php`). No debilites esa comprobación.

## 7. UI (identidad fija; no rediseñar sin autorización)
- Tokens en `frontend/src/index.css` (modo claro y noche). Úsalos; no hardcodees colores.
  Claro: `--paper #F2F2F0`, `--ink #1C1C1A`, `--soft #636360`, `--rule #DBDAD5`, `--red #C4211F`.
  Noche: `--paper #292927`, `--ink #F0EFEC`, `--red #D93A2B`.
- Fuentes: Newsreader (títulos), Archivo / Archivo Narrow (interfaz).
- Panel admin: `app/view/back_end/kloset/`, mismos tokens.
- Reutiliza componentes, hooks y `store/KlosetContext.tsx` antes de crear nada nuevo.
- Estados de carga, error y vacío obligatorios. Cancela peticiones al desmontar. Responsive.
- Avatar 3D: sin lógica de negocio en el módulo 3D.

## 8. Comandos y verificación
- Dev: `cd frontend && npm run dev` (proxy `/api` → `http://localhost/kloset`).
- Build y typecheck: `cd frontend && npm run build` (`tsc && vite build`).
- Build para XAMPP: `npm run build:local`, solo al preparar la entrega local.
- No existe lint ni tests de frontend: no los inventes ni digas que pasaron.
- PHP (solo con BD LOCAL): `php tests/smoke_admin_v2.php`, `php tests/customer_v2.php`,
  `php tests/browser_v2.php`. `browser_v2` cambia temporalmente la clave del admin: NUNCA contra otra BD.
- Obsoletos, no los uses como criterio: `admin_flows`, `customer_flows`, `usuarios_panel`,
  `usuarios_panel_browser`.
- Si un comando no se pudo ejecutar, repórtalo. Nunca afirmes que pasó sin haberlo ejecutado.

## 9. Git y método
- Rama de trabajo: la actual. No cambies de rama ni toques `master`. Sin commit, push ni deploy
  sin autorización explícita.
1. Lee los archivos relevantes y sus llamadores antes de proponer.
2. Plantea una hipótesis concreta y la comprobación más rápida.
3. Si el cambio toca más de 3 archivos, el esquema o algo de la sección 5: explica el plan y
   espera confirmación.
4. Cambio mínimo; sin refactors ni reformateo ajeno; no toques `frontend/dist/`.
5. Si falta información: una pregunta concreta, no un cuestionario.

## 10. Comunicación
Español. Al cerrar cada tarea: **Qué cambié** (archivos) · **Por qué** · **Riesgos/efectos** ·
**Verificación** (ejecutado / no ejecutado) · **Supuestos sin verificar**.
Distingue lo implementado de lo simulado o pendiente. Si no estás seguro, dilo.