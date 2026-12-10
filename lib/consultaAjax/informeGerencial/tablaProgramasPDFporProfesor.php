<?php
include_once '../../ControlAcceso.Class.php';
ControlAcceso::verificaLogin();
ControlAcceso::requierePermiso(PermisosSistema::PERMISO_GENERAR_INFORME_GERENCIAL);
include_once '../../../modeloSistema/BDConexionSistema.Class.php';
include_once '../../../lib/PlazoHelper.Class.php';

$print = ''; // valor a devolver
if (isset($_POST['idProfesor']) && isset($_POST['anio'])){
    $idProfesor = $_POST['idProfesor'];
    $anio = $_POST['anio'];
    
    $conexion = BDConexionSistema::getInstancia();
    
    // Consulta optimizada para traer las asignaturas de planes actuales del profesor y el estado en el circuito
    $condPlanVigente = PlazoHelper::sqlCondicionAsignaturaPlanVigente('a');
    $sqlAsignaturas = "
        SELECT DISTINCT ca.idCarrera, a.id as idAsignatura, a.nombre as nombreAsignatura,
               ppd.id as idProgramaPDF, ppd.ruta_archivo, ppd.en_revision, ppd.aprobado_escuela,
               ppd.aprobado_va, ppd.aprobado_depto, ppd.aprobado_va_firma, ppd.fue_desaprobado,
               ppd.comentario_desaprobacion, ppd.fecha_ultimo_movimiento_circuito, ppd.fecha_carga
        FROM profesor p 
        INNER JOIN asignatura_responsable ar ON p.id = ar.idProfesor
        INNER JOIN asignatura a ON ar.idAsignatura = a.id
        INNER JOIN carrera_asignatura ca ON a.id = ca.idAsignatura AND ca.activo = 1
        LEFT JOIN programa_pdf_detalle ppd ON a.id = ppd.id_asignatura AND ppd.anio = {$anio}
        WHERE p.id = '{$idProfesor}'
          AND {$condPlanVigente}
        ORDER BY a.nombre ASC
    ";
    
    $datos = $conexion->query($sqlAsignaturas);
    
    if ($datos && $datos->num_rows > 0) {
        $totalAsignaturas = 0;
        $cantConPdf = 0;
        $cantSinPdf = 0;
        $cantAprobados = 0;
        $cantEnRevision = 0;
        $cantDevueltos = 0;
        $cantRetrasados = 0;
        $cantBorrador = 0;
        
        // Etapas de revisión
        $etapaEscuela = 0;
        $etapaVaAcred = 0;
        $etapaDepto = 0;
        $etapaVaFirma = 0;
        
        // Colecciones para Alertas
        $alertasRetrasados = array();
        $alertasSinPrograma = array();
        $alertasDevueltos = array();
        
        // Filas para la tabla final
        $tablaFilasHtml = '';
        
        while ($fila = $datos->fetch_assoc()) {
            $totalAsignaturas++;
            $idAsignatura = $fila['idAsignatura'];
            $nombreAsignatura = $fila['nombreAsignatura'];
            $codCarrera = $fila['idCarrera'];
            $codPlan = $codCarrera; // Mantenemos la variable por compatibilidad del arreglo de alertas
            
            $tienePdf = !is_null($fila['idProgramaPDF']);
            $estadoVisual = "Sin programa";
            $disponibilidad = "No";
            
            if ($tienePdf) {
                $cantConPdf++;
                
                // Determinar estado actual según la máquina de estados de TRAZA
                if ($fila['fue_desaprobado'] == 1) {
                    $estadoVisual = "Devuelto al Profesor";
                    $cantDevueltos++;
                    $alertasDevueltos[] = array(
                        'codigo' => $idAsignatura,
                        'nombre' => $nombreAsignatura,
                        'plan' => $codPlan,
                        'comentario' => $fila['comentario_desaprobacion']
                    );
                } elseif ($fila['en_revision'] == 0) {
                    if ($fila['aprobado_va_firma'] == 1) {
                        $estadoVisual = "Aprobado";
                        $cantAprobados++;
                        $disponibilidad = "Sí";
                    } else {
                        $estadoVisual = "Borrador";
                        $cantBorrador++;
                    }
                } else { // en_revision = 1
                    $cantEnRevision++;
                    
                    if (is_null($fila['aprobado_escuela'])) {
                        $estadoVisual = "Pendiente de revisión de Escuela";
                        $etapaEscuela++;
                    } elseif (is_null($fila['aprobado_va'])) {
                        $estadoVisual = "Pendiente de revisión VA";
                        $etapaVaAcred++;
                    } elseif (is_null($fila['aprobado_depto'])) {
                        $estadoVisual = "Pendiente de revisión de Departamento";
                        $etapaDepto++;
                    } elseif (is_null($fila['aprobado_va_firma'])) {
                        $estadoVisual = "Pendiente de firma final VA";
                        $etapaVaFirma++;
                    }
                    
                    // Validar retraso (+15 días sin movimiento)
                    $fechaMov = $fila['fecha_ultimo_movimiento_circuito'] ?? $fila['fecha_carga'] ?? null;
                    if ($fechaMov) {
                        $diff = time() - strtotime($fechaMov);
                        $dias = floor($diff / (60 * 60 * 24));
                        if ($dias >= 15) {
                            $cantRetrasados++;
                            $alertasRetrasados[] = array(
                                'codigo' => $idAsignatura,
                                'nombre' => $nombreAsignatura,
                                'plan' => $codPlan,
                                'dias' => $dias,
                                'estado' => $estadoVisual
                            );
                        }
                    }
                }
            } else {
                // 2. Verificar PDF Legacy + Aprobación en tabla programa (Compatibilidad hacia atrás)
                $estaAprobadoLegacy = false;
                $sqlLegacy = "SELECT id FROM programa WHERE idAsignatura = '{$idAsignatura}' AND anio = {$anio} AND aprobadoVa = 1 AND aprobadoDepto = 1";
                $resLegacy = $conexion->query($sqlLegacy);
                if ($resLegacy && $resLegacy->num_rows > 0) {
                    $estaAprobadoLegacy = true;
                }
                
                if ($estaAprobadoLegacy) {
                    $cantConPdf++;
                    $cantAprobados++;
                    $estadoVisual = "Aprobado (Legacy)";
                    $disponibilidad = "Sí";
                } else {
                    $cantSinPdf++;
                    $estadoVisual = "Falta programa";
                    $alertasSinPrograma[] = array(
                        'codigo' => $idAsignatura,
                        'nombre' => $nombreAsignatura,
                        'plan' => $codPlan
                    );
                }
            }
            
            // Formatear badges
            $badgeDisponibilidad = ($disponibilidad == "Sí") 
                ? '<span class="badge badge-success px-2 py-1"><span class="oi oi-circle-check"></span> Sí</span>' 
                : '<span class="badge badge-secondary px-2 py-1"><span class="oi oi-circle-x"></span> No</span>';
            
            $badgeEstado = "";
            switch ($estadoVisual) {
                case 'Aprobado':
                case 'Aprobado (Legacy)':
                    $badgeEstado = '<span class="badge badge-success">Aprobado</span>';
                    break;
                case 'Devuelto al Profesor':
                    $badgeEstado = '<span class="badge badge-warning text-dark">Devuelto</span>';
                    break;
                case 'Borrador':
                    $badgeEstado = '<span class="badge badge-light border">Borrador</span>';
                    break;
                case 'Falta programa':
                case 'Sin programa':
                    $badgeEstado = '<span class="badge badge-danger">Falta PDF</span>';
                    break;
                default:
                    $badgeEstado = '<span class="badge badge-info">' . $estadoVisual . '</span>';
                    break;
            }
            
            // Construir fila de tabla
            $tablaFilasHtml .= '<tr>';
            $tablaFilasHtml .= '<td>' . htmlspecialchars($codCarrera) . '</td>';
            $tablaFilasHtml .= '<td>' . htmlspecialchars($idAsignatura) . '</td>';
            $tablaFilasHtml .= '<td><strong>' . htmlspecialchars($nombreAsignatura) . '</strong></td>';
            $tablaFilasHtml .= '<td class="text-center">' . $badgeDisponibilidad . '</td>';
            $tablaFilasHtml .= '<td>' . $badgeEstado . '</td>';
            $tablaFilasHtml .= '</tr>';
        }
        
        // Calcular porcentajes del dashboard ejecutivo
        $porcentajeAvance = $totalAsignaturas > 0 ? round(($cantAprobados / $totalAsignaturas) * 100) : 0;
        $porcentajeCarga = $totalAsignaturas > 0 ? round(($cantConPdf / $totalAsignaturas) * 100) : 0;
        $porcentajeSinPdf = $totalAsignaturas > 0 ? round(($cantSinPdf / $totalAsignaturas) * 100) : 0;
        
        // ----------------- MAQUETACIÓN HTML DEL DASHBOARD -----------------
        
        $print .= '<div class="dashboard-container">';
        
        // 1. Tarjetas KPI Ejecutivas (Grilla 4x2 amplia con títulos completos visibles)
        $print .= '
            <div class="kpi-grid">
                <!-- Total Asignaturas -->
                <div class="kpi-card kpi-total">
                    <div class="kpi-top">
                        <span class="kpi-title">Total de Asignaturas</span>
                        <div class="kpi-icon-wrapper"><i data-lucide="layers"></i></div>
                    </div>
                    <div class="kpi-bottom">
                        <span class="kpi-value">' . $totalAsignaturas . '</span>
                        <span class="kpi-sub">100% del padr&oacute;n</span>
                    </div>
                </div>
                <!-- Aprobados (Verde) -->
                <div class="kpi-card kpi-aprobados">
                    <div class="kpi-top">
                        <span class="kpi-title">Programas Aprobados</span>
                        <div class="kpi-icon-wrapper"><i data-lucide="trending-up"></i></div>
                    </div>
                    <div class="kpi-bottom">
                        <span class="kpi-value">' . $cantAprobados . '</span>
                        <span class="kpi-sub">' . $porcentajeAvance . '% aprobaci&oacute;n vigente</span>
                    </div>
                </div>
                <!-- Sin PDF / Faltantes (Rosa/Rojo) -->
                <div class="kpi-card kpi-sin-pdf">
                    <div class="kpi-top">
                        <span class="kpi-title">Sin PDF (Faltantes)</span>
                        <div class="kpi-icon-wrapper"><i data-lucide="trending-down"></i></div>
                    </div>
                    <div class="kpi-bottom">
                        <span class="kpi-value">' . $cantSinPdf . '</span>
                        <span class="kpi-sub">' . $porcentajeSinPdf . '% pendiente de carga</span>
                    </div>
                </div>
                <!-- Con PDF Cargado (Cian/Azul) -->
                <div class="kpi-card kpi-cargados">
                    <div class="kpi-top">
                        <span class="kpi-title">Con PDF Cargado</span>
                        <div class="kpi-icon-wrapper"><i data-lucide="file-check-2"></i></div>
                    </div>
                    <div class="kpi-bottom">
                        <span class="kpi-value">' . $cantConPdf . '</span>
                        <span class="kpi-sub">' . $porcentajeCarga . '% con archivo PDF</span>
                    </div>
                </div>
                <!-- En Revisión (Azul) -->
                <div class="kpi-card kpi-revision">
                    <div class="kpi-top">
                        <span class="kpi-title">En Revisi&oacute;n Activa</span>
                        <div class="kpi-icon-wrapper"><i data-lucide="refresh-cw"></i></div>
                    </div>
                    <div class="kpi-bottom">
                        <span class="kpi-value">' . $cantEnRevision . '</span>
                        <span class="kpi-sub">En circuito de evaluaci&oacute;n</span>
                    </div>
                </div>
                <!-- Devueltos (Amarillo/Ámbar) -->
                <div class="kpi-card kpi-devueltos">
                    <div class="kpi-top">
                        <span class="kpi-title">Devueltos al Docente</span>
                        <div class="kpi-icon-wrapper"><i data-lucide="corner-up-left"></i></div>
                    </div>
                    <div class="kpi-bottom">
                        <span class="kpi-value">' . $cantDevueltos . '</span>
                        <span class="kpi-sub">Con observaciones</span>
                    </div>
                </div>
                <!-- Retrasados (Rojo Alerta) -->
                <div class="kpi-card kpi-retrasados">
                    <div class="kpi-top">
                        <span class="kpi-title">En Atraso (+15 D&iacute;as)</span>
                        <div class="kpi-icon-wrapper"><i data-lucide="clock"></i></div>
                    </div>
                    <div class="kpi-bottom">
                        <span class="kpi-value">' . $cantRetrasados . '</span>
                        <span class="kpi-sub">Demora mayor a 15 d&iacute;as</span>
                    </div>
                </div>
                <!-- Cobertura Global (Institucional UNPA) -->
                <div class="kpi-card kpi-cobertura">
                    <div class="kpi-top">
                        <span class="kpi-title">Avance de Aprobaci&oacute;n</span>
                        <div class="kpi-icon-wrapper"><i data-lucide="award"></i></div>
                    </div>
                    <div class="kpi-bottom">
                        <span class="kpi-value">' . $porcentajeAvance . '%</span>
                        <span class="kpi-sub">' . $cantAprobados . ' de ' . $totalAsignaturas . ' vigentes</span>
                    </div>
                </div>
            </div>
        ';
        
        // 2. Fila de Gráficos (Visibles directamente)
        $print .= '
            <div class="charts-row">
                <!-- Gráfico de Dona: Distribución de Estados -->
                <div class="chart-col">
                    <div class="chart-title"><i data-lucide="pie-chart"></i> Distribución General por Estado</div>
                    <div id="chartDonaEstadosProf" style="width: 100%; height: 260px;"></div>
                </div>
                <!-- Gráfico de Barras: Etapas del Circuito -->
                <div class="chart-col">
                    <div class="chart-title"><i data-lucide="bar-chart-3"></i> Programas en Revisión por Etapa</div>
                    <div id="chartBarrasEtapasProf" style="width: 100%; height: 260px;"></div>
                </div>
                <!-- Tarjeta de Avance General -->
                <div class="chart-col">
                    <div class="chart-title"><i data-lucide="percent"></i> Progreso General del Docente</div>
                    <div class="progress-container">
                        <div class="progress-stat">
                            <span class="font-weight-bold text-secondary">Aprobación</span>
                            <span class="progress-stat-val">' . $porcentajeAvance . '%</span>
                        </div>
                        <div class="progress-bar-premium">
                            <div class="progress-bar-fill" style="width: ' . $porcentajeAvance . '%"></div>
                        </div>
                        <div class="progress-details">
                            <span>Aprobados: <strong>' . $cantAprobados . '</strong></span>
                            <span>Total Materias: <strong>' . $totalAsignaturas . '</strong></span>
                        </div>
                    </div>
                </div>
            </div>
        ';
        
        // 3. Fila de Alertas Visuales
        $alertasHtml = '';
        
        // Alerta: Programas Retrasados
        if (count($alertasRetrasados) > 0) {
            $alertasHtml .= '
                <div class="alert-card alert-danger-premium">
                    <div class="alert-card-header">
                        <i data-lucide="alert-triangle"></i> Programas Retrasados (+15 días en revisión)
                    </div>
                    <div class="alert-card-body">
                        <ul class="alert-list">';
            foreach ($alertasRetrasados as $a) {
                $alertasHtml .= '
                            <li class="alert-item">
                                <div class="alert-item-header">
                                    <span>Plan ' . htmlspecialchars($a['plan']) . ' | ' . htmlspecialchars($a['codigo']) . ' - ' . htmlspecialchars($a['nombre']) . '</span>
                                    <span class="badge badge-danger">' . $a['dias'] . ' días</span>
                                </div>
                                <span class="alert-item-desc">Estado: ' . $a['estado'] . '</span>
                            </li>';
            }
            $alertasHtml .= '
                        </ul>
                    </div>
                </div>
            ';
        }
        
        // Alerta: Programas Devueltos
        if (count($alertasDevueltos) > 0) {
            $alertasHtml .= '
                <div class="alert-card alert-warning-premium">
                    <div class="alert-card-header">
                        <i data-lucide="corner-up-left"></i> Programas Devueltos al Profesor (Requieren Corrección)
                    </div>
                    <div class="alert-card-body">
                        <ul class="alert-list">';
            foreach ($alertasDevueltos as $a) {
                $alertasHtml .= '
                            <li class="alert-item">
                                <div class="alert-item-header">
                                    <span>Plan ' . htmlspecialchars($a['plan']) . ' | ' . htmlspecialchars($a['codigo']) . ' - ' . htmlspecialchars($a['nombre']) . '</span>
                                </div>
                                <span class="alert-item-desc mt-1 text-dark"><strong>Motivo:</strong> "' . htmlspecialchars($a['comentario'] ?? '') . '"</span>
                            </li>';
            }
            $alertasHtml .= '
                        </ul>
                    </div>
                </div>
            ';
        }
        
        // Alerta: Asignaturas sin programa
        if (count($alertasSinPrograma) > 0) {
            $alertasHtml .= '
                <div class="alert-card alert-info-premium">
                    <div class="alert-card-header">
                        <i data-lucide="file-warning"></i> Asignaturas sin Programa analítico cargado
                    </div>
                    <div class="alert-card-body">
                        <ul class="alert-list">';
            foreach ($alertasSinPrograma as $a) {
                $alertasHtml .= '
                            <li class="alert-item">
                                <div class="alert-item-header">
                                    <span>Carrera ' . htmlspecialchars($a['plan']) . ' | ' . htmlspecialchars($a['codigo']) . ' - ' . htmlspecialchars($a['nombre']) . '</span>
                                </div>
                            </li>';
            }
            $alertasHtml .= '
                        </ul>
                    </div>
                </div>
            ';
        }
        
        if (!empty($alertasHtml)) {
            $print .= '<h4 class="mb-3 font-weight-bold text-dark"><i data-lucide="bell" style="vertical-align: middle; margin-right: 0.5rem; width:20px; height:20px;"></i> Alertas del Circuito</h4>';
            $print .= '<div class="alerts-row">' . $alertasHtml . '</div>';
        }
        
        // 4. Tabla de detalles inferior
        $print .= '
            <h4 class="mt-4 mb-3 font-weight-bold text-dark"><i data-lucide="list" style="vertical-align: middle; margin-right: 0.5rem; width:20px; height:20px;"></i> Detalle de Asignaturas</h4>
            <div class="table-responsive table-premium">
                <table class="table table-hover table-striped mb-0" id="tablaAsignaturasProf">
                    <thead>
                        <tr>
                            <th>Carrera</th>
                            <th>C&oacute;digo Asignatura</th>
                            <th>Asignatura</th>
                            <th class="text-center">PDF Disponible</th>
                            <th>Estado Resumen</th>
                        </tr>
                    </thead>
                    <tbody>
                        ' . $tablaFilasHtml . '
                    </tbody>
                </table>
            </div>
        ';
        
        $print .= '</div>'; // Fin dashboard-container
        
    } else {
        $print = '<div class="alert alert-warning" role="alert">
                    La/s asignatura/s del profesor no se encuentran vinculadas a planes.
                  </div>';
    }
    
    // --- INICIO LOGGING ---
    include_once '../../../modeloSistema/LogInforme.Class.php';
    if (session_status() == PHP_SESSION_NONE) {
        session_start();
    }
    
    $idUsuarioLog = 0;
    $emailUsuarioLog = 'Desconocido';
    if (isset($_SESSION['usuario'])) {
        $idUsuarioLog = $_SESSION['usuario']->id;
        $emailUsuarioLog = $_SESSION['usuario']->email;
    }
    
    if (isset($idProfesor) && isset($anio)) {
        $type = "Reporte Profesor Dashboard (Profesor ID: {$idProfesor}, Año: {$anio})";
        LogInforme::guardarLog($idUsuarioLog, $emailUsuarioLog, $type, $print);
    }
    // --- FIN LOGGING ---
    
    echo $print;
} else {
    echo '<div class="alert alert-warning" role="alert">Faltan datos.</div>';
}
?>

