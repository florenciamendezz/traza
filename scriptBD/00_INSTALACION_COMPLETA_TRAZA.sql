-- ==============================================================================
-- TRAZA - Sistema de Trazabilidad de Programas Analíticos (UNPA-UARG)
-- SCRIPT ÚNICO DE INSTALACIÓN COMPLETA PARA PRODUCCIÓN
-- Compatible con: MariaDB 10.6+ y MySQL 8.0 / 9.5 (phpMyAdmin o consola mysql)
-- ==============================================================================

-- ==============================================================================
-- TRAZA - Sistema de Trazabilidad de Programas Analiticos (UNPA-UARG)
-- Script 02: Estructura completa consolidada de la base de datos bdgef_traza
-- Compatible con MariaDB 10.6+ y MySQL 8.0 / 9.5
-- ==============================================================================

CREATE DATABASE IF NOT EXISTS `bdgef_traza` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `bdgef_traza`;

-- MySQL dump 10.13  Distrib 9.5.0, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: bdgef_traza
-- ------------------------------------------------------
-- Server version	9.5.0

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `asignatura`
--

DROP TABLE IF EXISTS `asignatura`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `asignatura` (
  `id` char(4) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `idDepartamento` int unsigned NOT NULL,
  `idEscuela` int unsigned NOT NULL,
  `es_institucional` bit(1) NOT NULL DEFAULT b'0' COMMENT 'Si es 1, el circuito omite Escuela y comienza directamente en VA',
  `cuatrimestre` enum('1','2','A') NOT NULL DEFAULT '1' COMMENT '1: 1er cuatrimestre, 2: 2do cuatrimestre, A: Anual (plazo 1er cuatrimestre)',
  PRIMARY KEY (`id`),
  KEY `fk_ASIGNATURA_DEPARTAMENTO1_idx` (`idEscuela`),
  KEY `fk_ASIGNATURA_DEPARTAMENTO` (`idDepartamento`),
  CONSTRAINT `fk_ASIGNATURA_DEPARTAMENTO` FOREIGN KEY (`idDepartamento`) REFERENCES `departamento` (`id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_ASIGNATURA_DEPARTAMENTO1` FOREIGN KEY (`idEscuela`) REFERENCES `escuela` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `asignatura_responsable`
--

DROP TABLE IF EXISTS `asignatura_responsable`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `asignatura_responsable` (
  `idAsignatura` char(4) NOT NULL,
  `idProfesor` int unsigned NOT NULL,
  PRIMARY KEY (`idAsignatura`,`idProfesor`),
  KEY `fk_ar_profesor` (`idProfesor`),
  CONSTRAINT `fk_ar_asignatura` FOREIGN KEY (`idAsignatura`) REFERENCES `asignatura` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_ar_profesor` FOREIGN KEY (`idProfesor`) REFERENCES `profesor` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `carrera`
--

DROP TABLE IF EXISTS `carrera`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `carrera` (
  `id` char(3) NOT NULL,
  `nombre` varchar(300) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `carrera_asignatura`
--

DROP TABLE IF EXISTS `carrera_asignatura`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `carrera_asignatura` (
  `idCarrera` varchar(10) NOT NULL,
  `idAsignatura` varchar(20) NOT NULL,
  `activo` bit(1) NOT NULL DEFAULT b'1',
  PRIMARY KEY (`idCarrera`,`idAsignatura`),
  KEY `idAsignatura` (`idAsignatura`),
  CONSTRAINT `carrera_asignatura_ibfk_1` FOREIGN KEY (`idCarrera`) REFERENCES `carrera` (`id`),
  CONSTRAINT `carrera_asignatura_ibfk_2` FOREIGN KEY (`idAsignatura`) REFERENCES `asignatura` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `configuracion_sistema`
--

DROP TABLE IF EXISTS `configuracion_sistema`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `configuracion_sistema` (
  `clave` varchar(100) NOT NULL,
  `valor` varchar(255) NOT NULL,
  `descripcion` text,
  `actualizado_por` int DEFAULT NULL,
  `fecha_actualizacion` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`clave`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `correlativa_de`
--

DROP TABLE IF EXISTS `correlativa_de`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `correlativa_de` (
  `id` int NOT NULL AUTO_INCREMENT,
  `requisito` enum('Regular','Aprobada') DEFAULT NULL,
  `idAsignatura` char(4) NOT NULL,
  `idAsignatura_Correlativa_Anterior` char(4) NOT NULL,
  `idPlan` varchar(10) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_CORRELATIVA_DE_ASIGNATURA1_idx` (`idAsignatura`),
  KEY `fk_CORRELATIVA_DE_ASIGNATURA2_idx` (`idAsignatura_Correlativa_Anterior`),
  KEY `fk_CORRELATIVA_DE_ASIGNATURA3` (`idPlan`),
  CONSTRAINT `fk_CORRELATIVA_DE_ASIGNATURA1` FOREIGN KEY (`idAsignatura`) REFERENCES `asignatura` (`id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_CORRELATIVA_DE_ASIGNATURA2` FOREIGN KEY (`idAsignatura_Correlativa_Anterior`) REFERENCES `asignatura` (`id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_CORRELATIVA_DE_ASIGNATURA3` FOREIGN KEY (`idPlan`) REFERENCES `plan` (`id`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `departamento`
--

DROP TABLE IF EXISTS `departamento`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `departamento` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `escuela`
--

DROP TABLE IF EXISTS `escuela`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `escuela` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `log_informes`
--

DROP TABLE IF EXISTS `log_informes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `log_informes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_usuario` int DEFAULT NULL,
  `email_usuario` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_hora` datetime DEFAULT NULL,
  `tipo_informe` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contenido` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=149 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `permiso`
--

DROP TABLE IF EXISTS `permiso`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `permiso` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ID_PERMISO_IND` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `plan`
--

DROP TABLE IF EXISTS `plan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `plan` (
  `id` varchar(10) NOT NULL,
  `anio_inicio` year NOT NULL,
  `idCarrera` char(3) NOT NULL,
  `anio_fin` year DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_PLAN_CARRERA` (`idCarrera`),
  CONSTRAINT `fk_PLAN_CARRERA` FOREIGN KEY (`idCarrera`) REFERENCES `carrera` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `plan_asignatura`
--

DROP TABLE IF EXISTS `plan_asignatura`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `plan_asignatura` (
  `idPlan` varchar(10) NOT NULL,
  `idAsignatura` char(4) NOT NULL,
  `tieneCorrelativa` bit(1) NOT NULL,
  PRIMARY KEY (`idPlan`,`idAsignatura`),
  KEY `fk_PLAN_ASIGNATURA` (`idAsignatura`),
  CONSTRAINT `fk_PLAN_ASIGNATURA` FOREIGN KEY (`idAsignatura`) REFERENCES `asignatura` (`id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_PLAN_ASIGNATURA_PLAN` FOREIGN KEY (`idPlan`) REFERENCES `plan` (`id`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `plan_pdf`
--

DROP TABLE IF EXISTS `plan_pdf`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `plan_pdf` (
  `nombre` varchar(70) NOT NULL,
  `descripcion` text,
  `ruta` varchar(100) NOT NULL,
  `tamanio` float unsigned NOT NULL,
  PRIMARY KEY (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `profesor`
--

DROP TABLE IF EXISTS `profesor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `profesor` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `dni` int unsigned NOT NULL,
  `nombre` varchar(45) NOT NULL,
  `apellido` varchar(45) NOT NULL,
  `email` varchar(45) NOT NULL,
  `categoria` varchar(45) NOT NULL,
  `preferencias` varchar(45) DEFAULT NULL,
  `idDepartamento` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_PROFESOR_DEPARTAMENTO_idx` (`idDepartamento`),
  CONSTRAINT `fk_PROFESOR_DEPARTAMENTO` FOREIGN KEY (`idDepartamento`) REFERENCES `departamento` (`id`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=83 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `profesor_asignatura`
--

DROP TABLE IF EXISTS `profesor_asignatura`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `profesor_asignatura` (
  `idAsignatura` char(4) NOT NULL,
  `idProfesor` int unsigned NOT NULL,
  `rol` enum('teoria','practica') NOT NULL,
  KEY `fk_PROFESOR_ASIGNATURA_ASIGNATURA1_idx` (`idAsignatura`),
  KEY `fk_PROFESOR_ASIGNATURA_PROFESOR1_idx` (`idProfesor`),
  CONSTRAINT `fk_PROFESOR_ASIGNATURA_ASIGNATURA1` FOREIGN KEY (`idAsignatura`) REFERENCES `asignatura` (`id`),
  CONSTRAINT `fk_PROFESOR_ASIGNATURA_PROFESOR1` FOREIGN KEY (`idProfesor`) REFERENCES `profesor` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `programa`
--

DROP TABLE IF EXISTS `programa`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `programa` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `anio` year NOT NULL,
  `anioCarrera` enum('1','2','3','4','5') NOT NULL,
  `horasTeoria` time NOT NULL,
  `horasPractica` time NOT NULL,
  `horasOtros` time DEFAULT NULL,
  `regimenCursada` enum('A','1','2','O') NOT NULL,
  `observacionesHoras` text,
  `observacionesCursada` text,
  `fundamentacion` text NOT NULL,
  `objetivosGenerales` text NOT NULL,
  `organizacionContenidos` text NOT NULL,
  `criteriosEvaluacion` text NOT NULL,
  `metodologiaPresencial` text NOT NULL,
  `regularizacionPresencial` text NOT NULL,
  `aprobacionPresencial` text NOT NULL,
  `metodologiaSATEP` text NOT NULL,
  `regularizacionSATEP` text NOT NULL,
  `aprobacionSATEP` text NOT NULL,
  `metodologiaLibre` text NOT NULL,
  `aprobacionLibre` text NOT NULL,
  `ubicacion` enum('VA','DPTO') DEFAULT NULL,
  `idAsignatura` char(4) NOT NULL,
  `aprobadoVa` bit(1) DEFAULT NULL,
  `aprobadoDepto` bit(1) DEFAULT NULL,
  `aprobadoEscuela` bit(1) DEFAULT NULL,
  `fechaCarga` date NOT NULL,
  `vigencia` enum('1','2','3') NOT NULL,
  `comentarioVa` text,
  `comentarioDepto` text,
  `comentarioEscuela` text,
  `enRevision` bit(1) DEFAULT NULL,
  `fueDesaprobado` bit(1) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_PROGRAMA_ASIGNATURA_idx` (`idAsignatura`),
  CONSTRAINT `fk_PROGRAMA_ASIGNATURA` FOREIGN KEY (`idAsignatura`) REFERENCES `asignatura` (`id`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `programa_devoluciones`
--

DROP TABLE IF EXISTS `programa_devoluciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `programa_devoluciones` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `id_programa` int unsigned DEFAULT NULL,
  `id_programa_pdf` int DEFAULT NULL,
  `id_usuario` int unsigned NOT NULL,
  `rol_revisor` varchar(50) NOT NULL,
  `fecha` datetime NOT NULL,
  `comentario` text NOT NULL,
  `leido` tinyint(1) DEFAULT '0',
  `resuelto` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fk_devolucion_programa` (`id_programa`),
  KEY `fk_devolucion_programa_pdf` (`id_programa_pdf`),
  CONSTRAINT `fk_devolucion_programa` FOREIGN KEY (`id_programa`) REFERENCES `programa` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_devolucion_programa_pdf` FOREIGN KEY (`id_programa_pdf`) REFERENCES `programa_pdf_detalle` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=38 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `programa_pdf`
--

DROP TABLE IF EXISTS `programa_pdf`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `programa_pdf` (
  `nombre` varchar(70) NOT NULL,
  `anio` year NOT NULL,
  `descripcion` text,
  `ruta` varchar(100) NOT NULL,
  `tamanio` float unsigned NOT NULL,
  PRIMARY KEY (`nombre`,`anio`),
  KEY `fk_PROGRAMA_PDF_ANIO1_idx` (`anio`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `programa_pdf_detalle`
--

DROP TABLE IF EXISTS `programa_pdf_detalle`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `programa_pdf_detalle` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_asignatura` char(4) NOT NULL,
  `anio` int NOT NULL,
  `vigencia` int NOT NULL COMMENT '1: 1 año, 2: 2 años, 3: 3 años',
  `ruta_archivo` varchar(255) NOT NULL,
  `fecha_carga` datetime DEFAULT CURRENT_TIMESTAMP,
  `en_revision` int NOT NULL DEFAULT '0',
  `aprobado_va` bit(1) DEFAULT NULL,
  `aprobado_depto` int DEFAULT NULL,
  `aprobado_va_firma` bit(1) DEFAULT NULL COMMENT 'Segunda aprobacion de VA (firma final, luego del Depto)',
  `subido_por_rol` varchar(50) DEFAULT NULL COMMENT 'profesor|escuela|va|depto|va_firma',
  `fecha_actualizacion` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fecha_ultimo_movimiento_circuito` timestamp NULL DEFAULT NULL COMMENT 'Ultimo cambio real de etapa del circuito',
  `aprobado_escuela` bit(1) DEFAULT NULL,
  `fue_desaprobado` int NOT NULL DEFAULT '0',
  `comentario_desaprobacion` text COMMENT 'Comentario del revisor al desaprobar el programa',
  PRIMARY KEY (`id`),
  KEY `fk_PROGRAMA_PDF_DETALLE_ASIGNATURA` (`id_asignatura`),
  CONSTRAINT `fk_PROGRAMA_PDF_DETALLE_ASIGNATURA` FOREIGN KEY (`id_asignatura`) REFERENCES `asignatura` (`id`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `registro_notificacion`
--

DROP TABLE IF EXISTS `registro_notificacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `registro_notificacion` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `fecha` date NOT NULL,
  `observaciones` text,
  `idProfesor` int unsigned NOT NULL,
  `idAsignatura` char(4) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_REGISTRO_NOTIFICACION_PROFESOR_idx` (`idProfesor`),
  KEY `fk_REGISTRO_NOTIFICACION_ASIGNATURA_idx` (`idAsignatura`),
  CONSTRAINT `fk_REGISTRO_NOTIFICACION_ASIGNATURA` FOREIGN KEY (`idAsignatura`) REFERENCES `asignatura` (`id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_REGISTRO_NOTIFICACION_PROFESOR` FOREIGN KEY (`idProfesor`) REFERENCES `profesor` (`id`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `rol`
--

DROP TABLE IF EXISTS `rol`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rol` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ID_ROL_IND` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `rol_permiso`
--

DROP TABLE IF EXISTS `rol_permiso`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rol_permiso` (
  `id_rol` int NOT NULL,
  `id_permiso` int NOT NULL,
  PRIMARY KEY (`id_rol`,`id_permiso`),
  UNIQUE KEY `ID_ROL_PERMISO_IND` (`id_permiso`,`id_rol`),
  KEY `FKASO_ROL_IND` (`id_rol`),
  KEY `FKASO_PER_idx` (`id_permiso`),
  CONSTRAINT `fk_rol_permiso_permiso` FOREIGN KEY (`id_permiso`) REFERENCES `permiso` (`id`),
  CONSTRAINT `fk_rol_permiso_rol` FOREIGN KEY (`id_rol`) REFERENCES `rol` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `usuario`
--

DROP TABLE IF EXISTS `usuario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuario` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UN_USUARIO` (`email`,`nombre`),
  UNIQUE KEY `ID_USUARIO_IND` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=106 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `usuario_rol`
--

DROP TABLE IF EXISTS `usuario_rol`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuario_rol` (
  `id_usuario` int NOT NULL,
  `id_rol` int NOT NULL,
  PRIMARY KEY (`id_usuario`,`id_rol`),
  UNIQUE KEY `ID_USUARIO_ROL_IND` (`id_rol`,`id_usuario`),
  KEY `FKVIN_USU_IND` (`id_usuario`),
  KEY `FKVIN_ROL_idx` (`id_rol`),
  CONSTRAINT `fk_usuario_rol_rol` FOREIGN KEY (`id_rol`) REFERENCES `rol` (`id`),
  CONSTRAINT `fk_usuario_rol_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping events for database 'bdgef_traza'
--

--
-- Dumping routines for database 'bdgef_traza'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-27 18:39:42

USE `bdgef_traza`;
SET FOREIGN_KEY_CHECKS = 0;
-- Catálogo base `permiso`
INSERT INTO `permiso` VALUES (7,'Usuarios'),(8,'Roles'),(9,'Permisos'),(11,'Salir'),(12,'Ingresar'),(13,'Carreras'),(14,'Planes'),(15,'Asignaturas'),(16,'Profesores'),(17,'Generar Programa PDF'),(18,'Subir Programa Firmado'),(19,'Subir Plan'),(20,'Gestionar Programa'),(21,'Gestionar Bibliografia'),(22,'Seguir Programa'),(23,'Enviar Notificacion'),(24,'Revisar Programa'),(25,'Carga Masiva Programas'),(26,'Generar Informe Gerencial'),(27,'Ver Vigencia de Programas');

-- Catálogo base `rol`
INSERT INTO `rol` VALUES (8,'Administrador'),(9,'Profesor'),(10,'Director de Departamento'),(11,'Vinculación Académica'),(12,'Director de Escuela');

-- Catálogo base `rol_permiso`
INSERT INTO `rol_permiso` VALUES (8,7),(8,8),(8,9),(8,11),(8,16),(9,11),(9,15),(9,17),(9,20),(9,21),(10,11),(10,24),(11,11),(11,13),(11,14),(11,15),(11,16),(11,17),(11,18),(11,19),(11,22),(11,23),(11,24),(11,25),(11,26),(11,27),(12,11),(12,24);
SET FOREIGN_KEY_CHECKS = 1;

-- ==============================================================================
-- TRAZA - Sistema de Trazabilidad de Programas Analiticos (UNPA-UARG)
-- Script 04: Migracion y configuracion base idempotente del circuito TRAZA
-- ==============================================================================

USE `bdgef_traza`;

CREATE TABLE IF NOT EXISTS `configuracion_sistema` (
  `clave` VARCHAR(100) NOT NULL PRIMARY KEY,
  `valor` VARCHAR(255) NOT NULL,
  `descripcion` TEXT NULL,
  `actualizado_por` INT NULL,
  `fecha_actualizacion` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT IGNORE INTO `configuracion_sistema` (`clave`, `valor`, `descripcion`) VALUES
  ('vacancia_escuela', '0', 'Si es 1, el paso de Escuela se saltea y los programas van directo a VA'),
  ('asignaturas_ocultas_panel_va', '', 'Lista de IDs de asignaturas sin programa ocultas en el panel VA, separados por coma'),
  ('plazo_1c_inicio', '11-30', 'Fecha de inicio (MM-DD) del plazo de presentación para 1.° Cuatrimestre y Anuales (30 de noviembre)'),
  ('plazo_1c_fin', '03-30', 'Fecha de cierre (MM-DD) del plazo de presentación para 1.° Cuatrimestre y Anuales (30 de marzo)'),
  ('plazo_2c_inicio', '06-30', 'Fecha de inicio (MM-DD) del plazo de presentación para 2.° Cuatrimestre (30 de junio)'),
  ('plazo_2c_fin', '08-31', 'Fecha de cierre (MM-DD) del plazo de presentación para 2.° Cuatrimestre (31 de agosto)'),
  ('asignaturas_plazo_habilitado', '', 'Lista de códigos de asignaturas con carga excepcional habilitada fuera de plazo por VA, separados por coma');

UPDATE `asignatura` SET `es_institucional` = 1 WHERE `id` IN ('1108', '0901', '1107');

-- ==============================================================================
-- TRAZA - Migración de Jurisdicción (13 Escuelas / 2 Departamentos) y Doble Rol
-- ADR-031 — Compatible con MySQL 8+ y MariaDB 10.6+ (idempotente)
-- ==============================================================================
USE `bdgef_traza`;

-- 1. Ampliar columnas para soportar nombres extensos de seminarios y correos largos
ALTER TABLE `asignatura` MODIFY COLUMN `nombre` VARCHAR(255) NOT NULL;
ALTER TABLE `profesor` MODIFY COLUMN `email` VARCHAR(150) NOT NULL;

-- 2. Agregar columnas de jurisdicción en la tabla usuario si no existen
SET @colEsc := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'usuario' AND COLUMN_NAME = 'idEscuela');
SET @sqlEsc := IF(@colEsc = 0, 'ALTER TABLE `usuario` ADD COLUMN `idEscuela` INT UNSIGNED NULL DEFAULT NULL AFTER `email`', 'SELECT 1');
PREPARE stmtEsc FROM @sqlEsc;
EXECUTE stmtEsc;
DEALLOCATE PREPARE stmtEsc;

SET @colDep := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'usuario' AND COLUMN_NAME = 'idDepartamento');
SET @sqlDep := IF(@colDep = 0, 'ALTER TABLE `usuario` ADD COLUMN `idDepartamento` INT UNSIGNED NULL DEFAULT NULL AFTER `idEscuela`', 'SELECT 1');
PREPARE stmtDep FROM @sqlDep;
EXECUTE stmtDep;
DEALLOCATE PREPARE stmtDep;

-- 3. Normalizar ortografía en catálogo de Escuelas
UPDATE `escuela` SET `nombre` = 'Psicopedagogía' WHERE `id` = 3;

-- 4. Eliminar permisos obsoletos heredados de VASPA
DELETE FROM `rol_permiso`
WHERE `id_permiso` IN (
    SELECT `id` FROM `permiso`
    WHERE `nombre` IN ('Gestionar Programa', 'Gestionar Bibliografia', 'Seguir Programa', 'Carga Masiva Programas', 'Ver Vigencia de Programas')
);
DELETE FROM `permiso`
WHERE `nombre` IN ('Gestionar Programa', 'Gestionar Bibliografia', 'Seguir Programa', 'Carga Masiva Programas', 'Ver Vigencia de Programas');

-- ==============================================================================
-- TRAZA - Carga Oficial de Producción UNPA-UARG (Correos institucionales @uarg.unpa.edu.ar)
-- Generado el: 2026-12-01
-- ==============================================================================
USE `bdgef_traza`;
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE `programa_devoluciones`;
TRUNCATE TABLE `programa_pdf_detalle`;
TRUNCATE TABLE `programa`;
TRUNCATE TABLE `registro_notificacion`;
TRUNCATE TABLE `log_informes`;
TRUNCATE TABLE `plan_pdf`;
UPDATE `configuracion_sistema` SET `valor` = '0' WHERE `clave` = 'vacancia_escuela';
UPDATE `configuracion_sistema` SET `valor` = '' WHERE `clave` = 'asignaturas_ocultas_panel_va';
TRUNCATE TABLE `asignatura_responsable`;
TRUNCATE TABLE `profesor_asignatura`;
TRUNCATE TABLE `plan_asignatura`;
TRUNCATE TABLE `carrera_asignatura`;
TRUNCATE TABLE `plan`;
TRUNCATE TABLE `asignatura`;
TRUNCATE TABLE `profesor`;
TRUNCATE TABLE `usuario_rol`;
TRUNCATE TABLE `usuario`;

INSERT INTO `departamento` (`id`, `nombre`) VALUES (1, 'Ciencias Exactas y Naturales') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `departamento` (`id`, `nombre`) VALUES (2, 'Ciencias Sociales') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `escuela` (`id`, `nombre`) VALUES (1, 'Enfermería') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `escuela` (`id`, `nombre`) VALUES (2, 'Historia') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `escuela` (`id`, `nombre`) VALUES (3, 'Psicopedagogía') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `escuela` (`id`, `nombre`) VALUES (4, 'Trabajo Social') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `escuela` (`id`, `nombre`) VALUES (5, 'Administración y Economía') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `escuela` (`id`, `nombre`) VALUES (6, 'Recursos Naturales') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `escuela` (`id`, `nombre`) VALUES (7, 'Ingeniería y Prevención de Riesgos') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `escuela` (`id`, `nombre`) VALUES (8, 'Sistemas e Informática') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `escuela` (`id`, `nombre`) VALUES (9, 'Comunicación') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `escuela` (`id`, `nombre`) VALUES (10, 'Letras') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `escuela` (`id`, `nombre`) VALUES (11, 'Ciencias Básicas y Exactas') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `escuela` (`id`, `nombre`) VALUES (12, 'Turismo') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `escuela` (`id`, `nombre`) VALUES (13, 'Geografía, Ordenamiento Territorial y Geoinformación') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);

INSERT INTO `carrera` (`id`, `nombre`) VALUES ('001', 'Profesorado en Letras') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('003', 'Profesorado en Historia') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('004', 'Profesorado en Geografía') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('016', 'Analista de Sistemas') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('023', 'Ingeniería en Recursos Naturales Renovables') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('045', 'Licenciatura en Psicopedagogía') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('049', 'Profesorado en Matemática') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('060', 'Licenciatura en Letras') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('061', 'Licenciatura en Turismo') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('062', 'Tecnicatura Universitaria en Turismo') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('064', 'Licenciatura en Geografía') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('069', 'Ingeniería Química') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('072', 'Licenciatura en Sistemas') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('074', 'Licenciatura en Trabajo Social') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('076', 'Tecnicatura Universitaria en Acompañamiento Terapéutico') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('912', 'Tecnicatura Universitaria en Gestión de las Organizaciones') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('913', 'Licenciatura en Administración') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('914', 'Profesorado en Gestión de las Organizaciones') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('918', 'Licenciatura en Comunicación Social') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('093', 'Licenciatura en Enfermería') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);
INSERT INTO `carrera` (`id`, `nombre`) VALUES ('096', 'Licenciatura en Historia') ON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`);

INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('001P1', 2017, '001', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('003P1', 2000, '003', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('004P1', 2006, '004', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('023P1', 2008, '023', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('045P1', 2006, '045', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('049P1', 2006, '049', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('060P1', 2018, '060', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('061P1', 2005, '061', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('062P1', 2005, '062', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('064P1', 2006, '064', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('074P1', 2007, '074', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('076P1', 2012, '076', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('912P1', 2001, '912', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('913P1', 2001, '913', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('914P1', 2001, '914', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('918P1', 2007, '918', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('093P1', 2019, '093', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('069P2', 2023, '069', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('016P2', 2023, '016', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('072P2', 2023, '072', NULL);
INSERT INTO `plan` (`id`, `anio_inicio`, `idCarrera`, `anio_fin`) VALUES ('096P1', 2020, '096', NULL);

INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0003', 'Antropología Sociocultural', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0008', 'Herramientas de Informática', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0012', 'Introducción al Conocimiento Científico', 2, 6, b'1');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0014', 'Problemática de la Ciencia Histórica', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0034', 'Historia Antigua', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0070', 'Algebra Lineal', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0139', 'Informática', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0242', 'Estética', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0318', 'Teoría del Aprendizaje', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0324', 'Biología General', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0387', 'Matemática I', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0388', 'Sistemas Naturales', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0390', 'Matemática II', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0391', 'Principios de Geología', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0392', 'Administración Estratégica', 2, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0393', 'Estadística y Diseño Experimental', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0394', 'Fundamentos de Limnologia y Oceanografía', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0395', 'Economía General', 2, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0396', 'Botánica', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0397', 'Zoología', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0398', 'Genética', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0399', 'Física Aplicada', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0402', 'Ecología', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0403', 'Nutrición Animal', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0404', 'Edafología', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0406', 'Acuicultura', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0407', 'Cartografía y Teledetección', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0408', 'Relación Suelo-Planta-Animal', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0409', 'Manejo de Fauna', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0410', 'Manejo de Bosques', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0413', 'Forrajes', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0415', 'Formulación de Proyectos', 2, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0416', 'Tecnología Pesquera', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0417', 'Producción Ovina', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0418', 'Producción Bovina', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0421', 'Idioma moderno (Francés o Inglés)', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0424', 'Idioma moderno (Francés o Inglés)', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0425', 'Dinámica Poblacional', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0431', 'Idioma Ingles', 2, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0432', 'Forestación y Viveros', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0433', 'Frutihorticultura', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0439', 'Historia Americana y Argentina Contemporánea', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0442', 'Comunicación Educativa', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0444', 'Lenguaje de los Medios de Comunicación', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0453', 'Idioma moderno (Ingles)', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0901', 'Análisis y Producción del Discurso', 2, 10, b'1');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0902', 'Lógica', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0903', 'Aprendizaje (A)', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0904', 'Geometría I', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0906', 'Fundamentos Bioneurologicos del Aprendizaje', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0907', 'Seminario de Introducción a la Psicopedagogía', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0909', 'Teoría Psicoanalítica', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0910', 'Neuropsiquiatría', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0911', 'Problemática en Salud', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0912', 'Seminario: Psicosocio-lingüística', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0913', 'Educación Formal I', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0914', 'Teoría Psicosocial', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0917', 'Educación Formal II', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0919', 'Teoría y Metodología de la Investigación en Ciencias Sociales', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0921', 'Educación Formal III', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0923', 'Seminario: Necesidades Educativas Especiales', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0925', 'Seminario de Familia', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0926', 'Orientación Educacional y Vocación Ocupacional (A)', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0927', 'Seminario de Análisis Institucional', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0929', 'Enseñanza y Curriculum', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0933', 'Teoría de Grafos y Programación Lineal', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('0967', 'Análisis Político y Organizacional del Sistema Educativo', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1018', 'Teoría y Análisis Literario', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1019', 'Literatura de Masas', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1020', 'Lingüística I', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1021', 'Literatura Griega I', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1022', 'Literatura Griega II', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1023', 'Lengua y Cultura Latinas I', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1025', 'Literatura Francesa', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1026', 'Lengua y Culturas Latinas II', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1027', 'Taller de Escritura', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1030', 'Literatura Latinoamericana I', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1031', 'Lingüística II', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1032', 'Literatura Argentina I', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1033', 'Seminario de Teoría Literaria', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1034', 'Literatura Latinoamericana II', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1035', 'Literatura Inglesa y Norteamericana', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1036', 'Seminario de Lingüística', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1037', 'Literatura Argentina II', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1038', 'Seminario de Literatura', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1039', 'Historia de la Lengua', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1064', 'Teoría Política', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1065', 'Procesos Culturales Comparados en la Prehistoria', 1, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1066', 'Arte y Medios', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1067', 'Metodología y Técnicas de Investigación en Historia', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1068', 'Problemática de Derechos Humanos', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1069', 'Historia Americana I', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1070', 'Seminario de Cultura y Sociedad', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1071', 'Seminario de Economía y Sociedad', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1072', 'Historia Americana II', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1073', 'Historia Argentina I', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1074', 'Historiografía Contemporánea', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1075', 'Historia Americana III', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1076', 'Historia Argentina II', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1077', 'Historia del Siglo XX', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1078', 'Didáctica Especial de la Historia', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1079', 'Historiografía Americana y Argentina', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1080', 'Geografía General', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1103', 'Taller de Practica Docente (A)', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1107', 'Introducción al Conocimiento Científico', 2, 10, b'1');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1108', 'Ciencia, Universidad y Sociedad', 2, 10, b'1');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1122', 'Problemática Educativa', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1127', 'Sistemas Contables I', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1133', 'Administración I', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1134', 'Derecho Empresarial I', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1135', 'Comportamiento Organizacional', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1136', 'Administración II', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1137', 'Economía I', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1138', 'Calculo Financiero', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1139', 'Sistemas Contables II', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1141', 'Comercialización I', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1142', 'Derecho Empresarial II', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1143', 'Técnica Impositiva', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1144', 'Seminario de Gestión de las Organizaciones', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1145', 'Nivel de Ofimatica', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1147', 'Optativa / Electiva', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1149', 'Economía II', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1150', 'Costos', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1151', 'Informática para la Gestión', 1, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1152', 'Gestión de Operaciones', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1153', 'Administración Financiera', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1154', 'Administración de Recursos Humanos', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1155', 'Modelos de Decisión', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1156', 'Optativa II', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1158', 'Comercialización II', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1159', 'Formulación y Evaluación de Proyectos', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1160', 'Administración III', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1161', 'Optativa III', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1163', 'Dirección General', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1164', 'Optativa 4', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1166', 'Optativa 5', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1168', 'Seminario de Administración', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1196', 'Idioma moderno Ingles', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1197', 'Didáctica de las Ciencias Económicas y Empresariales', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1199', 'Idioma moderno Francés', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1208', 'Ingles (Interpretacion de Textos)', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1221', 'Estadística', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1227', 'Psicología Evolutiva', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1233', 'Historia Medieval', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1234', 'Gramática Española', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1235', 'Historia Moderna', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1236', 'Historia Contemporánea', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1237', 'Taller de Práctica Docente', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1245', 'Seminario Optativo de Historia Regional', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1249', 'Sociología General', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1250', 'Economía General', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1257', 'Biogeografía', 1, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1259', 'Geografía de la Población', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1261', 'Hidrografía', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1262', 'Climatología', 1, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1264', 'Psicología Evolutiva (A)', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1265', 'Residencia Profesional', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1267', 'Didáctica Especial', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1279', 'Sociología de la Educación', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1284', 'Taller de Práctica Docente', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1287', 'Introducción a la Psicología', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1290', 'Práctica Profesional', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1293', 'Optativa 2', 2, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1345', 'Inteligencia Artificial', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1367', 'Optativa Higiene y Seguridad Industrial', 1, 5, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1374', 'Teoría de la Comunicación I', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1375', 'Taller de Nuevas Tecnologías de la Comunicación', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1376', 'Taller de Producción Escrita', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1377', 'Semiótica', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1378', 'Teoría de la Comunicación II', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1379', 'Comunicación Gráfica y Taller I', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1380', 'Comunicación Radiofónica y Taller I', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1381', 'Taller de Diseño Gráfico y Fotografía', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1382', 'Comunicación Gráfica y Taller II', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1383', 'Comunicación Radiofónica y Taller II', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1384', 'Ingles I', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1385', 'Seminario de Comunicación Estratégica', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1386', 'Comunicación Audiovisual y Taller I', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1387', 'Optativa', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1388', 'Comunicación Audiovisual y Taller II', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1389', 'Optativa 2', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1390', 'Metodología de la Investigación en Comunicación', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1391', 'Ingles II', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1392', 'Opinión Publica', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1393', 'Seminario de Tesis', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1394', 'Seminario de Pensamiento Contemporáneo', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1395', 'Optativa 3', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1397', 'Práctica Profesional', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1406', 'Sociología General', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1407', 'Introducción a los Medios Masivos', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1408', 'Publicidad, Propaganda y Taller', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1409', 'Seminario de Investigación Periodística', 2, 9, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1436', 'Interpretación Ambiental y del Patrimonio: Circuitos II', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1437', 'Aspectos Políticos y Socioeconómicos del Turismo', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1438', 'Sociología', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1439', 'Ingles III (A)', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1440', 'Legislación Turística, Patrimonial y Ambiental', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1441', 'Geografía Turística: Evaluación del Impacto Ambiental', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1442', 'Mercadotecnia, Marketing y Promoción Turística', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1443', 'Práctica Profesional I', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1444', 'Planificación y Desarrollo Turístico', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1445', 'Ingles IV (A)', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1446', 'Teoría Turística (A)', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1447', 'Formulación y Evaluación de Proyectos Turisticos (A)', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1448', 'Conservación de Sitios Culturales, Arqueológicos y Paleontológicos (A)', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1449', 'Conservación de Recursos Naturales (A)', 1, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1450', 'Gestión y Administración de Empresas Turísticas', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1451', 'Política de Turismo', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1452', 'Práctica Profesional II', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1453', 'Ingles V (A)', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1454', 'Tesis de Licenciatura (A)', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1456', 'Dirección General', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1457', 'Conservación de los Recursos Turísticos', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1458', 'Gestion del Patrimonio Cultural', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1459', 'Ecología', 1, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1462', 'Práctica Profesional III (Orienteación Conservación del Patrimonio)', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1466', 'Práctica Profesional I', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1469', 'Práctica Profesional II', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1470', 'Práctica Profesional III', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1479', 'Técnicas de ventas y Atención al Cliente', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1480', 'Cartografía', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1481', 'Teoría de la Geografía', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1482', 'Sociología Rural y Urbana', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1483', 'Metodología de la Investigación en Geografía', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1484', 'Seminario de Integración: Ambientes Naturales y Acción Antrópica', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1485', 'Teledetección', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1486', 'Geografía Rural', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1487', 'Geografía Urbana', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1488', 'Seminario de Integración: Geografía de la Patagonia', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1489', 'Sistemas de Información Territorial', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1490', 'Patrimonio Natural y Cultural', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1491', 'Problemática Ambiental y Desarrollo Sustentable', 1, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1492', 'Ordenamiento del Territorio y Planeamiento Regional y Urbano', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1493', 'Matemática Aplicada', 1, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1494', 'Historia Social General', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1495', 'Territorios Geográficos Mundiales', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1496', 'Territorios Geográficos de América', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1497', 'Introducción a la Geografía', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1498', 'Geomorfología', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1499', 'Geografía Económica y Política', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1500', 'Didáctica Especial de la Geografía', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1501', 'Geografía Regional Argentina', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1502', 'Taller de Práctica Docente', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1503', 'Formulación de Proyectos', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1504', 'Seminario de Tesis', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1505', 'Estadística para las Ciencias Sociales', 1, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1507', 'Frances (Nivel de Interpretacion)', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1508', 'Idioma moderno (Francés o Inglés)', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1510', 'Seminario de Licenciatura I', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1511', 'Seminario de Licenciatura II', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1512', 'Seminario de Tesis', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1513', 'Introducción al Turismo', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1514', 'Procesos Históricos (A)', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1515', 'Patrimonio Turístico: Circuitos I (A)', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1516', 'Ingles I (A)', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1517', 'Geografía', 1, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1518', 'Introducción al Derecho', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1519', 'Antropología', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1520', 'Introducción a la Economía', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1521', 'Ingles II (A)', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1522', 'Metodología de la Investigación', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1523', 'Introducción a la Estadística', 1, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1524', 'Servicios Turísticos', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1525', 'Parques Nacionales, Áreas Protegidos y Uso Publico', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1526', 'Ética y Deontología Profesional', 2, 12, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1527', 'Química General', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1528', 'Álgebra', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1529', 'Química Inorgánica', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1530', 'Análisis Matemático I', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1531', 'Análisis Matemático II', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1532', 'Física I', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1533', 'Física II', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1534', 'Termodinámica', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1536', 'Química Orgánica I', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1550', 'Introducción a la Filosofía', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1556', 'Optativa I', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1557', 'Optativa II', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1559', 'Clínica Psicopedagógica I (A)', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1560', 'Clínica Psicopedagógica II (A)', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1561', 'Psicopatología', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1562', 'Seminario de Análisis de la Practica Profesional', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1563', 'Seminario de Investigación Psicopedagógica (A)', 2, 3, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1564', 'Literatura Española I', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1599', 'Probabilidades', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1610', 'Literatura Española II', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1611', 'Optativa', 2, 10, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1612', 'Elementos de Algebra', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1613', 'Análisis Matemático III', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1614', 'Estructuras Algebraicas', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1615', 'Estadística', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1616', 'Taller de Práctica Docente (A)', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1617', 'Didáctica de la Matemática', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1618', 'Química Orgánica II', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1619', 'Fisicoquímica', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1620', 'Estadística Aplicada', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1621', 'Fenómenos del Transporte', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1622', 'Cálculo Numérico', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1625', 'Operaciones Unitarias I', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1628', 'Principios de Biotecnología', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1629', 'Operaciones Unitarias II', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1630', 'Operaciones Unitarias III', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1631', 'Procesos Unitarios', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1632', 'Dinámica y Control de Procesos', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1633', 'Seguridad, Higiene y Gestión Ambiental', 2, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1634', 'Industrias Químicas', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1635', 'Economía y Organización Industrial', 2, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1636', 'Optativa I', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1637', 'Optativa II', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1638', 'Proyecto Final', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1643', 'Geometría II', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1644', 'Geometría III', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1645', 'Fundamentos e Historia de la Matemática', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1646', 'Calculo Numérico', 1, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1650', 'Matemática Discreta', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1652', 'Programación Orientada a Objetos', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1656', 'Estructura de Datos', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1659', 'Bases de Datos', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1660', 'Laboratorio de Programación', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1661', 'Redes y Telecomunicaciones', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1662', 'Fundamentos de Ciencias de la Computación', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1663', 'Validación y Verificación de Software', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1664', 'Gestión de Organizaciones', 2, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1670', 'Programación Lógica y Funcional', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1671', 'Laboratorio de Redes', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1672', 'Bases de Datos Distribuidas', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1673', 'Gestión de Calidad', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1676', 'Sistemas de Información', 2, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1677', 'Taller de Metodología de la Investigación', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1679', 'Seminario de Programación', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1680', 'Seminario de Hardware y Redes de Datos', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1681', 'Seminario de Sistemas', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1682', 'Tesina de Grado', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1683', 'Practica profesional', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1687', 'Organización de las Computadoras', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1763', 'Fundamentos y Construcción Histórica del Trabajo Social', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1782', 'Taller de Integración I', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1783', 'Introducción a las Ciencias Sociales', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1784', 'Taller de Integración II', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1785', 'Historia Social, Latinoamericana y Argentina', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1786', 'Epistemología de las Ciencias Sociales', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1787', 'Economía', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1789', 'Taller de Integración III', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1790', 'Dinámica Social Contemporánea', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1791', 'Metodología de la Investigación I', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1792', 'Teoría y Práctica del Acompañamiento Terapéutico (A)', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1793', 'Taller de Integración IV', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1794', 'Practica I (diagnostico)', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1795', 'Planificación I', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1796', 'Metodología de la Investigación II', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1797', 'Políticas Publicas', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1798', 'Antropología Sociocultural', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1799', 'Taller de Integración V', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1800', 'Practica (proyectos) (A)', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1801', 'Planificación II', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1802', 'Teoría de la Intervención Social', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1803', 'Políticas Sociales', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1804', 'Demografía y políticas de Población', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1805', 'Taller de Integración VI', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1806', 'Sujeto Psicosocial y Desarrollo Humano', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1807', 'Instrumentos de Intervención I', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1808', 'El Derecho y la Conformación de las Instituciones', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1809', 'Taller de Integración VII', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1810', 'Practica III (evaluación)', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1811', 'Instituciones y Organizaciones', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1812', 'Desarrollo Local y Economía Social', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1813', 'Instrumentos de intervención II', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1814', 'Taller de Integración VIII', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1815', 'Practica IV ( Gestión de Servicios y Programas Sociales)', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1816', 'Seminario Optativo I', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1817', 'Seminario Optativo ll', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1818', 'Seminario y Tutoría de Tesina', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1819', 'Seminario Optativo 3', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1820', 'Seminario Optativo 4', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1832', 'Introducción al Campo de la Salud I', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1833', 'Taller de Desarrollo Personal (A)', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1834', 'Psicopatología I', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1835', 'Introducción al Campo de la Salud II', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1836', 'Corrientes Psicológicas Contemporáneas I - Psicoanálisis', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1837', 'Teoría Psicosocial y Comunitaria', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1838', 'Elementos de Farmacología', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1839', 'Practicas asistenciales y preventivas I', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1840', 'Practicas Asistenciales y preventivas II (A)', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1841', 'Modelos de Intervención en los diferentes campos (A)', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1842', 'Corrientes Psicológicas Contemporáneas II - Cognitivo Conductual', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1843', 'Grupos de reflexión y Supervisión clínica (A)', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1844', 'Psicopatología II (A)', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1845', 'Entrenamiento en Habilidades Sociales y de comunicación', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1846', 'Ética', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1847', 'Seminario I: Trastornos crónicos y degenerativos', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1848', 'Seminario II: Discapacidad', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1849', 'Seminario III: Optativo Tecnicas Intervencion', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1903', 'Química Biológica', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1904', 'Tecnología de Gestión de las Organizaciones', 2, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1905', 'Manejo de Recursos Hídricos', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1906', 'Manejo de Recursos Bioacuaticos', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1907', 'Evaluación y Manejo de Pastizales', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1909', 'Optativa I', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('1910', 'Optativa II', 1, 6, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2051', 'Seminario Optativo II Trabajo y Genero', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2137', 'Arquitectura de Computadoras', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2138', 'Laboratorio de Desarrollo de Software', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2195', 'Tesis', 2, 13, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2319', 'Seminario Optativo 2: Seminario Políticas Públicas y Derechos Sociales', 2, 11, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2338', 'Sociología I', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2339', 'Nutrición', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2340', 'Fundamentos de Enfermería', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2341', 'Anatomía, Fisiología y Química Humana', 1, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2342', 'Introducción a la Farmacología', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2343', 'Introducción a la Psicología', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2344', 'Enfermería Comunitaria I', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2345', 'Psicología Evolutiva', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2346', 'Epidemiología', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2347', 'Microbiología y Parasitología', 1, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2348', 'Antropología', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2349', 'Investigación en Enfermería I', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2350', 'Enfermería del Adulto y el Anciano', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2351', 'Enfermería en Salud Mental', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2352', 'Filosofía I', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2353', 'Idioma Extranjero', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2354', 'Enfermería materno infantil y cuidado de la mujer', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2355', 'Enfermería Infanto-Juvenil', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2356', 'Gestión de los Servicios de Enfermería I', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2357', 'Ética y Deontología I', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2358', 'Informática Aplicada', 1, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2359', 'Práctica Integrada I', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2360', 'Seminarios Electivos', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2361', 'Enfermería en Cuidados Críticos', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2362', 'Didáctica y Enseñanza en Enfermería', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2363', 'Filosofía II', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2364', 'Sociología II', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2365', 'Investigación en Enfermería II', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2366', 'Ética y Deontología II', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2367', 'Enfermería Comunitaria II', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2368', 'Taller de Investigación', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2369', 'Gestión de los Servicios de Enfermería II', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2370', 'Práctica Integrada II', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2524', 'Geografía General', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2525', 'Teoría Política', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2526', 'Sociología General', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2527', 'Epistemología de las Ciencias Sociales', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2528', 'Historia Antigua', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2529', 'Procesos Culturales: Estudios Arqueológicos Comparados', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2530', 'Introducción a la Investigación en Historia', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2531', 'Seminario de Teoría y Filosofía de la Historia', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2532', 'Metodología y Técnicas Cuantitativas en Historia', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2533', 'Historia Contemporánea I', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2534', 'Historia Argentina I', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2535', 'Metodología y Técnicas Cualitativas en Historia', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2536', 'Historia Argentina II', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2537', 'Historia Contemporánea II', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2538', 'Historia Regional I', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2539', 'Optativa I', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2540', 'Taller de Investigación', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2541', 'Historia Regional II', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2542', 'Optativa II', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2543', 'Optativa III', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2556', 'Química de los Procesos Biológicos', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2617', 'Sistemas de Representación', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2618', 'Fundamentos de Programación', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2619', 'Introducción a las Tecnociencias y la Ingeniería', 2, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2620', 'Tecnología de Materiales', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2623', 'Tecnología de la Electricidad', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2632', 'Servicios Auxiliares', 1, 7, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2648', 'Resolución de Problemas y Algoritmos', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2649', 'Aspectos Profesionales', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2651', 'Programación de Algoritmos', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2652', 'Procesos de Desarrollo de Software', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2654', 'Requerimientos de Software', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2657', 'Gestión de Proyectos de Software', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2659', 'Sistemas Distribuidos', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2706', 'Análisis y Diseño de Software', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2707', 'Sistemas Operativos', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2708', 'Matemática III', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2709', 'Seminario de Arquitecturas de Software', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2710', 'Seminario de Computación Móvil', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2741', 'Paradigmas de Lenguajes de Programación', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('2783', 'Estadística Avanzada', 1, 8, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('4090', 'Análisis y Producción del Discurso', 2, 7, b'1');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('S001', 'Seminario Optativo de Historia Regional: Peronismo Regional, Microhistoria e Historia Comparada', 2, 2, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('S002', 'Seminario Optativo 3: El mapa como construcción social', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('S003', 'Seminario 3: Seminario de Salud Mental y Adicción de Sustancias', 2, 4, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('S004', 'Seminario III: Optativo Salud Mental y consumo problemático de sustancias', 2, 1, b'0');
INSERT INTO `asignatura` (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`) VALUES ('S005', 'Seminarios Electivos: Cuidados y Responsabilidades de Emergencia y Trauma', 2, 1, b'0');

INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1018', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1019', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1234', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1020', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1021', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1122', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1022', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1023', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1564', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1025', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1026', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1027', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1610', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '0903', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '0929', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1030', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1031', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '0967', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1032', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1033', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1034', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1035', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1036', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1037', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1267', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1038', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1039', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '1284', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('001', '0421', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '0014', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1080', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1064', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1122', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1249', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1250', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '0034', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1065', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1066', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1067', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1068', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1233', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '0903', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '0929', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1069', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1070', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1071', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1235', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '0967', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1072', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1073', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1074', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1236', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1075', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1076', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1077', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1078', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1079', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1237', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1245', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1196', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', '1199', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '0008', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1493', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1497', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1122', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1250', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1262', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1480', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1481', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1498', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1261', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1494', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1505', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '0903', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '0929', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1257', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1259', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1482', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '0967', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1483', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1484', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1495', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1499', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1485', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1486', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1487', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1500', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1488', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1496', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1501', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1502', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('004', '1508', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1528', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1530', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1650', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1652', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '2137', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1656', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1659', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1660', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1661', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1662', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1663', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1664', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '0453', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '1910', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '1909', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '1907', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '1906', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '1905', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '1904', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '1903', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '1527', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0433', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0432', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0431', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0425', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0424', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0418', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0417', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0416', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0415', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0413', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0410', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0409', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0408', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0407', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0406', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0404', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0403', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0402', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0399', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0398', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0397', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0396', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0395', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0394', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0393', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0392', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0391', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0390', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0388', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0387', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0324', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('023', '0012', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0906', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0907', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1287', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0003', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1122', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1249', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0318', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0909', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0910', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0911', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0912', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0967', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1279', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1264', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0913', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0914', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1561', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0917', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0919', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0923', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1562', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1559', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0925', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0927', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0921', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0926', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1560', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1563', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1265', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '1290', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('045', '0421', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '0902', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1612', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '0904', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1122', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1530', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '0070', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1531', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '0139', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1599', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1643', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '0903', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '0929', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1532', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1613', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '0967', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1614', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1617', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1644', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '0933', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1615', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1645', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1556', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1557', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1646', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1616', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('049', '1208', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1018', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1019', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1234', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1020', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1021', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1550', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '0242', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1022', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1023', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1564', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1025', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1026', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1027', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1610', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1030', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1031', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1510', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1611', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1032', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1033', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1034', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1511', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1035', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1036', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1037', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1038', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1039', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1512', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1196', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('060', '1199', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1513', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1517', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1514', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1515', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1516', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1518', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1519', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1520', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1522', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1523', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1524', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1521', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1436', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1437', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1438', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1525', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1526', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1440', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1441', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1442', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1443', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1439', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1444', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1450', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1451', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1452', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1445', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1446', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1447', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1448', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1449', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1456', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1458', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1462', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1453', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('061', '1454', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1513', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1466', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1517', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1514', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1515', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1516', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1518', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1519', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1520', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1440', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1459', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1469', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1524', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1521', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1436', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1437', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1438', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1525', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1526', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1441', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1442', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1470', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1479', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1457', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('062', '1439', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '0008', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1493', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1497', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1250', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1262', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1480', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1481', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1498', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1261', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1494', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1505', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1257', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1259', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1482', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1483', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1484', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1495', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1499', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1485', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1486', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1487', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1488', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1496', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1501', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1489', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1490', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1491', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1492', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1503', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1504', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '1508', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('064', '2195', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1527', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1528', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1536', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1529', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1530', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1531', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1532', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1533', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1534', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1618', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1613', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1619', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1620', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1633', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1621', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1622', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '2620', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '2556', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1625', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '2632', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1628', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1629', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1630', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1631', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1632', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1634', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1635', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '2623', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1636', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1637', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1638', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '1208', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1528', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1530', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1650', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1531', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1652', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2137', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1656', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1659', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1660', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1661', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1662', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1663', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1664', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1670', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1671', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1672', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1673', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1345', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1676', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1677', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1679', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1680', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1681', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1683', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1682', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '0453', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1763', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1782', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1783', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1438', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1784', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1785', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1786', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1787', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1064', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1789', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1790', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1791', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1793', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1794', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1795', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1796', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1797', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1798', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1799', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1801', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1802', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1803', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1804', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1805', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1806', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1807', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1808', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1800', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1809', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1810', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1811', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1812', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1813', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1814', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1815', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1816', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1817', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '2051', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1818', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1819', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1820', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '0453', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1145', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', '1507', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1227', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1832', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1834', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1835', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1836', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1837', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1838', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1839', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1792', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1833', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1842', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1845', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1846', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1840', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1841', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1843', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1844', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1847', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1848', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', '1849', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '0387', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1127', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '0390', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1133', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1134', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1135', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1136', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1137', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1138', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1139', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1147', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1221', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1141', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1142', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1143', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1144', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('912', '1145', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '0387', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1127', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '0390', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1133', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1134', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1135', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1136', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1137', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1138', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1139', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1147', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1221', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1141', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1142', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1143', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1151', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1149', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1150', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1152', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1153', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1154', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1155', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1156', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1158', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1159', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1160', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1161', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1163', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1164', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1166', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1168', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1145', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1367', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('913', '1208', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '0387', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1127', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '0390', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1122', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1134', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1137', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1133', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1139', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1221', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '0903', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '0929', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1135', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1136', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1142', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1143', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '0967', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1138', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1149', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1197', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1141', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1144', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1154', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1150', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1151', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1293', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('914', '1103', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '0008', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1406', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1407', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1375', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1376', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1377', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1374', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1379', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1380', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1381', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '0439', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1382', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1383', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1384', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '0444', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1378', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1386', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1387', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1388', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1389', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1390', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1391', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1019', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1392', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1393', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1408', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1409', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '0442', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1385', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1394', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1395', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('918', '1397', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2338', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2339', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2340', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2341', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2344', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2342', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2343', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2345', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2346', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2347', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2350', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2351', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2353', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2348', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2349', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2352', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2356', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2357', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2358', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2354', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2355', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2359', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2360', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2362', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2363', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2361', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2365', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2364', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2366', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2367', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2368', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2369', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', '2370', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '2617', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '4090', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '2618', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('069', '2619', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '2649', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '2652', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '0387', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '2648', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '0390', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1687', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '2651', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '2654', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '2706', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '2707', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '2657', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '2138', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('016', '1221', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2649', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2652', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '0387', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2648', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '0390', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1687', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2651', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2654', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2706', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2707', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '1221', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2708', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2657', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2659', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2783', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2138', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2741', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2709', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('072', '2710', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1107', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '0901', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2524', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '0014', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2525', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1108', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1250', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2526', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2527', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2528', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2529', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1066', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1071', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1074', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1233', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2530', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1068', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1235', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1069', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2531', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2532', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2533', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1072', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2534', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2535', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1075', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2536', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2537', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1070', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '1079', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2538', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2539', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2540', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2541', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2542', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', '2543', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('003', 'S001', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('096', 'S001', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', 'S002', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('074', 'S003', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('076', 'S004', b'1');
INSERT IGNORE INTO `carrera_asignatura` (`idCarrera`, `idAsignatura`, `activo`) VALUES ('093', 'S005', b'1');

INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1018', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1019', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1234', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1020', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1021', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1122', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1022', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1023', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1564', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1025', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1026', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1027', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1610', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '0903', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '0929', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1030', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1031', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '0967', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1032', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1033', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1034', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1035', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1036', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1037', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1267', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1038', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1039', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '1284', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('001P1', '0421', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '0014', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1080', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1064', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1122', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1249', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1250', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '0034', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1065', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1066', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1067', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1068', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1233', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '0903', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '0929', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1069', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1070', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1071', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1235', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '0967', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1072', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1073', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1074', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1236', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1075', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1076', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1077', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1078', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1079', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1237', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1245', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1196', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', '1199', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '0008', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1493', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1497', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1122', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1250', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1262', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1480', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1481', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1498', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1261', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1494', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1505', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '0903', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '0929', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1257', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1259', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1482', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '0967', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1483', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1484', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1495', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1499', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1485', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1486', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1487', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1500', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1488', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1496', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1501', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1502', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('004P1', '1508', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '1910', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '1909', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '1907', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '1906', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '1905', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '1904', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '1903', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '1527', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0433', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0432', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0431', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0425', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0424', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0418', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0417', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0416', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0415', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0413', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0410', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0409', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0408', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0407', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0406', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0404', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0403', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0402', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0399', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0398', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0397', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0396', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0395', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0394', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0393', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0392', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0391', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0390', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0388', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0387', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0324', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('023P1', '0012', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0906', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0907', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1287', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0003', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1122', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1249', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0318', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0909', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0910', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0911', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0912', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0967', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1279', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1264', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0913', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0914', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1561', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0917', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0919', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0923', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1562', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1559', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0925', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0927', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0921', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0926', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1560', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1563', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1265', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '1290', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('045P1', '0421', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '0902', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1612', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '0904', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1122', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1530', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '0070', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1531', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '0139', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1599', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1643', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '0903', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '0929', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1532', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1613', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '0967', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1614', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1617', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1644', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '0933', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1615', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1645', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1556', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1557', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1646', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1616', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('049P1', '1208', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1018', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1019', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1234', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1020', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1021', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1550', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '0242', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1022', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1023', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1564', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1025', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1026', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1027', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1610', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1030', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1031', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1510', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1611', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1032', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1033', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1034', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1511', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1035', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1036', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1037', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1038', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1039', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1512', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1196', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('060P1', '1199', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1513', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1517', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1514', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1515', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1516', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1518', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1519', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1520', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1522', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1523', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1524', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1521', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1436', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1437', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1438', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1525', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1526', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1440', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1441', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1442', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1443', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1439', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1444', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1450', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1451', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1452', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1445', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1446', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1447', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1448', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1449', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1456', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1458', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1462', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1453', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('061P1', '1454', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1513', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1466', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1517', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1514', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1515', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1516', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1518', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1519', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1520', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1440', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1459', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1469', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1524', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1521', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1436', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1437', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1438', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1525', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1526', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1441', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1442', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1470', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1479', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1457', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('062P1', '1439', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '0008', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1493', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1497', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1250', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1262', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1480', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1481', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1498', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1261', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1494', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1505', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1257', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1259', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1482', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1483', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1484', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1495', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1499', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1485', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1486', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1487', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1488', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1496', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1501', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1489', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1490', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1491', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1492', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1503', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1504', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '1508', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('064P1', '2195', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1763', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1782', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1783', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1438', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1784', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1785', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1786', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1787', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1064', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1789', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1790', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1791', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1793', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1794', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1795', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1796', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1797', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1798', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1799', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1801', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1802', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1803', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1804', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1805', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1806', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1807', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1808', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1800', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1809', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1810', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1811', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1812', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1813', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1814', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1815', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1816', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1817', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '2319', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '2051', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1818', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1819', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1820', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '0453', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1145', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', '1507', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1227', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1832', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1834', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1835', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1836', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1837', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1838', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1839', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1792', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1833', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1842', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1845', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1846', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1840', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1841', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1843', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1844', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1847', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1848', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', '1849', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '0387', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1127', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '0390', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1133', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1134', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1135', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1136', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1137', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1138', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1139', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1147', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1221', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1141', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1142', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1143', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1144', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('912P1', '1145', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '0387', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1127', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '0390', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1133', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1134', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1135', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1136', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1137', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1138', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1139', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1147', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1221', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1141', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1142', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1143', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1151', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1149', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1150', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1152', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1153', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1154', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1155', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1156', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1158', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1159', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1160', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1161', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1163', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1164', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1166', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1168', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1145', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1367', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('913P1', '1208', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '0387', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1127', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '0390', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1122', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1134', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1137', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1133', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1139', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1221', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '0903', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '0929', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1135', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1136', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1142', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1143', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '0967', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1138', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1149', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1197', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1141', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1144', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1154', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1150', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1151', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1293', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('914P1', '1103', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '0008', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1406', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1407', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1375', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1376', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1377', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1374', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1379', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1380', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1381', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '0439', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1382', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1383', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1384', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '0444', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1378', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1386', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1387', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1388', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1389', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1390', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1391', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1019', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1392', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1393', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1408', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1409', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '0442', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1385', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1394', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1395', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('918P1', '1397', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2338', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2339', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2340', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2341', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2344', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2342', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2343', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2345', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2346', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2347', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2350', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2351', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2353', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2348', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2349', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2352', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2356', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2357', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2358', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2354', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2355', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2359', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2360', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2362', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2363', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2361', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2365', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2364', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2366', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2367', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2368', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2369', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', '2370', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1527', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1528', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '2617', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '4090', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1529', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1530', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '2618', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1536', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1532', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '2619', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1531', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1533', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1534', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1618', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1620', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1619', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1633', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '2556', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '2620', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1621', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1622', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1636', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1613', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1625', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1635', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '2632', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1629', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1630', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1631', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1632', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1634', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '2623', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1637', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1638', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('069P2', '1628', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '2649', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '2652', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '0387', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '2648', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '0390', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '1687', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '2651', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '2137', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '1664', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '1652', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '2654', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '2706', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '1656', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '2707', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '1659', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '1660', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '2657', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '1663', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '1661', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '2138', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('016P2', '1221', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2649', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2652', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '0387', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2648', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '0390', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1687', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2651', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2137', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1664', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1650', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1652', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2654', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2706', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1656', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2707', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1221', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1659', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2708', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1660', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2657', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2659', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1663', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1661', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2783', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2138', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1662', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1670', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1671', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1672', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1673', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2741', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1345', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1677', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1676', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2709', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '2710', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1679', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1680', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1681', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1682', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('072P2', '1683', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1107', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '0901', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2524', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '0014', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2525', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1108', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1250', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2526', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2527', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2528', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2529', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1066', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1071', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1074', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1233', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2530', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1068', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1235', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1069', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2531', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2532', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2533', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1072', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2534', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2535', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1075', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2536', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2537', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1070', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '1079', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2538', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2539', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2540', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2541', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2542', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', '2543', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('003P1', 'S001', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', 'S002', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('074P1', 'S003', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('076P1', 'S004', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('093P1', 'S005', b'0');
INSERT IGNORE INTO `plan_asignatura` (`idPlan`, `idAsignatura`, `tieneCorrelativa`) VALUES ('096P1', 'S001', b'0');

INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (1, 0, 'Alejandra Mercedes', 'Alvarez', 'aalvarez@uarg.unpa.edu.ar', 'Asociado', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (2, 0, 'Alfredo Raimundo', 'Antola', 'aantola@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (3, 0, 'Alejandra Liliana', 'Aveldaño', 'aaveldano@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (4, 0, 'Adriana Isabel', 'Britos', 'abritos@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (5, 0, 'Andrés', 'Caminos', 'acaminos@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (6, 0, 'Alejandra Lorena', 'Costantini', 'acostantini@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (7, 0, 'Aldo Juan Jesús', 'Enrici', 'aenrici@uarg.unpa.edu.ar', 'Titular', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (8, 0, 'Alfredo Oscar', 'Fernández', 'afernandez@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (9, 0, 'Alejandro Fabián', 'Gasel', 'agasel@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (10, 0, 'Amanda', 'Manero', 'amanero@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (11, 0, 'Andrea Beatriz', 'Pac', 'apac@uarg.unpa.edu.ar', 'Asociado', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (12, 0, 'Alejandro Daniel', 'Romero', 'aromero@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (13, 0, 'Adrián Ariel', 'Rosica', 'arosica@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (14, 0, 'Alejandra Mercedes', 'Sánchez', 'asanchez@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (15, 0, 'Alicia', 'Santana Jofré', 'asantana@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (16, 0, 'Alejandro Fabián', 'Schweitzer', 'aschweitzer@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (17, 0, 'Daniel Adrián', 'Silva', 'asilva@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (18, 0, 'Alejandro', 'Súnico', 'asunico@uarg.unpa.edu.ar', 'Asociado', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (19, 0, 'María Angélica', 'Zúñiga', 'azuniga@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (20, 0, 'Betina', 'Ferrante', 'bferrante@uarg.unpa.edu.ar', 'Asistente', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (21, 0, 'Carlos Antonio', 'Aguila Vito', 'caguila@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (22, 0, 'Cristian Ariel', 'Ampuero', 'campuero@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (23, 0, 'Carlos Enrique', 'Arenillas', 'carenillas@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (24, 0, 'Christian Alejandro', 'Britos', 'cbritos@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (25, 0, 'Claudia', 'Castillo', 'ccastillo@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (26, 0, 'Claudia Daniela', 'Cheuqueman Guerrero', 'ccheuqueman@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (27, 0, 'Carlos', 'Livacic', 'clivacic@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (28, 0, 'Claudia Leonor', 'Mansilla', 'cmansilla@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (29, 0, 'Emilce Carolina', 'Musci', 'cmusci@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (30, 0, 'C.', 'Pejkovic', 'cpejkovic@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (31, 0, 'Claudia', 'Perea', 'cperea@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (32, 0, 'Claudio', 'Saldivia', 'csaldivia@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (33, 0, 'Daniel Osvaldo', 'Grima', 'dgrima@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (34, 0, 'Oscar Daniel', 'Jaremchuk', 'djaremchuk@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (35, 0, 'Daniel', 'Laguía', 'dlaguia@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (36, 0, 'D.', 'López', 'dlopez@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (37, 0, 'Daniel A.', 'Palacios', 'dpalacios@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (38, 0, 'Denis Darío', 'Velázquez', 'dvelazquez@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (39, 0, 'Evangelina del Valle', 'Brito', 'ebrito@uarg.unpa.edu.ar', 'Ayudante', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (40, 0, 'Ernesto José', 'Coloe', 'ecoloe@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (41, 0, 'Emilio Vicente', 'Restivo', 'erestivo@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (42, 0, 'Edgardo Ariel', 'San Román', 'esanroman@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (43, 0, 'Eder', 'Reboucas dos Santos', 'esantos@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (44, 0, 'Fabián', 'Bassi', 'fbassi@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (45, 0, 'Federico Jorge', 'Laje', 'flaje@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (46, 0, 'Fabiana Raquel', 'Montero', 'fmontero@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (47, 0, 'Fernando Roberto Mariano', 'Muñiz Lorenzo', 'fmuniz@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (48, 0, 'Fanny Elina', 'Novack', 'fnovack@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (49, 0, 'Fabiana', 'Saldivia', 'fsaldivia@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (50, 0, 'Dardo Fabián', 'Santich', 'fsantich@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (51, 0, 'Gisell', 'Aguilar', 'gaguilar@uarg.unpa.edu.ar', 'Ayudante', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (52, 0, 'Gonzalo Javier', 'Cabrera', 'gcabrera@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (53, 0, 'Guillermo Miguel', 'Ferro', 'gferro@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (54, 0, 'Gladys Rosa', 'López', 'glopez@uarg.unpa.edu.ar', 'Asociado', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (55, 0, 'Gustavo Roque', 'Lucero', 'glucero@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (56, 0, 'Gabriela Edith', 'Luque', 'gluque@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (57, 0, 'Guillermo Leonardo', 'Melgarejo', 'gmelgarejo@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (58, 0, 'Gonzalo', 'Miranda', 'gmiranda@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (59, 0, 'Guillermo Otto', 'Pedersen', 'gpedersen@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (60, 0, 'María Gabriela', 'Ramos', 'gramos@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (61, 0, 'Guillermo Daniel', 'Rodríguez', 'grodriguez@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (62, 0, 'Graciela', 'Vidal', 'gvidal@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (63, 0, 'Herna América', 'Bustamante', 'hbustamante@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (64, 0, 'Héctor', 'Reinaga', 'hreinaga@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (65, 0, 'Héctor', 'Soto Pérez', 'hsoto@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (66, 0, 'Iris Mabel', 'Pérez Oyarzo', 'iperez@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (67, 0, 'Juan Bautista', 'Belardi', 'jbelardi@uarg.unpa.edu.ar', 'Titular', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (68, 0, 'Jorge', 'Birgi', 'jbirgi@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (69, 0, 'Juan Carlos', 'Braccalenti', 'jbraccalenti@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (70, 0, 'Javier Adrián', 'Mocca', 'jmocca@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (71, 0, 'Javier Marcos', 'Montané', 'jmontane@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (72, 0, 'Jorge', 'Naguil', 'jnaguil@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (73, 0, 'Julio', 'Soto', 'jsoto@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (74, 0, 'Juan Ramón Ernesto', 'Vilaboa', 'jvilaboa@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (75, 0, 'Karina Noelia', 'Dodman', 'kdodman@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (76, 0, 'Mónica Karina', 'Franciscovic', 'kfranciscovic@uarg.unpa.edu.ar', 'Asociado', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (77, 0, 'Karim', 'Hallar', 'khallar@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (78, 0, 'Karina Silvana', 'Rosales', 'krosales@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (79, 0, 'Leonardo José Luis', 'Corbacho', 'lcorbacho@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (80, 0, 'Lucio Alfredo', 'Llancapán', 'lllancapan@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (81, 0, 'Luis Alberto', 'Maraschin', 'lmaraschin@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (82, 0, 'Lucas', 'Monelos', 'lmonelos@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (83, 0, 'Luis Oscar', 'Navarro', 'lnavarro@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (84, 0, 'Laura Virginia', 'Oyarzo', 'loyarzo@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (85, 0, 'Luis', 'Villanueva', 'lvillanueva@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (86, 0, 'Martín José', 'Aguirre', 'maguirre@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (87, 0, 'María Valeria', 'Alvarez', 'malvarez@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (88, 0, 'Marcela Dolores', 'Are', 'mare@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (89, 0, 'Miguel Ángel', 'Auzoberria', 'mauzoberria@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (90, 0, 'María Gloria', 'Barúa', 'mbarua@uarg.unpa.edu.ar', 'Asociado', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (91, 0, 'María Elva', 'Díaz', 'mdiaz@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (92, 0, 'María Verónica', 'Forchino', 'mforchino@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (93, 0, 'Miguel Ángel', 'Galarza', 'mgalarza@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (94, 0, 'Daniel Jorge Plácido', 'Martínez Llaneza', 'mllaneza@uarg.unpa.edu.ar', 'Asociado', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (95, 0, 'María Lourdes', 'Villanueva', 'mlvillanueva@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (96, 0, 'Mónica Alejandra', 'Manuelides', 'mmanuelides@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (97, 0, 'María Pilar', 'Melano', 'mmelano@uarg.unpa.edu.ar', 'Asociado', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (98, 0, 'Marcela Fabiana', 'Miró', 'mmiro@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (99, 0, 'María Florencia', 'Navarro', 'mnavarro@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (100, 0, 'Mónica', 'Norambuena', 'mnorambuena@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (101, 0, 'Edecia Muriel', 'Ojeda Barrientos', 'mojeda@uarg.unpa.edu.ar', 'Asociado', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (102, 0, 'Marcela Rosana', 'Patzi', 'mpatzi@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (103, 0, 'Marisa', 'Sandoval', 'msandoval@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (104, 0, 'Martín Silvestre', 'Segovia Stanoss', 'msegovia@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (105, 0, 'María Rosa', 'Taddeucci', 'mtaddeucci@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (106, 0, 'Marcos Daniel', 'Tenaglia', 'mtenaglia@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (107, 0, 'María Marta', 'Torres', 'mtorres@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (108, 0, 'Marcela Alejandra', 'Triviño', 'mtrivino@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (109, 0, 'Miriam Liliana', 'Vázquez', 'mvazquez@uarg.unpa.edu.ar', 'Asociado', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (110, 0, 'María Lastenia', 'Vera', 'mvera@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (111, 0, 'María Lourdes', 'Villanueva', 'mvillanueva@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (112, 0, 'María Gloria', 'Villar', 'mvillar@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (113, 0, 'Noemí Elizabeth', 'Ábalos', 'nabalos@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (114, 0, 'Nicolás Eduardo', 'Albrieu', 'nalbrieu@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (115, 0, 'Néstor Horacio', 'Bórquez', 'nborquez@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (116, 0, 'Néstor', 'Cortez', 'ncortez@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (117, 0, 'Nadia Carolina', 'Gugini Cano', 'ngugini@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (118, 0, 'Nancy', 'Mancilla Haselbach', 'nmancilla@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (119, 0, 'Natalia', 'Michniuk', 'nmichniuk@uarg.unpa.edu.ar', 'Asociado', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (120, 0, 'Natalia Soledad', 'Villanueva', 'nvillanueva@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (121, 0, 'Albert Aníbal Osiris', 'Sofia', 'osofia@uarg.unpa.edu.ar', 'Asociado', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (122, 0, 'Pamela Beatriz', 'Alvarez', 'palvarez@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (123, 0, 'Patricia Susana', 'Arias', 'parias@uarg.unpa.edu.ar', 'Asociado', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (124, 0, 'Pedro Ignacio', 'Cornejo', 'pcornejo@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (125, 0, 'Pablo César', 'Crotti', 'pcrotti@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (126, 0, 'Pedro', 'De Carli', 'pdecarli@uarg.unpa.edu.ar', 'Titular', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (127, 0, 'Paula Gabriela', 'Diez', 'pdiez@uarg.unpa.edu.ar', 'Asociado', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (128, 0, 'Patricia Adelina', 'Frías', 'pfrias@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (129, 0, 'Pablo Ramón', 'Giménez', 'pgimenez@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (130, 0, 'Pablo Marcelo', 'Godoy', 'pgodoy@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (131, 0, 'María Pilar', 'Melano', 'pmelano@uarg.unpa.edu.ar', 'Asociado', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (132, 0, 'Paula', 'Millado', 'pmillado@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (133, 0, 'Pablo Martín', 'Paiva', 'ppaiva@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (134, 0, 'Paula Natalia', 'Paredes', 'pparedes@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (135, 0, 'Pablo', 'Peri', 'pperi@uarg.unpa.edu.ar', 'Titular', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (136, 0, 'Patricio', 'Triñanes Barrientos', 'ptrinanes@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (137, 0, 'Patricia del Carmen', 'Zapata', 'pzapata@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (138, 0, 'René', 'Asueta', 'rasueta@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (139, 0, 'Romina Alejandra', 'Behrens', 'rbehrens@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (140, 0, 'Raquel Noemí', 'Escobar', 'rescobar@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (141, 0, 'Roberto', 'Farías', 'rfarias@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (142, 0, 'Rafael Roberto', 'García', 'rgarcia@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (143, 0, 'Rubén', 'Groba', 'rgroba@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (144, 0, 'Rafael', 'Oliva', 'roliva@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (145, 0, 'Rubén Oscar', 'Zárate', 'rzarate@uarg.unpa.edu.ar', 'Titular', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (146, 0, 'Sabrina', 'Billoni', 'sbilloni@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (147, 0, 'Sergio Raúl', 'Bonotto', 'sbonotto@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (148, 0, 'Silvina del Valle', 'Córdoba', 'scordoba@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (149, 0, 'Sebastián', 'Hernández', 'shernandez@uarg.unpa.edu.ar', 'Asociado', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (150, 0, 'Sandra', 'Casas', 'sicasas@uarg.unpa.edu.ar', 'Asociado', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (151, 0, 'Susana', 'Martínez', 'smartinez@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (152, 0, 'Sergio Daniel', 'Ramírez', 'sramirez@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (153, 0, 'Silvio Gabriel', 'Rotman', 'srotman@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (154, 0, 'Sebastián Ariel', 'Ruiz', 'sruiz@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (155, 0, 'Silvia Andrea', 'Saldivia', 'ssaldivia@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (156, 0, 'Sara Lía Noelia', 'Segovia Oggero', 'ssegovia@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (157, 0, 'Sandra', 'Vilca', 'svilca@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (158, 0, 'Verónica Bibiana', 'Corbacho', 'vcorbacho@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (159, 0, 'Verónica Soledad', 'García', 'vgarcia@uarg.unpa.edu.ar', 'Asistente', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (160, 0, 'Viviana Mariel', 'Navarro', 'vnavarro@uarg.unpa.edu.ar', 'Asociado', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (161, 0, 'Valeria del Carmen', 'Oyarzo', 'voyarzo@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (162, 0, 'Víctor', 'Utrilla', 'vutrilla@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (163, 0, 'Viviana Soledad', 'Velásquez', 'vvelazquez@uarg.unpa.edu.ar', 'Adjunto', '', 2);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (164, 0, 'Walter', 'Altamirano', 'waltamirano@uarg.unpa.edu.ar', 'Adjunto', '', 1);
INSERT INTO `profesor` (`id`, `dni`, `nombre`, `apellido`, `email`, `categoria`, `preferencias`, `idDepartamento`) VALUES (165, 0, 'Yamile Lucía', 'Cárcamo', 'ycarcamo@uarg.unpa.edu.ar', 'Adjunto', '', 2);

INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1018', 9);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1019', 129);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1107', 11);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1107', 158);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1234', 131);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1020', 97);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1021', 6);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1108', 28);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1108', 165);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1108', 34);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1108', 29);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1122', 124);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0901', 155);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1022', 6);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1023', 137);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1564', 115);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1025', 26);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1026', 137);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1027', 129);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1610', 115);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0903', 41);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0903', 124);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0929', 124);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1030', 56);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1031', 97);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1031', 28);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0967', 124);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1032', 20);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1033', 9);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1034', 56);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1035', 114);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1036', 131);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1037', 20);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1267', 75);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1038', 56);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1039', 131);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1284', 75);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0421', 14);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0421', 46);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0014', 104);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1080', 22);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1064', 165);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1064', 28);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1249', 153);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1250', 79);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0034', 59);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1065', 67);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1066', 7);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1067', 104);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1233', 34);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1070', 165);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1071', 151);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1235', 55);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1072', 87);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1074', 74);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1074', 113);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1236', 113);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1075', 113);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1076', 151);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1077', 113);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1078', 153);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1079', 105);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1237', 153);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1245', 21);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1245', 87);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1196', 46);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1199', 14);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('S001', 87);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('S001', 74);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0008', 19);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1493', 31);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1497', 22);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1262', 73);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1262', 128);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1480', 109);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1481', 100);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1498', 128);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1261', 128);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1494', 89);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1505', 103);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1257', 73);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1259', 110);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1482', 111);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1483', 127);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1484', 109);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1495', 130);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1499', 130);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1485', 33);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1486', 100);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1487', 127);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1500', 154);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1488', 100);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1496', 130);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1501', 110);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1502', 154);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1508', 14);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1508', 46);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1528', 136);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1530', 136);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1650', 149);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1652', 150);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1656', 64);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1659', 164);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1660', 64);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1661', 27);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1662', 132);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1663', 35);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1663', 132);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1664', 1);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0453', 46);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1906', 126);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1904', 84);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1903', 98);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1527', 107);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0433', 68);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0432', 82);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0431', 46);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0425', 126);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0424', 14);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0424', 46);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0418', 17);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0416', 69);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0415', 79);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0413', 162);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0410', 135);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0409', 138);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0408', 162);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0407', 109);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0406', 126);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0404', 146);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0403', 17);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0402', 18);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0399', 143);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0398', 126);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0397', 10);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0396', 134);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0395', 79);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0394', 69);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0393', 103);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0392', 2);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0390', 144);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0390', 136);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0388', 73);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0388', 134);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0387', 44);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0387', 51);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0324', 146);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0012', 158);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0906', 147);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0907', 48);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1287', 42);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0003', 122);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0318', 41);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0909', 102);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0910', 147);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1279', 153);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1264', 42);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0913', 119);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0914', 71);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1561', 42);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0917', 124);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0919', 45);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0923', 61);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1562', 91);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1559', 123);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0927', 78);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0921', 124);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0926', 48);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1560', 91);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1563', 78);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1265', 25);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1290', 48);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0902', 133);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1612', 133);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0904', 133);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0070', 136);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1531', 157);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1599', 92);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1532', 116);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1613', 136);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1613', 85);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1617', 49);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1644', 149);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0933', 149);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1615', 103);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1645', 92);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1646', 72);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1616', 49);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1208', 46);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1550', 11);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0242', 7);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1513', 120);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1517', 73);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1514', 89);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1515', 80);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1516', 156);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1518', 53);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1519', 122);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1520', 79);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1522', 127);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1523', 103);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1524', 80);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1521', 46);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1436', 160);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1437', 80);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1438', 153);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1525', 160);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1526', 117);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1440', 53);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1441', 127);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1442', 117);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1443', 160);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1439', 46);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1444', 80);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1450', 117);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1452', 120);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1446', 117);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1447', 54);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1449', 138);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1456', 96);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1458', 22);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1462', 120);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1454', 160);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1466', 160);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1459', 10);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1469', 120);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1470', 120);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1479', 117);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1457', 160);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1490', 22);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1491', 18);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1492', 16);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1503', 16);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1504', 100);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2195', 22);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2195', 100);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1536', 90);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1529', 107);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1533', 116);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1618', 90);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1620', 103);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1633', 86);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1621', 37);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1621', 118);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1622', 72);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2620', 143);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2556', 90);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1625', 37);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1628', 141);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1629', 37);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1632', 72);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1634', 5);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1635', 79);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2623', 144);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1670', 62);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1671', 27);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1672', 164);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1673', 43);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1345', 132);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1676', 1);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1677', 150);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1679', 150);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1679', 64);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1681', 121);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1683', 65);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1682', 121);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1682', 150);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1763', 88);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1782', 152);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1783', 34);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1784', 152);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1785', 159);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1786', 158);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1787', 79);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1789', 152);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1790', 145);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1791', 36);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1793', 63);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1796', 36);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1797', 140);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1798', 7);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1799', 88);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1802', 70);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1803', 140);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1804', 110);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1805', 4);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1806', 71);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1807', 70);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1808', 106);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1800', 66);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1809', 4);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1811', 152);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1812', 76);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1813', 152);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1814', 4);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1815', 63);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1818', 63);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1819', 127);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('S002', 4);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('S002', 109);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1145', 19);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1507', 14);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2319', 145);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('S003', 3);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1227', 42);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1832', 125);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1834', 42);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1835', 125);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1836', 99);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1837', 78);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1839', 108);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1792', 52);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1833', 112);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1842', 52);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1845', 3);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1846', 23);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1840', 108);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1841', 112);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1843', 42);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1844', 99);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1847', 125);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1848', 61);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('S004', 3);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1133', 157);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1133', 84);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1134', 23);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1135', 95);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1136', 84);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1137', 94);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1138', 81);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1147', 58);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1221', 103);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1221', 92);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1141', 1);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1142', 53);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1143', 47);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1151', 15);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1149', 94);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1150', 142);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1152', 58);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1153', 1);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1154', 58);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1155', 58);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1158', 1);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1159', 76);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1159', 54);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1160', 84);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1163', 96);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1168', 54);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1367', 58);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1127', 40);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1139', 40);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1197', 50);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1103', 50);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1406', 153);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1407', 8);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1375', 13);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1376', 8);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1377', 9);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1380', 24);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1381', 57);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0439', 87);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1383', 24);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1384', 156);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0444', 57);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1378', 139);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1386', 60);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1388', 60);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1390', 139);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1391', 156);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1392', 148);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1393', 160);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1408', 13);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1409', 8);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('0442', 60);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1385', 24);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1394', 9);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1397', 24);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('1397', 60);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2338', 95);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2340', 39);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2341', 98);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2344', 161);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2342', 12);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2343', 42);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2345', 42);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2346', 83);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2347', 98);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2350', 161);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2351', 108);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2353', 46);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2348', 122);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2349', 101);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2352', 38);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2356', 93);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2357', 93);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2358', 19);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2354', 12);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2355', 163);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2359', 39);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2360', 12);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2362', 12);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2363', 38);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2361', 93);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2365', 101);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2364', 30);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2366', 93);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2367', 161);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2368', 101);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2369', 39);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2370', 93);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('S005', 12);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('4090', 155);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2619', 158);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2649', 65);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2652', 77);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2652', 35);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2648', 32);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2651', 32);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2654', 77);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2706', 35);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2707', 65);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2657', 121);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2138', 121);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2708', 136);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2659', 65);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2741', 150);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2524', 22);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2525', 165);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2526', 153);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2527', 158);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2528', 59);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2530', 104);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2533', 113);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2536', 151);
INSERT IGNORE INTO `asignatura_responsable` (`idAsignatura`, `idProfesor`) VALUES ('2537', 113);

INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (1, 'Luis Sierpe', 'lsierpe@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (1, 8);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (2, 'Guillermo Leonardo Melgarejo', 'gmelgarejo@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (2, 11), (2, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (3, 'Fernanda García', 'fgarcia@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (3, 11);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (4, 'Prof. Julio Soto', 'jsoto@uarg.unpa.edu.ar', NULL, 1);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (4, 10), (4, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (5, 'Mg. Viviana Navarro', 'vnavarro@uarg.unpa.edu.ar', NULL, 2);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (5, 10), (5, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (6, 'Miguel Ángel Galarza', 'mgalarza@uarg.unpa.edu.ar', 1, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (6, 12), (6, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (7, 'Yamile Cárcamo', 'ycarcamo@uarg.unpa.edu.ar', 2, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (7, 12), (7, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (8, 'María Elva Díaz', 'mdiaz@uarg.unpa.edu.ar', 3, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (8, 12), (8, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (9, 'Sergio Ramírez', 'sramirez@uarg.unpa.edu.ar', 4, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (9, 12), (9, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (10, 'Gonzalo Miranda', 'gmiranda@uarg.unpa.edu.ar', 5, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (10, 12), (10, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (11, 'René Asueta', 'rasueta@uarg.unpa.edu.ar', 6, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (11, 12), (11, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (12, 'María Marta Torres', 'mtorres@uarg.unpa.edu.ar', 7, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (12, 12), (12, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (13, 'Héctor Soto Pérez', 'hsoto@uarg.unpa.edu.ar', 8, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (13, 12), (13, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (14, 'María Gabriela Ramos', 'gramos@uarg.unpa.edu.ar', 9, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (14, 12), (14, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (15, 'Gabriela Edith Luque', 'gluque@uarg.unpa.edu.ar', 10, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (15, 12), (15, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (16, 'María Verónica Forchino', 'mforchino@uarg.unpa.edu.ar', 11, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (16, 12), (16, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (17, 'Natalia Villanueva', 'nvillanueva@uarg.unpa.edu.ar', 12, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (17, 12), (17, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (18, 'Sebastián Ariel Ruiz', 'sruiz@uarg.unpa.edu.ar', 13, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (18, 12), (18, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (19, 'Alejandra Mercedes Alvarez', 'aalvarez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (19, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (20, 'Alfredo Raimundo Antola', 'aantola@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (20, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (21, 'Alejandra Liliana Aveldaño', 'aaveldano@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (21, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (22, 'Adriana Isabel Britos', 'abritos@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (22, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (23, 'Andrés Caminos', 'acaminos@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (23, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (24, 'Alejandra Lorena Costantini', 'acostantini@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (24, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (25, 'Aldo Juan Jesús Enrici', 'aenrici@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (25, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (26, 'Alfredo Oscar Fernández', 'afernandez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (26, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (27, 'Alejandro Fabián Gasel', 'agasel@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (27, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (28, 'Amanda Manero', 'amanero@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (28, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (29, 'Andrea Beatriz Pac', 'apac@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (29, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (30, 'Alejandro Daniel Romero', 'aromero@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (30, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (31, 'Adrián Ariel Rosica', 'arosica@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (31, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (32, 'Alejandra Mercedes Sánchez', 'asanchez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (32, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (33, 'Alicia Santana Jofré', 'asantana@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (33, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (34, 'Alejandro Fabián Schweitzer', 'aschweitzer@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (34, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (35, 'Daniel Adrián Silva', 'asilva@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (35, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (36, 'Alejandro Súnico', 'asunico@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (36, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (37, 'María Angélica Zúñiga', 'azuniga@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (37, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (38, 'Betina Ferrante', 'bferrante@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (38, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (39, 'Carlos Antonio Aguila Vito', 'caguila@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (39, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (40, 'Cristian Ariel Ampuero', 'campuero@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (40, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (41, 'Carlos Enrique Arenillas', 'carenillas@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (41, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (42, 'Christian Alejandro Britos', 'cbritos@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (42, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (43, 'Claudia Castillo', 'ccastillo@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (43, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (44, 'Claudia Daniela Cheuqueman Guerrero', 'ccheuqueman@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (44, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (45, 'Carlos Livacic', 'clivacic@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (45, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (46, 'Claudia Leonor Mansilla', 'cmansilla@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (46, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (47, 'Emilce Carolina Musci', 'cmusci@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (47, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (48, 'C. Pejkovic', 'cpejkovic@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (48, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (49, 'Claudia Perea', 'cperea@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (49, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (50, 'Claudio Saldivia', 'csaldivia@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (50, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (51, 'Daniel Osvaldo Grima', 'dgrima@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (51, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (52, 'Oscar Daniel Jaremchuk', 'djaremchuk@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (52, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (53, 'Daniel Laguía', 'dlaguia@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (53, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (54, 'D. López', 'dlopez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (54, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (55, 'Daniel A. Palacios', 'dpalacios@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (55, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (56, 'Denis Darío Velázquez', 'dvelazquez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (56, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (57, 'Evangelina del Valle Brito', 'ebrito@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (57, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (58, 'Ernesto José Coloe', 'ecoloe@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (58, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (59, 'Emilio Vicente Restivo', 'erestivo@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (59, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (60, 'Edgardo Ariel San Román', 'esanroman@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (60, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (61, 'Eder Reboucas dos Santos', 'esantos@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (61, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (62, 'Fabián Bassi', 'fbassi@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (62, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (63, 'Federico Jorge Laje', 'flaje@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (63, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (64, 'Fabiana Raquel Montero', 'fmontero@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (64, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (65, 'Fernando Roberto Mariano Muñiz Lorenzo', 'fmuniz@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (65, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (66, 'Fanny Elina Novack', 'fnovack@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (66, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (67, 'Fabiana Saldivia', 'fsaldivia@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (67, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (68, 'Dardo Fabián Santich', 'fsantich@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (68, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (69, 'Gisell Aguilar', 'gaguilar@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (69, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (70, 'Gonzalo Javier Cabrera', 'gcabrera@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (70, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (71, 'Guillermo Miguel Ferro', 'gferro@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (71, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (72, 'Gladys Rosa López', 'glopez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (72, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (73, 'Gustavo Roque Lucero', 'glucero@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (73, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (74, 'Guillermo Otto Pedersen', 'gpedersen@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (74, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (75, 'Guillermo Daniel Rodríguez', 'grodriguez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (75, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (76, 'Graciela Vidal', 'gvidal@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (76, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (77, 'Herna América Bustamante', 'hbustamante@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (77, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (78, 'Héctor Reinaga', 'hreinaga@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (78, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (79, 'Iris Mabel Pérez Oyarzo', 'iperez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (79, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (80, 'Juan Bautista Belardi', 'jbelardi@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (80, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (81, 'Jorge Birgi', 'jbirgi@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (81, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (82, 'Juan Carlos Braccalenti', 'jbraccalenti@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (82, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (83, 'Javier Adrián Mocca', 'jmocca@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (83, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (84, 'Javier Marcos Montané', 'jmontane@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (84, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (85, 'Jorge Naguil', 'jnaguil@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (85, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (86, 'Juan Ramón Ernesto Vilaboa', 'jvilaboa@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (86, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (87, 'Karina Noelia Dodman', 'kdodman@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (87, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (88, 'Mónica Karina Franciscovic', 'kfranciscovic@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (88, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (89, 'Karim Hallar', 'khallar@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (89, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (90, 'Karina Silvana Rosales', 'krosales@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (90, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (91, 'Leonardo José Luis Corbacho', 'lcorbacho@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (91, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (92, 'Lucio Alfredo Llancapán', 'lllancapan@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (92, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (93, 'Luis Alberto Maraschin', 'lmaraschin@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (93, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (94, 'Lucas Monelos', 'lmonelos@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (94, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (95, 'Luis Oscar Navarro', 'lnavarro@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (95, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (96, 'Laura Virginia Oyarzo', 'loyarzo@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (96, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (97, 'Luis Villanueva', 'lvillanueva@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (97, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (98, 'Martín José Aguirre', 'maguirre@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (98, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (99, 'María Valeria Alvarez', 'malvarez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (99, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (100, 'Marcela Dolores Are', 'mare@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (100, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (101, 'Miguel Ángel Auzoberria', 'mauzoberria@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (101, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (102, 'María Gloria Barúa', 'mbarua@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (102, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (103, 'Daniel Jorge Plácido Martínez Llaneza', 'mllaneza@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (103, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (104, 'María Lourdes Villanueva', 'mlvillanueva@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (104, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (105, 'Mónica Alejandra Manuelides', 'mmanuelides@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (105, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (106, 'María Pilar Melano', 'mmelano@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (106, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (107, 'Marcela Fabiana Miró', 'mmiro@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (107, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (108, 'María Florencia Navarro', 'mnavarro@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (108, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (109, 'Mónica Norambuena', 'mnorambuena@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (109, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (110, 'Edecia Muriel Ojeda Barrientos', 'mojeda@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (110, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (111, 'Marcela Rosana Patzi', 'mpatzi@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (111, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (112, 'Marisa Sandoval', 'msandoval@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (112, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (113, 'Martín Silvestre Segovia Stanoss', 'msegovia@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (113, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (114, 'María Rosa Taddeucci', 'mtaddeucci@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (114, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (115, 'Marcos Daniel Tenaglia', 'mtenaglia@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (115, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (116, 'Marcela Alejandra Triviño', 'mtrivino@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (116, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (117, 'Miriam Liliana Vázquez', 'mvazquez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (117, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (118, 'María Lastenia Vera', 'mvera@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (118, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (119, 'María Lourdes Villanueva', 'mvillanueva@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (119, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (120, 'María Gloria Villar', 'mvillar@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (120, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (121, 'Noemí Elizabeth Ábalos', 'nabalos@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (121, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (122, 'Nicolás Eduardo Albrieu', 'nalbrieu@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (122, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (123, 'Néstor Horacio Bórquez', 'nborquez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (123, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (124, 'Néstor Cortez', 'ncortez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (124, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (125, 'Nadia Carolina Gugini Cano', 'ngugini@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (125, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (126, 'Nancy Mancilla Haselbach', 'nmancilla@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (126, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (127, 'Natalia Michniuk', 'nmichniuk@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (127, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (128, 'Albert Aníbal Osiris Sofia', 'osofia@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (128, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (129, 'Pamela Beatriz Alvarez', 'palvarez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (129, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (130, 'Patricia Susana Arias', 'parias@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (130, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (131, 'Pedro Ignacio Cornejo', 'pcornejo@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (131, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (132, 'Pablo César Crotti', 'pcrotti@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (132, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (133, 'Pedro De Carli', 'pdecarli@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (133, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (134, 'Paula Gabriela Diez', 'pdiez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (134, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (135, 'Patricia Adelina Frías', 'pfrias@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (135, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (136, 'Pablo Ramón Giménez', 'pgimenez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (136, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (137, 'Pablo Marcelo Godoy', 'pgodoy@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (137, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (138, 'María Pilar Melano', 'pmelano@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (138, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (139, 'Paula Millado', 'pmillado@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (139, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (140, 'Pablo Martín Paiva', 'ppaiva@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (140, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (141, 'Paula Natalia Paredes', 'pparedes@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (141, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (142, 'Pablo Peri', 'pperi@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (142, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (143, 'Patricio Triñanes Barrientos', 'ptrinanes@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (143, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (144, 'Patricia del Carmen Zapata', 'pzapata@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (144, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (145, 'Romina Alejandra Behrens', 'rbehrens@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (145, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (146, 'Raquel Noemí Escobar', 'rescobar@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (146, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (147, 'Roberto Farías', 'rfarias@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (147, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (148, 'Rafael Roberto García', 'rgarcia@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (148, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (149, 'Rubén Groba', 'rgroba@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (149, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (150, 'Rafael Oliva', 'roliva@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (150, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (151, 'Rubén Oscar Zárate', 'rzarate@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (151, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (152, 'Sabrina Billoni', 'sbilloni@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (152, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (153, 'Sergio Raúl Bonotto', 'sbonotto@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (153, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (154, 'Silvina del Valle Córdoba', 'scordoba@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (154, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (155, 'Sebastián Hernández', 'shernandez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (155, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (156, 'Sandra Casas', 'sicasas@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (156, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (157, 'Susana Martínez', 'smartinez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (157, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (158, 'Silvio Gabriel Rotman', 'srotman@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (158, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (159, 'Silvia Andrea Saldivia', 'ssaldivia@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (159, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (160, 'Sara Lía Noelia Segovia Oggero', 'ssegovia@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (160, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (161, 'Sandra Vilca', 'svilca@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (161, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (162, 'Verónica Bibiana Corbacho', 'vcorbacho@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (162, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (163, 'Verónica Soledad García', 'vgarcia@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (163, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (164, 'Valeria del Carmen Oyarzo', 'voyarzo@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (164, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (165, 'Víctor Utrilla', 'vutrilla@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (165, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (166, 'Viviana Soledad Velásquez', 'vvelazquez@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (166, 9);
INSERT INTO `usuario` (`id`, `nombre`, `email`, `idEscuela`, `idDepartamento`) VALUES (167, 'Walter Altamirano', 'waltamirano@uarg.unpa.edu.ar', NULL, NULL);
INSERT INTO `usuario_rol` (`id_usuario`, `id_rol`) VALUES (167, 9);


-- Regímenes oficiales por cuatrimestre (Disp. 034/2026 DCS + Disp. 07/26 CNE) y plazos (RF-28 / ADR-032)
-- Carga oficial de regímenes por cuatrimestre según Disp. N° 034/2026 (DCS) y Disp. N° 07/26 (CNE)
UPDATE `asignatura` SET `cuatrimestre` = '1';
UPDATE `asignatura` SET `cuatrimestre` = '2' WHERE `id` IN (
  '0003', '0139', '0324', '0390', '0394', '0395', '0397', '0398', '0406', '0407', '0408', '0415', '0418', '0433', '0439',
  '0442', '0912', '0917', '0919', '0921', '0923', '0967', '1020', '1021', '1025', '1026', '1027', '1032', '1033', '1034',
  '1038', '1039', '1067', '1070', '1072', '1073', '1074', '1079', '1108', '1122', '1133', '1138', '1139', '1149', '1150',
  '1151', '1152', '1158', '1159', '1160', '1197', '1221', '1233', '1236', '1237', '1245', '1249', '1250', '1261', '1262',
  '1279', '1284', '1345', '1375', '1376', '1377', '1382', '1383', '1385', '1388', '1390', '1391', '1394', '1440', '1441',
  '1442', '1443', '1450', '1451', '1452', '1457', '1459', '1462', '1466', '1469', '1470', '1479', '1483', '1484', '1488',
  '1494', '1495', '1496', '1499', '1501', '1502', '1504', '1505', '1517', '1522', '1523', '1524', '1529', '1530', '1533',
  '1534', '1550', '1562', '1599', '1610', '1617', '1618', '1620', '1621', '1622', '1628', '1629', '1643', '1644', '1646',
  '1656', '1661', '1662', '1670', '1676', '1677', '1683', '1687', '1784', '1785', '1786', '1787', '1793', '1797', '1798',
  '1805', '1806', '1807', '1808', '1814', '1815', '1835', '1836', '1837', '1839', '1846', '1903', '1904', '2138', '2195',
  '2319', '2342', '2343', '2348', '2349', '2352', '2358', '2359', '2364', '2366', '2370', '2526', '2527', '2530', '2531',
  '2534', '2618', '2651', '2706', '2707', 'S001', 'S003', 'S004'
);
UPDATE `asignatura` SET `cuatrimestre` = 'A' WHERE `id` IN (
  '0901', '0903', '0926', '1103', '1264', '1393', '1439', '1445', '1446', '1447', '1448', '1449', '1453', '1454', '1512',
  '1514', '1515', '1516', '1521', '1559', '1560', '1563', '1616', '1682', '1792', '1800', '1833', '1840', '1841', '1843',
  '1844', '2340', '2341', '2344', '2350', '2351', '2353', '2354', '2355', '2361', '2365', '2368', '2369', '4090'
) OR `nombre` LIKE '%(A)%';

INSERT INTO `configuracion_sistema` (`clave`, `valor`, `descripcion`) VALUES
  ('plazo_1c_inicio', '11-30', 'Fecha de inicio (MM-DD) del plazo de presentación para 1.° Cuatrimestre y Anuales (30 de noviembre)'),
  ('plazo_1c_fin', '03-30', 'Fecha de cierre (MM-DD) del plazo de presentación para 1.° Cuatrimestre y Anuales (30 de marzo)'),
  ('plazo_2c_inicio', '06-30', 'Fecha de inicio (MM-DD) del plazo de presentación para 2.° Cuatrimestre (30 de junio)'),
  ('plazo_2c_fin', '08-31', 'Fecha de cierre (MM-DD) del plazo de presentación para 2.° Cuatrimestre (31 de agosto)'),
  ('asignaturas_plazo_habilitado', '', 'Lista de códigos de asignaturas con carga excepcional habilitada fuera de plazo por VA, separados por coma')
ON DUPLICATE KEY UPDATE `valor` = VALUES(`valor`), `descripcion` = VALUES(`descripcion`);

SET FOREIGN_KEY_CHECKS = 1;

-- ==============================================================================
-- TRAZA - Migración: Solo Planes Actuales (Vigentes) y Plazos por Cuatrimestre (RF-28)
-- ADR-032 — Compatible con MySQL 8+ y MariaDB 10.6+ (idempotente)
-- ==============================================================================
USE `bdgef_traza`;

-- 1. Agregar columna `cuatrimestre` a `asignatura` si no existe
--    Valores: '1' = 1.° Cuatrimestre, '2' = 2.° Cuatrimestre, 'A' = Anual (usa plazo del 1.° Cuatrimestre)
SET @colCuat := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'asignatura'
      AND COLUMN_NAME = 'cuatrimestre'
);
SET @sqlCuat := IF(
    @colCuat = 0,
    "ALTER TABLE `asignatura` ADD COLUMN `cuatrimestre` ENUM('1','2','A') NOT NULL DEFAULT '1' COMMENT '1: 1er cuatrimestre, 2: 2do cuatrimestre, A: Anual (plazo 1er cuatrimestre)' AFTER `es_institucional`",
    'SELECT 1'
);
PREPARE stmtCuat FROM @sqlCuat;
EXECUTE stmtCuat;
DEALLOCATE PREPARE stmtCuat;

-- 2. -- Carga oficial de regímenes por cuatrimestre según Disp. N° 034/2026 (DCS) y Disp. N° 07/26 (CNE)
UPDATE `asignatura` SET `cuatrimestre` = '1';
UPDATE `asignatura` SET `cuatrimestre` = '2' WHERE `id` IN (
  '0003', '0139', '0324', '0390', '0394', '0395', '0397', '0398', '0406', '0407', '0408', '0415', '0418', '0433', '0439',
  '0442', '0912', '0917', '0919', '0921', '0923', '0967', '1020', '1021', '1025', '1026', '1027', '1032', '1033', '1034',
  '1038', '1039', '1067', '1070', '1072', '1073', '1074', '1079', '1108', '1122', '1133', '1138', '1139', '1149', '1150',
  '1151', '1152', '1158', '1159', '1160', '1197', '1221', '1233', '1236', '1237', '1245', '1249', '1250', '1261', '1262',
  '1279', '1284', '1345', '1375', '1376', '1377', '1382', '1383', '1385', '1388', '1390', '1391', '1394', '1440', '1441',
  '1442', '1443', '1450', '1451', '1452', '1457', '1459', '1462', '1466', '1469', '1470', '1479', '1483', '1484', '1488',
  '1494', '1495', '1496', '1499', '1501', '1502', '1504', '1505', '1517', '1522', '1523', '1524', '1529', '1530', '1533',
  '1534', '1550', '1562', '1599', '1610', '1617', '1618', '1620', '1621', '1622', '1628', '1629', '1643', '1644', '1646',
  '1656', '1661', '1662', '1670', '1676', '1677', '1683', '1687', '1784', '1785', '1786', '1787', '1793', '1797', '1798',
  '1805', '1806', '1807', '1808', '1814', '1815', '1835', '1836', '1837', '1839', '1846', '1903', '1904', '2138', '2195',
  '2319', '2342', '2343', '2348', '2349', '2352', '2358', '2359', '2364', '2366', '2370', '2526', '2527', '2530', '2531',
  '2534', '2618', '2651', '2706', '2707', 'S001', 'S003', 'S004'
);
UPDATE `asignatura` SET `cuatrimestre` = 'A' WHERE `id` IN (
  '0901', '0903', '0926', '1103', '1264', '1393', '1439', '1445', '1446', '1447', '1448', '1449', '1453', '1454', '1512',
  '1514', '1515', '1516', '1521', '1559', '1560', '1563', '1616', '1682', '1792', '1800', '1833', '1840', '1841', '1843',
  '1844', '2340', '2341', '2344', '2350', '2351', '2353', '2354', '2355', '2361', '2365', '2368', '2369', '4090'
) OR `nombre` LIKE '%(A)%';


-- 3. Registrar plazos institucionales en `configuracion_sistema` (idempotente)
INSERT IGNORE INTO `configuracion_sistema` (`clave`, `valor`, `descripcion`) VALUES
  ('plazo_1c_inicio', '11-30', 'Fecha de inicio (MM-DD) del plazo de presentación para 1.° Cuatrimestre y Anuales (30 de noviembre)'),
  ('plazo_1c_fin', '03-30', 'Fecha de cierre (MM-DD) del plazo de presentación para 1.° Cuatrimestre y Anuales (30 de marzo)'),
  ('plazo_2c_inicio', '06-30', 'Fecha de inicio (MM-DD) del plazo de presentación para 2.° Cuatrimestre (30 de junio)'),
  ('plazo_2c_fin', '08-31', 'Fecha de cierre (MM-DD) del plazo de presentación para 2.° Cuatrimestre (31 de agosto)'),
  ('asignaturas_plazo_habilitado', '', 'Lista de códigos de asignaturas con carga excepcional habilitada fuera de plazo por VA, separados por coma');

-- 4. Marcar como finalizados (anio_fin) los planes viejos que ya fueron reemplazados por un plan más reciente vigente en la misma carrera
UPDATE `plan` p_viejo
INNER JOIN (
    SELECT `idCarrera`, MAX(`anio_inicio`) AS max_inicio
    FROM `plan`
    WHERE `anio_fin` IS NULL
    GROUP BY `idCarrera`
    HAVING COUNT(*) > 1
) p_rec ON p_viejo.`idCarrera` = p_rec.`idCarrera`
SET p_viejo.`anio_fin` = (p_rec.`max_inicio` - 1)
WHERE p_viejo.`anio_fin` IS NULL
  AND p_viejo.`anio_inicio` < p_rec.`max_inicio`;

-- 5. Desactivar en `carrera_asignatura` las materias que pertenecen EXCLUSIVAMENTE a planes finalizados (planes viejos)
UPDATE `carrera_asignatura` ca
SET ca.`activo` = b'0'
WHERE EXISTS (
    SELECT 1
    FROM `plan_asignatura` pa_all
    WHERE pa_all.`idAsignatura` = ca.`idAsignatura`
)
AND NOT EXISTS (
    SELECT 1
    FROM `plan_asignatura` pa_vig
    INNER JOIN `plan` pl_vig ON pa_vig.`idPlan` = pl_vig.`id`
    WHERE pa_vig.`idAsignatura` = ca.`idAsignatura`
      AND pl_vig.`anio_fin` IS NULL
);
