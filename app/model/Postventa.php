<?php

namespace Develoweb\App\Model;

use Develoweb\App\Utilities\JwtHelper;
use Develoweb\App\Utilities\Correo;

final class Postventa
{
	private const ESTADOS = ['pendiente_revision', 'en_revision', 'aprobada', 'en_proceso', 'completada', 'rechazada', 'reembolso_en_proceso', 'reembolso_realizado', 'cambio_en_preparacion', 'cambio_enviado', 'cambio_en_reparto'];
	private const TIPOS = ['reembolso', 'cambio'];
	private const TRANSICIONES = [
		'cambio' => [
			'pendiente_revision' => ['en_revision', 'aprobada', 'rechazada'],
			'en_revision' => ['aprobada', 'rechazada'],
			'aprobada' => ['cambio_en_preparacion'],
			'cambio_en_preparacion' => ['cambio_enviado'],
			'cambio_enviado' => ['cambio_en_reparto'],
			'cambio_en_reparto' => ['completada'],
		],
		'reembolso' => [
			'pendiente_revision' => ['en_revision', 'aprobada', 'rechazada'],
			'en_revision' => ['aprobada', 'rechazada'],
			'aprobada' => ['reembolso_en_proceso'],
			'reembolso_en_proceso' => ['reembolso_realizado'],
			'reembolso_realizado' => ['completada'],
		],
	];

