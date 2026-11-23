<?php

namespace Develoweb\App\Model;

class Variantes
{
	private const SECCION = 'variantes';
	private const TALLAS = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
	private const CORTES = ['No aplica', 'Slim', 'Regular', 'Oversize'];

	public static function skuAutomatico(int $producto, string $abreviaturaColor, string $talla, string $corte): string
	{
		$abreviaturasCorte = ['No aplica'=>'NAC','Slim'=>'SLM','Regular'=>'REG','Oversize'=>'OVR'];
		if ($producto <= 0 || !preg_match('/^[A-Z0-9]+(?:-[1-9][0-9]*)?$/D', $abreviaturaColor)
			|| !in_array($talla, self::TALLAS, true) || !isset($abreviaturasCorte[$corte])) {
			throw new \InvalidArgumentException('Datos no válidos para generar el SKU de la variante');
		}
		return Productos::codigo($producto) . '-' . $abreviaturaColor . '-' . $talla . '-' . $abreviaturasCorte[$corte];
	}

	/** SKU manual al crear producto: 3–50 caracteres, solo letras/números, al menos una letra y un dígito. */
	public static function codigoValido(string $sku): bool
	{
		return (bool) preg_match('/^(?=.*[A-Za-z])(?=.*[0-9])[A-Za-z0-9]{3,50}$/D', $sku);
	}

	public static function get(): array
	{
		$con = Conexion::getInstance();
		$sth = $con->query(
			"SELECT v.id_variante, v.id_producto, v.id_color, c.nombre_color, v.sku_variante, v.talla_variante, v.corte_variante, v.stock_variante,
			        p.nombre_producto
			 FROM productos_variantes v
			 INNER JOIN productos p ON p.id_producto = v.id_producto
			 INNER JOIN productos_colores c ON c.id_color = v.id_color
			 ORDER BY p.nombre_producto ASC, v.talla_variante ASC"
		);
		return $sth->fetchAll();
	}

	public static function getById(): array
	{
		if ($error = Acl::guard(self::SECCION)) {
			return $error;
		}

		$id = (int) ($_POST['id'] ?? 0);
		$con = Conexion::getInstance();
		$sth = $con->prepare(
			'SELECT v.*, p.nombre_producto, c.nombre_color FROM productos_variantes v
			 INNER JOIN productos p ON p.id_producto = v.id_producto
			 INNER JOIN productos_colores c ON c.id_color = v.id_color
			 WHERE v.id_variante = :id'
		);
		$sth->execute([':id' => $id]);
		$row = $sth->fetch();
		if (!$row) {
			return ['status' => 'error', 'message' => 'Variante no encontrada'];
		}
		return ['status' => 'success', 'variante' => $row];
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
		if (self::comboEnUso($datos['id_producto'], $datos['id_color'], $datos['talla'], $datos['corte'], 0)) {
			return ['status' => 'error', 'message' => 'La combinación de color, talla y corte ya existe'];
		}

		$con = Conexion::getInstance();
		$color = $con->prepare('SELECT abreviatura_color FROM productos_colores WHERE id_color=? AND id_producto=?');
		$color->execute([$datos['id_color'], $datos['id_producto']]);
		$abreviatura = $color->fetchColumn();
		$sku = self::skuAutomatico($datos['id_producto'], (string) $abreviatura, $datos['talla'], $datos['corte']);
		if (self::skuEnUso($sku, 0)) return ['status'=>'error','message'=>'El SKU generado ya está asignado. Revisa las abreviaturas de color del producto.'];
		$con->beginTransaction();
		try {
			$sth = $con->prepare(
				'INSERT INTO productos_variantes (id_producto, id_color, talla_variante, corte_variante, sku_variante, stock_variante)
				 VALUES (:producto, :color, :talla, :corte, :sku, :stock)'
			);
			$sth->execute([
				':producto' => $datos['id_producto'],
				':color' => $datos['id_color'],
				':talla' => $datos['talla'],
				':corte' => $datos['corte'],
				':sku' => $sku,
				':stock' => 0,
			]);
			$id = (int) $con->lastInsertId();
			if ($datos['stock'] > 0) {
				$movimiento = Inventario::entrada(
					$con,
					$id,
					$datos['stock'],
					'entrada_inicial',
					Acl::usuario()->getId(),
					'Ingreso inicial al crear variante',
					null,
					null,
					'inventario_inicial:variante:' . $id
				);
				if ($movimiento !== Inventario::APLICADO) {
					throw new \DomainException('No se pudo registrar el ingreso inicial de la variante');
				}
			}
			$con->commit();
			return ['status' => 'success', 'message' => 'Variante creada', 'id' => $id, 'sku' => $sku];
		} catch (\PDOException $e) {
			if ($con->inTransaction()) $con->rollBack();
			if ($e->getCode() === '23000') {
				if (self::comboEnUso($datos['id_producto'], $datos['id_color'], $datos['talla'], $datos['corte'], 0)) {
					return ['status'=>'error','message'=>'La combinación de producto, color, talla y corte ya existe'];
				}
				if (self::skuEnUso($sku, 0)) return ['status'=>'error','message'=>'El SKU generado ya está asignado. Revisa las abreviaturas de color del producto.'];
			}
			error_log('Kloset · crear variante: ' . $e->getMessage());
			return ['status'=>'error','message'=>'No se pudo crear la variante'];
		} catch (\DomainException $e) {
			if ($con->inTransaction()) $con->rollBack();
			return ['status'=>'error','message'=>$e->getMessage()];
		} catch (\Throwable $e) {
			if ($con->inTransaction()) $con->rollBack();
			error_log('Kloset · crear variante: ' . $e->getMessage());
			return ['status'=>'error','message'=>'No se pudo crear la variante'];
		}
	}

