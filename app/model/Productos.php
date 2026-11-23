<?php

namespace Develoweb\App\Model;

use PDO;

class Productos
{
	private const SECCION = 'productos';
	private const DIR_IMGS = 'imgs/productos/';

	public static function codigo(int $id): string
	{
		return 'KLO-' . str_pad((string) $id, 4, '0', STR_PAD_LEFT);
	}

	/* ---------------------------------------------------------------- Admin */

	public static function get(): array
	{
		$con = Conexion::getInstance();
		$sth = $con->query(
			"SELECT p.id_producto, p.nombre_producto, p.url_producto, p.precio_producto,
			        p.estado_producto, p.id_categoria, c.nombre_categoria,
			        (SELECT COUNT(*) FROM productos_imagenes i WHERE i.id_producto = p.id_producto) AS total_imagenes,
			        (SELECT COALESCE(SUM(v.stock_variante), 0) FROM productos_variantes v WHERE v.id_producto = p.id_producto) AS stock_total
			 FROM productos p
			 LEFT JOIN categorias c ON c.id_categoria = p.id_categoria
			 ORDER BY p.id_producto DESC"
		);
		$productos = $sth->fetchAll();
		foreach ($productos as &$producto) {
			$producto['codigo_producto'] = self::codigo((int) $producto['id_producto']);
		}
		return $productos;
	}

	public static function getById(): array
	{
		if ($error = Acl::guard(self::SECCION)) {
			return $error;
		}

		$id = (int) ($_POST['id'] ?? 0);
		$con = Conexion::getInstance();
		$sth = $con->prepare(
			'SELECT p.*, COALESCE(SUM(v.stock_variante), 0) AS stock_total,
			        COUNT(v.id_variante) AS total_variantes
			 FROM productos p
			 LEFT JOIN productos_variantes v ON v.id_producto = p.id_producto
			 WHERE p.id_producto = :id
			 GROUP BY p.id_producto'
		);
		$sth->bindParam(':id', $id, PDO::PARAM_INT);
		$sth->execute();
		$producto = $sth->fetch();
		if (!$producto) {
			return ['status' => 'error', 'message' => 'Producto no encontrado'];
		}
		$producto['codigo_producto'] = self::codigo((int) $producto['id_producto']);

		return [
			'status' => 'success',
			'producto' => $producto,
			'imagenes' => self::imagenesDe($id),
		];
	}

	public static function store(): array
	{
		if ($error = Acl::guard(self::SECCION)) {
			return $error;
		}

		$datos = self::readInput();
		if (isset($datos['status'])) {
			return $datos;
		}
		if (self::urlEnUso($datos['url'], 0)) {
			return ['status' => 'error', 'message' => 'La URL ya está en uso'];
		}

		$inventario = self::readInventarioInicial();
		if (isset($inventario['status'])) {
			return $inventario;
		}

		$con = Conexion::getInstance();
		$con->beginTransaction();
		try {
			$sth = $con->prepare(
				'INSERT INTO productos (id_categoria, nombre_producto, url_producto, descripcion_producto,
				                        precio_producto, estado_producto)
				 VALUES (:categoria, :nombre, :url, :descripcion, :precio, :estado)'
			);
			$sth->execute([
				':categoria' => $datos['categoria'],
				':nombre' => $datos['nombre'],
				':url' => $datos['url'],
				':descripcion' => $datos['descripcion'],
				':precio' => $datos['precio'],
				':estado' => $datos['estado'],
			]);
			$id = (int) $con->lastInsertId();
			self::crearVarianteInicial($con, $id, $inventario);
			$con->commit();
		} catch (\Throwable $e) {
			if ($con->inTransaction()) {
				$con->rollBack();
			}
			error_log('KLOSET crear producto: ' . $e->getMessage());
			return ['status' => 'error', 'message' => 'No se pudo crear el producto'];
		}

