<?php
error_reporting(0);

// Lista todas las carreras disponibles para consulta p?blica (independiente de vigencia de planes de estudio)
include_once __DIR__ . '/../../modeloSistema/BDConexionSistema.Class.php';

$db = BDConexionSistema::getInstancia();
$res = $db->query("SELECT id, nombre FROM carrera ORDER BY nombre ASC");

$carreras = '';
if ($res && $res->num_rows > 0) {
    while ($row = $res->fetch_assoc()) {
        $idEsc = htmlspecialchars($row['id'], ENT_QUOTES, 'UTF-8');
        $nomEsc = htmlspecialchars($row['nombre'], ENT_QUOTES, 'UTF-8');
        $carreras .= '<option value="' . $idEsc . '">' . $idEsc . ' - ' . $nomEsc . '</option>';
    }
}

echo $carreras;
