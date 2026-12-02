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
  ('asignaturas_ocultas_panel_va', '', 'Lista de IDs de asignaturas sin programa ocultas en el panel VA, separados por coma');

UPDATE `asignatura` SET `es_institucional` = 1 WHERE `id` IN ('1108', '0901', '1107');
