-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: kloset_bd
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `avatares_3d`
--

DROP TABLE IF EXISTS `avatares_3d`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `avatares_3d` (
  `id_avatar_3d` int(11) NOT NULL AUTO_INCREMENT,
  `id_usuario_sistema` int(11) NOT NULL,
  `url_modelo_base_avatar_3d` varchar(500) DEFAULT NULL,
  `parametros_avatar_3d` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`parametros_avatar_3d`)),
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_avatar_3d`),
  UNIQUE KEY `uq_usuario_avatar_3d` (`id_usuario_sistema`),
  CONSTRAINT `fk_avatar_3d_usuario` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `avatares_3d`
--

LOCK TABLES `avatares_3d` WRITE;
/*!40000 ALTER TABLE `avatares_3d` DISABLE KEYS */;
INSERT INTO `avatares_3d` VALUES (1,2,'avatar_base_v3.glb','{\"genero\":\"femenino\",\"corte\":\"Slim\",\"estatura\":165,\"pecho\":90,\"cintura\":72,\"cadera\":95}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(2,3,'avatar_base_v3.glb','{\"genero\":\"masculino\",\"corte\":\"Regular\",\"estatura\":178,\"pecho\":102,\"cintura\":86,\"cadera\":101}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(3,4,'avatar_base_v3.glb','{\"genero\":\"femenino\",\"corte\":\"Slim\",\"estatura\":162,\"pecho\":86,\"cintura\":68,\"cadera\":91}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(4,5,'avatar_base_v3.glb','{\"genero\":\"masculino\",\"corte\":\"Regular\",\"estatura\":182,\"pecho\":108,\"cintura\":92,\"cadera\":106}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(5,6,'avatar_base_v3.glb','{\"genero\":\"femenino\",\"corte\":\"Regular\",\"estatura\":168,\"pecho\":94,\"cintura\":76,\"cadera\":98}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(6,7,'avatar_base_v3.glb','{\"genero\":\"masculino\",\"corte\":\"Regular\",\"estatura\":175,\"pecho\":100,\"cintura\":85,\"cadera\":100}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(7,8,'avatar_base_v3.glb','{\"genero\":\"femenino\",\"corte\":\"Regular\",\"estatura\":160,\"pecho\":92,\"cintura\":75,\"cadera\":97}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(8,9,'avatar_base_v3.glb','{\"genero\":\"masculino\",\"corte\":\"Oversize\",\"estatura\":185,\"pecho\":115,\"cintura\":99,\"cadera\":112}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(9,10,'avatar_base_v3.glb','{\"genero\":\"femenino\",\"corte\":\"Slim\",\"estatura\":166,\"pecho\":89,\"cintura\":71,\"cadera\":94}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(10,11,'avatar_base_v3.glb','{\"genero\":\"masculino\",\"corte\":\"Regular\",\"estatura\":173,\"pecho\":98,\"cintura\":83,\"cadera\":99}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(11,12,'avatar_base_v3.glb','{\"genero\":\"masculino\",\"corte\":\"Slim\",\"estatura\":160,\"pecho\":102,\"cintura\":75,\"cadera\":83}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(12,13,'avatar_base_v3.glb','{\"genero\":\"femenino\",\"corte\":\"Regular\",\"estatura\":164,\"pecho\":91,\"cintura\":73,\"cadera\":96}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(13,14,'avatar_base_v3.glb','{\"genero\":\"masculino\",\"corte\":\"Slim\",\"estatura\":180,\"pecho\":106,\"cintura\":89,\"cadera\":104}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(14,15,'avatar_base_v3.glb','{\"genero\":\"femenino\",\"corte\":\"Oversize\",\"estatura\":170,\"pecho\":96,\"cintura\":78,\"cadera\":101}','2026-11-29 19:31:42','2026-11-29 19:31:42'),(15,16,'avatar_base_v3.glb','{\"genero\":\"masculino\",\"corte\":\"Regular\",\"estatura\":176,\"pecho\":101,\"cintura\":84,\"cadera\":100}','2026-11-29 19:31:42','2026-11-29 19:31:42');
/*!40000 ALTER TABLE `avatares_3d` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cambios_postventa`
--

