<?php
require_once __DIR__ . '/../PHPMailer/PHPMailerAutoload.php';
require_once __DIR__ . '/constantesMail.php';
require_once __DIR__ . '/../Constantes.Class.php';
require_once __DIR__ . '/../../modeloSistema/BDConexionSistema.Class.php';
require_once __DIR__ . '/../../modeloSistema/Asignatura.Class.php';
require_once __DIR__ . '/../../modeloSistema/Profesor.Class.php';

class notificacionCircuitoTraza {

    /**
     * Normaliza una cadena o arreglo de destinatarios separando por comas o punto y coma.
     *
     * @param string|array $destinatario
     * @return array
     */
    public static function normalizarDestinatarios($destinatario): array {
        $lista = [];
        if (is_array($destinatario)) {
            foreach ($destinatario as $item) {
                $lista = array_merge($lista, self::normalizarDestinatarios($item));
            }
        } elseif (is_string($destinatario)) {
            foreach (preg_split('/[,;]+/', $destinatario) as $correo) {
                $correoLimpio = strtolower(trim($correo));
                if ($correoLimpio !== '' && filter_var($correoLimpio, FILTER_VALIDATE_EMAIL)) {
                    $lista[] = $correoLimpio;
                }
            }
        }
        return array_values(array_unique($lista));
    }

    /**
     * Obtiene todos los correos registrados para el rol de Vinculación Académica (Secretaría + Vinculación).
     * Combina los correos asociados al rol 11 en la tabla usuario con la constante MAIL_SA.
     *
     * @return string Lista de correos separados por coma.
     */
    public static function obtenerDestinatariosVA(): string {
        $correos = self::normalizarDestinatarios(defined('MAIL_SA') ? MAIL_SA : '');
        try {
            $conexion = BDConexionSistema::getInstancia();
            $sql = "SELECT u.email FROM usuario u 
                    JOIN usuario_rol ur ON u.id = ur.id_usuario 
                    WHERE ur.id_rol = 11";
            $res = $conexion->query($sql);
            if ($res && $res->num_rows > 0) {
                while ($row = $res->fetch_assoc()) {
                    $correos = array_merge($correos, self::normalizarDestinatarios($row['email'] ?? ''));
                }
            }
        } catch (Exception $e) {
            error_log("Error al obtener destinatarios de Vinculación Académica: " . $e->getMessage());
        }
        $correosUnicos = array_values(array_unique($correos));
        return implode(', ', $correosUnicos);
    }

    /**
     * Genera un botón de acción con estilos inline fieles a la identidad visual de TRAZA (UNPA-UARG),
     * garantizando compatibilidad completa con Gmail, Outlook y webmails.
     */
    private static function renderizarBotonHTML(string $url, string $texto): string {
        $urlSafe = htmlspecialchars($url, ENT_QUOTES, 'UTF-8');
        $textoSafe = htmlspecialchars($texto, ENT_QUOTES, 'UTF-8');
        return '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="width:100%; margin:24px 0 8px 0;">'
             . '<tr><td align="center">'
             . '<a href="' . $urlSafe . '" class="btn-traza" style="display:inline-block; background-color:#1d262d; color:#ffffff; padding:13px 28px; text-decoration:none; border-radius:7px; border-bottom:3px solid #9ab300; font-family:\'Roboto\', Arial, sans-serif; font-weight:700; font-size:15px; letter-spacing:0.2px;">'
             . $textoSafe
             . '</a>'
             . '</td></tr></table>';
    }

    /**
     * Envuelve un contenido HTML personalizado (ej. reportes o avisos de revista) en la tarjeta
     * full-width con la identidad oficial de TRAZA (UNPA-UARG).
     */
    private static function envolverEnPlantillaTraza(string $titulo, string $contenidoHTML): string {
        $tituloSafe = htmlspecialchars($titulo, ENT_QUOTES, 'UTF-8');
        return '<!DOCTYPE html><html lang="es"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"><title>' . $tituloSafe . '</title></head>'
             . '<body style="margin:0; padding:0; width:100%; background-color:#f2f2f2; font-family:\'Roboto\', -apple-system, BlinkMacSystemFont, \'Segoe UI\', Arial, sans-serif; color:#263238;">'
             . '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="width:100%; background-color:#f2f2f2;"><tr><td style="padding:12px;">'
             . '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="width:100%; max-width:100%; background-color:#ffffff; border:1px solid #dcdcdc; border-radius:10px; overflow:hidden;">'
             . '<tr><td style="background-color:#1d262d; background:linear-gradient(135deg, #1d262d 0%, #263238 100%); border-bottom:4px solid #9ab300; padding:22px 28px; text-align:left;">'
             . '<div style="margin:0; font-size:24px; font-weight:800; color:#ffffff; letter-spacing:0.8px; line-height:1.15;">TRAZA <span style="font-size:13px; font-weight:600; color:#cbd5e1; letter-spacing:0.4px; margin-left:6px;">UNPA-UARG</span></div>'
             . '<div style="margin-top:4px; font-size:12px; font-weight:500; color:#9ab300; letter-spacing:0.3px;">Sistema de Trazabilidad de Programas Anal&iacute;ticos</div>'
             . '</td></tr>'
             . '<tr><td style="padding:28px 28px 24px 28px; line-height:1.65; color:#263238; font-size:15px;">'
             . $contenidoHTML
             . '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="width:100%; margin-top:26px; border-top:1px solid #e2e8f0;"><tr><td style="padding-top:16px; font-size:14px; color:#546e7a;">Atentamente,<br><strong style="color:#1d262d;">Equipo de Gesti&oacute;n TRAZA</strong></td></tr></table>'
             . '</td></tr>'
             . '<tr><td style="background-color:#f4f7f9; border-top:1px solid #dcdcdc; padding:16px 28px; text-align:center; font-size:12px; color:#607d8b; line-height:1.5;">'
             . '<div style="font-weight:700; color:#1d262d; margin-bottom:4px;">TRAZA&copy; Servicio de Inform&aacute;tica y Telecomunicaciones (SIT) - UNPA UARG</div>'
             . '<div>Este es un correo autom&aacute;tico generado por el Sistema de Trazabilidad de Programas Anal&iacute;ticos &middot; Universidad Nacional de la Patagonia Austral (UNPA-UARG).</div>'
             . '</td></tr></table></td></tr></table></body></html>';
    }