	public static function updateVariante(): array
	{
		if ($error = Acl::guard(self::SECCION)) {
			return $error;
		}

		$id = (int) ($_POST['id'] ?? 0);
		if ($id <= 0) {
			return ['status' => 'error', 'message' => 'Variante no válida'];
		}

		$datos = self::readInput();
		if (isset($datos['status'])) {
			return $datos;
		}
		if (self::comboEnUso($datos['id_producto'], $datos['id_color'], $datos['talla'], $datos['corte'], $id)) {
			return ['status' => 'error', 'message' => 'La combinación de color, talla y corte ya existe'];
		}

		try {
			$idOperacion = 'ajuste_manual:'
				. Inventario::validarTokenFormulario((string) ($_POST['id_operacion_ajuste'] ?? ''))
				. ':' . $id;
		} catch (\DomainException $e) {
			return ['status'=>'error','message'=>$e->getMessage()];
		}

		$con = Conexion::getInstance();
		$con->beginTransaction();
		try {
		$existe = $con->prepare('SELECT * FROM productos_variantes WHERE id_variante = ? FOR UPDATE');
		$existe->execute([$id]);
		$actual = $existe->fetch();
		if (!$actual) {
			$con->rollBack();
			return ['status' => 'error', 'message' => 'Variante no encontrada'];
		}
		if ((int)$actual['id_producto'] !== $datos['id_producto'] || (int)$actual['id_color'] !== $datos['id_color'] || $actual['talla_variante'] !== $datos['talla'] || $actual['corte_variante'] !== $datos['corte']) {
			foreach (['pedidos_items', 'carritos_items', 'prendas_guardadas_clientes'] as $tabla) {
				$usos = $con->prepare("SELECT COUNT(*) FROM $tabla WHERE id_variante = ?");
				$usos->execute([$id]);
				if ($usos->fetchColumn()) {
					$con->rollBack();
					return ['status' => 'error', 'message' => 'No cambies la identidad de una variante usada por clientes. Crea otra variante.'];
				}
			}
			$eventos = $con->prepare('SELECT COUNT(*) FROM inventario_eventos WHERE id_variante=?');
			$eventos->execute([$id]);
			if ((int) $eventos->fetchColumn() > 0) {
				$con->rollBack();
				return ['status' => 'error', 'message' => 'No cambies la identidad de una variante con historial de inventario. Crea otra variante.'];
			}
		}
		$identidadCambio = (int)$actual['id_producto'] !== $datos['id_producto']
			|| (int)$actual['id_color'] !== $datos['id_color']
			|| $actual['talla_variante'] !== $datos['talla']
			|| $actual['corte_variante'] !== $datos['corte'];
		$sku = (string) $actual['sku_variante'];
		if ($identidadCambio) {
			$color = $con->prepare('SELECT abreviatura_color FROM productos_colores WHERE id_color=? AND id_producto=?');
			$color->execute([$datos['id_color'], $datos['id_producto']]);
			$sku = self::skuAutomatico($datos['id_producto'], (string) $color->fetchColumn(), $datos['talla'], $datos['corte']);
			if (self::skuEnUso($sku, $id)) {
				$con->rollBack();
				return ['status'=>'error','message'=>'El SKU generado ya está asignado. Revisa las abreviaturas de color del producto.'];
			}
		}
		$sth = $con->prepare(
			'UPDATE productos_variantes SET id_producto = :producto, id_color = :color, talla_variante = :talla,
			 corte_variante = :corte, sku_variante = :sku
			 WHERE id_variante = :id'
		);
		try { $sth->execute([
			':producto' => $datos['id_producto'],
			':color' => $datos['id_color'],
			':talla' => $datos['talla'],
			':corte' => $datos['corte'],
			':sku' => $sku,
			':id' => $id,
		]); } catch (\PDOException $e) {
			if ($con->inTransaction()) $con->rollBack();
			if ($e->getCode() === '23000') {
				if (self::comboEnUso($datos['id_producto'], $datos['id_color'], $datos['talla'], $datos['corte'], $id)) return ['status'=>'error','message'=>'La combinación de producto, color, talla y corte ya existe'];
				if (self::skuEnUso($sku, $id)) return ['status'=>'error','message'=>'El SKU generado ya está asignado. Revisa las abreviaturas de color del producto.'];
			}
			throw $e;
		}
			Inventario::ajustar(
				$con,
				$id,
				$datos['stock'],
				'ajuste_manual',
				Acl::usuario()->getId(),
				'Ajuste manual de variante',
				null,
				null,
				$idOperacion
			);
		$con->commit();

		return [
			'status' => 'success',
			'message' => 'Variante actualizada',
			'id' => $id,
			'sku' => $sku,
			'id_operacion_ajuste' => bin2hex(random_bytes(16)),
		];
		} catch (\DomainException $e) {
			if ($con->inTransaction()) $con->rollBack();
			return ['status'=>'error','message'=>$e->getMessage()];
		} catch (\Throwable $e) {
			if ($con->inTransaction()) $con->rollBack();
			error_log('Kloset · actualizar variante: ' . $e->getMessage());
			return ['status'=>'error','message'=>'No se pudo actualizar la variante'];
		}
	}

