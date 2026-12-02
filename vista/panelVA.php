<?php
// Vista legacy de Vigencias (VASPA) reemplazada por Monitoreo del Circuito e Informe Gerencial en TRAZA.
include_once '../lib/ControlAcceso.Class.php';
ControlAcceso::verificaLogin();
header('Location: monitoreo.circuito.php');
exit();
