<?php
declare(strict_types=1);
if (PHP_SAPI !== 'cli') exit;

require dirname(__DIR__).'/app/utilities/vendor/autoload.php';
require dirname(__DIR__).'/inc.core.php';
require APP_UTILITIES.'Libs.php';

use Develoweb\App\Model\Acl;
use Develoweb\App\Model\Conexion;
use Develoweb\App\Model\Inventario;
use Develoweb\App\Model\Usuario;

function comprobar(bool $ok, string $mensaje): void
{
	if (!$ok) throw new RuntimeException($mensaje);
}

$con = Conexion::getInstance();
$adminId = (int) $con->query(
	"SELECT u.id_usuario_sistema FROM sistema_usuarios u
	 JOIN sistema_roles r ON r.id_rol=u.id_rol
	 WHERE r.nombre_rol='Administrador' AND u.estado_usuario_sistema='activo' LIMIT 1"
)->fetchColumn();
comprobar($adminId > 0, 'Se necesita un administrador activo');
$admin = new Usuario($adminId);
$admin->setLogeado(true);
$_SESSION['usuario'] = $admin;

$sufijo = bin2hex(random_bytes(6));
$categoriaId = (int) $con->query("SELECT id_categoria FROM categorias WHERE estado_categoria='activo' LIMIT 1")->fetchColumn();
$productId = 0;
$colorId = 0;
$variantId = 0;
$triggerCreado = false;
$soportaTrazabilidad = false;

