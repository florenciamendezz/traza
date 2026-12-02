<?php
include_once '../lib/ControlAcceso.Class.php';
require_once '../modeloSistema/BDConexionSistema.Class.php';

// Cabecera JSON
header('Content-Type: application/json; charset=UTF-8');

// Validar que el usuario tenga rol de Administrador o Vinculación Académica
$usuario = $_SESSION['usuario'];
$rol = (isset($usuario->roles) && is_array($usuario->roles) && count($usuario->roles) > 0) ? $usuario->roles[0]->nombre : '';
if ($rol != PermisosSistema::ROL_ADMIN && $rol != PermisosSistema::ROL_VINCULACION_ACADEMICA) {
    echo json_encode(['success' => false, 'error' => 'No autorizado']);
    exit();
}

// Validar que la petición sea POST y que vengan los parámetros requeridos
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'error' => 'Método no permitido']);
    exit();
}

$idAsignatura = isset($_POST['idAsignatura']) ? trim($_POST['idAsignatura']) : null;
$idsProfesoresRaw = isset($_POST['idsProfesores']) && is_array($_POST['idsProfesores']) ? $_POST['idsProfesores'] : [];
$idsNuevos = array_values(array_unique(array_filter(array_map('intval', $idsProfesoresRaw), function ($v) {
    return $v > 0;
})));

if (empty($idAsignatura)) {
    echo json_encode(['success' => false, 'error' => 'Parámetros requeridos faltantes']);
    exit();
}

try {
    $db = BDConexionSistema::getInstancia();
    $idAsignaturaEscaped = $db->real_escape_string($idAsignatura);

    // 1. Obtener responsables anteriores para identificar altas y bajas reales
    $idsAnteriores = [];
    $resPrev = $db->query("SELECT idProfesor FROM asignatura_responsable WHERE idAsignatura = '{$idAsignaturaEscaped}'");
    if ($resPrev) {
        while ($rowPrev = $resPrev->fetch_assoc()) {
            $idsAnteriores[] = intval($rowPrev['idProfesor']);
        }
    }
    $idsAnteriores = array_values(array_unique($idsAnteriores));

    $idsAgregados = array_values(array_diff($idsNuevos, $idsAnteriores));
    $idsEliminados = array_values(array_diff($idsAnteriores, $idsNuevos));

    // 2. Iniciar transacción y actualizar responsables
    $db->autocommit(FALSE);

    $sqlDelete = "DELETE FROM asignatura_responsable WHERE idAsignatura = '{$idAsignaturaEscaped}'";
    if (!$db->query($sqlDelete)) {
        throw new Exception("Error al limpiar responsables anteriores: " . $db->error);
    }

    if (!empty($idsNuevos)) {
        $values = [];
        foreach ($idsNuevos as $idProfVal) {
            $values[] = "('{$idAsignaturaEscaped}', {$idProfVal})";
        }
        $sqlInsert = "INSERT INTO asignatura_responsable (idAsignatura, idProfesor) VALUES " . implode(', ', $values);
        if (!$db->query($sqlInsert)) {
            throw new Exception("Error al insertar nuevos responsables: " . $db->error);
        }
    }

    $db->commit();
    $db->autocommit(TRUE);

    // 3. Notificar automáticamente por correo a los profesores agregados o dados de baja
    $notificados = 0;
    $idsAfectados = array_values(array_unique(array_merge($idsAgregados, $idsEliminados)));
    if (!empty($idsAfectados)) {
        $mailLib = '../lib/notificacionesMail/notificacionCircuitoTraza.php';
        if (file_exists($mailLib)) {
            include_once $mailLib;
            if (class_exists('notificacionCircuitoTraza')) {
                $inIds = implode(',', array_map('intval', $idsAfectados));
                $resProfs = $db->query("SELECT id, nombre, apellido, email FROM profesor WHERE id IN ({$inIds})");
                $profsInfo = [];
                if ($resProfs) {
                    while ($rp = $resProfs->fetch_assoc()) {
                        $profsInfo[intval($rp['id'])] = $rp;
                    }
                }

                foreach ($idsAgregados as $idP) {
                    if (!empty($profsInfo[$idP]['email'])) {
                        $nomComp = trim(($profsInfo[$idP]['nombre'] ?? '') . ' ' . ($profsInfo[$idP]['apellido'] ?? ''));
                        try {
                            if (notificacionCircuitoTraza::notificarCambioSituacionRevista($idAsignatura, $profsInfo[$idP]['email'], $nomComp, 'alta')) {
                                $notificados++;
                            }
                        } catch (Exception $eMail) {
                            error_log("Error notificando alta de revista al profesor {$idP}: " . $eMail->getMessage());
                        }
                    }
                }

                foreach ($idsEliminados as $idP) {
                    if (!empty($profsInfo[$idP]['email'])) {
                        $nomComp = trim(($profsInfo[$idP]['nombre'] ?? '') . ' ' . ($profsInfo[$idP]['apellido'] ?? ''));
                        try {
                            if (notificacionCircuitoTraza::notificarCambioSituacionRevista($idAsignatura, $profsInfo[$idP]['email'], $nomComp, 'baja')) {
                                $notificados++;
                            }
                        } catch (Exception $eMail) {
                            error_log("Error notificando baja de revista al profesor {$idP}: " . $eMail->getMessage());
                        }
                    }
                }
            }
        }
    }

    echo json_encode(['success' => true, 'notificados' => $notificados]);
} catch (Exception $e) {
    if (isset($db)) {
        $db->rollback();
        $db->autocommit(TRUE);
    }
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}
?>
