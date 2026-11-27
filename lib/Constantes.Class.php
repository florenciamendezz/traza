<?php

setlocale(LC_TIME, 'es_AR.utf8');

/**
 * 
 * Clase para mantener las directivas de sistema.
 * Deben coincidir con las configuraciones del proyecto.
 * 
 * @author Eder dos Santos <esantos@uarg.unpa.edu.ar>
 * 
 */
class Constantes {

    const NOMBRE_SISTEMA = "TRAZA";
    const NOMBRE_SISTEMA_COMPLETO = "Sistema de Trazabilidad de Programas Analíticos";

    const WEBROOT = "/var/www/html/traza/";
    const APPDIR = "traza";

    const SERVER = "http://localhost";
    const APPURL = "http://localhost/traza";

    // constante que almacena la direccion de la pantalla principal del Sistema (Invitados)
    const HOMEURL = "http://localhost/traza/app/index.php";

    // constante que almacena la direccion de la pantalla principal del rol Administrador
    const HOMEAUTH = "http://localhost/traza/app/usuarios.php";

    // constante que almacena la direccion de la pantalla principal del rol Secretario Academico
    const HOME_VA = "http://localhost/traza/vista/panelVA.php";

    // constante que almacena la direccion de la pantalla principal del rol Profesor
    const HOME_PROF = "http://localhost/traza/vista/asignaturasDeProfesor.php";

    // constante que almacena la direccion de la pantalla principal del rol Departamento
    const HOME_DPTO = "http://localhost/traza/vista/revisar.programas.php";

    // constantes que almacenan el nombre de las BD que usa el Sistema
    const BD_SCHEMA = "bdgef_traza";
    const BD_USERS = "bdgef_traza";

    // constante que almacena la direccion del nuevo panel de inicio unificado
    const HOME_INICIO = "http://localhost/traza/vista/inicio.php";
    const HOME_SISTEMA = "http://localhost/traza/vista/inicio.php";

}
