<?php
/*
 * En este script se arman los option con los años correspondientes a los planes de estudio
 * vinculados a las asignaturas del profesor seleccionado (via asignatura_responsable).
 */

include_once '../../ControlAcceso.Class.php';
ControlAcceso::verificaLogin();
ControlAcceso::requierePermiso(PermisosSistema::PERMISO_GENERAR_INFORME_GERENCIAL);

include_once '../../../modeloSistema/Carrera.Class.php';
include_once '../../../modeloSistema/Plan.Class.php';
include_once '../../../modeloSistema/BDConexionSistema.Class.php';

$aniosOption = '';

if (isset($_POST['idProfesor'])) {
    $idProfesor = intval($_POST['idProfesor']);
    $db = BDConexionSistema::getInstancia();

    $sql = "SELECT DISTINCT p.id, p.anio_inicio, p.idCarrera, p.anio_fin
            FROM asignatura_responsable ar
            INNER JOIN plan_asignatura pa ON ar.idAsignatura = pa.idAsignatura
            INNER JOIN plan p ON pa.idPlan = p.id
            WHERE ar.idProfesor = ?";

    $stmt = $db->prepare($sql);
    if (!$stmt) {
        throw new Exception("Ocurrió un error al preparar la consulta de años de los Planes de Estudio.");
    }
    $stmt->bind_param("i", $idProfesor);
    $stmt->execute();
    $datos = $stmt->get_result();

    $anios = [];
    $anioActual = intval(date("Y"));
    if ($datos && $datos->num_rows > 0) {
        while ($row = $datos->fetch_assoc()) {
            $inicio = intval($row['anio_inicio']);
            $fin = is_null($row['anio_fin']) ? $anioActual : intval($row['anio_fin']);
            if ($inicio > 0 && $fin >= $inicio) {
                for ($index = $inicio; $index <= $fin; $index++) {
                    $anios[] = $index;
                }
            }
        }
    }
    $stmt->close();

    // Asegurar al menos el año actual si el profesor tiene asignaturas en programa_pdf_detalle
    $stmtPdf = $db->prepare("SELECT DISTINCT pp.anio
                             FROM asignatura_responsable ar
                             INNER JOIN programa_pdf_detalle pp ON ar.idAsignatura = pp.id_asignatura
                             WHERE ar.idProfesor = ?");
    if ($stmtPdf) {
        $stmtPdf->bind_param("i", $idProfesor);
        $stmtPdf->execute();
        $resPdf = $stmtPdf->get_result();
        while ($resPdf && $r = $resPdf->fetch_assoc()) {
            if (intval($r['anio']) > 0) {
                $anios[] = intval($r['anio']);
            }
        }
        $stmtPdf->close();
    }

    if (!empty($anios)) {
        $anios = array_unique($anios);
        rsort($anios);
        foreach ($anios as $anio) {
            $aniosOption .= '<option value="' . intval($anio) . '">' . intval($anio) . '</option>';
        }
    } else {
        $aniosOption .= '<option value="-1">La/s asignatura/s en las cuales es responsable no están vinculadas a planes de estudio</option>';
    }
}

echo $aniosOption;