    /**
     * Envía un correo electrónico unificado utilizando la plantilla base
     */
    private static function enviarCorreo($destinatario, $asunto, $saludo, $introduccion, $cuerpo, $idAsignatura, $anio, $botonHTML = "", $rutaAdjunto = "") {
        // Cargar información de la asignatura para el bloque destacado
        $asignatura = new Asignatura($idAsignatura);
        $nombreAsignatura = $asignatura->getNombre();

        $listaDestinatarios = self::normalizarDestinatarios($destinatario);
        $destinatariosTexto = !empty($listaDestinatarios) ? implode(', ', $listaDestinatarios) : (string) $destinatario;

        // En desarrollo/localhost evitamos el delay de conectarse a un SMTP externo que puede fallar,
        // a menos que se defina la constante FORZAR_ENVIO_MAIL como true en constantesMail.php
        // Además, si detectamos que la petición viene de Playwright, simulamos el envío siempre para no ralentizar los tests.
        $isPlaywright = isset($_SERVER['HTTP_X_PLAYWRIGHT_TEST']) || (isset($_SERVER['HTTP_USER_AGENT']) && strpos($_SERVER['HTTP_USER_AGENT'], 'Playwright') !== false);
        if ($isPlaywright || (defined('Constantes::SERVER') && strpos(Constantes::SERVER, 'localhost') !== false && (!defined('FORZAR_ENVIO_MAIL') || !FORZAR_ENVIO_MAIL))) {
            $infoAdjunto = (!empty($rutaAdjunto) && file_exists($rutaAdjunto)) ? " [Adjunto: " . basename($rutaAdjunto) . "]" : "";
            error_log("DESARROLLO: Simulación de correo enviado a {$destinatariosTexto} con asunto: '{$asunto}'{$infoAdjunto}");
            return true;
        }

        if (empty($listaDestinatarios)) {
            error_log("Advertencia: No se encontraron destinatarios válidos para enviar el asunto '{$asunto}'");
            return false;
        }

        // Candado de seguridad para entorno de pruebas: si MAIL_REDIRECT_ALL está definido en .env,
        // todo correo saliente se desvía exclusivamente a esa casilla sin enviar nunca a destinatarios reales.
        $bannerPruebasHTML = '';
        if (class_exists('Env')) {
            Env::cargar();
            $redirectAll = trim((string) Env::get('MAIL_REDIRECT_ALL', ''));
            if ($redirectAll !== '') {
                $destinatariosOriginales = implode(', ', $listaDestinatarios);
                $listaRedirigida = self::normalizarDestinatarios($redirectAll);
                if (!empty($listaRedirigida)) {
                    $listaDestinatarios = $listaRedirigida;
                    $asunto = "[PRUEBA] " . $asunto;
                    $bannerPruebasHTML = '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="width:100%; table-layout:fixed; margin:0 0 16px 0; background-color:#fffbeb; border:1px solid #fde68a; border-left:4px solid #d97706; border-radius:0 6px 6px 0;">'
                                       . '<tr><td style="padding:10px 12px; font-size:12.5px; color:#92400e; line-height:1.45; word-break:break-word; overflow-wrap:anywhere;">'
                                       . '<strong>[MODO PRUEBAS]</strong> Destinatario original previsto: ' . htmlspecialchars($destinatariosOriginales, ENT_QUOTES, 'UTF-8')
                                       . '</td></tr></table>';
                }
            }
        }

        $mail = new PHPMailer;
        $mail->CharSet = 'UTF-8';
        $mail->Encoding = 'base64';
        $mail->isSMTP();
        $mail->Host = 'smtp.gmail.com';
        $mail->SMTPAuth = true;
        $mail->Username = MAIL_SISTEMA;
        $mail->Password = CONTRASENA_SISTEMA;
        $mail->SMTPSecure = 'tls';
        $mail->Port = 587;
        $mail->Timeout = 10; // Timeout de conexión de 10 segundos
        $mail->FromName = "Sistema TRAZA";
        foreach ($listaDestinatarios as $correoDestino) {
            $mail->addAddress($correoDestino);
        }

        // Adjuntar archivo PDF si se indicó y existe en disco
        if (!empty($rutaAdjunto) && file_exists($rutaAdjunto)) {
            $mail->addAttachment($rutaAdjunto, basename($rutaAdjunto));
        }
        
        // Cargar plantilla base
        $templatePath = __DIR__ . '/plantillaMail/mail_circuito_base.html';
        if (!file_exists($templatePath)) {
            error_log("Error: Plantilla de correo base no encontrada en: " . $templatePath);
            return false;
        }
        
        $message = file_get_contents($templatePath);
        
        // Reemplazar placeholders en la plantilla
        $message = str_replace('{{subject}}', htmlspecialchars($asunto, ENT_QUOTES, 'UTF-8'), $message);
        $message = str_replace('{{bannerPruebas}}', $bannerPruebasHTML, $message);
        $message = str_replace('{{saludo}}', htmlspecialchars($saludo, ENT_QUOTES, 'UTF-8'), $message);
        $message = str_replace('{{introduccion}}', nl2br(htmlspecialchars($introduccion, ENT_QUOTES, 'UTF-8')), $message);
        $message = str_replace('{{codAsignatura}}', htmlspecialchars((string) $idAsignatura, ENT_QUOTES, 'UTF-8'), $message);
        $message = str_replace('{{nombreAsignatura}}', htmlspecialchars((string) $nombreAsignatura, ENT_QUOTES, 'UTF-8'), $message);
        $message = str_replace('{{anio}}', htmlspecialchars((string) $anio, ENT_QUOTES, 'UTF-8'), $message);
        $message = str_replace('{{cuerpo}}', nl2br(htmlspecialchars($cuerpo, ENT_QUOTES, 'UTF-8')), $message);
        $message = str_replace('{{botonHTML}}', $botonHTML, $message);
        
        $mail->isHTML(true);
        $mail->Subject = $asunto;
        $mail->msgHTML($message);
        
        if (!$mail->send()) {
            // Fallback a la función mail() local de PHP por si falla SMTP de Gmail
            $mail->isMail();
            if (!$mail->send()) {
                error_log("Error al enviar correo a {$destinatariosTexto}: " . $mail->ErrorInfo);
                return false;
            }
        }
        return true;
    }

