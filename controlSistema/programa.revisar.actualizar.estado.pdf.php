<?php
include_once '../lib/ControlAcceso.Class.php';
include_once '../lib/notificacionesMail/constantesMail.php';
require_once '../modeloSistema/BDConexionSistema.Class.php';
require_once '../modeloSistema/ProgramaPDFDetalle.Class.php';
require_once '../modeloSistema/Asignatura.Class.php';

// Validar permisos
ControlAcceso::requierePermiso(PermisosSistema::PERMISO_REVISAR_PROGRAMA);
ControlAcceso::requiereCsrf();

if ($_SERVER["REQUEST_METHOD"] !== "POST"){
    header("location: ../vista/revisar.programas.php");
    exit;
}

$idProgramaPDF = intval($_POST["idPrograma"] ?? 0);
$programaPDF = new ProgramaPDFDetalle($idProgramaPDF);

if (!$programaPDF->getId()) {
    die("Error: Programa PDF no encontrado.");
}

$idAsignatura = $programaPDF->getIdAsignatura();
$asignatura = new Asignatura($idAsignatura);
$datosAsig = "<b>{$asignatura->getNombre()} - {$asignatura->getId()}</b>";

$Usuario = $_SESSION['usuario'];
$rol = $Usuario->roles[0]->nombre;
$email = strtolower(trim($Usuario->email ?? ''));

