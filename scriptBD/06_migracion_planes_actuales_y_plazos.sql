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
