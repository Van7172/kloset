<?php
declare(strict_types=1);

require dirname(__DIR__).'/app/utilities/vendor/autoload.php';
require dirname(__DIR__).'/inc.core.php';
require APP_UTILITIES.'Libs.php';

use Develoweb\App\Model\Acl;
use Develoweb\App\Model\Clientes;
use Develoweb\App\Model\Colores;
use Develoweb\App\Model\Dashboard;
use Develoweb\App\Model\Notificaciones;
use Develoweb\App\Model\Pagos;
use Develoweb\App\Model\PedidosAdmin;
use Develoweb\App\Model\Productos;
use Develoweb\App\Model\Usuario;
use Develoweb\App\Model\Variantes;
use Develoweb\App\Model\Sesion;

$db = Develoweb\App\Model\Conexion::getInstance();
$adminId = (int)$db->query("SELECT u.id_usuario_sistema FROM sistema_usuarios u JOIN sistema_roles r ON r.id_rol=u.id_rol WHERE r.nombre_rol='Administrador' AND u.estado_usuario_sistema='activo' LIMIT 1")->fetchColumn();
if (!$adminId) throw new RuntimeException('Se necesita un administrador activo para la prueba');
$admin = new Usuario($adminId);
$admin->setLogeado(true);
$_SESSION['usuario'] = $admin;
if (!Acl::allows('dashboard') || Acl::allows('roles') || Acl::allows('usuarios')) throw new RuntimeException('ACL incorrecta');