    /**
     * M11.1 - Profesor envía -> Notificar al Director de la Escuela correspondiente a la asignatura (Rol 12)
     */
    public static function notificarEnvioAEscuela($idAsignatura, $anio) {
        $conexion = BDConexionSistema::getInstancia();
        $idAsigEsc = $conexion->real_escape_string($idAsignatura);

        // 1. Obtener Escuela de la asignatura
        $idEscuela = null;
        $nombreEscuela = '';
        $resAsig = $conexion->query("SELECT a.idEscuela, e.nombre AS nombreEscuela FROM asignatura a LEFT JOIN escuela e ON a.idEscuela = e.id WHERE a.id = '{$idAsigEsc}' LIMIT 1");
        if ($resAsig && $resAsig->num_rows > 0) {
            $rowAsig = $resAsig->fetch_assoc();
            $idEscuela = !empty($rowAsig['idEscuela']) ? intval($rowAsig['idEscuela']) : null;
            $nombreEscuela = $rowAsig['nombreEscuela'] ?? '';
        }

        // 2. Buscar correos del Director de esa Escuela específica (con fallback retrocompatible si no existe asignación)
        $correosEscuela = [];
        $tieneColEscuela = ($resCol = @$conexion->query("SHOW COLUMNS FROM usuario LIKE 'idEscuela'")) && $resCol->num_rows > 0;
        if ($tieneColEscuela && $idEscuela !== null) {
            $stmtEsc = $conexion->prepare("SELECT u.email FROM usuario u JOIN usuario_rol ur ON u.id = ur.id_usuario WHERE ur.id_rol = 12 AND u.idEscuela = ?");
            if ($stmtEsc) {
                $stmtEsc->bind_param("i", $idEscuela);
                $stmtEsc->execute();
                $resEsc = $stmtEsc->get_result();
                while ($resEsc && $r = $resEsc->fetch_assoc()) {
                    $correosEscuela = array_merge($correosEscuela, self::normalizarDestinatarios($r['email'] ?? ''));
                }
                $stmtEsc->close();
            }
        }
        if (empty($correosEscuela)) {
            $sqlFallback = "SELECT u.email FROM usuario u JOIN usuario_rol ur ON u.id = ur.id_usuario WHERE ur.id_rol = 12 LIMIT 1";
            $res = $conexion->query($sqlFallback);
            if ($res && $res->num_rows > 0) {
                $row = $res->fetch_assoc();
                $correosEscuela = self::normalizarDestinatarios($row['email'] ?? '');
            }
        }

        if (!empty($correosEscuela)) {
            $emailEscuela = implode(', ', array_values(array_unique($correosEscuela)));
            $asunto = "TRAZA: Nuevo programa analítico pendiente de revisión";
            $saludo = $nombreEscuela !== '' ? "Estimado/a Director/a de la Escuela de {$nombreEscuela}," : "Estimado/a Director/a de Escuela,";
            $introduccion = "Le informamos que un Profesor ha subido y enviado a revisión el programa analítico de una asignatura perteneciente a su Escuela.";
            $cuerpo = "Por favor, ingrese al sistema para revisar el documento y adjuntar la versión firmada si corresponde.";
            $botonHTML = self::renderizarBotonHTML(Constantes::HOME_SISTEMA, 'Ir a Bandeja de Revisión');
            
            return self::enviarCorreo($emailEscuela, $asunto, $saludo, $introduccion, $cuerpo, $idAsignatura, $anio, $botonHTML);
        }
        return false;
    }

