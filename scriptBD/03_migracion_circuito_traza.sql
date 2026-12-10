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