		return [
			'status' => 'success',
			'message' => 'Producto creado',
			'id' => $id,
			'codigo_producto' => self::codigo($id),
			'imagenes' => self::imagenesDe($id),
		];
	}

	public static function updateProducto(): array
	{
		if ($error = Acl::guard(self::SECCION)) {
			return $error;
		}

		$id = (int) ($_POST['id'] ?? 0);
		if ($id <= 0) {
			return ['status' => 'error', 'message' => 'Producto no válido'];
		}

		$datos = self::readInput();
		if (isset($datos['status'])) {
			return $datos;
		}
		if (self::urlEnUso($datos['url'], $id)) {
			return ['status' => 'error', 'message' => 'La URL ya está en uso'];
		}
		$ajusteStock = self::readAjusteStockTotal();
		if (isset($ajusteStock['status'])) {
			return $ajusteStock;
		}
		$idTokenAjuste = null;
		if ($ajusteStock['aplicar']) {
			try {
				$idTokenAjuste = Inventario::validarTokenFormulario((string) ($_POST['id_operacion_ajuste'] ?? ''));
			} catch (\DomainException $e) {
				return ['status'=>'error','message'=>$e->getMessage()];
			}
		}
		$con = Conexion::getInstance();
		$con->beginTransaction();
		try {
			$existe = $con->prepare('SELECT 1 FROM productos WHERE id_producto = ? FOR UPDATE');
			$existe->execute([$id]);
			if (!$existe->fetchColumn()) {
				$con->rollBack();
				return ['status' => 'error', 'message' => 'Producto no encontrado'];
			}
			$sth = $con->prepare(
				'UPDATE productos SET id_categoria = :categoria, nombre_producto = :nombre,
				 url_producto = :url, descripcion_producto = :descripcion,
				 precio_producto = :precio, estado_producto = :estado
				 WHERE id_producto = :id'
			);
			$sth->execute([
				':categoria' => $datos['categoria'],
				':nombre' => $datos['nombre'],
				':url' => $datos['url'],
				':descripcion' => $datos['descripcion'],
				':precio' => $datos['precio'],
				':estado' => $datos['estado'],
				':id' => $id,
			]);
			if ($ajusteStock['aplicar']) {
				self::ajustarStockTotal($con, $id, $ajusteStock['stock'], (string) $idTokenAjuste);
			}
			$con->commit();
		} catch (\DomainException $e) {
			if ($con->inTransaction()) $con->rollBack();
			return ['status'=>'error','message'=>$e->getMessage()];
		} catch (\Throwable $e) {
			if ($con->inTransaction()) {
				$con->rollBack();
			}
			error_log('KLOSET actualizar producto: ' . $e->getMessage());
			return ['status' => 'error', 'message' => 'No se pudo actualizar el producto'];
		}

		return [
			'status' => 'success',
			'message' => 'Producto actualizado',
			'id' => $id,
			'codigo_producto' => self::codigo($id),
			'imagenes' => self::imagenesDe($id),
			'id_operacion_ajuste' => bin2hex(random_bytes(16)),
		];
	}

	public static function deleteProducto(): array
	{
		if ($error = Acl::guard(self::SECCION)) {
			return $error;
		}

		$id = (int) ($_POST['id'] ?? 0);
		if ($id <= 0) {
			return ['status' => 'error', 'message' => 'Producto no válido'];
		}

		$con = Conexion::getInstance();
		$con->beginTransaction();
		try {
			$existe = $con->prepare('SELECT 1 FROM productos WHERE id_producto = ? FOR UPDATE');
			$existe->execute([$id]);
			if (!$existe->fetchColumn()) { $con->rollBack(); return ['status' => 'error', 'message' => 'Producto no encontrado']; }
			$variantes = $con->prepare('SELECT id_variante FROM productos_variantes WHERE id_producto=? ORDER BY id_variante FOR UPDATE');
			$variantes->execute([$id]);
			$variantes->fetchAll(PDO::FETCH_COLUMN);
			foreach (['pedidos_items', 'carritos_items', 'prendas_guardadas_clientes'] as $tabla) {
				$usos = $con->prepare("SELECT COUNT(*) FROM $tabla i INNER JOIN productos_variantes v ON v.id_variante = i.id_variante WHERE v.id_producto = ?");
				$usos->execute([$id]);
				if ($usos->fetchColumn()) { $con->rollBack(); return ['status' => 'error', 'message' => 'Este producto tiene pedidos o bolsas asociados. Desactívalo para retirarlo del catálogo.']; }
			}
			$historial = $con->prepare('SELECT COUNT(*) FROM inventario_eventos e INNER JOIN productos_variantes v ON v.id_variante=e.id_variante WHERE v.id_producto=?');
			$historial->execute([$id]);
			if ((int) $historial->fetchColumn() > 0) {
				$con->rollBack();
				return ['status'=>'error','message'=>'No se puede eliminar: el producto tiene historial de movimientos de inventario. Desactívalo para retirarlo del catálogo.'];
			}
			$usos = $con->prepare('SELECT COUNT(*) FROM favoritos_clientes WHERE id_producto=?');
			$usos->execute([$id]);
			if ($usos->fetchColumn()) { $con->rollBack(); return ['status'=>'error','message'=>'Este producto está guardado por clientes. Desactívalo para retirarlo del catálogo.']; }
			$sth = $con->prepare('SELECT url_imagen FROM productos_imagenes WHERE id_producto = ?');
			$sth->execute([$id]);
			$imagenes = $sth->fetchAll();
			$con->prepare('DELETE FROM productos_imagenes WHERE id_producto=?')->execute([$id]);
			$con->prepare('DELETE FROM productos_variantes WHERE id_producto=?')->execute([$id]);
			$con->prepare('DELETE FROM productos_colores WHERE id_producto=?')->execute([$id]);
			$con->prepare('DELETE FROM productos WHERE id_producto = ?')->execute([$id]);
			$con->commit();
		} catch (\PDOException $e) {
			if ($con->inTransaction()) $con->rollBack();
			if (str_contains((string) ($e->errorInfo[2] ?? ''), 'fk_inventario_evento_variante')) {
				return ['status'=>'error','message'=>'No se puede eliminar: el producto tiene historial de movimientos de inventario. Desactívalo para retirarlo del catálogo.'];
			}
			error_log('KLOSET eliminar producto: ' . $e->getMessage());
			return ['status' => 'error', 'message' => 'No se pudo eliminar el producto. Sus imágenes se conservaron.'];
		} catch (\DomainException $e) {
			if ($con->inTransaction()) $con->rollBack();
			return ['status'=>'error','message'=>$e->getMessage()];
		} catch (\Throwable $e) {
			if ($con->inTransaction()) $con->rollBack();
			error_log('KLOSET eliminar producto: ' . $e->getMessage());
			return ['status' => 'error', 'message' => 'No se pudo eliminar el producto. Sus imágenes se conservaron.'];
		}
		foreach ($imagenes as $img) self::borrarArchivo($img['url_imagen']);

		return ['status' => 'success', 'message' => 'Producto eliminado'];
	}

	/* --------------------------------------------------------------- Público */

	public static function listPublic(): array
	{
		$con = Conexion::getInstance();
		$sth = $con->query(
			"SELECT p.id_producto, p.id_categoria, p.nombre_producto, p.url_producto, p.descripcion_producto,
			        p.precio_producto, c.nombre_categoria, c.url_categoria,
			        (SELECT i.url_imagen FROM productos_imagenes i
			          WHERE i.id_producto = p.id_producto ORDER BY i.principal_imagen DESC,i.orden_imagen,i.id_imagen LIMIT 1) AS url_imagen
			 FROM productos p
			 LEFT JOIN categorias c ON c.id_categoria = p.id_categoria
			 WHERE p.estado_producto = 'activo'
			   AND EXISTS (SELECT 1 FROM productos_variantes v WHERE v.id_producto=p.id_producto AND v.stock_variante>0)
			 ORDER BY p.nombre_producto ASC"
		);

		$productos = $sth->fetchAll();
		$coloresSth = $con->query(
			"SELECT pc.id_producto,pc.id_color,pc.nombre_color,
			        SUM(v.stock_variante) AS stock_disponible,
			        (SELECT i.url_imagen FROM productos_imagenes i
			          WHERE i.id_color=pc.id_color
			          ORDER BY i.principal_imagen DESC,i.orden_imagen,i.id_imagen LIMIT 1) AS url_imagen
			 FROM productos_colores pc
			 INNER JOIN productos p ON p.id_producto=pc.id_producto
			 INNER JOIN productos_variantes v ON v.id_color=pc.id_color
			 WHERE p.estado_producto='activo'
			 GROUP BY pc.id_producto,pc.id_color,pc.nombre_color
			 ORDER BY pc.id_producto,pc.nombre_color"
		);
		$coloresPorProducto = [];
		foreach ($coloresSth->fetchAll() as $color) {
			$idProducto = (int) $color['id_producto'];
			$coloresPorProducto[$idProducto][] = [
				'id_producto' => $idProducto,
				'id_color' => (int) $color['id_color'],
				'nombre_color' => $color['nombre_color'],
				'stock_disponible' => (int) $color['stock_disponible'],
				'url_imagen' => $color['url_imagen'] ? self::urlImagenPublica($color['url_imagen']) : null,
			];
		}
		foreach ($productos as &$producto) {
			$producto['codigo_producto'] = self::codigo((int) $producto['id_producto']);
			$producto['url_imagen'] = $producto['url_imagen'] ? self::urlImagenPublica($producto['url_imagen']) : null;
			$producto['colores'] = $coloresPorProducto[(int) $producto['id_producto']] ?? [];
		}
		unset($producto);

		return ['status' => 'success', 'productos' => $productos];
	}

	public static function getByUrlPublic(): array
	{
		$url = trim($_GET['url'] ?? '');
		if ($url === '') {
			return ['status' => 'error', 'message' => 'URL requerida'];
		}

		$con = Conexion::getInstance();
		$sth = $con->prepare(
			"SELECT p.*, c.nombre_categoria, c.url_categoria
			 FROM productos p
			 LEFT JOIN categorias c ON c.id_categoria = p.id_categoria
			 WHERE p.url_producto = :url AND p.estado_producto = 'activo'"
		);
		$sth->execute([':url' => $url]);
		$producto = $sth->fetch();
		if (!$producto) {
			http_response_code(404);
			return ['status' => 'error', 'message' => 'Producto no encontrado'];
		}
		$producto['codigo_producto'] = self::codigo((int) $producto['id_producto']);

		$vars = $con->prepare(
			'SELECT v.id_variante,v.id_color,c.nombre_color,v.talla_variante,v.corte_variante,v.sku_variante,v.stock_variante
			 FROM productos_variantes v JOIN productos_colores c ON c.id_color=v.id_color
			 WHERE v.id_producto = :id'
		);
		$vars->execute([':id' => $producto['id_producto']]);

		return [
			'status' => 'success',
			'producto' => $producto,
			'imagenes' => self::imagenesDe((int) $producto['id_producto']),
			'colores' => Colores::deProducto((int) $producto['id_producto']),
			'variantes' => $vars->fetchAll(),
		];
	}

	/* --------------------------------------------------------------- Helpers */

	private static function imagenesDe(int $id_producto): array
	{
		$con = Conexion::getInstance();
		$sth = $con->prepare(
			'SELECT id_imagen, id_color, url_imagen, orden_imagen, principal_imagen FROM productos_imagenes
			 WHERE id_producto = :id ORDER BY orden_imagen, id_imagen'
		);
		$sth->execute([':id' => $id_producto]);

		$imagenes = $sth->fetchAll();
		foreach ($imagenes as &$imagen) {
			$imagen['archivo_imagen'] = $imagen['url_imagen'];
			$imagen['url_imagen'] = self::urlImagenPublica($imagen['url_imagen']);
		}
		unset($imagen);

		return $imagenes;
	}

	public static function urlImagenPublica(string $archivo): ?string
	{
		$archivo = basename($archivo);
		$rutaNueva = PUBLIC_ROOT_HOST . self::DIR_IMGS . $archivo;
		if (is_file($rutaNueva)) {
			return IMGS . 'productos/' . $archivo;
		}
		if (is_file(PUBLIC_ROOT_HOST . 'imgs/' . $archivo)) {
			return IMGS . $archivo;
		}
		return null;
	}

	private static function borrarArchivo(string $archivo): void
	{
		$ruta = PUBLIC_ROOT_HOST . self::DIR_IMGS . basename($archivo);
		if ($archivo !== '' && is_file($ruta)) {
			unlink($ruta);
		}
	}

	private static function readInput(): array
	{
		$nombre = trim((string) ($_POST['nombre'] ?? ''));
		$url = trim((string) ($_POST['url'] ?? ''));
		$descripcion = trim((string) ($_POST['descripcion'] ?? ''));
		$precio = (float) str_replace(',', '.', (string) ($_POST['precio'] ?? '0'));
		if (!is_numeric(str_replace(',', '.', (string)($_POST['precio'] ?? '0')))) return ['status'=>'error', 'message'=>'El precio debe ser numérico'];
		$categoria = (int) ($_POST['id_categoria'] ?? 0);
		$estado = ($_POST['estado'] ?? 'activo') === 'inactivo' ? 'inactivo' : 'activo';

		if ($nombre === '') {
			return ['status' => 'error', 'message' => 'El nombre es obligatorio'];
		}
		if (mb_strlen($nombre) > 150 || mb_strlen($url) > 180 || !is_finite($precio) || $precio > 99999999.99) return ['status' => 'error', 'message' => 'Nombre, URL o precio exceden el límite permitido'];
		if ($precio <= 0) {
			return ['status' => 'error', 'message' => 'El precio debe ser mayor a 0'];
		}
		if ($categoria <= 0) {
			return ['status' => 'error', 'message' => 'Selecciona una categoría'];
		}
		$cat = Conexion::getInstance()->prepare('SELECT 1 FROM categorias WHERE id_categoria = ?');
		$cat->execute([$categoria]);
		if (!$cat->fetchColumn()) return ['status' => 'error', 'message' => 'La categoría no existe'];

		$url = \url_friend($url !== '' ? $url : $nombre);
		if ($url === '') {
			return ['status' => 'error', 'message' => 'La URL no es válida'];
		}

		return [
			'nombre' => $nombre,
			'url' => $url,
			'descripcion' => $descripcion,
			'precio' => number_format($precio, 2, '.', ''),
			'categoria' => $categoria,
			'estado' => $estado,
		];
	}

	private static function readInventarioInicial(): array
	{
		$tallas = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
		$cortes = ['Slim', 'Regular', 'Oversize'];
		$talla = (string) ($_POST['talla'] ?? 'M');
		$corte = (string) ($_POST['corte'] ?? 'Regular');
		$sku = strtoupper(trim((string) ($_POST['sku'] ?? '')));
		$stockRaw = $_POST['stock'] ?? null;
		if (!Variantes::codigoValido($sku)) {
			return ['status' => 'error', 'message' => 'Ingresa un código único de 3 a 50 caracteres con letras y números'];
		}
		$ocupado = Conexion::getInstance()->prepare('SELECT 1 FROM productos_variantes WHERE sku_variante = ?');
		$ocupado->execute([$sku]);
		if ($ocupado->fetchColumn()) {
			return ['status' => 'error', 'message' => 'El código de variante ya está en uso'];
		}

		if ($stockRaw === null || $stockRaw === '' || filter_var($stockRaw, FILTER_VALIDATE_INT) === false) {
			return ['status' => 'error', 'message' => 'Ingresa el stock como un número entero'];
		}
		$stock = (int) $stockRaw;
		if ($stock < 0 || $stock > 2147483647) {
			return ['status' => 'error', 'message' => 'El stock no puede ser negativo'];
		}
		if (!in_array($talla, $tallas, true)) {
			return ['status' => 'error', 'message' => 'Talla no válida'];
		}
		if (!in_array($corte, $cortes, true)) {
			return ['status' => 'error', 'message' => 'Corte no válido'];
		}

		return ['talla' => $talla, 'corte' => $corte, 'sku' => $sku, 'stock' => $stock];
	}

	private static function readAjusteStockTotal(): array
	{
		if (!array_key_exists('stock_total', $_POST)) {
			return ['aplicar' => false];
		}

		$stockRaw = $_POST['stock_total'];
		if ($stockRaw === '' || filter_var($stockRaw, FILTER_VALIDATE_INT) === false) {
			return ['status' => 'error', 'message' => 'Ingresa el stock total como un número entero'];
		}
		$stock = (int) $stockRaw;
		if ($stock < 0 || $stock > 2147483647) {
			return ['status' => 'error', 'message' => 'El stock total no puede ser negativo'];
		}

		return ['aplicar' => true, 'stock' => $stock];
	}

	/** Distribuye el total solicitado entre las variantes existentes del producto. */
	private static function ajustarStockTotal(PDO $con, int $idProducto, int $stockTotal, string $tokenOperacion): void
	{
		$sth = $con->prepare(
			'SELECT id_variante FROM productos_variantes
			 WHERE id_producto = ? ORDER BY id_variante FOR UPDATE'
		);
		$sth->execute([$idProducto]);
		$variantes = $sth->fetchAll();
		$cantidad = count($variantes);
		if ($cantidad === 0) {
			throw new \RuntimeException('El producto no tiene variantes para actualizar el stock');
		}

		$base = intdiv($stockTotal, $cantidad);
		$resto = $stockTotal % $cantidad;
		foreach ($variantes as $indice => $variante) {
			$idVariante = (int) $variante['id_variante'];
			$stockPosterior = $base + ($indice < $resto ? 1 : 0);
			Inventario::ajustar(
				$con,
				$idVariante,
				$stockPosterior,
				'ajuste_manual',
				Acl::usuario()->getId(),
				'Ajuste manual de stock total de producto',
				null,
				null,
				'ajuste_manual_producto:' . $tokenOperacion . ':' . $idVariante
			);
		}
	}

	private static function crearVarianteInicial(PDO $con, int $idProducto, array $inventario): void
	{
		$idColor = self::asegurarColorOriginal($con, $idProducto);
		$sth = $con->prepare(
			'INSERT INTO productos_variantes (id_producto, id_color, talla_variante, corte_variante, sku_variante, stock_variante)
			 VALUES (:producto, :color, :talla, :corte, :sku, 0)'
		);
		$sth->execute([
			':producto' => $idProducto,
			':color' => $idColor,
			':talla' => $inventario['talla'],
			':corte' => $inventario['corte'],
			':sku' => $inventario['sku'],
		]);
		$idVariante = (int) $con->lastInsertId();
		if ($inventario['stock'] > 0) {
			$movimiento = Inventario::entrada(
				$con,
				$idVariante,
				$inventario['stock'],
				'entrada_inicial',
				Acl::usuario()->getId(),
				'Ingreso inicial al crear producto',
				null,
				null,
				'inventario_inicial:variante:' . $idVariante
			);
			if ($movimiento !== Inventario::APLICADO) {
				throw new \DomainException('No se pudo registrar el ingreso inicial de la variante');
			}
		}
	}

	private static function asegurarColorOriginal(PDO $con, int $idProducto): int
	{
		$sth = $con->prepare(
			'SELECT id_color FROM productos_colores WHERE id_producto = ? AND nombre_clave = ? LIMIT 1'
		);
		$sth->execute([$idProducto, 'original']);
		$id = $sth->fetchColumn();
		if ($id) {
			return (int) $id;
		}
		$sth = $con->prepare(
			'INSERT INTO productos_colores (id_producto, nombre_color, abreviatura_color, nombre_clave)
			 VALUES (?, ?, ?, ?)'
		);
		$sth->execute([$idProducto, 'Original', 'ORIG', 'original']);

		return (int) $con->lastInsertId();
	}

	private static function urlEnUso(string $url, int $id): bool
	{
		$con = Conexion::getInstance();
		$sth = $con->prepare('SELECT COUNT(*) FROM productos WHERE url_producto = :url AND id_producto <> :id');
		$sth->execute([':url' => $url, ':id' => $id]);
		return (int) $sth->fetchColumn() > 0;
	}
}
