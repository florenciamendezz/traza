<?php
include_once '../lib/ControlAcceso.Class.php';
ControlAcceso::requierePermiso(PermisosSistema::PERMISO_GENERAR_INFORME_GERENCIAL);
require_once '../modeloSistema/BDConexionSistema.Class.php';
include_once '../controlSistema/ManejadorAsignatura.php';
include_once '../controlSistema/ManejadorProfesor.php';
include_once '../controlSistema/ManejadorCarrera.php';

$manejadorCarrera = new ManejadorCarrera();
$carreras = $manejadorCarrera->getColeccion();

$manejadorProfesor = new ManejadorProfesor();
$profesores = $manejadorProfesor->getProfesoresResponsables();

$escuelas = [];
$resEscuelas = BDConexionSistema::getInstancia()->query("SELECT id, nombre FROM escuela ORDER BY nombre ASC");
if ($resEscuelas && $resEscuelas->num_rows > 0) {
    while ($filaEsc = $resEscuelas->fetch_assoc()) {
        $escuelas[] = $filaEsc;
    }
}

// Obtenemos el nombre del usuario de la sesion
$Usuario = $_SESSION['usuario'];
$nombreUsuario = $Usuario->nombre;

?>

<html>
    <head>
        <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">        
        <meta charset="UTF-8">       
        <script type="text/javascript" src="../lib/JQuery/jquery-3.3.1.js"></script>
        <script src="../lib/popper/popper.min.js"></script>
        <script type="text/javascript" src="../lib/bootstrap-4.1.1-dist/js/bootstrap.min.js"></script>
        <link rel="stylesheet" href="../lib/bootstrap-4.1.1-dist/css/bootstrap.css" />
        <link href="../lib/bootstrap-select/bootstrap-select.min.css" rel="stylesheet"/>
        <script src="../lib/bootstrap-select/bootstrap-select.min.js"></script>
        <link rel="stylesheet" href="../lib/datatable/dataTables.bootstrap4.min.css" />
        <script type="text/javascript" src="../lib/datatable/jquery.dataTables.min.js"></script>
        <script type="text/javascript" src="../lib/datatable/dataTables.bootstrap4.min.js"></script>
        <link rel="stylesheet" href="../lib/open-iconic-master/font/css/open-iconic-bootstrap.css" />
        <script type="text/javascript" src="../lib/datatable/extensiones/dataTables.buttons.min.js"></script>
        <script type="text/javascript" src="../lib/datatable/extensiones/buttons.flash.min.js"></script>
        <script type="text/javascript" src="../lib/datatable/extensiones/jszip.min.js"></script>
        <script type="text/javascript" src="../lib/datatable/extensiones/pdfmake.min.js"></script>
        <script type="text/javascript" src="../lib/datatable/extensiones/vfs_fonts.js"></script>
        <script type="text/javascript" src="../lib/datatable/extensiones/buttons.html5.min.js"></script>
        <script type="text/javascript" src="../lib/datatable/extensiones/buttons.print.min.js"></script>
        <link rel="stylesheet" href="../lib/datatable/extensiones/buttons.dataTables.min.css" />
        <script type="text/javascript" src="https://www.gstatic.com/charts/loader.js"></script>

        <title><?php echo Constantes::NOMBRE_SISTEMA; ?> - Informe Gerencial de Programas</title>
        
        <!-- Google Fonts Outfit y Estilos Premium -->
        <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="../lib/css/premium.css?v=20261202" />
        
        <style>
            /* Contenedor del Dashboard */
            .dashboard-container {
                margin-top: 1.5rem;
                background: #f8fafc;
                border-radius: 14px;
                padding: 1.5rem;
                border: 1px solid #e2e8f0;
            }
            /* Grid de KPIs Ejecutivos (4 columnas amplias por fila en escritorio, sin truncar textos) */
            .kpi-grid {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(235px, 1fr));
                gap: 1rem;
                margin-bottom: 1.75rem;
            }
            /* Tarjeta KPI con diseño amplio, título completo visible y alto contraste */
            .kpi-card {
                border-radius: 10px;
                padding: 1rem 1.15rem;
                display: flex;
                flex-direction: column;
                align-items: stretch;
                justify-content: space-between;
                gap: 0.55rem;
                text-align: left;
                box-shadow: 0 3px 10px rgba(15, 23, 42, 0.06);
                border: 1px solid rgba(0, 0, 0, 0.07);
                transition: transform 0.2s ease, box-shadow 0.2s ease;
                position: relative;
                min-height: 112px;
            }
            .kpi-card:hover {
                transform: translateY(-2px);
                box-shadow: 0 8px 18px rgba(15, 23, 42, 0.11);
            }
            .kpi-top {
                display: flex;
                align-items: flex-start;
                justify-content: space-between;
                gap: 0.65rem;
                width: 100%;
            }
            .kpi-icon-wrapper {
                width: 34px;
                height: 34px;
                border-radius: 8px;
                display: flex;
                align-items: center;
                justify-content: center;
                flex-shrink: 0;
                box-shadow: 0 2px 5px rgba(0, 0, 0, 0.08);
            }
            .kpi-icon-wrapper svg {
                width: 17px;
                height: 17px;
            }
            .kpi-details {
                display: flex;
                flex-direction: column;
                align-items: flex-start;
                justify-content: space-between;
                width: 100%;
                gap: 0.35rem;
            }
            .kpi-title {
                font-size: 0.82rem;
                font-weight: 800;
                text-transform: uppercase;
                letter-spacing: 0.02em;
                line-height: 1.3;
                white-space: normal;
                overflow: visible;
                word-break: break-word;
            }
            .kpi-bottom {
                display: flex;
                align-items: baseline;
                justify-content: space-between;
                flex-wrap: wrap;
                gap: 0.5rem;
                width: 100%;
                margin-top: 0.15rem;
            }
            .kpi-value {
                font-size: 1.95rem;
                font-weight: 800;
                line-height: 1;
            }
            .kpi-sub {
                font-size: 0.76rem;
                font-weight: 700;
                padding: 0.2rem 0.55rem;
                border-radius: 6px;
                background: rgba(255, 255, 255, 0.72);
                white-space: normal;
                line-height: 1.25;
            }
            /* Paleta de Tarjetas KPI inspirada en Dashboard Ejecutivo */
            .kpi-total {
                background: linear-gradient(135deg, #e2e8f0 0%, #f1f5f9 100%);
                border-left: 5px solid #1e293b;
            }
            .kpi-total .kpi-icon-wrapper { background: #1e293b; color: #ffffff; }
            .kpi-total .kpi-title { color: #1e293b; }
            .kpi-total .kpi-value { color: #0f172a; }
            .kpi-total .kpi-sub { color: #334155; }

            .kpi-aprobados {
                background: linear-gradient(135deg, #d1fae5 0%, #ecfdf5 100%);
                border-left: 5px solid #059669;
            }
            .kpi-aprobados .kpi-icon-wrapper { background: #10b981; color: #ffffff; }
            .kpi-aprobados .kpi-title { color: #065f46; }
            .kpi-aprobados .kpi-value { color: #047857; }
            .kpi-aprobados .kpi-sub { color: #065f46; }

            .kpi-sin-pdf {
                background: linear-gradient(135deg, #ffe4e6 0%, #fff1f2 100%);
                border-left: 5px solid #e11d48;
            }
            .kpi-sin-pdf .kpi-icon-wrapper { background: #f43f5e; color: #ffffff; }
            .kpi-sin-pdf .kpi-title { color: #9f1239; }
            .kpi-sin-pdf .kpi-value { color: #be123c; }
            .kpi-sin-pdf .kpi-sub { color: #9f1239; }

            .kpi-cargados {
                background: linear-gradient(135deg, #cffafe 0%, #ecfeff 100%);
                border-left: 5px solid #0891b2;
            }
            .kpi-cargados .kpi-icon-wrapper { background: #06b6d4; color: #ffffff; }
            .kpi-cargados .kpi-title { color: #155e75; }
            .kpi-cargados .kpi-value { color: #0e7490; }
            .kpi-cargados .kpi-sub { color: #155e75; }

            .kpi-revision {
                background: linear-gradient(135deg, #dbeafe 0%, #eff6ff 100%);
                border-left: 5px solid #0284c7;
            }
            .kpi-revision .kpi-icon-wrapper { background: #0284c7; color: #ffffff; }
            .kpi-revision .kpi-title { color: #075985; }
            .kpi-revision .kpi-value { color: #0369a1; }
            .kpi-revision .kpi-sub { color: #075985; }

            .kpi-devueltos {
                background: linear-gradient(135deg, #fef3c7 0%, #fffbeb 100%);
                border-left: 5px solid #d97706;
            }
            .kpi-devueltos .kpi-icon-wrapper { background: #f59e0b; color: #ffffff; }
            .kpi-devueltos .kpi-title { color: #92400e; }
            .kpi-devueltos .kpi-value { color: #b45309; }
            .kpi-devueltos .kpi-sub { color: #92400e; }

            .kpi-retrasados {
                background: linear-gradient(135deg, #fee2e2 0%, #fef2f2 100%);
                border-left: 5px solid #dc2626;
            }
            .kpi-retrasados .kpi-icon-wrapper { background: #dc2626; color: #ffffff; }
            .kpi-retrasados .kpi-title { color: #991b1b; }
            .kpi-retrasados .kpi-value { color: #b91c1c; }
            .kpi-retrasados .kpi-sub { color: #991b1b; }

            .kpi-cobertura {
                background: linear-gradient(135deg, #1d262d 0%, #2c3842 100%);
                border-left: 5px solid #9ab300;
            }
            .kpi-cobertura .kpi-icon-wrapper { background: #9ab300; color: #1d262d; }
            .kpi-cobertura .kpi-title { color: #f8fafc; }
            .kpi-cobertura .kpi-value { color: #9ab300; }
            .kpi-cobertura .kpi-sub { color: #f1f5f9; background: rgba(255, 255, 255, 0.14); }

            /* Botones de Exportación Ejecutiva (Estilo DRE / Dashboard) */
            .dt-buttons .dt-button.btn-export-excel,
            .dt-buttons .btn-export-excel {
                background: linear-gradient(135deg, #10b981 0%, #059669 100%) !important;
                color: #ffffff !important;
                border: none !important;
                border-radius: 8px !important;
                padding: 0.55rem 1.15rem !important;
                font-weight: 700 !important;
                font-size: 0.88rem !important;
                box-shadow: 0 3px 8px rgba(16, 185, 129, 0.28) !important;
                margin-right: 0.5rem !important;
                transition: all 0.2s ease !important;
            }
            .dt-buttons .dt-button.btn-export-excel:hover,
            .dt-buttons .btn-export-excel:hover {
                background: linear-gradient(135deg, #059669 0%, #047857 100%) !important;
                transform: translateY(-1px);
            }
            .dt-buttons .dt-button.btn-export-pdf,
            .dt-buttons .btn-export-pdf {
                background: linear-gradient(135deg, #f43f5e 0%, #e11d48 100%) !important;
                color: #ffffff !important;
                border: none !important;
                border-radius: 8px !important;
                padding: 0.55rem 1.15rem !important;
                font-weight: 700 !important;
                font-size: 0.88rem !important;
                box-shadow: 0 3px 8px rgba(225, 29, 72, 0.28) !important;
                margin-right: 0.5rem !important;
                transition: all 0.2s ease !important;
            }
            .dt-buttons .dt-button.btn-export-pdf:hover,
            .dt-buttons .btn-export-pdf:hover {
                background: linear-gradient(135deg, #e11d48 0%, #be123c 100%) !important;
                transform: translateY(-1px);
            }
            .dt-buttons .dt-button.btn-export-print,
            .dt-buttons .btn-export-print {
                background: linear-gradient(135deg, #0284c7 0%, #0369a1 100%) !important;
                color: #ffffff !important;
                border: none !important;
                border-radius: 8px !important;
                padding: 0.55rem 1.15rem !important;
                font-weight: 700 !important;
                font-size: 0.88rem !important;
                box-shadow: 0 3px 8px rgba(2, 132, 199, 0.25) !important;
            }
            
            /* Gráficos */
            .charts-row {
                display: flex;
                flex-wrap: wrap;
                gap: 1.5rem;
                margin-bottom: 2rem;
            }
            .chart-col {
                flex: 1 1 300px;
                background: white;
                border-radius: 14px;
                padding: 1.5rem;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
                border: 1px solid #f1f5f9;
                min-height: 340px;
            }
            .chart-title {
                font-size: 0.95rem;
                font-weight: 700;
                color: #1e293b;
                margin-bottom: 1rem;
                border-bottom: 1px solid #f1f5f9;
                padding-bottom: 0.5rem;
                display: flex;
                align-items: center;
                gap: 0.5rem;
            }
            /* Sección de Alertas */
            .alerts-row {
                display: flex;
                flex-wrap: wrap;
                gap: 1.5rem;
                margin-bottom: 2rem;
            }
            .alert-card {
                flex: 1 1 300px;
                background: white;
                border-radius: 12px;
                border: 1px solid #f1f5f9;
                box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.04);
                overflow: hidden;
            }
            .alert-card-header {
                padding: 0.75rem 1.25rem;
                font-weight: 700;
                font-size: 0.9rem;
                display: flex;
                align-items: center;
                gap: 0.5rem;
            }
            .alert-card-body {
                padding: 1rem 1.25rem;
                max-height: 250px;
                overflow-y: auto;
            }
            .alert-danger-premium {
                border-left: 4px solid #ef4444;
            }
            .alert-danger-premium .alert-card-header {
                background: #fef2f2;
                color: #b91c1c;
            }
            .alert-warning-premium {
                border-left: 4px solid #f59e0b;
            }
            .alert-warning-premium .alert-card-header {
                background: #fffbeb;
                color: #b45309;
            }
            .alert-info-premium {
                border-left: 4px solid #64748b;
            }
            .alert-info-premium .alert-card-header {
                background: #f8fafc;
                color: #475569;
            }
            .alert-list {
                list-style: none;
                padding: 0;
                margin: 0;
            }
            .alert-item {
                padding: 0.6rem 0;
                border-bottom: 1px solid #f1f5f9;
                font-size: 0.85rem;
                display: flex;
                flex-direction: column;
                align-items: flex-start;
                gap: 0.25rem;
            }
            .alert-item-header {
                display: flex;
                justify-content: space-between;
                width: 100%;
                font-weight: 600;
            }
            .alert-item-desc {
                font-size: 0.75rem;
                color: #64748b;
                font-style: italic;
            }
            .alert-item:last-child {
                border-bottom: none;
            }
            /* Barra de progreso de avance */
            .progress-container {
                display: flex;
                flex-direction: column;
                justify-content: center;
                height: 100%;
                padding: 1rem 0;
            }
            .progress-stat {
                display: flex;
                justify-content: space-between;
                align-items: baseline;
                margin-bottom: 0.75rem;
            }
            .progress-stat-val {
                font-size: 2.2rem;
                font-weight: 800;
                color: #0f172a;
            }
            .progress-bar-premium {
                height: 14px;
                border-radius: 7px;
                background-color: #f1f5f9;
                overflow: hidden;
                margin-bottom: 1rem;
            }
            .progress-bar-fill {
                height: 100%;
                border-radius: 7px;
                background: linear-gradient(90deg, #3b82f6 0%, #10b981 100%);
                transition: width 0.6s ease;
            }
            .progress-details {
                font-size: 0.8rem;
                color: #64748b;
                display: flex;
                justify-content: space-between;
            }
        </style>
    </head>
    <body>

        <?php include_once '../gui/navbar.php'; ?>

        <div class="container">
            <div class="card card-premium">
                <div class="card-header card-header-premium">

                    <h3 class="mb-0">Informe Gerencial de Programas</h3>
                </div>
                <div class="card-body">
                    <ul class="nav nav-tabs nav-tabs-premium" id="myTab" role="tablist">
                        <li class="nav-item">
                          <a class="nav-link active" id="home-tab" data-toggle="tab" href="#home" role="tab" aria-controls="home" aria-selected="true">Por Carrera</a>
                        </li>
                        <li class="nav-item">
                          <a class="nav-link" id="profile-tab" data-toggle="tab" href="#profile" role="tab" aria-controls="profile" aria-selected="false">Por Profesor Responsable</a>
                        </li>
                        <li class="nav-item">
                          <a class="nav-link" id="historial-tab" data-toggle="tab" href="#historial" role="tab" aria-controls="historial" aria-selected="false">Historial de Presentaciones (5 Años)</a>
                        </li>
                    </ul>
                    <div class="tab-content" id="myTabContent">
                        <div class="tab-pane fade show active" id="home" role="tabpanel" aria-labelledby="home-tab">
                            <br>
                            <div class="row justify-content-md-center">
                                <div class="col-sm-4">
                                    <label for="carrera" class="font-weight-bold">Carrera</label>
                                    <select id="carrera" name="carrera" class="selectpicker" data-width="100%" data-live-search="true" required="" title="Seleccione carrera" data-none-results-text="No se encontraron resultados" data-size="7">
                                        <?php
                                        if (!empty($carreras)) {
                                                foreach ($carreras as $carrera) {
                                                    echo '<option value="' . $carrera->getId() . '">'.$carrera->getId().' - '.$carrera->getNombre().'</option>';
                                                }
                                        }
                                        ?>
                                    </select>
                                </div>

                                <div class="col-sm-4">
                                    <label for="plan" class="font-weight-bold">Plan de Estudio</label>
                                    <select id="plan" name="plan" class="selectpicker" data-width="100%" data-live-search="true" title="Todos los planes" data-none-results-text="No se encontraron resultados" data-size="7">
                                        <option value="todos">Todos los Planes</option>
                                    </select>
                                </div>

                                <div class="col-sm-3">
                                    <label for="anio" class="font-weight-bold">A&ntilde;o</label>
                                    <select id="anio" name="anio" class="selectpicker" data-width="100%" data-live-search="true" required="" title="Seleccione a&ntilde;o" data-none-results-text="No se encontraron resultados" data-size="7">
                                    </select>
                                </div>

                            </div>
                            <br>
                            
<!--                            <div ><div id="piechart" ></div><br></div>-->
                            <!-- Modal para mostrar el grafico de torta resumiendo la disponibilidad de los programas -->
                            <div id="tablaProgramasAsignaturas">
                                <div class="alert alert-info" role="alert">
                                    Para obtener el <b>informe Gerencial de Programas por Carreras</b>, seleccione una carrera, plan y a continuaci&oacute;n
                                    un a&ntilde;o. Se le presentar&aacute; las asignaturas y su <b>disponibilidad para la comunidad universitaria</b>.
                                  </div>
                            </div>
                            
                        </div>
                        <div class="tab-pane fade" id="profile" role="tabpanel" aria-labelledby="profile-tab">
                            
                            <br>
                            <div class="row justify-content-md-center">
                                <div class="col-sm-4">
                                    <label for="profesor">Profesor Responsable</label>
                                    <select id="profesor" name="profesor" class="selectpicker" data-width="100%" data-live-search="true" required="" title="Seleccione profesor" data-none-results-text="No se encontraron resultados" data-size="7">
                                        <?php
                                        if (!empty($profesores)) {
                                                foreach ($profesores as $profesor) {
                                                    echo '<option value="' . $profesor->getId() . '">'.$profesor->getNombreCompleto().'</option>';
                                                }
                                        }
                                        ?>
                                    </select>
                                </div>

                                <div class="col-sm-2">
                                    <label for="anioProf">A&ntilde;o</label>
                                    <select id="anioProf" name="anioProf" class="selectpicker" data-width="100%" data-live-search="true" required="" title="Seleccione a&ntilde;o" data-none-results-text="No se encontraron resultados" data-size="7">
                                    </select>
                                </div>

                            </div>
                            <br>
                            
                            <div id="tablaProgramasAsignaturasProf">
                                <div class="alert alert-info" role="alert">
                                    Para obtener el <b>informe Gerencial de Programas por Profesor responsable</b>, seleccione el profesor y a continuaci&oacute;n
                                    un a&ntilde;o. Se le presentar&aacute; las asignaturas y su <b>disponibilidad para la comunidad universitaria</b>.
                                  </div>
                            </div>
                            
                        </div>
                        <div class="tab-pane fade" id="historial" role="tabpanel" aria-labelledby="historial-tab">
                            <br>
                            <div class="row justify-content-md-center">
                                <div class="col-sm-3">
                                    <label for="escuelaHist" class="font-weight-bold">Escuela</label>
                                    <select id="escuelaHist" name="escuelaHist" class="selectpicker" data-width="100%" data-live-search="true" title="Todas las escuelas" data-none-results-text="No se encontraron resultados" data-size="7">
                                        <option value="todas" selected>Todas las escuelas</option>
                                        <?php
                                        if (!empty($escuelas)) {
                                                foreach ($escuelas as $escuela) {
                                                    echo '<option value="' . intval($escuela['id']) . '">'.htmlspecialchars($escuela['nombre']).'</option>';
                                                }
                                        }
                                        ?>
                                    </select>
                                </div>
                                <div class="col-sm-3">
                                    <label for="carreraHist" class="font-weight-bold">Carrera</label>
                                    <select id="carreraHist" name="carreraHist" class="selectpicker" data-width="100%" data-live-search="true" required="" title="Seleccione carrera" data-none-results-text="No se encontraron resultados" data-size="7">
                                        <option value="todas" selected>Todas las carreras</option>
                                        <?php
                                        if (!empty($carreras)) {
                                                foreach ($carreras as $carrera) {
                                                    echo '<option value="' . $carrera->getId() . '">'.$carrera->getId().' - '.$carrera->getNombre().'</option>';
                                                }
                                        }
                                        ?>
                                    </select>
                                </div>
                                <div class="col-sm-3">
                                    <label for="planHist" class="font-weight-bold">Plan de Estudio (Opcional)</label>
                                    <select id="planHist" name="planHist" class="selectpicker" data-width="100%" data-live-search="true" title="Todos los planes" data-none-results-text="No se encontraron resultados" data-size="7">
                                        <option value="todos">Todos los planes</option>
                                    </select>
                                </div>
                                <div class="col-sm-3">
                                    <label for="profesorHist" class="font-weight-bold">Profesor Responsable</label>
                                    <select id="profesorHist" name="profesorHist" class="selectpicker" data-width="100%" data-live-search="true" required="" title="Seleccione profesor" data-none-results-text="No se encontraron resultados" data-size="7">
                                        <option value="todos" selected>Todos los profesores</option>
                                        <?php
                                        if (!empty($profesores)) {
                                                foreach ($profesores as $profesor) {
                                                    echo '<option value="' . $profesor->getId() . '">'.$profesor->getNombreCompleto().'</option>';
                                                }
                                        }
                                        ?>
                                    </select>
                                </div>
                            </div>
                            <br>
                            <div id="tablaReporte5Anios">
                                <div class="alert alert-info" role="alert">
                                    Seleccione una <b>Escuela</b>, una <b>Carrera</b> y/o un <b>Profesor responsable</b> para obtener el <b>informe del historial de los últimos 5 años</b> de presentaciones de programas.
                                </div>
                            </div>
                        </div>
                    </div>
                    

                </div>
            </div>
        </div>



        <?php include_once '../gui/footer.php'; ?>
        
     <script>
         // ================= MOTOR DE EXPORTACIÓN EJECUTIVA (ESTILO DASHBOARD ACADEMY & PDF EJECUTIVO) =================
         function personalizarExcelEjecutivo(xlsx, config) {
             var sheet = xlsx.xl.worksheets['sheet1.xml'];
             var styles = xlsx.xl['styles.xml'];

             function escapeXml(unsafe) {
                 return String(unsafe || '').replace(/[<>&'"]/g, function (c) {
                     switch (c) {
                         case '<': return '&lt;';
                         case '>': return '&gt;';
                         case '&': return '&amp;';
                         case '\'': return '&apos;';
                         case '"': return '&quot;';
                     }
                 });
             }

             function colLetterToIndex(col) {
                 var idx = 0;
                 for (var i = 0; i < col.length; i++) {
                     idx = idx * 26 + (col.charCodeAt(i) - 64);
                 }
                 return idx;
             }

             function indexToColLetter(idx) {
                 var letter = '';
                 while (idx > 0) {
                     var temp = (idx - 1) % 26;
                     letter = String.fromCharCode(temp + 65) + letter;
                     idx = Math.floor((idx - temp - 1) / 26);
                 }
                 return letter;
             }

             // 0. Ocultar líneas de cuadrícula por defecto de Excel (showGridLines="0") para aspecto de App/Dashboard
             if ($('sheetView', sheet).length > 0) {
                 $('sheetView', sheet).attr('showGridLines', '0');
             }

             // Renombrar la pestaña de la hoja en workbook.xml si está disponible
             try {
                 if (xlsx.xl['workbook.xml']) {
                     $('sheet', xlsx.xl['workbook.xml']).first().attr('name', 'Dashboard_TRAZA');
                 }
             } catch (eWb) {}

             // 1. Inyectar fuentes, rellenos, bordes y estilos personalizados (Paleta Dashboard Academy)
             var fonts = $('fonts', styles);
             var fontCount = parseInt(fonts.attr('count') || '0', 10);
             var fBannerBrand = fontCount;     // Blanco 13pt Bold (Título App Bar)
             var fWhiteBold10 = fontCount + 1; // Blanco 10pt Bold (Encabezados Azul Marino + Celdas Verdes/Salmón)
             var fNavyBold10  = fontCount + 2; // Azul Marino #1B4965 10pt Bold (Pestaña Activa Blanca + Neutros)
             var fDarkReg10   = fontCount + 3; // Gris Oscuro #1F2937 10pt Regular (Columnas de Indicadores/Materias)
             var fDarkBold10  = fontCount + 4; // Gris Oscuro #1F2937 10pt Bold (Valores Neutros 0,0% / Borrador)
             var fWhiteReg9   = fontCount + 5; // Blanco 9.5pt Regular (Pestañas inactivas / Filtros en barra azul)
             var fIconWhite14 = fontCount + 6; // Blanco 14pt Bold (Íconos de barra lateral izquierda)

             fonts.append(
                 '<font><b/><sz val="13"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>' +
                 '<font><b/><sz val="10"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>' +
                 '<font><b/><sz val="10"/><color rgb="FF1B4965"/><name val="Calibri"/></font>' +
                 '<font><sz val="10"/><color rgb="FF1F2937"/><name val="Calibri"/></font>' +
                 '<font><b/><sz val="10"/><color rgb="FF1F2937"/><name val="Calibri"/></font>' +
                 '<font><sz val="9.5"/><color rgb="FFE2E8F0"/><name val="Calibri"/></font>' +
                 '<font><b/><sz val="14"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>'
             );
             fonts.attr('count', fontCount + 7);

             var fills = $('fills', styles);
             var fillCount = parseInt(fills.attr('count') || '0', 10);
             var fillNavyBar   = fillCount;     // #1B4965 Azul Marino profundo (Barra superior, barra lateral y encabezados)
             var fillActiveTab = fillCount + 1; // #FFFFFF Blanco puro (Pestaña activa y margen limpio)
             var fillRowLabel  = fillCount + 2; // #F3F4F6 Gris claro suave (Columna de Indicadores/Asignaturas y celdas neutras)
             var fillSageGreen = fillCount + 3; // #9BC586 Verde Salvia Dashboard Academy (Aprobados / Sí)
             var fillSalmonRed = fillCount + 4; // #F2A679 Salmón/Coral Dashboard Academy (Falta PDF / No / Devuelto / Atraso)

             fills.append(
                 '<fill><patternFill patternType="solid"><fgColor rgb="FF1B4965"/><bgColor indexed="64"/></patternFill></fill>' +
                 '<fill><patternFill patternType="solid"><fgColor rgb="FFFFFFFF"/><bgColor indexed="64"/></patternFill></fill>' +
                 '<fill><patternFill patternType="solid"><fgColor rgb="FFF3F4F6"/><bgColor indexed="64"/></patternFill></fill>' +
                 '<fill><patternFill patternType="solid"><fgColor rgb="FF9BC586"/><bgColor indexed="64"/></patternFill></fill>' +
                 '<fill><patternFill patternType="solid"><fgColor rgb="FFF2A679"/><bgColor indexed="64"/></patternFill></fill>'
             );
             fills.attr('count', fillCount + 5);

             var borders = $('borders', styles);
             var borderCount = parseInt(borders.attr('count') || '0', 10);
             var bThinGrid  = borderCount;     // Borde sutil gris #D1D5DB para toda la matriz de datos
             var bWhiteTab  = borderCount + 1; // Borde blanco fino para simular pestañas en la barra superior

             borders.append(
                 '<border>' +
                     '<left style="thin"><color rgb="FFD1D5DB"/></left>' +
                     '<right style="thin"><color rgb="FFD1D5DB"/></right>' +
                     '<top style="thin"><color rgb="FFD1D5DB"/></top>' +
                     '<bottom style="thin"><color rgb="FFD1D5DB"/></bottom>' +
                 '</border>' +
                 '<border>' +
                     '<left style="thin"><color rgb="FF6290C8"/></left>' +
                     '<right style="thin"><color rgb="FF6290C8"/></right>' +
                     '<top style="thin"><color rgb="FF6290C8"/></top>' +
                     '<bottom style="none"/>' +
                 '</border>'
             );
             borders.attr('count', borderCount + 2);

             var cellXfs = $('cellXfs', styles);
             var xfCount = parseInt(cellXfs.attr('count') || '0', 10);
             var sNavySidebar  = xfCount;     // 0: Barra lateral izquierda azul marino (#1B4965) con ícono centrado
             var sWhiteMargin  = xfCount + 1; // 1: Margen blanco limpio sin bordes
             var sTopBarBrand  = xfCount + 2; // 2: Título principal en barra superior azul marino
             var sTopTabInact  = xfCount + 3; // 3: Pestaña inactiva en barra superior azul marino
             var sTopTabActive = xfCount + 4; // 4: Pestaña activa blanca con texto azul marino en negrita
             var sTableHead    = xfCount + 5; // 5: Encabezado de tabla azul marino (#1B4965) texto blanco centrado
             var sTableHeadL   = xfCount + 6; // 6: Encabezado de tabla azul marino (#1B4965) texto blanco alineado a izq
             var sDataLabel    = xfCount + 7; // 7: Celda descriptiva gris suave (#F3F4F6) texto oscuro alineado a izq
             var sGreenCell    = xfCount + 8; // 8: Celda Verde Salvia (#9BC586) con texto blanco en negrita (Aprobado / Sí)
             var sSalmonCell   = xfCount + 9; // 9: Celda Salmón (#F2A679) con texto blanco en negrita (Falta PDF / No / Devuelto)
             var sNeutralCell  = xfCount + 10;// 10: Celda Gris suave (#F3F4F6) con texto oscuro en negrita (En revisión / Borrador)

             cellXfs.append(
                 '<xf numFmtId="0" fontId="' + fIconWhite14 + '" fillId="' + fillNavyBar + '" borderId="0" applyFont="1" applyFill="1"><alignment horizontal="center" vertical="center"/></xf>' +
                 '<xf numFmtId="0" fontId="' + fDarkReg10 + '" fillId="' + fillActiveTab + '" borderId="0" applyFont="1" applyFill="1"><alignment vertical="center"/></xf>' +
                 '<xf numFmtId="0" fontId="' + fBannerBrand + '" fillId="' + fillNavyBar + '" borderId="0" applyFont="1" applyFill="1"><alignment horizontal="left" vertical="center"/></xf>' +
                 '<xf numFmtId="0" fontId="' + fWhiteReg9 + '" fillId="' + fillNavyBar + '" borderId="' + bWhiteTab + '" applyFont="1" applyFill="1" applyBorder="1"><alignment horizontal="center" vertical="center"/></xf>' +
                 '<xf numFmtId="0" fontId="' + fNavyBold10 + '" fillId="' + fillActiveTab + '" borderId="' + bWhiteTab + '" applyFont="1" applyFill="1" applyBorder="1"><alignment horizontal="center" vertical="center"/></xf>' +
                 '<xf numFmtId="0" fontId="' + fWhiteBold10 + '" fillId="' + fillNavyBar + '" borderId="' + bThinGrid + '" applyFont="1" applyFill="1" applyBorder="1"><alignment horizontal="center" vertical="center"/></xf>' +
                 '<xf numFmtId="0" fontId="' + fWhiteBold10 + '" fillId="' + fillNavyBar + '" borderId="' + bThinGrid + '" applyFont="1" applyFill="1" applyBorder="1"><alignment horizontal="left" vertical="center"/></xf>' +
                 '<xf numFmtId="0" fontId="' + fDarkReg10 + '" fillId="' + fillRowLabel + '" borderId="' + bThinGrid + '" applyFont="1" applyFill="1" applyBorder="1"><alignment horizontal="left" vertical="center"/></xf>' +
                 '<xf numFmtId="0" fontId="' + fWhiteBold10 + '" fillId="' + fillSageGreen + '" borderId="' + bThinGrid + '" applyFont="1" applyFill="1" applyBorder="1"><alignment horizontal="center" vertical="center"/></xf>' +
                 '<xf numFmtId="0" fontId="' + fWhiteBold10 + '" fillId="' + fillSalmonRed + '" borderId="' + bThinGrid + '" applyFont="1" applyFill="1" applyBorder="1"><alignment horizontal="center" vertical="center"/></xf>' +
                 '<xf numFmtId="0" fontId="' + fDarkBold10 + '" fillId="' + fillRowLabel + '" borderId="' + bThinGrid + '" applyFont="1" applyFill="1" applyBorder="1"><alignment horizontal="center" vertical="center"/></xf>'
             );
             cellXfs.attr('count', xfCount + 11);

             // Eliminar la fila 1 de título por defecto que genera DataTables si existe
             var firstRowText = $('row[r="1"] c t', sheet).text() || '';
             if (firstRowText.indexOf('Informe Gerencial') !== -1 || firstRowText.indexOf('TRAZA') !== -1) {
                 $('row[r="1"]', sheet).remove();
                 $('row', sheet).each(function() {
                     var r = parseInt($(this).attr('r'), 10);
                     if (r > 1) {
                         $(this).attr('r', r - 1);
                         $('c', this).each(function() {
                             var ref = $(this).attr('r');
                             var col = ref.replace(/[0-9]/g, '');
                             $(this).attr('r', col + (r - 1));
                         });
                     }
                 });
             }

             // 2. Desplazar filas hacia abajo para insertar cabecera superior y KPIs (sin barra lateral izquierda; todo inicia en Columna A)
             var numRowsToInsert = config.kpis ? 5 : 2;
             var maxColIdx = 5;

             $('row', sheet).each(function() {
                 var oldR = parseInt($(this).attr('r'), 10);
                 var newR = oldR + numRowsToInsert;
                 $(this).attr('r', newR);
                 $(this).attr('ht', oldR === 1 ? '26' : '22');
                 $(this).attr('customHeight', '1');

                 $('c', this).each(function() {
                     var attr = $(this).attr('r');
                     var col = attr.replace(/[0-9]/g, '');
                     var colIdx = colLetterToIndex(col);
                     if (colIdx > maxColIdx) maxColIdx = colIdx;
                     $(this).attr('r', col + newR);
                 });
             });

             // 3. Estilizar la tabla principal de datos (desde Columna A)
             var headerRowIdx = numRowsToInsert + 1;

             $('row', sheet).each(function() {
                 var rIdx = parseInt($(this).attr('r'), 10);
                 if (rIdx === headerRowIdx) {
                     $('c', this).each(function(idx) {
                         $(this).attr('s', idx < 3 ? sTableHeadL : sTableHead);
                     });
                 } else if (rIdx > headerRowIdx) {
                     $('c', this).each(function(idx) {
                         var val = ($(this).text() || '').trim();
                         var valLower = val.toLowerCase();
                         if (val === 'Sí' || val === 'Si' || valLower.indexOf('aprobado') !== -1) {
                             $(this).attr('s', sGreenCell);
                         } else if (val === 'No' || valLower.indexOf('falta pdf') !== -1 || valLower.indexOf('no presentado') !== -1 || valLower.indexOf('sin programa') !== -1 || valLower.indexOf('devuelto') !== -1 || valLower.indexOf('atraso') !== -1) {
                             $(this).attr('s', sSalmonCell);
                         } else if (valLower.indexOf('revisión') !== -1 || valLower.indexOf('revision') !== -1 || valLower.indexOf('pendiente') !== -1 || valLower.indexOf('borrador') !== -1) {
                             $(this).attr('s', sNeutralCell);
                         } else {
                             $(this).attr('s', idx < 3 ? sDataLabel : sNeutralCell);
                         }
                     });
                 }
             });

             // 4. Construir la Barra Superior Azul Marino (Fila 1), Separador Blanco (Fila 2) y Matriz de KPIs (Filas 3-5) desde Columna A
             var newRows = '';

             // Fila 1: Barra de Navegación Superior Azul Marino (#1B4965) con Pestaña Activa Blanca ("Relatorio Detallado")
             newRows += '<row r="1" ht="36" customHeight="1">' +
                        '<c t="inlineStr" r="A1" s="' + sTopBarBrand + '"><is><t>TRAZA UARG  |  DASHBOARD GERENCIAL</t></is></c>' +
                        '<c t="inlineStr" r="B1" s="' + sTopTabInact + '"><is><t>' + escapeXml(config.filtroInfo || 'Resumen General') + '</t></is></c>' +
                        '<c t="inlineStr" r="C1" s="' + sTopTabActive + '"><is><t>Relatorio Detallado</t></is></c>' +
                        '<c t="inlineStr" r="D1" s="' + sTopTabInact + '"><is><t>Emisor: ' + escapeXml(config.emisor || '') + '</t></is></c>' +
                        '<c t="inlineStr" r="E1" s="' + sTopTabInact + '"><is><t>Fecha: ' + escapeXml(config.fecha || '') + '</t></is></c>';
             for (var extraC = 6; extraC <= maxColIdx; extraC++) {
                 newRows += '<c t="inlineStr" r="' + indexToColLetter(extraC) + '1" s="' + sTopBarBrand + '"><is><t></t></is></c>';
             }
             newRows += '</row>';

             // Fila 2: Separador blanco limpio
             newRows += '<row r="2" ht="10" customHeight="1"></row>';

             if (config.kpis) {
                 // Fila 3: Encabezado de Matriz de Indicadores KPI (Azul Marino #1B4965)
                 newRows += '<row r="3" ht="25" customHeight="1">' +
                            '<c t="inlineStr" r="A3" s="' + sTableHeadL + '"><is><t>Indicadores del Circuito</t></is></c>' +
                            '<c t="inlineStr" r="B3" s="' + sTableHead + '"><is><t>Total Padron</t></is></c>' +
                            '<c t="inlineStr" r="C3" s="' + sTableHead + '"><is><t>Aprobados (Vigentes)</t></is></c>' +
                            '<c t="inlineStr" r="D3" s="' + sTableHead + '"><is><t>Sin PDF (Faltantes)</t></is></c>' +
                            '<c t="inlineStr" r="E3" s="' + sTableHead + '"><is><t>Con PDF / En Rev. / Dev.</t></is></c>' +
                            '</row>';

                 // Fila 4: Valores de Indicadores KPI con bloques Verde Salvia (#9BC586) y Salmón (#F2A679)
                 newRows += '<row r="4" ht="24" customHeight="1">' +
                            '<c t="inlineStr" r="A4" s="' + sDataLabel + '"><is><t>Estado de Cumplimiento</t></is></c>' +
                            '<c t="inlineStr" r="B4" s="' + sNeutralCell + '"><is><t>' + escapeXml(config.kpis.total) + ' Asignaturas (100%)</t></is></c>' +
                            '<c t="inlineStr" r="C4" s="' + sGreenCell + '"><is><t>' + escapeXml(config.kpis.aprobados + ' (' + config.kpis.avance + ')') + '</t></is></c>' +
                            '<c t="inlineStr" r="D4" s="' + sSalmonCell + '"><is><t>' + escapeXml(config.kpis.sinPdf) + ' Sin Entregar</t></is></c>' +
                            '<c t="inlineStr" r="E4" s="' + sNeutralCell + '"><is><t>PDF: ' + escapeXml(config.kpis.cargados) + ' | Rev: ' + escapeXml(config.kpis.revision) + ' | Dev: ' + escapeXml(config.kpis.devueltos) + '</t></is></c>' +
                            '</row>';

                 // Fila 5: Espaciador limpio antes de la tabla de detalle
                 newRows += '<row r="5" ht="10" customHeight="1"></row>';
             }

             $('sheetData', sheet).prepend(newRows);

             // 5. Configurar anchos de columna amplios desde la Columna A
             var colsXml = '<cols>' +
                           '<col min="1" max="1" width="28" customWidth="1"/>' +
                           '<col min="2" max="2" width="44" customWidth="1"/>' +
                           '<col min="3" max="3" width="38" customWidth="1"/>' +
                           '<col min="4" max="4" width="26" customWidth="1"/>' +
                           '<col min="5" max="10" width="30" customWidth="1"/>' +
                           '</cols>';
             if ($('cols', sheet).length > 0) {
                 $('cols', sheet).replaceWith(colsXml);
             } else {
                 $('sheetData', sheet).before(colsXml);
             }
         }

         function personalizarPdfEjecutivo(doc, config) {
             doc.content.splice(0, 1);
             doc.pageMargins = [30, 85, 30, 35];
             doc.defaultStyle.fontSize = 9;

             // Banner de metadatos institucionales
             var metadataBanner = {
                 table: {
                     widths: ['*', 'auto'],
                     body: [[
                         {
                             stack: [
                                 { text: config.subtitulo || '', fontSize: 10, bold: true, color: '#0f172a' },
                                 { text: 'Usuario Emisor: ' + (config.emisor || ''), fontSize: 8, color: '#475569', margin: [0, 2, 0, 0] }
                             ],
                             fillColor: '#f1f5f9',
                             border: [true, true, false, true],
                             margin: [8, 6, 8, 6]
                         },
                         {
                             stack: [
                                 { text: 'FECHA DE EMISIÓN', fontSize: 7, bold: true, color: '#64748b', alignment: 'right' },
                                 { text: config.fecha || '', fontSize: 10, bold: true, color: '#0f172a', alignment: 'right', margin: [0, 2, 0, 0] }
                             ],
                             fillColor: '#f1f5f9',
                             border: [false, true, true, true],
                             margin: [8, 6, 8, 6]
                         }
                     ]]
                 },
                 layout: {
                     hLineColor: function() { return '#cbd5e1'; },
                     vLineColor: function() { return '#cbd5e1'; }
                 },
                 margin: [0, 0, 0, 10]
             };

             var elementsToInsert = [metadataBanner];

             // Si hay KPIs del Dashboard, agregar tarjetas coloreadas estilo Dashboard Ejecutivo
             if (config.kpis) {
                 var summaryTable = {
                     table: {
                         widths: ['*', '*', '*', '*'],
                         body: [
                             [
                                 {
                                     stack: [
                                         { text: 'TOTAL ASIGNATURAS', fontSize: 7, color: '#334155', bold: true, alignment: 'center' },
                                         { text: config.kpis.total, fontSize: 16, color: '#0f172a', bold: true, alignment: 'center', margin: [0, 3, 0, 0] }
                                     ],
                                     fillColor: '#e2e8f0',
                                     margin: [4, 7, 4, 7]
                                 },
                                 {
                                     stack: [
                                         { text: 'APROBADOS (VIGENTES)', fontSize: 7, color: '#065f46', bold: true, alignment: 'center' },
                                         { text: config.kpis.aprobados + ' (' + config.kpis.avance + ')', fontSize: 16, color: '#047857', bold: true, alignment: 'center', margin: [0, 3, 0, 0] }
                                     ],
                                     fillColor: '#d1fae5',
                                     margin: [4, 7, 4, 7]
                                 },
                                 {
                                     stack: [
                                         { text: 'SIN PDF (FALTANTES)', fontSize: 7, color: '#9f1239', bold: true, alignment: 'center' },
                                         { text: config.kpis.sinPdf, fontSize: 16, color: '#be123c', bold: true, alignment: 'center', margin: [0, 3, 0, 0] }
                                     ],
                                     fillColor: '#ffe4e6',
                                     margin: [4, 7, 4, 7]
                                 },
                                 {
                                     stack: [
                                         { text: 'CON PDF CARGADO', fontSize: 7, color: '#155e75', bold: true, alignment: 'center' },
                                         { text: config.kpis.cargados, fontSize: 16, color: '#0e7490', bold: true, alignment: 'center', margin: [0, 3, 0, 0] }
                                     ],
                                     fillColor: '#cffafe',
                                     margin: [4, 7, 4, 7]
                                 }
                             ],
                             [
                                 {
                                     stack: [
                                         { text: 'EN REVISIÓN ACTIVA', fontSize: 7, color: '#075985', bold: true, alignment: 'center' },
                                         { text: config.kpis.revision, fontSize: 14, color: '#0369a1', bold: true, alignment: 'center', margin: [0, 3, 0, 0] }
                                     ],
                                     fillColor: '#dbeafe',
                                     margin: [4, 6, 4, 6]
                                 },
                                 {
                                     stack: [
                                         { text: 'DEVUELTOS AL DOCENTE', fontSize: 7, color: '#92400e', bold: true, alignment: 'center' },
                                         { text: config.kpis.devueltos, fontSize: 14, color: '#b45309', bold: true, alignment: 'center', margin: [0, 3, 0, 0] }
                                     ],
                                     fillColor: '#fef3c7',
                                     margin: [4, 6, 4, 6]
                                 },
                                 {
                                     stack: [
                                         { text: 'EN ATRASO (+15 DÍAS)', fontSize: 7, color: '#991b1b', bold: true, alignment: 'center' },
                                         { text: config.kpis.retrasados, fontSize: 14, color: '#dc2626', bold: true, alignment: 'center', margin: [0, 3, 0, 0] }
                                     ],
                                     fillColor: '#fee2e2',
                                     margin: [4, 6, 4, 6]
                                 },
                                 {
                                     stack: [
                                         { text: 'COBERTURA DE APROBACIÓN', fontSize: 7, color: '#ffffff', bold: true, alignment: 'center' },
                                         { text: config.kpis.avance, fontSize: 15, color: '#9ab300', bold: true, alignment: 'center', margin: [0, 3, 0, 0] }
                                     ],
                                     fillColor: '#1d262d',
                                     margin: [4, 6, 4, 6]
                                 }
                             ]
                         ]
                     },
                     layout: {
                         hLineWidth: function () { return 2; },
                         vLineWidth: function () { return 2; },
                         hLineColor: function () { return '#ffffff'; },
                         vLineColor: function () { return '#ffffff'; }
                     },
                     margin: [0, 0, 0, 10]
                 };
                 elementsToInsert.push(summaryTable);
             }

             // Incrustar Gráficos de Dona y Barras directamente en el PDF si están disponibles
             if (config.chartDonaURI && config.chartBarrasURI) {
                 var chartsBlock = {
                     table: {
                         widths: ['*', '*'],
                         body: [[
                             {
                                 stack: [
                                     { text: 'DISTRIBUCIÓN POR ESTADO', fontSize: 8, bold: true, color: '#1e293b', alignment: 'center', margin: [0, 0, 0, 4] },
                                     { image: config.chartDonaURI, width: 225, alignment: 'center' }
                                 ],
                                 fillColor: '#ffffff',
                                 margin: [4, 6, 4, 6]
                             },
                             {
                                 stack: [
                                     { text: 'COMPARATIVA Y ETAPAS DEL CIRCUITO', fontSize: 8, bold: true, color: '#1e293b', alignment: 'center', margin: [0, 0, 0, 4] },
                                     { image: config.chartBarrasURI, width: 225, alignment: 'center' }
                                 ],
                                 fillColor: '#ffffff',
                                 margin: [4, 6, 4, 6]
                             }
                         ]]
                     },
                     layout: {
                         hLineWidth: function () { return 1; },
                         vLineWidth: function () { return 1; },
                         hLineColor: function () { return '#e2e8f0'; },
                         vLineColor: function () { return '#e2e8f0'; }
                     },
                     margin: [0, 0, 0, 12]
                 };
                 elementsToInsert.push(chartsBlock);
             }

             elementsToInsert.push({
                 text: 'DETALLE DE ASIGNATURAS Y ESTADOS',
                 fontSize: 9.5,
                 bold: true,
                 color: '#1d262d',
                 margin: [0, 4, 0, 5]
             });

             // Estilizar tabla principal de datos (tipo DRE Detallado con celdas semafóricas)
             var tableIndex = -1;
             for (var i = 0; i < doc.content.length; i++) {
                 if (doc.content[i].table) {
                     tableIndex = i;
                     break;
                 }
             }

             if (tableIndex !== -1) {
                 var mainTable = doc.content[tableIndex];
                 var colCount = mainTable.table.body[0].length;
                 if (colCount === 5) {
                     mainTable.table.widths = config.esPorProfesor
                         ? ['12%', '14%', '*', '14%', '22%']
                         : ['12%', '*', '28%', '13%', '20%'];
                 } else {
                     var w = [];
                     for (var c = 0; c < colCount; c++) {
                         w.push(c < 3 ? '*' : 'auto');
                     }
                     mainTable.table.widths = w;
                 }

                 for (var r = 0; r < mainTable.table.body.length; r++) {
                     var row = mainTable.table.body[r];
                     for (var cIdx = 0; cIdx < row.length; cIdx++) {
                         var cell = row[cIdx];
                         var txt = typeof cell === 'object' ? (cell.text || '') : String(cell);
                         txt = String(txt).trim();
                         var txtLower = txt.toLowerCase();

                         if (r === 0) {
                             row[cIdx] = {
                                 text: txt,
                                 fillColor: '#1d262d',
                                 color: '#ffffff',
                                 bold: true,
                                 fontSize: 8.5,
                                 alignment: cIdx >= 3 ? 'center' : 'left',
                                 margin: [4, 5, 4, 5]
                             };
                         } else {
                             var bg = (r % 2 === 0) ? '#f8fafc' : '#ffffff';
                             var fg = '#1e293b';
                             var isBold = false;
                             var align = cIdx >= 3 ? 'center' : 'left';

                             if (txt === 'Sí' || txt === 'Si' || txtLower.indexOf('aprobado') !== -1) {
                                 bg = '#d1fae5';
                                 fg = '#065f46';
                                 isBold = true;
                                 align = 'center';
                             } else if (txt === 'No' || txtLower.indexOf('falta pdf') !== -1 || txtLower.indexOf('no presentado') !== -1 || txtLower.indexOf('sin programa') !== -1) {
                                 bg = '#ffe4e6';
                                 fg = '#9f1239';
                                 isBold = true;
                                 align = 'center';
                             } else if (txtLower.indexOf('devuelto') !== -1) {
                                 bg = '#fef3c7';
                                 fg = '#92400e';
                                 isBold = true;
                                 align = 'center';
                             } else if (txtLower.indexOf('revisión') !== -1 || txtLower.indexOf('revision') !== -1 || txtLower.indexOf('pendiente') !== -1 || txtLower.indexOf('borrador') !== -1) {
                                 bg = '#dbeafe';
                                 fg = '#075985';
                                 isBold = true;
                                 align = 'center';
                             }

                             row[cIdx] = {
                                 text: txt,
                                 fillColor: bg,
                                 color: fg,
                                 bold: isBold,
                                 fontSize: 8,
                                 alignment: align,
                                 margin: [4, 4, 4, 4]
                             };
                         }
                     }
                 }

                 mainTable.layout = {
                     hLineWidth: function () { return 0.6; },
                     vLineWidth: function () { return 0.6; },
                     hLineColor: function () { return '#cbd5e1'; },
                     vLineColor: function () { return '#cbd5e1'; }
                 };

                 var args = [tableIndex, 0].concat(elementsToInsert);
                 Array.prototype.splice.apply(doc.content, args);
             }
         }

         //PROGRAMAS SEGUN CARRERA
            $(document).ready(function(){
                   $('.selectpicker').selectpicker({
                       noneResultsText: 'No se encontraron resultados'
                   });

                   function cargarInformeCarrera() {
                       var anio = $('#anio').val();
                       var codCarrera = $('#carrera').val();
                       var codPlan = $('#plan').val() || 'todos';

                       if (!codCarrera || !anio || anio == -1) return;

                       $('#tablaProgramasAsignaturas').html('<div class="text-center py-4"><div class="spinner-border text-primary" role="status"></div><p class="text-muted mt-2">Cargando informe gerencial...</p></div>');

                       $.ajax({
                           type: 'POST',
                           url: '../lib/consultaAjax/informeGerencial/tablaProgramasPDFporCarrera.php',
                           data: {
                               'codCarrera': codCarrera,
                               'codPlan': codPlan,
                               'anio': anio
                           }
                       })
                       .done(function(programas){
                           $('#tablaProgramasAsignaturas').html(programas);
                           var carrera = $('select[name="carrera"] option:selected').text();
                           var nombreArchivo = "Informe Estado de Programas PDF "+carrera+", "+anio;
                           var now = new Date();
                           var jsDate = now.getDate()+'/'+(now.getMonth()+1)+'/'+now.getFullYear();
                           var emisor = '<?php echo $nombreUsuario; ?>';
                           var tituloExcel = 'Informe Gerencial - Sistema TRAZA | Carrera: '+carrera+'. Año: '+anio+' | Fecha: '+jsDate;
                           
                           if ($.fn.DataTable.isDataTable('#tablaAsignaturas')) {
                               $('#tablaAsignaturas').DataTable().destroy();
                           }

                           $('#tablaAsignaturas').DataTable({
                                 dom: 'Bfrtip',
                                 language: {
                                     url: '../lib/datatable/es-ar.json'
                                 },
                                 buttons: [
                                        {
                                            extend: 'excelHtml5',
                                            title: tituloExcel,
                                            text: 'Exportar Excel Detallado',
                                            className: 'btn-export-excel',
                                            filename: nombreArchivo,
                                            customize: function(xlsx) {
                                                var kpis = {
                                                    total: $('#tablaProgramasAsignaturas .kpi-total .kpi-value').text() || '0',
                                                    cargados: $('#tablaProgramasAsignaturas .kpi-cargados .kpi-value').text() || '0',
                                                    sinPdf: $('#tablaProgramasAsignaturas .kpi-sin-pdf .kpi-value').text() || '0',
                                                    aprobados: $('#tablaProgramasAsignaturas .kpi-aprobados .kpi-value').text() || '0',
                                                    revision: $('#tablaProgramasAsignaturas .kpi-revision .kpi-value').text() || '0',
                                                    devueltos: $('#tablaProgramasAsignaturas .kpi-devueltos .kpi-value').text() || '0',
                                                    retrasados: $('#tablaProgramasAsignaturas .kpi-retrasados .kpi-value').text() || '0',
                                                    avance: $('#tablaProgramasAsignaturas .progress-stat-val').first().text() || '0%'
                                                };
                                                personalizarExcelEjecutivo(xlsx, {
                                                    tituloReporte: 'INFORME EJECUTIVO DE PROGRAMAS (DRE DETALLADO) - SISTEMA TRAZA',
                                                    filtroInfo: 'Carrera: ' + carrera + '   |   Año Académico: ' + anio,
                                                    emisor: emisor,
                                                    fecha: jsDate,
                                                    kpis: kpis
                                                });
                                            }
                                        },
                                        {
                                            extend: 'pdfHtml5',
                                            title: nombreArchivo,
                                            text: 'Descargar PDF Ejecutivo (Con Gráficos)',
                                            className: 'btn-export-pdf',
                                            customize: function(doc) {
                                                var kpis = {
                                                    total: $('#tablaProgramasAsignaturas .kpi-total .kpi-value').text() || '0',
                                                    cargados: $('#tablaProgramasAsignaturas .kpi-cargados .kpi-value').text() || '0',
                                                    sinPdf: $('#tablaProgramasAsignaturas .kpi-sin-pdf .kpi-value').text() || '0',
                                                    aprobados: $('#tablaProgramasAsignaturas .kpi-aprobados .kpi-value').text() || '0',
                                                    revision: $('#tablaProgramasAsignaturas .kpi-revision .kpi-value').text() || '0',
                                                    devueltos: $('#tablaProgramasAsignaturas .kpi-devueltos .kpi-value').text() || '0',
                                                    retrasados: $('#tablaProgramasAsignaturas .kpi-retrasados .kpi-value').text() || '0',
                                                    avance: $('#tablaProgramasAsignaturas .progress-stat-val').first().text() || '0%'
                                                };
                                                personalizarPdfEjecutivo(doc, {
                                                    subtitulo: 'Carrera: ' + carrera + '  |  Año Académico: ' + anio,
                                                    emisor: emisor,
                                                    fecha: jsDate,
                                                    kpis: kpis,
                                                    chartDonaURI: window.trazaChartDonaURI || null,
                                                    chartBarrasURI: window.trazaChartBarrasURI || null,
                                                    esPorProfesor: false
                                                });
                                                var logoUnpa = 'data:image/png;base64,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';
                                                var logo = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAANUAAAC0CAYAAAAD6Gl8AAAICklEQVR42u3d6W8VVRzG8f4X/Be0CLJrIKAsCcEISBASMBoFFQ2o0IhREjEKghJUlmB8QUAliFG60EKBSyl0oa0FWrrZQhdkX1ruGwPN4/llimmgvfS2d5m59/skzxuByJw5n1nOTIeMDEIIIYQQQgghhBBCCCGEEEJIUlLfJRVdlfa1SlvqpLVV0munpfkhaVaRNPmwlHlIGp8nzTwqLTwpvVkqramUvjgv7WqUiq9LQd3+spvS7ibpqwtSttv25W7bXi2WZrttn+S2Pat326cfkeYelxa7X3u7TFpfI21vkA5clk657W+5H9wxIENM1W3pYJsH550yD8zIQ7GtTbqtF6XWrp4mP4+DjcG8kHewiOX2G0DDaOjs/7HfgSt3aNvDD2YyAwOcMzekPS3ekXRpiTQxP/Z4BtNF7oj+e5s/jt4d4Z7sDee9M08yxsI6Olda4CCvPit9785w+Z2SXSUwY32W5m7p8BXv7LDklHekHOmzzjnmTaBkjE+Dm7QfVsb+jBTLZvae3VaWe/vxUIdUexdscUtrODzi7C2p0MH59ZJ3hPvAHelecpdZo3L8O1H668snpOrbiZssG2v9jWkwneHuYVe4S8lNblt+c5eSFW4u2IE0ZSf85a6eYjsC203uj81P39Cdjd6N7UD92g3cumrviGU3ymPzgj0hBqodFDrD/2bGa7+ErklTC1Nz7B7vhHzv3tgWj2xxaaDaPXSkMbP9saPRm8t5bk7b3E742WNVxZMbaCtoA/0ZO0Knw04ebMe4+4u9rbE/4trZifHtvzV3Bh7vY1ef/P02xxOGypZW+/tLR0JVBap++3F17HacLYwwprFDZbWFrriD2lY/8F8aVEOrPQ8bzuXg393pc7mXaFTWn1vjDMuew4Aq9p1SIDUNYXm57p40KZ/xiycqW2CKK6pIS9agGl7trYVoVgd/uSSNy2Pc4o3K7n/jimokqOL+gNRW7562H+xZDuOVGFRWUAW8mYPYifYOImMFKnZsFAUVqEAFKlCBClSgAhWoQAUqUIEKVKACFahABSoKKgoqUIEKVKACFagoqCioQAUqUIEKVKACFahABSpQgQpUoAIVqEAFKlCBClSgAhWoQAUqUIEKVBRUFFSgAhWoQAUqUFFQUVCBClSgAhWoQAUqUIEKVKACFahABSpQgQpUoAIVqEAFKlCBClSgAhWoKKgoqEAFKlCBClSgoqCioAIVqEAFKlCBClSgAhWoQAUqUIEKVKACFahAxTiBih0LKlCBClSgAhWoKKgoqEAFKlCBClSgoqCioAIVqEAFKlCBClSgAhWoQAUqUIEKVKACFahARUFFQQUqUIEKVKACFQUVBRWoQAUqUIEKVKACFahABSpQgQpUoAIVqEAFKlCBClSgAhWoQAUqUIGKgoqCClSgAhWoQAUqCioKKlCBClSgAhWoQAUqUIEKVKACFahABSpQgQpUoAIVqEAFKlCBClSgAhUFFQUVqEAFKlCBClQUVBRUoAIVqEAFKlCBClSgAhWoQAUqUIEKVKACFagYJ1CxU0EFKlCBClSgAhUFFQUVqEAFKlCBClQUVBRUoAIVqEAFKlCBClSgAhWoQAUqUIEKVKACFagoqCioQAUqUIEKVKCioKKgAhWoQAUqUIGKggpUoAIVqEAFKlCBClSgAhWoQJUSqDJdnzsszTkmLTklLTwpzXCTelxe6qCakC8tdtv2foW0vkbaVi9trpM+/cv7b0tLpOlHQAWqKDutUPrETaKCK1LtXantfs/+wYxJe/jBzIv3pNwOaZWbgGNy/Y1qVI4HaOtFqeS61BoOj4hmDrR0PewOXZN2NHrgZhwFFah6a2eaFWXSnhapoSu2A5ffKb1xxj+oDNKKUumP9vhNEDsYbTgnzT0OqrRCZZcwX16QKm7FeaB6Y2e7TbXSs7nJQfVMjjfRMxIcO/sduCy9Wy6NzgVVyqGaXSRtcfcH5+4kfnL1jd2njM9LHKq1VVJn+OGyDB/EJu1HldEfXEDlI1S2mLDLXfM3dycXUn9ZVx1fVLaocvQf/21330tjO4Nlgcr/qOzS7lt382030hk+T/nNyDf4Q0X1Vql/MfWXn5qlWUWg8hUquwFffVYquxmsyfQotloYK1Tf1QdzDCyVt7yl/LF5oEoaqhfcWWlnY3AnUd/Y6mPWMFBNzJdKb6TGWFj+bJdePw2qhKFa7i5vTlxNnQnUd3yeL4geld0/NXal3nhYOsI92T80SFMLQRVzVJPckdiWpQf7MDaosZU6e2tjsKgWFQfj/jEWsYfNtriRCarhoXolJB1sS82jcKTYpc/Tfs97Fek3LhZ7e2X7EM9eaYvKHlZmV0UeAEIenb1WRnH2SjtUL7rLmd1NQCLRx97esPcQpxWC6v/nKqm48ECSk5MRzl4pjcoWHjamwcIDSe7Za+djZ6+UQ2Wxd7/SceGBJDfF16U1lZHnXWBREeLXgIoQUBECqiGhojRdP8QDKkr9hCqLAaZp1qx4o0rUD5RR6pfae4ZxRWXfemCgaTrV3kWN+0qJ/QwPg03T5dKvPhE/r2YfU5lSwIDT1K59tbfwSoIfE9mbwctKYvNFVkr99JHVb+p45uqb7GsN3iTa28oEIj7O5+eCh+qzGlARH8e+Oxg0VJu51CF+jn0qLGioSm6Aivg8C0LBATU/BCgSgNgXf2YH4M2TeSH//AMGhAwq9hnjyT58UG7fFszp4AxFCCGEEEIIIYQQQgghhBBCCCGEDJj/AByBAjGFi7gUAAAAAElFTkSuQmCC';
						doc['header']=(function() {
							return {
								columns: [
									{
										image: logo,
										width: 45
									},
									{
										alignment: 'center',
										fontSize: 13,
										text: [
                                                                                        { text: 'INFORME EJECUTIVO DE PROGRAMAS (TRAZA)\n', bold: true, color: '#1d262d' },
                                                                                        { text: 'Carrera: ', fontSize: 10 },
                                                                                        { text: carrera, bold: true, fontSize: 10 },
                                                                                        { text: '  |  Año: ', fontSize: 10 },
                                                                                        { text: anio, bold: true, fontSize: 10 }
                                                                                      ]
									},
                                                                        {
										image: logoUnpa,
										width: 28
									}
								],
								margin: [30, 20, 30, 10]
							}
						});
                                                
                                                doc.footer = function(page, pages) {
                                                  return {
                                                    margin: [5, 0, 10, 0],
                                                    height: 30,
                                                    columns: [
                                                    {
                                                       alignment: "center",
                                                       text: [
                                                         { text: page.toString(), italics: true },
                                                           " de ",
                                                         { text: pages.toString(), italics: true }
                                                       ]
                                                    }]
                                                  }
                                                }   
                                              }
                                        }
                                    ]
                                });
                              //alert(programas);
                              // Modificamos el titulo del modal titleProgCarrera
                              var disponibilidad = 'Disponibilidad de Programas de '+carrera+', '+anio;
                              $('#titleProgCarrera').text(disponibilidad);
                              // mostramos modal con el grafico de torta
                              //$('#myModal').modal('show');
                            })
                            .fail(function(){
                              alert('Hubo un error al cargar los Programas de Asignaturas.')
                            });
                   }

                   $('#carrera').change(function () {
                       var codCarrera = $('#carrera').val();
                       if (!codCarrera) return;

                       // Cargar planes de la carrera seleccionada
                       $.ajax({
                           type: 'POST',
                           url: '../lib/consultaAjax/revisarPrograma/planesDeCarrera.php',
                           data: {'codCarrera': codCarrera}
                       })
                       .done(function(optionsPlan){
                           $('#plan').html(optionsPlan).selectpicker('refresh');
                       });

                       // Cargar anios de la carrera seleccionada
                       $.ajax({
                           type: 'POST',
                           url: '../lib/consultaAjax/informeGerencial/cargaSelectAnios.php',
                           data: {'codCarrera': codCarrera}
                       })
                       .done(function(anios){
                           $('#anio').html(anios).selectpicker('refresh');
                           cargarInformeCarrera();
                       })
                       .fail(function(){
                           alert('Hubo un error al cargar los años.');
                       });
                   });

                   $('#plan').change(function () {
                       cargarInformeCarrera();
                   });

                   $('#anio').change(function () {
                       cargarInformeCarrera();
                   });
              });
    </script>
    
    <script>
        // PROGRAMAS SEGUN PROFESOR RESPONSABLE
            $(document).ready(function(){
                  $('#profesor').change(function () {
                    var idProfesor = $('#profesor').val();
                    //alert(codCarrera);
                    $.ajax({
                      type: 'POST',
                      url: '../lib/consultaAjax/informeGerencial/cargaAniosProf.php',
                      data: {'idProfesor': idProfesor}
                    })
                    .done(function(anios){
                       $('#anioProf').html(anios).selectpicker('refresh');
                    })
                    .fail(function(){
                      alert('Hubo un error al cargar los anios.')
                    });
                  });
                  
                  $('#anioProf').change(function () {
                      var anio = $('#anioProf').val();
                      if (anio != -1){ // value = -1 significa que la carrera no tiene planes con lo cual no se podra obtener los programas
                            var idProfesor = $('#profesor').val();
                            //alert(codCarrera+codPlan);
                            $.ajax({
                              type: 'POST',
                              url: '../lib/consultaAjax/informeGerencial/tablaProgramasPDFporProfesor.php',
                              data: {'idProfesor': idProfesor,
                                    'anio': anio}
                            })
                            .done(function(programas){
                              //$(".selectpicker").selectpicker(); 
                              $('#tablaProgramasAsignaturasProf').html(programas);
                              var profesor = $('select[name="profesor"] option:selected').text();
                              var nombreArchivo = "Informe Estado de Programas PDF del profesor "+profesor+" - año "+anio;
                              //fecha
                              var now = new Date();
                              var jsDate = now.getDate()+'/'+(now.getMonth()+1)+'/'+now.getFullYear();
                              //nombreusuarioEmisor
                              var emisor = '<?php echo $nombreUsuario; ?>';
                              var tituloExcel = 'Informe Gerencial - Sistema TRAZA | Profesor: '+profesor+'. Año: '+anio+' | Fecha: '+jsDate;
                              $('#tablaAsignaturasProf').DataTable({
                                    dom: 'Bfrtip',
                                    language: {
                                        url: '../lib/datatable/es-ar.json'
                                    },
                                    buttons: [
                                        {
                                            extend: 'excelHtml5',
                                            title: tituloExcel,
                                            text: 'Exportar Excel Detallado',
                                            className: 'btn-export-excel',
                                            filename: nombreArchivo,
                                            customize: function(xlsx) {
                                                var kpis = {
                                                    total: $('#tablaProgramasAsignaturasProf .kpi-total .kpi-value').text() || '0',
                                                    cargados: $('#tablaProgramasAsignaturasProf .kpi-cargados .kpi-value').text() || '0',
                                                    sinPdf: $('#tablaProgramasAsignaturasProf .kpi-sin-pdf .kpi-value').text() || '0',
                                                    aprobados: $('#tablaProgramasAsignaturasProf .kpi-aprobados .kpi-value').text() || '0',
                                                    revision: $('#tablaProgramasAsignaturasProf .kpi-revision .kpi-value').text() || '0',
                                                    devueltos: $('#tablaProgramasAsignaturasProf .kpi-devueltos .kpi-value').text() || '0',
                                                    retrasados: $('#tablaProgramasAsignaturasProf .kpi-retrasados .kpi-value').text() || '0',
                                                    avance: $('#tablaProgramasAsignaturasProf .progress-stat-val').first().text() || '0%'
                                                };
                                                personalizarExcelEjecutivo(xlsx, {
                                                    tituloReporte: 'INFORME EJECUTIVO POR PROFESOR (DRE DETALLADO) - SISTEMA TRAZA',
                                                    filtroInfo: 'Profesor Responsable: ' + profesor + '   |   Año Académico: ' + anio,
                                                    emisor: emisor,
                                                    fecha: jsDate,
                                                    kpis: kpis
                                                });
                                            }
                                        },
                                        {
                                            extend: 'pdfHtml5',
                                            title: nombreArchivo,
                                            text: 'Descargar PDF Ejecutivo (Con Gráficos)',
                                            className: 'btn-export-pdf',
                                            customize: function(doc) {
                                                var kpis = {
                                                    total: $('#tablaProgramasAsignaturasProf .kpi-total .kpi-value').text() || '0',
                                                    cargados: $('#tablaProgramasAsignaturasProf .kpi-cargados .kpi-value').text() || '0',
                                                    sinPdf: $('#tablaProgramasAsignaturasProf .kpi-sin-pdf .kpi-value').text() || '0',
                                                    aprobados: $('#tablaProgramasAsignaturasProf .kpi-aprobados .kpi-value').text() || '0',
                                                    revision: $('#tablaProgramasAsignaturasProf .kpi-revision .kpi-value').text() || '0',
                                                    devueltos: $('#tablaProgramasAsignaturasProf .kpi-devueltos .kpi-value').text() || '0',
                                                    retrasados: $('#tablaProgramasAsignaturasProf .kpi-retrasados .kpi-value').text() || '0',
                                                    avance: $('#tablaProgramasAsignaturasProf .progress-stat-val').first().text() || '0%'
                                                };
                                                personalizarPdfEjecutivo(doc, {
                                                    subtitulo: 'Profesor Responsable: ' + profesor + '  |  Año Académico: ' + anio,
                                                    emisor: emisor,
                                                    fecha: jsDate,
                                                    kpis: kpis,
                                                    chartDonaURI: window.trazaChartDonaProfURI || null,
                                                    chartBarrasURI: window.trazaChartBarrasProfURI || null,
                                                    esPorProfesor: true
                                                });
                                                var logoUnpa = 'data:image/png;base64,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';
                                                var logo = 'data:image/png;base64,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';
						doc['header']=(function() {
							return {
								columns: [
									{
										image: logo,
										width: 45
									},
									{
										alignment: 'center',
										fontSize: 13,
										text: [
                                                                                        { text: 'INFORME EJECUTIVO DE PROGRAMAS (TRAZA)\n', bold: true, color: '#1d262d' },
                                                                                        { text: 'Profesor: ', fontSize: 10 },
                                                                                        { text: profesor, bold: true, fontSize: 10 },
                                                                                        { text: '  |  Año: ', fontSize: 10 },
                                                                                        { text: anio, bold: true, fontSize: 10 }
                                                                                      ]
									},
                                                                        {
										image: logoUnpa,
										width: 28
									}
								],
								margin: [30, 20, 30, 10]
							}
						});
                                                
                                                doc.footer = function(page, pages) {
                                                  return {
                                                    margin: [5, 0, 10, 0],
                                                    height: 30,
                                                    columns: [
                                                    {
                                                       alignment: "center",
                                                       text: [
                                                         { text: page.toString(), italics: true },
                                                           " de ",
                                                         { text: pages.toString(), italics: true }
                                                       ]
                                                    }]
                                                  }
                                                }   
                                              }
                                        }
                                    ]
                                });
                              //alert(programas);
                              // Modificamos el titulo del modal titleProgProf
                              var disponibilidad = 'Disponibilidad de Programas del profesor '+profesor+' - '+anio;
                              $('#titleProgProf').text(disponibilidad);
                              
                            })
                            .fail(function(){
                              alert('Hubo un error al cargar los Programas de Asignaturas.')
                            });
                      }
                    
                  });
                  
                  // REPORTE HISTORIAL 5 AÑOS
                  function cargarReporteHistorial() {
                      var idEscuela = $('#escuelaHist').val() || 'todas';
                      var codCarrera = $('#carreraHist').val() || 'todas';
                      var idProfesor = $('#profesorHist').val() || 'todos';
                      var codPlan = $('#planHist').val() || 'todos';
                      
                      $('#tablaReporte5Anios').html('<div class="text-center py-4"><div class="spinner-border text-primary" role="status"><span class="sr-only">Cargando...</span></div><p class="mt-2 text-muted">Generando reporte histórico de los últimos 5 años...</p></div>');
                      
                      $.ajax({
                          type: 'POST',
                          url: '../lib/consultaAjax/informeGerencial/reporteHistorial5Anios.php',
                          data: {
                              'idEscuela': idEscuela,
                              'codCarrera': codCarrera,
                              'codPlan': codPlan,
                              'idProfesor': idProfesor
                          }
                      })
                      .done(function(reporteHtml) {
                          $('#tablaReporte5Anios').html(reporteHtml);
                          var escuelaTxt = $('#escuelaHist option:selected').text().trim();
                          var carreraTxt = $('#carreraHist option:selected').text().trim();
                          var profTxt = $('#profesorHist option:selected').text().trim();
                          var now = new Date();
                          var jsDate = now.getDate()+'/'+(now.getMonth()+1)+'/'+now.getFullYear();
                          var emisor = '<?php echo $nombreUsuario; ?>';

                          $('#tablaReporte5AniosTable').DataTable({
                              dom: 'Bfrtip',
                              pageLength: 25,
                              language: {
                                  url: '../lib/datatable/es-ar.json'
                              },
                              buttons: [
                                  {
                                      extend: 'excelHtml5',
                                      text: 'Exportar Excel Detallado (5 Años)',
                                      title: 'TRAZA_Reporte_5_Anios',
                                      className: 'btn-export-excel',
                                      customize: function(xlsx) {
                                          personalizarExcelEjecutivo(xlsx, {
                                              tituloReporte: 'MATRIZ HISTÓRICA DE PRESENTACIONES (ÚLTIMOS 5 AÑOS) - SISTEMA TRAZA',
                                              filtroInfo: 'Escuela: ' + escuelaTxt + '   |   Carrera: ' + carreraTxt + '   |   Profesor: ' + profTxt,
                                              emisor: emisor,
                                              fecha: jsDate,
                                              kpis: null
                                          });
                                      }
                                  },
                                  {
                                      extend: 'pdfHtml5',
                                      text: 'Descargar PDF Ejecutivo (5 Años)',
                                      title: 'TRAZA - Reporte Histórico de 5 Años de Presentaciones',
                                      orientation: 'landscape',
                                      pageSize: 'A4',
                                      className: 'btn-export-pdf',
                                      customize: function(doc) {
                                          personalizarPdfEjecutivo(doc, {
                                              subtitulo: 'Matriz Histórica 5 Años  |  Escuela: ' + escuelaTxt + '  |  Carrera: ' + carreraTxt + '  |  Profesor: ' + profTxt,
                                              emisor: emisor,
                                              fecha: jsDate,
                                              kpis: null,
                                              chartDonaURI: null,
                                              chartBarrasURI: null,
                                              esPorProfesor: false
                                          });
                                      }
                                  },
                                  {
                                      extend: 'print',
                                      text: 'Imprimir Reporte',
                                      title: 'TRAZA - Reporte de 5 Años de Presentaciones',
                                      className: 'btn-export-print'
                                  }
                              ]
                          });
                      })
                      .fail(function() {
                          $('#tablaReporte5Anios').html('<div class="alert alert-danger">Hubo un error al generar el reporte del historial de 5 años. Por favor, intente nuevamente.</div>');
                      });
                  }

                  $('#carreraHist').change(function() {
                      var codCarrera = $('#carreraHist').val();
                      if (codCarrera === 'todas') {
                          $('#planHist').html('<option value="todos">Todos los planes</option>').selectpicker('refresh');
                          cargarReporteHistorial();
                      } else {
                          $.ajax({
                              type: 'POST',
                              url: '../lib/consultaAjax/revisarPrograma/planesDeCarrera.php',
                              data: {'codCarrera': codCarrera}
                          })
                          .done(function(optionsPlan){
                              $('#planHist').html(optionsPlan).selectpicker('refresh');
                              cargarReporteHistorial();
                          });
                      }
                  });

                  $('#escuelaHist').change(cargarReporteHistorial);
                  $('#planHist').change(cargarReporteHistorial);
                  $('#profesorHist').change(cargarReporteHistorial);
                  
              });
    </script>
    <script>
        // arregla alineacion del grafico de torta en el modal
    $('#myModal1').on('show.bs.modal', function(e) {
        // se llama al metodo que agrega el grafico de torta despues de unos segundos de retraso, en el evento modal show
        setTimeout(
        function() 
        {
          drawChart();
        }, 200);

    })
    
    $('#myModal2').on('show.bs.modal', function(e) {
        // se llama al metodo que agrega el grafico de torta despues de unos segundos de retraso, en el evento modal show
        setTimeout(
        function() 
        {
          drawChart();
        }, 200);

    })
    </script>
    </body>
</html>


