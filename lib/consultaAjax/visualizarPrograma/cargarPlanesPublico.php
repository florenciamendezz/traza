<?php
error_reporting(0);

// Endpoint público: retorna los planes de estudio de una carrera para el buscador de portada
include_once __DIR__ . '/../../../modeloSistema/BDConexionSistema.Class.php';

$idCarrera = isset($_POST['idCarrera']) ? trim((string) $_POST['idCarrera']) : '';
$html = '<option value="todos">Todos los planes</option>';

if ($idCarrera !== '') {
    $db = BDConexionSistema::getInstancia();
    $stmt = $db->prepare("SELECT id, anio_inicio, anio_fin FROM plan WHERE idCarrera = ? AND anio_fin IS NULL ORDER BY anio_inicio DESC, id DESC");
    if ($stmt) {
        $stmt->bind_param("s", $idCarrera);
        $stmt->execute();
        $res = $stmt->get_result();
        if ($res && $res->num_rows > 0) {
            while ($row = $res->fetch_assoc()) {
                $idPlan = htmlspecialchars($row['id'], ENT_QUOTES, 'UTF-8');
                $anioIni = !empty($row['anio_inicio']) ? (string) $row['anio_inicio'] : '';
                $anioFin = !empty($row['anio_fin']) ? (string) $row['anio_fin'] : '';
                $periodo = '';
                if ($anioIni !== '' && $anioFin !== '') {
                    $periodo = " ({$anioIni} - {$anioFin})";
                } elseif ($anioIni !== '') {
                    $periodo = " (Plan {$anioIni})";
                }
                $html .= '<option value="' . $idPlan . '">' . $idPlan . $periodo . '</option>';
            }
        }
        $stmt->close();
    }
}

echo $html;
