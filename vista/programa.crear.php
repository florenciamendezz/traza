<?php
include_once '../lib/ControlAcceso.Class.php';
ControlAcceso::verificaLogin();
include_once '../lib/PlazoHelper.Class.php';
include_once '../modeloSistema/Asignatura.Class.php';
include_once '../modeloSistema/ProgramaPDFDetalle.Class.php';

$idAsignatura = preg_replace('/[^a-zA-Z0-9]/', '', (string) ($_GET["id"] ?? ''));
$Asignatura = new Asignatura($idAsignatura);
$Carreras = $Asignatura->getCarreras();
$nombreCarrera = "";
if ($Carreras) {
    foreach ($Carreras as $Carrera) {
        $nombreCarrera .= $Carrera->getId() . " - " . $Carrera->getNombre() . "<br>";
    }
}

$anioActual = intval(date('Y'));
$programaExistente = ProgramaPDFDetalle::obtenerPorAsignaturaYAnio($idAsignatura, $anioActual);
$evalPlazo = PlazoHelper::evaluarPlazoAsignatura($idAsignatura, $programaExistente, $Asignatura->getCuatrimestre());
$enRevisionActiva = ($programaExistente && $programaExistente->getEnRevision() == 1);
$puedeSubir = $evalPlazo['permitido'] && !$enRevisionActiva;
?>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
        <meta charset="UTF-8">
        <link rel="stylesheet" href="../lib/open-iconic-master/font/css/open-iconic-bootstrap.css" />
        <script src="../lib/JQuery/jquery-3.3.1.js"></script>
        <script src="../lib/bootstrap-4.1.1-dist/js/bootstrap.bundle.js"></script>
        <link rel="stylesheet" href="../lib/bootstrap-4.1.1-dist/css/bootstrap.css" />
        <script src="../lib/bootbox/bootbox.js"></script>
        <script src="../lib/bootbox/bootbox.locales.js"></script>
        <link rel="stylesheet" href="../lib/css/premium.css?v=20261202" />
        <title><?php echo Constantes::NOMBRE_SISTEMA; ?> - Cargar Programa PDF</title>
    </head>
    <body>
        <?php include_once '../gui/navbar.php'; ?>

        <div class="container my-4">
            <div class="card card-premium">
                <div class="card-header card-header-premium">
                    <h3 class="mb-0">Cargar Programa de <?= htmlspecialchars((string) $Asignatura->getNombre(), ENT_QUOTES, 'UTF-8'); ?> (PDF)</h3>
                </div>
                <div class="card-body">
                    <div class="alert <?= $evalPlazo['permitido'] ? 'alert-info' : 'alert-danger'; ?> d-flex flex-wrap justify-content-between align-items-center" role="alert">
                        <div>
                            <strong>Régimen:</strong> <?= htmlspecialchars($evalPlazo['etiqueta_cuatrimestre'], ENT_QUOTES, 'UTF-8'); ?>
                            &nbsp;|&nbsp;
                            <strong>Plazo de presentación:</strong> <?= htmlspecialchars($evalPlazo['rango_largo'], ENT_QUOTES, 'UTF-8'); ?>
                        </div>
                        <span class="badge <?= htmlspecialchars($evalPlazo['badge_class'], ENT_QUOTES, 'UTF-8'); ?> px-2 py-1 mt-1 mt-md-0">
                            <?= htmlspecialchars($evalPlazo['estado_badge'], ENT_QUOTES, 'UTF-8'); ?>
                        </span>
                    </div>

                    <?php if ($enRevisionActiva): ?>
                        <div class="alert alert-warning" role="alert">
                            <strong>Programa en curso:</strong> Ya existe un programa en revisión activa para el año <?= $anioActual; ?>. No podés subir un nuevo archivo hasta que sea aprobado o devuelto con observaciones.
                        </div>
                        <a href="asignaturasDeProfesor.php" class="btn btn-secondary">Volver a Mis Asignaturas</a>
                    <?php elseif (!$evalPlazo['permitido']): ?>
                        <div class="alert alert-danger" role="alert">
                            <strong>Carga no habilitada:</strong> <?= htmlspecialchars($evalPlazo['motivo'], ENT_QUOTES, 'UTF-8'); ?>
                        </div>
                        <a href="asignaturasDeProfesor.php" class="btn btn-secondary">Volver a Mis Asignaturas</a>
                    <?php else: ?>
                        <?php if ($evalPlazo['es_correccion'] && !$evalPlazo['en_plazo']): ?>
                            <div class="alert alert-warning" role="alert">
                                <?= htmlspecialchars($evalPlazo['motivo'], ENT_QUOTES, 'UTF-8'); ?>
                            </div>
                        <?php elseif ($evalPlazo['excepcion_va'] && !$evalPlazo['en_plazo']): ?>
                            <div class="alert alert-primary" role="alert">
                                <?= htmlspecialchars($evalPlazo['motivo'], ENT_QUOTES, 'UTF-8'); ?>
                            </div>
                        <?php endif; ?>

                        <form action="../controlSistema/programa.crear.procesar.pdf.php" method="post" enctype="multipart/form-data" id="form">
                            <?= ControlAcceso::campoCsrf(); ?>
                            <input type="hidden" name="idAsignatura" value="<?= htmlspecialchars((string) $Asignatura->getId(), ENT_QUOTES, 'UTF-8'); ?>">
                            
                            <div class="form-group">
                                <label for="anio">Año del Programa</label>
                                <input type="text" class="form-control" id="anio" name="anio" value="<?= $anioActual; ?>" readonly>
                            </div>

                            <div class="form-group">
                                <label for="archivoPDF">Archivo PDF</label>
                                <input type="file" class="form-control-file" id="archivoPDF" name="archivoPDF" accept=".pdf" required>
                            </div>

                            <button type="submit" class="btn btn-primary">Subir Programa</button>
                            <a href="asignaturasDeProfesor.php" class="btn btn-secondary">Cancelar</a>
                        </form>
                    <?php endif; ?>
                </div>
            </div>
        </div>
        <?php include_once '../gui/footer.php'; ?>
    </body>
    <?php if ($puedeSubir): ?>
    <script>
        $("#form").submit(function(e){
            e.preventDefault();
            var anio = $('#anio').val();

            var carrera = <?= json_encode($nombreCarrera); ?>;
            var asignatura = <?= json_encode($Asignatura->getId() . ' - ' . $Asignatura->getNombre()); ?>;
            var fileInput = $('#archivoPDF').prop('files');
            if (!fileInput || fileInput.length === 0) {
                return;
            }
            var nombreArchivo = fileInput[0].name;

            bootbox.confirm({
                title: "¿Está seguro de subir el siguiente programa?",
                message: "Datos del programa:<br><i>Año: </i><b>"+anio+"</b><br><i>Carrera: </i><b>"+carrera+"</b><i>Asignatura: </i><b>"+asignatura+"</b><br><i>Archivo: </i><b>"+nombreArchivo+"</b>",
                buttons: {
                    confirm: {
                        label: 'Confirmar',
                        className: 'btn-success'
                    },
                    cancel: {
                        label: 'Cancelar',
                        className: 'btn-danger'
                    }
                },
                callback: function (result) {
                    if (result) {
                        document.getElementById("form").submit();
                    }
                }
            });
        });
    </script>
    <?php endif; ?>
</html>