$kpis = array_column(Dashboard::kpis(), 'value', 'label');
foreach (['Pedidos abiertos' => "'pagado','en_preparacion','enviado','en_reparto'", 'Pedidos cerrados' => "'entregado','cancelado'"] as $label => $estados) {
    $esperado = (int)$db->query("SELECT COUNT(*) FROM pedidos WHERE estado_pedido IN ($estados)")->fetchColumn();
    if ((int)($kpis[$label] ?? -1) !== $esperado) throw new RuntimeException('Contador incorrecto: '.$label);
}
Dashboard::estadoStats(); Dashboard::stockCritico(); Dashboard::actividad();
Clientes::get(); Notificaciones::consultas(); Notificaciones::alertas();
$pagos = Pagos::get();
if (count($pagos) !== (int)$db->query('SELECT COUNT(*) FROM pagos')->fetchColumn()) throw new RuntimeException('La tabla omite pagos históricos');
$productos = Productos::get();
$variantes = Variantes::get();
if (!$productos || !$variantes) throw new RuntimeException('Falta el catálogo');
$colores = Colores::deProducto((int)$productos[0]['id_producto']);
if (!$colores) throw new RuntimeException('Faltan colores');
$_POST['id'] = (int)$db->query('SELECT id_pedido FROM pedidos LIMIT 1')->fetchColumn();
if ($_POST['id'] && PedidosAdmin::getById()['status'] !== 'success') throw new RuntimeException('Detalle de pedido incorrecto');
$_GET['url'] = $productos[0]['url_producto'];
if (Productos::getByUrlPublic()['status'] !== 'success') throw new RuntimeException('Detalle público incorrecto');
$sesion = new Sesion($_config);
$_SESSION['csrf_panel'] = bin2hex(random_bytes(32));
if (!defined('NOMBRE_SITIO')) define('NOMBRE_SITIO','Kloset');
foreach (['dashboard','categorias','productos','variantes','pedidos','pagos','notificaciones','clientes','configuracion','mi-cuenta'] as $ruta) {
    $_GET['param1'] = $ruta;
    ob_start();
    include dirname(__DIR__).'/dw-panel/run.php';
    $html = ob_get_clean();
    if (!str_contains($html,'kl-shell')) throw new RuntimeException('No se renderizó '.$ruta);
}
$_GET['param1'] = 'usuarios';
ob_start(); include dirname(__DIR__).'/dw-panel/run.php'; $html = ob_get_clean();
if (str_contains($html, 'form-usuario') || !str_contains($html, 'Esta sección no está disponible')) throw new RuntimeException('La gestión de usuarios sigue accesible');
$qaProducto = null;
$qaSegundoProducto = null;
try {
    $categoriaId = (int)$db->query('SELECT id_categoria FROM categorias LIMIT 1')->fetchColumn();
    $sufijo = bin2hex(random_bytes(5));
    $_POST = ['nombre'=>'QA prueba '.$sufijo,'id_categoria'=>$categoriaId,'precio'=>'99.90','estado'=>'activo','sku'=>'QASMOKE1'.$sufijo,'stock'=>'0'];
    $creado = Productos::store();
    if ($creado['status']!=='success') throw new RuntimeException('No se creó producto: '.json_encode($creado));
    $qaProducto = (int)$creado['id'];
    $sinIngresoInicial = $db->prepare("SELECT COUNT(*) FROM inventario_eventos e JOIN productos_variantes v ON v.id_variante=e.id_variante WHERE v.id_producto=? AND e.tipo_evento='entrada_inicial'");
    $sinIngresoInicial->execute([$qaProducto]);
    if ((int)$sinIngresoInicial->fetchColumn()!==0) throw new RuntimeException('Stock inicial cero generó un ingreso ficticio');
    $inicial = $db->prepare('SELECT id_variante FROM productos_variantes WHERE id_producto=?');
    $inicial->execute([$qaProducto]);
    foreach ($inicial->fetchAll(PDO::FETCH_COLUMN) as $idVarianteInicial) {
        $db->prepare('DELETE FROM productos_variantes WHERE id_variante=?')->execute([(int)$idVarianteInicial]);
    }
    $sth = $db->prepare('SELECT COUNT(*) FROM productos_variantes WHERE id_producto=?');
    $sth->execute([$qaProducto]);
    if ((int)$sth->fetchColumn()!==0) throw new RuntimeException('El producto creó variante implícita');
    $_POST = ['id_producto'=>$qaProducto,'nombre'=>'  Icey   Blue  '];
    $color = Colores::guardar();
    if ($color['status']!=='success') throw new RuntimeException('No se creó color');
    $_POST['nombre'] = 'icey blue';
    if (Colores::guardar()['status']!=='error') throw new RuntimeException('Color duplicado aceptado');
    $colorId = (int)$color['id_color'];
    $_POST = ['nombre'=>'QA segundo '.$sufijo,'id_categoria'=>$categoriaId,'precio'=>'99.90','estado'=>'activo','sku'=>'QASMOKE2'.$sufijo,'stock'=>'1'];
    $segundo = Productos::store();
    if ($segundo['status']!=='success') throw new RuntimeException('No se creó segundo producto de prueba');
    $qaSegundoProducto = (int)$segundo['id'];
    $eventoProductoInicial = $db->prepare("SELECT COUNT(*) FROM inventario_eventos e JOIN productos_variantes v ON v.id_variante=e.id_variante WHERE v.id_producto=? AND e.tipo_evento='entrada_inicial'");
    $eventoProductoInicial->execute([$qaSegundoProducto]);
    if ((int)$eventoProductoInicial->fetchColumn()!==1) throw new RuntimeException('El stock inicial del producto no quedó trazado');
    $_POST=['id'=>$qaSegundoProducto];
    if (Productos::deleteProducto()['status']!=='error') throw new RuntimeException('Se eliminó un producto con historial de inventario');
    $_POST = ['id_producto'=>$qaSegundoProducto,'nombre'=>'Icey Blue'];
    $otroColor = Colores::guardar();
    if ($otroColor['status']!=='success' || (int)$otroColor['id_color']===$colorId) throw new RuntimeException('No se permitió el mismo color en otro producto');
    $_POST = ['id_producto'=>$qaSegundoProducto,'id_color'=>$colorId,'talla'=>'M','corte'=>'No aplica','sku'=>'QA'.$sufijo.'9','stock'=>'1'];
    if (Variantes::store()['status']!=='error') throw new RuntimeException('Se aceptó un color de otro producto');
    $insertImagen = $db->prepare('INSERT INTO productos_imagenes (id_producto,id_color,url_imagen,orden_imagen,principal_imagen) VALUES (?,?,?,?,?)');
    $insertImagen->execute([$qaProducto,$colorId,'qa-a-'.$sufijo.'.png',1,1]);
    $primeraImagen = (int)$db->lastInsertId();
    $insertImagen->execute([$qaProducto,$colorId,'qa-b-'.$sufijo.'.png',2,0]);
    $segundaImagen = (int)$db->lastInsertId();
    $insertImagen->execute([$qaSegundoProducto,(int)$otroColor['id_color'],'qa-otro-'.$sufijo.'.png',1,1]);
    $_POST = ['id_color'=>$colorId];
    if (count(Colores::galeria()['imagenes'])!==2) throw new RuntimeException('La galería de otro producto se mezcló');
    $_POST = ['id_color'=>(int)$otroColor['id_color']];
    if (count(Colores::galeria()['imagenes'])!==1) throw new RuntimeException('La galería del segundo producto se mezcló');
    $_POST = ['id_imagen'=>$segundaImagen,'orden'=>1,'principal'=>1];
    if (Colores::ordenar()['status']!=='success') throw new RuntimeException('No se ordenó la galería');
    $sth = $db->prepare('SELECT orden_imagen,principal_imagen FROM productos_imagenes WHERE id_imagen=?');
    $sth->execute([$segundaImagen]);
    if ($sth->fetch() != ['orden_imagen'=>1,'principal_imagen'=>1]) throw new RuntimeException('Orden o principal incorrecto');
    $_POST = ['id_imagen'=>$segundaImagen];
    if (Colores::eliminarImagen()['status']!=='success') throw new RuntimeException('No se eliminó la imagen');
    $sth = $db->prepare('SELECT principal_imagen FROM productos_imagenes WHERE id_imagen=?');
    $sth->execute([$primeraImagen]);
    if ((int)$sth->fetchColumn()!==1) throw new RuntimeException('La galería quedó sin imagen principal');
    $_POST = ['id_color'=>$colorId,'nombre'=>'  Midnight   Navy  '];
    if (Colores::renombrar()['status']!=='success') throw new RuntimeException('No se renombró el color');
    $sth = $db->prepare('SELECT nombre_color,nombre_clave FROM productos_colores WHERE id_color=?');
    $sth->execute([$colorId]);
    if ($sth->fetch() != ['nombre_color'=>'Midnight Navy','nombre_clave'=>'midnight navy']) throw new RuntimeException('Nombre de color no normalizado');
    $_POST = ['id_producto'=>$qaProducto,'id_color'=>$colorId,'talla'=>'M','corte'=>'No aplica','stock'=>'10'];
    $variante = Variantes::store();
    if ($variante['status']!=='success') throw new RuntimeException('No se creó variante sin SKU manual');
    $sku = $variante['sku'];
    $eventoVarianteInicial = $db->prepare("SELECT COUNT(*) FROM inventario_eventos WHERE id_variante=? AND tipo_evento='entrada_inicial'");
    $eventoVarianteInicial->execute([(int)$variante['id']]);
    if ((int)$eventoVarianteInicial->fetchColumn()!==1) throw new RuntimeException('La variante con stock inicial no registró su evento');
    $_POST=['id'=>$variante['id'],'id_producto'=>$qaProducto,'id_color'=>$colorId,'talla'=>'L','corte'=>'No aplica','stock'=>'10','id_operacion_ajuste'=>bin2hex(random_bytes(16))];
    if (Variantes::updateVariante()['status']!=='error') throw new RuntimeException('Se alteró la identidad de una variante con historial');
    $_POST=['id'=>$variante['id']];
    if (Variantes::getById()['variante']['talla_variante']!=='M') throw new RuntimeException('La identidad histórica de la variante cambió');
    $_POST=['id'=>(int)$variante['id']];
    if (Variantes::deleteVariante()['status']!=='error') throw new RuntimeException('Se eliminó una variante con historial de inventario');
    $_POST=['id'=>$qaProducto];
    if (Productos::deleteProducto()['status']!=='error') throw new RuntimeException('Se eliminó un producto con movimientos históricos');
    $colorSku = $db->prepare('SELECT abreviatura_color FROM productos_colores WHERE id_color=?');
    $colorSku->execute([$colorId]);
    $esperado = Variantes::skuAutomatico($qaProducto,(string)$colorSku->fetchColumn(),'M','No aplica');
    if ($sku !== $esperado) throw new RuntimeException('SKU automático incorrecto');
    if (Variantes::store()['status']!=='error') throw new RuntimeException('Combinación duplicada aceptada');
    $_POST=['id_producto'=>$qaProducto,'id_color'=>$colorId,'talla'=>'L','corte'=>'No aplica','stock'=>'15','sku'=>$sku];
    $segundaVariante = Variantes::store();
    if ($segundaVariante['status']!=='success' || $segundaVariante['sku']===$sku) throw new RuntimeException('No se generó un SKU distinto al enviado por el cliente: '.json_encode($segundaVariante));
    $_POST['id']=$segundaVariante['id']; $_POST['sku']='MANUAL123'; $_POST['id_operacion_ajuste']=bin2hex(random_bytes(16));
    if (Variantes::updateVariante()['status']!=='success') throw new RuntimeException('No se editó variante');
    $_POST=['id'=>$segundaVariante['id']];
    if (Variantes::getById()['variante']['sku_variante']!==$segundaVariante['sku']) throw new RuntimeException('Se sobrescribió el SKU en la edición');
    $skuAnterior = 'QA-'.$sufijo;
    $db->prepare('UPDATE productos_variantes SET sku_variante=? WHERE id_variante=?')->execute([$skuAnterior,$variante['id']]);
    $_POST=['id'=>$variante['id'],'id_producto'=>$qaProducto,'id_color'=>$colorId,'talla'=>'M','corte'=>'No aplica','stock'=>'10','id_operacion_ajuste'=>bin2hex(random_bytes(16))];
    if (Variantes::updateVariante()['status']!=='success') throw new RuntimeException('No se editó una variante con SKU anterior sin enviar SKU');
    $_POST=['id'=>$variante['id']];
    if (Variantes::getById()['variante']['sku_variante']!==$skuAnterior) throw new RuntimeException('Se modificó un SKU anterior');
    $_POST=['id_producto'=>$qaProducto,'id_color'=>$colorId,'talla'=>'S','corte'=>'No aplica','stock'=>'0'];
    $varianteCero=Variantes::store();
    if ($varianteCero['status']!=='success') throw new RuntimeException('No se creó variante temporal con stock cero');
    $eventoCero=$db->prepare("SELECT COUNT(*) FROM inventario_eventos WHERE id_variante=? AND tipo_evento='entrada_inicial'");
    $eventoCero->execute([(int)$varianteCero['id']]);
    if ((int)$eventoCero->fetchColumn()!==0) throw new RuntimeException('La variante con stock cero generó un ingreso ficticio');
    $tokensAjuste = [bin2hex(random_bytes(16)),bin2hex(random_bytes(16)),bin2hex(random_bytes(16))];
    foreach ([[12,$tokensAjuste[0]],[10,$tokensAjuste[1]],[12,$tokensAjuste[2]]] as [$stockDestino,$tokenAjuste]) {
        $_POST=['id'=>$variante['id'],'id_producto'=>$qaProducto,'id_color'=>$colorId,'talla'=>'M','corte'=>'No aplica','stock'=>(string)$stockDestino,'id_operacion_ajuste'=>$tokenAjuste];
        if (Variantes::updateVariante()['status']!=='success') throw new RuntimeException('Falló una operación nueva de ajuste manual');
    }
    $stockCiclo=$db->prepare('SELECT stock_variante FROM productos_variantes WHERE id_variante=?');
    $stockCiclo->execute([(int)$variante['id']]);
    if ((int)$stockCiclo->fetchColumn()!==12) throw new RuntimeException('El ciclo de ajustes no dejó el saldo esperado');
    $idOperacionFinal='ajuste_manual:'.$tokensAjuste[2].':'.$variante['id'];
    $soportaOperacion=(int)$db->query("SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='inventario_eventos' AND column_name='id_operacion'")->fetchColumn()===1;
    if ($soportaOperacion) {
        $eventosCiclo=$db->prepare('SELECT COUNT(*) FROM inventario_eventos WHERE id_operacion IN (?,?,?)');
        $eventosCiclo->execute([
            'ajuste_manual:'.$tokensAjuste[0].':'.$variante['id'],
            'ajuste_manual:'.$tokensAjuste[1].':'.$variante['id'],
            $idOperacionFinal,
        ]);
        if ((int)$eventosCiclo->fetchColumn()!==3) throw new RuntimeException('El ciclo A→B→A→B no conservó tres operaciones distintas');
    }
    $_POST=['id'=>$variante['id'],'id_producto'=>$qaProducto,'id_color'=>$colorId,'talla'=>'M','corte'=>'No aplica','stock'=>'12','id_operacion_ajuste'=>$tokensAjuste[2]];
    if (Variantes::updateVariante()['status']!=='success') throw new RuntimeException('El reintento del ajuste no fue idempotente');
    $stockCiclo->execute([(int)$variante['id']]);
    if ((int)$stockCiclo->fetchColumn()!==12) throw new RuntimeException('El reintento duplicó el ajuste');
    if ($soportaOperacion) {
        $_POST=['id'=>$variante['id'],'id_producto'=>$qaProducto,'id_color'=>$colorId,'talla'=>'M','corte'=>'No aplica','stock'=>'13','id_operacion_ajuste'=>$tokensAjuste[2]];
        if (Variantes::updateVariante()['status']!=='error') throw new RuntimeException('Se aceptó reutilizar el token con parámetros distintos');
        $stockCiclo->execute([(int)$variante['id']]);
        if ((int)$stockCiclo->fetchColumn()!==12) throw new RuntimeException('El conflicto de token modificó el stock');
    }
    foreach (['-1','1.5','2147483648'] as $stockInvalido) {
        $_POST=['id_producto'=>$qaProducto,'id_color'=>$colorId,'talla'=>'S','corte'=>'No aplica','stock'=>$stockInvalido];
        if (Variantes::store()['status']!=='error') throw new RuntimeException('Se aceptó stock inválido');
    }
    $_POST=['id'=>$qaProducto];
    $detalle = Productos::getById();
    if ($detalle['producto']['codigo_producto']!==Productos::codigo($qaProducto)) throw new RuntimeException('Código del producto incorrecto');
    if ((int)$detalle['producto']['stock_total']!==27) throw new RuntimeException('Stock total incorrecto');
    $p=$detalle['producto']; $tokenTotal=bin2hex(random_bytes(16));
    $postAjusteTotal=['id'=>$qaProducto,'id_categoria'=>$p['id_categoria'],'nombre'=>$p['nombre_producto'],'url'=>$p['url_producto'],'descripcion'=>$p['descripcion_producto'],'precio'=>$p['precio_producto'],'estado'=>$p['estado_producto'],'stock_total'=>'30','id_operacion_ajuste'=>$tokenTotal];
    $_POST=$postAjusteTotal;
    if (Productos::updateProducto()['status']!=='success') throw new RuntimeException('No se pudo ajustar el stock total');
    $_POST=$postAjusteTotal;
    if (Productos::updateProducto()['status']!=='success') throw new RuntimeException('El reintento del ajuste total no fue idempotente');
    $detalle=Productos::getById();
    if ((int)$detalle['producto']['stock_total']!==30) throw new RuntimeException('El ajuste total repetido alteró el saldo');
    if ($soportaOperacion) {
        $_POST=$postAjusteTotal;
        $_POST['stock_total']='31';
        if (Productos::updateProducto()['status']!=='error') throw new RuntimeException('Se aceptó reutilizar el token de stock total con otro destino');
        $detalle=Productos::getById();
        if ((int)$detalle['producto']['stock_total']!==30) throw new RuntimeException('El conflicto del ajuste total modificó el stock');
    }
    if ($_POST['id'] && ($pedidoId=(int)$db->query('SELECT id_pedido FROM pedidos LIMIT 1')->fetchColumn())) {
        $_POST=['id'=>$pedidoId,'estado'=>'cancelado'];
        if (PedidosAdmin::cambiarEstado()['status']!=='error') throw new RuntimeException('Cancelación administrativa aceptada');
        $_POST=['id'=>$pedidoId,'estado'=>'entregado'];
        if (PedidosAdmin::cambiarEstado()['status']!=='error') throw new RuntimeException('Salto de estado aceptado');
    }
} finally {
    foreach ([$qaProducto, $qaSegundoProducto] as $productoTemporal) {
        if ($productoTemporal) {
            $db->prepare('DELETE e FROM inventario_eventos e JOIN productos_variantes v ON v.id_variante=e.id_variante WHERE v.id_producto=?')->execute([$productoTemporal]);
        }
    }
    if ($qaProducto) { $_POST=['id'=>$qaProducto]; $borrado=Productos::deleteProducto(); if ($borrado['status']!=='success') throw new RuntimeException('No se limpió producto QA'); }
    if ($qaSegundoProducto) { $_POST=['id'=>$qaSegundoProducto]; $borrado=Productos::deleteProducto(); if ($borrado['status']!=='success') throw new RuntimeException('No se limpió segundo producto QA'); }
}
$clienteId = (int)$db->query("SELECT u.id_usuario_sistema FROM sistema_usuarios u JOIN sistema_roles r ON r.id_rol=u.id_rol WHERE r.nombre_rol='Cliente' LIMIT 1")->fetchColumn();
if ($clienteId) {
    $cliente = new Usuario($clienteId);
    $cliente->setLogeado(true);
    $_SESSION['usuario'] = $cliente;
    if (Acl::allows('dashboard') || Acl::allows('productos')) throw new RuntimeException('Cliente con acceso administrativo');
}
echo "OK: consultas, catálogo, pedidos y ACL\n";
