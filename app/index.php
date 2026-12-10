<?php
include_once __DIR__ . '/../lib/ControlAcceso.Class.php'; 
?>

<html lang="es">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
        <meta name="description" content="">
        <meta name="author" content="">

        <script type="text/javascript" src="../lib/JQuery/jquery-3.3.1.js"></script>
        <script src="../lib/popper/popper.min.js"></script>
        <script type="text/javascript" src="../lib/bootstrap-4.1.1-dist/js/bootstrap.min.js"></script>
        <link rel="stylesheet" href="../lib/bootstrap-4.1.1-dist/css/bootstrap.css" />
        <link href="../lib/bootstrap-select/bootstrap-select.min.css" rel="stylesheet"/>
        <script src="../lib/bootstrap-select/bootstrap-select.min.js"></script>
        <link rel="stylesheet" href="../lib/open-iconic-master/font/css/open-iconic-bootstrap.css" />
        <link href="../lib/bootstrap-4.1.1-dist/css/uargflow_footer.css" type="text/css" rel="stylesheet" />
        <meta name="google-signin-client_id" content="<?php echo htmlspecialchars(ControlAcceso::obtenerGoogleClientId(), ENT_QUOTES, 'UTF-8'); ?>" />
        <script type="text/javascript" src="https://apis.google.com/js/platform.js" async defer></script>
        <script type="text/javascript" src="../lib/login.js?v=20261209"></script>
        <script type="text/javascript" src="../lib/quicksearch/jquery.quicksearch.js"></script>

        <title><?php echo Constantes::NOMBRE_SISTEMA; ?> - Bienvenida</title>
        <link rel="icon" type="image/svg+xml" href="../lib/img/traza-isotipo.svg" />
        
        <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="../lib/css/premium.css?v=20261202" />
        <style>
            .card-welcome {
                background: #ffffff;
                border: 1px solid #dcdcdc;
                border-radius: 10px;
                box-shadow: 0 6px 22px rgba(0, 0, 0, 0.09);
                font-family: 'Roboto', sans-serif;
                margin-top: 1.5rem;
                margin-bottom: 2rem;
            }
            .card-welcome-header {
                background: linear-gradient(135deg, #1d262d 0%, #263238 100%);
                color: #ffffff;
                border-bottom: 3px solid #9ab300;
                border-top-left-radius: 9px;
                border-top-right-radius: 9px;
                padding: 1.5rem 2rem;
            }
            .navbar-premium {
                background-color: #1d262d !important;
                font-family: 'Roboto', sans-serif;
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
                border-bottom: 4px solid #9ab300 !important;
                padding: 0.65rem 1.5rem;
            }
            .navbar-premium .container {
                background: transparent !important;
                border: none !important;
                box-shadow: none !important;
            }
            .navbar-premium .navbar-brand {
                font-weight: 700;
                font-size: 1.55rem;
                color: #ffffff !important;
                display: inline-flex;
                align-items: center;
                gap: 0.85rem;
                background: transparent !important;
                border: none !important;
                box-shadow: none !important;
            }
            .navbar-premium .brand-text-wrap {
                display: flex;
                flex-direction: column;
                line-height: 1.12;
            }
            .navbar-premium .brand-sub {
                font-size: 0.98rem;
                font-weight: 500;
                color: #cbd5e1;
                letter-spacing: 0.05em;
            }
            .aviso-correo-institucional {
                background-color: #eef6fb;
                border: 1px solid #cce3f2;
                border-left: 4px solid #0088cc;
                border-radius: 6px;
                color: #1d262d;
                padding: 0.75rem 1rem;
                font-size: 0.96rem;
                display: flex;
                align-items: center;
                gap: 0.65rem;
            }
            .aviso-correo-institucional .oi {
                color: #0088cc;
                font-size: 1.15rem;
                flex-shrink: 0;
            }
            .seccion-consulta-publica {
                background-color: #f4f7f9;
                border: 1px solid #dfe6ec;
                border-left: 4px solid #9ab300;
                border-radius: 8px;
                padding: 1.5rem 1.75rem;
            }
            @media (max-width: 767.98px) {
                .navbar-premium {
                    padding: 0.45rem 0.9rem;
                }
                .navbar-premium .navbar-brand {
                    font-size: 1.3rem;
                    gap: 0.6rem;
                }
                .navbar-premium .navbar-brand img {
                    width: 42px;
                    height: 42px;
                }
                .navbar-premium .brand-sub {
                    font-size: 0.85rem;
                }
                .card-welcome-header {
                    padding: 1.15rem 1.15rem;
                }
                .card-welcome-header h3 {
                    font-size: 1.25rem;
                }
                .card-welcome > .card-body {
                    padding: 1.15rem !important;
                }
                .seccion-consulta-publica {
                    padding: 1rem 1rem;
                }
                .aviso-correo-institucional {
                    font-size: 0.88rem;
                    align-items: flex-start;
                }
                .footer-premium {
                    height: auto !important;
                    line-height: 1.35 !important;
                    padding: 0.6rem 0.85rem !important;
                    flex-wrap: wrap;
                    text-align: center;
                    font-size: 0.82rem;
                }
            }
            .seccion-consulta-publica .bootstrap-select > .dropdown-toggle {
                background-color: #ffffff !important;
            }
            .badge-seccion-publica {
                background-color: #e6f4fb;
                color: #006699;
                font-size: 0.74rem;
                font-weight: 600;
                padding: 0.25rem 0.6rem;
                border-radius: 999px;
                letter-spacing: 0.02em;
            }
            .badge-seccion-acceso {
                background-color: #edf1f5;
                color: #334155;
                font-size: 0.74rem;
                font-weight: 600;
                padding: 0.25rem 0.6rem;
                border-radius: 999px;
                letter-spacing: 0.02em;
            }
            .footer-premium {
                background: #1d262d !important;
                font-family: 'Roboto', sans-serif;
                border-top: 4px solid #9ab300 !important;
                box-shadow: 0 -4px 16px rgba(0, 0, 0, 0.15);
                color: #e2e8f0 !important;
                height: 58px;
                line-height: 54px;
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 0.5rem;
                font-size: 0.95rem;
                font-weight: 500;
            }
        </style>
    </head>
    <body>
        
        <nav class="navbar navbar-expand-lg navbar-dark navbar-premium">
            <div class="container align-items-center justify-content-between">
                <a class="navbar-brand" href="#">
                    <img src="../lib/img/traza-isotipo.svg" width="52" height="52" class="d-inline-block align-top" alt="TRAZA">
                    <span class="brand-text-wrap">
                        <span><?php echo Constantes::NOMBRE_SISTEMA; ?></span>
                        <span class="brand-sub">UNPA-UARG</span>
                    </span>
                </a>
            </div>
        </nav>
               
        <div class="container py-2">
            <div class="card card-welcome">
                <div class="card-welcome-header">
                    <h3 class="mb-0 font-weight-bold"><?php echo Constantes::NOMBRE_SISTEMA; ?> - Bienvenida</h3>
                </div>

                <div class="card-body p-4">
                    <?php
                            if (!empty($_SESSION['auth_error']) || (isset($_SESSION['usuario']) && $_SESSION['usuario'] == "")) {

                                echo '<p><div class="alert alert-danger alert-dismissible fade show text-center" role="alert">
                                        <span class="oi oi-warning"></span> Usuario No Autenticado.
                                        <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                                          <span aria-hidden="true">&times;</span>
                                        </button>
                                      </div></p>';
                                unset($_SESSION['auth_error']);
                                unset($_SESSION['usuario']);
                                session_destroy();
                            }
                    ?>
                    <p style="font-size: 1.02rem;">Estimado usuario: Bienvenido a <b>TRAZA</b>, el <b>Sistema de Trazabilidad de Programas Anal&iacute;ticos</b>,
                        una aplicaci&oacute;n desarrollada en la UARG - UNPA.</p>  
                    <hr>

                    <section class="seccion-consulta-publica mb-4">
                        <div class="d-flex flex-wrap align-items-center justify-content-between mb-1">
                            <h5 class="font-weight-bold text-dark mb-0">
                                <span class="oi oi-magnifying-glass mr-2" style="color: #9ab300;"></span>Visualizar Programa de Asignatura
                            </h5>
                            <span class="badge-seccion-publica">Consulta P&uacute;blica</span>
                        </div>
                        <p class="text-muted mb-3">Seleccione A&ntilde;o, Carrera y opcionalmente Plan de Estudio para consultar programas vigentes aprobados.</p>
                        <form action="visualizar.programa.listar.php" method="post">
                            <div class="form-group">
                                <label for="selectAnio" class="font-weight-bold">A&ntilde;o</label>
                                <select class="selectpicker show-tick form-control" data-live-search="true" data-width="100%" name="anio" id="selectAnio" title="Seleccione un a&ntilde;o" required="" data-size="7" data-container="body">
                                    <?php for ($i = date('Y'); $i >= 2011; $i--) { ?>
                                        <option value="<?= $i; ?>"><?= $i; ?></option>
                                    <?php } ?>
                                </select>
                            </div>
                            <div class="form-group">
                                <label for="selectCarrera" class="font-weight-bold">Carrera</label>
                                <select class="selectpicker show-tick form-control" data-live-search="true" data-width="100%" name="idCarrera" id="selectCarrera" title="Seleccione una carrera" required="" data-size="7" data-container="body">
                                </select>
                            </div>
                            <div class="form-group mb-2">
                                <label for="selectPlan" class="font-weight-bold">Plan de Estudio <span class="text-muted font-weight-normal">(opcional)</span></label>
                                <select class="selectpicker show-tick form-control" data-live-search="true" data-width="100%" name="idPlan" id="selectPlan" title="Todos los planes" data-size="7" data-container="body">
                                    <option value="todos">Todos los planes</option>
                                </select>
                            </div>
                            <div id="programasAsignaturas"></div>
                        </form>
                    </section>

                    <hr class="my-4">

                    <section class="mb-2 px-1">
                        <div class="d-flex flex-wrap align-items-center justify-content-between mb-2">
                            <h5 class="font-weight-bold text-dark mb-0">
                                <span class="oi oi-account-login mr-2" style="color: #0088cc;"></span>Ingreso al Sistema
                            </h5>
                            <span class="badge-seccion-acceso">Acceso Institucional</span>
                        </div>
                        <p class="text-dark mb-3">Si usted es un Profesor, Director de Escuela, empleado de Vinculaci&oacute;n Acad&eacute;mica o Director de Departamento y desea realizar operaciones en el Sistema, por favor presione el siguiente bot&oacute;n.</p>
                        <div class="aviso-correo-institucional mb-3" role="note">
                            <span class="oi oi-info"></span>
                            <span><strong>Importante:</strong> Para acceder al sistema es necesario disponer de un correo institucional <strong>@uarg.unpa.edu.ar</strong>.</span>
                        </div>
                        <div class="mt-2">
                            <div id="okgoogle" class="g-signin2" data-width="210" data-height="40" onclick="ClickLogin()" data-onsuccess="onSignIn" title="Acceder al <?= Constantes::NOMBRE_SISTEMA; ?>"></div>
                        </div>
                    </section>

                <!-- 
                ========================================================================
                [INICIO: ACCESO RÁPIDO PARA PRUEBAS Y DESARROLLO]
                NOTA: Esta sección de código solo se renderiza si el entorno es local/testing
                ========================================================================
                -->
                <?php if (ControlAcceso::esEntornoPruebas()): ?>
                <div class="row mt-3">
                    <div class="col-12">
                        <div class="card border-warning">
                            <div class="card-header bg-warning text-dark d-flex justify-content-between align-items-center" style="cursor: pointer;" data-toggle="collapse" data-target="#collapseLoginPruebas" aria-expanded="false" aria-controls="collapseLoginPruebas">
                                <h5 class="mb-0 font-weight-bold"><span class="oi oi-shield mr-2"></span> Acceso Rápido para Pruebas (Desarrollo)</h5>
                                <span class="badge badge-dark">Hacer clic para expandir / colapsar</span>
                            </div>
                            <div id="collapseLoginPruebas" class="collapse">
                                <div class="card-body">
                                    <p class="text-muted" style="font-size: 0.9rem;">
                                        <strong>[ENTORNO DE PRUEBAS]</strong> Utilice estos accesos rápidos para simular inicios de sesión sin necesidad del login de Google.
                                    </p>
                                    <form id="formLoginPruebas" method="POST" action="index.php">
                                        <input type="hidden" name="email" id="emailPrueba">
                                        <input type="hidden" name="nombre" id="nombrePrueba">
                                    </form>
                                    <script>
                                        function iniciarSesionPrueba(email, nombre) {
                                            document.getElementById('emailPrueba').value = email;
                                            document.getElementById('nombrePrueba').value = nombre;
                                            document.getElementById('formLoginPruebas').submit();
                                        }
                                    </script>
                                    <div class="list-group">
                                        <button class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" onclick="iniciarSesionPrueba('accesoriosperlados@gmail.com', 'Profesor Sandra Casas')">
                                             <span><strong>Profesor (Sistemas — CNE):</strong> Sandra Casas</span>
                                            <span class="badge badge-success px-2 py-1">accesoriosperlados@gmail.com</span>
                                        </button>
                                        <button class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" onclick="iniciarSesionPrueba('esstefaniamendez+profesor@gmail.com', 'Profesor Albert Sofia')">
                                            <span><strong>Profesor (Sistemas — CNE):</strong> Albert Sofia</span>
                                            <span class="badge badge-success px-2 py-1">esstefaniamendez+profesor@gmail.com</span>
                                        </button>
                                        <button class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" onclick="iniciarSesionPrueba('esstefaniamendez+vcorbacho@gmail.com', 'Verónica Bibiana Corbacho')">
                                            <span><strong>Profesor (Institucional — CS):</strong> Verónica Corbacho</span>
                                            <span class="badge badge-success px-2 py-1">esstefaniamendez+vcorbacho@gmail.com</span>
                                        </button>
                                        <button class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" onclick="iniciarSesionPrueba('luzgarai40@gmail.com', 'Director de Escuela')">
                                            <span><strong>Director de Escuela (Sistemas)</strong></span>
                                            <span class="badge badge-info px-2 py-1">luzgarai40@gmail.com</span>
                                        </button>
                                        <button class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" onclick="iniciarSesionPrueba('esstefaniamendez+hsoto@gmail.com', 'Héctor Soto Pérez')">
                                            <span><strong>Director de Escuela (Sistemas) + Profesor (Doble Rol):</strong> Héctor Soto</span>
                                            <span class="badge badge-info px-2 py-1">esstefaniamendez+hsoto@gmail.com</span>
                                        </button>
                                        <button class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" onclick="iniciarSesionPrueba('estiloperladoaccesorios@gmail.com', 'Director Depto Cs Naturales y Exactas')">
                                            <span><strong>Director Depto. Ciencias Naturales y Exactas</strong></span>
                                            <span class="badge badge-warning px-2 py-1">estiloperladoaccesorios@gmail.com</span>
                                        </button>
                                        <button class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" onclick="iniciarSesionPrueba('garaiestefi@gmail.com', 'Director Depto Cs Sociales')">
                                            <span><strong>Director Depto. Ciencias Sociales</strong></span>
                                            <span class="badge badge-warning px-2 py-1">garaiestefi@gmail.com</span>
                                        </button>
                                        <button class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" onclick="iniciarSesionPrueba('esstefaniamendez@gmail.com', 'Vinculación Académica')">
                                            <span><strong>Vinculación Académica</strong></span>
                                            <span class="badge badge-primary px-2 py-1">esstefaniamendez@gmail.com</span>
                                        </button>
                                        <button class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" onclick="iniciarSesionPrueba('luzmariagaraigarai@gmail.com', 'Administrador')">
                                            <span><strong>Administrador</strong></span>
                                            <span class="badge badge-danger px-2 py-1">luzmariagaraigarai@gmail.com</span>
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <?php endif; ?>
                <!-- 
                ========================================================================
                [FIN: ACCESO RÁPIDO PARA PRUEBAS Y DESARROLLO]
                ========================================================================
                -->

            </div>
        </div>
    </div>
        
        <footer class="footer footer-premium">
            <img src="../lib/img/traza-isotipo.svg" width="26" height="26" alt="TRAZA">
            <span><?php echo Constantes::NOMBRE_SISTEMA; ?>&copy; Servicio de Inform&aacute;tica y Telecomunicaciones (SIT) - UNPA UARG</span>
        </footer>
        
        <script type="text/javascript">$('.selectpicker').selectpicker({
            noneResultsText: 'No se encontraron resultados',
            container: 'body'
        });
        </script>
                
        <script>
            $(document).ready(function(){
                $(document).on('show.bs.modal', '.modal', function () {
                    $(this).appendTo('body');
                });

                function cargarProgramasPublicos() {
                    var anio = $('#selectAnio').val();
                    var idCarrera = $('#selectCarrera').val();
                    var idPlan = $('#selectPlan').val() || 'todos';

                    if (!idCarrera || idCarrera === '' || !anio || anio === '') {
                        $("#programasAsignaturas").html('');
                        return;
                    }

                    $.ajax({
                      type: 'POST',
                      url: '../lib/consultaAjax/visualizarPrograma/tablaProgramasAsignaturas.php',
                      data: {
                          'anio': anio,
                          'idCarrera': idCarrera,
                          'idPlan': idPlan
                      }
                    })
                    .done(function(programas){
                      $("#programasAsignaturas").html(programas);
                    })
                    .fail(function(){
                      alert('Hubo un error al cargar los programas de asignaturas.')
                    });
                }

                $('#selectAnio').change(function () {
                    var anio = $('#selectAnio').val();
                    $("#programasAsignaturas").html('');
                    $('#selectPlan').html('<option value="todos">Todos los planes</option>').selectpicker('refresh');
                    if (!anio) {
                        $('#selectCarrera').html('').selectpicker('refresh');
                        return;
                    }
                    $.ajax({
                      type: 'POST',
                      url: '../lib/consultaAjax/visualizar.programa.cargar.carreras.php',
                      data: {'anio': anio}
                    })
                    .done(function(carreras){
                      $('#selectCarrera').html(carreras).selectpicker('refresh');
                    })
                    .fail(function(){
                      alert('Hubo un error al cargar las carreras')
                    });
                });
                  
                $('#selectCarrera').change(function () {
                    var idCarrera = $('#selectCarrera').val();
                    $('#selectPlan').html('<option value="todos">Todos los planes</option>').val('todos').selectpicker('refresh');
                    if (!idCarrera || idCarrera === '') {
                        $("#programasAsignaturas").html('');
                        return;
                    }

                    $.ajax({
                      type: 'POST',
                      url: '../lib/consultaAjax/visualizarPrograma/cargarPlanesPublico.php',
                      data: {'idCarrera': idCarrera}
                    })
                    .done(function(planes){
                      $('#selectPlan').html(planes).val('todos').selectpicker('refresh');
                    });

                    cargarProgramasPublicos();
                });

                $('#selectPlan').change(function () {
                    cargarProgramasPublicos();
                });
            });
        </script>
    </body>
</html>
