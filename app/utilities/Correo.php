<?php

namespace Develoweb\App\Utilities;

use PHPMailer\PHPMailer\PHPMailer;
use Throwable;

final class Correo
{
	private static function e(string $value): string
	{
		return htmlspecialchars($value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
	}

	private static function urlPublica(string $path): string
	{
		global $_config;
		$base = rtrim((string) ($_config['server']['url'] ?? ''), '/');
		return $base === '' ? '' : $base . '/' . ltrim($path, '/');
	}

	private static function urlSegura(string $url): string
	{
		$scheme = strtolower((string) parse_url($url, PHP_URL_SCHEME));
		return filter_var($url, FILTER_VALIDATE_URL) && in_array($scheme, ['http', 'https'], true) ? $url : '';
	}

	private static function fecha(string $value): string
	{
		$timestamp = strtotime($value);
		return $timestamp === false ? '' : date('d/m/Y', $timestamp);
	}

	private static function tablaDatos(array $data): string
	{
		$rows = '';
		foreach ($data as $label => $value) {
			if ($value === null || trim((string) $value) === '') continue;
			$rows .= '<tr><td style="padding:10px 12px;border-bottom:1px solid #e7e5e1;color:#636360;font-size:14px;">'
				. self::e((string) $label) . '</td><td align="right" style="padding:10px 12px;border-bottom:1px solid #e7e5e1;color:#1c1c1a;font-size:14px;font-weight:bold;">'
				. self::e((string) $value) . '</td></tr>';
		}
		return $rows === '' ? '' : '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="margin:22px 0;border:1px solid #e7e5e1;background:#f8f8f6;">' . $rows . '</table>';
	}

	private static function bloqueTexto(string $label, string $text): string
	{
		if (trim($text) === '') return '';
		return '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="margin:18px 0;background:#f8f8f6;border-left:3px solid #c4211f;"><tr><td style="padding:14px 16px;">'
			. '<strong style="display:block;margin-bottom:6px;color:#1c1c1a;font-size:13px;">' . self::e($label) . '</strong>'
			. '<span style="color:#454542;font-size:14px;line-height:1.6;">' . nl2br(self::e($text), false) . '</span></td></tr></table>';
	}

	private static function plantillaHtml(string $title, string $intro, string $content, string $buttonLabel, string $buttonUrl): string
	{
		$logo = self::e(self::urlPublica('app/public_root/imgs/kloset-logo-transparente.png'));
		$buttonUrl = self::urlSegura($buttonUrl);
		$button = $buttonUrl !== ''
			? '<table role="presentation" cellpadding="0" cellspacing="0" style="margin:26px auto 0;"><tr><td align="center" bgcolor="#1c1c1a" style="background:#1c1c1a;"><a href="' . self::e($buttonUrl) . '" style="display:inline-block;padding:14px 24px;color:#ffffff;font-family:Arial,sans-serif;font-size:13px;font-weight:bold;letter-spacing:1px;text-decoration:none;text-transform:uppercase;">' . self::e($buttonLabel) . '</a></td></tr></table>'
			: '';

		return '<!doctype html><html lang="es"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head>'
			. '<body style="margin:0;padding:0;background:#f2f2f0;color:#1c1c1a;font-family:Arial,Helvetica,sans-serif;">'
			. '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="width:100%;background:#f2f2f0;padding:24px 12px;"><tr><td align="center">'
			. '<table role="presentation" width="620" cellpadding="0" cellspacing="0" style="width:100%;max-width:620px;background:#ffffff;border:1px solid #dbdad5;">'
			. '<tr><td align="center" style="padding:24px 24px 18px;border-bottom:3px solid #c4211f;">'
			. ($logo !== '' ? '<img src="' . $logo . '" width="220" alt="Kloset" style="display:block;width:220px;max-width:80%;height:auto;border:0;">' : '<span style="font-family:Georgia,serif;font-size:30px;font-weight:bold;letter-spacing:7px;">KLOSET</span>')
			. '<p style="margin:10px 0 0;color:#636360;font-size:11px;letter-spacing:3px;text-transform:uppercase;">Tu estilo, tu movimiento</p></td></tr>'
			. '<tr><td style="padding:32px 28px 36px;">'
			. '<h1 style="margin:0 0 16px;color:#1c1c1a;font-family:Georgia,Times,serif;font-size:30px;font-weight:normal;line-height:1.2;">' . self::e($title) . '</h1>'
			. '<p style="margin:0;color:#454542;font-size:15px;line-height:1.65;">' . self::e($intro) . '</p>'
			. $content . $button
			. '</td></tr><tr><td align="center" style="padding:20px 24px;border-top:1px solid #dbdad5;color:#636360;">'
			. '<p style="margin:0;color:#1c1c1a;font-family:Georgia,Times,serif;font-size:18px;letter-spacing:3px;">KLOSET</p>'
			. '<p style="margin:6px 0 0;font-size:12px;line-height:1.5;">Tu estilo, tu movimiento.</p>'
			. '</td></tr></table></td></tr></table></body></html>';
	}

	private static function enviarPlantilla(
		string $destinatario,
		string $nombre,
		string $asunto,
		string $titulo,
		string $introduccion,
		string $contenido,
		string $textoPlano,
		string $boton = '',
		string $urlBoton = '',
		string $contexto = 'correo al cliente'
	): bool {
		global $_config;
		$admin = $_config['admin'] ?? [];
		$host = trim((string) ($admin['servidor_correo_url'] ?? ''));
		$usuario = trim((string) ($admin['servidor_correo_usuario'] ?? ''));
		$contrasena = (string) ($admin['servidor_correo_contrasena'] ?? '');
		$puerto = (int) ($admin['servidor_correo_puerto'] ?? 587);
		$seguridad = strtolower((string) ($admin['servidor_correo_seguridad'] ?? ($puerto === 465 ? 'ssl' : 'tls')));

		if (!filter_var($destinatario, FILTER_VALIDATE_EMAIL) || $host === '' || $usuario === '' || $puerto < 1 || $puerto > 65535) {
			error_log('Kloset · ' . $contexto . ': falta configurar el SMTP o el destinatario.');
			return false;
		}

		try {
			$mailer = new PHPMailer(true);
			$mailer->isSMTP();
			$mailer->Host = $host;
			$mailer->SMTPAuth = true;
			$mailer->Username = $usuario;
			$mailer->Password = $contrasena;
			$mailer->Port = $puerto;
			$mailer->Timeout = 10;
			$mailer->CharSet = PHPMailer::CHARSET_UTF8;
			$mailer->SMTPSecure = $seguridad === 'ssl'
				? PHPMailer::ENCRYPTION_SMTPS
				: ($seguridad === 'none' ? '' : PHPMailer::ENCRYPTION_STARTTLS);
			$mailer->setFrom($usuario, 'Kloset');
			$mailer->addAddress($destinatario, $nombre);
			$mailer->isHTML(true);
			$mailer->Subject = trim(str_replace(["\r", "\n"], '', $asunto));
			$mailer->Body = self::plantillaHtml($titulo, $introduccion, $contenido, $boton, $urlBoton);
			$mailer->AltBody = $textoPlano;
			return $mailer->send();
		} catch (Throwable $e) {
			error_log('Kloset · ' . $contexto . ': ' . $e->getMessage());
			return false;
		}
	}

	public static function enviarCodigoVerificacion(string $destinatario, string $codigo, string $tipo): bool
	{
		if (!in_array($tipo, ['registro', 'recuperacion'], true)) return false;
		$esRegistro = $tipo === 'registro';
		$titulo = $esRegistro ? 'Tu código para verificar tu cuenta' : 'Tu código para restablecer la contraseña';
		$introduccion = $esRegistro
			? 'Utiliza este código para verificar tu correo y continuar con la creación de tu cuenta.'
			: 'Utiliza este código para continuar con el restablecimiento de tu contraseña.';
		$asunto = $esRegistro ? 'Verifica tu correo electrónico en Kloset' : 'Tu código para restablecer la contraseña';
		$codigoSeguro = self::e($codigo);
		$contenido = '<table role="presentation" align="center" cellpadding="0" cellspacing="0" style="margin:28px auto;background:#fff8f8;border:2px solid #c4211f;"><tr><td style="padding:16px 28px;color:#1c1c1a;font-family:Arial,sans-serif;font-size:36px;font-weight:bold;letter-spacing:10px;">' . $codigoSeguro . '</td></tr></table>'
			. '<p style="margin:0;color:#454542;font-size:14px;line-height:1.6;">Este código vence en <strong>10 minutos</strong>. Si no solicitaste esta acción, ignora este mensaje.</p>';
		$texto = $titulo . '. ' . $introduccion . ' Código: ' . $codigo . '. Vence en 10 minutos. Si no solicitaste esta acción, ignora este mensaje.';
		if (!$esRegistro) $texto .= ' Continúa en: ' . self::urlPublica('recuperar');
		return self::enviarPlantilla(
			$destinatario,
			'',
			$asunto,
			$titulo,
			$introduccion,
			$contenido,
			$texto,
			$esRegistro ? '' : 'Continuar recuperación',
			$esRegistro ? '' : self::urlPublica('recuperar'),
			$esRegistro ? 'verificación de cuenta' : 'recuperación de contraseña'
		);
	}

	public static function enviarDetallePedido(string $destinatario, string $nombre, array $pedido): bool
	{
		$ref = trim((string) ($pedido['ref'] ?? ''));
		$total = number_format((float) ($pedido['total'] ?? 0), 2, '.', ',');
		$itemsHtml = '';
		$itemsTexto = [];
		foreach (($pedido['items'] ?? []) as $item) {
			$nombreProducto = (string) ($item['nombre_producto'] ?? 'Producto');
			$cantidad = max(0, (int) ($item['cantidad'] ?? 0));
			$precio = (float) ($item['precio'] ?? 0);
			$detalles = array_filter([
				(string) ($item['color'] ?? ''),
				!empty($item['talla']) ? 'Talla ' . $item['talla'] : '',
				(string) ($item['corte'] ?? ''),
				(string) ($item['sku'] ?? ''),
			]);
			$imagen = self::urlSegura((string) ($item['url_imagen'] ?? ''));
			$imagenHtml = $imagen !== ''
				? '<img src="' . self::e($imagen) . '" width="64" alt="' . self::e($nombreProducto) . '" style="display:block;width:64px;height:auto;border:0;">'
				: '';
			$itemsHtml .= '<tr><td style="padding:12px 8px;border-bottom:1px solid #e7e5e1;">' . $imagenHtml . '</td><td style="padding:12px 8px;border-bottom:1px solid #e7e5e1;color:#1c1c1a;font-size:14px;"><strong>' . self::e($nombreProducto) . '</strong><br><span style="color:#636360;font-size:12px;">'
				. self::e(implode(' · ', $detalles)) . '</span></td><td align="right" style="padding:12px 8px;border-bottom:1px solid #e7e5e1;color:#1c1c1a;font-size:13px;">'
				. $cantidad . ' × S/ ' . number_format($precio, 2, '.', ',') . '</td></tr>';
			$itemsTexto[] = $nombreProducto . (count($detalles) ? ' (' . implode(' · ', $detalles) . ')' : '') . ' · ' . $cantidad . ' × S/ ' . number_format($precio, 2, '.', ',');
		}
		$contenido = self::tablaDatos([
			'Código del pedido' => $ref,
			'Fecha' => self::fecha((string) ($pedido['fecha'] ?? '')),
			'Total' => 'S/ ' . $total,
		]);
		if ($itemsHtml !== '') {
			$contenido .= '<h2 style="margin:24px 0 8px;color:#1c1c1a;font-family:Georgia,Times,serif;font-size:20px;font-weight:normal;">Tu pedido</h2>'
				. '<table role="presentation" width="100%" cellpadding="0" cellspacing="0">' . $itemsHtml . '</table>';
		}
		$contenido .= self::tablaDatos([
			'Dirección de entrega' => trim(implode(', ', array_filter([
				(string) ($pedido['direccion'] ?? ''),
				(string) ($pedido['ciudad'] ?? ''),
				(string) ($pedido['referencia'] ?? ''),
			]))),
			'Entrega estimada' => self::fecha((string) ($pedido['entrega_estimada'] ?? '')),
		]);
		$texto = 'Hola ' . $nombre . ', tu pedido ' . $ref . ' está confirmado. '
			. implode('. ', $itemsTexto) . '. Total: S/ ' . $total . '.';
		$direccion = trim(implode(', ', array_filter([
			(string) ($pedido['direccion'] ?? ''),
			(string) ($pedido['ciudad'] ?? ''),
			(string) ($pedido['referencia'] ?? ''),
		])));
		if ($direccion !== '') $texto .= ' Dirección de entrega: ' . $direccion . '.';
		if (!empty($pedido['entrega_estimada'])) $texto .= ' Entrega estimada: ' . self::fecha((string) $pedido['entrega_estimada']) . '.';
		return self::enviarPlantilla(
			$destinatario,
			$nombre,
			'Tu pedido ' . $ref . ' está confirmado - Kloset',
			'Tu pedido está confirmado',
			'Hola ' . $nombre . ', recibimos tu pedido y ya puedes consultar su seguimiento en Kloset.',
			$contenido,
			$texto,
			'Ver mi pedido',
			self::urlPublica('pedidos/' . max(0, (int) ($pedido['id_pedido'] ?? 0))),
			'confirmación de pedido'
		);
	}

	public static function enviarActualizacionPedido(string $destinatario, string $nombre, array $datos): bool
	{
		$estado = (string) ($datos['estado'] ?? '');
		$mensajes = [
			'pagado' => ['Tu pedido está confirmado', 'Tu pedido fue registrado y está confirmado.'],
			'en_preparacion' => ['Estamos preparando tu pedido', 'Comenzamos a preparar tu pedido.'],
			'enviado' => ['Tu pedido fue enviado', 'Tu pedido salió del almacén y está en camino.'],
			'en_reparto' => ['Tu pedido está en reparto', 'Tu pedido está en reparto.'],
			'entregado' => ['Tu pedido fue entregado', 'El estado de tu pedido figura como entregado. Gracias por elegir Kloset.'],
			'cancelado' => ['Tu pedido fue cancelado', 'El estado de tu pedido fue actualizado a cancelado.'],
		];
		if (!isset($mensajes[$estado])) return false;
		[$titulo, $introduccion] = $mensajes[$estado];
		if ($estado === 'cancelado' && !empty($datos['retorno_fisico'])) {
			$introduccion .= ' El retorno físico del pedido está pendiente de recepción.';
		}
		$codigo = (string) ($datos['codigo_pedido'] ?? '');
		$contenido = self::tablaDatos([
			'Código del pedido' => $codigo,
			'Estado' => match ($estado) {
				'pagado' => 'Confirmado',
				'en_preparacion' => 'En preparación',
				'enviado' => 'Enviado',
				'en_reparto' => 'En reparto',
				'entregado' => 'Entregado',
				'cancelado' => 'Cancelado',
			},
			'Transportista' => in_array($estado, ['enviado', 'en_reparto'], true) ? ($datos['transportista'] ?? '') : '',
			'Entrega estimada' => in_array($estado, ['enviado', 'en_reparto'], true) ? self::fecha((string) ($datos['entrega_estimada'] ?? '')) : '',
		]);
		$url = !empty($datos['id_pedido']) ? self::urlPublica('pedidos/' . (int) $datos['id_pedido']) : '';
		return self::enviarPlantilla(
			$destinatario,
			$nombre,
			$titulo . ' · Pedido ' . $codigo . ' - Kloset',
			$titulo,
			$introduccion,
			$contenido,
			$introduccion . ' Pedido: ' . $codigo . '.'
				. (!empty($datos['transportista']) && in_array($estado, ['enviado', 'en_reparto'], true) ? ' Transportista: ' . $datos['transportista'] . '.' : '')
				. (!empty($datos['entrega_estimada']) && in_array($estado, ['enviado', 'en_reparto'], true) ? ' Entrega estimada: ' . self::fecha((string) $datos['entrega_estimada']) . '.' : ''),
			'Ver mi pedido',
			$url,
			'actualización de pedido'
		);
	}

	public static function enviarNotificacionPostventa(string $destinatario, string $nombre, array $datos): bool
	{
		$tipo = (string) ($datos['tipo_solicitud'] ?? $datos['tipo'] ?? '');
		$estado = (string) ($datos['estado_solicitud'] ?? $datos['estado'] ?? '');
		if (!in_array($tipo, ['cambio', 'reembolso'], true)) {
			error_log('Kloset · postventa correo: tipo de solicitud no contemplado.');
			return false;
		}
		$tipoNombre = $tipo === 'cambio' ? 'cambio de prenda' : 'solicitud de reembolso';
		$estados = [
			'pendiente_revision' => 'Recibimos tu solicitud',
			'en_revision' => 'Tu solicitud está en revisión',
			'aprobada' => $tipo === 'cambio' ? 'Tu cambio fue aprobado' : 'Tu solicitud de reembolso fue aprobada',
			'rechazada' => 'Actualización de tu solicitud',
			'cambio_en_preparacion' => 'Estamos preparando tu cambio',
			'cambio_enviado' => 'Tu prenda de reemplazo fue enviada',
			'cambio_en_reparto' => 'Tu prenda de reemplazo está en reparto',
			'en_proceso' => 'Tu solicitud está en proceso',
			'reembolso_en_proceso' => 'Tu solicitud de reembolso está en proceso',
			'reembolso_realizado' => 'Tu solicitud de reembolso fue resuelta',
			'completada' => $tipo === 'cambio' ? 'Tu cambio fue completado' : 'Tu solicitud de reembolso fue completada',
		];
		if (!isset($estados[$estado])) {
			error_log('Kloset · postventa correo: estado no contemplado (' . $estado . ').');
			return false;
		}
		$titulo = $estados[$estado];
		$introducciones = [
			'pendiente_revision' => 'Hemos recibido tu ' . $tipoNombre . '. Quedó pendiente de revisión.',
			'en_revision' => 'Estamos revisando tu solicitud. Te informaremos cuando haya una resolución.',
			'aprobada' => $tipo === 'cambio'
				? 'Aprobamos tu solicitud de cambio. Te avisaremos cuando avance la preparación de la prenda de reemplazo.'
				: 'Aprobamos tu solicitud de reembolso. El importe aprobado aparece en el detalle.',
			'rechazada' => 'Hemos revisado tu solicitud y no fue aprobada. A continuación encontrarás el motivo.',
			'cambio_en_preparacion' => 'Comenzamos a preparar la prenda de reemplazo.',
			'cambio_enviado' => 'La prenda de reemplazo salió para su entrega.',
			'cambio_en_reparto' => 'La prenda de reemplazo está en reparto.',
			'en_proceso' => 'Tu solicitud está en proceso.',
			'reembolso_en_proceso' => 'Tu solicitud de reembolso está en proceso.',
			'reembolso_realizado' => 'Hemos resuelto tu solicitud de reembolso.',
			'completada' => $tipo === 'cambio' ? 'Tu cambio de prenda quedó completado.' : 'La gestión de tu solicitud de reembolso quedó completada. El importe aprobado aparece en el detalle.',
		];
		$codigo = (string) ($datos['codigo_pedido'] ?? '');
		$importe = $datos['importe_aprobado'] ?? $datos['importe_reembolso'] ?? null;
		$estadoLabels = [
			'pendiente_revision' => 'Pendiente de revisión',
			'en_revision' => 'En revisión',
			'aprobada' => 'Aprobada',
			'rechazada' => 'Rechazada',
			'en_proceso' => 'En proceso',
			'cambio_en_preparacion' => 'Cambio en preparación',
			'cambio_enviado' => 'Cambio enviado',
			'cambio_en_reparto' => 'Cambio en reparto',
			'reembolso_en_proceso' => 'Reembolso en proceso',
			'reembolso_realizado' => 'Reembolso resuelto',
			'completada' => 'Completada',
		];
		$contenido = self::tablaDatos([
			'Pedido' => $codigo,
			'Tipo de solicitud' => $tipo === 'cambio' ? 'Cambio de prenda' : 'Reembolso',
			'Estado' => $estadoLabels[$estado],
			'Motivo' => (string) ($datos['motivo_solicitud'] ?? ''),
			'Fecha de aprobación' => self::fecha((string) ($datos['fecha_aprobacion'] ?? '')),
			'Fecha de resolución' => empty($datos['fecha_aprobacion']) ? self::fecha((string) ($datos['fecha_resolucion'] ?? '')) : '',
			'Importe aprobado' => $importe !== null && (float) $importe > 0 ? 'S/ ' . number_format((float) $importe, 2, '.', ',') : '',
		]);
		$motivo = (string) ($datos['motivo_rechazo'] ?? '');
		if ($estado === 'rechazada' && $motivo !== '') {
			$contenido .= self::bloqueTexto('Motivo de la resolución', $motivo);
		}
		$contenido .= self::bloqueProductos((array) ($datos['items'] ?? []), 'Producto relacionado');
		$contenido .= self::bloqueProductos((array) ($datos['reemplazos'] ?? []), 'Producto de reemplazo');
		$texto = $introducciones[$estado] . ' Pedido: ' . $codigo . '. Tipo: ' . ($tipo === 'cambio' ? 'Cambio de prenda' : 'Reembolso')
			. ' Estado: ' . $estadoLabels[$estado] . '.';
		$fechaAprobacion = self::fecha((string) ($datos['fecha_aprobacion'] ?? ''));
		$fechaResolucion = self::fecha((string) ($datos['fecha_resolucion'] ?? ''));
		if ($fechaAprobacion !== '') $texto .= ' Fecha de aprobación: ' . $fechaAprobacion . '.';
		elseif ($fechaResolucion !== '') $texto .= ' Fecha de resolución: ' . $fechaResolucion . '.';
		if ($importe !== null && (float) $importe > 0) $texto .= ' Importe aprobado: S/ ' . number_format((float) $importe, 2, '.', ',') . '.';
		if ($motivo !== '') $texto .= ' Motivo: ' . $motivo;
		foreach (array_merge((array) ($datos['items'] ?? []), (array) ($datos['reemplazos'] ?? [])) as $item) {
			if (!is_array($item)) continue;
			$texto .= ' Producto: ' . (string) ($item['nombre_producto_compra'] ?? $item['nombre_producto'] ?? 'Producto');
			$cantidad = (int) ($item['cantidad'] ?? 1);
			$texto .= ' · cantidad ' . $cantidad . '.';
		}
		$idPedido = (int) ($datos['id_pedido'] ?? 0);
		$idSolicitud = (int) ($datos['id_solicitud_postventa'] ?? 0);
		$url = $idPedido > 0
			? self::urlPublica('pedidos/' . $idPedido . ($idSolicitud > 0 ? '?incidencia=' . $idSolicitud : ''))
			: '';
		return self::enviarPlantilla(
			$destinatario,
			$nombre,
			$titulo . ' · Pedido ' . $codigo . ' - Kloset',
			$titulo,
			$introducciones[$estado],
			$contenido,
			$texto,
			'Ver seguimiento',
			$url,
			'actualización de postventa'
		);
	}

	private static function bloqueProductos(array $items, string $titulo): string
	{
		if (!$items) return '';
		$rows = '';
		foreach ($items as $item) {
			if (!is_array($item)) continue;
			$nombre = (string) ($item['nombre_producto_compra'] ?? $item['nombre_producto'] ?? 'Producto');
			$detalle = array_filter([
				(string) ($item['nombre_color_compra'] ?? $item['nombre_color'] ?? ''),
				!empty($item['talla_compra']) ? 'Talla ' . $item['talla_compra'] : (!empty($item['talla']) ? 'Talla ' . $item['talla'] : ''),
				!empty($item['sku_compra']) ? 'Código ' . $item['sku_compra'] : (!empty($item['sku']) ? 'Código ' . $item['sku'] : ''),
			]);
			$cantidad = (int) ($item['cantidad'] ?? 1);
			$rows .= '<tr><td style="padding:10px 0;border-bottom:1px solid #e7e5e1;color:#1c1c1a;font-size:14px;"><strong>' . self::e($nombre) . '</strong><br><span style="color:#636360;font-size:12px;">'
				. self::e(implode(' · ', $detalle)) . ' · Cantidad ' . $cantidad . '</span></td></tr>';
		}
		return $rows === '' ? '' : '<h2 style="margin:24px 0 8px;color:#1c1c1a;font-family:Georgia,Times,serif;font-size:20px;font-weight:normal;">' . self::e($titulo) . '</h2><table role="presentation" width="100%" cellpadding="0" cellspacing="0">' . $rows . '</table>';
	}

	public static function enviarRespuestaConsulta(string $destinatario, string $nombre, string $tema, string $consulta, string $respuesta): bool
	{
		$contenido = self::tablaDatos(['Tema' => $tema])
			. self::bloqueTexto('Tu consulta', $consulta)
			. self::bloqueTexto('Respuesta de Kloset', $respuesta);
		$texto = 'Hola ' . $nombre . ', respondimos tu consulta sobre ' . $tema . ".\n\nTu consulta: "
			. $consulta . "\n\nRespuesta de Kloset: " . $respuesta;
		return self::enviarPlantilla(
			$destinatario,
			$nombre,
			'Respuesta de Kloset a tu consulta',
			'Respondimos tu consulta',
			'Hola ' . $nombre . ', el equipo de Kloset respondió tu consulta.',
			$contenido,
			$texto,
			'',
			'',
			'respuesta de contacto'
		);
	}

	public static function enviarAprobacionCambio(string $destinatario, string $nombre, array $datos): bool
	{
		$datos['tipo_solicitud'] = 'cambio';
		$datos['estado_solicitud'] = 'aprobada';
		return self::enviarNotificacionPostventa($destinatario, $nombre, $datos);
	}

	public static function enviarAprobacionReembolso(string $destinatario, string $nombre, array $datos): bool
	{
		$datos['tipo_solicitud'] = 'reembolso';
		$datos['estado_solicitud'] = 'aprobada';
		return self::enviarNotificacionPostventa($destinatario, $nombre, $datos);
	}
}