    /**
     * M11.2 - Escuela aprueba o Depto aprueba -> Notificar a VA (Rol 11)
     */
    public static function notificarEnvioAVA($idAsignatura, $anio, $origen = "Escuela") {
        $asunto = "TRAZA: Programa analítico recibido para revisión de VA";
        $saludo = "Estimado/a Revisor/a de Vinculación Académica,";
        $introduccion = "El programa analítico ha avanzado en el circuito y ya se encuentra disponible en su bandeja de entrada.";
        $cuerpo = "El circuito avanzó desde el rol: {$origen}. Por favor, ingrese al sistema para acreditar el contenido o realizar la firma definitiva según corresponda.";
        $botonHTML = self::renderizarBotonHTML(Constantes::HOME_SISTEMA, 'Ir al Sistema TRAZA');
        
        return self::enviarCorreo(self::obtenerDestinatariosVA(), $asunto, $saludo, $introduccion, $cuerpo, $idAsignatura, $anio, $botonHTML);
    }

    /**
     * M11.3 - VA aprueba -> Notificar a Departamento (Según depto de la materia)
     */
    public static function notificarEnvioADepto($idAsignatura, $anio) {
        $conexion = BDConexionSistema::getInstancia();
        $sql = "SELECT idDepartamento FROM asignatura WHERE id = '" . $conexion->real_escape_string($idAsignatura) . "'";
        $res = $conexion->query($sql);
        if ($res && $res->num_rows > 0) {
            $row = $res->fetch_assoc();
            $idDepto = $row['idDepartamento'];
            
            $idDeptoNorm = in_array((string) $idDepto, ['1', '6', '7', '8', '11'], true) ? 1 : 2;
            $nombreDepto = ($idDeptoNorm === 1) ? "Ciencias Exactas y Naturales" : "Ciencias Sociales";

            // Buscar dinámicamente Director de Departamento en BD (rol 10 + idDepartamento) con fallback a constantes .env
            $correosDepto = [];
            $tieneColDepto = ($resCol = @$conexion->query("SHOW COLUMNS FROM usuario LIKE 'idDepartamento'")) && $resCol->num_rows > 0;
            if ($tieneColDepto) {
                $stmtDep = $conexion->prepare("SELECT u.email FROM usuario u JOIN usuario_rol ur ON u.id = ur.id_usuario WHERE ur.id_rol = 10 AND u.idDepartamento = ?");
                if ($stmtDep) {
                    $stmtDep->bind_param("i", $idDeptoNorm);
                    $stmtDep->execute();
                    $resDep = $stmtDep->get_result();
                    while ($resDep && $r = $resDep->fetch_assoc()) {
                        $correosDepto = array_merge($correosDepto, self::normalizarDestinatarios($r['email'] ?? ''));
                    }
                    $stmtDep->close();
                }
            }
            if (empty($correosDepto)) {
                $emailConst = ($idDeptoNorm === 1) ? (defined('MAIL_DEPTO_CNE') ? MAIL_DEPTO_CNE : '') : (defined('MAIL_DEPTO_CS') ? MAIL_DEPTO_CS : '');
                $correosDepto = self::normalizarDestinatarios($emailConst);
            }
            $emailDepto = implode(', ', array_values(array_unique($correosDepto)));
            
            if (!empty($emailDepto)) {
                $asunto = "TRAZA: Programa analítico pendiente de revisión de nómina";
                $saludo = "Estimado/a Director/a del Departamento de {$nombreDepto},";
                $introduccion = "Vinculación Académica ha acreditado el programa analítico y lo ha derivado a su departamento para la revisión de la nómina docente.";
                $cuerpo = "Por favor, acceda al sistema para validar la nómina y firmar el documento.";
                $botonHTML = self::renderizarBotonHTML(Constantes::HOME_SISTEMA, 'Revisar Programa');
                
                return self::enviarCorreo($emailDepto, $asunto, $saludo, $introduccion, $cuerpo, $idAsignatura, $anio, $botonHTML);
            }
        }
        return false;
    }

    /**
     * Obtiene los correos institucionales de cierre de circuito:
     * Secretaría Académica / Vinculación Académica (todos los correos del rol 11),
     * Educación a Distancia UARG / Rectorado (rfarias@unpa.edu.ar) y Biblioteca UARG (biblioteca@uarg.unpa.edu.ar).
     *
     * @return string Lista de correos separados por coma.
     */
    public static function obtenerDestinatariosFinales(): string {
        $correos = [];
        $correosVA = self::obtenerDestinatariosVA();
        $mailEdDistancia = defined('MAIL_EDUCACION_DISTANCIA') && MAIL_EDUCACION_DISTANCIA !== '' ? MAIL_EDUCACION_DISTANCIA : 'rfarias@unpa.edu.ar';
        $mailBiblioteca = defined('MAIL_BIBLIOTECA') && MAIL_BIBLIOTECA !== '' ? MAIL_BIBLIOTECA : 'biblioteca@uarg.unpa.edu.ar';

        $correos = array_merge($correos, self::normalizarDestinatarios($correosVA));
        $correos = array_merge($correos, self::normalizarDestinatarios($mailEdDistancia));
        $correos = array_merge($correos, self::normalizarDestinatarios($mailBiblioteca));
        return implode(', ', array_values(array_unique($correos)));
    }

