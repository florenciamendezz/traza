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

    $anioRedirect = isset($_POST['anio']) && is_numeric($_POST['anio']) ? intval($_POST['anio']) : intval(date('Y'));

    $armarMD = function ($prefijo) {
        if (!empty($_POST[$prefijo])) {
            return trim((string) $_POST[$prefijo]);
        }
        $mes = str_pad((string) intval($_POST[$prefijo . '_mes'] ?? 0), 2, '0', STR_PAD_LEFT);
        $dia = str_pad((string) intval($_POST[$prefijo . '_dia'] ?? 0), 2, '0', STR_PAD_LEFT);
        return "{$mes}-{$dia}";
    };

    $inicio1c = $armarMD('plazo_1c_inicio');
    $fin1c    = $armarMD('plazo_1c_fin');
    $inicio2c = $armarMD('plazo_2c_inicio');
    $fin2c    = $armarMD('plazo_2c_fin');

    if (
        !PlazoHelper::esFormatoMDValido($inicio1c) ||
        !PlazoHelper::esFormatoMDValido($fin1c) ||
        !PlazoHelper::esFormatoMDValido($inicio2c) ||
        !PlazoHelper::esFormatoMDValido($fin2c)
    ) {
        header("Location: ../vista/monitoreo.circuito.php?anio={$anioRedirect}&error=" . urlencode('Alguna de las fechas de plazo ingresadas no es válida (verifique día y mes).'));
        exit();
    }

    $idUsuario = isset($UsuarioSes->id) ? intval($UsuarioSes->id) : null;
    if (PlazoHelper::guardarConfiguracionPlazos($inicio1c, $fin1c, $inicio2c, $fin2c, $idUsuario)) {
        header("Location: ../vista/monitoreo.circuito.php?anio={$anioRedirect}&mensaje=plazos_actualizados");
        exit();
    } else {
        header("Location: ../vista/monitoreo.circuito.php?anio={$anioRedirect}&error=" . urlencode('No se pudo guardar la configuración de plazos en la base de datos.'));
        exit();
    }
}

header("Location: ../vista/monitoreo.circuito.php");
exit();
