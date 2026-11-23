<?php

namespace Develoweb\App\Model;

use PDO;

final class Inventario
{
	public const APLICADO = 'aplicado';
	public const YA_APLICADO = 'ya_aplicado';
	public const SIN_CAMBIO = 'sin_cambio';

	private static function exigirTransaccion(PDO $con): void
	{
		if (!$con->inTransaction()) {
			throw new \LogicException('Los movimientos de inventario requieren una transacción activa');
		}
	}

	private static function validarIdOperacion(?string $idOperacion): string
	{
		$idOperacion = trim((string) $idOperacion);
		if ($idOperacion === '' || strlen($idOperacion) > 160 || preg_match('/[\x00-\x1F\x7F]/', $idOperacion)) {
			throw new \DomainException('El identificador de operación de inventario no es válido');
		}
		return $idOperacion;
	}

	public static function validarTokenFormulario(?string $token): string
	{
		$token = strtolower(trim((string) $token));
		if (!preg_match('/\A[a-f0-9]{32}\z/', $token)) {
			throw new \DomainException('El formulario de ajuste expiró. Vuelve a cargar la sección e inténtalo nuevamente');
		}
		return $token;
	}

	private static function modoTrazabilidad(PDO $con): array
	{
		$sth = $con->prepare(
			'SELECT COUNT(*) FROM information_schema.columns
			 WHERE table_schema=DATABASE()
			   AND table_name="inventario_eventos"
			   AND column_name IN ("cantidad","stock_anterior","stock_posterior","motivo","id_pedido","id_solicitud_postventa","id_operacion")'
		);
		$sth->execute();
		$columnas = (int) $sth->fetchColumn();
		if ($columnas === 0) return ['activo' => false, 'item_postventa' => false];
		if ($columnas !== 7) {
			throw new \RuntimeException('El esquema de trazabilidad de inventario está aplicado parcialmente');
		}

		$indice = $con->prepare(
			'SELECT COUNT(*) AS columnas,
			        SUM(column_name="id_operacion" AND seq_in_index=1 AND non_unique=0) AS id_unico_primero
			 FROM information_schema.statistics
			 WHERE table_schema=DATABASE()
			   AND table_name="inventario_eventos"
			   AND index_name="uq_inventario_operacion"
			   AND non_unique=0'
		);
		$indice->execute();
		$estructuraIndice = $indice->fetch();
		if ((int) $estructuraIndice['columnas'] !== 1 || (int) $estructuraIndice['id_unico_primero'] !== 1) {
			throw new \RuntimeException('Falta el índice único de operaciones de inventario');
		}

		$itemPostventa = $con->prepare(
			'SELECT COUNT(*) FROM information_schema.columns
			 WHERE table_schema=DATABASE() AND table_name="inventario_eventos"
			   AND column_name="id_item_postventa"'
		);
		$itemPostventa->execute();
		$tieneItemPostventa = (int) $itemPostventa->fetchColumn() === 1;
		if (!$tieneItemPostventa) return ['activo' => true, 'item_postventa' => false];

		$columna = $con->prepare(
			'SELECT COUNT(*) FROM information_schema.columns
			 WHERE table_schema=DATABASE() AND table_name="inventario_eventos"
			   AND column_name="id_item_postventa" AND data_type="int"
			   AND locate("unsigned",lower(column_type))>0 AND is_nullable="YES"'
		);
		$columna->execute();
		if ((int) $columna->fetchColumn() !== 1) {
			throw new \RuntimeException('La relación del evento al ítem postventa tiene una definición incompatible');
		}

		$indice = $con->prepare(
			'SELECT COUNT(*) AS columnas,
			        SUM(non_unique=1 AND seq_in_index=1 AND column_name="id_item_postventa") AS item_primero
			 FROM information_schema.statistics
			 WHERE table_schema=DATABASE() AND table_name="inventario_eventos"
			   AND index_name="idx_inv_evt_item_postventa_32"'
		);
		$indice->execute();
		$estructuraItem = $indice->fetch();
		if ((int) $estructuraItem['columnas'] !== 1 || (int) $estructuraItem['item_primero'] !== 1) {
			throw new \RuntimeException('Falta el índice de ítem postventa en eventos de inventario');
		}

		$fk = $con->prepare(
			'SELECT COUNT(*),COALESCE(SUM(
			    rc.delete_rule="RESTRICT" AND rc.update_rule IN ("RESTRICT","NO ACTION")
			    AND k.column_name="id_item_postventa" AND k.ordinal_position=1
			    AND k.referenced_table_schema=DATABASE()
			    AND k.referenced_table_name="solicitudes_postventa_items"
			    AND k.referenced_column_name="id_item_postventa"
			  ),0)
			 FROM information_schema.referential_constraints rc
			 JOIN information_schema.key_column_usage k
			   ON k.constraint_schema=rc.constraint_schema AND k.table_name=rc.table_name
			  AND k.constraint_name=rc.constraint_name
			 WHERE rc.constraint_schema=DATABASE() AND rc.table_name="inventario_eventos"
			   AND rc.constraint_name="fk_inv_evt_item_postventa_32"'
		);
		$fk->execute();
		$estructuraFk = $fk->fetch(PDO::FETCH_NUM);
		if ((int) $estructuraFk[0] !== 1 || (int) $estructuraFk[1] !== 1) {
			throw new \RuntimeException('Falta la FK de trazabilidad al ítem postventa');
		}

		return ['activo' => true, 'item_postventa' => true];
	}

	private static function operacionExistente(PDO $con, bool $trazabilidad, bool $itemPostventa, string $idOperacion, array $esperado): bool
	{
		if (!$trazabilidad) return false;
		$columnas = 'id_variante,tipo_evento,cantidad,stock_posterior,motivo,id_pedido,id_solicitud_postventa,id_usuario_sistema';
		if ($itemPostventa) $columnas .= ',id_item_postventa';
		$sth = $con->prepare(
			'SELECT ' . $columnas . ' FROM inventario_eventos WHERE id_operacion=? FOR UPDATE'
		);
		$sth->execute([$idOperacion]);
		$existente = $sth->fetch();
		if (!$existente) return false;

		foreach ($esperado as $campo => $valor) {
			$actual = $existente[$campo] ?? null;
			if ($actual === null || $valor === null) {
				if ($actual !== $valor) {
					throw new \DomainException('El identificador de inventario ya pertenece a otra operación');
				}
			} elseif ((string) $actual !== (string) $valor) {
				throw new \DomainException('El identificador de inventario ya pertenece a otra operación');
			}
		}
		return true;
	}

	private static function registrar(PDO $con, bool $trazabilidad, bool $itemPostventa, int $idVariante, string $tipo, int $cantidad, int $stockAnterior, int $stockPosterior, ?int $idUsuario, ?string $motivo, ?int $idPedido, ?int $idSolicitud, string $idOperacion, ?int $idItemPostventa): void
	{
		if ($trazabilidad) {
			$columnas = 'id_variante,tipo_evento,cantidad,stock_anterior,stock_posterior,motivo,id_pedido,id_solicitud_postventa,id_operacion,id_usuario_sistema';
			$marcadores = '?,?,?,?,?,?,?,?,?,?';
			$valores = [
				$idVariante,
				$tipo,
				$cantidad,
				$stockAnterior,
				$stockPosterior,
				$motivo,
				$idPedido,
				$idSolicitud,
				$idOperacion,
				$idUsuario,
			];
			if ($itemPostventa) {
				$columnas .= ',id_item_postventa';
				$marcadores .= ',?';
				$valores[] = $idItemPostventa;
			}
			$sth = $con->prepare('INSERT INTO inventario_eventos (' . $columnas . ') VALUES (' . $marcadores . ')');
			$sth->execute($valores);
			return;
		}

		$sth = $con->prepare(
			'INSERT INTO inventario_eventos (id_variante,tipo_evento,id_usuario_sistema) VALUES (?,?,?)'
		);
		$sth->execute([$idVariante, $tipo, $idUsuario]);
	}

	public static function entrada(PDO $con, int $idVariante, int $cantidad, string $tipo, ?int $idUsuario, ?string $motivo, ?int $idPedido = null, ?int $idSolicitud = null, ?string $idOperacion = null, ?int $idItemPostventa = null): string
	{
		if ($cantidad < 1) throw new \DomainException('La cantidad de entrada debe ser mayor que cero');
		self::exigirTransaccion($con);
		$idOperacion = self::validarIdOperacion($idOperacion);
		$modo = self::modoTrazabilidad($con);
		$trazabilidad = $modo['activo'];
		if ($idItemPostventa !== null && (!$modo['item_postventa'] || $idItemPostventa <= 0)) {
			throw new \RuntimeException('La relación de trazabilidad al ítem postventa no está disponible');
		}
		if ($idItemPostventa !== null) {
			if ($idSolicitud === null) {
				throw new \DomainException('El movimiento postventa requiere una solicitud asociada');
			}
			$item = $con->prepare(
				'SELECT id_variante,id_solicitud_postventa,cantidad_reembolsada
				 FROM solicitudes_postventa_items WHERE id_item_postventa=? FOR UPDATE'
			);
			$item->execute([$idItemPostventa]);
			$datosItem = $item->fetch();
			if (!$datosItem || (int) $datosItem['id_variante'] !== $idVariante
				|| (int) $datosItem['id_solicitud_postventa'] !== $idSolicitud
				|| $datosItem['cantidad_reembolsada'] === null
				|| (int) $datosItem['cantidad_reembolsada'] !== $cantidad) {
				throw new \DomainException('El movimiento no coincide con la distribución del reembolso');
			}
		}

		$sth = $con->prepare('SELECT stock_variante FROM productos_variantes WHERE id_variante=? FOR UPDATE');
		$sth->execute([$idVariante]);
		$anterior = $sth->fetchColumn();
		if ($anterior === false) throw new \DomainException('Variante no encontrada');
		$anterior = (int) $anterior;
		$esperado = [
			'id_variante' => $idVariante,
			'tipo_evento' => $tipo,
			'cantidad' => $cantidad,
			'motivo' => $motivo,
			'id_pedido' => $idPedido,
			'id_solicitud_postventa' => $idSolicitud,
			'id_usuario_sistema' => $idUsuario,
		];
		if ($modo['item_postventa']) $esperado['id_item_postventa'] = $idItemPostventa;
		if (self::operacionExistente($con, $trazabilidad, $modo['item_postventa'], $idOperacion, $esperado)) return self::YA_APLICADO;

		$update = $con->prepare('UPDATE productos_variantes SET stock_variante=stock_variante+? WHERE id_variante=?');
		$update->execute([$cantidad, $idVariante]);
		if ($update->rowCount() !== 1) throw new \DomainException('No se pudo registrar la entrada de inventario');
		$posterior = $anterior + $cantidad;
		self::registrar($con, $trazabilidad, $modo['item_postventa'], $idVariante, $tipo, $cantidad, $anterior, $posterior, $idUsuario, $motivo, $idPedido, $idSolicitud, $idOperacion, $idItemPostventa);
		return self::APLICADO;
	}

	public static function salida(PDO $con, int $idVariante, int $cantidad, string $tipo, ?int $idUsuario, ?string $motivo, ?int $idPedido = null, ?int $idSolicitud = null, ?string $idOperacion = null, ?string $detalleCliente = null): string
	{
		if ($cantidad < 1) throw new \DomainException('La cantidad de salida debe ser mayor que cero');
		self::exigirTransaccion($con);
		$idOperacion = self::validarIdOperacion($idOperacion);
		$modo = self::modoTrazabilidad($con);
		$trazabilidad = $modo['activo'];

		$sth = $con->prepare('SELECT stock_variante FROM productos_variantes WHERE id_variante=? FOR UPDATE');
		$sth->execute([$idVariante]);
		$anterior = $sth->fetchColumn();
		if ($anterior === false) throw new \DomainException('Variante no encontrada');
		$anterior = (int) $anterior;
		$esperado = [
			'id_variante' => $idVariante,
			'tipo_evento' => $tipo,
			'cantidad' => $cantidad,
			'motivo' => $motivo,
			'id_pedido' => $idPedido,
			'id_solicitud_postventa' => $idSolicitud,
			'id_usuario_sistema' => $idUsuario,
		];
		if ($modo['item_postventa']) $esperado['id_item_postventa'] = null;
		if (self::operacionExistente($con, $trazabilidad, $modo['item_postventa'], $idOperacion, $esperado)) return self::YA_APLICADO;
		if ($anterior < $cantidad) {
			throw new \RuntimeException($detalleCliente !== null
				? 'STOCK_INSUFICIENTE:' . $detalleCliente
				: 'Stock insuficiente');
		}

		$update = $con->prepare('UPDATE productos_variantes SET stock_variante=stock_variante-? WHERE id_variante=? AND stock_variante>=?');
		$update->execute([$cantidad, $idVariante, $cantidad]);
		if ($update->rowCount() !== 1) throw new \RuntimeException('Stock insuficiente');
		$posterior = $anterior - $cantidad;
		self::registrar($con, $trazabilidad, $modo['item_postventa'], $idVariante, $tipo, $cantidad, $anterior, $posterior, $idUsuario, $motivo, $idPedido, $idSolicitud, $idOperacion, null);
		return self::APLICADO;
	}

	public static function ajustar(PDO $con, int $idVariante, int $stockPosterior, string $tipo, ?int $idUsuario, ?string $motivo, ?int $idPedido = null, ?int $idSolicitud = null, ?string $idOperacion = null): string
	{
		if ($stockPosterior < 0) throw new \DomainException('El stock no puede ser negativo');
		self::exigirTransaccion($con);
		$idOperacion = self::validarIdOperacion($idOperacion);
		$modo = self::modoTrazabilidad($con);
		$trazabilidad = $modo['activo'];

		$sth = $con->prepare('SELECT stock_variante FROM productos_variantes WHERE id_variante=? FOR UPDATE');
		$sth->execute([$idVariante]);
		$anterior = $sth->fetchColumn();
		if ($anterior === false) throw new \DomainException('Variante no encontrada');
		$anterior = (int) $anterior;
		$esperado = [
			'id_variante' => $idVariante,
			'tipo_evento' => $tipo,
			'stock_posterior' => $stockPosterior,
			'motivo' => $motivo,
			'id_pedido' => $idPedido,
			'id_solicitud_postventa' => $idSolicitud,
			'id_usuario_sistema' => $idUsuario,
		];
		if ($modo['item_postventa']) $esperado['id_item_postventa'] = null;
		if (self::operacionExistente($con, $trazabilidad, $modo['item_postventa'], $idOperacion, $esperado)) return self::YA_APLICADO;
		if ($anterior === $stockPosterior) return self::SIN_CAMBIO;

		$update = $con->prepare('UPDATE productos_variantes SET stock_variante=? WHERE id_variante=?');
		$update->execute([$stockPosterior, $idVariante]);
		if ($update->rowCount() !== 1) throw new \DomainException('No se pudo ajustar el stock');
		$cantidad = abs($stockPosterior - $anterior);
		self::registrar($con, $trazabilidad, $modo['item_postventa'], $idVariante, $tipo, $cantidad, $anterior, $stockPosterior, $idUsuario, $motivo, $idPedido, $idSolicitud, $idOperacion, null);
		return self::APLICADO;
	}
}