	public static function deleteVariante(): array
	{
		if ($error = Acl::guard(self::SECCION)) {
			return $error;
		}

		$id = (int) ($_POST['id'] ?? 0);
		if ($id <= 0) {
			return ['status' => 'error', 'message' => 'Variante no válida'];
		}

		$con = Conexion::getInstance();
		$con->beginTransaction();
		try {
			$lock = $con->prepare('SELECT id_variante FROM productos_variantes WHERE id_variante=? FOR UPDATE');
			$lock->execute([$id]);
			if (!$lock->fetchColumn()) {
				$con->rollBack();
				return ['status'=>'error','message'=>'Variante no encontrada'];
			}

			$sth = $con->prepare('SELECT COUNT(*) FROM pedidos_items WHERE id_variante=?');
			$sth->execute([$id]);
			if ((int) $sth->fetchColumn() > 0) {
				$con->rollBack();
				return ['status' => 'error', 'message' => 'No se puede eliminar: la variante tiene pedidos asociados'];
			}
			$sth = $con->prepare('SELECT COUNT(*) FROM carritos_items WHERE id_variante=?');
			$sth->execute([$id]);
			if ((int) $sth->fetchColumn() > 0) {
				$con->rollBack();
				return ['status' => 'error', 'message' => 'No se puede eliminar: hay bolsas de clientes con esta variante'];
			}
			$sth = $con->prepare('SELECT COUNT(*) FROM prendas_guardadas_clientes WHERE id_variante=?');
			$sth->execute([$id]);
			if ((int) $sth->fetchColumn() > 0) {
				$con->rollBack();
				return ['status'=>'error','message'=>'No se puede eliminar: hay prendas guardadas con esta variante'];
			}
			$sth = $con->prepare('SELECT COUNT(*) FROM inventario_eventos WHERE id_variante=?');
			$sth->execute([$id]);
			if ((int) $sth->fetchColumn() > 0) {
				$con->rollBack();
				return ['status'=>'error','message'=>'No se puede eliminar: la variante tiene historial de movimientos de inventario'];
			}

			$sth = $con->prepare('DELETE FROM productos_variantes WHERE id_variante=?');
			$sth->execute([$id]);
			if ($sth->rowCount() === 0) {
				$con->rollBack();
				return ['status'=>'error','message'=>'Variante no encontrada'];
			}
			$con->commit();
			return ['status' => 'success', 'message' => 'Variante eliminada'];
		} catch (\PDOException $e) {
			if ($con->inTransaction()) $con->rollBack();
			if (str_contains((string) ($e->errorInfo[2] ?? ''), 'fk_inventario_evento_variante')) {
				return ['status'=>'error','message'=>'No se puede eliminar: la variante tiene historial de movimientos de inventario'];
			}
			error_log('Kloset · eliminar variante: ' . $e->getMessage());
			return ['status'=>'error','message'=>'No se pudo eliminar la variante'];
		} catch (\Throwable $e) {
			if ($con->inTransaction()) $con->rollBack();
			error_log('Kloset · eliminar variante: ' . $e->getMessage());
			return ['status'=>'error','message'=>'No se pudo eliminar la variante'];
		}
	}

