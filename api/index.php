<?php

declare(strict_types=1);

require_once __DIR__ . '/../app/utilities/vendor/autoload.php';
require_once __DIR__ . '/../inc.core.php';
require_once APP_UTILITIES . 'Libs.php';
require_once APP_UTILITIES . 'JwtHelper.php';

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
	http_response_code(204);
	exit;
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
	$contentType = $_SERVER['CONTENT_TYPE'] ?? '';
	if (str_contains($contentType, 'application/json')) {
		$raw = file_get_contents('php://input');
		$json = json_decode($raw, true);
		if (is_array($json)) {
			$_POST = array_merge($_POST, $json);
		}
	}
}

$uri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH) ?? '';
if (!preg_match('#/api/v1/?(.*)$#', $uri, $m)) {
	http_response_code(404);
	echo json_encode(['status' => 'error', 'message' => 'API no encontrada']);
	exit;
}

$segments = ($m[1] ?? '') !== '' ? explode('/', trim($m[1], '/')) : [];
$resource = $segments[0] ?? '';
$action = $segments[1] ?? '';
$method = $_SERVER['REQUEST_METHOD'];

$routes = [
	'GET' => [
		'health' => fn () => ['status' => 'ok', 'service' => 'kloset-api'],
		'config' => ['Develoweb\\App\\Model\\Configuracion', 'publica'],
		'categorias' => ['Develoweb\\App\\Model\\Categorias', 'getPublicas'],
		'productos' => ['Develoweb\\App\\Model\\Productos', 'listPublic'],
		'producto' => ['Develoweb\\App\\Model\\Productos', 'getByUrlPublic'],
		'auth/me' => ['Develoweb\\App\\Model\\AuthApi', 'me'],
		'medidas' => ['Develoweb\\App\\Model\\PerfilesCorporales', 'mio'],
		'carrito' => ['Develoweb\\App\\Model\\Carritos', 'mio'],
		'carrito/guardados' => ['Develoweb\\App\\Model\\Carritos', 'guardados'],
		'pedidos' => ['Develoweb\\App\\Model\\Pedidos', 'mios'],
		'postventa' => ['Develoweb\\App\\Model\\Postventa', 'mias'],
		'postventa/detalle' => ['Develoweb\\App\\Model\\Postventa', 'detalleMio'],
		'postventa/evidencia' => ['Develoweb\\App\\Model\\Postventa', 'evidencia'],
		'pedido' => ['Develoweb\\App\\Model\\Pedidos', 'detalle'],
		'pedido/codigo' => ['Develoweb\\App\\Model\\Pedidos', 'codigoEntrega'],
		'direcciones' => ['Develoweb\\App\\Model\\Direcciones', 'mias'],
		'favoritos' => ['Develoweb\\App\\Model\\Favoritos', 'mios'],
		'cuenta/datos' => ['Develoweb\\App\\Model\\CuentaApi', 'datos'],
		'cuenta/avisos' => ['Develoweb\\App\\Model\\CuentaApi', 'avisos'],
	],
	'POST' => [
		'auth/login' => ['Develoweb\\App\\Model\\AuthApi', 'login'],
		'auth/register' => ['Develoweb\\App\\Model\\AuthApi', 'register'],
		'auth/registro-reenviar' => ['Develoweb\\App\\Model\\AuthApi', 'reenviarCodigoRegistro'],
		'auth/registro-verificar' => ['Develoweb\\App\\Model\\AuthApi', 'verificarRegistro'],
		'auth/recuperacion' => ['Develoweb\\App\\Model\\AuthApi', 'solicitarRecuperacion'],
		'auth/restablecer' => ['Develoweb\\App\\Model\\AuthApi', 'restablecerContrasena'],
		'medidas' => ['Develoweb\\App\\Model\\PerfilesCorporales', 'guardar'],
		'carrito/agregar' => ['Develoweb\\App\\Model\\Carritos', 'agregar'],
		'carrito/eliminar' => ['Develoweb\\App\\Model\\Carritos', 'quitar'],
		'carrito/cantidad' => ['Develoweb\\App\\Model\\Carritos', 'cantidad'],
		'carrito/guardar' => ['Develoweb\\App\\Model\\Carritos', 'guardarDespues'],
		'carrito/restaurar' => ['Develoweb\\App\\Model\\Carritos', 'restaurarGuardado'],
		'pedidos' => ['Develoweb\\App\\Model\\Pedidos', 'crear'],
		'postventa' => ['Develoweb\\App\\Model\\Postventa', 'crear'],
		'pedidos/cancelar' => ['Develoweb\\App\\Model\\Pedidos', 'cancelar'],
		'direcciones' => ['Develoweb\\App\\Model\\Direcciones', 'guardar'],
		'direcciones/eliminar' => ['Develoweb\\App\\Model\\Direcciones', 'eliminar'],
		'direcciones/principal' => ['Develoweb\\App\\Model\\Direcciones', 'principal'],
		'favoritos/alternar' => ['Develoweb\\App\\Model\\Favoritos', 'alternar'],
		'cuenta/datos' => ['Develoweb\\App\\Model\\CuentaApi', 'guardar'],
		'cuenta/clave' => ['Develoweb\\App\\Model\\CuentaApi', 'cambiarClave'],
		'medidas/eliminar' => ['Develoweb\\App\\Model\\PerfilesCorporales', 'eliminar'],
		'contacto' => ['Develoweb\\App\\Model\\Contactos', 'enviar'],
	],
];

$key = $resource;
if ($resource === 'auth') {
	$key = 'auth/' . $action;
}
if ($resource === 'producto') {
	$key = 'producto';
}
if ($resource === 'pedido' && $action === 'codigo') {
	$key = 'pedido/codigo';
}
if ($resource === 'postventa' && $action !== '') {
	$key = 'postventa/' . $action;
}
if ($resource === 'carrito' && $action !== '') {
	$key = 'carrito/' . $action;
}
if (in_array($resource, ['direcciones', 'favoritos', 'cuenta', 'medidas', 'pedidos'], true) && $action !== '') {
	$key = $resource . '/' . $action;
}

$handler = $routes[$method][$key] ?? null;
if (!$handler) {
	http_response_code(404);
	echo json_encode(['status' => 'error', 'message' => 'Ruta no encontrada']);
	exit;
}

$result = is_callable($handler) ? $handler() : call_user_func($handler);
echo json_encode($result, JSON_UNESCAPED_UNICODE);