// Validación contextual de Jurisdicción (Anti-IDOR - SEC-011)
if ($rol === 'Director de Departamento') {
    $idDeptoUsuario = ControlAcceso::obtenerIdDepartamentoUsuario($Usuario);
    if ($idDeptoUsuario === null) {
        $db = BDConexionSistema::getInstancia();
        $stmt = $db->prepare("SELECT idDepartamento FROM profesor WHERE email = ? LIMIT 1");
        if ($stmt) {
            $stmt->bind_param("s", $email);
            $stmt->execute();
            $res = $stmt->get_result();
            if ($res && $row = $res->fetch_assoc()) {
                $idDeptoUsuario = intval($row['idDepartamento']);
            }
            $stmt->close();
        }
    }

    $idDeptoAsignatura = intval($asignatura->getIdDepartamento());
    if ($idDeptoUsuario === null || $idDeptoUsuario !== $idDeptoAsignatura) {
        error_log("[SEGURIDAD][SEC-011] IDOR bloqueado: Director Depto {$email} (Depto {$idDeptoUsuario}) intentó operar sobre asignatura {$idAsignatura} (Depto {$idDeptoAsignatura}).");
        http_response_code(403);
        die("Acceso denegado: No tiene jurisdicción sobre asignaturas de este departamento.");
    }
} elseif ($rol === 'Director de Escuela' || $rol === 'Secretario de Escuela') {
    if ($asignatura->getEsInstitucional() == 1) {
        http_response_code(403);
        die("Acceso denegado: Las asignaturas institucionales no corresponden al ámbito de Escuela.");
    }
    $idEscuelaUsuario = ControlAcceso::obtenerIdEscuelaUsuario($Usuario);
    if ($idEscuelaUsuario !== null && $idEscuelaUsuario !== intval($asignatura->getIdEscuela())) {
        http_response_code(403);
        die("Acceso denegado: La asignatura no pertenece a su Escuela asignada.");
    }
} elseif ($rol === 'Profesor') {
    $db = BDConexionSistema::getInstancia();
    $stmtProf = $db->prepare("SELECT p.id FROM profesor p 
                              LEFT JOIN profesor_asignatura pa ON pa.idProfesor = p.id AND pa.idAsignatura = ?
                              LEFT JOIN asignatura_responsable ar ON ar.idProfesor = p.id AND ar.idAsignatura = ?
                              WHERE p.email = ? AND (pa.idAsignatura IS NOT NULL OR ar.idAsignatura IS NOT NULL) LIMIT 1");
    if ($stmtProf) {
        $stmtProf->bind_param("sss", $idAsignatura, $idAsignatura, $email);
        $stmtProf->execute();
        $resProf = $stmtProf->get_result();
        $esResponsable = ($resProf && $resProf->num_rows > 0);
        $stmtProf->close();
        if (!$esResponsable) {
            http_response_code(403);
            die("Acceso denegado: Usted no es profesor responsable de esta asignatura.");
        }
    }
}

$mailLib = '../lib/notificacionesMail/notificacionCircuitoTraza.php';

if (isset($_POST["guardarComentarioAvanzado"])) {
    // Exclusivo para Escuela y Vinculación Académica (o Administrador)
    if (!in_array($rol, ['Director de Escuela', 'Secretario de Escuela', 'Vinculación Académica', 'Administrador'], true)) {
        http_response_code(403);
        die("Acceso denegado: Solo Escuela y Vinculación Académica pueden registrar comentarios sin cambio de estado.");
    }
    $comentario = trim($_POST["comentario"] ?? '');
    if ($comentario === '') {
        $_SESSION['mensajeRevisarPrograma'] = '<div class="alert alert-warning alert-dismissible fade show text-center" role="alert">Debe ingresar un comentario antes de guardar.<button type="button" class="close" data-dismiss="alert" aria-label="Close"><span aria-hidden="true">&times;</span></button></div>';
        header("location: ../vista/revisar.programa.pdf.php?id={$idProgramaPDF}");
        exit;
    }
    $accionEstado = $_POST["accionEstado"] ?? 'observacion'; // 'observacion', 'aprobar', 'desaprobar'
    $habilitarReentrega = isset($_POST["habilitarReentrega"]) ? 1 : 0;
    
    $idUsuario = intval($Usuario->id);
    $comentarioEscaped = BDConexionSistema::getInstancia()->real_escape_string($comentario);
    $rolEscaped = BDConexionSistema::getInstancia()->real_escape_string($rol);
    $idLegacyVal = $programaPDF->getProgramaLegacyId();
    
    // 2. Procesar acción sobre el estado
    $reentregaRealizada = false;
    
    if ($accionEstado == 'aprobar') {
        // Insertar comentario en historial (el método aprobar() no lo hace)
        $sqlDevolucion = "INSERT INTO programa_devoluciones (id_programa, id_programa_pdf, id_usuario, rol_revisor, fecha, comentario, leido, resuelto) 
                          VALUES (" . ($idLegacyVal ? $idLegacyVal : "NULL") . ", {$idProgramaPDF}, {$idUsuario}, '{$rolEscaped}', NOW(), '{$comentarioEscaped}', 0, 0)";
        BDConexionSistema::getInstancia()->query($sqlDevolucion);
        
        $programaPDF->aprobar($rol);
        if ($rol == 'Secretario de Escuela' || $rol == 'Director de Escuela') {
            $sqlUp = "UPDATE programa_pdf_detalle SET aprobado_escuela = 1 WHERE id = {$idProgramaPDF}";
            BDConexionSistema::getInstancia()->query($sqlUp);
            if ($idLegacyVal) {
                $sqlUpLegacy = "UPDATE programa SET aprobadoEscuela = 1, comentarioEscuela = '{$comentarioEscaped}' WHERE id = {$idLegacyVal}";
                BDConexionSistema::getInstancia()->query($sqlUpLegacy);
            }
        } elseif ($rol == 'Vinculación Académica' || $rol == 'Administrador') {
            $sqlUp = "UPDATE programa_pdf_detalle SET aprobado_va = 1 WHERE id = {$idProgramaPDF}";
            BDConexionSistema::getInstancia()->query($sqlUp);
            if ($idLegacyVal) {
                $sqlUpLegacy = "UPDATE programa SET aprobadoVa = 1, comentarioVa = '{$comentarioEscaped}' WHERE id = {$idLegacyVal}";
                BDConexionSistema::getInstancia()->query($sqlUpLegacy);
            }
        }
    } elseif ($accionEstado == 'desaprobar') {
        // El método desaprobar() ya inserta en programa_devoluciones internamente,
        // por eso NO se hace un INSERT manual aquí para evitar duplicados.
        $programaPDF->desaprobar($rol, $comentario);
        $habilitarReentrega = 1; // Obligatorio al desaprobar
    } else {
        // Solo registrar comentario (observacion): insertar en historial y habilitar recarga automáticamente
        $sqlDevolucion = "INSERT INTO programa_devoluciones (id_programa, id_programa_pdf, id_usuario, rol_revisor, fecha, comentario, leido, resuelto) 
                          VALUES (" . ($idLegacyVal ? $idLegacyVal : "NULL") . ", {$idProgramaPDF}, {$idUsuario}, '{$rolEscaped}', NOW(), '{$comentarioEscaped}', 0, 0)";
        BDConexionSistema::getInstancia()->query($sqlDevolucion);
        
        if ($rol == 'Secretario de Escuela' || $rol == 'Director de Escuela') {
            if ($idLegacyVal) {
                $sqlUp = "UPDATE programa SET comentarioEscuela = '{$comentarioEscaped}' WHERE id = {$idLegacyVal}";
                BDConexionSistema::getInstancia()->query($sqlUp);
            }
        } elseif ($rol == 'Vinculación Académica' || $rol == 'Administrador') {
            if ($idLegacyVal) {
                $sqlUp = "UPDATE programa SET comentarioVa = '{$comentarioEscaped}' WHERE id = {$idLegacyVal}";
                BDConexionSistema::getInstancia()->query($sqlUp);
            }
        }
        $habilitarReentrega = 1; // Habilitado automáticamente al enviar observaciones al docente
    }
    
    // 3. Procesar reentrega si corresponde
    if ($habilitarReentrega == 1) {
        $programaPDF->resetearParaReentrega();
        $reentregaRealizada = true;
    }
    
    // 4. Enviar notificación por correo electrónico
    if (file_exists($mailLib)) {
        include_once $mailLib;
        if (class_exists('notificacionCircuitoTraza')) {
            $idAsignatura = $programaPDF->getIdAsignatura();
            $anio = $programaPDF->getAnio();
            $profesor = new Profesor($asignatura->getIdProfesor());
            $emailDocente = $profesor->getEmail();
            
            notificacionCircuitoTraza::notificarComentarioDocente($idAsignatura, $anio, $emailDocente, $rol, $accionEstado, $comentario, $reentregaRealizada);
        }
    }
    
    $_SESSION['mensajeRevisarPrograma'] = '<div class="alert alert-success alert-dismissible fade show text-center" role="alert">
        La revisión de '.$datosAsig.' fue guardada con éxito y se notificó al docente responsable.
        <button type="button" class="close" data-dismiss="alert" aria-label="Close">
            <span aria-hidden="true">&times;</span>
        </button>
        </div>';
        
    header("location: ../vista/inicio.php");
    exit;
}

if (isset($_POST["aprobarPrograma"])) {
    // Para VA en el segundo paso (firma final), o cualquier otra aprobación directa
    // aprobado_va_firma se pondrá en 1 si ya fue aprobado por Depto
    $esFirmaFinal = ($rol == 'Vinculación Académica' || $rol == 'Administrador') && ($programaPDF->getAprobadoDepto() == 1);
    
    if ($programaPDF->aprobar($rol)) {
        $puedeComentarRol = in_array($rol, ['Director de Escuela', 'Secretario de Escuela', 'Vinculación Académica', 'Administrador'], true);
        $comentarioAprobacion = $puedeComentarRol ? trim($_POST["comentarioAprobacion"] ?? '') : '';
        if ($comentarioAprobacion !== '') {
            $db = BDConexionSistema::getInstancia();
            $idUsuario = intval($Usuario->id ?? 0);
            $idLegacyVal = $programaPDF->getProgramaLegacyId();
            $comentarioEscaped = $db->real_escape_string($comentarioAprobacion);
            $rolEscaped = $db->real_escape_string($rol);

            $sqlDevolucion = "INSERT INTO programa_devoluciones (id_programa, id_programa_pdf, id_usuario, rol_revisor, fecha, comentario, leido, resuelto) 
                              VALUES (" . ($idLegacyVal ? intval($idLegacyVal) : "NULL") . ", {$idProgramaPDF}, {$idUsuario}, '{$rolEscaped}', NOW(), '{$comentarioEscaped}', 0, 0)";
            $db->query($sqlDevolucion);

            if ($idLegacyVal) {
                $idLegInt = intval($idLegacyVal);
                if ($rol === 'Secretario de Escuela' || $rol === 'Director de Escuela') {
                    $db->query("UPDATE programa SET comentarioEscuela = '{$comentarioEscaped}' WHERE id = {$idLegInt}");
                } elseif ($rol === 'Director de Departamento') {
                    $db->query("UPDATE programa SET comentarioDepto = '{$comentarioEscaped}' WHERE id = {$idLegInt}");
                } else {
                    $db->query("UPDATE programa SET comentarioVa = '{$comentarioEscaped}' WHERE id = {$idLegInt}");
                }
            }

            if (file_exists($mailLib)) {
                include_once $mailLib;
                require_once '../modeloSistema/Profesor.Class.php';
                if (class_exists('notificacionCircuitoTraza')) {
                    $idAsignatura = $programaPDF->getIdAsignatura();
                    $anio = $programaPDF->getAnio();
                    $profesor = new Profesor($asignatura->getIdProfesor());
                    $emailDocente = $profesor->getEmail();
                    notificacionCircuitoTraza::notificarComentarioDocente($idAsignatura, $anio, $emailDocente, $rol, 'aprobar', $comentarioAprobacion, false);
                }
            }
        }

        if ($esFirmaFinal && file_exists($mailLib)) {
            include_once $mailLib;
        }
        $mailEdDistTxt = (defined('MAIL_EDUCACION_DISTANCIA') && MAIL_EDUCACION_DISTANCIA !== '') ? e(MAIL_EDUCACION_DISTANCIA) : 'rfarias@unpa.edu.ar';
        $mailBiblioTxt = (defined('MAIL_BIBLIOTECA') && MAIL_BIBLIOTECA !== '') ? e(MAIL_BIBLIOTECA) : 'biblioteca@uarg.unpa.edu.ar';
        $_SESSION['mensajeRevisarPrograma'] = '<div class="alert alert-success alert-dismissible fade show text-center" role="alert">
            El programa de '.$datosAsig.' <b>fue Aprobado</b>' . ($esFirmaFinal ? ' y enviado por correo al docente responsable, Secretaría Académica / Vinculación Académica, Educación a Distancia UARG / Rectorado (<code>' . $mailEdDistTxt . '</code>) y Biblioteca (<code>' . $mailBiblioTxt . '</code>)' : '') . '.
            <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                <span aria-hidden="true">&times;</span>
            </button>
            </div>';
            
        // Si fue la firma final, se notifica la aprobación final al Profesor
        if ($esFirmaFinal) {
            if (file_exists($mailLib)) {
                include_once $mailLib;
                if (class_exists('notificacionCircuitoTraza')) {
                    $idAsignatura = $programaPDF->getIdAsignatura();
                    $anio = $programaPDF->getAnio();
                    $profesor = new Profesor($asignatura->getIdProfesor());
                    $emailDocente = $profesor->getEmail();
                    notificacionCircuitoTraza::notificarAprobacionFinal($idAsignatura, $anio, $emailDocente, $idProgramaPDF);
                }
            }
        }
    } else {
        $_SESSION['mensajeRevisarPrograma'] = '<div class="alert alert-danger alert-dismissible fade show text-center" role="alert">
            Ocurrio un error al intentar aprobar el programa de '.$datosAsig.'.
            <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                <span aria-hidden="true">&times;</span>
            </button>
            </div>';
    }
} elseif (isset($_POST["desaprobarPrograma"])) {
    $comentario = $_POST["comentario"];
    
    if ($programaPDF->desaprobar($rol, $comentario)) {
        $_SESSION['mensajeRevisarPrograma'] = '<div class="alert alert-success alert-dismissible fade show text-center" role="alert">
            El programa de '.$datosAsig.' <b>fue Desaprobado (Devuelto)</b>.
            <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                <span aria-hidden="true">&times;</span>
            </button>
            </div>';
            
        // Notificaciones según quién desaprobó
        if (file_exists($mailLib)) {
            include_once $mailLib;
            if (class_exists('notificacionCircuitoTraza')) {
                $idAsignatura = $programaPDF->getIdAsignatura();
                $anio = $programaPDF->getAnio();
                if ($rol == 'Director de Departamento') {
                    notificacionCircuitoTraza::notificarDesaprobacionDepto($idAsignatura, $anio, $comentario);
                } else {
                    // Escuela, VA 1° paso o Admin desaprueban
                    $profesor = new Profesor($asignatura->getIdProfesor());
                    $emailDocente = $profesor->getEmail();
                    notificacionCircuitoTraza::notificarDesaprobacion($idAsignatura, $anio, $emailDocente, $comentario);
                }
            }
        }
    } else {
        $_SESSION['mensajeRevisarPrograma'] = '<div class="alert alert-danger alert-dismissible fade show text-center" role="alert">
            Ocurrio un error al intentar desaprobar el programa de '.$datosAsig.'.
            <button type="button" class="close" data-dismiss="alert" aria-label="Close">
              <span aria-hidden="true">&times;</span>
            </button>
          </div>';
    }
}

header("location: ../vista/inicio.php");
?>
