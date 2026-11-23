<?php

namespace Develoweb\App\Model;

use PDO;

class Categorias
{
	private const SECCION = 'categorias';
	private static ?bool $columnaImagenDisponible = null;

	public static function get(): array
	{
		$con = Conexion::getInstance();
		$campoImagen = self::columnaImagenDisponible()
			? 'c.url_imagen_categoria'
			: 'NULL AS url_imagen_categoria';
		$sth = $con->query(
			"SELECT c.id_categoria, c.nombre_categoria, c.url_categoria, c.descripcion_categoria,
			        {$campoImagen}, c.estado_categoria,
			        (SELECT COUNT(*) FROM productos p WHERE p.id_categoria = c.id_categoria) AS total_productos
			 FROM categorias c
			 ORDER BY c.nombre_categoria ASC"
		);
		return $sth->fetchAll();
	}

	public static function getPublicas(): array
	{
		$con = Conexion::getInstance();
		$campoImagen = self::columnaImagenDisponible()
			? 'url_imagen_categoria'
			: 'NULL AS url_imagen_categoria';
		$sth = $con->query(
			"SELECT id_categoria, nombre_categoria, url_categoria, {$campoImagen}
			 FROM categorias
			 WHERE estado_categoria = 'activo'
			 ORDER BY nombre_categoria ASC"
		);
		$categorias = $sth->fetchAll();
		foreach ($categorias as &$categoria) {
			$categoria['url_imagen_categoria'] = self::urlImagenPublica($categoria['url_imagen_categoria']);
		}
		unset($categoria);
		return ['status' => 'success', 'categorias' => $categorias];
	}