    /**
     * M11.4 - VA firma final -> Notificar a Profesor (Aprobación final con PDF adjunto y link público de descarga)
     * y enviar el programa aprobado a Secretaría Académica / Vinculación Académica,
     * Educación a Distancia UARG / Rectorado (rfarias@unpa.edu.ar) y Biblioteca (biblioteca@uarg.unpa.edu.ar).
     */
    public static function notificarAprobacionFinal($idAsignatura, $anio, $emailDocente, $idProgramaPDF) {
        $asunto = "TRAZA: ¡Su programa analítico ha sido aprobado definitivamente!";
        $saludo = "Estimado/a Profesor/a,";
        $introduccion = "Nos complace informarle que el circuito de revisión para su asignatura ha concluido exitosamente. El programa analítico ha recibido la aprobación definitiva de Vinculación Académica.";
        $cuerpo = "Se adjunta el PDF final firmado. También puede descargarlo directamente mediante el siguiente botón o desde su panel en el sistema.";
        
        // Obtener ruta física del PDF aprobado si existe para adjuntarlo
        $rutaFisicaPDF = "";
        if ($idProgramaPDF > 0) {
            require_once __DIR__ . '/../../modeloSistema/ProgramaPDFDetalle.Class.php';
            $progDetalle = new ProgramaPDFDetalle($idProgramaPDF);
            if ($progDetalle->getId() && !empty($progDetalle->getRutaArchivo())) {
                $posibleRuta = realpath(__DIR__ . '/../../archivos/programas/' . basename($progDetalle->getRutaArchivo()));
                if ($posibleRuta && file_exists($posibleRuta)) {
                    $rutaFisicaPDF = $posibleRuta;
                }
            }
        }

        // Link de descarga directa pública (habilitada para programas con aprobación definitiva, sin requerir login)
        $downloadUrl = Constantes::APPURL . "/vista/programa.descargarPDF.php?id=" . intval($idProgramaPDF) . "&tipo=pdf";
        $botonHTML = self::renderizarBotonHTML($downloadUrl, 'Descargar Programa Aprobado (PDF)');
        
        $envioDocente = true;
        if (!empty($emailDocente)) {
            $envioDocente = self::enviarCorreo($emailDocente, $asunto, $saludo, $introduccion, $cuerpo, $idAsignatura, $anio, $botonHTML, $rutaFisicaPDF);
        }

        // Enviar el programa aprobado a Secretaría Académica / VA, Educación a Distancia UARG / Rectorado y Biblioteca
        $destinatariosAreas = self::obtenerDestinatariosFinales();
        $asuntoAreas = "TRAZA: Programa analítico aprobado disponible ({$idAsignatura} - Año {$anio})";
        $saludoAreas = "Estimados/as referentes de Secretaría Académica / Vinculación Académica, Educación a Distancia (UARG / Rectorado) y Biblioteca,";
        $introduccionAreas = "Le informamos que el programa analítico de la asignatura indicada ha completado el circuito de revisión y cuenta con la aprobación y firma definitiva.";
        $cuerpoAreas = "Se adjunta el documento PDF aprobado del programa analítico. Además, puede descargarlo en cualquier momento sin necesidad de iniciar sesión mediante el botón inferior o consultarlo desde la portada pública de TRAZA.";
        $envioAreas = self::enviarCorreo($destinatariosAreas, $asuntoAreas, $saludoAreas, $introduccionAreas, $cuerpoAreas, $idAsignatura, $anio, $botonHTML, $rutaFisicaPDF);

        return $envioDocente && $envioAreas;
    }

    /**
     * M11.5 - Escuela o VA desaprueba -> Notificar a Profesor (Con comentario de desaprobación)
     */
    public static function notificarDesaprobacion($idAsignatura, $anio, $emailDocente, $comentario) {
        $asunto = "TRAZA: Su programa analítico requiere correcciones";
        $saludo = "Estimado/a Profesor/a,";
        $introduccion = "Le informamos que se han registrado observaciones en el programa analítico presentado.";
        $cuerpo = "Motivo de la devolución:\n\"" . $comentario . "\"\n\nPor favor, realice las correcciones indicadas y vuelva a subir el archivo corregido a través del sistema.";
        $botonHTML = self::renderizarBotonHTML(Constantes::HOME_SISTEMA, 'Ir a Mis Asignaturas');
        
        return self::enviarCorreo($emailDocente, $asunto, $saludo, $introduccion, $cuerpo, $idAsignatura, $anio, $botonHTML);
    }

    /**
     * Notificar comentario u observaciones al Profesor de forma flexible
     */
    public static function notificarComentarioDocente($idAsignatura, $anio, $emailDocente, $revisor, $estado, $comentario, $puedeReentregar) {
        $asunto = "TRAZA: Comentario / Observación registrada en su programa";
        $saludo = "Estimado/a Profesor/a,";
        
        $estadoTexto = "";
        if ($estado == 'aprobar') {
            $estadoTexto = "El programa analítico ha sido Aprobado por la etapa: {$revisor}.";
        } elseif ($estado == 'desaprobar') {
            $estadoTexto = "El programa analítico ha sido Desaprobado/Devuelto por la etapa: {$revisor}.";
        } else {
            if ($puedeReentregar) {
                $estadoTexto = "Se han registrado observaciones en su programa analítico por parte de la etapa: {$revisor}, sin aprobarlo ni desaprobarlo, y se habilitó la recarga para que pueda subir una nueva versión corregida.";
            } else {
                $estadoTexto = "Se han registrado observaciones en su programa analítico por parte de la etapa: {$revisor}. El estado general del circuito se mantiene sin cambios.";
            }
        }
        
        $reentregaTexto = "";
        if ($puedeReentregar) {
            $reentregaTexto = "\n\nSe ha habilitado la opción para que pueda volver a cargar/corregir el archivo desde su panel de control.";
        }
        
        $introduccion = $estadoTexto . $reentregaTexto;
        $cuerpo = "Detalle del comentario:\n\n\"" . $comentario . "\"";
        $botonHTML = self::renderizarBotonHTML(Constantes::HOME_SISTEMA, 'Ir a Mis Asignaturas');
        
        return self::enviarCorreo($emailDocente, $asunto, $saludo, $introduccion, $cuerpo, $idAsignatura, $anio, $botonHTML);
    }