	private static function readInput(): array
	{
		$idProducto = (int) ($_POST['id_producto'] ?? 0);
		$idColor = (int) ($_POST['id_color'] ?? 0);
		$talla = (string) ($_POST['talla'] ?? '');
		$corte = (string) ($_POST['corte'] ?? '');
		$stock = (int) ($_POST['stock'] ?? 0);
		if (filter_var($_POST['stock'] ?? 0, FILTER_VALIDATE_INT) === false || $stock > 2147483647) return ['status'=>'error', 'message'=>'El stock debe ser un entero entre 0 y 2147483647'];

		if ($idProducto <= 0) {
			return ['status' => 'error', 'message' => 'Selecciona un producto'];
		}
		$existe = Conexion::getInstance()->prepare('SELECT 1 FROM productos WHERE id_producto = ?');
		$existe->execute([$idProducto]);
		if (!$existe->fetchColumn()) return ['status'=>'error', 'message'=>'El producto no existe'];
		$color = Conexion::getInstance()->prepare('SELECT 1 FROM productos_colores WHERE id_color=? AND id_producto=?');
		$color->execute([$idColor,$idProducto]);
		if (!$color->fetchColumn()) return ['status'=>'error','message'=>'Selecciona un color del producto'];
		if (!in_array($talla, self::TALLAS, true)) {
			return ['status' => 'error', 'message' => 'Talla no válida'];
		}
		if (!in_array($corte, self::CORTES, true)) {
			return ['status' => 'error', 'message' => 'Corte no válido'];
		}
		if ($stock < 0) {
			return ['status' => 'error', 'message' => 'El stock no puede ser negativo'];
		}

		return ['id_producto' => $idProducto, 'id_color' => $idColor, 'talla' => $talla, 'corte' => $corte, 'stock' => $stock];
	}

	private static function skuEnUso(string $sku, int $id): bool
	{
		$con = Conexion::getInstance();
		$sth = $con->prepare('SELECT COUNT(*) FROM productos_variantes WHERE sku_variante = :sku AND id_variante <> :id');
		$sth->execute([':sku' => $sku, ':id' => $id]);
		return (int) $sth->fetchColumn() > 0;
	}

	private static function comboEnUso(int $idProducto, int $idColor, string $talla, string $corte, int $id): bool
	{
		$con = Conexion::getInstance();
		$sth = $con->prepare(
			'SELECT COUNT(*) FROM productos_variantes
			 WHERE id_producto = :p AND id_color = :color AND talla_variante = :t AND corte_variante = :c AND id_variante <> :id'
		);
		$sth->execute([':p' => $idProducto, ':color' => $idColor, ':t' => $talla, ':c' => $corte, ':id' => $id]);
		return (int) $sth->fetchColumn() > 0;
	}
}
