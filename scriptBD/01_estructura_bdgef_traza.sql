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
