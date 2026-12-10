<?php
include_once '../lib/ControlAcceso.Class.php';
ControlAcceso::verificaLogin();
include_once '../lib/PlazoHelper.Class.php';

// Validar que el usuario sea Admin o Vinculación Académica
$UsuarioSes = $_SESSION['usuario'] ?? null;
$perfil = ($UsuarioSes && isset($UsuarioSes->roles[0])) ? $UsuarioSes->roles[0]->nombre : '';
if ($perfil !== PermisosSistema::ROL_ADMIN && $perfil !== PermisosSistema::ROL_VINCULACION_ACADEMICA) {
    header("Location: ../vista/inicio.php");
    exit();
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    ControlAcceso::requiereCsrf();

    $idAsignatura = preg_replace('/[^a-zA-Z0-9]/', '', (string) ($_POST['idAsignatura'] ?? ''));
    $habilitar = (isset($_POST['habilitar']) && $_POST['habilitar'] == '1');
    $anioRedirect = isset($_POST['anio']) && is_numeric($_POST['anio']) ? intval($_POST['anio']) : intval(date('Y'));

    if ($idAsignatura === '') {
        header("Location: ../vista/monitoreo.circuito.php?anio={$anioRedirect}&error=" . urlencode('Código de asignatura inválido.'));
        exit();
    }

    $idUsuario = isset($UsuarioSes->id) ? intval($UsuarioSes->id) : null;
    if (PlazoHelper::setExcepcionPlazoAsignatura($idAsignatura, $habilitar, $idUsuario)) {
        header("Location: ../vista/monitoreo.circuito.php?anio={$anioRedirect}&mensaje=excepcion_plazo_actualizada");
        exit();
    } else {
        header("Location: ../vista/monitoreo.circuito.php?anio={$anioRedirect}&error=" . urlencode('No se pudo actualizar la habilitación excepcional de plazo.'));
        exit();
    }
}

header("Location: ../vista/monitoreo.circuito.php");
exit();
