<?php
include_once '../lib/ControlAcceso.Class.php';
ControlAcceso::verificaLogin();
ControlAcceso::requiereCsrf();
include_once '../lib/notificacionesMail/constantesMail.php';
include_once '../modeloSistema/ProgramaPDFDetalle.Class.php';

if ($_SERVER['REQUEST_METHOD'] == 'POST' && isset($_POST['idPrograma'])) {
    $idPrograma = intval($_POST['idPrograma']);

    $programa = new ProgramaPDFDetalle($idPrograma);
    if (!$programa->getId()) {
        echo "<script>alert('Programa no encontrado.'); window.history.back();</script>";
        exit;
    }

    $idAsignatura = $programa->getIdAsignatura();
    include_once '../modeloSistema/Asignatura.Class.php';

    $Usuario = $_SESSION['usuario'];
    $rolNombre = $Usuario->roles[0]->nombre ?? '';
    $email = strtolower(trim($Usuario->email ?? ''));
    $esProfesorRol = ControlAcceso::tieneRol(PermisosSistema::ROL_PROFESOR);

    // Identificar la asignatura, el circuito y el estado actual
    $asignatura = new Asignatura($idAsignatura);
    $circuito = $programa->determinarCircuito($idAsignatura);
    $estadoActual = $programa->obtenerEstadoActual();

    // Verificar si el usuario es profesor responsable de esta asignatura (soporta doble rol Director + Profesor)
    $esResponsableAsig = false;
    if ($esProfesorRol && $email !== '') {
        $db = BDConexionSistema::getInstancia();
        $stmtProf = $db->prepare("SELECT p.id FROM profesor p
                                  LEFT JOIN profesor_asignatura pa ON pa.idProfesor = p.id AND pa.idAsignatura = ?
                                  LEFT JOIN asignatura_responsable ar ON ar.idProfesor = p.id AND ar.idAsignatura = ?
                                  WHERE LOWER(p.email) = ? AND (pa.idAsignatura IS NOT NULL OR ar.idAsignatura IS NOT NULL) LIMIT 1");
        if ($stmtProf) {
            $stmtProf->bind_param("sss", $idAsignatura, $idAsignatura, $email);
            $stmtProf->execute();
            $resProf = $stmtProf->get_result();
            $esResponsableAsig = ($resProf && $resProf->num_rows > 0);
            $stmtProf->close();
        }
    }

    // Determinar si en esta acción actúa como Profesor (enviando su Borrador o Devuelto) o como Revisor
    $actuaComoProfesor = $esProfesorRol
        && $esResponsableAsig
        && $programa->getEnRevision() == 0
        && $programa->getAprobadoVaFirma() != 1
        && in_array($estadoActual, ['Borrador', 'Devuelto al Profesor'], true);

    // Validación Anti-IDOR de Jurisdicción (SEC-011)
    if (!$actuaComoProfesor) {
        if ($rolNombre === 'Director de Departamento') {
            $idDeptoUsuario = ControlAcceso::obtenerIdDepartamentoUsuario();
            if ($idDeptoUsuario === null) {
                $idDeptoUsuario = ($email === strtolower(defined('MAIL_DEPTO_CS') ? MAIL_DEPTO_CS : '')) ? 2 : 1;
            }
            $idDeptoAsig = in_array((string) $asignatura->getIdDepartamento(), ['1', '6', '7', '8', '11'], true) ? 1 : 2;
            if ($idDeptoAsig !== intval($idDeptoUsuario)) {
                http_response_code(403);
                die("Acceso denegado: No tiene jurisdicción sobre asignaturas de este departamento.");
            }
        } elseif ($rolNombre === 'Director de Escuela' || $rolNombre === 'Secretario de Escuela') {
            if ($asignatura->getEsInstitucional() == 1) {
                http_response_code(403);
                die("Acceso denegado: Las asignaturas institucionales no corresponden al ámbito de Escuela.");
            }
            $idEscuelaUsuario = ControlAcceso::obtenerIdEscuelaUsuario();
            if ($idEscuelaUsuario !== null && intval($asignatura->getIdEscuela()) !== intval($idEscuelaUsuario)) {
                http_response_code(403);
                die("Acceso denegado: No tiene jurisdicción sobre asignaturas de esta escuela.");
            }
        } elseif ($rolNombre === 'Profesor') {
            if (!$esResponsableAsig) {
                http_response_code(403);
                die("Acceso denegado: Usted no es profesor responsable de esta asignatura.");
            }
        }
    }

    // Validar quién está enviando y que el estado sea coherente
    $esPermitido = false;
    $notificacionFn = '';

    if ($actuaComoProfesor || $rolNombre == 'Profesor') {
        // El profesor (o Director con doble rol Profesor) envía el borrador inicial o devuelto
        if ($programa->getEnRevision() == 0 && $programa->getAprobadoVaFirma() != 1) {
            $esPermitido = true;
            if ($circuito == 'estandar') {
                $notificacionFn = 'notificarEnvioAEscuela';
            } else {
                $notificacionFn = 'notificarEnvioAVA';
            }
        }
    } elseif ($rolNombre == 'Director de Escuela' || $rolNombre == 'Secretario de Escuela') {
        // La escuela envía después de haber subido el PDF (aprobado_escuela = 1, en_revision = 0)
        if ($programa->getAprobadoEscuela() == 1 && $programa->getEnRevision() == 0 && $programa->getAprobadoVa() === null) {
            $esPermitido = true;
            $notificacionFn = 'notificarEnvioAVA';
        }
    } elseif ($rolNombre == 'Vinculación Académica' || $rolNombre == 'Administrador') {
        // El VA envía a Depto después de acreditar (aprobado_va = 1, en_revision = 0)
        if ($programa->getAprobadoVa() == 1 && $programa->getEnRevision() == 0 && $programa->getAprobadoDepto() === null) {
            $esPermitido = true;
            $notificacionFn = 'notificarEnvioADepto';
        }
    } elseif ($rolNombre == 'Director de Departamento') {
        // El Depto envía a firma final después de revisar nómina (aprobado_depto = 1, en_revision = 0)
        if ($programa->getAprobadoDepto() == 1 && $programa->getEnRevision() == 0 && $programa->getAprobadoVaFirma() === null) {
            $esPermitido = true;
            $notificacionFn = 'notificarEnvioAVA';
        }
    }

    if (!$esPermitido) {
        echo "<script>alert('Acción no permitida o el programa no está en el estado adecuado para ser enviado.'); window.history.back();</script>";
        exit;
    }

    // Avanzar en el circuito
    $resultado = $programa->enviarAlSiguiente();

    if ($resultado) {
        // Marcar devoluciones previas como resueltas si envía el Profesor (incluye doble rol)
        if ($actuaComoProfesor || $rolNombre == 'Profesor') {
            $idPdf = intval($programa->getId());
            $idLegacy = intval($programa->getProgramaLegacyId());
            $sqlMarkResolved = "UPDATE programa_devoluciones SET resuelto = 1
                                WHERE (id_programa_pdf = {$idPdf}" . ($idLegacy ? " OR id_programa = {$idLegacy}" : "") . ") AND resuelto = 0";
            BDConexionSistema::getInstancia()->query($sqlMarkResolved);
        }

        // Intentar enviar notificación si existe la librería
        $mailLib = '../lib/notificacionesMail/notificacionCircuitoTraza.php';
        if (file_exists($mailLib)) {
            include_once $mailLib;
            if (class_exists('notificacionCircuitoTraza')) {
                $idAsignatura = $programa->getIdAsignatura();
                $anio = $programa->getAnio();
                if ($notificacionFn == 'notificarEnvioAEscuela') {
                    notificacionCircuitoTraza::notificarEnvioAEscuela($idAsignatura, $anio);
                } elseif ($notificacionFn == 'notificarEnvioAVA') {
                    $origen = 'Escuela';
                    if ($actuaComoProfesor || $rolNombre == 'Profesor') {
                        $origen = 'Profesor';
                    } elseif ($rolNombre == 'Director de Departamento') {
                        $origen = 'Departamento';
                    }
                    notificacionCircuitoTraza::notificarEnvioAVA($idAsignatura, $anio, $origen);
                } elseif ($notificacionFn == 'notificarEnvioADepto') {
                    notificacionCircuitoTraza::notificarEnvioADepto($idAsignatura, $anio);
                }
            }
        }

        $redirectUrl = $actuaComoProfesor ? '../vista/asignaturasDeProfesor.php' : '../vista/inicio.php';
        echo "<script>alert('Programa enviado a la siguiente etapa de revisión correctamente.'); window.location.href = '{$redirectUrl}';</script>";
    } else {
        echo "<script>alert('Error al actualizar el estado en el circuito.'); window.history.back();</script>";
    }

} else {
    header("Location: ../vista/inicio.php");
}
?>