	public static function getActivas(): array
	{
		$con = Conexion::getInstance();
		$sth = $con->query(
			"SELECT id_categoria, nombre_categoria FROM categorias
			 WHERE estado_categoria = 'activo' ORDER BY nombre_categoria ASC"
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
		$sth = $con->prepare('SELECT * FROM categorias WHERE id_categoria = :id');
		$sth->bindParam(':id', $id, PDO::PARAM_INT);
		$sth->execute();
		$row = $sth->fetch();
		if (!$row) {
			return ['status' => 'error', 'message' => 'Categoría no encontrada'];
		}
		$row['url_imagen_categoria_publica'] = self::urlImagenPublica($row['url_imagen_categoria'] ?? null);
		return ['status' => 'success', 'categoria' => $row];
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
		if (self::nombreEnUso($datos['nombre'], 0)) {
			return ['status' => 'error', 'message' => 'El nombre ya está en uso'];
		}

		$conImagen = self::columnaImagenDisponible();
		if (!$conImagen && self::imagenSeleccionada()) return self::migracionImagenRequerida();
		$imagen = $conImagen ? self::guardarImagen() : null;
		if (is_array($imagen)) return $imagen;

		$con = Conexion::getInstance();
		try {
			if ($conImagen) {
				$sth = $con->prepare(
					'INSERT INTO categorias (nombre_categoria, url_categoria, descripcion_categoria, url_imagen_categoria, estado_categoria)
					 VALUES (:nombre, :url, :descripcion, :imagen, :estado)'
				);
				$sth->execute([
					':nombre' => $datos['nombre'],
					':url' => $datos['url'],
					':descripcion' => $datos['descripcion'],
					':imagen' => $imagen,
					':estado' => $datos['estado'],
				]);
			} else {
				$sth = $con->prepare(
					'INSERT INTO categorias (nombre_categoria, url_categoria, descripcion_categoria, estado_categoria)
					 VALUES (:nombre, :url, :descripcion, :estado)'
				);
				$sth->execute([
					':nombre' => $datos['nombre'],
					':url' => $datos['url'],
					':descripcion' => $datos['descripcion'],
					':estado' => $datos['estado'],
				]);
			}
		} catch (\Throwable $e) {
			if (is_string($imagen) && $imagen !== '') self::borrarImagen($imagen);
			error_log('Kloset · no se pudo crear la categoría: ' . $e->getMessage());
			return ['status' => 'error', 'message' => 'No se pudo guardar la categoría'];
		}

		return [
			'status' => 'success',
			'message' => 'Categoría creada',
			'id' => (int) $con->lastInsertId(),
		];
	}

	public static function updateCategoria(): array
	{
		if ($error = Acl::guard(self::SECCION)) {
			return $error;
		}

		$id = (int) ($_POST['id'] ?? 0);
		if ($id <= 0) {
			return ['status' => 'error', 'message' => 'Categoría no válida'];
		}

		$datos = self::readInput();
		if (isset($datos['status'])) {
			return $datos;
		}
		if (self::urlEnUso($datos['url'], $id)) {
			return ['status' => 'error', 'message' => 'La URL ya está en uso'];
		}
		if (self::nombreEnUso($datos['nombre'], $id)) {
			return ['status' => 'error', 'message' => 'El nombre ya está en uso'];
		}

		$con = Conexion::getInstance();
		$conImagen = self::columnaImagenDisponible();
		if (!$conImagen && self::imagenSeleccionada()) return self::migracionImagenRequerida();
		$existe = $con->prepare(
			$conImagen
				? 'SELECT url_imagen_categoria FROM categorias WHERE id_categoria = ?'
				: 'SELECT NULL FROM categorias WHERE id_categoria = ?'
		);
		$existe->execute([$id]);
		$imagenAnterior = $existe->fetchColumn();
		if ($imagenAnterior === false) return ['status'=>'error', 'message'=>'Categoría no encontrada'];

		$imagenNueva = $conImagen ? self::guardarImagen() : null;
		if (is_array($imagenNueva)) return $imagenNueva;
		$imagen = $imagenNueva ?? $imagenAnterior;

		try {
			if ($conImagen) {
				$sth = $con->prepare(
					'UPDATE categorias SET nombre_categoria = :nombre, url_categoria = :url,
					 descripcion_categoria = :descripcion, url_imagen_categoria = :imagen, estado_categoria = :estado
					 WHERE id_categoria = :id'
				);
				$sth->execute([
					':nombre' => $datos['nombre'],
					':url' => $datos['url'],
					':descripcion' => $datos['descripcion'],
					':imagen' => $imagen,
					':estado' => $datos['estado'],
					':id' => $id,
				]);
			} else {
				$sth = $con->prepare(
					'UPDATE categorias SET nombre_categoria = :nombre, url_categoria = :url,
					 descripcion_categoria = :descripcion, estado_categoria = :estado WHERE id_categoria = :id'
				);
				$sth->execute([
					':nombre' => $datos['nombre'],
					':url' => $datos['url'],
					':descripcion' => $datos['descripcion'],
					':estado' => $datos['estado'],
					':id' => $id,
				]);
			}
		} catch (\Throwable $e) {
			if (is_string($imagenNueva) && $imagenNueva !== '') self::borrarImagen($imagenNueva);
			error_log('Kloset · no se pudo actualizar la categoría: ' . $e->getMessage());
			return ['status' => 'error', 'message' => 'No se pudo guardar la categoría'];
		}
		if (is_string($imagenNueva) && $imagenNueva !== '' && is_string($imagenAnterior)) {
			self::borrarImagen($imagenAnterior);
		}

		return ['status' => 'success', 'message' => 'Categoría actualizada', 'id' => $id];
	}

	public static function deleteCategoria(): array
	{
		if ($error = Acl::guard(self::SECCION)) {
			return $error;
		}

		$id = (int) ($_POST['id'] ?? 0);
		if ($id <= 0) {
			return ['status' => 'error', 'message' => 'Categoría no válida'];
		}

		// productos.id_categoria es ON DELETE SET NULL: los productos de esta
		// categoría se conservan, solo quedan sin categoría asignada.
		$con = Conexion::getInstance();
		$sth = $con->prepare(
			self::columnaImagenDisponible()
				? 'SELECT url_imagen_categoria FROM categorias WHERE id_categoria = :id'
				: 'SELECT NULL FROM categorias WHERE id_categoria = :id'
		);
		$sth->execute([':id' => $id]);
		$imagen = $sth->fetchColumn();
		if ($imagen === false) return ['status'=>'error','message'=>'Categoría no encontrada'];

		$sth = $con->prepare('DELETE FROM categorias WHERE id_categoria = :id');
		$sth->execute([':id' => $id]);
		if ($sth->rowCount() === 0) return ['status'=>'error', 'message'=>'Categoría no encontrada'];
		if (is_string($imagen) && $imagen !== '') self::borrarImagen($imagen);

		return ['status' => 'success', 'message' => 'Categoría eliminada'];
	}

	private static function guardarImagen(): array|string|null
	{
		$archivo = $_FILES['imagen_categoria'] ?? null;
		if (!$archivo || ($archivo['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_NO_FILE) return null;
		if (($archivo['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK
			|| ($archivo['size'] ?? 0) < 1
			|| $archivo['size'] > 10 * 1024 * 1024
			|| !is_uploaded_file($archivo['tmp_name'] ?? '')) {
			return ['status' => 'error', 'message' => 'La imagen debe pesar menos de 10 MB'];
		}

		$tipos = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp'];
		$mime = (new \finfo(FILEINFO_MIME_TYPE))->file($archivo['tmp_name']);
		if (!isset($tipos[$mime]) || !@getimagesize($archivo['tmp_name'])) {
			return ['status' => 'error', 'message' => 'Usa una imagen JPEG, PNG o WebP válida'];
		}

		$directorio = PUBLIC_ROOT_HOST . 'imgs/categorias/';
		if (!is_dir($directorio) && !mkdir($directorio, 0755, true) && !is_dir($directorio)) {
			return ['status' => 'error', 'message' => 'No se pudo preparar el almacenamiento de imágenes'];
		}
		$nombre = bin2hex(random_bytes(16)) . '.' . $tipos[$mime];
		if (!move_uploaded_file($archivo['tmp_name'], $directorio . $nombre)) {
			return ['status' => 'error', 'message' => 'No se pudo guardar la imagen'];
		}
		return $nombre;
	}

	private static function columnaImagenDisponible(): bool
	{
		if (self::$columnaImagenDisponible === null) {
			$sth = Conexion::getInstance()->query(
				"SELECT COUNT(*) FROM information_schema.columns
				 WHERE table_schema = DATABASE()
				   AND table_name = 'categorias'
				   AND column_name = 'url_imagen_categoria'"
			);
			self::$columnaImagenDisponible = (int) $sth->fetchColumn() > 0;
		}
		return self::$columnaImagenDisponible;
	}

	private static function imagenSeleccionada(): bool
	{
		return isset($_FILES['imagen_categoria'])
			&& ($_FILES['imagen_categoria']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_NO_FILE;
	}

	private static function migracionImagenRequerida(): array
	{
		return [
			'status' => 'error',
			'message' => 'Para guardar imágenes de categorías, primero debe aplicarse la migración de imágenes de categoría.',
		];
	}

	private static function urlImagenPublica(?string $archivo): ?string
	{
		if (!$archivo) return null;
		$nombre = basename($archivo);
		if (!is_file(PUBLIC_ROOT_HOST . 'imgs/categorias/' . $nombre)) return null;
		return IMGS . 'categorias/' . rawurlencode($nombre);
	}

	private static function borrarImagen(string $archivo): void
	{
		$ruta = PUBLIC_ROOT_HOST . 'imgs/categorias/' . basename($archivo);
		if (is_file($ruta) && !unlink($ruta)) {
			error_log('Kloset · no se pudo retirar una imagen anterior de categoría');
		}
	}

	private static function readInput(): array
	{
		$nombre = trim((string) ($_POST['nombre'] ?? ''));
		$url = '';
		$descripcion = trim((string) ($_POST['descripcion'] ?? ''));
		$estado = ($_POST['estado'] ?? 'activo') === 'inactivo' ? 'inactivo' : 'activo';

		if ($nombre === '') {
			return ['status' => 'error', 'message' => 'El nombre es obligatorio'];
		}
		$url = \url_friend($nombre);
		if (mb_strlen($nombre) > 100 || mb_strlen($url) > 150) return ['status'=>'error', 'message'=>'Nombre o URL demasiado largos'];
		if ($url === '') {
			return ['status' => 'error', 'message' => 'La URL no es válida'];
		}

		return [
			'nombre' => $nombre,
			'url' => $url,
			'descripcion' => $descripcion,
			'estado' => $estado,
		];
	}

	private static function urlEnUso(string $url, int $id): bool
	{
		$con = Conexion::getInstance();
		$sth = $con->prepare('SELECT COUNT(*) FROM categorias WHERE url_categoria = :url AND id_categoria <> :id');
		$sth->execute([':url' => $url, ':id' => $id]);
		return (int) $sth->fetchColumn() > 0;
	}

	private static function nombreEnUso(string $nombre, int $id): bool
	{
		$con = Conexion::getInstance();
		$sth = $con->prepare('SELECT COUNT(*) FROM categorias WHERE nombre_categoria = :nombre AND id_categoria <> :id');
		$sth->execute([':nombre' => $nombre, ':id' => $id]);
		return (int) $sth->fetchColumn() > 0;
	}
}
