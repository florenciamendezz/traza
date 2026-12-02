<?php
/**
 * Adaptador de carga de PHPMailer (Composer PHPMailer 6.9+ con alias retrocompatible).
 * Mantiene compatibilidad total con las llamadas legacy `new PHPMailer` y `new SMTP`.
 */

$composerAutoload = __DIR__ . '/../../vendor/autoload.php';
if (file_exists($composerAutoload)) {
    require_once $composerAutoload;
    if (!class_exists('PHPMailer', false) && class_exists(\PHPMailer\PHPMailer\PHPMailer::class)) {
        /**
         * Subclase retrocompatible de PHPMailer 6.9+ con candado global de seguridad
         * MAIL_REDIRECT_ALL: cuando está definido en .env, impide a nivel de transporte
         * que cualquier módulo del sistema envíe correos a destinatarios reales.
         */
        class PHPMailer extends \PHPMailer\PHPMailer\PHPMailer
        {
            public function send()
            {
                $envClassFile = __DIR__ . '/../Env.Class.php';
                if (!class_exists('Env', false) && file_exists($envClassFile)) {
                    require_once $envClassFile;
                }
                if (class_exists('Env', false)) {
                    Env::cargar();
                    $redirectAll = trim((string) Env::get('MAIL_REDIRECT_ALL', ''));
                    if ($redirectAll !== '') {
                        $destOriginales = [];
                        foreach (array_merge($this->getToAddresses(), $this->getCcAddresses(), $this->getBccAddresses()) as $pair) {
                            if (!empty($pair[0])) {
                                $destOriginales[] = strtolower(trim($pair[0]));
                            }
                        }
                        $destOriginales = array_values(array_unique($destOriginales));

                        $destRedirigidos = [];
                        foreach (preg_split('/[,;]+/', $redirectAll) as $c) {
                            $cLimpio = strtolower(trim($c));
                            if ($cLimpio !== '' && filter_var($cLimpio, FILTER_VALIDATE_EMAIL)) {
                                $destRedirigidos[] = $cLimpio;
                            }
                        }
                        $destRedirigidos = array_values(array_unique($destRedirigidos));

                        if (!empty($destRedirigidos)) {
                            $this->clearAllRecipients();
                            foreach ($destRedirigidos as $correoSeguro) {
                                $this->addAddress($correoSeguro);
                            }
                            if (stripos((string) $this->Subject, '[PRUEBA]') === false) {
                                $this->Subject = '[PRUEBA] ' . $this->Subject;
                            }
                            $yaMarcado = (stripos((string) $this->Body, 'MODO PRUEBAS') !== false);
                            if (!$yaMarcado && !empty($destOriginales)) {
                                $aviso = '<div style="background:#fff3cd;color:#856404;border:1px solid #ffeeba;padding:10px;margin-bottom:12px;font-family:Arial,sans-serif;font-size:12px;">'
                                       . '<strong>[MODO PRUEBAS — MAIL_REDIRECT_ALL]</strong> Destinatarios originales previstos: '
                                       . htmlspecialchars(implode(', ', $destOriginales))
                                       . '</div>';
                                $this->Body = $aviso . $this->Body;
                            }
                        }
                    }
                }
                return parent::send();
            }
        }
    }
    if (!class_exists('SMTP', false) && class_exists(\PHPMailer\PHPMailer\SMTP::class)) {
        class_alias(\PHPMailer\PHPMailer\SMTP::class, 'SMTP');
    }
    if (!class_exists('phpmailerException', false) && class_exists(\PHPMailer\PHPMailer\Exception::class)) {
        class_alias(\PHPMailer\PHPMailer\Exception::class, 'phpmailerException');
    }
    return;
}

/**
 * Fallback SPL autoloader local en caso de que vendor/ no esté presente.
 * @param string $classname The name of the class to load
 */
function PHPMailerAutoload($classname)
{
    $filename = dirname(__FILE__) . DIRECTORY_SEPARATOR . 'class.' . strtolower($classname) . '.php';
    if (is_readable($filename)) {
        require $filename;
    }
}

spl_autoload_register('PHPMailerAutoload', true, true);