    /**
     * M11.6 - Depto desaprueba -> Notificar a VA como intermediario (Con comentario de Depto)
     */
    public static function notificarDesaprobacionDepto($idAsignatura, $anio, $comentario) {
        $asunto = "TRAZA: Departamento ha devuelto un programa con observaciones";
        $saludo = "Estimado/a Revisor/a de Vinculación Académica,";
        $introduccion = "El Director del Departamento ha rechazado/desaprobado un programa analítico en revisión.";
        $cuerpo = "Observaciones del Departamento:\n\"" . $comentario . "\"\n\nPor favor, actúe como intermediario para comunicar estas observaciones al Profesor responsable fuera del sistema.";
        $botonHTML = self::renderizarBotonHTML(Constantes::HOME_SISTEMA, 'Ver en Monitoreo');
        
        return self::enviarCorreo(self::obtenerDestinatariosVA(), $asunto, $saludo, $introduccion, $cuerpo, $idAsignatura, $anio, $botonHTML);
    }

    /**
     * M11.7 - VA presiona "Enviar aviso" -> Revisor actual + Profesor
     */
    public static function notificarAvisoManual($idAsignatura, $anio, $emailDocente, $emailRevisor, $rolRevisor) {
        $asunto = "TRAZA: Recordatorio de revisión de programa analítico pendiente";
        $saludo = "Estimado/a colega,";
        $introduccion = "Se ha enviado un recordatorio de retraso para el programa analítico indicado.";
        
        if (!empty($emailRevisor)) {
            // Notificar al Revisor
            $cuerpoRevisor = "El programa analítico de la asignatura se encuentra actualmente en su bandeja como: {$rolRevisor}. Agradecemos su revisión a la brevedad.";
            $botonHTML = self::renderizarBotonHTML(Constantes::HOME_SISTEMA, 'Ingresar a TRAZA');
            self::enviarCorreo($emailRevisor, $asunto, $saludo, $introduccion, $cuerpoRevisor, $idAsignatura, $anio, $botonHTML);
        }
        
        if (!empty($emailDocente)) {
            // Notificar al Profesor
            $cuerpoProf = "Le recordamos que el programa analítico de su asignatura se encuentra en proceso de revisión en el sistema. Recibirá novedades cuando cambie de estado.";
            self::enviarCorreo($emailDocente, $asunto, $saludo, $introduccion, $cuerpoProf, $idAsignatura, $anio);
        }
        
        return true;
    }

    /**
     * M11.8 - Cron: Retraso automático (15 días) -> Solo a VA
     */
    public static function notificarAvisoAutomatico($programasRetrasados) {
        $listaDestinatarios = self::normalizarDestinatarios(self::obtenerDestinatariosVA());
        $asunto = "TRAZA: Reporte diario de programas analíticos retrasados";
        if (empty($listaDestinatarios)) {
            return false;
        }
        
        $mail = new PHPMailer;
        $mail->CharSet = 'UTF-8';
        $mail->Encoding = 'base64';
        $mail->isSMTP();
        $mail->Host = 'smtp.gmail.com';
        $mail->SMTPAuth = true;
        $mail->Username = MAIL_SISTEMA;
        $mail->Password = CONTRASENA_SISTEMA;
        $mail->SMTPSecure = 'tls';
        $mail->Port = 587;
        $mail->FromName = "Sistema TRAZA";
        foreach ($listaDestinatarios as $correoDestino) {
            $mail->addAddress($correoDestino);
        }
        
        $cuerpo = "<p style='margin:0 0 14px 0; font-weight:600; color:#1d262d;'>Estimado/a Revisor/a de Vinculaci&oacute;n Acad&eacute;mica,</p>";
        $cuerpo .= "<p style='margin:0 0 18px 0; color:#37474f;'>El sistema ha detectado los siguientes programas anal&iacute;ticos activos en revisi&oacute;n sin movimientos durante los &uacute;ltimos 15 d&iacute;as:</p>";
        $cuerpo .= "<table width='100%' cellpadding='10' cellspacing='0' border='0' style='width:100%; border-collapse:collapse; border:1px solid #d5dce0; font-size:14px; margin-bottom:20px;'>";
        $cuerpo .= "<tr style='background-color:#263238; color:#ffffff; border-bottom:3px solid #9ab300; font-weight:700;'><td style='padding:10px;'>C&oacute;digo</td><td style='padding:10px;'>Asignatura</td><td style='padding:10px;'>Estado</td><td style='padding:10px;'>D&iacute;as inactivo</td></tr>";
        
        foreach ($programasRetrasados as $p) {
            $cuerpo .= "<tr style='border-bottom:1px solid #e2e8f0;'><td style='padding:10px; font-weight:700; color:#1d262d;'>" . htmlspecialchars((string) $p['idAsignatura'], ENT_QUOTES, 'UTF-8') . "</td><td style='padding:10px;'>" . htmlspecialchars((string) $p['nombreAsignatura'], ENT_QUOTES, 'UTF-8') . "</td><td style='padding:10px;'>" . htmlspecialchars((string) $p['estado'], ENT_QUOTES, 'UTF-8') . "</td><td style='padding:10px;'>" . htmlspecialchars((string) $p['dias'], ENT_QUOTES, 'UTF-8') . "</td></tr>";
        }
        
        $cuerpo .= "</table>";
        $cuerpo .= "<p style='margin:0 0 18px 0; color:#37474f;'>Por favor, ingrese al Panel de Monitoreo para tomar las acciones correspondientes (ej.: enviar avisos manuales).</p>";
        $cuerpo .= self::renderizarBotonHTML(Constantes::APPURL . '/vista/monitoreo.circuito.php', 'Ver Panel de Monitoreo');
        
        $mail->isHTML(true);
        $mail->Subject = $asunto;
        $mail->Body = self::envolverEnPlantillaTraza($asunto, $cuerpo);
        
        if (!$mail->send()) {
            error_log("Error al enviar aviso automático de retraso a VA: " . $mail->ErrorInfo);
            return false;
        }
        return true;
    }