<script type="text/javascript">
if (typeof google !== 'undefined' && google.charts) {
    google.charts.load('current', {'packages':['corechart', 'bar']});
    google.charts.setOnLoadCallback(drawDashboardChartsProf);
}

function drawDashboardChartsProf() {
    window.trazaChartDonaProfURI = null;
    window.trazaChartBarrasProfURI = null;

    // 1. Gráfico de Dona: Distribución de Estados
    var dataDonaProf = google.visualization.arrayToDataTable([
        ['Estado', 'Cantidad'],
        ['Sin PDF / Faltante', <?php echo isset($cantSinPdf) ? $cantSinPdf : 0; ?>],
        ['Borrador', <?php echo isset($cantBorrador) ? $cantBorrador : 0; ?>],
        ['En revisión', <?php echo isset($cantEnRevision) ? $cantEnRevision : 0; ?>],
        ['Devuelto al Profesor', <?php echo isset($cantDevueltos) ? $cantDevueltos : 0; ?>],
        ['Aprobado', <?php echo isset($cantAprobados) ? $cantAprobados : 0; ?>]
    ]);
    
    var optionsDonaProf = {
        pieHole: 0.48,
        chartArea: { left: '5%', top: '8%', width: '90%', height: '84%' },
        colors: ['#fb7185', '#94a3b8', '#0284c7', '#f59e0b', '#10b981'],
        legend: { 
            position: 'right', 
            textStyle: { fontName: 'Roboto', fontSize: 12, color: '#334155', bold: true } 
        },
        pieSliceText: 'percentage',
        pieSliceTextStyle: { fontName: 'Roboto', fontSize: 12, bold: true, color: '#ffffff' },
        tooltip: { textStyle: { fontName: 'Roboto', fontSize: 12 } },
        backgroundColor: '#ffffff'
    };
    
    var chartDonaProf = new google.visualization.PieChart(document.getElementById('chartDonaEstadosProf'));
    if (document.getElementById('chartDonaEstadosProf')) {
        chartDonaProf.draw(dataDonaProf, optionsDonaProf);
    }
    
    // 2. Gráfico de Barras: Etapas del Circuito y Comparativa
    var dataBarrasProf = google.visualization.arrayToDataTable([
        ['Etapa', 'Programas', { role: 'style' }, { role: 'annotation' }],
        ['Aprobados', <?php echo isset($cantAprobados) ? $cantAprobados : 0; ?>, '#10b981', '<?php echo isset($cantAprobados) ? $cantAprobados : 0; ?>'],
        ['Escuela', <?php echo isset($etapaEscuela) ? $etapaEscuela : 0; ?>, '#0284c7', '<?php echo isset($etapaEscuela) ? $etapaEscuela : 0; ?>'],
        ['VA Acred.', <?php echo isset($etapaVaAcred) ? $etapaVaAcred : 0; ?>, '#06b6d4', '<?php echo isset($etapaVaAcred) ? $etapaVaAcred : 0; ?>'],
        ['Depto.', <?php echo isset($etapaDepto) ? $etapaDepto : 0; ?>, '#6366f1', '<?php echo isset($etapaDepto) ? $etapaDepto : 0; ?>'],
        ['VA Firma', <?php echo isset($etapaVaFirma) ? $etapaVaFirma : 0; ?>, '#f59e0b', '<?php echo isset($etapaVaFirma) ? $etapaVaFirma : 0; ?>'],
        ['Sin PDF', <?php echo isset($cantSinPdf) ? $cantSinPdf : 0; ?>, '#fb7185', '<?php echo isset($cantSinPdf) ? $cantSinPdf : 0; ?>']
    ]);
    
    var optionsBarrasProf = {
        chartArea: { left: '10%', top: '12%', width: '85%', height: '72%' },
        legend: { position: 'none' },
        annotations: {
            alwaysOutside: false,
            textStyle: { fontName: 'Roboto', fontSize: 11, bold: true, color: '#1e293b' }
        },
        hAxis: {
            textStyle: { fontName: 'Roboto', fontSize: 11, color: '#334155', bold: true }
        },
        vAxis: {
            minValue: 0,
            format: '#',
            textStyle: { fontName: 'Roboto', fontSize: 11, color: '#64748b' },
            gridlines: { color: '#e2e8f0' }
        },
        backgroundColor: '#ffffff'
    };
    
    var chartBarrasProf = new google.visualization.ColumnChart(document.getElementById('chartBarrasEtapasProf'));
    if (document.getElementById('chartBarrasEtapasProf')) {
        chartBarrasProf.draw(dataBarrasProf, optionsBarrasProf);
    }

    // 3. Renderizado Off-Screen en Alta Definición (1200x780 px ~ 350 DPI) exclusivo para exportación PDF nítida
    try {
        var hdHostProf = document.getElementById('trazaHdChartsProfHost');
        if (!hdHostProf) {
            hdHostProf = document.createElement('div');
            hdHostProf.id = 'trazaHdChartsProfHost';
            hdHostProf.style.cssText = 'position:fixed;left:-9999px;top:-9999px;width:1200px;height:780px;overflow:hidden;pointer-events:none;z-index:-1;';
            document.body.appendChild(hdHostProf);
        }
        hdHostProf.innerHTML = '<div id="hdDonaProf" style="width:1200px;height:780px;"></div><div id="hdBarrasProf" style="width:1200px;height:780px;"></div>';

        var optionsDonaProfHD = {
            width: 1200,
            height: 780,
            pieHole: 0.48,
            chartArea: { left: '4%', top: '8%', width: '92%', height: '84%' },
            colors: ['#fb7185', '#94a3b8', '#0284c7', '#f59e0b', '#10b981'],
            legend: {
                position: 'right',
                alignment: 'center',
                textStyle: { fontName: 'Roboto', fontSize: 28, color: '#1e293b', bold: true }
            },
            pieSliceText: 'percentage',
            pieSliceTextStyle: { fontName: 'Roboto', fontSize: 30, bold: true, color: '#ffffff' },
            backgroundColor: '#ffffff'
        };

        var chartDonaProfHD = new google.visualization.PieChart(document.getElementById('hdDonaProf'));
        google.visualization.events.addListener(chartDonaProfHD, 'ready', function () {
            try { window.trazaChartDonaProfURI = chartDonaProfHD.getImageURI(); } catch(e) {}
        });
        chartDonaProfHD.draw(dataDonaProf, optionsDonaProfHD);

        var optionsBarrasProfHD = {
            width: 1200,
            height: 780,
            chartArea: { left: '10%', top: '12%', width: '86%', height: '72%' },
            legend: { position: 'none' },
            annotations: {
                alwaysOutside: false,
                textStyle: { fontName: 'Roboto', fontSize: 28, bold: true, color: '#1e293b' }
            },
            hAxis: {
                textStyle: { fontName: 'Roboto', fontSize: 26, color: '#1e293b', bold: true }
            },
            vAxis: {
                minValue: 0,
                format: '#',
                textStyle: { fontName: 'Roboto', fontSize: 26, color: '#475569' },
                gridlines: { color: '#cbd5e1', count: 5 }
            },
            backgroundColor: '#ffffff'
        };

        var chartBarrasProfHD = new google.visualization.ColumnChart(document.getElementById('hdBarrasProf'));
        google.visualization.events.addListener(chartBarrasProfHD, 'ready', function () {
            try { window.trazaChartBarrasProfURI = chartBarrasProfHD.getImageURI(); } catch(e) {}
        });
        chartBarrasProfHD.draw(dataBarrasProf, optionsBarrasProfHD);
    } catch (errHDProf) {}
    
    // Hacer responsivo
    function resizeHandlerProf() {
        if (document.getElementById('chartDonaEstadosProf')) chartDonaProf.draw(dataDonaProf, optionsDonaProf);
        if (document.getElementById('chartBarrasEtapasProf')) chartBarrasProf.draw(dataBarrasProf, optionsBarrasProf);
    }
    window.removeEventListener('resize', resizeHandlerProf);
    window.addEventListener('resize', resizeHandlerProf, false);
}

// Inicializar iconos de Lucide
if (typeof lucide !== 'undefined') {
    lucide.createIcons();
}
</script>
