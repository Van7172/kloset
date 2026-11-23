<?php
require_once '../app/utilities/vendor/autoload.php';
require_once 'inc.app.top.php';

$resultado = \Develoweb\App\Model\Postventa::evidenciaPanel();
if (($resultado['status'] ?? '') === 'error') {
    http_response_code(403);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($resultado, JSON_UNESCAPED_UNICODE);
}
