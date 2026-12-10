<?php
require_once __DIR__ . '/../../../modeloSistema/BDConexionSistema.Class.php';
$db = BDConexionSistema::getInstancia();

// Asignatura 0174 - Programación I (Escuela 8, Depto 1, no institucional)
$q1 = $db->query("INSERT IGNORE INTO asignatura (id, nombre, idDepartamento, idEscuela, es_institucional) VALUES ('0174', 'Programación I', 1, 8, 0)");
if (!$q1) echo "Err 0174: " . $db->error . "\n";

// Asignatura 1108 - Ciencia, Universidad y Sociedad (Escuela 4, Depto 2, institucional)
$q2 = $db->query("INSERT IGNORE INTO asignatura (id, nombre, idDepartamento, idEscuela, es_institucional) VALUES ('1108', 'Ciencia, Universidad y Sociedad', 2, 4, 1)");
if (!$q2) echo "Err 1108: " . $db->error . "\n";

// Planes para carrera 016
$q3 = $db->query("INSERT IGNORE INTO plan (id, anio_inicio, idCarrera, anio_fin) VALUES ('016P5', 2013, '016', 2023)");
if (!$q3) echo "Err 016P5: " . $db->error . "\n";

$q4 = $db->query("INSERT IGNORE INTO plan (id, anio_inicio, idCarrera, anio_fin) VALUES ('016P9', 2024, '016', NULL)");
if (!$q4) echo "Err 016P9: " . $db->error . "\n";

// Asegurar asociación de 0174 y 1108 al plan vigente 016P9 (ADR-032: solo planes actuales)
$db->query("INSERT IGNORE INTO plan_asignatura (idPlan, idAsignatura, tieneCorrelativa) VALUES ('016P9', '0174', b'0')");
$db->query("INSERT IGNORE INTO plan_asignatura (idPlan, idAsignatura, tieneCorrelativa) VALUES ('016P9', '1108', b'0')");
$db->query("INSERT IGNORE INTO carrera_asignatura (idCarrera, idAsignatura, activo) VALUES ('016', '0174', b'1')");

echo "OK_SEED_BASE\n";