    /**
     * M11.9 - VA activa/desactiva vacancia -> Notificar a VA (Confirmación)
     */
    public static function notificarVacanciaCambio($vacanciaActiva) {
        $destinatario = self::obtenerDestinatariosVA();
        $asunto = "TRAZA: Cambio en el estado de Vacancia de Escuela";
        $saludo = "Estimado/a Revisor/a de Vinculación Académica,";
        
        $estado = ($vacanciaActiva == '1') ? "ACTIVADO" : "DESACTIVADO";
        $introduccion = "Se ha registrado un cambio en el modo Vacancia de Escuela del sistema.";
        
        $cuerpo = "El modo Vacancia de Escuela ha sido: {$estado} por un Administrador o miembro de Vinculación Académica.\n\n";
        if ($vacanciaActiva == '1') {
            $cuerpo .= "A partir de este momento, todos los nuevos programas analíticos subidos por profesores saltearán el paso de Escuela y pasarán directamente a su bandeja de Vinculación Académica. Los programas que se encontraban en bandeja de Escuela han sido redirigidos automáticamente.";
        } else {
            $cuerpo .= "El circuito vuelve a su flujo estándar de 5 pasos, requiriendo la firma de la Escuela correspondiente antes de llegar a Vinculación Académica.";
        }
        
        $botonHTML = self::renderizarBotonHTML(Constantes::APPURL . '/vista/monitoreo.circuito.php', 'Ver Panel de Monitoreo');
        
        // Usamos una materia genérica o ficticia para cumplir la firma de enviarCorreo
        return self::enviarCorreo($destinatario, $asunto, $saludo, $introduccion, $cuerpo, "SISTEMA", date("Y"), $botonHTML);
    }

    /**
     * M11.10 - VA habilita re-presentación -> Notificar a Profesor
     */
    public static function notificarReentregaHabilitada($idAsignatura, $anio, $emailDocente) {
        $asunto = "TRAZA: Se habilitó una nueva entrega excepcional para su asignatura";
        $saludo = "Estimado/a Profesor/a,";
        $introduccion = "Vinculación Académica ha habilitado una entrega excepcional para su programa analítico.";
        $cuerpo = "Se ha restablecido el registro del año actual. A partir de este momento, puede volver a subir y enviar a revisión un nuevo archivo PDF firmado o borrador para su asignatura.";
        $botonHTML = self::renderizarBotonHTML(Constantes::HOME_SISTEMA, 'Acceder al Sistema');
        
        return self::enviarCorreo($emailDocente, $asunto, $saludo, $introduccion, $cuerpo, $idAsignatura, $anio, $botonHTML);
    }

    /**
     * Notifica al Profesor cuando Vinculación Académica actualiza su situación de revista
     * (alta o baja como responsable de una asignatura).
     *
     * @param string $idAsignatura Código de asignatura
     * @param string $emailDocente Correo del docente afectado
     * @param string $nombreDocente Nombre completo del docente (opcional)
     * @param string $tipoCambio 'alta' o 'baja'
     */
    public static function notificarCambioSituacionRevista($idAsignatura, $emailDocente, $nombreDocente = '', $tipoCambio = 'alta') {
        if (empty($emailDocente)) {
            return false;
        }
        $anio = date('Y');
        $saludo = !empty($nombreDocente) ? "Estimado/a {$nombreDocente}," : "Estimado/a Profesor/a,";

        if ($tipoCambio === 'baja') {
            $asunto = "TRAZA: Actualización de situación de revista - Baja de asignatura";
            $introduccion = "Le informamos que Vinculación Académica ha procesado la modificación de situación de revista y usted ha sido desvinculado/a como profesor/a responsable de la asignatura indicada.";
            $cuerpo = "Esta asignatura ya no figurará en su panel de «Mis Asignaturas». Si considera que se trata de un error o necesita realizar otra modificación, puede comunicarse con Vinculación Académica.";
            $botonHTML = self::renderizarBotonHTML(Constantes::HOME_SISTEMA, 'Ingresar a TRAZA');
        } else {
            $asunto = "TRAZA: Actualización de situación de revista - Asignatura asignada";
            $introduccion = "Le informamos que Vinculación Académica ha procesado la modificación de situación de revista y usted ha sido asignado/a como profesor/a responsable de la asignatura indicada.";
            $cuerpo = "Ya puede visualizar esta asignatura en su panel de «Mis Asignaturas» para consultar su estado o cargar el programa analítico correspondiente.";
            $botonHTML = self::renderizarBotonHTML(Constantes::APPURL . '/vista/asignaturasDeProfesor.php', 'Ir a Mis Asignaturas');
        }

        return self::enviarCorreo($emailDocente, $asunto, $saludo, $introduccion, $cuerpo, $idAsignatura, $anio, $botonHTML);
    }

