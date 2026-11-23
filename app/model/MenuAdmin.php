<?php

namespace Develoweb\App\Model;

class MenuAdmin
{
	public static function forUsuario(Usuario $usuario): array
	{
		$sections = $usuario->getSecciones();
		if (empty($sections) && (string) $usuario->getRol() !== 'Administrador') {
			return [];
		}

		$counts = self::counts();

		$grouped = [];
		$permitidas = ['dashboard','categorias','productos','variantes','pedidos','postventa','pagos','notificaciones','clientes','configuracion'];
		foreach ($sections as $item) {
			$sec = $item['seccion'] ?? null;
			if (!$sec || !is_object($sec) || $sec->getEstado() !== 'activo') {
				continue;
			}
			$url = $sec->getUrl();
			if (!in_array($url, $permitidas, true)) continue;
			if ((string) $usuario->getRol() === 'Asesor' && !Acl::allows($url)) continue;
			$mod = $sec->getModulo();
			$modId = $mod->getId();
			if (!isset($grouped[$modId])) {
				$grouped[$modId] = [
					'nombre_modulo' => $mod->getNombre(),
					'secciones' => [],
				];
			}
			$grouped[$modId]['secciones'][] = [
				'nombre_seccion' => $url === 'notificaciones' ? 'Consultas' : ($url === 'postventa' ? 'Devoluciones e incidencias' : $sec->getNombre()),
				'url_seccion' => $url,
				'count' => $counts[$url] ?? null,
			];
		}

		return array_values($grouped);
	}

	/**
	 * Contadores que el panel muestra junto a cada sección del menú.
	 */
	public static function counts(): array
	{
		$con = Conexion::getInstance();

		return [
			'categorias' => (int) $con->query('SELECT COUNT(*) FROM categorias')->fetchColumn(),
			'productos' => (int) $con->query('SELECT COUNT(*) FROM productos')->fetchColumn(),
			'variantes' => (int) $con->query('SELECT COUNT(*) FROM productos_variantes')->fetchColumn(),
			'pedidos' => (int) $con->query(
				"SELECT COUNT(*) FROM pedidos
				 WHERE estado_pedido IN ('pagado', 'en_preparacion', 'enviado', 'en_reparto')"
			)->fetchColumn(),
			'postventa' => (int) $con->query(
				"SELECT COUNT(DISTINCT s.id_solicitud_postventa)
				 FROM solicitudes_postventa s
				 WHERE s.estado_solicitud IN ('pendiente_revision','en_revision','aprobada','cambio_en_preparacion','cambio_enviado','cambio_en_reparto','reembolso_en_proceso')
				    OR (s.tipo_solicitud='reembolso' AND s.estado_solicitud='reembolso_realizado'
				        AND NOT EXISTS (
				            SELECT 1 FROM reembolsos_postventa r
				            WHERE r.id_solicitud_postventa=s.id_solicitud_postventa
				              AND r.estado_reembolso='completado'
				              AND r.referencia_reembolso IS NOT NULL
				              AND r.fecha_completado IS NOT NULL
				        ))
				    OR (s.tipo_solicitud='cambio' AND s.estado_solicitud='completada'
				        AND (NOT EXISTS (SELECT 1 FROM cambios_postventa c WHERE c.id_solicitud_postventa=s.id_solicitud_postventa)
				          OR EXISTS (
				            SELECT 1 FROM solicitudes_postventa_items si
				            LEFT JOIN cambios_postventa c ON c.id_item_postventa=si.id_item_postventa
				            WHERE si.id_solicitud_postventa=s.id_solicitud_postventa
				              AND (c.id_cambio_postventa IS NULL OR c.estado_cambio<> 'completado'
				                   OR c.codigo_confirmacion_usado_en IS NULL OR c.fecha_completado IS NULL)
				          )))
				    OR (s.tipo_solicitud='reembolso' AND s.estado_solicitud='completada'
				        AND NOT EXISTS (
				            SELECT 1 FROM reembolsos_postventa r
				            WHERE r.id_solicitud_postventa=s.id_solicitud_postventa
				              AND r.estado_reembolso='completado'
				              AND r.referencia_reembolso IS NOT NULL
				              AND r.fecha_completado IS NOT NULL
				        ))"
			)->fetchColumn(),
			'pagos' => (int) $con->query('SELECT COUNT(*) FROM pagos')->fetchColumn(),
			'notificaciones' => (int) $con->query(
				"SELECT COUNT(*) FROM contactos WHERE estado_contacto = 'pendiente'"
			)->fetchColumn(),
			'clientes' => (int) $con->query(
				"SELECT COUNT(*) FROM sistema_usuarios u
				 INNER JOIN sistema_roles r ON r.id_rol = u.id_rol
				 WHERE r.nombre_rol = 'Cliente'"
			)->fetchColumn(),
		];
	}
}
