<?php
// Endpoint legacy de Vigencias (VASPA) retirado en favor de Monitoreo del Circuito e Informe Gerencial.
http_response_code(410);
header('Content-Type: text/plain; charset=UTF-8');
echo 'Funcionalidad retirada: utilice Monitoreo del Circuito o Informe Gerencial.';
exit();