    /**
     * Notifica a Vinculación Académica una solicitud de modificación de situación de revista
     */
    public static function notificarModificacionRevista($profesorNombre, $profesorEmail, $tipo, $detalleAsignatura, $comentario) {
        $listaDestinatarios = self::normalizarDestinatarios(self::obtenerDestinatariosVA());
        $destinatario = implode(', ', $listaDestinatarios);
        $asunto = "TRAZA: Solicitud de modificacion de situacion de revista";
        
        // Simulación en desarrollo
        $isPlaywright = isset($_SERVER['HTTP_X_PLAYWRIGHT_TEST']) || (isset($_SERVER['HTTP_USER_AGENT']) && strpos($_SERVER['HTTP_USER_AGENT'], 'Playwright') !== false);
        if ($isPlaywright || (defined('Constantes::SERVER') && strpos(Constantes::SERVER, 'localhost') !== false && (!defined('FORZAR_ENVIO_MAIL') || !FORZAR_ENVIO_MAIL))) {
            error_log("DESARROLLO: Simulación de correo enviado a {$destinatario} con asunto: '{$asunto}'");
            return true;
        }

        if (empty($listaDestinatarios)) {
            return false;
        }

        $mail = new PHPMailer;
        $mail->CharSet = 'UTF-8';
        $mail->Encoding = 'base64';
        $mail->isSMTP();
        $mail->Host = 'smtp.gmail.com';
        $mail->SMTPAuth = true;
        $mail->Username = MAIL_SISTEMA;
        $mail->Password = CONTRASENA_SISTEMA;
        $mail->SMTPSecure = 'tls';
        $mail->Port = 587;
        $mail->Timeout = 10;
        $mail->FromName = "Sistema TRAZA";
        foreach ($listaDestinatarios as $correoDestino) {
            $mail->addAddress($correoDestino);
        }
        
        $tipoTexto = ($tipo === 'eliminar' ? 'Eliminarse de una materia' : 'Agregar a una materia nueva');
        $cuerpo = "<p style='margin:0 0 14px 0; font-weight:600; color:#1d262d;'>Estimado/a Revisor/a de Vinculaci&oacute;n Acad&eacute;mica,</p>";
        $cuerpo .= "<p style='margin:0 0 18px 0; color:#37474f;'>El profesor <strong style='color:#1d262d;'>" . htmlspecialchars($profesorNombre, ENT_QUOTES, 'UTF-8') . "</strong> (" . htmlspecialchars($profesorEmail, ENT_QUOTES, 'UTF-8') . ") ha enviado una solicitud de modificaci&oacute;n de situaci&oacute;n de revista.</p>";
        $cuerpo .= "<table role='presentation' width='100%' cellpadding='0' cellspacing='0' border='0' style='width:100%; margin:0 0 20px 0; background-color:#f4f7f9; border:1px solid #d5dce0; border-left:4px solid #9ab300; border-radius:0 8px 8px 0;'><tr><td style='padding:16px 20px; font-size:14.5px;'>";
        $cuerpo .= "<div style='font-size:12px; font-weight:700; color:#1d262d; text-transform:uppercase; letter-spacing:0.7px; margin-bottom:8px;'>Detalle de la Solicitud</div>";
        $cuerpo .= "<div style='margin-bottom:6px;'><strong style='color:#546e7a;'>Tipo de modificaci&oacute;n:</strong> <span style='color:#1d262d; font-weight:600;'>" . $tipoTexto . "</span></div>";
        $cuerpo .= "<div><strong style='color:#546e7a;'>Materia detallada:</strong> <span style='color:#1d262d; font-weight:600;'>" . htmlspecialchars($detalleAsignatura, ENT_QUOTES, 'UTF-8') . "</span></div>";
        if (!empty($comentario)) {
            $cuerpo .= "<div style='margin-top:10px; padding-top:10px; border-top:1px solid #d5dce0;'><strong style='color:#546e7a;'>Comentarios/Observaciones:</strong><br><span style='color:#263238;'>" . nl2br(htmlspecialchars($comentario, ENT_QUOTES, 'UTF-8')) . "</span></div>";
        }
        $cuerpo .= "</td></tr></table>";
        $cuerpo .= "<p style='margin:0 0 18px 0; color:#37474f;'>Por favor, ingrese al sistema para realizar la reasignaci&oacute;n correspondiente.</p>";
        $cuerpo .= self::renderizarBotonHTML(Constantes::APPURL . '/vista/asignaturas.profesores.php', 'Ver Panel de Profesores Responsables');
        
        $mail->isHTML(true);
        $mail->Subject = $asunto;
        $mail->Body = self::envolverEnPlantillaTraza($asunto, $cuerpo);
        
        if (!$mail->send()) {
            $mail->isMail();
            if (!$mail->send()) {
                error_log("Error al enviar notificación de revista a VA: " . $mail->ErrorInfo);
                return false;
            }
        }
        return true;
    }
}
?>
