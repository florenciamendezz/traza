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