try {
	$con->beginTransaction();
	$stmt = $con->prepare(
		'INSERT INTO productos (id_categoria,nombre_producto,url_producto,descripcion_producto,precio_producto,estado_producto)
		 VALUES (?, ?, ?, ?, ?, ?)'
	);
	$stmt->execute([$categoriaId, 'QA Inventario '.$sufijo, 'qa-inventario-'.$sufijo, 'Temporal Fase 3.1', '99.90', 'activo']);
	$productId = (int) $con->lastInsertId();

	$stmt = $con->prepare(
		'INSERT INTO productos_colores (id_producto,nombre_color,abreviatura_color,nombre_clave)
		 VALUES (?, ?, ?, ?)'
	);
	$stmt->execute([$productId, 'QA Azul '.$sufijo, 'QA'.$sufijo, 'qa azul '.$sufijo]);
	$colorId = (int) $con->lastInsertId();

	$stmt = $con->prepare(
		'INSERT INTO productos_variantes (id_producto,id_color,talla_variante,corte_variante,sku_variante,stock_variante)
		 VALUES (?, ?, ?, ?, ?, ?)'
	);
	$sku = 'QAINV'.$sufijo;
	$stmt->execute([$productId, $colorId, 'M', 'Regular', $sku, 10]);
	$variantId = (int) $con->lastInsertId();
	$con->commit();

	$columnCheck = $con->prepare(
		'SELECT COUNT(*) FROM information_schema.columns
		 WHERE table_schema=DATABASE() AND table_name="inventario_eventos" AND column_name="id_operacion"'
	);
	$columnCheck->execute();
	$soportaTrazabilidad = (int) $columnCheck->fetchColumn() === 1;

	$eventosAntes = (int) $con->query("SELECT COUNT(*) FROM inventario_eventos WHERE id_variante=$variantId")->fetchColumn();
	try {
		Inventario::entrada($con, $variantId, 1, 'entrada_fuera_transaccion', $adminId, 'Prueba sin transacción', null, null, 'inventory_v31:sin-transaccion:'.$sufijo);
		throw new RuntimeException('El helper permitió mover stock fuera de una transacción');
	} catch (LogicException $e) {
	}
	$stock = (int) $con->query("SELECT stock_variante FROM productos_variantes WHERE id_variante=$variantId")->fetchColumn();
	$eventosDespues = (int) $con->query("SELECT COUNT(*) FROM inventario_eventos WHERE id_variante=$variantId")->fetchColumn();
	comprobar($stock === 10 && $eventosDespues === $eventosAntes, 'El helper alteró stock o eventos fuera de una transacción');

	$con->beginTransaction();
	$entrada = Inventario::entrada(
		$con,
		$variantId,
		2,
		'entrada_prueba',
		$adminId,
		'Entrada temporal de prueba',
		null,
		null,
		'inventory_v31:entrada:'.$sufijo
	);
	comprobar($entrada === Inventario::APLICADO, 'La primera entrada no se registró');
	$stock = (int) $con->query("SELECT stock_variante FROM productos_variantes WHERE id_variante=$variantId")->fetchColumn();
	comprobar($stock === 12, 'Entrada no dejó stock 12');
	$con->commit();

	$con->beginTransaction();
	$repetida = Inventario::entrada(
		$con,
		$variantId,
		2,
		'entrada_prueba',
		$adminId,
		'Entrada temporal de prueba',
		null,
		null,
		'inventory_v31:entrada:'.$sufijo
	);
	$stock = (int) $con->query("SELECT stock_variante FROM productos_variantes WHERE id_variante=$variantId")->fetchColumn();
	if ($soportaTrazabilidad) {
		comprobar($repetida === Inventario::YA_APLICADO, 'Una repetición no identificó el movimiento ya aplicado');
		comprobar($stock === 12, 'Una entrada repetida alteró el stock');
	} else {
		comprobar($repetida === Inventario::APLICADO, 'El modo previo a la migración no registró la entrada de compatibilidad');
		comprobar($stock === 14, 'El fallback sin migración debe reflejar una entrada en la prueba');
	}
	$con->commit();

	$con->beginTransaction();
	$salida = Inventario::salida(
		$con,
		$variantId,
		3,
		'salida_prueba',
		$adminId,
		'Salida temporal de prueba',
		null,
		null,
		'inventory_v31:salida:'.$sufijo
	);
	comprobar($salida === Inventario::APLICADO, 'La salida no se registró');
	$stock = (int) $con->query("SELECT stock_variante FROM productos_variantes WHERE id_variante=$variantId")->fetchColumn();
	$esperadoSalida = $soportaTrazabilidad ? 9 : 11;
	comprobar($stock === $esperadoSalida, 'Salida dejó stock incorrecto');
	$con->commit();

	$con->beginTransaction();
	$cantidadInsuficiente = $soportaTrazabilidad ? 10 : 12;
	try {
		Inventario::salida(
			$con,
			$variantId,
			$cantidadInsuficiente,
			'salida_insuficiente',
			$adminId,
			'Prueba de stock insuficiente',
			null,
			null,
			'inventory_v31:insuficiente:'.$sufijo
		);
		throw new RuntimeException('Se aceptó una salida sin stock suficiente');
	} catch (RuntimeException $e) {
		if (!str_starts_with($e->getMessage(), 'Stock insuficiente')) throw $e;
	}
	$con->rollBack();
	$stock = (int) $con->query("SELECT stock_variante FROM productos_variantes WHERE id_variante=$variantId")->fetchColumn();
	$esperadoInsuficiente = $soportaTrazabilidad ? 9 : 11;
	comprobar($stock === $esperadoInsuficiente, 'Stock insuficiente modificó el stock');

	$con->beginTransaction();
	$ajuste = Inventario::ajustar(
		$con,
		$variantId,
		7,
		'ajuste_prueba',
		$adminId,
		'Ajuste temporal de prueba',
		null,
		null,
		'inventory_v31:ajuste:'.$sufijo
	);
	comprobar($ajuste === Inventario::APLICADO, 'El ajuste no se registró');
	$stock = (int) $con->query("SELECT stock_variante FROM productos_variantes WHERE id_variante=$variantId")->fetchColumn();
	comprobar($stock === 7, 'Ajuste no dejó stock 7');
	$con->commit();

	$con->beginTransaction();
	$ajusteRepetido = Inventario::ajustar(
		$con,
		$variantId,
		7,
		'ajuste_prueba',
		$adminId,
		'Ajuste temporal de prueba',
		null,
		null,
		'inventory_v31:ajuste:'.$sufijo
	);
	comprobar(
		$ajusteRepetido === ($soportaTrazabilidad ? Inventario::YA_APLICADO : Inventario::SIN_CAMBIO),
		'Un ajuste repetido no identificó correctamente su resultado'
	);
	$con->commit();

	$ajustesCiclo = [
		['inventory_v31:ciclo:a:'.$sufijo, 8],
		['inventory_v31:ciclo:b:'.$sufijo, 7],
		['inventory_v31:ciclo:c:'.$sufijo, 8],
	];
	foreach ($ajustesCiclo as [$operacion, $destino]) {
		$con->beginTransaction();
		$resultado = Inventario::ajustar($con, $variantId, $destino, 'ajuste_prueba', $adminId, 'Ciclo de ajustes temporal', null, null, $operacion);
		comprobar($resultado === Inventario::APLICADO, 'Un ajuste nuevo del ciclo no se aplicó');
		$con->commit();
	}
	$stock = (int) $con->query("SELECT stock_variante FROM productos_variantes WHERE id_variante=$variantId")->fetchColumn();
	comprobar($stock === 8, 'El ciclo A→B→A→B no dejó el saldo esperado');
	if ($soportaTrazabilidad) {
		$eventosCiclo = $con->prepare('SELECT COUNT(*) FROM inventario_eventos WHERE id_operacion IN (?,?,?)');
		$eventosCiclo->execute(array_column($ajustesCiclo, 0));
		comprobar((int) $eventosCiclo->fetchColumn() === 3, 'El ciclo reutilizó o duplicó identificadores de operación');

		$con->beginTransaction();
		$repetidoCiclo = Inventario::ajustar($con, $variantId, 8, 'ajuste_prueba', $adminId, 'Ciclo de ajustes temporal', null, null, $ajustesCiclo[2][0]);
		comprobar($repetidoCiclo === Inventario::YA_APLICADO, 'El reintento no reconoció la operación ya aplicada');
		$con->commit();

		$con->beginTransaction();
		try {
			Inventario::ajustar($con, $variantId, 9, 'ajuste_prueba', $adminId, 'Ciclo de ajustes temporal', null, null, $ajustesCiclo[2][0]);
			throw new RuntimeException('Se aceptó reutilizar un identificador con parámetros diferentes');
		} catch (DomainException $e) {
			$con->rollBack();
		}
		$stock = (int) $con->query("SELECT stock_variante FROM productos_variantes WHERE id_variante=$variantId")->fetchColumn();
		comprobar($stock === 8, 'Un identificador conflictivo modificó el stock');
	}

	$con->exec(
		"CREATE TRIGGER qa_inventory_v31_fallo
		 BEFORE INSERT ON inventario_eventos
		 FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='QA evento fallido'"
	);
	$triggerCreado = true;
	$con->beginTransaction();
	try {
		Inventario::entrada(
			$con,
			$variantId,
			1,
			'entrada_rollback',
			$adminId,
			'Entrada que debe revertirse',
			null,
			null,
			'inventory_v31:rollback:'.$sufijo
		);
		throw new RuntimeException('No falló la inserción del evento');
	} catch (\PDOException $e) {
		$con->rollBack();
	} catch (\Throwable $e) {
		$con->rollBack();
		throw $e;
	}
	$con->exec("DROP TRIGGER qa_inventory_v31_fallo");
	$triggerCreado = false;
	$stock = (int) $con->query("SELECT stock_variante FROM productos_variantes WHERE id_variante=$variantId")->fetchColumn();
	comprobar($stock === 8, 'Un evento fallido dejó alterado el stock');

	if ($soportaTrazabilidad) {
		$event = $con->prepare(
			'SELECT cantidad,stock_anterior,stock_posterior,id_operacion
			 FROM inventario_eventos WHERE id_operacion=?'
		);
		$event->execute(['inventory_v31:salida:'.$sufijo]);
		$eventRow = $event->fetch();
		comprobar((int) ($eventRow['cantidad'] ?? 0) === 3, 'Evento no registró cantidad');
		comprobar((int) ($eventRow['stock_anterior'] ?? -1) === 12, 'Evento no registró stock anterior');
		comprobar((int) ($eventRow['stock_posterior'] ?? -1) === 9, 'Evento no registró stock posterior');
	}

	echo "OK: inventario_v31 movimientos temporales\n";
} finally {
	if ($con->inTransaction()) $con->rollBack();
	$con->exec("DROP TRIGGER IF EXISTS qa_inventory_v31_fallo");
	if ($variantId) $con->prepare('DELETE FROM inventario_eventos WHERE id_variante=?')->execute([$variantId]);
	if ($variantId) $con->prepare('DELETE FROM productos_variantes WHERE id_variante=?')->execute([$variantId]);
	if ($colorId) $con->prepare('DELETE FROM productos_colores WHERE id_color=?')->execute([$colorId]);
	if ($productId) $con->prepare('DELETE FROM productos WHERE id_producto=?')->execute([$productId]);
}