	public static function entregaCambioConfirmada(\PDO $con, int $idSolicitud): bool
	{
		$sth = $con->prepare(
			' SELECT NOT EXISTS (
				SELECT 1 FROM solicitudes_postventa_items si
				LEFT JOIN cambios_postventa c ON c.id_item_postventa=si.id_item_postventa
				WHERE si.id_solicitud_postventa=?
				  AND (c.id_cambio_postventa IS NULL OR c.estado_cambio<>"completado"
				       OR c.codigo_confirmacion_usado_en IS NULL OR c.fecha_completado IS NULL)
			 ) AND EXISTS (SELECT 1 FROM cambios_postventa c WHERE c.id_solicitud_postventa=? )'
		);
		$sth->execute([$idSolicitud, $idSolicitud]);
		return (bool) $sth->fetchColumn();
	}

	public static function reembolsoConfirmado(\PDO $con, int $idSolicitud): bool
	{
		$sth = $con->prepare("SELECT COUNT(*) FROM reembolsos_postventa WHERE id_solicitud_postventa=? AND estado_reembolso='completado' AND referencia_reembolso IS NOT NULL AND fecha_completado IS NOT NULL");
		$sth->execute([$idSolicitud]);
		return (int) $sth->fetchColumn() === 1;
	}

	public static function reembolsoTipo(\PDO $con, int $idSolicitud): string
	{
		$sth = $con->prepare('SELECT tipo_reembolso FROM reembolsos_postventa WHERE id_solicitud_postventa=?');
		$sth->execute([$idSolicitud]);
		return (string) ($sth->fetchColumn() ?: 'total');
	}

	public static function estadoDescriptivo(\PDO $con, int $idSolicitud, string $tipo, string $estado): string
	{
		if ($estado === 'rechazada') return 'INCIDENCIA RECHAZADA';
		if ($tipo === 'cambio') {
			$mapa = [
				'pendiente_revision' => 'INCIDENCIA REGISTRADA',
				'en_revision' => 'EN REVISIÓN',
				'aprobada' => 'CAMBIO APROBADO',
				'cambio_en_preparacion' => 'CAMBIO EN PREPARACIÓN',
				'cambio_enviado' => 'REEMPLAZO ENVIADO',
				'cambio_en_reparto' => 'REEMPLAZO EN REPARTO',
			];
			if ($estado === 'completada') return self::entregaCambioConfirmada($con, $idSolicitud) ? 'REEMPLAZO ENTREGADO' : 'ENTREGA PENDIENTE DE CONFIRMACIÓN';
			return $mapa[$estado] ?? 'INCIDENCIA EN PROCESO';
		}
		if ($tipo === 'reembolso') {
			$mapa = [
				'pendiente_revision' => 'INCIDENCIA REGISTRADA',
				'en_revision' => 'EN REVISIÓN',
				'aprobada' => 'REEMBOLSO APROBADO',
				'reembolso_en_proceso' => 'REEMBOLSO EN PROCESO',
			];
			if (in_array($estado, ['reembolso_realizado', 'completada'], true)) {
				return self::reembolsoConfirmado($con, $idSolicitud) ? 'REEMBOLSO PROCESADO' : 'REEMBOLSO PENDIENTE DE CONFIRMACIÓN';
			}
			return $mapa[$estado] ?? 'INCIDENCIA EN PROCESO';
		}
		return 'INCIDENCIA EN PROCESO';
	}

	private static function cerrarPedidoPorPostventa(\PDO $con, int $idPedido, int $idSolicitud, int $adminId, string $estadoNuevo, string $comentario): bool
	{
		$pedido = $con->prepare('SELECT estado_pedido FROM pedidos WHERE id_pedido=? FOR UPDATE');
		$pedido->execute([$idPedido]);
		$estadoActual = $pedido->fetchColumn();
		if ($estadoActual === false) throw new \DomainException('Pedido no encontrado');
		$estadoActual = (string) $estadoActual;
		if ($estadoNuevo === 'reembolsado') {
			if (in_array($estadoActual, ['reembolsado', 'cancelado'], true)) {
				throw new \DomainException('El pedido ya tiene un estado terminal incompatible con el cierre de postventa');
			}
			if (!in_array($estadoActual, ['en_reparto', 'entregado'], true)) {
				throw new \DomainException('El reembolso total solo puede cerrar pedidos en reparto o entregados');
			}
		} elseif (in_array($estadoActual, ['reembolsado', 'cancelado'], true)) {
			throw new \DomainException('El pedido ya tiene un estado terminal incompatible con el cierre de postventa');
		} elseif ($estadoActual === 'entregado') {
			if ($estadoNuevo === 'entregado' && str_contains($comentario, 'reembolso parcial')) return false;
			throw new \DomainException('El pedido ya tiene un estado terminal incompatible con el cierre de postventa');
		}

		$historialDuplicado = $con->prepare('SELECT 1 FROM historial_estados_pedidos WHERE id_pedido=? AND comentario_historial_estado_pedido=? LIMIT 1');
		$comentarioUnico = 'Cierre automático por postventa #' . $idSolicitud . ': ' . $comentario;
		$historialDuplicado->execute([$idPedido, $comentarioUnico]);
		if ($historialDuplicado->fetchColumn()) return false;

		$con->prepare('UPDATE pedidos SET estado_pedido=? WHERE id_pedido=? AND estado_pedido<>?')
			->execute([$estadoNuevo, $idPedido, $estadoNuevo]);
		$con->prepare('INSERT INTO historial_estados_pedidos (id_pedido,id_usuario_sistema,estado_anterior_historial,estado_historial_estado_pedido,origen_historial_estado_pedido,id_solicitud_postventa,comentario_historial_estado_pedido) VALUES (?,?,?,?,?,?,?)')
			->execute([$idPedido, $adminId, $estadoActual, $estadoNuevo, 'POSTVENTA', $idSolicitud, $comentarioUnico]);
		return true;
	}

	private static function notificar(\PDO $con, int $usuarioId, int $pedidoId, string $mensaje): void
	{
		$pref = $con->prepare('SELECT avisos_pedidos_usuario FROM sistema_usuarios WHERE id_usuario_sistema=?');
		$pref->execute([$usuarioId]);
		if ($pref->fetchColumn()) {
			$con->prepare('INSERT INTO notificaciones (id_usuario_sistema,id_pedido,mensaje_notificacion) VALUES (?,?,?)')
				->execute([$usuarioId, $pedidoId, $mensaje]);
		}
	}

	private static function cargarDatosCorreo(int $idSolicitud): ?array
	{
		$con = Conexion::getInstance();
		$sth = $con->prepare(
			"SELECT s.id_solicitud_postventa,s.id_pedido,s.tipo_solicitud,s.estado_solicitud,
			        s.motivo_solicitud,s.importe_aprobado,s.motivo_rechazo,s.fecha_resolucion,
			        (SELECT h.fecha_creacion FROM historial_solicitudes_postventa h
			         WHERE h.id_solicitud_postventa=s.id_solicitud_postventa AND h.estado_nuevo='aprobada'
			         ORDER BY h.fecha_creacion DESC,h.id_historial_postventa DESC LIMIT 1) AS fecha_aprobacion,
			        p.codigo_pedido,u.nombre_usuario_sistema,u.correo_usuario_sistema
			 FROM solicitudes_postventa s
			 INNER JOIN pedidos p ON p.id_pedido=s.id_pedido
			 INNER JOIN sistema_usuarios u ON u.id_usuario_sistema=s.id_usuario_sistema
			 WHERE s.id_solicitud_postventa=?"
		);
		$sth->execute([$idSolicitud]);
		$datos = $sth->fetch();
		if (!$datos) return null;

		$items = $con->prepare(
			'SELECT nombre_producto_compra,nombre_color_compra,talla_compra,sku_compra,cantidad
			 FROM solicitudes_postventa_items WHERE id_solicitud_postventa=? ORDER BY id_item_postventa'
		);
		$items->execute([$idSolicitud]);
		$datos['items'] = $items->fetchAll();

		$reemplazos = $con->prepare(
			'SELECT p.nombre_producto,c.nombre_color,v.talla_variante AS talla,v.sku_variante AS sku,cp.cantidad
			 FROM cambios_postventa cp
			 INNER JOIN productos_variantes v ON v.id_variante=cp.id_variante_reemplazo
			 INNER JOIN productos p ON p.id_producto=v.id_producto
			 INNER JOIN productos_colores c ON c.id_color=v.id_color
			 WHERE cp.id_solicitud_postventa=? ORDER BY cp.id_cambio_postventa'
		);
		$reemplazos->execute([$idSolicitud]);
		$datos['reemplazos'] = $reemplazos->fetchAll();
		return $datos;
	}

	private static function enviarCorreoActualizacion(int $idSolicitud, ?float $importeAprobado = null): bool
	{
		try {
			$datos = self::cargarDatosCorreo($idSolicitud);
			if (!$datos) {
				error_log('Kloset · postventa correo: no se encontraron los datos de la solicitud ' . $idSolicitud . '.');
				return false;
			}
			if ($importeAprobado !== null) $datos['importe_aprobado'] = $importeAprobado;
			$enviado = Correo::enviarNotificacionPostventa(
				(string) $datos['correo_usuario_sistema'],
				(string) $datos['nombre_usuario_sistema'],
				$datos
			);
			if (!$enviado) error_log('Kloset · postventa correo: no se pudo enviar la solicitud ' . $idSolicitud . '.');
			return $enviado;
		} catch (\Throwable $e) {
			error_log('Kloset · postventa correo: no se pudo preparar la solicitud ' . $idSolicitud . ': ' . $e->getMessage());
			return false;
		}
	}

	private static function clasificarReembolso(\PDO $con, int $idSolicitud, int $idPedido, float $importeAprobado): string
	{
		$pedidoSth = $con->prepare('SELECT subtotal_pedido,total_pedido FROM pedidos WHERE id_pedido=?');
		$pedidoSth->execute([$idPedido]);
		$totales = $pedidoSth->fetch();
		if (!$totales) throw new \DomainException('Clasificación económica ambigua: no se encontró el pedido');

		$subtotal = (float) $totales['subtotal_pedido'];
		$total = (float) $totales['total_pedido'];
		if ($subtotal <= 0 || $total <= 0) {
			throw new \DomainException('Clasificación económica ambigua: el pedido no tiene importes válidos');
		}
		$lineasSth = $con->prepare(
			'SELECT id_pedido_item,cantidad_pedido_item,precio_unitario_pedido_item
			 FROM pedidos_items WHERE id_pedido=?'
		);
		$lineasSth->execute([$idPedido]);
		$lineas = $lineasSth->fetchAll();
		if (!$lineas) throw new \DomainException('Clasificación económica ambigua: el pedido no tiene líneas');

		$importeLineas = 0.0;
		$cantidadPedido = 0;
		$coberturaPedido = [];
		foreach ($lineas as $linea) {
			$cantidad = (int) $linea['cantidad_pedido_item'];
			$precio = (float) $linea['precio_unitario_pedido_item'];
			if ($cantidad < 1 || $precio < 0) {
				throw new \DomainException('Clasificación económica ambigua: hay una línea de pedido inválida');
			}
			$importeLineas += $cantidad * $precio;
			$cantidadPedido += $cantidad;
			$coberturaPedido[(int) $linea['id_pedido_item']] = $cantidad;
		}
		if (abs($importeLineas - $subtotal) > 0.01) {
			throw new \DomainException('Clasificación económica ambigua: faltan datos para conciliar los importes originales de las líneas');
		}

		$afectadasSth = $con->prepare(
			'SELECT id_pedido_item,cantidad,importe_item
			 FROM solicitudes_postventa_items WHERE id_solicitud_postventa=?'
		);
		$afectadasSth->execute([$idSolicitud]);
		$afectadas = $afectadasSth->fetchAll();
		if (!$afectadas) throw new \DomainException('Clasificación económica ambigua: la solicitud no tiene productos afectados');

		$importeAfectado = 0.0;
		$coberturaAfectada = [];
		foreach ($afectadas as $afectada) {
			$idLinea = (int) $afectada['id_pedido_item'];
			if (!isset($coberturaPedido[$idLinea])) {
				throw new \DomainException('Clasificación económica ambigua: una línea afectada no pertenece al pedido');
			}
			$cantidad = (int) $afectada['cantidad'];
			if ($cantidad < 1 || $cantidad > $coberturaPedido[$idLinea]) {
				throw new \DomainException('Clasificación económica ambigua: cantidades afectadas incompatibles');
			}
			$precioSth = $con->prepare('SELECT precio_unitario_pedido_item FROM pedidos_items WHERE id_pedido_item=? AND id_pedido=?');
			$precioSth->execute([$idLinea, $idPedido]);
			$precio = (float) $precioSth->fetchColumn();
			$importeLinea = (float) $afectada['importe_item'];
			if (abs($importeLinea - ($cantidad * $precio)) > 0.01) {
				throw new \DomainException('Clasificación económica ambigua: el importe afectado no concuerda con la línea original');
			}
			$coberturaAfectada[$idLinea] = ($coberturaAfectada[$idLinea] ?? 0) + $cantidad;
			$importeAfectado += $importeLinea;
		}

		if (abs($importeAprobado - $importeAfectado) > 0.01) {
			throw new \DomainException('Clasificación económica ambigua: el importe aprobado no coincide con los productos afectados');
		}

		$cubreTodo = true;
		foreach ($coberturaPedido as $idLinea => $cantidadOriginal) {
			if (($coberturaAfectada[$idLinea] ?? 0) !== $cantidadOriginal) {
				$cubreTodo = false;
				break;
			}
		}
		if (!$cubreTodo) return 'parcial';

		if (abs($subtotal - $total) > 0.01) {
			throw new \DomainException('Clasificación económica ambigua: faltan datos para separar descuentos o gastos de envío');
		}
		$cantidadAfectada = array_sum($coberturaAfectada);
		if ($cantidadAfectada !== $cantidadPedido
			|| abs($importeAfectado - $subtotal) > 0.01
			|| abs($importeAfectado - $total) > 0.01) {
			throw new \DomainException('Clasificación económica ambigua: no se puede demostrar que el reembolso cubra todo el pedido');
		}
		return 'total';
	}

	private static function importeEnCentavos($importe): int
	{
		if (!is_scalar($importe)) throw new \DomainException('El importe reembolsado no es válido');
		$texto = trim((string) $importe);
		if (!preg_match('/\A(?:0|[1-9]\d{0,7})(?:\.\d{1,2})?\z/', $texto)) {
			throw new \DomainException('El importe reembolsado debe tener hasta dos decimales');
		}
		$partes = explode('.', $texto, 2);
		return ((int) $partes[0] * 100) + (int) str_pad($partes[1] ?? '', 2, '0');
	}

	private static function distribucionSolicitadaReembolso(\PDO $con, array $solicitud, int $idSolicitud, bool $bloquear = false): array
	{
		$sql = 'SELECT si.id_item_postventa,si.id_pedido_item,si.id_variante,si.cantidad,si.importe_item,
				       si.cantidad_reembolsada,si.importe_reembolsado,
				       pi.id_pedido_item AS id_pedido_item_encontrado,pi.id_variante AS id_variante_pedido,
				       pi.cantidad_pedido_item,pi.precio_unitario_pedido_item
				FROM solicitudes_postventa_items si
				LEFT JOIN pedidos_items pi ON pi.id_pedido_item=si.id_pedido_item AND pi.id_pedido=?
				WHERE si.id_solicitud_postventa=? ORDER BY si.id_item_postventa';
		if ($bloquear) $sql .= ' FOR UPDATE';
		$sth = $con->prepare($sql);
		$sth->execute([(int) $solicitud['id_pedido'], $idSolicitud]);
		$items = $sth->fetchAll();
		if (!$items) throw new \DomainException('La solicitud no tiene productos para reembolsar');

		$totalCentavos = 0;
		foreach ($items as &$item) {
			$cantidad = (int) $item['cantidad'];
			if ($item['id_pedido_item_encontrado'] === null
				|| $cantidad < 1
				|| $cantidad > (int) $item['cantidad_pedido_item']
				|| (int) $item['id_variante'] !== (int) $item['id_variante_pedido']) {
				throw new \DomainException('La cantidad o variante solicitada no coincide con el pedido original');
			}
			$precioUnitarioCentavos = self::importeEnCentavos($item['precio_unitario_pedido_item']);
			if ($precioUnitarioCentavos > intdiv(PHP_INT_MAX, $cantidad)) {
				throw new \DomainException('El importe solicitado excede el límite permitido');
			}
			$importeCentavos = $precioUnitarioCentavos * $cantidad;
			if (self::importeEnCentavos($item['importe_item']) !== $importeCentavos) {
				throw new \DomainException('El importe de la solicitud no coincide con el precio registrado en el pedido');
			}
			if ($totalCentavos > PHP_INT_MAX - $importeCentavos) {
				throw new \DomainException('El importe total solicitado excede el límite permitido');
			}
			$totalCentavos += $importeCentavos;
			$item['cantidad_reembolso_calculada'] = $cantidad;
			$item['importe_reembolso_calculado'] = number_format($importeCentavos / 100, 2, '.', '');
			$item['importe_reembolso_calculado_centavos'] = $importeCentavos;
		}
		unset($item);

		return ['items' => $items, 'total_centavos' => $totalCentavos];
	}

	private static function capturarDistribucionReembolso(\PDO $con, array $solicitud, int $idSolicitud, ?array $distribucion = null): float
	{
		$distribucion = $distribucion ?? self::distribucionSolicitadaReembolso($con, $solicitud, $idSolicitud, true);
		$items = $distribucion['items'];
		$totalCentavos = (int) $distribucion['total_centavos'];
		$importeAprobadoCentavos = self::importeEnCentavos($solicitud['importe_aprobado'] ?? null);
		if ($totalCentavos < 1 || $totalCentavos !== $importeAprobadoCentavos) {
			throw new \DomainException('El importe aprobado no coincide con las cantidades solicitadas y el precio del pedido');
		}

		$actualizar = $con->prepare(
			'UPDATE solicitudes_postventa_items
			 SET cantidad_reembolsada=?,importe_reembolsado=?
			 WHERE id_item_postventa=? AND cantidad_reembolsada IS NULL AND importe_reembolsado IS NULL'
		);
		foreach ($items as $item) {
			$cantidad = (int) $item['cantidad_reembolso_calculada'];
			$importeCentavos = (int) $item['importe_reembolso_calculado_centavos'];
			if ($item['cantidad_reembolsada'] !== null || $item['importe_reembolsado'] !== null) {
				if ($item['cantidad_reembolsada'] === null || $item['importe_reembolsado'] === null
					|| (int) $item['cantidad_reembolsada'] !== $cantidad
					|| self::importeEnCentavos($item['importe_reembolsado']) !== $importeCentavos) {
					throw new \DomainException('La distribución registrada difiere de lo solicitado por el cliente');
				}
			} else {
				$actualizar->execute([$cantidad, number_format($importeCentavos / 100, 2, '.', ''), (int) $item['id_item_postventa']]);
				if ($actualizar->rowCount() !== 1) throw new \DomainException('No se pudo guardar la distribución calculada del reembolso');
			}
		}

		$tipo = self::clasificarReembolso($con, $idSolicitud, (int) $solicitud['id_pedido'], $totalCentavos / 100);
		$existente = $con->prepare(
			'SELECT importe_reembolso,tipo_reembolso,estado_reembolso,referencia_reembolso
			 FROM reembolsos_postventa WHERE id_solicitud_postventa=? FOR UPDATE'
		);
		$existente->execute([$idSolicitud]);
		$registroExistente = $existente->fetch();
		if (!$registroExistente || !in_array($registroExistente['estado_reembolso'], ['aprobado', 'en_proceso'], true)) {
			throw new \DomainException('El reembolso no está disponible para iniciar su gestión');
		}
		if ($registroExistente['estado_reembolso'] === 'en_proceso'
			&& $registroExistente['referencia_reembolso']
			&& (self::importeEnCentavos($registroExistente['importe_reembolso']) !== $totalCentavos
				|| (string) $registroExistente['tipo_reembolso'] !== $tipo)) {
			throw new \DomainException('El simulador ya tiene registrado otro importe para este reembolso');
		}
		$reembolso = $con->prepare(
			'UPDATE reembolsos_postventa SET importe_reembolso=?,tipo_reembolso=?
			 WHERE id_solicitud_postventa=? AND estado_reembolso IN ("aprobado","en_proceso")'
		);
		$reembolso->execute([number_format($totalCentavos / 100, 2, '.', ''), $tipo, $idSolicitud]);
		$confirmar = $con->prepare(
			'SELECT importe_reembolso,tipo_reembolso,estado_reembolso
			 FROM reembolsos_postventa WHERE id_solicitud_postventa=?'
		);
		$confirmar->execute([$idSolicitud]);
		$guardado = $confirmar->fetch();
		if (!$guardado || self::importeEnCentavos($guardado['importe_reembolso']) !== $totalCentavos
			|| (string) $guardado['tipo_reembolso'] !== $tipo
			|| !in_array($guardado['estado_reembolso'], ['aprobado', 'en_proceso'], true)) {
			throw new \DomainException('El reembolso no está disponible para iniciar su gestión');
		}
		return $totalCentavos / 100;
	}

	private static function usuarioId(): int
	{
		return (int) (JwtHelper::bearerUserId() ?: 0);
	}

	private static function rutaEvidenciaSegura(array $evidencia): ?string
	{
		$ruta = (string) ($evidencia['ruta_evidencia'] ?? '');
		if (str_starts_with($ruta, 'private/postventa/')) {
			$partes = explode('/', trim($ruta, '/'));
			if (count($partes) !== 4 || $partes[0] !== 'private' || $partes[1] !== 'postventa') return null;
			if (!preg_match('/^\d+$/', $partes[2]) || $partes[2] !== (string) $evidencia['id_solicitud_postventa']) return null;
			if (!preg_match('/^[a-f0-9]{32}\.(jpg|png|webp|pdf)$/', $partes[3])) return null;
			$archivo = HOST . 'app/' . implode('/', $partes);
			return is_file($archivo) ? $archivo : null;
		}
		$archivoLegado = null;
		if ($ruta !== '') {
			$basename = basename(parse_url($ruta, PHP_URL_PATH) ?: $ruta);
			if (preg_match('/^[a-f0-9]{32}\.(jpg|png|webp)$/', $basename)) {
				$candidato = HOST . 'app/public_root/uploads/postventa/' . $basename;
				if (is_file($candidato)) $archivoLegado = $candidato;
			}
		}
		return $archivoLegado;
	}

	private static function servirEvidenciaArchivo(array $evidencia): void
	{
		$archivo = self::rutaEvidenciaSegura($evidencia);
		if (!$archivo) {
			http_response_code(404);
			echo 'Evidencia no encontrada';
			exit;
		}
		$mimePermitidos = ['image/jpeg', 'image/png', 'image/webp', 'application/pdf'];
		$finfo = new \finfo(FILEINFO_MIME_TYPE);
		$mime = (string) $finfo->file($archivo);
		if (!in_array($mime, $mimePermitidos, true) || filesize($archivo) > 5 * 1024 * 1024) {
			http_response_code(404);
			echo 'Evidencia no disponible';
			exit;
		}
		header('Content-Type: ' . $mime);
		header('Content-Length: ' . (string) filesize($archivo));
		header('X-Content-Type-Options: nosniff');
		$extension = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp', 'application/pdf' => 'pdf'][$mime] ?? 'bin';
		$disposition = $mime === 'application/pdf' ? 'attachment' : 'inline';
		header('Content-Disposition: ' . $disposition . '; filename="evidencia-' . (int) $evidencia['id_evidencia_postventa'] . '.' . $extension . '"');
		header('Cache-Control: private, no-store');
		readfile($archivo);
		exit;
	}

	public static function evidencia(): array
	{
		$usuarioId = self::usuarioId();
		if ($usuarioId <= 0) {
			http_response_code(401);
			echo 'No autorizado';
			exit;
		}
		$id = (int) ($_GET['id'] ?? 0);
		if ($id <= 0) {
			http_response_code(404);
			echo 'Evidencia no encontrada';
			exit;
		}
		$con = Conexion::getInstance();
		$sth = $con->prepare('SELECT e.*,s.id_usuario_sistema,s.id_pedido FROM solicitudes_postventa_evidencias e INNER JOIN solicitudes_postventa s ON s.id_solicitud_postventa=e.id_solicitud_postventa WHERE e.id_evidencia_postventa=?');
		$sth->execute([$id]);
		$evidencia = $sth->fetch();
		if (!$evidencia || (int) $evidencia['id_usuario_sistema'] !== $usuarioId) {
			http_response_code(404);
			echo 'Evidencia no encontrada';
			exit;
		}
		self::servirEvidenciaArchivo($evidencia);
		return ['status' => 'error', 'message' => 'Evidencia no disponible'];
	}

	public static function evidenciaPanel(): array
	{
		if ($error = Acl::guard('postventa')) return $error;
		if ((string) Acl::usuario()->getRol() !== 'Administrador') return ['status' => 'error', 'message' => 'Solo el administrador puede consultar evidencias'];
		$id = (int) ($_GET['id'] ?? 0);
		if ($id <= 0) {
			http_response_code(404);
			echo 'Evidencia no encontrada';
			exit;
		}
		$con = Conexion::getInstance();
		$sth = $con->prepare('SELECT e.*,s.id_usuario_sistema,s.id_pedido FROM solicitudes_postventa_evidencias e INNER JOIN solicitudes_postventa s ON s.id_solicitud_postventa=e.id_solicitud_postventa WHERE e.id_evidencia_postventa=?');
		$sth->execute([$id]);
		$evidencia = $sth->fetch();
		if (!$evidencia) {
			http_response_code(404);
			echo 'Evidencia no encontrada';
			exit;
		}
		self::servirEvidenciaArchivo($evidencia);
		return ['status' => 'error', 'message' => 'Evidencia no disponible'];
	}

	private static function guardarSoloAdministrador(): ?array
	{
		return (string) Acl::usuario()->getRol() === 'Administrador'
			? null
			: ['status' => 'error', 'message' => 'Solo el administrador puede gestionar incidencias'];
	}

	private static function validarItems(\PDO $con, int $usuarioId, int $pedidoId, array $cantidades): array
	{
		if ($pedidoId <= 0 || count($cantidades) < 1 || count($cantidades) > 20) {
			throw new \DomainException('Selecciona un pedido y al menos una prenda');
		}
		$ids = array_map('intval', array_keys($cantidades));
		$placeholders = implode(',', array_fill(0, count($ids), '?'));
		$params = array_merge([$pedidoId, $usuarioId], $ids);
		$sth = $con->prepare(
			"SELECT pi.id_pedido_item, pi.id_variante, pi.cantidad_pedido_item,
			        pi.precio_unitario_pedido_item, pi.nombre_producto_compra, pi.nombre_color_compra,
			        pi.talla_compra, pi.corte_compra, pi.sku_compra, p.estado_pedido
			 FROM pedidos_items pi
			 INNER JOIN pedidos p ON p.id_pedido = pi.id_pedido
			 WHERE pi.id_pedido = ? AND p.id_usuario_sistema = ? AND pi.id_pedido_item IN ($placeholders)"
		);
		$sth->execute($params);
		$items = $sth->fetchAll();
		if (count($items) !== count($ids) || count(array_unique($ids)) !== count($ids)) {
			throw new \DomainException('Una prenda no pertenece a ese pedido');
		}
		foreach ($items as &$item) {
			if ($item['estado_pedido'] === 'cancelado') throw new \DomainException('No se puede solicitar sobre un pedido cancelado');
			$idItem = (int) $item['id_pedido_item'];
			$cantidad = $cantidades[$idItem] ?? null;
			if (!is_int($cantidad) || $cantidad < 1 || $cantidad > (int) $item['cantidad_pedido_item']) {
				throw new \DomainException('La cantidad debe estar entre una unidad y lo comprado');
			}
			$item['cantidad_solicitada'] = $cantidad;
		}
		unset($item);
		return $items;
	}

	private static function guardarEvidencias(\PDO $con, int $idSolicitud): array
	{
		$files = $_FILES['evidencias'] ?? null;
		if (!$files || !isset($files['name'])) throw new \DomainException('Adjunta al menos una fotografía o documento de prueba');
		$names = is_array($files['name']) ? $files['name'] : [$files['name']];
		$tmpNames = is_array($files['tmp_name']) ? $files['tmp_name'] : [$files['tmp_name']];
		$errors = is_array($files['error']) ? $files['error'] : [$files['error']];
		$sizes = is_array($files['size']) ? $files['size'] : [$files['size']];
		if (!$names || count(array_filter($errors, static fn ($error) => $error !== UPLOAD_ERR_NO_FILE)) === 0) {
			throw new \DomainException('Adjunta al menos una fotografía o documento de prueba');
		}
		if (count($names) > 5) throw new \DomainException('Puedes adjuntar hasta 5 archivos de evidencia');
		if (count($names) !== count($tmpNames) || count($names) !== count($errors) || count($names) !== count($sizes)) {
			throw new \DomainException('Los archivos adjuntos no son válidos');
		}
		$dir = HOST . 'app/private/postventa/' . $idSolicitud . '/';
		if (!is_dir($dir) && !mkdir($dir, 0750, true) && !is_dir($dir)) throw new \RuntimeException('No se pudo preparar el almacenamiento privado de evidencias');
		$insert = $con->prepare('INSERT INTO solicitudes_postventa_evidencias (id_solicitud_postventa,ruta_evidencia,tipo_mime_evidencia) VALUES (?,?,?)');
		$rutas = [];
		try {
			foreach ($names as $i => $name) {
				if (($errors[$i] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK || ($sizes[$i] ?? 0) < 1 || ($sizes[$i] ?? 0) > 5 * 1024 * 1024 || !is_uploaded_file($tmpNames[$i] ?? '')) {
					throw new \DomainException('Cada archivo de evidencia debe pesar menos de 5 MB');
				}
				$finfo = new \finfo(FILEINFO_MIME_TYPE);
				$mime = (string) $finfo->file($tmpNames[$i]);
				$extension = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp', 'application/pdf' => 'pdf'][$mime] ?? null;
				if (!$extension) throw new \DomainException('Solo se aceptan fotografías JPG, PNG, WEBP o documentos PDF');
				$filename = bin2hex(random_bytes(16)) . '.' . $extension;
				if (!move_uploaded_file($tmpNames[$i], $dir . $filename)) throw new \RuntimeException('No se pudo guardar un archivo de evidencia');
				$ruta = 'private/postventa/' . $idSolicitud . '/' . $filename;
				$rutas[] = $dir . $filename;
				$insert->execute([$idSolicitud, $ruta, $mime]);
			}
		} catch (\Throwable $e) {
			foreach ($rutas as $ruta) if (is_file($ruta)) @unlink($ruta);
			throw $e;
		}
		return $rutas;
	}

	public static function crear(): array
	{
		$usuarioId = self::usuarioId();
		if (!$usuarioId) {
			http_response_code(401);
			return ['status' => 'error', 'message' => 'Inicia sesión para registrar una incidencia'];
		}
		$tipoRaw = $_POST['tipo'] ?? null;
		$pedidoIdRaw = $_POST['id_pedido'] ?? null;
		$motivoRaw = $_POST['motivo'] ?? null;
		$descripcionRaw = $_POST['descripcion'] ?? null;
		$lineasRaw = $_POST['items'] ?? null;
		if (!is_scalar($tipoRaw) || !is_scalar($motivoRaw) || !is_scalar($descripcionRaw)
			|| !is_scalar($pedidoIdRaw) || !is_scalar($lineasRaw) || !in_array(trim((string) $tipoRaw), self::TIPOS, true)
			|| !preg_match('/\A[1-9]\d{0,9}\z/', (string) $pedidoIdRaw)) {
			return ['status' => 'error', 'message' => 'Revisa el tipo de solicitud y los productos seleccionados'];
		}
		$lineas = json_decode((string) $lineasRaw, true);
		if (!is_array($lineas)) return ['status' => 'error', 'message' => 'Revisa el tipo de solicitud y los productos seleccionados'];
		$tipo = trim((string) $tipoRaw);
		$motivo = trim((string) $motivoRaw);
		$descripcion = trim((string) $descripcionRaw);
		$pedidoId = (int) $pedidoIdRaw;
		if ($motivo === '' || mb_strlen($motivo) > 120 || mb_strlen($descripcion) < 10 || mb_strlen($descripcion) > 5000) {
			return ['status' => 'error', 'message' => 'Revisa el motivo y la descripción'];
		}
		if (count($lineas) < 1 || count($lineas) > 20) {
			return ['status' => 'error', 'message' => 'Selecciona entre uno y veinte productos afectados'];
		}
		$cantidades = [];
		foreach ($lineas as $linea) {
			if (!is_array($linea) || !isset($linea['id_pedido_item'], $linea['cantidad'])
				|| !is_scalar($linea['id_pedido_item']) || !is_scalar($linea['cantidad'])
				|| !preg_match('/\A[1-9]\d{0,9}\z/', (string) $linea['id_pedido_item'])
				|| !preg_match('/\A[1-9]\d{0,8}\z/', (string) $linea['cantidad'])) {
				return ['status' => 'error', 'message' => 'Indica un producto y una cantidad válida'];
			}
			$idItem = (int) $linea['id_pedido_item'];
			if (array_key_exists($idItem, $cantidades)) {
				return ['status' => 'error', 'message' => 'No repitas un producto en la solicitud'];
			}
			$cantidades[$idItem] = (int) $linea['cantidad'];
		}

		$con = Conexion::getInstance();
		$archivosGuardados = [];
		try {
			$con->beginTransaction();
			$rol = $con->prepare(
				"SELECT 1 FROM sistema_usuarios u
				 INNER JOIN sistema_roles r ON r.id_rol=u.id_rol
				 WHERE u.id_usuario_sistema=? AND u.estado_usuario_sistema='activo' AND r.nombre_rol='Cliente'"
			);
			$rol->execute([$usuarioId]);
			if (!$rol->fetchColumn()) throw new \DomainException('Solo un cliente puede registrar una incidencia');

			$pedidoSth = $con->prepare('SELECT estado_pedido FROM pedidos WHERE id_pedido=? AND id_usuario_sistema=? FOR UPDATE');
			$pedidoSth->execute([$pedidoId, $usuarioId]);
			$pedido = $pedidoSth->fetch();
			if (!$pedido) throw new \DomainException('No se encontró el pedido');
			if ((string) $pedido['estado_pedido'] !== 'en_reparto') {
				throw new \DomainException('Solo puedes registrar una incidencia cuando el pedido está en reparto');
			}
			$dup = $con->prepare('SELECT 1 FROM solicitudes_postventa WHERE id_pedido=? LIMIT 1');
			$dup->execute([$pedidoId]);
			if ($dup->fetchColumn()) throw new \DomainException('Este pedido ya tiene una incidencia registrada');
			$items = self::validarItems($con, $usuarioId, $pedidoId, $cantidades);

			$con->prepare(
				"INSERT INTO solicitudes_postventa
				 (id_usuario_sistema,id_pedido,tipo_solicitud,estado_solicitud,motivo_solicitud,descripcion_solicitud)
				 VALUES (?,?,?,'pendiente_revision',?,?)"
			)->execute([$usuarioId, $pedidoId, $tipo, $motivo, $descripcion]);
			$idSolicitud = (int) $con->lastInsertId();
			$insert = $con->prepare(
				'INSERT INTO solicitudes_postventa_items (id_solicitud_postventa,id_pedido_item,id_variante,cantidad,importe_item,nombre_producto_compra,nombre_color_compra,talla_compra,corte_compra,sku_compra) VALUES (?,?,?,?,?,?,?,?,?,?)'
			);
			foreach ($items as $item) {
				$cantidad = (int) $item['cantidad_solicitada'];
				$importe = (float) $item['precio_unitario_pedido_item'] * $cantidad;
				$insert->execute([$idSolicitud, $item['id_pedido_item'], $item['id_variante'], $cantidad, $importe, $item['nombre_producto_compra'], $item['nombre_color_compra'], $item['talla_compra'], $item['corte_compra'], $item['sku_compra']]);
			}
			$archivosGuardados = self::guardarEvidencias($con, $idSolicitud);
			$con->prepare('INSERT INTO historial_solicitudes_postventa (id_solicitud_postventa,id_usuario_sistema,estado_nuevo,comentario) VALUES (?,?,?,?)')
				->execute([$idSolicitud, $usuarioId, 'pendiente_revision', 'Incidencia registrada por el cliente']);
			self::notificar($con, $usuarioId, $pedidoId, 'Registramos tu solicitud de ' . ($tipo === 'reembolso' ? 'reembolso' : 'cambio de prenda') . '. Está pendiente de revisión.');
			$con->commit();
			self::enviarCorreoActualizacion($idSolicitud);
			return ['status' => 'success', 'id_solicitud_postventa' => $idSolicitud, 'message' => 'Tu incidencia quedó pendiente de revisión'];
		} catch (\PDOException $e) {
			if ($con->inTransaction()) $con->rollBack();
			foreach ($archivosGuardados as $archivo) if (is_file($archivo)) @unlink($archivo);
			if ($e->getCode() === '23000') {
				return ['status' => 'error', 'message' => 'Este pedido ya tiene una incidencia registrada'];
			}
			error_log('Kloset · postventa crear: ' . $e->getMessage());
			return ['status' => 'error', 'message' => 'No se pudo registrar la solicitud'];
		} catch (\DomainException $e) {
			if ($con->inTransaction()) $con->rollBack();
			foreach ($archivosGuardados as $archivo) if (is_file($archivo)) @unlink($archivo);
			return ['status' => 'error', 'message' => $e->getMessage()];
		} catch (\Throwable $e) {
			if ($con->inTransaction()) $con->rollBack();
			foreach ($archivosGuardados as $archivo) if (is_file($archivo)) @unlink($archivo);
			error_log('Kloset · postventa crear: ' . $e->getMessage());
			return ['status' => 'error', 'message' => 'No se pudo registrar la solicitud'];
		}
	}

	public static function mias(): array
	{
		$usuarioId = self::usuarioId();
		if (!$usuarioId) return ['status' => 'error', 'message' => 'No autorizado'];
		$sth = Conexion::getInstance()->prepare(
			'SELECT s.id_solicitud_postventa,s.id_pedido,p.codigo_pedido,s.tipo_solicitud,
			        COALESCE(NULLIF(s.estado_solicitud,\'\'),(SELECT h.estado_nuevo FROM historial_solicitudes_postventa h WHERE h.id_solicitud_postventa=s.id_solicitud_postventa ORDER BY h.fecha_creacion DESC,h.id_historial_postventa DESC LIMIT 1)) AS estado_solicitud,
			        s.motivo_solicitud,s.importe_aprobado,s.fecha_creacion,s.fecha_actualizacion,pg.metodo_pago,pg.marca_pago
			 FROM solicitudes_postventa s INNER JOIN pedidos p ON p.id_pedido=s.id_pedido LEFT JOIN pagos pg ON pg.id_pedido=s.id_pedido
			 WHERE s.id_usuario_sistema=? ORDER BY s.fecha_creacion DESC'
		);
		$sth->execute([$usuarioId]);
		$solicitudes = $sth->fetchAll();
		$con = Conexion::getInstance();
		foreach ($solicitudes as &$solicitud) {
			$solicitud['estado_descriptivo'] = self::estadoDescriptivo($con, (int) $solicitud['id_solicitud_postventa'], (string) $solicitud['tipo_solicitud'], (string) $solicitud['estado_solicitud']);
		}
		unset($solicitud);
		return ['status' => 'success', 'solicitudes' => $solicitudes];
	}

	public static function detalleMio(): array
	{
		$usuarioId = self::usuarioId();
		$id = (int) ($_GET['id'] ?? 0);
		if (!$usuarioId || $id <= 0) return ['status' => 'error', 'message' => 'Solicitud no válida'];
		$con = Conexion::getInstance();
		$sth = $con->prepare(
			'SELECT s.*,p.codigo_pedido,pg.metodo_pago,pg.marca_pago FROM solicitudes_postventa s INNER JOIN pedidos p ON p.id_pedido=s.id_pedido LEFT JOIN pagos pg ON pg.id_pedido=s.id_pedido WHERE s.id_solicitud_postventa=? AND s.id_usuario_sistema=?'
		);
		$sth->execute([$id, $usuarioId]);
		$solicitud = $sth->fetch();
		if (!$solicitud) return ['status' => 'error', 'message' => 'Solicitud no encontrada'];
		if ($solicitud['estado_solicitud'] === '') {
			$ultimoEstado = $con->prepare('SELECT estado_nuevo FROM historial_solicitudes_postventa WHERE id_solicitud_postventa=? ORDER BY fecha_creacion DESC,id_historial_postventa DESC LIMIT 1');
			$ultimoEstado->execute([$id]);
			$estadoHistorico = $ultimoEstado->fetchColumn();
			if (in_array($estadoHistorico, self::ESTADOS, true)) $solicitud['estado_solicitud'] = $estadoHistorico;
		}
		$items = $con->prepare('SELECT * FROM solicitudes_postventa_items WHERE id_solicitud_postventa=? ORDER BY id_item_postventa');
		$items->execute([$id]);
		$itemsData = $items->fetchAll();
		$cambios = $con->prepare(
			' SELECT c.*,p.nombre_producto AS producto_reemplazo,col.nombre_color AS color_reemplazo,
			        v.talla_variante AS talla_reemplazo,v.corte_variante AS corte_reemplazo,v.sku_variante AS sku_reemplazo
			 FROM cambios_postventa c
			 INNER JOIN productos_variantes v ON v.id_variante=c.id_variante_reemplazo
			 INNER JOIN productos p ON p.id_producto=v.id_producto
			 INNER JOIN productos_colores col ON col.id_color=v.id_color
			 WHERE c.id_solicitud_postventa=? ORDER BY c.id_cambio_postventa'
		);
		$cambios->execute([$id]);
		$cambiosData = $cambios->fetchAll();
		foreach ($cambiosData as &$cambio) {
			$cambio['codigo_confirmacion'] = $solicitud['estado_solicitud'] === 'cambio_en_reparto'
				? CodigoEntrega::abrir($cambio['codigo_confirmacion_cifrado'] ?? null)
				: null;
			unset($cambio['codigo_confirmacion_hash'], $cambio['codigo_confirmacion_cifrado'], $cambio['codigo_confirmacion_intentos'], $cambio['codigo_confirmacion_usado_en']);
		}
		$historial = $con->prepare('SELECT estado_anterior,estado_nuevo,comentario,fecha_creacion FROM historial_solicitudes_postventa WHERE id_solicitud_postventa=? ORDER BY fecha_creacion');
		$historial->execute([$id]);
		$evidencias = $con->prepare('SELECT id_evidencia_postventa,tipo_mime_evidencia,fecha_creacion FROM solicitudes_postventa_evidencias WHERE id_solicitud_postventa=? ORDER BY fecha_creacion');
		$evidencias->execute([$id]);
		$reembolso = null;
		if ($solicitud['tipo_solicitud'] === 'reembolso') {
			$reembolsoSth = $con->prepare(
				'SELECT importe_reembolso,tipo_reembolso,estado_reembolso,fecha_completado
				 FROM reembolsos_postventa WHERE id_solicitud_postventa=?'
			);
			$reembolsoSth->execute([$id]);
			$reembolso = $reembolsoSth->fetch() ?: null;
		}
		$solicitud['estado_descriptivo'] = self::estadoDescriptivo($con, $id, (string) $solicitud['tipo_solicitud'], (string) $solicitud['estado_solicitud']);
		return ['status' => 'success', 'solicitud' => $solicitud, 'reembolso' => $reembolso, 'items' => $itemsData, 'cambios' => $cambiosData, 'historial' => $historial->fetchAll(), 'evidencias' => $evidencias->fetchAll()];
	}

	public static function detalle(): array
	{
		if ($error = Acl::guard('postventa')) return $error;
		$id = (int) ($_POST['id'] ?? 0);
		if ($id <= 0) return ['status' => 'error', 'message' => 'Solicitud no válida'];
		$con = Conexion::getInstance();
		$sth = $con->prepare(
			'SELECT s.*,p.codigo_pedido,u.nombre_usuario_sistema AS cliente,u.correo_usuario_sistema AS correo FROM solicitudes_postventa s INNER JOIN pedidos p ON p.id_pedido=s.id_pedido INNER JOIN sistema_usuarios u ON u.id_usuario_sistema=s.id_usuario_sistema WHERE s.id_solicitud_postventa=?'
		);
		$sth->execute([$id]);
		$solicitud = $sth->fetch();
		if (!$solicitud) return ['status' => 'error', 'message' => 'Solicitud no encontrada'];
		if ($solicitud['estado_solicitud'] === '') {
			$ultimoEstado = $con->prepare('SELECT estado_nuevo FROM historial_solicitudes_postventa WHERE id_solicitud_postventa=? ORDER BY fecha_creacion DESC,id_historial_postventa DESC LIMIT 1');
			$ultimoEstado->execute([$id]);
			$estadoHistorico = $ultimoEstado->fetchColumn();
			if (in_array($estadoHistorico, self::ESTADOS, true)) $solicitud['estado_solicitud'] = $estadoHistorico;
		}
		$items = $con->prepare(
			'SELECT si.*,v.id_producto AS producto_original,
			        p.nombre_producto AS producto_reemplazo,
			        c.nombre_color AS color_reemplazo,
			        v.talla_variante AS talla_reemplazo,v.corte_variante AS corte_reemplazo
			 FROM solicitudes_postventa_items si
			 INNER JOIN productos_variantes v ON v.id_variante=si.id_variante
			 INNER JOIN productos p ON p.id_producto=v.id_producto
			 INNER JOIN productos_colores c ON c.id_color=v.id_color
			 WHERE si.id_solicitud_postventa=? ORDER BY si.id_item_postventa'
		);
		$items->execute([$id]);
		$itemsData = $items->fetchAll();
		if ($solicitud['tipo_solicitud'] === 'reembolso'
			&& in_array($solicitud['estado_solicitud'], ['pendiente_revision', 'en_revision', 'aprobada'], true)) {
			$distribucion = self::distribucionSolicitadaReembolso($con, $solicitud, $id);
			$calculados = [];
			foreach ($distribucion['items'] as $itemCalculado) {
				$calculados[(int) $itemCalculado['id_item_postventa']] = $itemCalculado;
			}
			foreach ($itemsData as &$itemData) {
				$itemCalculado = $calculados[(int) $itemData['id_item_postventa']] ?? null;
				if ($itemCalculado) {
					$itemData['cantidad_reembolso_calculada'] = $itemCalculado['cantidad_reembolso_calculada'];
					$itemData['importe_reembolso_calculado'] = $itemCalculado['importe_reembolso_calculado'];
				}
			}
			unset($itemData);
		}
		$opciones = [];
		$variantes = $con->prepare(
			'SELECT v.id_variante,v.id_producto,v.id_color,v.talla_variante,v.corte_variante,v.sku_variante,
			        v.stock_variante,c.nombre_color,p.nombre_producto
			 FROM productos_variantes v
			 INNER JOIN productos_colores c ON c.id_color=v.id_color
			 INNER JOIN productos p ON p.id_producto=v.id_producto
			 WHERE v.id_producto=? ORDER BY c.nombre_color,v.talla_variante,v.corte_variante'
		);
		foreach ($itemsData as $item) {
			$variantes->execute([(int) $item['producto_original']]);
			$opciones[$item['id_item_postventa']] = $variantes->fetchAll();
		}
		$cambios = $con->prepare(
			' SELECT c.*,p.nombre_producto AS producto_reemplazo,col.nombre_color AS color_reemplazo,
			        v.talla_variante AS talla_reemplazo,v.corte_variante AS corte_reemplazo,v.sku_variante AS sku_reemplazo
			 FROM cambios_postventa c
			 INNER JOIN productos_variantes v ON v.id_variante=c.id_variante_reemplazo
			 INNER JOIN productos p ON p.id_producto=v.id_producto
			 INNER JOIN productos_colores col ON col.id_color=v.id_color
			 WHERE c.id_solicitud_postventa=? ORDER BY c.id_cambio_postventa'
		);
		$cambios->execute([$id]);
		$cambiosData = $cambios->fetchAll();
		foreach ($cambiosData as &$cambio) {
			$cambio['codigo_confirmacion'] = null;
			unset($cambio['codigo_confirmacion_hash'], $cambio['codigo_confirmacion_cifrado'], $cambio['codigo_confirmacion_intentos'], $cambio['codigo_confirmacion_usado_en']);
		}
		$historial = $con->prepare('SELECT h.*,u.nombre_usuario_sistema AS autor FROM historial_solicitudes_postventa h LEFT JOIN sistema_usuarios u ON u.id_usuario_sistema=h.id_usuario_sistema WHERE h.id_solicitud_postventa=? ORDER BY h.fecha_creacion');
		$historial->execute([$id]);
		$evidencias = $con->prepare('SELECT id_evidencia_postventa,tipo_mime_evidencia,fecha_creacion FROM solicitudes_postventa_evidencias WHERE id_solicitud_postventa=? ORDER BY fecha_creacion');
		$evidencias->execute([$id]);
		$accionesPermitidas = self::TRANSICIONES[$solicitud['tipo_solicitud']][$solicitud['estado_solicitud']] ?? [];
		$solicitud['estado_descriptivo'] = self::estadoDescriptivo($con, $id, (string) $solicitud['tipo_solicitud'], (string) $solicitud['estado_solicitud']);
		$reembolso = null;
		if ($solicitud['tipo_solicitud'] === 'reembolso') {
			$reembolsoSth = $con->prepare(
				'SELECT importe_reembolso,tipo_reembolso,estado_reembolso,referencia_reembolso,fecha_completado
				 FROM reembolsos_postventa WHERE id_solicitud_postventa=?'
			);
			$reembolsoSth->execute([$id]);
			$reembolso = $reembolsoSth->fetch() ?: null;
		}
		return ['status' => 'success', 'solicitud' => $solicitud, 'reembolso' => $reembolso, 'acciones_permitidas' => $accionesPermitidas, 'items' => $itemsData, 'opciones_reemplazo' => $opciones, 'cambios' => $cambiosData, 'historial' => $historial->fetchAll(), 'evidencias' => $evidencias->fetchAll()];
	}

	public static function get(): array
	{
		if ($error = Acl::guard('postventa')) return $error;
		$con = Conexion::getInstance();
		$sth = $con->query(
			'SELECT s.id_solicitud_postventa,s.id_pedido,p.codigo_pedido,s.tipo_solicitud,
			        COALESCE(NULLIF(s.estado_solicitud,\'\'),(SELECT h.estado_nuevo FROM historial_solicitudes_postventa h WHERE h.id_solicitud_postventa=s.id_solicitud_postventa ORDER BY h.fecha_creacion DESC,h.id_historial_postventa DESC LIMIT 1)) AS estado_solicitud,
			        s.motivo_solicitud,s.descripcion_solicitud,s.importe_aprobado,s.motivo_rechazo,s.fecha_creacion,s.fecha_actualizacion,u.nombre_usuario_sistema AS cliente,u.correo_usuario_sistema AS correo
			 FROM solicitudes_postventa s INNER JOIN pedidos p ON p.id_pedido=s.id_pedido INNER JOIN sistema_usuarios u ON u.id_usuario_sistema=s.id_usuario_sistema
			 ORDER BY s.fecha_creacion DESC'
		);
		$solicitudes = $sth->fetchAll();
		$con = Conexion::getInstance();
		foreach ($solicitudes as &$solicitud) {
			$solicitud['estado_descriptivo'] = self::estadoDescriptivo($con, (int) $solicitud['id_solicitud_postventa'], (string) $solicitud['tipo_solicitud'], (string) $solicitud['estado_solicitud']);
		}
		unset($solicitud);
		return ['status' => 'success', 'solicitudes' => $solicitudes];
	}

	private static function completarReembolso(\PDO $con, array $solicitud, int $id, int $adminId): array
	{
		$reembolso = $con->prepare(
			'SELECT importe_reembolso,referencia_reembolso,tipo_reembolso
			 FROM reembolsos_postventa
			 WHERE id_solicitud_postventa=? AND estado_reembolso="en_proceso" FOR UPDATE'
		);
		$reembolso->execute([$id]);
		$datosReembolso = $reembolso->fetch();
		if (!$datosReembolso || !$datosReembolso['referencia_reembolso']) {
			throw new \DomainException('El reembolso aún no está registrado en el simulador');
		}

		$itemsReembolso = $con->prepare(
			'SELECT id_item_postventa,id_variante,cantidad,importe_item,cantidad_reembolsada,importe_reembolsado
			 FROM solicitudes_postventa_items
			 WHERE id_solicitud_postventa=? ORDER BY id_item_postventa FOR UPDATE'
		);
		$itemsReembolso->execute([$id]);
		$items = $itemsReembolso->fetchAll();
		if (!$items) throw new \DomainException('El reembolso no tiene productos asociados');

		$importeRealCentavos = 0;
		$distribucionCompleta = true;
		foreach ($items as $item) {
			if ($item['cantidad_reembolsada'] === null || $item['importe_reembolsado'] === null) {
				throw new \DomainException('El reembolso no tiene cantidades e importes registrados por producto');
			}
			$cantidad = (int) $item['cantidad_reembolsada'];
			$importe = self::importeEnCentavos($item['importe_reembolsado']);
			$importeMaximo = self::importeEnCentavos($item['importe_item']);
			if ($cantidad < 0 || $cantidad > (int) $item['cantidad'] || $importe > $importeMaximo
				|| (($cantidad === 0) !== ($importe === 0))) {
				throw new \DomainException('La distribución del reembolso contiene datos incompatibles');
			}
			$importeRealCentavos += $importe;
			if ($cantidad !== (int) $item['cantidad'] || $importe !== $importeMaximo) {
				$distribucionCompleta = false;
			}
		}
		if ($importeRealCentavos < 1
			|| $importeRealCentavos > self::importeEnCentavos($solicitud['importe_aprobado'])
			|| self::importeEnCentavos($datosReembolso['importe_reembolso']) !== $importeRealCentavos) {
			throw new \DomainException('El importe registrado no coincide con las líneas del reembolso');
		}
		$tipo = $distribucionCompleta
			? self::clasificarReembolso($con, $id, (int) $solicitud['id_pedido'], $importeRealCentavos / 100)
			: 'parcial';
		if ($tipo !== (string) $datosReembolso['tipo_reembolso']) {
			throw new \DomainException('La clasificación del reembolso no coincide con sus productos');
		}

		$actualizar = $con->prepare(
			"UPDATE reembolsos_postventa SET estado_reembolso='completado',fecha_completado=NOW()
			 WHERE id_solicitud_postventa=? AND estado_reembolso='en_proceso'"
		);
		$actualizar->execute([$id]);
		if ($actualizar->rowCount() !== 1) throw new \DomainException('No se pudo completar el registro del reembolso');

		foreach ($items as $item) {
			$cantidad = (int) $item['cantidad_reembolsada'];
			if ($cantidad === 0) continue;
			$movimiento = Inventario::entrada(
				$con,
				(int) $item['id_variante'],
				$cantidad,
				'entrada_reembolso_postventa',
				$adminId,
				'Reincorporación por reembolso confirmado',
				(int) $solicitud['id_pedido'],
				$id,
				'reembolso_postventa:' . $id . ':' . $item['id_item_postventa'],
				(int) $item['id_item_postventa']
			);
			if ($movimiento !== Inventario::APLICADO) {
				throw new \DomainException('La reincorporación del stock ya fue registrada; no se avanzó el reembolso nuevamente');
			}
		}
		if ($tipo === 'total') {
			Pagos::reembolsarPedido($con, (int) $solicitud['id_pedido']);
			self::cerrarPedidoPorPostventa($con, (int) $solicitud['id_pedido'], $id, $adminId, 'reembolsado', 'pedido cerrado por reembolso total confirmado por el administrador');
		}
		return ['importe' => $importeRealCentavos / 100, 'tipo' => $tipo];
	}

	public static function cambiarEstado(): array
	{
		if ($error = Acl::guard('postventa')) return $error;
		if ($error = self::guardarSoloAdministrador()) return $error;
		$id = (int) ($_POST['id'] ?? 0);
		$estado = trim((string) ($_POST['estado'] ?? ''));
		$comentario = trim((string) ($_POST['comentario'] ?? ''));
		$rechazo = trim((string) ($_POST['motivo_rechazo'] ?? ''));
		$reemplazos = json_decode((string) ($_POST['reemplazos'] ?? '{}'), true);
		$reemplazos = is_array($reemplazos) ? array_map('intval', $reemplazos) : [];
		if ($id <= 0 || !in_array($estado, self::ESTADOS, true)) return ['status' => 'error', 'message' => 'Estado no válido'];
		if ($estado === 'rechazada' && mb_strlen($rechazo) < 10) return ['status' => 'error', 'message' => 'Indica el motivo del rechazo'];
		$con = Conexion::getInstance();
		$reembolsoProcesado = false;
		$importeReembolsoProcesado = null;
		$datosCorreoReembolso = null;
		try {
			$con->beginTransaction();
			$sth = $con->prepare('SELECT * FROM solicitudes_postventa WHERE id_solicitud_postventa=? FOR UPDATE');
			$sth->execute([$id]);
			$solicitud = $sth->fetch();
			if (!$solicitud) throw new \DomainException('Solicitud no encontrada');
			$estadoActual = $solicitud['estado_solicitud'];
			$estadoPersistido = $estado;
			if ($estadoActual === '') {
				$ultimoEstado = $con->prepare('SELECT estado_nuevo FROM historial_solicitudes_postventa WHERE id_solicitud_postventa=? ORDER BY fecha_creacion DESC,id_historial_postventa DESC LIMIT 1');
				$ultimoEstado->execute([$id]);
				$estadoHistorico = $ultimoEstado->fetchColumn();
				if (in_array($estadoHistorico, self::ESTADOS, true)) $estadoActual = $estadoHistorico;
			}
			if (in_array($estadoActual, ['completada', 'rechazada'], true)) {
				throw new \DomainException('La solicitud ya fue resuelta');
			}
			if ($estado === 'rechazada' && !in_array($estadoActual, ['pendiente_revision', 'en_revision'], true)) {
				throw new \DomainException('Solo se puede rechazar una solicitud pendiente o en revisión');
			}
			if ($estado === 'rechazada') {
				$recepcion = $con->prepare('SELECT estado_pedido,codigo_entrega_usado_en FROM pedidos WHERE id_pedido=? FOR UPDATE');
				$recepcion->execute([(int) $solicitud['id_pedido']]);
				$pedidoOriginal = $recepcion->fetch();
				if ($pedidoOriginal && ((string) $pedidoOriginal['estado_pedido'] === 'entregado' || $pedidoOriginal['codigo_entrega_usado_en'])) {
					self::cerrarPedidoPorPostventa($con, (int) $solicitud['id_pedido'], $id, Acl::usuario()->getId(), 'entregado', 'pedido cerrado por incidencia rechazada; compra original recibida');
				}
			}
			$transiciones = self::TRANSICIONES[$solicitud['tipo_solicitud']] ?? [];
			if (!in_array($estado, $transiciones[$estadoActual] ?? [], true)) {
				throw new \DomainException('La transición solicitada no está permitida');
			}
			if ($estado === 'aprobada' && $solicitud['tipo_solicitud'] === 'cambio') {
				$item = $con->prepare('SELECT id_item_postventa,id_variante,cantidad FROM solicitudes_postventa_items WHERE id_solicitud_postventa=?');
				$item->execute([$id]);
				$stock = $con->prepare('SELECT stock_variante FROM productos_variantes WHERE id_variante=? FOR UPDATE');
				$existentes = $con->prepare('SELECT id_item_postventa,id_variante_original,id_variante_reemplazo,cantidad FROM cambios_postventa WHERE id_solicitud_postventa=? FOR UPDATE');
				$existentes->execute([$id]);
				$mapaExistentes = [];
				while ($existente = $existentes->fetch()) $mapaExistentes[(int) $existente['id_item_postventa']] = $existente;
				$lineas = [];
				while ($linea = $item->fetch()) $lineas[] = $linea;
				if ($mapaExistentes && count($mapaExistentes) !== count($lineas)) {
					throw new \DomainException('Integridad inconsistente: cambios parciales registrados');
				}
				$insertCambio = $con->prepare('INSERT INTO cambios_postventa (id_solicitud_postventa,id_item_postventa,id_variante_original,id_variante_reemplazo,cantidad) VALUES (?,?,?,?,?)');
				foreach ($lineas as $linea) {
					$idReemplazo = (int) ($reemplazos[(string) $linea['id_item_postventa']] ?? $reemplazos[(int) $linea['id_item_postventa']] ?? 0);
					if ($idReemplazo <= 0) throw new \DomainException('Selecciona una variante de reemplazo para cada producto');
					$existente = $mapaExistentes[(int) $linea['id_item_postventa']] ?? null;
					if ($existente) {
						if ((int) $existente['id_variante_original'] !== (int) $linea['id_variante'] || (int) $existente['id_variante_reemplazo'] !== $idReemplazo || (int) $existente['cantidad'] !== (int) $linea['cantidad']) {
							throw new \DomainException('Integridad inconsistente: cambio registrado con datos diferentes');
						}
						continue;
					}
					$validarReemplazo = $con->prepare('SELECT v.stock_variante FROM productos_variantes v INNER JOIN productos_variantes vo ON vo.id_variante=? WHERE v.id_variante=? AND v.id_producto=vo.id_producto FOR UPDATE');
					$validarReemplazo->execute([(int) $linea['id_variante'], $idReemplazo]);
					$stockDisponible = $validarReemplazo->fetchColumn();
					if ($stockDisponible === false) throw new \DomainException('La variante de reemplazo no pertenece al mismo producto');
					$stock->execute([$idReemplazo]);
					if ((int) $stock->fetchColumn() < (int) $linea['cantidad']) throw new \DomainException('No hay stock para aprobar uno de los cambios');
					$insertCambio->execute([$id, $linea['id_item_postventa'], $linea['id_variante'], $idReemplazo, $linea['cantidad']]);
					$movimiento = Inventario::salida(
						$con,
						$idReemplazo,
						(int) $linea['cantidad'],
						'salida_cambio',
						Acl::usuario()->getId(),
						'Descuento por aprobación de cambio',
						(int) $solicitud['id_pedido'],
						$id,
						'aprobacion_cambio:' . $id . ':' . $linea['id_item_postventa']
					);
					if ($movimiento !== Inventario::APLICADO) {
						throw new \DomainException('El descuento del reemplazo ya fue registrado; no se avanzó el cambio nuevamente');
					}
				}

			}
			if ($estado === 'aprobada' && $solicitud['tipo_solicitud'] === 'reembolso') {
				$distribucion = self::distribucionSolicitadaReembolso($con, $solicitud, $id, true);
				$importeAprobadoCentavos = (int) $distribucion['total_centavos'];
				if ($importeAprobadoCentavos <= 0) throw new \DomainException('La solicitud no tiene productos con importe válido');
				$importeAprobadoSth = $con->prepare('SELECT importe_aprobado FROM solicitudes_postventa WHERE id_solicitud_postventa=? FOR UPDATE');
				$importeAprobadoSth->execute([$id]);
				$importeAprobadoExistente = $importeAprobadoSth->fetchColumn();
				if ($importeAprobadoExistente !== false && $importeAprobadoExistente !== null
					&& self::importeEnCentavos($importeAprobadoExistente) !== $importeAprobadoCentavos) {
					throw new \DomainException('El importe aprobado no coincide con los productos de la solicitud');
				}
				if ($importeAprobadoExistente === false || $importeAprobadoExistente === null) {
					$importeAprobado = number_format($importeAprobadoCentavos / 100, 2, '.', '');
					$con->prepare('UPDATE solicitudes_postventa SET importe_aprobado=? WHERE id_solicitud_postventa=?')
						->execute([$importeAprobado, $id]);
				} else {
					$importeAprobado = number_format($importeAprobadoCentavos / 100, 2, '.', '');
				}
				$solicitud['importe_aprobado'] = $importeAprobado;
				$reembolsoExistente = $con->prepare('SELECT estado_reembolso,referencia_reembolso FROM reembolsos_postventa WHERE id_solicitud_postventa=? FOR UPDATE');
				$reembolsoExistente->execute([$id]);
				$registroReembolso = $reembolsoExistente->fetch();
				if ($registroReembolso) {
					if ((string) $registroReembolso['estado_reembolso'] !== 'aprobado' || $registroReembolso['referencia_reembolso']) {
						throw new \DomainException('El reembolso ya fue iniciado y no se puede aprobar nuevamente');
					}
					$con->prepare('UPDATE reembolsos_postventa SET importe_reembolso=?,tipo_reembolso="parcial" WHERE id_solicitud_postventa=?')
						->execute([$importeAprobado, $id]);
				} else {
					$con->prepare('INSERT INTO reembolsos_postventa (id_solicitud_postventa,importe_reembolso,tipo_reembolso,estado_reembolso) VALUES (?,?,"parcial","aprobado")')
						->execute([$id, $importeAprobado]);
				}
				$importeReal = self::capturarDistribucionReembolso($con, $solicitud, $id, $distribucion);
				Pagos::procesarReembolsoPostventa($con, $id, $importeReal);
				self::completarReembolso($con, $solicitud, $id, (int) Acl::usuario()->getId());
				$estadoPersistido = 'completada';
				$reembolsoProcesado = true;
				$importeReembolsoProcesado = $importeReal;
			}
			if ($estado === 'cambio_en_preparacion' && $solicitud['tipo_solicitud'] === 'cambio') {
				$con->prepare("UPDATE cambios_postventa SET estado_cambio='en_proceso',fecha_preparacion=NOW() WHERE id_solicitud_postventa=?")
					->execute([$id]);
			}
			if ($estado === 'cambio_en_reparto' && $solicitud['tipo_solicitud'] === 'cambio') {
				$pedidoCodigo = $con->prepare('SELECT codigo_entrega_cifrado FROM pedidos WHERE id_pedido=?');
				$pedidoCodigo->execute([(int) $solicitud['id_pedido']]);
				$codigoOriginal = CodigoEntrega::abrir($pedidoCodigo->fetchColumn() ?: null);
				$cambios = $con->prepare('SELECT id_cambio_postventa,codigo_confirmacion_hash,codigo_confirmacion_cifrado FROM cambios_postventa WHERE id_solicitud_postventa=? FOR UPDATE');
				$cambios->execute([$id]);
				$reemplazos = $cambios->fetchAll();
				if (!$reemplazos) throw new \DomainException('No hay productos de reemplazo registrados');
				$codigosUsados = [];
				foreach ($reemplazos as $reemplazo) {
					$codigoExistente = CodigoEntrega::abrir($reemplazo['codigo_confirmacion_cifrado'] ?? null);
					if ((bool) $reemplazo['codigo_confirmacion_hash'] !== (bool) $reemplazo['codigo_confirmacion_cifrado'] || ($reemplazo['codigo_confirmacion_hash'] && $codigoExistente === null)) {
						throw new \DomainException('No se pudo recuperar el código de un producto de reemplazo');
					}
					if ($codigoExistente !== null) {
						$codigosUsados[] = $codigoExistente;
						continue;
					}
					do {
						[$hash, $cifrado] = CodigoEntrega::crear();
						$codigoNuevo = CodigoEntrega::abrir($cifrado);
					} while ($codigoNuevo === null || $codigoNuevo === $codigoOriginal || in_array($codigoNuevo, $codigosUsados, true));
					$con->prepare('UPDATE cambios_postventa SET codigo_confirmacion_hash=?,codigo_confirmacion_cifrado=?,codigo_confirmacion_intentos=0 WHERE id_cambio_postventa=?')
						->execute([$hash, $cifrado, $reemplazo['id_cambio_postventa']]);
					$codigosUsados[] = $codigoNuevo;
				}
				$con->prepare('UPDATE cambios_postventa SET fecha_reparto=NOW() WHERE id_solicitud_postventa=? AND fecha_reparto IS NULL')->execute([$id]);
			}
			if ($estado === 'completada' && $solicitud['tipo_solicitud'] === 'cambio') {
				$codigosReemplazo = json_decode((string) ($_POST['codigos_reemplazo'] ?? '{}'), true);
				$codigosReemplazo = is_array($codigosReemplazo) ? $codigosReemplazo : [];
				$cambios = $con->prepare('SELECT id_cambio_postventa,codigo_confirmacion_hash,codigo_confirmacion_intentos,codigo_confirmacion_usado_en FROM cambios_postventa WHERE id_solicitud_postventa=? FOR UPDATE');
				$cambios->execute([$id]);
				$reemplazos = $cambios->fetchAll();
				if (!$reemplazos) throw new \DomainException('No hay productos de reemplazo para confirmar');
				foreach ($reemplazos as $reemplazo) {
					$codigoReemplazo = trim((string) ($codigosReemplazo[(string) $reemplazo['id_cambio_postventa']] ?? ''));
					$hash = $reemplazo['codigo_confirmacion_hash'];
					$intentos = (int) $reemplazo['codigo_confirmacion_intentos'];
					$usadoEn = $reemplazo['codigo_confirmacion_usado_en'];
					if (!$hash || $usadoEn) throw new \DomainException('El código de un producto de reemplazo no está disponible');
					if ($intentos >= 5) throw new \DomainException('Código de recepción bloqueado; contacta soporte');
					if (!preg_match('/^\d{8}$/', $codigoReemplazo) || !password_verify($codigoReemplazo, $hash)) {
						$con->prepare('UPDATE cambios_postventa SET codigo_confirmacion_intentos=codigo_confirmacion_intentos+1 WHERE id_cambio_postventa=?')->execute([$reemplazo['id_cambio_postventa']]);
						$con->commit();
						return ['status' => 'error', 'message' => 'El código de recepción del reemplazo no coincide'];
					}
				}
				$con->prepare('UPDATE cambios_postventa SET codigo_confirmacion_usado_en=NOW() WHERE id_solicitud_postventa=? AND codigo_confirmacion_usado_en IS NULL')->execute([$id]);
				$con->prepare('UPDATE cambios_postventa SET estado_cambio="completado",fecha_completado=NOW() WHERE id_solicitud_postventa=? AND estado_cambio<>"completado"')->execute([$id]);
				self::cerrarPedidoPorPostventa($con, (int) $solicitud['id_pedido'], $id, Acl::usuario()->getId(), 'entregado', 'pedido cerrado por entrega confirmada del reemplazo');
			}
			if ($estado === 'reembolso_en_proceso' && $solicitud['tipo_solicitud'] === 'reembolso') {
				$importeReembolsado = self::capturarDistribucionReembolso($con, $solicitud, $id);
				Pagos::procesarReembolsoPostventa($con, $id, $importeReembolsado);
			}
			if ($estado === 'completada' && $solicitud['tipo_solicitud'] === 'reembolso') {
				$reembolso = $con->prepare('SELECT referencia_reembolso FROM reembolsos_postventa WHERE id_solicitud_postventa=? AND estado_reembolso="completado" FOR UPDATE');
				$reembolso->execute([$id]);
				if (!$reembolso->fetchColumn()) throw new \DomainException('El reembolso aún no está registrado en el simulador');
			}
			if ($estado === 'reembolso_realizado' && $solicitud['tipo_solicitud'] === 'reembolso') {
				$datosCompletado = self::completarReembolso($con, $solicitud, $id, (int) Acl::usuario()->getId());
				$estadoPersistido = 'completada';
				$reembolsoProcesado = true;
				$importeReembolsoProcesado = $datosCompletado['importe'];
			}
			$con->prepare('UPDATE solicitudes_postventa SET estado_solicitud=?,motivo_rechazo=?,id_admin_resolucion=?,fecha_resolucion=IF(? IN ("aprobada","rechazada","completada"),NOW(),fecha_resolucion) WHERE id_solicitud_postventa=?')
				->execute([$estadoPersistido, $estado === 'rechazada' ? $rechazo : null, Acl::usuario()->getId(), $estadoPersistido, $id]);
			$estadoAnteriorHistorial = $estadoActual;
			if ($estado === 'completada' && $solicitud['tipo_solicitud'] === 'cambio') {
				$con->prepare('INSERT INTO historial_solicitudes_postventa (id_solicitud_postventa,id_usuario_sistema,estado_anterior,estado_nuevo,comentario) VALUES (?,?,?,?,?)')
					->execute([$id, Acl::usuario()->getId(), 'cambio_en_reparto', 'entregado', $comentario !== '' ? $comentario : 'Entrega del producto de reemplazo confirmada']);
				$estadoAnteriorHistorial = 'entregado';
			}
			if ($reembolsoProcesado && $estado === 'aprobada') {
				$historial = $con->prepare(
					'INSERT INTO historial_solicitudes_postventa
					 (id_solicitud_postventa,id_usuario_sistema,estado_anterior,estado_nuevo,comentario)
					 VALUES (?,?,?,?,?)'
				);
				$movimientos = [
					[$estadoActual, 'aprobada', $comentario !== '' ? $comentario : 'Reembolso aprobado por el administrador'],
					['aprobada', 'reembolso_en_proceso', 'Reembolso iniciado en el simulador'],
					['reembolso_en_proceso', 'reembolso_realizado', 'Reembolso registrado como procesado'],
					['reembolso_realizado', 'completada', 'Solicitud completada con reposición de inventario'],
				];
				foreach ($movimientos as [$anterior, $nuevo, $detalle]) {
					$historial->execute([$id, Acl::usuario()->getId(), $anterior, $nuevo, $detalle]);
				}
			} elseif ($estado === 'reembolso_realizado' && $solicitud['tipo_solicitud'] === 'reembolso') {
				$con->prepare('INSERT INTO historial_solicitudes_postventa (id_solicitud_postventa,id_usuario_sistema,estado_anterior,estado_nuevo,comentario) VALUES (?,?,?,?,?)')
					->execute([$id, Acl::usuario()->getId(), $estadoActual, 'reembolso_realizado', $comentario !== '' ? $comentario : 'Reembolso confirmado por el administrador']);
				$con->prepare('INSERT INTO historial_solicitudes_postventa (id_solicitud_postventa,id_usuario_sistema,estado_anterior,estado_nuevo,comentario) VALUES (?,?,?,?,?)')
					->execute([$id, Acl::usuario()->getId(), 'reembolso_realizado', 'completada', 'Postventa completada por reembolso confirmado']);
			} else {
				$con->prepare('INSERT INTO historial_solicitudes_postventa (id_solicitud_postventa,id_usuario_sistema,estado_anterior,estado_nuevo,comentario) VALUES (?,?,?,?,?)')->execute([$id, Acl::usuario()->getId(), $estadoAnteriorHistorial, $estado, $comentario !== '' ? $comentario : null]);
			}
			$mensajes = [
				'en_revision' => 'Tu solicitud postventa está en revisión.',
				'aprobada' => $solicitud['tipo_solicitud'] === 'cambio' ? 'Aprobamos tu cambio de prenda.' : 'Aprobamos tu solicitud de reembolso.',
				'rechazada' => 'Tu solicitud postventa fue rechazada: ' . $rechazo,
				'cambio_en_preparacion' => 'Comenzamos a preparar tu prenda de reemplazo.',
				'cambio_en_reparto' => 'Tu prenda de reemplazo salió a reparto.',
				'completada' => $solicitud['tipo_solicitud'] === 'cambio' ? 'Completamos tu cambio de prenda.' : 'Completamos tu reembolso.',
				'reembolso_en_proceso' => 'Tu reembolso está en proceso.',
				'reembolso_realizado' => 'Tu reembolso fue procesado en el sistema de Kloset; la devolución efectiva depende de tu entidad financiera.',
			];
			$mensajeNotificacion = $reembolsoProcesado
				? 'Tu reembolso fue aprobado y procesado en el sistema de Kloset. La devolución efectiva depende de tu entidad financiera.'
				: ($mensajes[$estado] ?? null);
			if ($mensajeNotificacion !== null) {
				self::notificar($con, (int) $solicitud['id_usuario_sistema'], (int) $solicitud['id_pedido'], $mensajeNotificacion);
			}
			$con->commit();
			if ($reembolsoProcesado) {
				$correoEnviado = self::enviarCorreoActualizacion($id, $importeReembolsoProcesado);
				return [
					'status' => 'success',
					'message' => $correoEnviado
						? 'Reembolso aprobado y procesado; se envió el correo al cliente.'
						: 'Reembolso aprobado y procesado; no se pudo enviar el correo. Verifica el SMTP y los datos de contacto.',
					'correo_enviado' => $correoEnviado,
					'importe_reembolsado' => $importeReembolsoProcesado,
				];
			}
			self::enviarCorreoActualizacion($id);
			return ['status' => 'success', 'message' => 'Estado actualizado'];
		} catch (\DomainException $e) {
			if ($con->inTransaction()) $con->rollBack();
			return ['status' => 'error', 'message' => $e->getMessage()];
		} catch (\Throwable $e) {
			if ($con->inTransaction()) $con->rollBack();
			error_log('Kloset · postventa estado: ' . $e->getMessage());
			return ['status' => 'error', 'message' => 'No se pudo actualizar la solicitud'];
		}
	}

	public static function cambiarSolucion(): array
	{
		if ($error = Acl::guard('postventa')) return $error;
		if ($error = self::guardarSoloAdministrador()) return $error;
		$id = (int) ($_POST['id'] ?? 0);
		$motivo = trim((string) ($_POST['motivo'] ?? ''));
		if ($id <= 0 || mb_strlen($motivo) < 10 || mb_strlen($motivo) > 1000) {
			return ['status' => 'error', 'message' => 'Indica un motivo de al menos 10 caracteres'];
		}
		$con = Conexion::getInstance();
		try {
			$con->beginTransaction();
			$sth = $con->prepare('SELECT * FROM solicitudes_postventa WHERE id_solicitud_postventa=? FOR UPDATE');
			$sth->execute([$id]);
			$solicitud = $sth->fetch();
			if (!$solicitud || $solicitud['tipo_solicitud'] !== 'cambio') throw new \DomainException('La incidencia no es un cambio');
			if (!in_array($solicitud['estado_solicitud'], ['aprobada', 'cambio_en_preparacion'], true)) {
				if (in_array($solicitud['estado_solicitud'], ['cambio_enviado', 'cambio_en_reparto', 'completada'], true)) {
					throw new \DomainException('El cambio ya salió o fue entregado; no se devuelve stock automáticamente');
				}
				throw new \DomainException('Solo se puede cambiar la solución antes del envío');
			}
			$cambios = $con->prepare('SELECT id_item_postventa,id_variante_reemplazo,cantidad FROM cambios_postventa WHERE id_solicitud_postventa=? ORDER BY id_item_postventa');
			$cambios->execute([$id]);
			foreach ($cambios->fetchAll() as $cambio) {
				$movimiento = Inventario::entrada(
					$con,
					(int) $cambio['id_variante_reemplazo'],
					(int) $cambio['cantidad'],
					'entrada_cambio_cancelado',
					Acl::usuario()->getId(),
					'Entrada por conversión de cambio no enviado a reembolso',
					(int) $solicitud['id_pedido'],
					$id,
					'cancelacion_cambio:' . $id . ':' . $cambio['id_item_postventa']
				);
				if ($movimiento !== Inventario::APLICADO) {
					throw new \DomainException('La devolución del reemplazo ya fue registrada; no se avanzó la solución nuevamente');
				}
			}
			$con->prepare('DELETE FROM cambios_postventa WHERE id_solicitud_postventa=?')->execute([$id]);
			$importe = $con->prepare('SELECT COALESCE(SUM(importe_item),0) FROM solicitudes_postventa_items WHERE id_solicitud_postventa=?');
			$importe->execute([$id]);
			$importeAprobado = (float) $importe->fetchColumn();
			if ($importeAprobado <= 0) throw new \DomainException('La incidencia no tiene un importe válido');

			$tipoReembolso = self::clasificarReembolso($con, $id, (int) $solicitud['id_pedido'], $importeAprobado);

			$con->prepare(
				"UPDATE solicitudes_postventa
				 SET tipo_solicitud='reembolso',estado_solicitud='aprobada',importe_aprobado=?,motivo_rechazo=NULL,
				     id_admin_resolucion=?,fecha_resolucion=NOW()
				 WHERE id_solicitud_postventa=?"
			)->execute([$importeAprobado, Acl::usuario()->getId(), $id]);
			$con->prepare('INSERT INTO reembolsos_postventa (id_solicitud_postventa,importe_reembolso,tipo_reembolso) VALUES (?,?,?)')
				->execute([$id, $importeAprobado, $tipoReembolso]);
			$con->prepare('INSERT INTO historial_solicitudes_postventa (id_solicitud_postventa,id_usuario_sistema,estado_anterior,estado_nuevo,comentario) VALUES (?,?,?,?,?)')
				->execute([$id, Acl::usuario()->getId(), $solicitud['estado_solicitud'], 'aprobada', 'Cambio de solución a reembolso: ' . $motivo]);
			$con->commit();
			return ['status' => 'success', 'message' => 'La incidencia continuará como reembolso'];
		} catch (\DomainException $e) {
			if ($con->inTransaction()) $con->rollBack();
			return ['status' => 'error', 'message' => $e->getMessage()];
		} catch (\Throwable $e) {
			if ($con->inTransaction()) $con->rollBack();
			error_log('KLOSET · postventa cambiar solución: ' . $e->getMessage());
			return ['status' => 'error', 'message' => 'No se pudo cambiar la solución'];
		}
	}
}