DROP TABLE IF EXISTS `cambios_postventa`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cambios_postventa` (
  `id_cambio_postventa` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_solicitud_postventa` int(10) unsigned NOT NULL,
  `id_item_postventa` int(10) unsigned NOT NULL,
  `id_variante_original` int(11) NOT NULL,
  `id_variante_reemplazo` int(11) NOT NULL,
  `cantidad` int(10) unsigned NOT NULL,
  `codigo_confirmacion_hash` varchar(255) DEFAULT NULL,
  `codigo_confirmacion_cifrado` text DEFAULT NULL,
  `codigo_confirmacion_intentos` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `codigo_confirmacion_usado_en` datetime DEFAULT NULL,
  `estado_cambio` enum('aprobado','en_proceso','completado') NOT NULL DEFAULT 'aprobado',
  `fecha_preparacion` datetime DEFAULT NULL,
  `fecha_reparto` datetime DEFAULT NULL,
  `fecha_completado` datetime DEFAULT NULL,
  PRIMARY KEY (`id_cambio_postventa`),
  UNIQUE KEY `uq_cambio_item` (`id_item_postventa`),
  KEY `fk_cambio_postventa_solicitud` (`id_solicitud_postventa`),
  KEY `fk_cambio_postventa_original` (`id_variante_original`),
  KEY `fk_cambio_postventa_reemplazo` (`id_variante_reemplazo`),
  CONSTRAINT `fk_cambio_postventa_item` FOREIGN KEY (`id_item_postventa`) REFERENCES `solicitudes_postventa_items` (`id_item_postventa`),
  CONSTRAINT `fk_cambio_postventa_original` FOREIGN KEY (`id_variante_original`) REFERENCES `productos_variantes` (`id_variante`),
  CONSTRAINT `fk_cambio_postventa_reemplazo` FOREIGN KEY (`id_variante_reemplazo`) REFERENCES `productos_variantes` (`id_variante`),
  CONSTRAINT `fk_cambio_postventa_solicitud` FOREIGN KEY (`id_solicitud_postventa`) REFERENCES `solicitudes_postventa` (`id_solicitud_postventa`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cambios_postventa`
--

LOCK TABLES `cambios_postventa` WRITE;
/*!40000 ALTER TABLE `cambios_postventa` DISABLE KEYS */;
INSERT INTO `cambios_postventa` VALUES (1,3,3,320,320,1,'$2y$10$8eauHKaZ2o0BudwSBIIIYOkQt6foV0k7TSVxmOITYPCahBca/EisS','hRIkw/gqzDWdMDMWaPiwl06WNV8OmWpVTphuwKriT0OsR6Bt',0,NULL,'en_proceso','2026-11-26 15:15:00','2026-11-26 18:15:00',NULL),(2,4,4,284,284,1,'$2y$10$j.ggvDrSo6hNXtIprC/.7el2RhgA6kGAyTmYcc3ij6i/Hh8.C4QYO','FBsPTIu6l5VlTqmlgKS7nAt7IxXV3jzGOqYwgXXmd+hYBkTt',0,NULL,'completado','2026-11-15 14:30:00','2026-11-15 18:30:00','2026-11-16 05:30:00');
/*!40000 ALTER TABLE `cambios_postventa` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `carritos`
--

DROP TABLE IF EXISTS `carritos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `carritos` (
  `id_carrito` int(11) NOT NULL AUTO_INCREMENT,
  `id_usuario_sistema` int(11) NOT NULL,
  `estado_carrito` enum('activo','convertido') NOT NULL DEFAULT 'activo',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_carrito`),
  UNIQUE KEY `uq_usuario_carrito` (`id_usuario_sistema`),
  CONSTRAINT `fk_carrito_usuario` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `carritos`
--

LOCK TABLES `carritos` WRITE;
/*!40000 ALTER TABLE `carritos` DISABLE KEYS */;
/*!40000 ALTER TABLE `carritos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `carritos_items`
--

DROP TABLE IF EXISTS `carritos_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `carritos_items` (
  `id_carrito_item` int(11) NOT NULL AUTO_INCREMENT,
  `id_carrito` int(11) NOT NULL,
  `id_variante` int(11) NOT NULL,
  `cantidad_carrito_item` int(11) NOT NULL DEFAULT 1,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_carrito_item`),
  UNIQUE KEY `uq_carrito_variante` (`id_carrito`,`id_variante`),
  KEY `idx_carrito_item_carrito` (`id_carrito`),
  KEY `fk_carrito_item_variante` (`id_variante`),
  CONSTRAINT `fk_carrito_item_carrito` FOREIGN KEY (`id_carrito`) REFERENCES `carritos` (`id_carrito`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_carrito_item_variante` FOREIGN KEY (`id_variante`) REFERENCES `productos_variantes` (`id_variante`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `carritos_items`
--

LOCK TABLES `carritos_items` WRITE;
/*!40000 ALTER TABLE `carritos_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `carritos_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categorias`
--

DROP TABLE IF EXISTS `categorias`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `categorias` (
  `id_categoria` int(11) NOT NULL AUTO_INCREMENT,
  `nombre_categoria` varchar(80) NOT NULL,
  `url_categoria` varchar(120) NOT NULL,
  `descripcion_categoria` text DEFAULT NULL,
  `url_imagen_categoria` varchar(255) DEFAULT NULL,
  `estado_categoria` enum('activo','inactivo') NOT NULL DEFAULT 'activo',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_categoria`),
  UNIQUE KEY `uq_nombre_categoria` (`nombre_categoria`),
  UNIQUE KEY `uq_url_categoria` (`url_categoria`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categorias`
--

LOCK TABLES `categorias` WRITE;
/*!40000 ALTER TABLE `categorias` DISABLE KEYS */;
INSERT INTO `categorias` VALUES (1,'Camisetas','camisetas','Camisetas deportivas técnicas y transpirables para entrenamiento de alta intensidad y running.','cat-camisetas.jpg','activo','2026-11-29 19:31:42','2026-11-29 19:31:42'),(2,'Shorts','shorts','Shorts deportivos ligeros para running, gimnasio, básquet y actividades funcionales.','cat-shorts.jpg','activo','2026-11-29 19:31:42','2026-11-29 19:31:42'),(3,'Pantalones','pantalones','Pantalones y joggers deportivos de secado rápido para entrenamiento y uso urbano.','cat-pantalones.jpg','activo','2026-11-29 19:31:42','2026-11-29 19:31:42'),(4,'Polos','polos','Polos deportivos y urbanos en tejido piqué y fibras técnicas para entrenamiento y uso diario.','cat-polos.jpg','activo','2026-11-29 19:31:42','2026-11-29 19:31:42'),(5,'Casacas','casacas','Casacas deportivas, cortavientos impermeables y chaquetas térmicas para todo clima.','cat-casacas.jpg','activo','2026-11-29 19:31:42','2026-11-29 19:31:42');
/*!40000 ALTER TABLE `categorias` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `codigos_verificacion`
--

DROP TABLE IF EXISTS `codigos_verificacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `codigos_verificacion` (
  `id_codigo_verificacion` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `tipo_codigo` enum('recuperacion','registro') NOT NULL,
  `id_usuario_sistema` int(11) DEFAULT NULL,
  `nombre_registro` varchar(120) DEFAULT NULL,
  `correo_codigo` varchar(150) NOT NULL,
  `contrasena_hash` varchar(255) DEFAULT NULL,
  `codigo_hash` varchar(255) NOT NULL,
  `expira_en` datetime NOT NULL,
  `intentos` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `solicitado_en` datetime NOT NULL DEFAULT current_timestamp(),
  `usado_en` datetime DEFAULT NULL,
  PRIMARY KEY (`id_codigo_verificacion`),
  UNIQUE KEY `uq_codigo_tipo_correo` (`tipo_codigo`,`correo_codigo`),
  KEY `idx_codigo_usuario` (`id_usuario_sistema`,`tipo_codigo`,`solicitado_en`),
  CONSTRAINT `fk_codigo_usuario` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `codigos_verificacion`
--

LOCK TABLES `codigos_verificacion` WRITE;
/*!40000 ALTER TABLE `codigos_verificacion` DISABLE KEYS */;
/*!40000 ALTER TABLE `codigos_verificacion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `contactos`
--

DROP TABLE IF EXISTS `contactos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `contactos` (
  `id_contacto` int(11) NOT NULL AUTO_INCREMENT,
  `tema_contacto` enum('talla','pedido','otro') NOT NULL,
  `nombre_contacto` varchar(120) NOT NULL,
  `correo_contacto` varchar(150) NOT NULL,
  `telefono_contacto` varchar(30) DEFAULT NULL,
  `mensaje_contacto` text NOT NULL,
  `respuesta_contacto` text DEFAULT NULL,
  `fecha_respuesta` datetime DEFAULT NULL,
  `estado_contacto` enum('pendiente','atendida') NOT NULL DEFAULT 'pendiente',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_contacto`),
  KEY `idx_contactos_fecha` (`fecha_creacion`),
  KEY `idx_contactos_correo` (`correo_contacto`),
  KEY `idx_contactos_estado_fecha` (`estado_contacto`,`fecha_creacion`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `contactos`
--

LOCK TABLES `contactos` WRITE;
/*!40000 ALTER TABLE `contactos` DISABLE KEYS */;
INSERT INTO `contactos` VALUES (1,'talla','Andrea Salazar','andrea.salazar@clientes.kloset.test','987110201','¿Cómo puedo comparar mis medidas de pecho y cintura con los nuevos polos en el probador 3D?',NULL,NULL,'pendiente','2026-11-26 11:20:00'),(2,'pedido','Bruno Paredes','bruno.paredes@clientes.kloset.test','987110202','Quisiera confirmar si mi casaca cortavientos ya fue entregada al operador logístico.','Tu pedido ya fue despachado con Olva Courier y se encuentra en tránsito.','2026-10-18 12:00:00','atendida','2026-10-17 13:10:00'),(3,'otro','Camila Rojas','camila.rojas@clientes.kloset.test','987110203','¿Las casacas impermeables requieren algún cuidado especial al lavarlas?','Se recomienda lavado en ciclo suave con agua fría y secado a la sombra sin suavizante.','2026-10-26 10:30:00','atendida','2026-10-25 10:05:00'),(4,'pedido','Daniel Huamán','daniel.huaman@clientes.kloset.test','987110204','¿Puedo agregar una referencia adicional a mi dirección de San Miguel?',NULL,NULL,'pendiente','2026-11-27 15:00:00'),(5,'talla','Fernanda Castillo','fernanda.castillo@clientes.kloset.test','987110205','Estoy entre talla S y M para la Casaca Hoodie Base Loop. ¿Qué corte me recomiendan?','La Casaca Hoodie Base Loop es de corte Oversize; si buscas caída relajada sin exceso de largo, tu talla S es ideal.','2026-10-30 09:00:00','atendida','2026-10-29 09:15:00'),(6,'pedido','Gabriel Torres','gabriel.torres@clientes.kloset.test','987110206','Quisiera saber dónde encuentro mi código de 8 dígitos para recibir el pedido.','El código de entrega aparece en la sección Pedidos de tu cuenta apenas el estado pasa a En reparto.','2026-10-28 18:00:00','atendida','2026-10-28 11:45:00'),(7,'otro','Valeria Quispe','valeria.quispe@clientes.kloset.test','987110213','¿Los polos de la línea Piqué Club Match mantienen el corte tras el lavado?','Sí, cuentan con preencogido técnico para conservar sus medidas de pecho y largo.','2026-11-12 16:20:00','atendida','2026-11-12 10:15:00'),(8,'talla','Sebastián Navarro','sebastian.navarro@clientes.kloset.test','987110214','Mido 180 cm y tengo 106 cm de pecho. ¿En polos me conviene corte Slim o Regular?',NULL,NULL,'pendiente','2026-11-28 10:20:00'),(9,'pedido','Renata Chávez','renata.chavez@clientes.kloset.test','987110215','¿Realizan entregas los sábados en el distrito de Surquillo?','Sí, nuestro reparto en Lima Metropolitana opera de lunes a sábado de 9:00 a 19:00.','2026-11-16 11:00:00','atendida','2026-11-15 19:10:00'),(10,'otro','Ximena Espinoza','ximena.espinoza@clientes.kloset.test','987110217','¿Tienen cobertura de envío gratuito para Bellavista y La Perla en el Callao?',NULL,NULL,'pendiente','2026-11-28 14:10:00');
/*!40000 ALTER TABLE `contactos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `direcciones_envio_clientes`
--

DROP TABLE IF EXISTS `direcciones_envio_clientes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `direcciones_envio_clientes` (
  `id_direccion_envio` int(11) NOT NULL AUTO_INCREMENT,
  `id_usuario_sistema` int(11) NOT NULL,
  `nombre_direccion_cliente` varchar(80) NOT NULL DEFAULT 'Dirección',
  `tipo_direccion_cliente` varchar(30) NOT NULL DEFAULT 'Casa',
  `direccion_envio_cliente` varchar(255) NOT NULL,
  `ciudad_envio_cliente` varchar(100) NOT NULL,
  `departamento_envio_cliente` varchar(80) NOT NULL DEFAULT 'Lima Metropolitana',
  `referencia_envio_cliente` varchar(255) DEFAULT NULL,
  `telefono_envio_cliente` varchar(30) DEFAULT NULL,
  `predeterminada_envio_cliente` tinyint(1) NOT NULL DEFAULT 0,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `activa_envio_cliente` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id_direccion_envio`),
  KEY `idx_direccion_usuario` (`id_usuario_sistema`),
  CONSTRAINT `fk_direccion_envio_usuario` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `direcciones_envio_clientes`
--

LOCK TABLES `direcciones_envio_clientes` WRITE;
/*!40000 ALTER TABLE `direcciones_envio_clientes` DISABLE KEYS */;
INSERT INTO `direcciones_envio_clientes` VALUES (1,2,'Casa','Casa','Av. Arequipa 1234, Dpto 402','Miraflores','Lima Metropolitana','Frente al Parque Kennedy','987110201',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(2,3,'Casa','Casa','Av. Caminos del Inca 780','Santiago de Surco','Lima Metropolitana','A dos cuadras de Plaza Vea','987110202',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(3,4,'Casa','Casa','Calle Los Cedros 231','San Borja','Lima Metropolitana','Casa blanca de dos pisos','987110203',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(4,5,'Departamento','Casa','Av. La Marina 1540, Torre B','San Miguel','Lima Metropolitana','Al costado de Plaza San Miguel','987110204',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(5,6,'Casa','Casa','Jr. Risso 287','Lince','Lima Metropolitana','A media cuadra de Av. Petit Thouars','987110205',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(6,7,'Casa','Casa','Av. Brasil 1320, Int 501','Jesús María','Lima Metropolitana','Edificio frente a farmacia Inkafarma','987110206',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(7,8,'Casa','Casa','Av. Las Palmeras 405','Los Olivos','Lima Metropolitana','A una cuadra de la Municipalidad','987110207',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(8,9,'Casa','Casa','Av. Javier Prado Este 6420','La Molina','Lima Metropolitana','Condominio Las Lomas, puerta principal','987110208',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(9,10,'Estudio','Oficina','Calle General Borgoño 315','Barranco','Lima Metropolitana','A una cuadra del Puente de los Suspiros','987110209',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(10,11,'Casa','Casa','Av. Sucre 850, Int 302','Pueblo Libre','Lima Metropolitana','Cerca al Museo Larco','987110210',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(11,12,'Entrega','Casa','Calle Los Paujiles 123','Santa Anita','Lima Metropolitana','Al frente de la tienda Tambo','912456789',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(12,13,'Casa','Casa','Av. Conquistadores 610','San Isidro','Lima Metropolitana','Edificio empresarial, recepción','987110213',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(13,14,'Casa','Casa','Jr. Bolognesi 412','Magdalena del Mar','Lima Metropolitana','A dos cuadras de la Plaza Tupac Amaru','987110214',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(14,15,'Casa','Casa','Av. Principal 890, Dpto 603','Surquillo','Lima Metropolitana','Cerca al límite con San Borja','987110215',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(15,16,'Casa','Casa','Av. Defensores del Morro 1120','Chorrillos','Lima Metropolitana','Condominio Costa Sur','987110216',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(16,17,'Casa','Casa','Av. Sáenz Peña 540','Callao','Provincia Constitucional del Callao','Frente al Banco de la Nación','987110217',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1),(17,18,'Casa','Casa','Av. La Paz 1430','La Perla','Provincia Constitucional del Callao','Altura del Óvalo Saloom','987110218',1,'2026-11-29 19:31:42','2026-11-29 19:31:42',1);
/*!40000 ALTER TABLE `direcciones_envio_clientes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `favoritos_clientes`
--

DROP TABLE IF EXISTS `favoritos_clientes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `favoritos_clientes` (
  `id_usuario_sistema` int(11) NOT NULL,
  `id_producto` int(11) NOT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_usuario_sistema`,`id_producto`),
  KEY `idx_favoritos_producto` (`id_producto`),
  CONSTRAINT `fk_favoritos_producto` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`) ON DELETE CASCADE,
  CONSTRAINT `fk_favoritos_usuario` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `favoritos_clientes`
--

LOCK TABLES `favoritos_clientes` WRITE;
/*!40000 ALTER TABLE `favoritos_clientes` DISABLE KEYS */;
INSERT INTO `favoritos_clientes` VALUES (2,25,'2026-11-29 19:31:45'),(2,33,'2026-11-29 19:31:45'),(3,37,'2026-11-29 19:31:45'),(4,26,'2026-11-29 19:31:45'),(5,24,'2026-11-29 19:31:45'),(6,36,'2026-11-29 19:31:45'),(9,28,'2026-11-29 19:31:45'),(10,34,'2026-11-29 19:31:45'),(12,3,'2026-11-29 19:31:45'),(12,29,'2026-11-29 19:31:45'),(13,35,'2026-11-29 19:31:45'),(14,31,'2026-11-29 19:31:45'),(15,39,'2026-11-29 19:31:45');
/*!40000 ALTER TABLE `favoritos_clientes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `historial_estados_pedidos`
--

DROP TABLE IF EXISTS `historial_estados_pedidos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `historial_estados_pedidos` (
  `id_historial_estado_pedido` int(11) NOT NULL AUTO_INCREMENT,
  `id_pedido` int(11) NOT NULL,
  `id_usuario_sistema` int(11) DEFAULT NULL,
  `estado_anterior_historial` varchar(30) DEFAULT NULL,
  `estado_historial_estado_pedido` varchar(30) NOT NULL,
  `origen_historial_estado_pedido` varchar(30) DEFAULT NULL,
  `id_solicitud_postventa` int(10) unsigned DEFAULT NULL,
  `comentario_historial_estado_pedido` varchar(255) DEFAULT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_historial_estado_pedido`),
  KEY `idx_historial_pedido` (`id_pedido`),
  KEY `fk_historial_usuario_admin` (`id_usuario_sistema`),
  CONSTRAINT `fk_historial_pedido` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id_pedido`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_historial_usuario_admin` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=97 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `historial_estados_pedidos`
--

LOCK TABLES `historial_estados_pedidos` WRITE;
/*!40000 ALTER TABLE `historial_estados_pedidos` DISABLE KEYS */;
INSERT INTO `historial_estados_pedidos` VALUES (1,1,2,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-10-14 10:20:00'),(2,1,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-10-14 14:20:00'),(3,1,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-10-14 20:20:00'),(4,1,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-10-15 02:20:00'),(5,1,1,'en_reparto','entregado','ADMIN',NULL,'Entrega confirmada con código de recepción.','2026-10-15 08:20:00'),(6,2,3,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-10-16 12:15:00'),(7,2,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-10-16 16:15:00'),(8,2,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-10-16 22:15:00'),(9,2,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-10-17 04:15:00'),(10,2,1,'en_reparto','entregado','ADMIN',NULL,'Entrega confirmada con código de recepción.','2026-10-17 10:15:00'),(11,3,4,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-10-19 09:40:00'),(12,3,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-10-19 13:40:00'),(13,3,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-10-19 19:40:00'),(14,3,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-10-20 01:40:00'),(15,3,1,'en_reparto','entregado','ADMIN',NULL,'Entrega confirmada con código de recepción.','2026-10-20 07:40:00'),(16,4,5,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-10-22 15:10:00'),(17,4,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-10-22 19:10:00'),(18,4,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-10-23 01:10:00'),(19,4,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-10-23 07:10:00'),(20,4,1,'en_reparto','entregado','ADMIN',NULL,'Entrega confirmada con código de recepción.','2026-10-23 13:10:00'),(21,5,6,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-10-25 11:30:00'),(22,5,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-10-25 15:30:00'),(23,5,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-10-25 21:30:00'),(24,5,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-10-26 03:30:00'),(25,5,1,'en_reparto','entregado','ADMIN',NULL,'Entrega confirmada con código de recepción.','2026-10-26 09:30:00'),(26,6,7,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-10-27 16:45:00'),(27,6,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-10-27 20:45:00'),(28,6,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-10-28 02:45:00'),(29,6,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-10-28 08:45:00'),(30,6,1,'en_reparto','entregado','ADMIN',NULL,'Entrega confirmada con código de recepción.','2026-10-28 14:45:00'),(31,7,8,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-10-29 11:05:00'),(32,7,1,'pagado','cancelado','ADMIN',NULL,'Pedido cancelado y pago reembolsado en el simulador.','2026-10-29 14:05:00'),(33,8,9,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-02 13:25:00'),(34,8,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-02 17:25:00'),(35,8,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-11-02 23:25:00'),(36,8,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-11-03 05:25:00'),(37,8,1,'en_reparto','entregado','ADMIN',NULL,'Entrega confirmada con código de recepción.','2026-11-03 11:25:00'),(38,9,10,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-04 18:10:00'),(39,9,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-04 22:10:00'),(40,9,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-11-05 04:10:00'),(41,9,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-11-05 10:10:00'),(42,9,1,'en_reparto','entregado','ADMIN',NULL,'Entrega confirmada con código de recepción.','2026-11-05 16:10:00'),(43,10,11,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-06 09:30:00'),(44,10,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-06 13:30:00'),(45,10,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-11-06 19:30:00'),(46,10,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-11-07 01:30:00'),(47,10,1,'en_reparto','entregado','ADMIN',NULL,'Entrega confirmada con código de recepción.','2026-11-07 07:30:00'),(48,11,12,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-08 10:15:00'),(49,11,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-08 14:15:00'),(50,11,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-11-08 20:15:00'),(51,11,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-11-09 02:15:00'),(52,11,1,'en_reparto','entregado','ADMIN',NULL,'Entrega confirmada con código de recepción.','2026-11-09 08:15:00'),(53,12,13,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-10 14:20:00'),(54,12,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-10 18:20:00'),(55,12,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-11-11 00:20:00'),(56,12,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-11-11 06:20:00'),(57,12,1,'en_reparto','entregado','ADMIN',NULL,'Entrega confirmada con código de recepción.','2026-11-11 12:20:00'),(58,13,14,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-12 11:40:00'),(59,13,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-12 15:40:00'),(60,13,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-11-12 21:40:00'),(61,13,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-11-13 03:40:00'),(62,13,1,'en_reparto','reembolsado','POSTVENTA',NULL,'Cierre automático por reembolso total confirmado en postventa.','2026-11-13 13:40:00'),(63,14,15,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-14 16:05:00'),(64,14,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-14 20:05:00'),(65,14,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-11-15 02:05:00'),(66,14,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-11-15 08:05:00'),(67,14,1,'en_reparto','entregado','ADMIN',NULL,'Entrega confirmada con código de recepción.','2026-11-15 14:05:00'),(68,15,16,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-16 12:30:00'),(69,15,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-16 16:30:00'),(70,15,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-11-16 22:30:00'),(71,15,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-11-17 04:30:00'),(72,15,1,'en_reparto','reembolsado','POSTVENTA',NULL,'Cierre automático por reembolso total confirmado en postventa.','2026-11-17 14:30:00'),(73,16,17,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-19 10:50:00'),(74,16,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-19 14:50:00'),(75,16,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-11-19 20:50:00'),(76,16,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-11-20 02:50:00'),(77,17,18,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-21 15:15:00'),(78,17,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-21 19:15:00'),(79,17,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-11-22 01:15:00'),(80,17,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-11-22 07:15:00'),(81,18,2,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-23 09:40:00'),(82,18,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-23 13:40:00'),(83,18,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-11-23 19:40:00'),(84,18,1,'enviado','en_reparto','ADMIN',NULL,'Pedido en ruta de entrega.','2026-11-24 01:40:00'),(85,19,4,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-24 14:10:00'),(86,19,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-24 18:10:00'),(87,19,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-11-25 00:10:00'),(88,20,6,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-25 11:25:00'),(89,20,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-25 15:25:00'),(90,20,1,'en_preparacion','enviado','ADMIN',NULL,'Pedido entregado al operador logístico.','2026-11-25 21:25:00'),(91,21,12,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-26 17:00:00'),(92,21,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-26 21:00:00'),(93,22,13,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-27 10:30:00'),(94,22,1,'pagado','en_preparacion','ADMIN',NULL,'Pedido enviado al área de preparación.','2026-11-27 14:30:00'),(95,23,14,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-28 12:45:00'),(96,24,15,NULL,'pagado','CLIENTE',NULL,'Pago aprobado por la pasarela (simulador)','2026-11-28 16:20:00');
/*!40000 ALTER TABLE `historial_estados_pedidos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `historial_solicitudes_postventa`
--

DROP TABLE IF EXISTS `historial_solicitudes_postventa`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `historial_solicitudes_postventa` (
  `id_historial_postventa` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_solicitud_postventa` int(10) unsigned NOT NULL,
  `id_usuario_sistema` int(11) DEFAULT NULL,
  `estado_anterior` varchar(30) DEFAULT NULL,
  `estado_nuevo` varchar(30) NOT NULL,
  `comentario` text DEFAULT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_historial_postventa`),
  KEY `idx_historial_postventa_solicitud` (`id_solicitud_postventa`,`fecha_creacion`),
  KEY `fk_historial_postventa_usuario` (`id_usuario_sistema`),
  CONSTRAINT `fk_historial_postventa_solicitud` FOREIGN KEY (`id_solicitud_postventa`) REFERENCES `solicitudes_postventa` (`id_solicitud_postventa`) ON DELETE CASCADE,
  CONSTRAINT `fk_historial_postventa_usuario` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `historial_solicitudes_postventa`
--

LOCK TABLES `historial_solicitudes_postventa` WRITE;
/*!40000 ALTER TABLE `historial_solicitudes_postventa` DISABLE KEYS */;
INSERT INTO `historial_solicitudes_postventa` VALUES (1,1,1,NULL,'pendiente_revision','Incidencia registrada con evidencia fotográfica.','2026-11-24 11:20:00'),(2,2,1,NULL,'pendiente_revision','Incidencia registrada con evidencia fotográfica.','2026-11-25 16:40:00'),(3,2,1,'pendiente_revision','en_revision','Asignada a control de calidad para verificación.','2026-11-25 18:40:00'),(4,3,1,NULL,'pendiente_revision','Incidencia registrada con evidencia fotográfica.','2026-11-26 10:15:00'),(5,3,1,'pendiente_revision','aprobada','Cambio aprobado por administración.','2026-11-26 14:15:00'),(6,3,1,'aprobada','cambio_en_preparacion','Reemplazo en preparación.','2026-11-26 15:15:00'),(7,3,1,'cambio_en_preparacion','cambio_en_reparto','Prenda de reemplazo enviada a reparto.','2026-11-26 18:15:00'),(8,4,1,NULL,'pendiente_revision','Incidencia registrada con evidencia fotográfica.','2026-11-15 09:30:00'),(9,4,1,'pendiente_revision','aprobada','Cambio aprobado.','2026-11-15 13:30:00'),(10,4,1,'aprobada','cambio_en_reparto','En reparto al domicilio del cliente.','2026-11-15 18:30:00'),(11,4,1,'cambio_en_reparto','completada','Entrega del producto de reemplazo confirmada.','2026-11-16 05:30:00'),(12,5,1,NULL,'pendiente_revision','Incidencia registrada con evidencia fotográfica.','2026-11-16 14:00:00'),(13,5,1,'pendiente_revision','aprobada','Reembolso aprobado tras validar evidencia.','2026-11-16 18:00:00'),(14,5,1,'aprobada','reembolso_realizado','Reembolso procesado en pasarela simulada.','2026-11-16 22:00:00'),(15,5,1,'reembolso_realizado','completada','Solicitud completada con retorno físico registrado.','2026-11-16 22:00:00'),(16,6,1,NULL,'pendiente_revision','Incidencia registrada con evidencia fotográfica.','2026-11-19 17:10:00'),(17,6,1,'pendiente_revision','aprobada','Reembolso aprobado tras validar evidencia.','2026-11-19 21:10:00'),(18,6,1,'aprobada','reembolso_realizado','Reembolso procesado en pasarela simulada.','2026-11-20 01:10:00'),(19,6,1,'reembolso_realizado','completada','Solicitud completada con retorno físico registrado.','2026-11-20 01:10:00'),(20,7,1,NULL,'pendiente_revision','Incidencia registrada con evidencia fotográfica.','2026-11-11 12:00:00'),(21,7,1,'pendiente_revision','en_revision','Revisión de fotografías adjuntas.','2026-11-11 13:00:00'),(22,7,1,'en_revision','rechazada','La prenda no conserva su etiqueta de seguridad original requerida para cambios.','2026-11-11 16:00:00');
/*!40000 ALTER TABLE `historial_solicitudes_postventa` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inventario_eventos`
--

DROP TABLE IF EXISTS `inventario_eventos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventario_eventos` (
  `id_evento` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `id_variante` int(11) NOT NULL,
  `tipo_evento` varchar(30) NOT NULL,
  `id_usuario_sistema` int(11) DEFAULT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `cantidad` int(10) unsigned DEFAULT NULL,
  `stock_anterior` int(10) unsigned DEFAULT NULL,
  `stock_posterior` int(10) unsigned DEFAULT NULL,
  `motivo` varchar(255) DEFAULT NULL,
  `id_pedido` int(11) DEFAULT NULL,
  `id_solicitud_postventa` int(10) unsigned DEFAULT NULL,
  `id_item_postventa` int(10) unsigned DEFAULT NULL,
  `id_operacion` varchar(160) DEFAULT NULL,
  PRIMARY KEY (`id_evento`),
  KEY `idx_inventario_evento_fecha` (`fecha_creacion`),
  KEY `fk_inventario_evento_variante` (`id_variante`),
  KEY `fk_inventario_evento_usuario` (`id_usuario_sistema`),
  CONSTRAINT `fk_inventario_evento_usuario` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON DELETE SET NULL,
  CONSTRAINT `fk_inventario_evento_variante` FOREIGN KEY (`id_variante`) REFERENCES `productos_variantes` (`id_variante`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inventario_eventos`
--

LOCK TABLES `inventario_eventos` WRITE;
/*!40000 ALTER TABLE `inventario_eventos` DISABLE KEYS */;
INSERT INTO `inventario_eventos` VALUES (1,2,'venta',2,'2026-10-14 10:20:00',1,17,16,'Descuento por compra confirmada',1,NULL,NULL,'venta:1:2:1'),(2,200,'venta',2,'2026-10-14 10:20:00',1,4,3,'Descuento por compra confirmada',1,NULL,NULL,'venta:1:200:2'),(3,268,'venta',3,'2026-10-16 12:15:00',1,15,14,'Descuento por compra confirmada',2,NULL,NULL,'venta:2:268:1'),(4,211,'venta',4,'2026-10-19 09:40:00',1,17,16,'Descuento por compra confirmada',3,NULL,NULL,'venta:3:211:1'),(5,91,'venta',4,'2026-10-19 09:40:00',1,16,15,'Descuento por compra confirmada',3,NULL,NULL,'venta:3:91:2'),(6,184,'venta',5,'2026-10-22 15:10:00',1,18,17,'Descuento por compra confirmada',4,NULL,NULL,'venta:4:184:1'),(7,290,'venta',6,'2026-10-25 11:30:00',1,16,15,'Descuento por compra confirmada',5,NULL,NULL,'venta:5:290:1'),(8,219,'venta',7,'2026-10-27 16:45:00',1,20,19,'Descuento por compra confirmada',6,NULL,NULL,'venta:6:219:1'),(9,75,'venta',7,'2026-10-27 16:45:00',1,15,14,'Descuento por compra confirmada',6,NULL,NULL,'venta:6:75:2'),(10,80,'venta',8,'2026-10-29 11:05:00',1,5,4,'Descuento por compra confirmada',7,NULL,NULL,'venta:7:80:1'),(11,227,'venta',9,'2026-11-02 13:25:00',1,23,22,'Descuento por compra confirmada',8,NULL,NULL,'venta:8:227:1'),(12,173,'venta',9,'2026-11-02 13:25:00',1,18,17,'Descuento por compra confirmada',8,NULL,NULL,'venta:8:173:2'),(13,278,'venta',10,'2026-11-04 18:10:00',1,26,25,'Descuento por compra confirmada',9,NULL,NULL,'venta:9:278:1'),(14,165,'venta',11,'2026-11-06 09:30:00',1,15,14,'Descuento por compra confirmada',10,NULL,NULL,'venta:10:165:1'),(15,243,'venta',11,'2026-11-06 09:30:00',1,23,22,'Descuento por compra confirmada',10,NULL,NULL,'venta:10:243:2'),(16,15,'venta',12,'2026-11-08 10:15:00',1,20,19,'Descuento por compra confirmada',11,NULL,NULL,'venta:11:15:1'),(17,237,'venta',12,'2026-11-08 10:15:00',1,22,21,'Descuento por compra confirmada',11,NULL,NULL,'venta:11:237:2'),(18,284,'venta',13,'2026-11-10 14:20:00',1,15,14,'Descuento por compra confirmada',12,NULL,NULL,'venta:12:284:1'),(19,304,'venta',14,'2026-11-12 11:40:00',1,19,18,'Descuento por compra confirmada',13,NULL,NULL,'venta:13:304:1'),(20,315,'venta',15,'2026-11-14 16:05:00',1,20,19,'Descuento por compra confirmada',14,NULL,NULL,'venta:14:315:1'),(21,135,'venta',16,'2026-11-16 12:30:00',1,22,21,'Descuento por compra confirmada',15,NULL,NULL,'venta:15:135:1'),(22,308,'venta',17,'2026-11-19 10:50:00',1,18,17,'Descuento por compra confirmada',16,NULL,NULL,'venta:16:308:1'),(23,250,'venta',18,'2026-11-21 15:15:00',1,25,24,'Descuento por compra confirmada',17,NULL,NULL,'venta:17:250:1'),(24,118,'venta',18,'2026-11-21 15:15:00',1,22,21,'Descuento por compra confirmada',17,NULL,NULL,'venta:17:118:2'),(25,320,'venta',2,'2026-11-23 09:40:00',1,20,19,'Descuento por compra confirmada',18,NULL,NULL,'venta:18:320:1'),(26,199,'venta',4,'2026-11-24 14:10:00',1,16,15,'Descuento por compra confirmada',19,NULL,NULL,'venta:19:199:1'),(27,145,'venta',4,'2026-11-24 14:10:00',1,22,21,'Descuento por compra confirmada',19,NULL,NULL,'venta:19:145:2'),(28,260,'venta',6,'2026-11-25 11:25:00',1,24,23,'Descuento por compra confirmada',20,NULL,NULL,'venta:20:260:1'),(29,279,'venta',12,'2026-11-26 17:00:00',1,15,14,'Descuento por compra confirmada',21,NULL,NULL,'venta:21:279:1'),(30,38,'venta',13,'2026-11-27 10:30:00',1,23,22,'Descuento por compra confirmada',22,NULL,NULL,'venta:22:38:1'),(31,104,'venta',13,'2026-11-27 10:30:00',1,19,18,'Descuento por compra confirmada',22,NULL,NULL,'venta:22:104:2'),(32,52,'venta',14,'2026-11-28 12:45:00',1,26,25,'Descuento por compra confirmada',23,NULL,NULL,'venta:23:52:1'),(33,267,'venta',15,'2026-11-28 16:20:00',1,26,25,'Descuento por compra confirmada',24,NULL,NULL,'venta:24:267:1'),(34,219,'venta',15,'2026-11-28 16:20:00',1,20,19,'Descuento por compra confirmada',24,NULL,NULL,'venta:24:219:2');
/*!40000 ALTER TABLE `inventario_eventos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kls_fase32_objetos`
--

DROP TABLE IF EXISTS `kls_fase32_objetos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `kls_fase32_objetos` (
  `objeto` varchar(190) NOT NULL,
  PRIMARY KEY (`objeto`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kls_fase32_objetos`
--

LOCK TABLES `kls_fase32_objetos` WRITE;
/*!40000 ALTER TABLE `kls_fase32_objetos` DISABLE KEYS */;
/*!40000 ALTER TABLE `kls_fase32_objetos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notificaciones`
--

DROP TABLE IF EXISTS `notificaciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `notificaciones` (
  `id_notificacion` int(11) NOT NULL AUTO_INCREMENT,
  `id_usuario_sistema` int(11) NOT NULL,
  `id_pedido` int(11) DEFAULT NULL,
  `mensaje_notificacion` varchar(255) NOT NULL,
  `leido_notificacion` tinyint(1) NOT NULL DEFAULT 0,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `id_contacto` int(11) DEFAULT NULL,
  PRIMARY KEY (`id_notificacion`),
  KEY `idx_notificacion_usuario` (`id_usuario_sistema`),
  KEY `fk_notificacion_pedido` (`id_pedido`),
  KEY `idx_notificacion_contacto` (`id_contacto`),
  CONSTRAINT `fk_notificacion_contacto` FOREIGN KEY (`id_contacto`) REFERENCES `contactos` (`id_contacto`) ON DELETE SET NULL,
  CONSTRAINT `fk_notificacion_pedido` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id_pedido`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_notificacion_usuario` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=95 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notificaciones`
--

LOCK TABLES `notificaciones` WRITE;
/*!40000 ALTER TABLE `notificaciones` DISABLE KEYS */;
INSERT INTO `notificaciones` VALUES (1,2,1,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-10-14 10:20:00',NULL),(2,2,1,'Estamos preparando tu pedido.',0,'2026-10-14 14:20:00',NULL),(3,2,1,'Tu pedido salió del almacén.',0,'2026-10-14 20:20:00',NULL),(4,2,1,'Tu pedido está en reparto.',0,'2026-10-15 02:20:00',NULL),(5,2,1,'Tu pedido fue entregado. ¡Gracias por tu compra!',0,'2026-10-15 08:20:00',NULL),(6,3,2,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-10-16 12:15:00',NULL),(7,3,2,'Estamos preparando tu pedido.',0,'2026-10-16 16:15:00',NULL),(8,3,2,'Tu pedido salió del almacén.',0,'2026-10-16 22:15:00',NULL),(9,3,2,'Tu pedido está en reparto.',0,'2026-10-17 04:15:00',NULL),(10,3,2,'Tu pedido fue entregado. ¡Gracias por tu compra!',0,'2026-10-17 10:15:00',NULL),(11,4,3,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-10-19 09:40:00',NULL),(12,4,3,'Estamos preparando tu pedido.',0,'2026-10-19 13:40:00',NULL),(13,4,3,'Tu pedido salió del almacén.',0,'2026-10-19 19:40:00',NULL),(14,4,3,'Tu pedido está en reparto.',0,'2026-10-20 01:40:00',NULL),(15,4,3,'Tu pedido fue entregado. ¡Gracias por tu compra!',0,'2026-10-20 07:40:00',NULL),(16,5,4,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-10-22 15:10:00',NULL),(17,5,4,'Estamos preparando tu pedido.',0,'2026-10-22 19:10:00',NULL),(18,5,4,'Tu pedido salió del almacén.',0,'2026-10-23 01:10:00',NULL),(19,5,4,'Tu pedido está en reparto.',0,'2026-10-23 07:10:00',NULL),(20,5,4,'Tu pedido fue entregado. ¡Gracias por tu compra!',0,'2026-10-23 13:10:00',NULL),(21,6,5,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-10-25 11:30:00',NULL),(22,6,5,'Estamos preparando tu pedido.',0,'2026-10-25 15:30:00',NULL),(23,6,5,'Tu pedido salió del almacén.',0,'2026-10-25 21:30:00',NULL),(24,6,5,'Tu pedido está en reparto.',0,'2026-10-26 03:30:00',NULL),(25,6,5,'Tu pedido fue entregado. ¡Gracias por tu compra!',0,'2026-10-26 09:30:00',NULL),(26,7,6,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-10-27 16:45:00',NULL),(27,7,6,'Estamos preparando tu pedido.',0,'2026-10-27 20:45:00',NULL),(28,7,6,'Tu pedido salió del almacén.',0,'2026-10-28 02:45:00',NULL),(29,7,6,'Tu pedido está en reparto.',0,'2026-10-28 08:45:00',NULL),(30,7,6,'Tu pedido fue entregado. ¡Gracias por tu compra!',0,'2026-10-28 14:45:00',NULL),(31,8,7,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-10-29 11:05:00',NULL),(32,8,7,'Tu pedido fue cancelado y el pago simulado fue reembolsado.',0,'2026-10-29 14:05:00',NULL),(33,9,8,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-02 13:25:00',NULL),(34,9,8,'Estamos preparando tu pedido.',0,'2026-11-02 17:25:00',NULL),(35,9,8,'Tu pedido salió del almacén.',0,'2026-11-02 23:25:00',NULL),(36,9,8,'Tu pedido está en reparto.',0,'2026-11-03 05:25:00',NULL),(37,9,8,'Tu pedido fue entregado. ¡Gracias por tu compra!',0,'2026-11-03 11:25:00',NULL),(38,10,9,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-04 18:10:00',NULL),(39,10,9,'Estamos preparando tu pedido.',0,'2026-11-04 22:10:00',NULL),(40,10,9,'Tu pedido salió del almacén.',0,'2026-11-05 04:10:00',NULL),(41,10,9,'Tu pedido está en reparto.',0,'2026-11-05 10:10:00',NULL),(42,10,9,'Tu pedido fue entregado. ¡Gracias por tu compra!',0,'2026-11-05 16:10:00',NULL),(43,11,10,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-06 09:30:00',NULL),(44,11,10,'Estamos preparando tu pedido.',0,'2026-11-06 13:30:00',NULL),(45,11,10,'Tu pedido salió del almacén.',0,'2026-11-06 19:30:00',NULL),(46,11,10,'Tu pedido está en reparto.',0,'2026-11-07 01:30:00',NULL),(47,11,10,'Tu pedido fue entregado. ¡Gracias por tu compra!',0,'2026-11-07 07:30:00',NULL),(48,12,11,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-08 10:15:00',NULL),(49,12,11,'Estamos preparando tu pedido.',0,'2026-11-08 14:15:00',NULL),(50,12,11,'Tu pedido salió del almacén.',0,'2026-11-08 20:15:00',NULL),(51,12,11,'Tu pedido está en reparto.',0,'2026-11-09 02:15:00',NULL),(52,12,11,'Tu pedido fue entregado. ¡Gracias por tu compra!',0,'2026-11-09 08:15:00',NULL),(53,13,12,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-10 14:20:00',NULL),(54,13,12,'Estamos preparando tu pedido.',0,'2026-11-10 18:20:00',NULL),(55,13,12,'Tu pedido salió del almacén.',0,'2026-11-11 00:20:00',NULL),(56,13,12,'Tu pedido está en reparto.',0,'2026-11-11 06:20:00',NULL),(57,13,12,'Tu pedido fue entregado. ¡Gracias por tu compra!',0,'2026-11-11 12:20:00',NULL),(58,14,13,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-12 11:40:00',NULL),(59,14,13,'Estamos preparando tu pedido.',0,'2026-11-12 15:40:00',NULL),(60,14,13,'Tu pedido salió del almacén.',0,'2026-11-12 21:40:00',NULL),(61,14,13,'Tu pedido está en reparto.',0,'2026-11-13 03:40:00',NULL),(62,15,14,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-14 16:05:00',NULL),(63,15,14,'Estamos preparando tu pedido.',0,'2026-11-14 20:05:00',NULL),(64,15,14,'Tu pedido salió del almacén.',0,'2026-11-15 02:05:00',NULL),(65,15,14,'Tu pedido está en reparto.',0,'2026-11-15 08:05:00',NULL),(66,15,14,'Tu pedido fue entregado. ¡Gracias por tu compra!',0,'2026-11-15 14:05:00',NULL),(67,16,15,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-16 12:30:00',NULL),(68,16,15,'Estamos preparando tu pedido.',0,'2026-11-16 16:30:00',NULL),(69,16,15,'Tu pedido salió del almacén.',0,'2026-11-16 22:30:00',NULL),(70,16,15,'Tu pedido está en reparto.',0,'2026-11-17 04:30:00',NULL),(71,17,16,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-19 10:50:00',NULL),(72,17,16,'Estamos preparando tu pedido.',0,'2026-11-19 14:50:00',NULL),(73,17,16,'Tu pedido salió del almacén.',0,'2026-11-19 20:50:00',NULL),(74,17,16,'Tu pedido está en reparto.',0,'2026-11-20 02:50:00',NULL),(75,18,17,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-21 15:15:00',NULL),(76,18,17,'Estamos preparando tu pedido.',0,'2026-11-21 19:15:00',NULL),(77,18,17,'Tu pedido salió del almacén.',0,'2026-11-22 01:15:00',NULL),(78,18,17,'Tu pedido está en reparto.',0,'2026-11-22 07:15:00',NULL),(79,2,18,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-23 09:40:00',NULL),(80,2,18,'Estamos preparando tu pedido.',0,'2026-11-23 13:40:00',NULL),(81,2,18,'Tu pedido salió del almacén.',0,'2026-11-23 19:40:00',NULL),(82,2,18,'Tu pedido está en reparto.',0,'2026-11-24 01:40:00',NULL),(83,4,19,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-24 14:10:00',NULL),(84,4,19,'Estamos preparando tu pedido.',0,'2026-11-24 18:10:00',NULL),(85,4,19,'Tu pedido salió del almacén.',0,'2026-11-25 00:10:00',NULL),(86,6,20,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-25 11:25:00',NULL),(87,6,20,'Estamos preparando tu pedido.',0,'2026-11-25 15:25:00',NULL),(88,6,20,'Tu pedido salió del almacén.',0,'2026-11-25 21:25:00',NULL),(89,12,21,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-26 17:00:00',NULL),(90,12,21,'Estamos preparando tu pedido.',0,'2026-11-26 21:00:00',NULL),(91,13,22,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-27 10:30:00',NULL),(92,13,22,'Estamos preparando tu pedido.',0,'2026-11-27 14:30:00',NULL),(93,14,23,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-28 12:45:00',NULL),(94,15,24,'Tu pago fue aprobado y tu pedido está confirmado.',0,'2026-11-28 16:20:00',NULL);
/*!40000 ALTER TABLE `notificaciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pagos`
--

DROP TABLE IF EXISTS `pagos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pagos` (
  `id_pago` int(11) NOT NULL AUTO_INCREMENT,
  `id_pedido` int(11) NOT NULL,
  `metodo_pago` varchar(30) NOT NULL,
  `marca_pago` varchar(20) DEFAULT NULL,
  `ultimos_digitos_pago` varchar(4) DEFAULT NULL,
  `monto_pago` decimal(10,2) NOT NULL,
  `estado_pago` varchar(20) NOT NULL,
  `id_transaccion_pasarela_pago` varchar(100) DEFAULT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_pago`),
  UNIQUE KEY `uq_pedido_pago` (`id_pedido`),
  UNIQUE KEY `uq_pago_transaccion` (`id_transaccion_pasarela_pago`),
  CONSTRAINT `fk_pago_pedido` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id_pedido`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pagos`
--

LOCK TABLES `pagos` WRITE;
/*!40000 ALTER TABLE `pagos` DISABLE KEYS */;
INSERT INTO `pagos` VALUES (1,1,'tarjeta','Visa','4242',199.80,'aprobado','SIM-KL2026-0001','2026-10-14 10:20:00','2026-11-29 19:31:42'),(2,2,'tarjeta','Mastercard','5454',189.90,'aprobado','SIM-KL2026-0002','2026-10-16 12:15:00','2026-11-29 19:31:42'),(3,3,'tarjeta','Visa','4111',184.80,'aprobado','SIM-KL2026-0003','2026-10-19 09:40:00','2026-11-29 19:31:42'),(4,4,'tarjeta','Mastercard','5100',169.90,'aprobado','SIM-KL2026-0004','2026-10-22 15:10:00','2026-11-29 19:31:43'),(5,5,'tarjeta','Visa','4222',179.90,'aprobado','SIM-KL2026-0005','2026-10-25 11:30:00','2026-11-29 19:31:43'),(6,6,'tarjeta','Visa','4333',199.80,'aprobado','SIM-KL2026-0006','2026-10-27 16:45:00','2026-11-29 19:31:43'),(7,7,'tarjeta','Mastercard','5444',79.90,'reembolsado','SIM-KL2026-0007','2026-10-29 11:05:00','2026-11-29 19:31:43'),(8,8,'tarjeta','Visa','4444',279.80,'aprobado','SIM-KL2026-0008','2026-11-02 13:25:00','2026-11-29 19:31:43'),(9,9,'tarjeta','Mastercard','5555',199.90,'aprobado','SIM-KL2026-0009','2026-11-04 18:10:00','2026-11-29 19:31:43'),(10,10,'tarjeta','Visa','4666',189.80,'aprobado','SIM-KL2026-0010','2026-11-06 09:30:00','2026-11-29 19:31:43'),(11,11,'tarjeta','Visa','4242',194.80,'aprobado','SIM-KL2026-0011','2026-11-08 10:15:00','2026-11-29 19:31:43'),(12,12,'tarjeta','Visa','4812',219.90,'aprobado','SIM-KL2026-0012','2026-11-10 14:20:00','2026-11-29 19:31:43'),(13,13,'tarjeta','Mastercard','5219',239.90,'reembolsado','SIM-KL2026-0013','2026-11-12 11:40:00','2026-11-29 19:31:43'),(14,14,'tarjeta','Visa','4901',209.90,'aprobado','SIM-KL2026-0014','2026-11-14 16:05:00','2026-11-29 19:31:44'),(15,15,'tarjeta','Visa','4318',119.90,'reembolsado','SIM-KL2026-0015','2026-11-16 12:30:00','2026-11-29 19:31:44'),(16,16,'tarjeta','Mastercard','5890',249.90,'aprobado','SIM-KL2026-0016','2026-11-19 10:50:00','2026-11-29 19:31:44'),(17,17,'tarjeta','Visa','4772',219.80,'aprobado','SIM-KL2026-0017','2026-11-21 15:15:00','2026-11-29 19:31:44'),(18,18,'tarjeta','Visa','4242',169.90,'aprobado','SIM-KL2026-0018','2026-11-23 09:40:00','2026-11-29 19:31:44'),(19,19,'tarjeta','Visa','4111',219.80,'aprobado','SIM-KL2026-0019','2026-11-24 14:10:00','2026-11-29 19:31:44'),(20,20,'tarjeta','Visa','4222',129.90,'aprobado','SIM-KL2026-0020','2026-11-25 11:25:00','2026-11-29 19:31:44'),(21,21,'tarjeta','Visa','4242',199.90,'aprobado','SIM-KL2026-0021','2026-11-26 17:00:00','2026-11-29 19:31:44'),(22,22,'tarjeta','Visa','4812',209.80,'aprobado','SIM-KL2026-0022','2026-11-27 10:30:00','2026-11-29 19:31:44'),(23,23,'tarjeta','Mastercard','5219',129.90,'aprobado','SIM-KL2026-0023','2026-11-28 12:45:00','2026-11-29 19:31:44'),(24,24,'tarjeta','Visa','4901',314.80,'aprobado','SIM-KL2026-0024','2026-11-28 16:20:00','2026-11-29 19:31:44');
/*!40000 ALTER TABLE `pagos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pedidos`
--

DROP TABLE IF EXISTS `pedidos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pedidos` (
  `id_pedido` int(11) NOT NULL AUTO_INCREMENT,
  `codigo_pedido` varchar(30) DEFAULT NULL,
  `id_usuario_sistema` int(11) NOT NULL,
  `id_direccion_envio` int(11) NOT NULL,
  `estado_pedido` enum('pagado','en_preparacion','enviado','en_reparto','entregado','reembolsado','cancelado') NOT NULL DEFAULT 'pagado',
  `subtotal_pedido` decimal(10,2) NOT NULL,
  `total_pedido` decimal(10,2) NOT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_pago_aprobado` datetime DEFAULT NULL,
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `transportista_pedido` varchar(120) DEFAULT NULL,
  `entrega_estimada_pedido` date DEFAULT NULL,
  `codigo_entrega_hash` varchar(255) DEFAULT NULL,
  `codigo_entrega_cifrado` varchar(255) DEFAULT NULL,
  `codigo_entrega_intentos` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `codigo_entrega_usado_en` datetime DEFAULT NULL,
  `codigo_anulacion_hash` varchar(255) DEFAULT NULL,
  `codigo_anulacion_cifrado` varchar(255) DEFAULT NULL,
  `codigo_anulacion_intentos` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `codigo_anulacion_usado_en` datetime DEFAULT NULL,
  PRIMARY KEY (`id_pedido`),
  UNIQUE KEY `uq_pedido_codigo_visible` (`codigo_pedido`),
  KEY `idx_pedido_usuario` (`id_usuario_sistema`),
  KEY `idx_pedido_estado` (`estado_pedido`),
  KEY `fk_pedido_direccion_envio` (`id_direccion_envio`),
  CONSTRAINT `fk_pedido_direccion_envio` FOREIGN KEY (`id_direccion_envio`) REFERENCES `direcciones_envio_clientes` (`id_direccion_envio`) ON UPDATE CASCADE,
  CONSTRAINT `fk_pedido_usuario` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pedidos`
--

LOCK TABLES `pedidos` WRITE;
/*!40000 ALTER TABLE `pedidos` DISABLE KEYS */;
INSERT INTO `pedidos` VALUES (1,'PED-2026-0001',2,1,'entregado',199.80,199.80,'2026-10-14 10:20:00','2026-10-14 10:20:00','2026-11-29 19:31:42','Courier Kloset','2026-10-19',NULL,NULL,0,'2026-10-16 10:20:00','$2y$10$KwCdY/5BcK.49xZuI0APLu4LzPEqB54XJ8T64Bnj3p8ZMe10B/yK2','rUtAJUsWHh3/lPvkA8YgEUoI7syBxma7lavxiS4Vcvimxcrt',0,NULL),(2,'PED-2026-0002',3,2,'entregado',189.90,189.90,'2026-10-16 12:15:00','2026-10-16 12:15:00','2026-11-29 19:31:42','Olva Courier','2026-10-21',NULL,NULL,0,'2026-10-18 12:15:00','$2y$10$cyJoyNMwmtOclsAWHYs6ZO5bLvfF1Iwh/c75WJUuavgTnpcg.vYnW','5h6ri1XfhIq0YDr2kymnjfUFoKUXzxE+YCGXL6Z0uDrTZ4OB',0,NULL),(3,'PED-2026-0003',4,3,'entregado',184.80,184.80,'2026-10-19 09:40:00','2026-10-19 09:40:00','2026-11-29 19:31:42','Courier Kloset','2026-10-24',NULL,NULL,0,'2026-10-21 09:40:00','$2y$10$OvWagZruRONjh5GnRKOn8eSkvv4etCIn47MQazUvKHmzAF3jwIJxe','hagrHvIZ1wuiSmU+rNPqRuWSOUHgM0hoXnjFNdTt9rVFWL1g',0,NULL),(4,'PED-2026-0004',5,4,'entregado',169.90,169.90,'2026-10-22 15:10:00','2026-10-22 15:10:00','2026-11-29 19:31:43','Urbano Express','2026-10-27',NULL,NULL,0,'2026-10-24 15:10:00','$2y$10$oWceyVYYUExdnGHOI5GwE.xp7FaOp99oMsqUEnBIf.d4PstvP44Y6','zjJiV6UnpHhiRz9LRTOHsCOvTcYl2Ee93sIcbDuZtrHvoATh',0,NULL),(5,'PED-2026-0005',6,5,'entregado',179.90,179.90,'2026-10-25 11:30:00','2026-10-25 11:30:00','2026-11-29 19:31:43','Courier Kloset','2026-10-30',NULL,NULL,0,'2026-10-27 11:30:00','$2y$10$6gPREsi.SN43F1o6DN0fYulX1beKuX1jnhWg7Hs8EPftF.Y3XpTg.','A6bjwMiOT2Vq+poOx80V067P4vWen4k3f9x6DG9DJIA9/YEx',0,NULL),(6,'PED-2026-0006',7,6,'entregado',199.80,199.80,'2026-10-27 16:45:00','2026-10-27 16:45:00','2026-11-29 19:31:43','Courier Kloset','2026-11-01',NULL,NULL,0,'2026-10-29 16:45:00','$2y$10$3mEqiYUX3bm9/COFeC7DYuEHEpURnyPDr5QptvIoIalvQdhF/RjeK','WmJfXuzqUhvJTc8FI/3LZDZ871Lrnelezc+MZks4E7SH/PkO',0,NULL),(7,'PED-2026-0007',8,7,'cancelado',79.90,79.90,'2026-10-29 11:05:00','2026-10-29 11:05:00','2026-11-29 19:31:43',NULL,'2026-11-03','$2y$10$kE/dy6J9W02pTZEdA1vW6OsvNHwzFRa9WsCBFllcVrFAuSy.KGvsm','7X1dy/m/aPt2fdFWscRPmdjTDTRXdtIccXzpaLeAm6TbvRGj',0,NULL,'$2y$10$cTyTWgFLoj/Osssqgkas4.qvXN5szR.FJIsReHXpoKTH0YfKWDnIu','rSXcP2PhoRjZtWx35ZRdLu8lLRCKxHolAdR3EiR7FVgcjRD0',0,'2026-10-29 14:05:00'),(8,'PED-2026-0008',9,8,'entregado',279.80,279.80,'2026-11-02 13:25:00','2026-11-02 13:25:00','2026-11-29 19:31:43','Courier Kloset','2026-11-07',NULL,NULL,0,'2026-11-04 13:25:00','$2y$10$F3etAFZcZh1lC8tmj14VqOqEovGR/Ok3rYA5D9NL1SSikWP6s88tW','Bzosw0SWQoAQINTPPqtD+V+k0XBawtQixDZDvgaq+DMhC7Gs',0,NULL),(9,'PED-2026-0009',10,9,'entregado',199.90,199.90,'2026-11-04 18:10:00','2026-11-04 18:10:00','2026-11-29 19:31:43','Olva Courier','2026-11-09',NULL,NULL,0,'2026-11-06 18:10:00','$2y$10$ZZEo978Cr6oGmC/Xb2uXkO4jFZZzLSPGjvA5phwcsgNhjamL/FXGK','YEolRxbxYVHS+AbKeh3XPKwjUaZv9uJOCYXpJCdxRFo6o3cw',0,NULL),(10,'PED-2026-0010',11,10,'entregado',189.80,189.80,'2026-11-06 09:30:00','2026-11-06 09:30:00','2026-11-29 19:31:43','Courier Kloset','2026-11-11',NULL,NULL,0,'2026-11-08 09:30:00','$2y$10$8nG23uMTPmU0jbs5ywyF7OrRXSsl3OMasoNmYthPibVcchrwcUD2O','YqaxmbA7gmSss1TF1tZkm9L+vCh4nelAoC06Y/7G+PCySGBt',0,NULL),(11,'PED-2026-0011',12,11,'entregado',194.80,194.80,'2026-11-08 10:15:00','2026-11-08 10:15:00','2026-11-29 19:31:43','Luis Ramírez','2026-11-13',NULL,NULL,0,'2026-11-10 10:15:00','$2y$10$xaj7xEAm5KM3jxUFmM5JJOVdoQBBAPDeI1hU6uEVeak4IjtYh0G7.','9PmOJlmazM7GSf+1cHU5Vy6afA/ItCF3f4GoH0KhR2rPfOQ9',0,NULL),(12,'PED-2026-0012',13,12,'entregado',219.90,219.90,'2026-11-10 14:20:00','2026-11-10 14:20:00','2026-11-29 19:31:43','Courier Kloset','2026-11-15',NULL,NULL,0,'2026-11-12 14:20:00','$2y$10$49gMhR.08.6BCjcgLUbLhuYyaH.J/HdnKK7xHPtX1STx6UU03a8Ri','n0pLFiceefLAqVUEkW88tHopznzfPTdfCBCKPsTDbqDYuuwB',0,NULL),(13,'PED-2026-0013',14,13,'reembolsado',239.90,239.90,'2026-11-12 11:40:00','2026-11-12 11:40:00','2026-11-29 19:31:43','Juan Carlos','2026-11-17','$2y$10$xX8E4I7Mzp3S1PYKMyywbeiHCQcK9YdMs/SejTjxeDXIqlLUg7RFq','Y7RoQmJYRswPTU4n9asfS2suIWkOUwa2mWLHN+NtTlc3QGT8',0,NULL,'$2y$10$arH0JqnZFaEXhicu9.jSTOvQWH8rLZfVt1aABwwIO6P8p3ccqcNLi','QNySyxmAHTFyzVBgdt8/Wy+CaM3kuoboQ10IezBtYSyjmrwJ',0,NULL),(14,'PED-2026-0014',15,14,'entregado',209.90,209.90,'2026-11-14 16:05:00','2026-11-14 16:05:00','2026-11-29 19:31:44','Courier Kloset','2026-11-19',NULL,NULL,0,'2026-11-16 16:05:00','$2y$10$0hSSjThV0HgXj.uAJLIOOOB6lJMqftyUecuRWX8ivq.U0M8M1xmkW','igtsWoY0jgx7NgB0mxwp/wjTKw2OwyfuzSe5EfIupsm2CKYz',0,NULL),(15,'PED-2026-0015',16,15,'reembolsado',119.90,119.90,'2026-11-16 12:30:00','2026-11-16 12:30:00','2026-11-29 19:31:44','Urbano Express','2026-11-21','$2y$10$YdWCGyGMvdQKanB1DBBMMOXAjsLIcg8Cbzm4vTQc1K346Ca4YTe8q','3Y2JBWviQ0rzu1uivP9qatOXnfyabM50FbgIfzXx4dw6XcYc',0,NULL,'$2y$10$ZlRT2lnt9fz0qfJAII8neuY4dzcAAuKp5dem4SuMgiBn6cFM9JCOu','xSsPjWtrze7tiYdVv4fD5smB6SurJTn4PE3DbgJVnhl7/dIi',0,NULL),(16,'PED-2026-0016',17,16,'en_reparto',249.90,249.90,'2026-11-19 10:50:00','2026-11-19 10:50:00','2026-11-29 19:31:44','Luis Alberto','2026-11-24','$2y$10$RJVxGGmpHIazm9sGgLYmS.FvJIQmqAUfhvpkHgafZ0hiPbEHZpjQ.','3/Q+ej32ewsVaRg4i1VsrDqkxX2jCdk8ke+/KOVQkVueSZC0',0,NULL,'$2y$10$xkHm5UTMVnNlfJBuz5DEgenJHAFLBTpXPcjD9b0YJNUwR/gBkfTta','2unV2MYVU/wILKO0a75pLyLGHx+D3yddJvbHLZv3aMWpKKQw',0,NULL),(17,'PED-2026-0017',18,17,'en_reparto',219.80,219.80,'2026-11-21 15:15:00','2026-11-21 15:15:00','2026-11-29 19:31:44','Courier Kloset','2026-11-26','$2y$10$2C/WcnAuiK2mIa4fjdBP1eLgqF/R86mYe4DUxpvFU.pigjx5MYSZK','6AIF6zavEMcjU5F1JZ5xjK6xsdR2gIYzyylZqmkhe8TgPl32',0,NULL,'$2y$10$2P2qY2pasKI/cOTUMDm82OQfKBaqkgO8xYbm.Ur9N.aP/F8JlaE1i','X7hc45rcBpxsSid5nL5GXwA+QxDL82Li8QEke5NZnyiXsuAP',0,NULL),(18,'PED-2026-0018',2,1,'en_reparto',169.90,169.90,'2026-11-23 09:40:00','2026-11-23 09:40:00','2026-11-29 19:31:44','Juan Alberto','2026-11-28','$2y$10$kAmomgqbTh5OhcskQwHeaufZus9f4a2NV2d2cUjN3JBAgNO/vcn0W','l+uxTH6aCV/6tFGHaZSo6FSFdnzcfpZgguO5luc3AKtuqKJh',0,NULL,'$2y$10$WgUNxBJOnJl9JCrJptyqcemL7mnReYAU/SdOy3nWJsjcbGWrZM0fy','fRofVEgp7pWotv1XsdpEyoivchir7fzdLUbybibN+NtPp5yp',0,NULL),(19,'PED-2026-0019',4,3,'enviado',219.80,219.80,'2026-11-24 14:10:00','2026-11-24 14:10:00','2026-11-29 19:31:44','Olva Courier','2026-11-29','$2y$10$JMRJlxKOeWnmo5SyV3LWsOdXBysuyN2EJmTwxKt1.HwbQ7Z/7WLk6','eVrKpAoOBEZmr7WiK5ghpNvypTlxUm1oNmlklnM+YxfJRdI0',0,NULL,'$2y$10$Jgv9q6TicfIouWed1JF78O6dyC1M4tHCML4mGe2fK2iiYsYgVVSX2','D8VaFR7gXbW7G02dWVmlWqy3guh6eLP6h/zrruYMrBEGS33R',0,NULL),(20,'PED-2026-0020',6,5,'enviado',129.90,129.90,'2026-11-25 11:25:00','2026-11-25 11:25:00','2026-11-29 19:31:44','Courier Kloset','2026-11-30','$2y$10$OKcWBLDXM/LB94SAOaRHr.yvv8KacWJyuNN.LVIOpcn7dvi9BUkoa','RdNe6WjndRx2YVhIoUHQesN1vgnZaA1pd/uD1zx6SKzAQDDv',0,NULL,'$2y$10$lAJgbuZ9RXpge.vaselbQuRfEfmmP47r3uxW9cEJbif4.ckkxruAu','6Hkx0PK9HrrDoJgGVG/k3yRF9R6q5URZsumJOElkWnhnT/z3',0,NULL),(21,'PED-2026-0021',12,11,'en_preparacion',199.90,199.90,'2026-11-26 17:00:00','2026-11-26 17:00:00','2026-11-29 19:31:44',NULL,'2026-12-01','$2y$10$bHbf/Eb1Rp6ZgR9kLKs1q.ZTna5VCxEtf6KijVfr.b2amK4uP5umm','3+jkDJm+74p4kZyiMtBEKq2vyFV9SP6qdPSmAsXPqr3zFgvd',0,NULL,'$2y$10$NZR0HwXsmFpWokeqOfW3yOfdEMju3ynK07XpmDEWS2Xtjy3UXykgi','zDzDO4rpnhtIGBc9fFk5j8UTXgZv5/pRr5TEQMUcxv1T+SqM',0,NULL),(22,'PED-2026-0022',13,12,'en_preparacion',209.80,209.80,'2026-11-27 10:30:00','2026-11-27 10:30:00','2026-11-29 19:31:44',NULL,'2026-12-02','$2y$10$0tlGw73XXUjW8LFQUgKYxe.TgGIuSENBCF.qnwPo6ZWLarVLOEHsC','J0xhkMD5QNtHGqgvFs45s9CjLimOl8+/2Cc927sxrsZ9Pt8t',0,NULL,'$2y$10$jG1YVQ1JTkfZMFZIhHk9Pe80QxAT9SV5d3Wcaq.LiEMaoxLqQ8AYC','iZd+K7jQ/zHilCyugAtHcR0wGGzb7oHWpbXxl7yaH+k5ipJG',0,NULL),(23,'PED-2026-0023',14,13,'pagado',129.90,129.90,'2026-11-28 12:45:00','2026-11-28 12:45:00','2026-11-29 19:31:44',NULL,'2026-12-03','$2y$10$fP2917kU1w4upz38GOPXJezhJYr73CnsAyDp5wzhymfita8nKOI7q','nMvJ7wWS61+ECs6MaafyFy10DiOVRGGXqRLBpZhnDinzGkXE',0,NULL,'$2y$10$4E3kNT3jY3VoYpcJ5LVbne3uJHyXpxQ9fR1N8sip6CMJP/iYqR0Xu','JleXVYXLm2LdyXSrxFwWvJ9pxor+k56g3nvvJt6iJBPyxqeM',0,NULL),(24,'PED-2026-0024',15,14,'pagado',314.80,314.80,'2026-11-28 16:20:00','2026-11-28 16:20:00','2026-11-29 19:31:44',NULL,'2026-12-03','$2y$10$Roi.ATmJDwGVYDEX.sgef.X92pt.Tuc9eYHDzxU7X8QZO3fvlNN3O','L8zRWyC1AGP1U9jJyV8CrwBYPjv1+lx9JIAh+G0zA8UVVunz',0,NULL,'$2y$10$rJ3FFwqVuTqZszszNpDXquJOfHHArJbuZJVmwhocph028Ra/dwtdK','Tzrw4qM6n2Yvos/h7rJgCjLBJEzZFWi52/7CaZWa/ddi96g/',0,NULL);
/*!40000 ALTER TABLE `pedidos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pedidos_items`
--

DROP TABLE IF EXISTS `pedidos_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pedidos_items` (
  `id_pedido_item` int(11) NOT NULL AUTO_INCREMENT,
  `id_pedido` int(11) NOT NULL,
  `id_variante` int(11) NOT NULL,
  `cantidad_pedido_item` int(11) NOT NULL,
  `precio_unitario_pedido_item` decimal(10,2) NOT NULL,
  `nombre_producto_compra` varchar(150) DEFAULT NULL,
  `nombre_color_compra` varchar(100) DEFAULT NULL,
  `talla_compra` varchar(10) DEFAULT NULL,
  `corte_compra` varchar(20) DEFAULT NULL,
  `sku_compra` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id_pedido_item`),
  KEY `idx_pedido_item_pedido` (`id_pedido`),
  KEY `fk_pedido_item_variante` (`id_variante`),
  CONSTRAINT `fk_pedido_item_pedido` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id_pedido`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_pedido_item_variante` FOREIGN KEY (`id_variante`) REFERENCES `productos_variantes` (`id_variante`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pedidos_items`
--

LOCK TABLES `pedidos_items` WRITE;
/*!40000 ALTER TABLE `pedidos_items` DISABLE KEYS */;
INSERT INTO `pedidos_items` VALUES (1,1,2,1,89.90,'Camiseta Aero Dry','Negro','S','Regular','KLO-0001-NEG-S-REG'),(2,1,200,1,109.90,'Polo Piqué Club Match','Azul marino','S','Regular','KLO-0025-AZM-S-REG'),(3,2,268,1,189.90,'Casaca Cortavientos Storm','Negro','L','Regular','KLO-0033-NEG-L-REG'),(4,3,211,1,114.90,'Polo Ace Dry Tenis','Blanco','XS','Slim','KLO-0026-BLA-XS-SLM'),(5,3,91,1,69.90,'Short Compression Pro','Negro','XS','Slim','KLO-0013-NEG-XS-SLM'),(6,4,184,1,169.90,'Pantalón Performance Pro','Azul marino','L','Slim','KLO-0024-AZM-L-SLM'),(7,5,290,1,179.90,'Casaca Hoodie Base Loop','Negro','S','Oversize','KLO-0036-NEG-S-OVS'),(8,6,219,1,124.90,'Polo Golf Tour Pro','Verde oliva','M','Regular','KLO-0027-VOL-M-REG'),(9,6,75,1,74.90,'Short Training Core','Azul marino','M','Regular','KLO-0010-AZM-M-REG'),(10,7,80,1,79.90,'Short Basketball Court','Rojo','S','Oversize','KLO-0011-ROJ-S-OVS'),(11,8,227,1,119.90,'Polo Urban Drop Oversize','Negro','XL','Oversize','KLO-0028-NEG-XL-OVS'),(12,8,173,1,159.90,'Jogger Cargo Urban','Negro','XL','Oversize','KLO-0023-NEG-XL-OVS'),(13,9,278,1,199.90,'Casaca Running Aero Shield','Azul marino','S','Slim','KLO-0034-AZM-S-SLM'),(14,10,165,1,99.90,'Pantalón Flex Move','Beige','M','Regular','KLO-0022-BEI-M-REG'),(15,10,243,1,89.90,'Polo Essential Cotton Sport','Gris','M','Regular','KLO-0030-GRI-M-REG'),(16,11,15,1,94.90,'Camiseta Flex Motion','Azul marino','M','Slim','KLO-0003-AZM-M-SLM'),(17,11,237,1,99.90,'Polo Active Stretch Slim','Negro','M','Slim','KLO-0029-NEG-M-SLM'),(18,12,284,1,219.90,'Casaca Térmica Pro Track','Negro','S','Slim','KLO-0035-NEG-S-SLM'),(19,13,304,1,239.90,'Casaca Impermeable Trail','Verde oliva','L','Regular','KLO-0037-VOL-L-REG'),(20,14,315,1,209.90,'Casaca Urban Track Oversize','Beige','M','Oversize','KLO-0039-BEI-M-OVS'),(21,15,135,1,119.90,'Jogger Active','Negro','M','Regular','KLO-0017-NEG-M-REG'),(22,16,308,1,249.90,'Casaca Puffer Ligera Core','Azul marino','S','Regular','KLO-0038-AZM-S-REG'),(23,17,250,1,119.90,'Polo Court Performance','Rojo','L','Slim','KLO-0031-ROJ-L-SLM'),(24,17,118,1,99.90,'Short Running Elite','Azul marino','L','Slim','KLO-0016-AZM-L-SLM'),(25,18,320,1,169.90,'Casaca Essential Zip Sport','Rojo','S','Regular','KLO-0040-ROJ-S-REG'),(26,19,199,1,109.90,'Polo Piqué Club Match','Azul marino','XS','Regular','KLO-0025-AZM-XS-REG'),(27,19,145,1,109.90,'Jogger Training Slim','Gris','XS','Slim','KLO-0019-GRI-XS-SLM'),(28,20,260,1,129.90,'Polo Relaxed Heavyweight','Gris','S','Oversize','KLO-0032-GRI-S-OVS'),(29,21,279,1,199.90,'Casaca Running Aero Shield','Azul marino','M','Slim','KLO-0034-AZM-M-SLM'),(30,22,38,1,119.90,'Camiseta Urban Oversize','Negro','S','Oversize','KLO-0007-NEG-S-OVS'),(31,22,104,1,89.90,'Short Urban Flex','Negro','S','Oversize','KLO-0015-NEG-S-OVS'),(32,23,52,1,129.90,'Camiseta Performance Pro','Azul marino','L','Slim','KLO-0008-AZM-L-SLM'),(33,24,267,1,189.90,'Casaca Cortavientos Storm','Negro','M','Regular','KLO-0033-NEG-M-REG'),(34,24,219,1,124.90,'Polo Golf Tour Pro','Verde oliva','M','Regular','KLO-0027-VOL-M-REG');
/*!40000 ALTER TABLE `pedidos_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pedidos_retorno_fisico`
--

DROP TABLE IF EXISTS `pedidos_retorno_fisico`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pedidos_retorno_fisico` (
  `id_retorno` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_pedido` int(11) NOT NULL,
  `id_solicitud_postventa` int(10) unsigned DEFAULT NULL,
  `estado_retorno` enum('pendiente','completado') NOT NULL DEFAULT 'pendiente',
  `id_usuario_registro` int(11) DEFAULT NULL,
  `id_usuario_verificacion` int(11) DEFAULT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_completado` datetime DEFAULT NULL,
  PRIMARY KEY (`id_retorno`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pedidos_retorno_fisico`
--

LOCK TABLES `pedidos_retorno_fisico` WRITE;
/*!40000 ALTER TABLE `pedidos_retorno_fisico` DISABLE KEYS */;
INSERT INTO `pedidos_retorno_fisico` VALUES (1,13,5,'completado',1,1,'2026-11-16 22:00:00','2026-11-16 22:00:00'),(2,15,6,'pendiente',1,NULL,'2026-11-20 01:10:00',NULL);
/*!40000 ALTER TABLE `pedidos_retorno_fisico` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pedidos_retorno_fisico_items`
--

DROP TABLE IF EXISTS `pedidos_retorno_fisico_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pedidos_retorno_fisico_items` (
  `id_retorno_item` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_retorno` int(10) unsigned NOT NULL,
  `id_pedido_item` int(11) NOT NULL,
  `id_variante` int(11) NOT NULL,
  `cantidad_esperada` int(10) unsigned NOT NULL,
  `cantidad_apta` int(10) unsigned DEFAULT NULL,
  `cantidad_no_apta` int(10) unsigned DEFAULT NULL,
  `fecha_verificacion` datetime DEFAULT NULL,
  PRIMARY KEY (`id_retorno_item`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pedidos_retorno_fisico_items`
--

LOCK TABLES `pedidos_retorno_fisico_items` WRITE;
/*!40000 ALTER TABLE `pedidos_retorno_fisico_items` DISABLE KEYS */;
INSERT INTO `pedidos_retorno_fisico_items` VALUES (1,1,19,304,1,1,0,'2026-11-16 22:00:00'),(2,2,21,135,1,NULL,NULL,NULL);
/*!40000 ALTER TABLE `pedidos_retorno_fisico_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pedidos_retorno_fisico_recepciones`
--

DROP TABLE IF EXISTS `pedidos_retorno_fisico_recepciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pedidos_retorno_fisico_recepciones` (
  `id_recepcion` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_retorno_item` int(10) unsigned NOT NULL,
  `cantidad_recibida` int(10) unsigned NOT NULL,
  `cantidad_apta` int(10) unsigned NOT NULL,
  `cantidad_no_apta` int(10) unsigned NOT NULL,
  `estado_inspeccion` enum('apta','no_apta','mixta') NOT NULL,
  `fecha_recepcion` datetime NOT NULL,
  `observaciones` varchar(1000) DEFAULT NULL,
  `id_usuario_verificacion` int(11) DEFAULT NULL,
  `id_operacion` varchar(160) DEFAULT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_recepcion`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pedidos_retorno_fisico_recepciones`
--

LOCK TABLES `pedidos_retorno_fisico_recepciones` WRITE;
/*!40000 ALTER TABLE `pedidos_retorno_fisico_recepciones` DISABLE KEYS */;
/*!40000 ALTER TABLE `pedidos_retorno_fisico_recepciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `perfiles_corporales`
--

DROP TABLE IF EXISTS `perfiles_corporales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `perfiles_corporales` (
  `id_perfil_corporal` int(11) NOT NULL AUTO_INCREMENT,
  `id_usuario_sistema` int(11) NOT NULL,
  `estatura_perfil_corporal` decimal(5,2) NOT NULL,
  `pecho_perfil_corporal` decimal(5,2) NOT NULL,
  `cintura_perfil_corporal` decimal(5,2) NOT NULL,
  `cadera_perfil_corporal` decimal(5,2) NOT NULL,
  `talla_recomendada_perfil_corporal` varchar(10) DEFAULT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_perfil_corporal`),
  UNIQUE KEY `uq_usuario_perfil_corporal` (`id_usuario_sistema`),
  CONSTRAINT `fk_perfil_corporal_usuario` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `perfiles_corporales`
--

LOCK TABLES `perfiles_corporales` WRITE;
/*!40000 ALTER TABLE `perfiles_corporales` DISABLE KEYS */;
INSERT INTO `perfiles_corporales` VALUES (1,2,165.00,90.00,72.00,95.00,'S','2026-11-29 19:31:42','2026-11-29 19:31:42'),(2,3,178.00,102.00,86.00,101.00,'M','2026-11-29 19:31:42','2026-11-29 19:31:42'),(3,4,162.00,86.00,68.00,91.00,'XS','2026-11-29 19:31:42','2026-11-29 19:31:42'),(4,5,182.00,108.00,92.00,106.00,'L','2026-11-29 19:31:42','2026-11-29 19:31:42'),(5,6,168.00,94.00,76.00,98.00,'S','2026-11-29 19:31:42','2026-11-29 19:31:42'),(6,7,175.00,100.00,85.00,100.00,'M','2026-11-29 19:31:42','2026-11-29 19:31:42'),(7,8,160.00,92.00,75.00,97.00,'S','2026-11-29 19:31:42','2026-11-29 19:31:42'),(8,9,185.00,115.00,99.00,112.00,'XL','2026-11-29 19:31:42','2026-11-29 19:31:42'),(9,10,166.00,89.00,71.00,94.00,'S','2026-11-29 19:31:42','2026-11-29 19:31:42'),(10,11,173.00,98.00,83.00,99.00,'M','2026-11-29 19:31:42','2026-11-29 19:31:42'),(11,12,160.00,102.00,75.00,83.00,'M','2026-11-29 19:31:42','2026-11-29 19:31:42'),(12,13,164.00,91.00,73.00,96.00,'S','2026-11-29 19:31:42','2026-11-29 19:31:42'),(13,14,180.00,106.00,89.00,104.00,'L','2026-11-29 19:31:42','2026-11-29 19:31:42'),(14,15,170.00,96.00,78.00,101.00,'M','2026-11-29 19:31:42','2026-11-29 19:31:42'),(15,16,176.00,101.00,84.00,100.00,'M','2026-11-29 19:31:42','2026-11-29 19:31:42');
/*!40000 ALTER TABLE `perfiles_corporales` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `prendas_guardadas_clientes`
--

DROP TABLE IF EXISTS `prendas_guardadas_clientes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `prendas_guardadas_clientes` (
  `id_usuario_sistema` int(11) NOT NULL,
  `id_variante` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL DEFAULT 1,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_usuario_sistema`,`id_variante`),
  KEY `fk_guardados_variante` (`id_variante`),
  CONSTRAINT `fk_guardados_usuario` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON DELETE CASCADE,
  CONSTRAINT `fk_guardados_variante` FOREIGN KEY (`id_variante`) REFERENCES `productos_variantes` (`id_variante`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `prendas_guardadas_clientes`
--

LOCK TABLES `prendas_guardadas_clientes` WRITE;
/*!40000 ALTER TABLE `prendas_guardadas_clientes` DISABLE KEYS */;
/*!40000 ALTER TABLE `prendas_guardadas_clientes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `productos`
--

DROP TABLE IF EXISTS `productos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `productos` (
  `id_producto` int(11) NOT NULL AUTO_INCREMENT,
  `id_categoria` int(11) DEFAULT NULL,
  `nombre_producto` varchar(150) NOT NULL,
  `url_producto` varchar(180) NOT NULL,
  `descripcion_producto` text DEFAULT NULL,
  `precio_producto` decimal(10,2) NOT NULL,
  `estado_producto` enum('activo','inactivo') NOT NULL DEFAULT 'activo',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_producto`),
  UNIQUE KEY `uq_url_producto` (`url_producto`),
  KEY `idx_producto_categoria` (`id_categoria`),
  CONSTRAINT `fk_producto_categoria` FOREIGN KEY (`id_categoria`) REFERENCES `categorias` (`id_categoria`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `productos`
--

LOCK TABLES `productos` WRITE;
/*!40000 ALTER TABLE `productos` DISABLE KEYS */;
INSERT INTO `productos` VALUES (1,1,'Camiseta Aero Dry','camiseta-aero-dry','Camiseta deportiva ligera y transpirable con costuras planas, ideal para correr y entrenar con comodidad.',89.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(2,1,'Camiseta Training Core','camiseta-training-core','Camiseta versátil de secado rápido para rutinas de gimnasio y entrenamiento funcional diario.',99.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(3,1,'Camiseta Flex Motion','camiseta-flex-motion','Camiseta de tejido elástico bidireccional que acompaña el torso en actividades de alta intensidad.',94.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(4,1,'Camiseta Tech Breath','camiseta-tech-breath','Camiseta con microperforaciones de ventilación y ajuste equilibrado para entrenamiento en sala.',89.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(5,1,'Camiseta Compression Active','camiseta-compression-active','Camiseta de compresión graduada y corte ceñido tipo segunda piel para sesiones exigentes.',109.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(6,1,'Camiseta Essential Fit','camiseta-essential-fit','Camiseta básica deportiva de tacto suave y caída limpia para combinar comodidad y rendimiento.',79.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(7,1,'Camiseta Urban Oversize','camiseta-urban-oversize','Camiseta de hombro caído y silueta amplia en tejido de alto gramaje para estilo deportivo urbano.',119.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(8,1,'Camiseta Performance Pro','camiseta-performance-pro','Camiseta técnica de alto rendimiento con paneles laterales ergonómicos para entrenamientos frecuentes.',129.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(9,2,'Short Sprint Running','short-sprint-running','Short ultraligero para running con aberturas laterales que facilitan cada zancada.',69.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(10,2,'Short Training Core','short-training-core','Short deportivo con cintura elástica reforzada para ejercicios de gimnasio y pesas.',74.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(11,2,'Short Basketball Court','short-basketball-court','Short de básquet de corte amplio en malla respirable que facilita desplazamientos y saltos.',79.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(12,2,'Short DryFit Light','short-dryfit-light','Short de secado rápido con bolsillos laterales profundos para entrenamiento y uso diario.',64.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(13,2,'Short Compression Pro','short-compression-pro','Short de ajuste ceñido que brinda soporte muscular en cuádriceps durante series intensas.',69.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(14,2,'Short Essential Sport','short-essential-sport','Short deportivo de tiro medio y caída recta para distintas rutinas de entrenamiento.',59.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(15,2,'Short Urban Flex','short-urban-flex','Short de estilo urbano con tejido flexible y caída holgada para moverse con total soltura.',89.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(16,2,'Short Running Elite','short-running-elite','Short de competición de 5 pulgadas con malla interior transpirable y bolsillo trasero con cierre.',99.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(17,3,'Jogger Active','jogger-active','Jogger deportivo de ajuste cómodo con puño elástico en tobillo para entrenar y uso cotidiano.',119.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(18,3,'Pantalón Running Track','pantalon-running-track','Pantalón técnico ligero para running con rodilla articulada y perfil entallado.',129.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(19,3,'Jogger Training Slim','jogger-training-slim','Jogger de corte Slim en tejido francés elástico para gimnasio y calentamiento.',109.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(20,3,'Pantalón Deportivo Essential','pantalon-deportivo-essential','Pantalón deportivo de corte clásico recto pensado para comodidad durante todo el día.',119.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(21,3,'Pantalón Térmico Performance','pantalon-termico-performance','Pantalón con interior perchado térmico ligero para entrenamientos al aire libre.',149.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(22,3,'Pantalón Flex Move','pantalon-flex-move','Pantalón de tejido flexible con cintura ajustable que acompaña estiramientos y movilidad.',99.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(23,3,'Jogger Cargo Urban','jogger-cargo-urban','Jogger cargo de estilo urbano con bolsillos laterales con solapa y silueta amplia.',159.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(24,3,'Pantalón Performance Pro','pantalon-performance-pro','Pantalón deportivo de alto rendimiento repelente a salpicaduras para entrenamientos exigentes.',169.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(25,4,'Polo Piqué Club Match','polo-pique-club-match','Polo deportivo en punto piqué transpirable con cuello estructurado para entrenamiento y uso casual.',109.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(26,4,'Polo Ace Dry Tenis','polo-ace-dry-tenis','Polo técnico de secado rápido y corte Slim diseñado para libertad de hombro en deportes de raqueta.',114.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(27,4,'Polo Golf Tour Pro','polo-golf-tour-pro','Polo con protección UV y elasticidad en cuatro direcciones para jornadas prolongadas al aire libre.',124.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(28,4,'Polo Urban Drop Oversize','polo-urban-drop-oversize','Polo de corte Oversize en algodón pesado peinado con caída amplia y hombro relajado.',119.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(29,4,'Polo Active Stretch Slim','polo-active-stretch-slim','Polo entallado con fibra elastomérica que define la silueta del torso sin restar movilidad.',99.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(30,4,'Polo Essential Cotton Sport','polo-essential-cotton-sport','Polo deportivo clásico de tacto fresco y corte recto para uso diario y calentamientos.',89.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(31,4,'Polo Court Performance','polo-court-performance','Polo de alto rendimiento con paneles dorsales ventilados y ajuste atlético.',119.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(32,4,'Polo Relaxed Heavyweight','polo-relaxed-heavyweight','Polo de gramaje superior y corte holgado pensado para un look deportivo contemporáneo.',129.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(33,5,'Casaca Cortavientos Storm','casaca-cortavientos-storm','Casaca cortavientos ultraligera con capucha ajustable y cierre frontal completo para correr con viento.',189.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(34,5,'Casaca Running Aero Shield','casaca-running-aero-shield','Casaca técnica de perfil Slim con ventilación dorsal y puños elásticos que sellan el calor.',199.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(35,5,'Casaca Térmica Pro Track','casaca-termica-pro-track','Casaca de entrenamiento térmico con interior suave y corte atlético ceñido al torso.',219.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(36,5,'Casaca Hoodie Base Loop','casaca-hoodie-base-loop','Casaca con capucha de hombro caído y cuerpo amplio para calentar antes y después de entrenar.',179.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(37,5,'Casaca Impermeable Trail','casaca-impermeable-trail','Casaca impermeable con costuras termoselladas y bolsillos con cierre para rutas de montaña.',239.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(38,5,'Casaca Puffer Ligera Core','casaca-puffer-ligera-core','Casaca acolchada ligera que conserva el calor corporal sin añadir volumen excesivo.',249.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(39,5,'Casaca Urban Track Oversize','casaca-urban-track-oversize','Casaca deportiva de silueta Oversize con cuello alto y caída relajada para uso urbano.',209.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42'),(40,5,'Casaca Essential Zip Sport','casaca-essential-zip-sport','Casaca deportiva versátil de corte Regular con cierre completo y bolsillos laterales.',169.90,'activo','2026-10-10 10:00:00','2026-11-29 19:31:42');
/*!40000 ALTER TABLE `productos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `productos_colores`
--

DROP TABLE IF EXISTS `productos_colores`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `productos_colores` (
  `id_color` int(11) NOT NULL AUTO_INCREMENT,
  `id_producto` int(11) NOT NULL,
  `nombre_color` varchar(100) NOT NULL,
  `abreviatura_color` varchar(16) NOT NULL,
  `nombre_clave` varchar(100) NOT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_color`),
  UNIQUE KEY `uq_color_producto_nombre` (`id_producto`,`nombre_clave`),
  UNIQUE KEY `uq_color_producto_id` (`id_producto`,`id_color`),
  UNIQUE KEY `uq_color_producto_abreviatura` (`id_producto`,`abreviatura_color`),
  CONSTRAINT `fk_color_producto` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=55 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `productos_colores`
--

LOCK TABLES `productos_colores` WRITE;
/*!40000 ALTER TABLE `productos_colores` DISABLE KEYS */;
INSERT INTO `productos_colores` VALUES (1,1,'Negro','NEG','negro','2026-10-10 10:00:00'),(2,2,'Blanco','BLA','blanco','2026-10-10 10:00:00'),(3,3,'Azul marino','AZM','azul-marino','2026-10-10 10:00:00'),(4,4,'Gris','GRI','gris','2026-10-10 10:00:00'),(5,5,'Negro','NEG','negro','2026-10-10 10:00:00'),(6,6,'Blanco','BLA','blanco','2026-10-10 10:00:00'),(7,7,'Negro','NEG','negro','2026-10-10 10:00:00'),(8,7,'Blanco','BLA','blanco','2026-10-10 10:00:00'),(9,8,'Azul marino','AZM','azul-marino','2026-10-10 10:00:00'),(10,8,'Negro','NEG','negro','2026-10-10 10:00:00'),(11,8,'Rojo','ROJ','rojo','2026-10-10 10:00:00'),(12,9,'Negro','NEG','negro','2026-10-10 10:00:00'),(13,10,'Azul marino','AZM','azul-marino','2026-10-10 10:00:00'),(14,11,'Rojo','ROJ','rojo','2026-10-10 10:00:00'),(15,12,'Gris','GRI','gris','2026-10-10 10:00:00'),(16,13,'Negro','NEG','negro','2026-10-10 10:00:00'),(17,14,'Azul marino','AZM','azul-marino','2026-10-10 10:00:00'),(18,15,'Negro','NEG','negro','2026-10-10 10:00:00'),(19,15,'Gris','GRI','gris','2026-10-10 10:00:00'),(20,16,'Azul marino','AZM','azul-marino','2026-10-10 10:00:00'),(21,16,'Negro','NEG','negro','2026-10-10 10:00:00'),(22,16,'Rojo','ROJ','rojo','2026-10-10 10:00:00'),(23,17,'Negro','NEG','negro','2026-10-10 10:00:00'),(24,18,'Azul marino','AZM','azul-marino','2026-10-10 10:00:00'),(25,19,'Gris','GRI','gris','2026-10-10 10:00:00'),(26,20,'Negro','NEG','negro','2026-10-10 10:00:00'),(27,21,'Gris','GRI','gris','2026-10-10 10:00:00'),(28,22,'Beige','BEI','beige','2026-10-10 10:00:00'),(29,23,'Negro','NEG','negro','2026-10-10 10:00:00'),(30,23,'Gris','GRI','gris','2026-10-10 10:00:00'),(31,24,'Azul marino','AZM','azul-marino','2026-10-10 10:00:00'),(32,24,'Negro','NEG','negro','2026-10-10 10:00:00'),(33,24,'Verde oliva','VOL','verde-oliva','2026-10-10 10:00:00'),(34,25,'Azul marino','AZM','azul-marino','2026-10-10 10:00:00'),(35,25,'Blanco','BLA','blanco','2026-10-10 10:00:00'),(36,26,'Blanco','BLA','blanco','2026-10-10 10:00:00'),(37,27,'Verde oliva','VOL','verde-oliva','2026-10-10 10:00:00'),(38,28,'Negro','NEG','negro','2026-10-10 10:00:00'),(39,28,'Beige','BEI','beige','2026-10-10 10:00:00'),(40,29,'Negro','NEG','negro','2026-10-10 10:00:00'),(41,30,'Gris','GRI','gris','2026-10-10 10:00:00'),(42,31,'Rojo','ROJ','rojo','2026-10-10 10:00:00'),(43,31,'Azul marino','AZM','azul-marino','2026-10-10 10:00:00'),(44,32,'Gris','GRI','gris','2026-10-10 10:00:00'),(45,33,'Negro','NEG','negro','2026-10-10 10:00:00'),(46,33,'Beige','BEI','beige','2026-10-10 10:00:00'),(47,34,'Azul marino','AZM','azul-marino','2026-10-10 10:00:00'),(48,35,'Negro','NEG','negro','2026-10-10 10:00:00'),(49,36,'Negro','NEG','negro','2026-10-10 10:00:00'),(50,36,'Gris','GRI','gris','2026-10-10 10:00:00'),(51,37,'Verde oliva','VOL','verde-oliva','2026-10-10 10:00:00'),(52,38,'Azul marino','AZM','azul-marino','2026-10-10 10:00:00'),(53,39,'Beige','BEI','beige','2026-10-10 10:00:00'),(54,40,'Rojo','ROJ','rojo','2026-10-10 10:00:00');
/*!40000 ALTER TABLE `productos_colores` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `productos_imagenes`
--

DROP TABLE IF EXISTS `productos_imagenes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `productos_imagenes` (
  `id_imagen` int(11) NOT NULL AUTO_INCREMENT,
  `id_producto` int(11) NOT NULL,
  `id_color` int(11) NOT NULL,
  `url_imagen` varchar(500) NOT NULL,
  `orden_imagen` smallint(6) NOT NULL DEFAULT 1,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `principal_imagen` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_imagen`),
  KEY `idx_producto_imagen_producto` (`id_producto`),
  KEY `idx_imagen_color_orden` (`id_color`,`principal_imagen`,`orden_imagen`),
  KEY `fk_imagen_color_producto` (`id_producto`,`id_color`),
  CONSTRAINT `fk_imagen_color_producto` FOREIGN KEY (`id_producto`, `id_color`) REFERENCES `productos_colores` (`id_producto`, `id_color`) ON DELETE CASCADE,
  CONSTRAINT `fk_producto_imagen_producto` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=55 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `productos_imagenes`
--

LOCK TABLES `productos_imagenes` WRITE;
/*!40000 ALTER TABLE `productos_imagenes` DISABLE KEYS */;
INSERT INTO `productos_imagenes` VALUES (1,1,1,'camiseta-aero-dry-negro.jpg',1,'2026-10-10 10:00:00',1),(2,2,2,'camiseta-training-core-blanco.jpg',1,'2026-10-10 10:00:00',1),(3,3,3,'camiseta-flex-motion-azul-marino.jpg',1,'2026-10-10 10:00:00',1),(4,4,4,'camiseta-tech-breath-gris.jpg',1,'2026-10-10 10:00:00',1),(5,5,5,'camiseta-compression-active-negro.jpg',1,'2026-10-10 10:00:00',1),(6,6,6,'camiseta-essential-fit-blanco.jpg',1,'2026-10-10 10:00:00',1),(7,7,7,'camiseta-urban-oversize-negro.jpg',1,'2026-10-10 10:00:00',1),(8,7,8,'camiseta-urban-oversize-blanco.jpg',1,'2026-10-10 10:00:00',1),(9,8,9,'camiseta-performance-pro-azul-marino.jpg',1,'2026-10-10 10:00:00',1),(10,8,10,'camiseta-performance-pro-negro.jpg',1,'2026-10-10 10:00:00',1),(11,8,11,'camiseta-performance-pro-rojo.jpg',1,'2026-10-10 10:00:00',1),(12,9,12,'short-sprint-running-negro.jpg',1,'2026-10-10 10:00:00',1),(13,10,13,'short-training-core-azul-marino.jpg',1,'2026-10-10 10:00:00',1),(14,11,14,'short-basketball-court-rojo.jpg',1,'2026-10-10 10:00:00',1),(15,12,15,'short-dryfit-light-gris.jpg',1,'2026-10-10 10:00:00',1),(16,13,16,'short-compression-pro-negro.jpg',1,'2026-10-10 10:00:00',1),(17,14,17,'short-essential-sport-azul-marino.jpg',1,'2026-10-10 10:00:00',1),(18,15,18,'short-urban-flex-negro.jpg',1,'2026-10-10 10:00:00',1),(19,15,19,'short-urban-flex-gris.jpg',1,'2026-10-10 10:00:00',1),(20,16,20,'short-running-elite-azul-marino.jpg',1,'2026-10-10 10:00:00',1),(21,16,21,'short-running-elite-negro.jpg',1,'2026-10-10 10:00:00',1),(22,16,22,'short-running-elite-rojo.jpg',1,'2026-10-10 10:00:00',1),(23,17,23,'jogger-active-negro.jpg',1,'2026-10-10 10:00:00',1),(24,18,24,'pantalon-running-track-azul-marino.jpg',1,'2026-10-10 10:00:00',1),(25,19,25,'jogger-training-slim-gris.jpg',1,'2026-10-10 10:00:00',1),(26,20,26,'pantalon-deportivo-essential-negro.jpg',1,'2026-10-10 10:00:00',1),(27,21,27,'pantalon-termico-performance-gris.jpg',1,'2026-10-10 10:00:00',1),(28,22,28,'pantalon-flex-move-beige.jpg',1,'2026-10-10 10:00:00',1),(29,23,29,'jogger-cargo-urban-negro.jpg',1,'2026-10-10 10:00:00',1),(30,23,30,'jogger-cargo-urban-gris.jpg',1,'2026-10-10 10:00:00',1),(31,24,31,'pantalon-performance-pro-azul-marino.jpg',1,'2026-10-10 10:00:00',1),(32,24,32,'pantalon-performance-pro-negro.jpg',1,'2026-10-10 10:00:00',1),(33,24,33,'pantalon-performance-pro-verde-oliva.jpg',1,'2026-10-10 10:00:00',1),(34,25,34,'polo-pique-club-match-azul-marino.jpg',1,'2026-10-10 10:00:00',1),(35,25,35,'polo-pique-club-match-blanco.jpg',1,'2026-10-10 10:00:00',1),(36,26,36,'polo-ace-dry-tenis-blanco.jpg',1,'2026-10-10 10:00:00',1),(37,27,37,'polo-golf-tour-pro-verde-oliva.jpg',1,'2026-10-10 10:00:00',1),(38,28,38,'polo-urban-drop-oversize-negro.jpg',1,'2026-10-10 10:00:00',1),(39,28,39,'polo-urban-drop-oversize-beige.jpg',1,'2026-10-10 10:00:00',1),(40,29,40,'polo-active-stretch-slim-negro.jpg',1,'2026-10-10 10:00:00',1),(41,30,41,'polo-essential-cotton-sport-gris.jpg',1,'2026-10-10 10:00:00',1),(42,31,42,'polo-court-performance-rojo.jpg',1,'2026-10-10 10:00:00',1),(43,31,43,'polo-court-performance-azul-marino.jpg',1,'2026-10-10 10:00:00',1),(44,32,44,'polo-relaxed-heavyweight-gris.jpg',1,'2026-10-10 10:00:00',1),(45,33,45,'casaca-cortavientos-storm-negro.jpg',1,'2026-10-10 10:00:00',1),(46,33,46,'casaca-cortavientos-storm-beige.jpg',1,'2026-10-10 10:00:00',1),(47,34,47,'casaca-running-aero-shield-azul-marino.jpg',1,'2026-10-10 10:00:00',1),(48,35,48,'casaca-termica-pro-track-negro.jpg',1,'2026-10-10 10:00:00',1),(49,36,49,'casaca-hoodie-base-loop-negro.jpg',1,'2026-10-10 10:00:00',1),(50,36,50,'casaca-hoodie-base-loop-gris.jpg',1,'2026-10-10 10:00:00',1),(51,37,51,'casaca-impermeable-trail-verde-oliva.jpg',1,'2026-10-10 10:00:00',1),(52,38,52,'casaca-puffer-ligera-core-azul-marino.jpg',1,'2026-10-10 10:00:00',1),(53,39,53,'casaca-urban-track-oversize-beige.jpg',1,'2026-10-10 10:00:00',1),(54,40,54,'casaca-essential-zip-sport-rojo.jpg',1,'2026-10-10 10:00:00',1);
/*!40000 ALTER TABLE `productos_imagenes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `productos_variantes`
--

DROP TABLE IF EXISTS `productos_variantes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `productos_variantes` (
  `id_variante` int(11) NOT NULL AUTO_INCREMENT,
  `id_producto` int(11) NOT NULL,
  `id_color` int(11) NOT NULL,
  `talla_variante` enum('XS','S','M','L','XL','XXL') NOT NULL,
  `corte_variante` enum('No aplica','Slim','Regular','Oversize') NOT NULL DEFAULT 'No aplica',
  `sku_variante` varchar(50) NOT NULL,
  `stock_variante` int(11) NOT NULL DEFAULT 0,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_variante`),
  UNIQUE KEY `uq_sku_variante` (`sku_variante`),
  UNIQUE KEY `uq_variante_combinacion` (`id_producto`,`id_color`,`talla_variante`,`corte_variante`),
  UNIQUE KEY `uq_variante_sku` (`sku_variante`),
  KEY `idx_variante_producto` (`id_producto`),
  CONSTRAINT `fk_variante_color_producto` FOREIGN KEY (`id_producto`, `id_color`) REFERENCES `productos_colores` (`id_producto`, `id_color`),
  CONSTRAINT `fk_variante_producto` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=325 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `productos_variantes`
--

LOCK TABLES `productos_variantes` WRITE;
/*!40000 ALTER TABLE `productos_variantes` DISABLE KEYS */;
INSERT INTO `productos_variantes` VALUES (1,1,1,'XS','Regular','KLO-0001-NEG-XS-REG',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(2,1,1,'S','Regular','KLO-0001-NEG-S-REG',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(3,1,1,'M','Regular','KLO-0001-NEG-M-REG',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(4,1,1,'L','Regular','KLO-0001-NEG-L-REG',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(5,1,1,'XL','Regular','KLO-0001-NEG-XL-REG',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(6,1,1,'XXL','Regular','KLO-0001-NEG-XXL-REG',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(7,2,2,'XS','Regular','KLO-0002-BLA-XS-REG',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(8,2,2,'S','Regular','KLO-0002-BLA-S-REG',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(9,2,2,'M','Regular','KLO-0002-BLA-M-REG',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(10,2,2,'L','Regular','KLO-0002-BLA-L-REG',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(11,2,2,'XL','Regular','KLO-0002-BLA-XL-REG',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(12,2,2,'XXL','Regular','KLO-0002-BLA-XXL-REG',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(13,3,3,'XS','Slim','KLO-0003-AZM-XS-SLM',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(14,3,3,'S','Slim','KLO-0003-AZM-S-SLM',2,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(15,3,3,'M','Slim','KLO-0003-AZM-M-SLM',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(16,3,3,'L','Slim','KLO-0003-AZM-L-SLM',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(17,3,3,'XL','Slim','KLO-0003-AZM-XL-SLM',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(18,3,3,'XXL','Slim','KLO-0003-AZM-XXL-SLM',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(19,4,4,'XS','Regular','KLO-0004-GRI-XS-REG',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(20,4,4,'S','Regular','KLO-0004-GRI-S-REG',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(21,4,4,'M','Regular','KLO-0004-GRI-M-REG',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(22,4,4,'L','Regular','KLO-0004-GRI-L-REG',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(23,4,4,'XL','Regular','KLO-0004-GRI-XL-REG',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(24,4,4,'XXL','Regular','KLO-0004-GRI-XXL-REG',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(25,5,5,'XS','Slim','KLO-0005-NEG-XS-SLM',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(26,5,5,'S','Slim','KLO-0005-NEG-S-SLM',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(27,5,5,'M','Slim','KLO-0005-NEG-M-SLM',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(28,5,5,'L','Slim','KLO-0005-NEG-L-SLM',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(29,5,5,'XL','Slim','KLO-0005-NEG-XL-SLM',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(30,5,5,'XXL','Slim','KLO-0005-NEG-XXL-SLM',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(31,6,6,'XS','Regular','KLO-0006-BLA-XS-REG',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(32,6,6,'S','Regular','KLO-0006-BLA-S-REG',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(33,6,6,'M','Regular','KLO-0006-BLA-M-REG',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(34,6,6,'L','Regular','KLO-0006-BLA-L-REG',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(35,6,6,'XL','Regular','KLO-0006-BLA-XL-REG',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(36,6,6,'XXL','Regular','KLO-0006-BLA-XXL-REG',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(37,7,7,'XS','Oversize','KLO-0007-NEG-XS-OVS',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(38,7,7,'S','Oversize','KLO-0007-NEG-S-OVS',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(39,7,7,'M','Oversize','KLO-0007-NEG-M-OVS',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(40,7,7,'L','Oversize','KLO-0007-NEG-L-OVS',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(41,7,7,'XL','Oversize','KLO-0007-NEG-XL-OVS',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(42,7,7,'XXL','Oversize','KLO-0007-NEG-XXL-OVS',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(43,7,8,'XS','Oversize','KLO-0007-BLA-XS-OVS',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(44,7,8,'S','Oversize','KLO-0007-BLA-S-OVS',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(45,7,8,'M','Oversize','KLO-0007-BLA-M-OVS',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(46,7,8,'L','Oversize','KLO-0007-BLA-L-OVS',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(47,7,8,'XL','Oversize','KLO-0007-BLA-XL-OVS',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(48,7,8,'XXL','Oversize','KLO-0007-BLA-XXL-OVS',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(49,8,9,'XS','Slim','KLO-0008-AZM-XS-SLM',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(50,8,9,'S','Slim','KLO-0008-AZM-S-SLM',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(51,8,9,'M','Slim','KLO-0008-AZM-M-SLM',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(52,8,9,'L','Slim','KLO-0008-AZM-L-SLM',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(53,8,9,'XL','Slim','KLO-0008-AZM-XL-SLM',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(54,8,9,'XXL','Slim','KLO-0008-AZM-XXL-SLM',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(55,8,10,'XS','Slim','KLO-0008-NEG-XS-SLM',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(56,8,10,'S','Slim','KLO-0008-NEG-S-SLM',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(57,8,10,'M','Slim','KLO-0008-NEG-M-SLM',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(58,8,10,'L','Slim','KLO-0008-NEG-L-SLM',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(59,8,10,'XL','Slim','KLO-0008-NEG-XL-SLM',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(60,8,10,'XXL','Slim','KLO-0008-NEG-XXL-SLM',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(61,8,11,'XS','Slim','KLO-0008-ROJ-XS-SLM',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(62,8,11,'S','Slim','KLO-0008-ROJ-S-SLM',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(63,8,11,'M','Slim','KLO-0008-ROJ-M-SLM',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(64,8,11,'L','Slim','KLO-0008-ROJ-L-SLM',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(65,8,11,'XL','Slim','KLO-0008-ROJ-XL-SLM',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(66,8,11,'XXL','Slim','KLO-0008-ROJ-XXL-SLM',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(67,9,12,'XS','Regular','KLO-0009-NEG-XS-REG',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(68,9,12,'S','Regular','KLO-0009-NEG-S-REG',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(69,9,12,'M','Regular','KLO-0009-NEG-M-REG',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(70,9,12,'L','Regular','KLO-0009-NEG-L-REG',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(71,9,12,'XL','Regular','KLO-0009-NEG-XL-REG',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(72,9,12,'XXL','Regular','KLO-0009-NEG-XXL-REG',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(73,10,13,'XS','Regular','KLO-0010-AZM-XS-REG',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(74,10,13,'S','Regular','KLO-0010-AZM-S-REG',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(75,10,13,'M','Regular','KLO-0010-AZM-M-REG',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(76,10,13,'L','Regular','KLO-0010-AZM-L-REG',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(77,10,13,'XL','Regular','KLO-0010-AZM-XL-REG',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(78,10,13,'XXL','Regular','KLO-0010-AZM-XXL-REG',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(79,11,14,'XS','Oversize','KLO-0011-ROJ-XS-OVS',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(80,11,14,'S','Oversize','KLO-0011-ROJ-S-OVS',4,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(81,11,14,'M','Oversize','KLO-0011-ROJ-M-OVS',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(82,11,14,'L','Oversize','KLO-0011-ROJ-L-OVS',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(83,11,14,'XL','Oversize','KLO-0011-ROJ-XL-OVS',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(84,11,14,'XXL','Oversize','KLO-0011-ROJ-XXL-OVS',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(85,12,15,'XS','Regular','KLO-0012-GRI-XS-REG',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(86,12,15,'S','Regular','KLO-0012-GRI-S-REG',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(87,12,15,'M','Regular','KLO-0012-GRI-M-REG',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(88,12,15,'L','Regular','KLO-0012-GRI-L-REG',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(89,12,15,'XL','Regular','KLO-0012-GRI-XL-REG',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(90,12,15,'XXL','Regular','KLO-0012-GRI-XXL-REG',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(91,13,16,'XS','Slim','KLO-0013-NEG-XS-SLM',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(92,13,16,'S','Slim','KLO-0013-NEG-S-SLM',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(93,13,16,'M','Slim','KLO-0013-NEG-M-SLM',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(94,13,16,'L','Slim','KLO-0013-NEG-L-SLM',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(95,13,16,'XL','Slim','KLO-0013-NEG-XL-SLM',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(96,13,16,'XXL','Slim','KLO-0013-NEG-XXL-SLM',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(97,14,17,'XS','Regular','KLO-0014-AZM-XS-REG',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(98,14,17,'S','Regular','KLO-0014-AZM-S-REG',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(99,14,17,'M','Regular','KLO-0014-AZM-M-REG',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(100,14,17,'L','Regular','KLO-0014-AZM-L-REG',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(101,14,17,'XL','Regular','KLO-0014-AZM-XL-REG',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(102,14,17,'XXL','Regular','KLO-0014-AZM-XXL-REG',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(103,15,18,'XS','Oversize','KLO-0015-NEG-XS-OVS',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(104,15,18,'S','Oversize','KLO-0015-NEG-S-OVS',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(105,15,18,'M','Oversize','KLO-0015-NEG-M-OVS',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(106,15,18,'L','Oversize','KLO-0015-NEG-L-OVS',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(107,15,18,'XL','Oversize','KLO-0015-NEG-XL-OVS',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(108,15,18,'XXL','Oversize','KLO-0015-NEG-XXL-OVS',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(109,15,19,'XS','Oversize','KLO-0015-GRI-XS-OVS',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(110,15,19,'S','Oversize','KLO-0015-GRI-S-OVS',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(111,15,19,'M','Oversize','KLO-0015-GRI-M-OVS',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(112,15,19,'L','Oversize','KLO-0015-GRI-L-OVS',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(113,15,19,'XL','Oversize','KLO-0015-GRI-XL-OVS',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(114,15,19,'XXL','Oversize','KLO-0015-GRI-XXL-OVS',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(115,16,20,'XS','Slim','KLO-0016-AZM-XS-SLM',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(116,16,20,'S','Slim','KLO-0016-AZM-S-SLM',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(117,16,20,'M','Slim','KLO-0016-AZM-M-SLM',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(118,16,20,'L','Slim','KLO-0016-AZM-L-SLM',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(119,16,20,'XL','Slim','KLO-0016-AZM-XL-SLM',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(120,16,20,'XXL','Slim','KLO-0016-AZM-XXL-SLM',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(121,16,21,'XS','Slim','KLO-0016-NEG-XS-SLM',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(122,16,21,'S','Slim','KLO-0016-NEG-S-SLM',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(123,16,21,'M','Slim','KLO-0016-NEG-M-SLM',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(124,16,21,'L','Slim','KLO-0016-NEG-L-SLM',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(125,16,21,'XL','Slim','KLO-0016-NEG-XL-SLM',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(126,16,21,'XXL','Slim','KLO-0016-NEG-XXL-SLM',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(127,16,22,'XS','Slim','KLO-0016-ROJ-XS-SLM',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(128,16,22,'S','Slim','KLO-0016-ROJ-S-SLM',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(129,16,22,'M','Slim','KLO-0016-ROJ-M-SLM',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(130,16,22,'L','Slim','KLO-0016-ROJ-L-SLM',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(131,16,22,'XL','Slim','KLO-0016-ROJ-XL-SLM',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(132,16,22,'XXL','Slim','KLO-0016-ROJ-XXL-SLM',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(133,17,23,'XS','Regular','KLO-0017-NEG-XS-REG',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(134,17,23,'S','Regular','KLO-0017-NEG-S-REG',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(135,17,23,'M','Regular','KLO-0017-NEG-M-REG',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(136,17,23,'L','Regular','KLO-0017-NEG-L-REG',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(137,17,23,'XL','Regular','KLO-0017-NEG-XL-REG',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(138,17,23,'XXL','Regular','KLO-0017-NEG-XXL-REG',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(139,18,24,'XS','Slim','KLO-0018-AZM-XS-SLM',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(140,18,24,'S','Slim','KLO-0018-AZM-S-SLM',2,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(141,18,24,'M','Slim','KLO-0018-AZM-M-SLM',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(142,18,24,'L','Slim','KLO-0018-AZM-L-SLM',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(143,18,24,'XL','Slim','KLO-0018-AZM-XL-SLM',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(144,18,24,'XXL','Slim','KLO-0018-AZM-XXL-SLM',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(145,19,25,'XS','Slim','KLO-0019-GRI-XS-SLM',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(146,19,25,'S','Slim','KLO-0019-GRI-S-SLM',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(147,19,25,'M','Slim','KLO-0019-GRI-M-SLM',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(148,19,25,'L','Slim','KLO-0019-GRI-L-SLM',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(149,19,25,'XL','Slim','KLO-0019-GRI-XL-SLM',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(150,19,25,'XXL','Slim','KLO-0019-GRI-XXL-SLM',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(151,20,26,'XS','Regular','KLO-0020-NEG-XS-REG',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(152,20,26,'S','Regular','KLO-0020-NEG-S-REG',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(153,20,26,'M','Regular','KLO-0020-NEG-M-REG',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(154,20,26,'L','Regular','KLO-0020-NEG-L-REG',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(155,20,26,'XL','Regular','KLO-0020-NEG-XL-REG',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(156,20,26,'XXL','Regular','KLO-0020-NEG-XXL-REG',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(157,21,27,'XS','Regular','KLO-0021-GRI-XS-REG',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(158,21,27,'S','Regular','KLO-0021-GRI-S-REG',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(159,21,27,'M','Regular','KLO-0021-GRI-M-REG',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(160,21,27,'L','Regular','KLO-0021-GRI-L-REG',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(161,21,27,'XL','Regular','KLO-0021-GRI-XL-REG',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(162,21,27,'XXL','Regular','KLO-0021-GRI-XXL-REG',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(163,22,28,'XS','Regular','KLO-0022-BEI-XS-REG',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(164,22,28,'S','Regular','KLO-0022-BEI-S-REG',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(165,22,28,'M','Regular','KLO-0022-BEI-M-REG',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(166,22,28,'L','Regular','KLO-0022-BEI-L-REG',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(167,22,28,'XL','Regular','KLO-0022-BEI-XL-REG',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(168,22,28,'XXL','Regular','KLO-0022-BEI-XXL-REG',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(169,23,29,'XS','Oversize','KLO-0023-NEG-XS-OVS',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(170,23,29,'S','Oversize','KLO-0023-NEG-S-OVS',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(171,23,29,'M','Oversize','KLO-0023-NEG-M-OVS',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(172,23,29,'L','Oversize','KLO-0023-NEG-L-OVS',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(173,23,29,'XL','Oversize','KLO-0023-NEG-XL-OVS',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(174,23,29,'XXL','Oversize','KLO-0023-NEG-XXL-OVS',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(175,23,30,'XS','Oversize','KLO-0023-GRI-XS-OVS',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(176,23,30,'S','Oversize','KLO-0023-GRI-S-OVS',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(177,23,30,'M','Oversize','KLO-0023-GRI-M-OVS',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(178,23,30,'L','Oversize','KLO-0023-GRI-L-OVS',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(179,23,30,'XL','Oversize','KLO-0023-GRI-XL-OVS',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(180,23,30,'XXL','Oversize','KLO-0023-GRI-XXL-OVS',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(181,24,31,'XS','Slim','KLO-0024-AZM-XS-SLM',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(182,24,31,'S','Slim','KLO-0024-AZM-S-SLM',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(183,24,31,'M','Slim','KLO-0024-AZM-M-SLM',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(184,24,31,'L','Slim','KLO-0024-AZM-L-SLM',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(185,24,31,'XL','Slim','KLO-0024-AZM-XL-SLM',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(186,24,31,'XXL','Slim','KLO-0024-AZM-XXL-SLM',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(187,24,32,'XS','Slim','KLO-0024-NEG-XS-SLM',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(188,24,32,'S','Slim','KLO-0024-NEG-S-SLM',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(189,24,32,'M','Slim','KLO-0024-NEG-M-SLM',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(190,24,32,'L','Slim','KLO-0024-NEG-L-SLM',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(191,24,32,'XL','Slim','KLO-0024-NEG-XL-SLM',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(192,24,32,'XXL','Slim','KLO-0024-NEG-XXL-SLM',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(193,24,33,'XS','Slim','KLO-0024-VOL-XS-SLM',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(194,24,33,'S','Slim','KLO-0024-VOL-S-SLM',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(195,24,33,'M','Slim','KLO-0024-VOL-M-SLM',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(196,24,33,'L','Slim','KLO-0024-VOL-L-SLM',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(197,24,33,'XL','Slim','KLO-0024-VOL-XL-SLM',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(198,24,33,'XXL','Slim','KLO-0024-VOL-XXL-SLM',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(199,25,34,'XS','Regular','KLO-0025-AZM-XS-REG',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(200,25,34,'S','Regular','KLO-0025-AZM-S-REG',3,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(201,25,34,'M','Regular','KLO-0025-AZM-M-REG',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(202,25,34,'L','Regular','KLO-0025-AZM-L-REG',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(203,25,34,'XL','Regular','KLO-0025-AZM-XL-REG',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(204,25,34,'XXL','Regular','KLO-0025-AZM-XXL-REG',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(205,25,35,'XS','Regular','KLO-0025-BLA-XS-REG',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(206,25,35,'S','Regular','KLO-0025-BLA-S-REG',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(207,25,35,'M','Regular','KLO-0025-BLA-M-REG',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(208,25,35,'L','Regular','KLO-0025-BLA-L-REG',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(209,25,35,'XL','Regular','KLO-0025-BLA-XL-REG',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(210,25,35,'XXL','Regular','KLO-0025-BLA-XXL-REG',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(211,26,36,'XS','Slim','KLO-0026-BLA-XS-SLM',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(212,26,36,'S','Slim','KLO-0026-BLA-S-SLM',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(213,26,36,'M','Slim','KLO-0026-BLA-M-SLM',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(214,26,36,'L','Slim','KLO-0026-BLA-L-SLM',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(215,26,36,'XL','Slim','KLO-0026-BLA-XL-SLM',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(216,26,36,'XXL','Slim','KLO-0026-BLA-XXL-SLM',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(217,27,37,'XS','Regular','KLO-0027-VOL-XS-REG',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(218,27,37,'S','Regular','KLO-0027-VOL-S-REG',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(219,27,37,'M','Regular','KLO-0027-VOL-M-REG',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(220,27,37,'L','Regular','KLO-0027-VOL-L-REG',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(221,27,37,'XL','Regular','KLO-0027-VOL-XL-REG',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(222,27,37,'XXL','Regular','KLO-0027-VOL-XXL-REG',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(223,28,38,'XS','Oversize','KLO-0028-NEG-XS-OVS',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(224,28,38,'S','Oversize','KLO-0028-NEG-S-OVS',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(225,28,38,'M','Oversize','KLO-0028-NEG-M-OVS',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(226,28,38,'L','Oversize','KLO-0028-NEG-L-OVS',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(227,28,38,'XL','Oversize','KLO-0028-NEG-XL-OVS',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(228,28,38,'XXL','Oversize','KLO-0028-NEG-XXL-OVS',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(229,28,39,'XS','Oversize','KLO-0028-BEI-XS-OVS',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(230,28,39,'S','Oversize','KLO-0028-BEI-S-OVS',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(231,28,39,'M','Oversize','KLO-0028-BEI-M-OVS',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(232,28,39,'L','Oversize','KLO-0028-BEI-L-OVS',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(233,28,39,'XL','Oversize','KLO-0028-BEI-XL-OVS',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(234,28,39,'XXL','Oversize','KLO-0028-BEI-XXL-OVS',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(235,29,40,'XS','Slim','KLO-0029-NEG-XS-SLM',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(236,29,40,'S','Slim','KLO-0029-NEG-S-SLM',4,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(237,29,40,'M','Slim','KLO-0029-NEG-M-SLM',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(238,29,40,'L','Slim','KLO-0029-NEG-L-SLM',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(239,29,40,'XL','Slim','KLO-0029-NEG-XL-SLM',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(240,29,40,'XXL','Slim','KLO-0029-NEG-XXL-SLM',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(241,30,41,'XS','Regular','KLO-0030-GRI-XS-REG',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(242,30,41,'S','Regular','KLO-0030-GRI-S-REG',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(243,30,41,'M','Regular','KLO-0030-GRI-M-REG',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(244,30,41,'L','Regular','KLO-0030-GRI-L-REG',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(245,30,41,'XL','Regular','KLO-0030-GRI-XL-REG',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(246,30,41,'XXL','Regular','KLO-0030-GRI-XXL-REG',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(247,31,42,'XS','Slim','KLO-0031-ROJ-XS-SLM',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(248,31,42,'S','Slim','KLO-0031-ROJ-S-SLM',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(249,31,42,'M','Slim','KLO-0031-ROJ-M-SLM',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(250,31,42,'L','Slim','KLO-0031-ROJ-L-SLM',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(251,31,42,'XL','Slim','KLO-0031-ROJ-XL-SLM',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(252,31,42,'XXL','Slim','KLO-0031-ROJ-XXL-SLM',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(253,31,43,'XS','Slim','KLO-0031-AZM-XS-SLM',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(254,31,43,'S','Slim','KLO-0031-AZM-S-SLM',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(255,31,43,'M','Slim','KLO-0031-AZM-M-SLM',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(256,31,43,'L','Slim','KLO-0031-AZM-L-SLM',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(257,31,43,'XL','Slim','KLO-0031-AZM-XL-SLM',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(258,31,43,'XXL','Slim','KLO-0031-AZM-XXL-SLM',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(259,32,44,'XS','Oversize','KLO-0032-GRI-XS-OVS',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(260,32,44,'S','Oversize','KLO-0032-GRI-S-OVS',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(261,32,44,'M','Oversize','KLO-0032-GRI-M-OVS',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(262,32,44,'L','Oversize','KLO-0032-GRI-L-OVS',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(263,32,44,'XL','Oversize','KLO-0032-GRI-XL-OVS',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(264,32,44,'XXL','Oversize','KLO-0032-GRI-XXL-OVS',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(265,33,45,'XS','Regular','KLO-0033-NEG-XS-REG',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(266,33,45,'S','Regular','KLO-0033-NEG-S-REG',2,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(267,33,45,'M','Regular','KLO-0033-NEG-M-REG',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(268,33,45,'L','Regular','KLO-0033-NEG-L-REG',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(269,33,45,'XL','Regular','KLO-0033-NEG-XL-REG',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(270,33,45,'XXL','Regular','KLO-0033-NEG-XXL-REG',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(271,33,46,'XS','Regular','KLO-0033-BEI-XS-REG',23,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(272,33,46,'S','Regular','KLO-0033-BEI-S-REG',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(273,33,46,'M','Regular','KLO-0033-BEI-M-REG',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(274,33,46,'L','Regular','KLO-0033-BEI-L-REG',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(275,33,46,'XL','Regular','KLO-0033-BEI-XL-REG',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(276,33,46,'XXL','Regular','KLO-0033-BEI-XXL-REG',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(277,34,47,'XS','Slim','KLO-0034-AZM-XS-SLM',24,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(278,34,47,'S','Slim','KLO-0034-AZM-S-SLM',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(279,34,47,'M','Slim','KLO-0034-AZM-M-SLM',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(280,34,47,'L','Slim','KLO-0034-AZM-L-SLM',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(281,34,47,'XL','Slim','KLO-0034-AZM-XL-SLM',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(282,34,47,'XXL','Slim','KLO-0034-AZM-XXL-SLM',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(283,35,48,'XS','Slim','KLO-0035-NEG-XS-SLM',25,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(284,35,48,'S','Slim','KLO-0035-NEG-S-SLM',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(285,35,48,'M','Slim','KLO-0035-NEG-M-SLM',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(286,35,48,'L','Slim','KLO-0035-NEG-L-SLM',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(287,35,48,'XL','Slim','KLO-0035-NEG-XL-SLM',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(288,35,48,'XXL','Slim','KLO-0035-NEG-XXL-SLM',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(289,36,49,'XS','Oversize','KLO-0036-NEG-XS-OVS',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(290,36,49,'S','Oversize','KLO-0036-NEG-S-OVS',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(291,36,49,'M','Oversize','KLO-0036-NEG-M-OVS',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(292,36,49,'L','Oversize','KLO-0036-NEG-L-OVS',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(293,36,49,'XL','Oversize','KLO-0036-NEG-XL-OVS',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(294,36,49,'XXL','Oversize','KLO-0036-NEG-XXL-OVS',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(295,36,50,'XS','Oversize','KLO-0036-GRI-XS-OVS',14,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(296,36,50,'S','Oversize','KLO-0036-GRI-S-OVS',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(297,36,50,'M','Oversize','KLO-0036-GRI-M-OVS',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(298,36,50,'L','Oversize','KLO-0036-GRI-L-OVS',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(299,36,50,'XL','Oversize','KLO-0036-GRI-XL-OVS',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(300,36,50,'XXL','Oversize','KLO-0036-GRI-XXL-OVS',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(301,37,51,'XS','Regular','KLO-0037-VOL-XS-REG',15,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(302,37,51,'S','Regular','KLO-0037-VOL-S-REG',3,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(303,37,51,'M','Regular','KLO-0037-VOL-M-REG',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(304,37,51,'L','Regular','KLO-0037-VOL-L-REG',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(305,37,51,'XL','Regular','KLO-0037-VOL-XL-REG',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(306,37,51,'XXL','Regular','KLO-0037-VOL-XXL-REG',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(307,38,52,'XS','Regular','KLO-0038-AZM-XS-REG',16,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(308,38,52,'S','Regular','KLO-0038-AZM-S-REG',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(309,38,52,'M','Regular','KLO-0038-AZM-M-REG',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(310,38,52,'L','Regular','KLO-0038-AZM-L-REG',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(311,38,52,'XL','Regular','KLO-0038-AZM-XL-REG',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(312,38,52,'XXL','Regular','KLO-0038-AZM-XXL-REG',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(313,39,53,'XS','Oversize','KLO-0039-BEI-XS-OVS',17,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(314,39,53,'S','Oversize','KLO-0039-BEI-S-OVS',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(315,39,53,'M','Oversize','KLO-0039-BEI-M-OVS',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(316,39,53,'L','Oversize','KLO-0039-BEI-L-OVS',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(317,39,53,'XL','Oversize','KLO-0039-BEI-XL-OVS',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(318,39,53,'XXL','Oversize','KLO-0039-BEI-XXL-OVS',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(319,40,54,'XS','Regular','KLO-0040-ROJ-XS-REG',18,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(320,40,54,'S','Regular','KLO-0040-ROJ-S-REG',19,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(321,40,54,'M','Regular','KLO-0040-ROJ-M-REG',20,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(322,40,54,'L','Regular','KLO-0040-ROJ-L-REG',21,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(323,40,54,'XL','Regular','KLO-0040-ROJ-XL-REG',22,'2026-10-10 10:00:00','2026-11-29 19:31:42'),(324,40,54,'XXL','Regular','KLO-0040-ROJ-XXL-REG',23,'2026-10-10 10:00:00','2026-11-29 19:31:42');
/*!40000 ALTER TABLE `productos_variantes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reembolsos_postventa`
--

DROP TABLE IF EXISTS `reembolsos_postventa`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `reembolsos_postventa` (
  `id_reembolso_postventa` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_solicitud_postventa` int(10) unsigned NOT NULL,
  `importe_reembolso` decimal(10,2) NOT NULL,
  `tipo_reembolso` enum('total','parcial') NOT NULL DEFAULT 'total',
  `estado_reembolso` enum('aprobado','en_proceso','completado') NOT NULL DEFAULT 'aprobado',
  `referencia_reembolso` varchar(100) DEFAULT NULL,
  `fecha_completado` datetime DEFAULT NULL,
  PRIMARY KEY (`id_reembolso_postventa`),
  UNIQUE KEY `uq_reembolso_solicitud` (`id_solicitud_postventa`),
  CONSTRAINT `fk_reembolso_postventa_solicitud` FOREIGN KEY (`id_solicitud_postventa`) REFERENCES `solicitudes_postventa` (`id_solicitud_postventa`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reembolsos_postventa`
--

LOCK TABLES `reembolsos_postventa` WRITE;
/*!40000 ALTER TABLE `reembolsos_postventa` DISABLE KEYS */;
INSERT INTO `reembolsos_postventa` VALUES (1,5,239.90,'total','completado','RF-202611-0005','2026-11-16 22:00:00'),(2,6,119.90,'total','completado','RF-202611-0006','2026-11-20 01:10:00');
/*!40000 ALTER TABLE `reembolsos_postventa` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `secuencias_pedidos`
--

DROP TABLE IF EXISTS `secuencias_pedidos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `secuencias_pedidos` (
  `anio` smallint(5) unsigned NOT NULL,
  `ultimo_secuencial` int(10) unsigned NOT NULL,
  PRIMARY KEY (`anio`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `secuencias_pedidos`
--

LOCK TABLES `secuencias_pedidos` WRITE;
/*!40000 ALTER TABLE `secuencias_pedidos` DISABLE KEYS */;
INSERT INTO `secuencias_pedidos` VALUES (2026,24);
/*!40000 ALTER TABLE `secuencias_pedidos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sistema_configuraciones`
--

DROP TABLE IF EXISTS `sistema_configuraciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sistema_configuraciones` (
  `id_configuracion` int(11) NOT NULL AUTO_INCREMENT,
  `llave_configuracion` varchar(100) NOT NULL,
  `valor_configuracion` text DEFAULT NULL,
  `descripcion_configuracion` varchar(255) DEFAULT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_configuracion`),
  UNIQUE KEY `uq_llave_configuracion` (`llave_configuracion`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sistema_configuraciones`
--

LOCK TABLES `sistema_configuraciones` WRITE;
/*!40000 ALTER TABLE `sistema_configuraciones` DISABLE KEYS */;
INSERT INTO `sistema_configuraciones` VALUES (1,'NOMBRE_SITIO','Kloset Demo','Nombre comercial de la instalación local.','2026-10-05 21:06:01','2026-10-05 21:06:01'),(2,'CORREO_CONTACTO','contacto@kloset.test','Correo ficticio visible en el entorno local.','2026-10-05 21:06:01','2026-10-05 21:06:01'),(3,'TELEFONO_CONTACTO','+51 999 000 000','Teléfono ficticio de demostración.','2026-10-05 21:06:01','2026-10-05 21:06:01'),(4,'inventario.alerta_stock','6','Umbral para mostrar stock crítico.','2026-10-05 21:06:01','2026-10-05 21:06:01'),(5,'tallas.tolerancia_cm','2.5','Holgura al recomendar talla.','2026-10-05 21:06:01','2026-10-05 21:06:01'),(6,'envio.umbral_gratis','0.00','Envío gratis en el entorno local.','2026-10-05 21:06:01','2026-10-05 21:06:01'),(7,'avatar.modelo_base','avatar_base_v3.glb','Modelo base del avatar.','2026-10-05 21:06:01','2026-10-05 21:06:01'),(8,'pagos.pasarela','simulador','Los pagos son siempre simulados.','2026-10-05 21:06:01','2026-10-05 21:06:01');
/*!40000 ALTER TABLE `sistema_configuraciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sistema_migraciones`
--

DROP TABLE IF EXISTS `sistema_migraciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sistema_migraciones` (
  `archivo_migracion` varchar(190) NOT NULL,
  `revision_migracion` int(11) NOT NULL DEFAULT 1,
  `sha256_archivo` char(64) DEFAULT NULL,
  `primera_ejecucion` datetime NOT NULL DEFAULT current_timestamp(),
  `ultima_ejecucion` datetime NOT NULL DEFAULT current_timestamp(),
  `descripcion_migracion` varchar(255) NOT NULL,
  PRIMARY KEY (`archivo_migracion`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sistema_migraciones`
--

LOCK TABLES `sistema_migraciones` WRITE;
/*!40000 ALTER TABLE `sistema_migraciones` DISABLE KEYS */;
/*!40000 ALTER TABLE `sistema_migraciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sistema_modulos`
--

DROP TABLE IF EXISTS `sistema_modulos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sistema_modulos` (
  `id_modulo` int(11) NOT NULL AUTO_INCREMENT,
  `nombre_modulo` varchar(80) NOT NULL,
  `icono_modulo` varchar(60) DEFAULT NULL,
  `orden_modulo` smallint(6) NOT NULL DEFAULT 1,
  `estado_modulo` enum('activo','inactivo') NOT NULL DEFAULT 'activo',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_modulo`),
  UNIQUE KEY `uq_nombre_modulo` (`nombre_modulo`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sistema_modulos`
--

LOCK TABLES `sistema_modulos` WRITE;
/*!40000 ALTER TABLE `sistema_modulos` DISABLE KEYS */;
INSERT INTO `sistema_modulos` VALUES (1,'Catálogo','box',1,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(2,'Ventas','cart',2,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(3,'Sistema','settings',4,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(4,'Resumen','home',0,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(5,'Clientes',NULL,3,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01');
/*!40000 ALTER TABLE `sistema_modulos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sistema_roles`
--

DROP TABLE IF EXISTS `sistema_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sistema_roles` (
  `id_rol` int(11) NOT NULL AUTO_INCREMENT,
  `nombre_rol` varchar(60) NOT NULL,
  `descripcion_rol` varchar(255) DEFAULT NULL,
  `estado_rol` enum('activo','inactivo') NOT NULL DEFAULT 'activo',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_rol`),
  UNIQUE KEY `uq_nombre_rol` (`nombre_rol`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sistema_roles`
--

LOCK TABLES `sistema_roles` WRITE;
/*!40000 ALTER TABLE `sistema_roles` DISABLE KEYS */;
INSERT INTO `sistema_roles` VALUES (1,'Administrador','Acceso total al panel administrativo de Kloset','activo','2026-10-05 09:00:00','2026-11-29 19:31:42'),(2,'Cliente','Usuario cliente de la tienda deportiva Kloset','activo','2026-10-05 09:00:00','2026-11-29 19:31:42'),(3,'Asesor','Atención comercial, consulta de catálogo y seguimiento de pedidos','activo','2026-10-05 09:00:00','2026-11-29 19:31:42');
/*!40000 ALTER TABLE `sistema_roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sistema_secciones`
--

DROP TABLE IF EXISTS `sistema_secciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sistema_secciones` (
  `id_seccion` int(11) NOT NULL AUTO_INCREMENT,
  `id_modulo` int(11) NOT NULL,
  `nombre_seccion` varchar(80) NOT NULL,
  `url_seccion` varchar(150) NOT NULL,
  `orden_seccion` smallint(6) NOT NULL DEFAULT 1,
  `estado_seccion` enum('activo','inactivo') NOT NULL DEFAULT 'activo',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_seccion`),
  UNIQUE KEY `uq_url_seccion` (`url_seccion`),
  KEY `idx_seccion_modulo` (`id_modulo`),
  CONSTRAINT `fk_seccion_modulo` FOREIGN KEY (`id_modulo`) REFERENCES `sistema_modulos` (`id_modulo`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sistema_secciones`
--

LOCK TABLES `sistema_secciones` WRITE;
/*!40000 ALTER TABLE `sistema_secciones` DISABLE KEYS */;
INSERT INTO `sistema_secciones` VALUES (1,4,'Panel','dashboard',0,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(2,1,'Categorías','categorias',1,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(3,1,'Productos','productos',2,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(4,2,'Pedidos','pedidos',1,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(6,3,'Usuarios','usuarios',1,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(7,3,'Configuración','configuracion',3,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(8,1,'Inventario','variantes',3,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(9,2,'Pagos','pagos',3,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(10,2,'Notificaciones','notificaciones',4,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(11,5,'Clientes','clientes',1,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(12,3,'Roles','roles',2,'activo','2026-10-05 21:06:01','2026-10-05 21:06:01'),(13,2,'Devoluciones e incidencias','postventa',5,'activo','2026-11-09 01:08:14','2026-11-09 01:08:14');
/*!40000 ALTER TABLE `sistema_secciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sistema_usuarios`
--

DROP TABLE IF EXISTS `sistema_usuarios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sistema_usuarios` (
  `id_usuario_sistema` int(11) NOT NULL AUTO_INCREMENT,
  `id_rol` int(11) NOT NULL,
  `nombre_usuario_sistema` varchar(120) NOT NULL,
  `correo_usuario_sistema` varchar(150) NOT NULL,
  `telefono_usuario_sistema` varchar(30) DEFAULT NULL,
  `contrasena_usuario_sistema` varchar(255) NOT NULL,
  `estado_usuario_sistema` enum('activo','inactivo') NOT NULL DEFAULT 'activo',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `avisos_pedidos_usuario` tinyint(1) NOT NULL DEFAULT 1,
  `avisos_novedades_usuario` tinyint(1) NOT NULL DEFAULT 0,
  `admin_activo_unico` tinyint(4) GENERATED ALWAYS AS (case when `id_rol` = 1 and `estado_usuario_sistema` = 'activo' then 1 else NULL end) VIRTUAL,
  PRIMARY KEY (`id_usuario_sistema`),
  UNIQUE KEY `uq_correo_usuario_sistema` (`correo_usuario_sistema`),
  UNIQUE KEY `uq_admin_activo_unico` (`admin_activo_unico`),
  KEY `idx_usuario_sistema_rol` (`id_rol`),
  CONSTRAINT `fk_usuario_sistema_rol` FOREIGN KEY (`id_rol`) REFERENCES `sistema_roles` (`id_rol`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sistema_usuarios`
--

LOCK TABLES `sistema_usuarios` WRITE;
/*!40000 ALTER TABLE `sistema_usuarios` DISABLE KEYS */;
INSERT INTO `sistema_usuarios` VALUES (1,1,'Administración Demo Kloset','admin.demo@kloset.test','999111222','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-10-05 09:00:00','2026-11-29 20:48:50',1,0,1),(2,2,'Andrea Salazar','andrea.salazar@clientes.kloset.test','987110201','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-10-10 10:15:00','2026-11-29 20:48:50',1,1,NULL),(3,2,'Bruno Paredes','bruno.paredes@clientes.kloset.test','987110202','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-10-12 11:30:00','2026-11-29 20:48:50',1,0,NULL),(4,2,'Camila Rojas','camila.rojas@clientes.kloset.test','987110203','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-10-14 14:20:00','2026-11-29 20:48:50',1,1,NULL),(5,2,'Daniel Huamán','daniel.huaman@clientes.kloset.test','987110204','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-10-15 16:40:00','2026-11-29 20:48:50',1,0,NULL),(6,2,'Fernanda Castillo','fernanda.castillo@clientes.kloset.test','987110205','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-10-18 09:50:00','2026-11-29 20:48:50',1,1,NULL),(7,2,'Gabriel Torres','gabriel.torres@clientes.kloset.test','987110206','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-10-19 12:10:00','2026-11-29 20:48:50',1,0,NULL),(8,2,'Isabel Mendoza','isabel.mendoza@clientes.kloset.test','987110207','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-10-21 15:25:00','2026-11-29 20:48:50',1,0,NULL),(9,2,'Joaquín Vargas','joaquin.vargas@clientes.kloset.test','987110208','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-10-23 17:05:00','2026-11-29 20:48:50',1,1,NULL),(10,2,'Luciana Flores','luciana.flores@clientes.kloset.test','987110209','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-10-25 10:45:00','2026-11-29 20:48:50',1,1,NULL),(11,2,'Mateo Cárdenas','mateo.cardenas@clientes.kloset.test','987110210','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-10-28 13:15:00','2026-11-29 20:48:50',1,0,NULL),(12,2,'Miguel Fernando Mantari Pérez','vegemigue9@gmail.com','912456789','$2y$10$5oMLjeiZgMst7hhRHw.EaebCMRnJ5WOquUnJ34mFwM9FmG5qITdj.','activo','2026-11-02 09:27:24','2026-11-29 19:31:42',1,0,NULL),(13,2,'Valeria Quispe','valeria.quispe@clientes.kloset.test','987110213','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-11-03 11:20:00','2026-11-29 20:48:50',1,1,NULL),(14,2,'Sebastián Navarro','sebastian.navarro@clientes.kloset.test','987110214','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-11-05 15:40:00','2026-11-29 20:48:50',1,0,NULL),(15,2,'Renata Chávez','renata.chavez@clientes.kloset.test','987110215','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-11-07 10:05:00','2026-11-29 20:48:50',1,1,NULL),(16,2,'Diego Alarcón','diego.alarcon@clientes.kloset.test','987110216','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-11-10 18:12:00','2026-11-29 20:48:50',1,0,NULL),(17,2,'Ximena Espinoza','ximena.espinoza@clientes.kloset.test','987110217','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-11-14 09:35:00','2026-11-29 20:48:50',1,1,NULL),(18,2,'Rodrigo Benavides','rodrigo.benavides@clientes.kloset.test','987110218','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-11-18 14:50:00','2026-11-29 20:48:50',1,0,NULL),(19,3,'Carla Mendoza (Asesora)','carla.mendoza@kloset.test','987220101','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-10-08 09:00:00','2026-11-29 20:48:50',1,0,NULL),(20,3,'Sergio Villanueva (Asesor)','sergio.villanueva@kloset.test','987220102','$2y$10$pVQ7LyWnChX70FlKmEjfdeYEqch/UhKquwH2kdvVCmkGPh04//FaK','activo','2026-10-12 09:00:00','2026-11-29 20:48:50',1,0,NULL);
/*!40000 ALTER TABLE `sistema_usuarios` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `solicitudes_postventa`
--

DROP TABLE IF EXISTS `solicitudes_postventa`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `solicitudes_postventa` (
  `id_solicitud_postventa` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_usuario_sistema` int(11) NOT NULL,
  `id_pedido` int(11) NOT NULL,
  `tipo_solicitud` enum('reembolso','cambio') NOT NULL,
  `estado_solicitud` enum('pendiente_revision','en_revision','aprobada','en_proceso','completada','rechazada','reembolso_en_proceso','cambio_en_preparacion','cambio_en_reparto') NOT NULL DEFAULT 'pendiente_revision',
  `motivo_solicitud` varchar(120) NOT NULL,
  `descripcion_solicitud` text NOT NULL,
  `importe_aprobado` decimal(10,2) DEFAULT NULL,
  `motivo_rechazo` varchar(500) DEFAULT NULL,
  `id_admin_resolucion` int(11) DEFAULT NULL,
  `fecha_resolucion` datetime DEFAULT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_solicitud_postventa`),
  KEY `idx_postventa_usuario_fecha` (`id_usuario_sistema`,`fecha_creacion`),
  KEY `idx_postventa_estado_fecha` (`estado_solicitud`,`fecha_creacion`),
  KEY `idx_postventa_pedido` (`id_pedido`),
  KEY `fk_postventa_admin` (`id_admin_resolucion`),
  CONSTRAINT `fk_postventa_admin` FOREIGN KEY (`id_admin_resolucion`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON DELETE SET NULL,
  CONSTRAINT `fk_postventa_pedido` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id_pedido`),
  CONSTRAINT `fk_postventa_usuario` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `solicitudes_postventa`
--

LOCK TABLES `solicitudes_postventa` WRITE;
/*!40000 ALTER TABLE `solicitudes_postventa` DISABLE KEYS */;
INSERT INTO `solicitudes_postventa` VALUES (1,17,16,'cambio','pendiente_revision','Talla ajustada en hombros','Solicito cambio de la Casaca Puffer Ligera Core a una talla más amplia porque me queda justa con polera debajo.',NULL,NULL,NULL,NULL,'2026-11-24 11:20:00','2026-11-29 19:31:45'),(2,18,17,'reembolso','en_revision','Costura lateral suelta','El Polo Court Performance llegó con un pequeño descocido en el borde inferior derecho.',NULL,NULL,NULL,NULL,'2026-11-25 16:40:00','2026-11-29 19:31:45'),(3,2,18,'cambio','cambio_en_reparto','Color distinto al solicitado','Pedí la Casaca Essential Zip Sport y deseo cambiarla por el tono negro de la misma talla.',NULL,NULL,1,'2026-11-26 14:15:00','2026-11-26 10:15:00','2026-11-29 19:31:45'),(4,13,12,'cambio','completada','Cambio por talla M','La Casaca Térmica Pro Track en talla S me quedó ceñida en pecho; se aprobó y entregó el reemplazo.',NULL,NULL,1,'2026-11-15 13:30:00','2026-11-15 09:30:00','2026-11-29 19:31:45'),(5,14,13,'reembolso','completada','Imperfección en cierre frontal','El cierre de la Casaca Impermeable Trail presentaba traba a mitad del recorrido.',239.90,NULL,1,'2026-11-16 18:00:00','2026-11-16 14:00:00','2026-11-29 19:31:45'),(6,16,15,'reembolso','completada','Defecto en cordón de cintura','El Jogger Active llegó con el ojal del cordón desprendido; se procesó el reembolso total.',119.90,NULL,1,'2026-11-19 21:10:00','2026-11-19 17:10:00','2026-11-29 19:31:45'),(7,10,9,'cambio','rechazada','Solicitud fuera de condiciones de etiqueta','La prenda fue presentada sin etiqueta original y con signos de lavado previo.',NULL,'La prenda no conserva su etiqueta de seguridad original requerida para cambios.',1,'2026-11-11 16:00:00','2026-11-11 12:00:00','2026-11-29 19:31:45');
/*!40000 ALTER TABLE `solicitudes_postventa` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `solicitudes_postventa_evidencias`
--

DROP TABLE IF EXISTS `solicitudes_postventa_evidencias`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `solicitudes_postventa_evidencias` (
  `id_evidencia_postventa` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_solicitud_postventa` int(10) unsigned NOT NULL,
  `ruta_evidencia` varchar(255) NOT NULL,
  `tipo_mime_evidencia` varchar(100) NOT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_evidencia_postventa`),
  UNIQUE KEY `uq_postventa_evidencia` (`id_solicitud_postventa`,`ruta_evidencia`),
  CONSTRAINT `fk_postventa_evidencia_solicitud` FOREIGN KEY (`id_solicitud_postventa`) REFERENCES `solicitudes_postventa` (`id_solicitud_postventa`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `solicitudes_postventa_evidencias`
--

LOCK TABLES `solicitudes_postventa_evidencias` WRITE;
/*!40000 ALTER TABLE `solicitudes_postventa_evidencias` DISABLE KEYS */;
INSERT INTO `solicitudes_postventa_evidencias` VALUES (1,1,'http://localhost/app/public_root/uploads/postventa/evidencia-postventa-4.jpg','image/jpeg','2026-11-24 11:20:00'),(2,2,'http://localhost/app/public_root/uploads/postventa/evidencia-postventa-5.jpg','image/jpeg','2026-11-25 16:40:00'),(3,3,'http://localhost/app/public_root/uploads/postventa/evidencia-postventa-1.jpg','image/jpeg','2026-11-26 10:15:00'),(4,4,'http://localhost/app/public_root/uploads/postventa/evidencia-postventa-6.jpg','image/jpeg','2026-11-15 09:30:00'),(5,5,'http://localhost/app/public_root/uploads/postventa/evidencia-postventa-3.jpg','image/jpeg','2026-11-16 14:00:00'),(6,6,'http://localhost/app/public_root/uploads/postventa/evidencia-postventa-2.jpg','image/jpeg','2026-11-19 17:10:00'),(7,7,'http://localhost/app/public_root/uploads/postventa/evidencia-postventa-4.jpg','image/jpeg','2026-11-11 12:00:00');
/*!40000 ALTER TABLE `solicitudes_postventa_evidencias` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `solicitudes_postventa_items`
--

DROP TABLE IF EXISTS `solicitudes_postventa_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `solicitudes_postventa_items` (
  `id_item_postventa` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_solicitud_postventa` int(10) unsigned NOT NULL,
  `id_pedido_item` int(11) NOT NULL,
  `id_variante` int(11) NOT NULL,
  `cantidad` int(10) unsigned NOT NULL,
  `cantidad_reembolsada` int(10) unsigned DEFAULT NULL,
  `importe_item` decimal(10,2) NOT NULL,
  `importe_reembolsado` decimal(10,2) DEFAULT NULL,
  `nombre_producto_compra` varchar(150) NOT NULL,
  `nombre_color_compra` varchar(100) NOT NULL,
  `talla_compra` varchar(10) NOT NULL,
  `corte_compra` varchar(20) NOT NULL,
  `sku_compra` varchar(50) NOT NULL,
  PRIMARY KEY (`id_item_postventa`),
  KEY `idx_postventa_item_solicitud` (`id_solicitud_postventa`),
  KEY `idx_postventa_item_pedido` (`id_pedido_item`),
  KEY `fk_postventa_item_variante` (`id_variante`),
  CONSTRAINT `fk_postventa_item_pedido` FOREIGN KEY (`id_pedido_item`) REFERENCES `pedidos_items` (`id_pedido_item`),
  CONSTRAINT `fk_postventa_item_solicitud` FOREIGN KEY (`id_solicitud_postventa`) REFERENCES `solicitudes_postventa` (`id_solicitud_postventa`) ON DELETE CASCADE,
  CONSTRAINT `fk_postventa_item_variante` FOREIGN KEY (`id_variante`) REFERENCES `productos_variantes` (`id_variante`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `solicitudes_postventa_items`
--

LOCK TABLES `solicitudes_postventa_items` WRITE;
/*!40000 ALTER TABLE `solicitudes_postventa_items` DISABLE KEYS */;
INSERT INTO `solicitudes_postventa_items` VALUES (1,1,22,308,1,NULL,249.90,NULL,'Casaca Puffer Ligera Core','Azul marino','S','Regular','KLO-0038-AZM-S-REG'),(2,2,23,250,1,NULL,119.90,NULL,'Polo Court Performance','Rojo','L','Slim','KLO-0031-ROJ-L-SLM'),(3,3,25,320,1,NULL,169.90,NULL,'Casaca Essential Zip Sport','Rojo','S','Regular','KLO-0040-ROJ-S-REG'),(4,4,18,284,1,NULL,219.90,NULL,'Casaca Térmica Pro Track','Negro','S','Slim','KLO-0035-NEG-S-SLM'),(5,5,19,304,1,1,239.90,239.90,'Casaca Impermeable Trail','Verde oliva','L','Regular','KLO-0037-VOL-L-REG'),(6,6,21,135,1,1,119.90,119.90,'Jogger Active','Negro','M','Regular','KLO-0017-NEG-M-REG'),(7,7,13,278,1,NULL,199.90,NULL,'Casaca Running Aero Shield','Azul marino','S','Slim','KLO-0034-AZM-S-SLM');
/*!40000 ALTER TABLE `solicitudes_postventa_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usuarios_secciones`
--

DROP TABLE IF EXISTS `usuarios_secciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `usuarios_secciones` (
  `id_usuario_sistema` int(11) NOT NULL,
  `id_seccion` int(11) NOT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_usuario_sistema`,`id_seccion`),
  KEY `fk_usuarios_secciones_seccion` (`id_seccion`),
  CONSTRAINT `fk_usuarios_secciones_seccion` FOREIGN KEY (`id_seccion`) REFERENCES `sistema_secciones` (`id_seccion`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_usuarios_secciones_usuario` FOREIGN KEY (`id_usuario_sistema`) REFERENCES `sistema_usuarios` (`id_usuario_sistema`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuarios_secciones`
--

LOCK TABLES `usuarios_secciones` WRITE;
/*!40000 ALTER TABLE `usuarios_secciones` DISABLE KEYS */;
INSERT INTO `usuarios_secciones` VALUES (1,1,'2026-10-05 09:00:00'),(1,2,'2026-10-05 09:00:00'),(1,3,'2026-10-05 09:00:00'),(1,4,'2026-10-05 09:00:00'),(1,6,'2026-10-05 09:00:00'),(1,7,'2026-10-05 09:00:00'),(1,8,'2026-10-05 09:00:00'),(1,9,'2026-10-05 09:00:00'),(1,10,'2026-10-05 09:00:00'),(1,11,'2026-10-05 09:00:00'),(1,12,'2026-10-05 09:00:00'),(1,13,'2026-10-05 09:00:00'),(19,2,'2026-10-08 09:00:00'),(19,3,'2026-10-08 09:00:00'),(19,4,'2026-10-08 09:00:00'),(19,8,'2026-10-08 09:00:00'),(19,9,'2026-10-08 09:00:00'),(19,10,'2026-10-08 09:00:00'),(19,11,'2026-10-08 09:00:00'),(20,2,'2026-10-12 09:00:00'),(20,3,'2026-10-12 09:00:00'),(20,4,'2026-10-12 09:00:00'),(20,8,'2026-10-12 09:00:00'),(20,9,'2026-10-12 09:00:00'),(20,10,'2026-10-12 09:00:00'),(20,11,'2026-10-12 09:00:00');
/*!40000 ALTER TABLE `usuarios_secciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'kloset_bd'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-29 20:48:50
