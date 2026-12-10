<?php
include_once '../../../modeloSistema/BDConexionSistema.Class.php';
include_once '../../../lib/ControlAcceso.Class.php';
include_once '../../../lib/PlazoHelper.Class.php';

if (!ControlAcceso::verificaPermiso(PermisosSistema::PERMISO_CARRERAS)) {
    echo json_encode(['success' => false, 'error' => 'Permiso denegado.']);
    exit;
}

if (isset($_POST['codCarrera']) && isset($_POST['id']) && isset($_POST['nombre']) && isset($_POST['idDepartamento']) && isset($_POST['idEscuela'])) {
    $codCarrera = $_POST['codCarrera'];
    $id = $_POST['id'];
    $nombre = $_POST['nombre'];
    $idDepartamento = $_POST['idDepartamento'];
    $idEscuela = $_POST['idEscuela'];
    $cuatrimestre = PlazoHelper::normalizarCuatrimestre($_POST['cuatrimestre'] ?? '1');
    $responsables = isset($_POST['responsables']) ? $_POST['responsables'] : [];

    $db = BDConexionSistema::getInstancia();

    // 1. Validar que no exista
    $stmtCheck = $db->prepare("SELECT id FROM asignatura WHERE id = ?");
    $stmtCheck->bind_param("s", $id);
    $stmtCheck->execute();
    $resCheck = $stmtCheck->get_result();
    if ($resCheck && $resCheck->num_rows > 0) {
        $stmtCheck->close();
        echo json_encode(['success' => false, 'error' => 'Ya existe una asignatura con el código ' . $id]);
        exit;
    }
    $stmtCheck->close();

    // 2. Iniciar transacción
    $db->begin_transaction();

    try {
        // 3. Insertar asignatura (con cuatrimestre si existe la columna)
        if (PlazoHelper::existeColumnaCuatrimestre()) {
            $stmt = $db->prepare("INSERT INTO asignatura (id, nombre, idDepartamento, idEscuela, cuatrimestre) VALUES (?, ?, ?, ?, ?)");
            $stmt->bind_param("ssiis", $id, $nombre, $idDepartamento, $idEscuela, $cuatrimestre);
        } else {
            $stmt = $db->prepare("INSERT INTO asignatura (id, nombre, idDepartamento, idEscuela) VALUES (?, ?, ?, ?)");
            $stmt->bind_param("ssii", $id, $nombre, $idDepartamento, $idEscuela);
        }
        if (!$stmt->execute()) {
            throw new Exception("Error al insertar asignatura: " . $stmt->error);
        }
        $stmt->close();

        // 4. Insertar responsables en asignatura_responsable
        if (!empty($responsables)) {
            $stmtResp = $db->prepare("INSERT INTO asignatura_responsable (idAsignatura, idProfesor) VALUES (?, ?)");
            foreach ($responsables as $respId) {
                $stmtResp->bind_param("ss", $id, $respId);
                if (!$stmtResp->execute()) {
                    throw new Exception("Error al insertar responsable: " . $stmtResp->error);
                }
            }
            $stmtResp->close();
        }

        // 5. Insertar relación en carrera_asignatura
        $stmtCarrera = $db->prepare("INSERT INTO carrera_asignatura (idCarrera, idAsignatura, activo) VALUES (?, ?, b'1')");
        $stmtCarrera->bind_param("ss", $codCarrera, $id);
        if (!$stmtCarrera->execute()) {
            throw new Exception("Error al asociar asignatura a la carrera: " . $stmtCarrera->error);
        }
        $stmtCarrera->close();

        // 6. Asociar automáticamente al plan vigente actual de la carrera si existe
        $stmtPlanVig = $db->prepare("SELECT id FROM plan WHERE idCarrera = ? AND anio_fin IS NULL ORDER BY anio_inicio DESC LIMIT 1");
        if ($stmtPlanVig) {
            $stmtPlanVig->bind_param("s", $codCarrera);
            $stmtPlanVig->execute();
            $resPlanVig = $stmtPlanVig->get_result();
            if ($resPlanVig && $rowPV = $resPlanVig->fetch_assoc()) {
                $idPlanVig = $rowPV['id'];
                $stmtPa = $db->prepare("INSERT IGNORE INTO plan_asignatura (idPlan, idAsignatura, tieneCorrelativa) VALUES (?, ?, b'0')");
                if ($stmtPa) {
                    $stmtPa->bind_param("ss", $idPlanVig, $id);
                    $stmtPa->execute();
                    $stmtPa->close();
                }
            }
            $stmtPlanVig->close();
        }

        $db->commit();
        echo json_encode(['success' => true]);

    } catch (Exception $e) {
        $db->rollback();
        echo json_encode(['success' => false, 'error' => $e->getMessage()]);
    }
} else {
    echo json_encode(['success' => false, 'error' => 'Parámetros incompletos.']);
}
