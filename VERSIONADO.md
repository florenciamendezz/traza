# Inventario y Matriz de Versionado — TRAZA

> **Sistema:** TRAZA — Sistema de Trazabilidad de Programas Analíticos (ex VASPA)  
> **Institución:** Universidad Nacional de la Patagonia Austral — Unidad Académica Río Gallegos (UNPA-UARG)  
> **Fecha de relevamiento:** 2026-12-09  
> **Identificador de paquete:** `uarg-unpa/traza` (Licencia `proprietary`)  
> **Repositorio Git:** `https://github.com/florenciamendezz/traza` (rama `main`, commit base `2a0958ae`)

---

## 1. Propósito del Documento

Este documento consolida el **inventario completo y verificado de versiones** utilizado en el proyecto **TRAZA**, abarcando:

1. Runtimes, servidor web, motor de base de datos y entornos de ejecución (Local XAMPP, Docker, CI/CD y Producción).
2. Dependencias de backend PHP gestionadas con Composer (`composer.json` y `composer.lock`) y copias de respaldo legacy.
3. Librerías frontend embebidas en `lib/` (con verificación real de cabecera y conteo de uso efectivo en código).
4. Servicios, APIs y recursos cargados vía CDN.
5. Herramientas de pruebas automatizadas (Playwright / Node.js) y acciones del pipeline CI/CD (GitHub Actions).
6. Versionado de scripts de base de datos (`scriptBD/`), cache-busting de assets y línea de evolución del proyecto.
7. Hallazgos de mantenimiento y recomendaciones sobre versionado.

Todas las versiones detalladas fueron extraídas directamente de los manifiestos (`composer.json`, `composer.lock`, `package.json`, `package-lock.json`, `Dockerfile`, `docker-compose.yml`, `.github/workflows/ci.yml`), de las cabeceras de los archivos en `lib/` y de los binarios del entorno local.

---

## 2. Infraestructura, Servidor Web, Lenguaje y Base de Datos

### 2.1 Matriz de Entornos

| Componente | Desarrollo Local (XAMPP Windows) | Contenedores (Docker Compose) | CI/CD (GitHub Actions) | Requisito Producción (UNPA-UARG) |
| :--- | :--- | :--- | :--- | :--- |
| **Sistema Operativo** | Windows (x64) | Linux (Debian — imagen oficial PHP) | `ubuntu-latest` | Linux / Windows Server |
| **Lenguaje Backend (PHP)** | `8.2.12` (CLI / ZTS VC 2019 x64, Zend Engine `4.2.12`) | `php:8.2-apache` (PHP `8.2.x`) | PHP `8.2` (`shivammathur/setup-php@v2`) | **`^8.2`** (definido en `composer.json`) |
| **Servidor Web** | Apache `2.4.58` (Win64, Apache Lounge VS17) | Apache `2.4` (integrado en `php:8.2-apache`) | Apache `2.4` (contenedor Docker `uarg-unpa/traza:e2e`) | **Apache `2.4+`** con `.htaccess` habilitado |
| **Base de Datos** | MariaDB `10.4.32` (`mysqld.exe Ver 10.4.32-MariaDB`) | `mariadb:10.6` | Servicio `mariadb:10.6` | **MariaDB `10.6+`** o **MySQL `8.0` / `9.5`** |
| **Cotejamiento / Motor BD** | `InnoDB` / `utf8mb4_general_ci` (`utf8` en tablas base) | `InnoDB` / `utf8mb4` | `InnoDB` / `utf8mb4` | `InnoDB` / `utf8mb4_general_ci` |
| **Node.js (solo Testing E2E)** | N/A en producción (entorno QA) | No incluido en imagen app | **Node.js `20`** (`actions/setup-node@v4`) | Solo requerido en entornos de QA/CI |
| **Zona Horaria (`TZ`)** | `America/Argentina/Rio_Gallegos` | `America/Argentina/Rio_Gallegos` | UTC / contenedor AR | `America/Argentina/Rio_Gallegos` |

> **Nota sobre volcados MySQL:** Los volcados consolidados de referencia en `scriptBD/` (`01_estructura_bdgef_traza.sql` y `backup_bdgef_vaspa_20261123_145338.sql`) fueron exportados con `MySQL dump 10.13 Distrib 9.5.0` (MySQL Server `9.5.0`) y adaptados para total compatibilidad con **MariaDB `10.6+`** y **MySQL `8.0 / 9.5`** (`ADR-026`, `ADR-027`).

### 2.2 Extensiones PHP y Módulos Apache Requeridos

| Capa | Elemento | Origen de Declaración | Uso en TRAZA |
| :--- | :--- | :--- | :--- |
| **PHP (obligatorias)** | `ext-mysqli` | `composer.json` / `Dockerfile` | Conexión principal a `bdgef_traza` y sentencias preparadas (`BDConexionSistema`) |
| **PHP (obligatorias)** | `ext-pdo`, `ext-pdo_mysql` | `composer.json` / `Dockerfile` | Soporte estándar PDO para consultas y herramientas auxiliares |
| **PHP (obligatorias)** | `ext-mbstring` | `composer.json` / `Dockerfile` | Manipulación de cadenas UTF-8 (acentos, ñ y reportes) |
| **PHP (obligatorias)** | `ext-fileinfo` | `composer.json` / `Dockerfile` | Validación de Magic Bytes / tipo MIME real (`application/pdf`) en subidas (`SEC-008`) |
| **PHP (obligatorias)** | `ext-json` | `composer.json` | Respuestas y payloads AJAX en `lib/consultaAjax/` |
| **PHP (servidor/Docker)** | `ext-gd` (FreeType + JPEG), `ext-zip`, `ext-opcache` | `Dockerfile` / CI | Procesamiento de imágenes en TCPDF, compresión ZIP y aceleración bytecode |
| **PHP (seguridad/red)** | `openssl`, `curl`, `session`, `xml`, `dom` | Runtime PHP estándar (verificado en `php -m`) | Transporte SMTP TLS (PHPMailer), manejo de sesiones seguras y parseo XML |
| **Apache (módulos)** | `mod_rewrite`, `mod_headers`, `mod_ssl` | `Dockerfile` (`a2enmod`) | Reglas perimetrales `.htaccess`, cabeceras HTTP de seguridad (CSP, HSTS/XFO) y HTTPS |

---

## 3. Dependencias Backend PHP (Composer)

La gestión de dependencias PHP se estandarizó en la Fase 4 (`ADR-017` y `ADR-020`), con **Composer Plugin API `2.6.0`**, autoload optimizado (`optimize-autoloader: true`) y `classmap` sobre las carpetas de dominio (`modelo/`, `modeloSistema/`, `controlSistema/`, `lib/`).

### 3.1 Dependencias de Producción (`require` — `composer.lock`)

| Paquete | Tipo | Restricción (`composer.json`) | Versión Bloqueada (`composer.lock`) | Licencia | Función en TRAZA |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `phpmailer/phpmailer` | Directa | `^6.9` | **`v6.12.0`** | `LGPL-2.1-only` | Envío de notificaciones HTML y adjuntos PDF por SMTP TLS |
| `tecnickcom/tcpdf` | Directa | `^6.7` | **`6.11.4`** | `LGPL-3.0-or-later` | Generación de documentos PDF de programas (`modeloSistema/MYPDF.php`) |
| `vlucas/phpdotenv` | Directa | `^5.6` | **`v5.8.0`** | `BSD-3-Clause` | Soporte estándar de variables de entorno `.env` (complementando `lib/Env.Class.php`) |
| `graham-campbell/result-type` | Transitiva | *(vía phpdotenv)* | **`v1.2.0`** | `MIT` | Implementación de tipo Result requerida por `phpdotenv` |
| `phpoption/phpoption` | Transitiva | *(vía phpdotenv)* | **`1.10.0`** | `Apache-2.0` | Tipo Option para PHP requerido por `phpdotenv` |
| `symfony/polyfill-ctype` | Transitiva | *(vía phpdotenv)* | **`v1.37.0`** | `MIT` | Polyfill de funciones `ctype` |
| `symfony/polyfill-mbstring` | Transitiva | *(vía phpdotenv)* | **`v1.43.3`** | `MIT` | Polyfill de funciones `mbstring` |
| `symfony/polyfill-php80` | Transitiva | *(vía phpdotenv)* | **`v1.43.0`** | `MIT` | Polyfill de funciones PHP 8.0+ |

> **Estado de auditoría (`SEC-013`):** 0 vulnerabilidades conocidas reportadas por `composer audit` sobre las versiones bloqueadas.

### 3.2 Mecanismo de Puente Retrocompatible y Copias Legacy en `lib/`

Para mantener compatibilidad total sin reescribir invocaciones antiguas del sistema original VASPA (`ADR-020`), las librerías críticas cuentan con adaptadores que priorizan `vendor/` (Composer) y conservan la copia anterior en `lib/` únicamente como respaldo de emergencia:

| Librería | Versión Activa (vía `vendor/`) | Versión Legacy de Respaldo (`lib/`) | Punto de Carga / Adaptador |
| :--- | :--- | :--- | :--- |
| **PHPMailer** | **`v6.12.0`** | `5.2.23` (`lib/PHPMailer/VERSION`) | `lib/PHPMailer/PHPMailerAutoload.php` (subclase retrocompatible `PHPMailer` con candado `MAIL_REDIRECT_ALL` y alias `SMTP` / `phpmailerException`) |
| **TCPDF** | **`6.11.4`** | `6.2.25` (`lib/tcpdf/tcpdf.php`) | `modeloSistema/MYPDF.php` (prioriza `vendor/tecnickcom/tcpdf/tcpdf.php`) |

### 3.3 Dependencias de Desarrollo (`require-dev` — `composer.lock`)

| Paquete | Restricción / Origen | Versión Bloqueada | Licencia | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `phpunit/phpunit` | `^10.5 \|\| ^11.0` (Directa) | **`11.5.57`** | `BSD-3-Clause` | Framework de pruebas unitarias para PHP |
| `myclabs/deep-copy` | Transitiva (PHPUnit) | **`1.14.0`** | `MIT` | Clonado profundo de objetos |
| `nikic/php-parser` | Transitiva (PHPUnit) | **`v5.9.0`** | `BSD-3-Clause` | Parser estático de código PHP |
| `phar-io/manifest` | Transitiva (PHPUnit) | **`2.0.4`** | `BSD-3-Clause` | Lectura de manifiestos PHAR |
| `phar-io/version` | Transitiva (PHPUnit) | **`3.2.1`** | `BSD-3-Clause` | Manejo de restricciones de versión |
| `phpunit/php-code-coverage` | Transitiva (PHPUnit) | **`11.0.12`** | `BSD-3-Clause` | Recolección y reporte de cobertura de código |
| `phpunit/php-file-iterator` | Transitiva (PHPUnit) | **`5.1.1`** | `BSD-3-Clause` | Iterador filtrado de archivos por sufijo |
| `phpunit/php-invoker` | Transitiva (PHPUnit) | **`5.0.1`** | `BSD-3-Clause` | Invocación de callables con timeout |
| `phpunit/php-text-template` | Transitiva (PHPUnit) | **`4.0.1`** | `BSD-3-Clause` | Motor liviano de plantillas de texto |
| `phpunit/php-timer` | Transitiva (PHPUnit) | **`7.0.1`** | `BSD-3-Clause` | Utilidad de medición de tiempos |
| `sebastian/cli-parser` | Transitiva (PHPUnit) | **`3.0.2`** | `BSD-3-Clause` | Parser de opciones CLI |
| `sebastian/code-unit` | Transitiva (PHPUnit) | **`3.0.3`** | `BSD-3-Clause` | Representación de unidades de código PHP |
| `sebastian/code-unit-reverse-lookup` | Transitiva (PHPUnit) | **`4.0.1`** | `BSD-3-Clause` | Búsqueda inversa de función/método por línea |
| `sebastian/comparator` | Transitiva (PHPUnit) | **`6.3.3`** | `BSD-3-Clause` | Comparación de valores PHP |
| `sebastian/complexity` | Transitiva (PHPUnit) | **`4.0.1`** | `BSD-3-Clause` | Cálculo de complejidad ciclomática |
| `sebastian/diff` | Transitiva (PHPUnit) | **`6.0.2`** | `BSD-3-Clause` | Generación de diferencias (diff) |
| `sebastian/environment` | Transitiva (PHPUnit) | **`7.2.1`** | `BSD-3-Clause` | Inspección de entorno PHP |
| `sebastian/exporter` | Transitiva (PHPUnit) | **`6.3.2`** | `BSD-3-Clause` | Exportación legible de variables PHP |
| `sebastian/global-state` | Transitiva (PHPUnit) | **`7.0.2`** | `BSD-3-Clause` | Snapshotting de estado global |
| `sebastian/lines-of-code` | Transitiva (PHPUnit) | **`3.0.1`** | `BSD-3-Clause` | Conteo de líneas de código fuente |
| `sebastian/object-enumerator` | Transitiva (PHPUnit) | **`6.0.1`** | `BSD-3-Clause` | Enumeración de grafos de objetos |
| `sebastian/object-reflector` | Transitiva (PHPUnit) | **`4.0.1`** | `BSD-3-Clause` | Reflexión de atributos de objetos |
| `sebastian/recursion-context` | Transitiva (PHPUnit) | **`6.0.3`** | `BSD-3-Clause` | Control de recursión en variables |
| `sebastian/type` | Transitiva (PHPUnit) | **`5.1.3`** | `BSD-3-Clause` | Objetos de valor del sistema de tipos PHP |
| `sebastian/version` | Transitiva (PHPUnit) | **`5.0.2`** | `BSD-3-Clause` | Manejo de versiones en proyectos Git |
| `staabm/side-effects-detector` | Transitiva (PHPUnit) | **`1.0.5`** | `MIT` | Análisis estático de efectos secundarios |
| `theseer/tokenizer` | Transitiva (PHPUnit) | **`1.3.1`** | `BSD-3-Clause` | Conversión de código tokenizado PHP a XML |

---

## 4. Librerías Frontend Locales (Embebidas en `lib/`)

Relevamiento directo sobre los 238 archivos fuente propios de la aplicación (`app/`, `vista/`, `gui/`, `controlSistema/`, `modelo/`, `modeloSistema/`, `gestionarBibliografia/`, `lib/`):

### 4.1 Librerías Frontend Activas

| Librería | Ruta en Repositorio | Versión Real Verificada | Licencia | Uso Efectivo | Observaciones |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **jQuery** | `lib/JQuery/jquery-3.3.1.js` | **`v3.7.1`** *(fecha 2023-08-28)* | `MIT` | **86 archivos** | Actualizada a 3.7.1 en `SEC-013` / `ADR-020` manteniendo el nombre de archivo original para no romper referencias en vistas |
| **Bootstrap** | `lib/bootstrap-4.1.1-dist/` | **`v4.1.1`** | `MIT` | **91 archivos** | Framework CSS/JS base de toda la interfaz |
| **Popper.js** | `lib/popper/popper.min.js` | **`v1.x`** *(Copyright 2017)* | `MIT` | **15 archivos** | Posicionamiento de dropdowns y tooltips para Bootstrap 4.1.1 |
| **Bootstrap Select** | `lib/bootstrap-select/bootstrap-select.min.js` | **`v1.13.8`** | `MIT` | **11 archivos** | Selectores con buscador en vivo (`selectpicker`) |
| **Bootbox.js** | `lib/bootbox/bootbox.js` | **`v5.0.0`** | `MIT` | **15 archivos** | Diálogos y confirmaciones modales Bootstrap |
| **DataTables (Core)** | `lib/datatable/jquery.dataTables.min.js` | **`v1.10.16`** | `MIT` | **14 archivos** | Tablas interactivas con búsqueda, ordenamiento y paginación (`es-ar.json`) |
| **DataTables Bootstrap 4** | `lib/datatable/dataTables.bootstrap4.min.js` y `.css` | Integración `1.10.x` | `MIT` | **14 archivos** | Adaptación visual de DataTables a Bootstrap 4 |
| **DataTables Buttons** | `lib/datatable/extensiones/dataTables.buttons.min.js` | **`v1.6.2`** | `MIT` | **1 archivo** (`informeGerencial.programas.php`) | Botonera de exportación de reportes |
| **Buttons HTML5 + FileSaver** | `lib/datatable/extensiones/buttons.html5.min.js` | Buttons HTML5 + **FileSaver.js `v1.3.3`** | `MIT` | **1 archivo** (`informeGerencial.programas.php`) | Descarga de reportes Excel y PDF en navegador |
| **Buttons Print / Flash** | `buttons.print.min.js`, `buttons.flash.min.js` | SpryMedia `2016–2017` (+ ZeroClipboard) | `MIT` | **1 archivo** (`informeGerencial.programas.php`) | Impresión directa y fallback Flash legado |
| **JSZip** | `lib/datatable/extensiones/jszip.min.js` | **`v3.1.3`** | `MIT / GPLv3` | **1 archivo** (`informeGerencial.programas.php`) | Empaquetado OpenXML `.xlsx` personalizado del Informe Gerencial |
| **pdfmake** | `lib/datatable/extensiones/pdfmake.min.js` + `vfs_fonts.js` | **`v0.1.53`** | `MIT` | **1 archivo** (`informeGerencial.programas.php`) | Generación de reportes PDF gerenciales en cliente con gráficos embebidos |
| **Lucide Icons** | `lib/lucide.min.js` | **`v1.48.0`** | `ISC` | **Global** (cargado en `gui/navbar.php`) | Iconografía SVG moderna en barra de navegación y vistas renovadas |
| **Open Iconic** | `lib/open-iconic-master/` | **`v1.1.1`** | `MIT` | **90 archivos** | Set de iconos legado compatible con Bootstrap (`oi-*`) |
| **Summernote** | `lib/summernote-master/dist/summernote-bs4.*` | **`v0.8.12`** *(fecha 2019-05-16)* | `MIT` | **2 archivos** | Editor WYSIWYG en `programa.crear.datosUltimoPrograma.php` y `programa.modificar.php` |
| **jQuery Quicksearch** | `lib/quicksearch/jquery.quicksearch.js` | Sin SemVer en cabecera (plugin jQuery) | `MIT` | **3 archivos** | Filtro rápido en `app/index.php` y vistas de seguimiento/ubicación |

### 4.2 Librerías Presentes en `lib/` Sin Referencia Activa (Candidatas a Limpieza)

| Archivo / Carpeta | Versión Detectada | Referencias en Código | Observación |
| :--- | :--- | :--- | :--- |
| `lib/JQuery/jquery-3.3.1.min.js` | `v3.3.1` | `4 archivos` (módulo legacy VASPA) | Referenciada únicamente por el módulo heredado `gestionarBibliografia/` (en desuso en el circuito actual de TRAZA) |
| `lib/js/jquery.min.js` | `v3.3.1` | `0 archivos` | Copia redundante antigua sin uso |
| `lib/JQuery/jquery.redirect.js` | `v1.0.6` (`CC BY-SA 4.0`) | `0 archivos` | Plugin de redirección POST sin referencias |
| `lib/bootbox/bootbox.min.js` | `v5.1.0` | `0 archivos` | Las vistas cargan `bootbox.js` (`v5.0.0`); conviene migrar a la versión minificada `5.1.0` |
| `lib/bootstrap-select/bootstrap-select.js` | `v1.13.7` | `0 archivos` | Las vistas cargan `bootstrap-select.min.js` (`v1.13.8`) |

### 4.3 Versionado de Assets Propios (Cache-Busting)

Los recursos propios modificados en el rediseño visual e identidad TRAZA utilizan parámetros de consulta por fecha (`YYYYMMDD`) para forzar la actualización de caché en los navegadores:

| Asset Propio | Versión de Cache-Busting | Alcance |
| :--- | :--- | :--- |
| `lib/css/premium.css` | **`?v=20261202`** | 44 pantallas en `app/` y `vista/` |
| `lib/login.js` | **`?v=20261201`** | `app/index.php` (autenticación OAuth / pruebas) |

---

## 5. Servicios Externos, APIs y Recursos vía CDN

| Recurso / Servicio | URL / Endpoint | Versión / Canal | Ubicación en Código | Función |
| :--- | :--- | :--- | :--- | :--- |
| **Google Charts** | `https://www.gstatic.com/charts/loader.js` | **`'current'`** (paquetes `['corechart', 'bar']`) | `vista/informeGerencial.programas.php`, `lib/consultaAjax/informeGerencial/tablaProgramasPDFporCarrera.php` | Gráficos interactivos (`PieChart` y `ColumnChart`) y captura HD para exportación PDF |
| **Google Sign-In (Platform JS)** | `https://apis.google.com/js/platform.js` | API Platform (OAuth 2.0 clásico) | `app/index.php` | Autenticación institucional con cuentas `@uarg.unpa.edu.ar` |
| **Google Fonts — Outfit** | `https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap` | CSS API **v2** | 39 vistas | Tipografía principal de encabezados, tarjetas y reportes |
| **Google Fonts — Roboto** | `https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap` | CSS API **v2** | `app/index.php`, `gui/navbar.php` | Tipografía de barra de navegación institucional y pantalla de bienvenida |

---

## 6. Testing Automatizado (Playwright / Node.js) y Pipeline CI/CD

### 6.1 Suite Oficial de Pruebas E2E (`tests/e2e/`)

- **Paquete:** `traza-e2e-tests` versión **`1.0.0`** (Licencia `ISC`, `tests/e2e/package.json`).
- **Cobertura actual:** 13 archivos de especificación (`01-autenticacion.spec.js` a `13-planes-actuales-y-plazos.spec.js`), **50 casos de prueba E2E**.
- **Navegador configurado:** `chromium` (`Desktop Chrome`, viewport `1366×768`, ejecución secuencial `workers: 1`).

| Paquete npm | Ubicación | Restricción (`package.json`) | Versión Bloqueada (`package-lock.json` v3) | Licencia |
| :--- | :--- | :--- | :--- | :--- |
| `@playwright/test` | `tests/e2e/` y `pruebas-playwright/` | `^1.60.0` | **`1.60.0`** | `Apache-2.0` |
| `playwright` | Transitiva (`pruebas-playwright/`) | *(vía `@playwright/test`)* | **`1.60.0`** | `Apache-2.0` |
| `playwright-core` | Transitiva (`pruebas-playwright/`) | *(vía `@playwright/test`)* | **`1.60.0`** | `Apache-2.0` |
| `marked` | `pruebas-playwright/` (herramienta auxiliar de reportes) | `^18.0.5` | **`18.0.5`** | `MIT` |
| `fsevents` | Opcional macOS (`pruebas-playwright/`) | *(transitiva)* | **`2.3.2`** | `MIT` |

### 6.2 Pipeline CI/CD — GitHub Actions (`.github/workflows/ci.yml`)

El workflow **`TRAZA CI/CD Pipeline`** ejecuta 4 jobs automatizados sobre `main`, `master` y `develop`:

| Acción / Componente CI | Versión Fijada | Job / Uso |
| :--- | :--- | :--- |
| `actions/checkout` | **`@v4`** | Descarga del código fuente en los 4 jobs |
| `shivammathur/setup-php` | **`@v2`** (`php-version: '8.2'`) | Linting PHP (`scripts/lint.php`), validación Composer y ejecución de helpers E2E |
| `docker/setup-buildx-action` | **`@v3`** | Construcción y verificación de `Dockerfile` (`uarg-unpa/traza:ci`) |
| `actions/setup-node` | **`@v4`** (`node-version: 20`) | Instalación y ejecución de Playwright en `tests/e2e/` |
| `actions/upload-artifact` | **`@v4`** (retención 14 días) | Publicación del reporte HTML y evidencias de Playwright |
| Servicio Docker `mariadb` | **`mariadb:10.6`** | Base de datos efímera para ejecución de la suite E2E |

---

## 7. Versionado del Esquema de Base de Datos (`scriptBD/`)

TRAZA administra la evolución del esquema mediante **scripts SQL numerados secuencialmente e idempotentes** (compatibles con `MariaDB 10.6+` y `MySQL 8.0 / 9.5`):

| Orden | Archivo en `scriptBD/` | Origen / Referencia | Propósito |
| :--- | :--- | :--- | :--- |
| **00** | **`00_INSTALACION_COMPLETA_TRAZA.sql`** | Consolidado Único Producción (2026-12-09) | **Script único recomendado para instalación limpia** (~382 KB): consolida `02` (estructura 24 tablas), catálogos RBAC (`rol`, `permiso`, `rol_permiso`), `04`, `05`, `06` (datos oficiales UNPA-UARG) y `07` (regímenes y plazos `RF-28`) en una sola importación vía phpMyAdmin o consola `mysql` |
| **01** | `01_bdusuarios.sql` | Dump original phpMyAdmin `4.8.3` / MariaDB `10.1.37` / PHP `7.2.12` (2020-03-24) | Esquema histórico de usuarios, roles y permisos (referencia legado; actualmente unificado en `bdgef_traza`) |
| **02** | `01_estructura_bdgef_traza.sql` | Consolidado TRAZA (`ADR-026`, `ADR-027`, `ADR-032`) | Estructura completa de las 24 tablas InnoDB de `bdgef_traza` |
| **03** | `02_datos_base_bdgef_traza.sql` | Consolidado TRAZA (`ADR-026`, `ADR-031`) | Datos iniciales de referencia y pruebas |
| **04** | `03_migracion_circuito_traza.sql` | Circuito TRAZA (`ADR-026` / `ADR-028`) | Tabla `configuracion_sistema` y parámetros base del circuito |
| **05** | `04_migracion_jurisdiccion_y_doble_rol.sql` | `ADR-031` (2026-12-01) | Columnas `usuario.idEscuela` y `usuario.idDepartamento`, ampliación de `asignatura.nombre` (`VARCHAR(255)`) y `profesor.email` (`VARCHAR(150)`) |
| **06** | `05_carga_datos_produccion.sql` | `ADR-031` + `ADR-032` (2026-12-01 / 2026-12-08) | Carga oficial de producción UNPA-UARG: 13 escuelas, 2 departamentos, 21 carreras, 21 planes actuales, 483 asignaturas vigentes (con regímenes `1`/`2`/`A` oficiales) y 165 docentes/directores |
| **07** | `06_migracion_planes_actuales_y_plazos.sql` | `RF-28` / `ADR-032` (2026-12-08) | Columna `asignatura.cuatrimestre ENUM('1','2','A')`, ventanas de plazos configurables en `configuracion_sistema`, cierre de planes viejos (`anio_fin = 2022`) y carga masiva de regímenes desde Disp. 034/2026 DCS y Disp. 07/26 CNE |

---

## 8. Estrategia de Versionado del Propio Sistema TRAZA

### 8.1 Esquema Actual de Trazabilidad

Actualmente, el repositorio en GitHub (`main`) no utiliza etiquetas Git SemVer (`vX.Y.Z`) formales, sino un esquema de **versionado trazable por hitos, fases, hallazgos y ADRs**, documentado obligatoriamente en cuatro archivos vivos (`AGENTS.md`):

- [`CHANGELOG.md`](./CHANGELOG.md): Registro cronológico inverso de todos los cambios por fecha, tarea/hallazgo y resultado de verificación.
- [`DECISIONES.md`](./DECISIONES.md): **32 registros de decisión arquitectónica y de seguridad** (`ADR-001` a `ADR-032`).
- [`MEMORIA_TRABAJO.md`](./MEMORIA_TRABAJO.md): Estado de avance por fases (`Fase 0` a `Fase 4`) y checklist de remediación (`SEC-001` a `SEC-016`).
- [`README.md`](./README.md) y [`DOCUMENTACION_TECNICA.md`](./DOCUMENTACION_TECNICA.md): Documentación funcional y técnica vigente.

### 8.2 Línea de Tiempo de Evolución (VASPA → TRAZA)

| Etapa / Hito | Período | Referencias | Principales Cambios |
| :--- | :--- | :--- | :--- |
| **Base Histórica VASPA** | 2018 – 2020 | Proyecto base UARG (PHP 7.2 / MariaDB 10.1) | Sistema original de carga y generación de programas analíticos |
| **Fase 0 — Auditoría y Línea Base QA** | 2026-10-29 a 2026-11-02 | `ADR-001`, `ADR-002`, `INFORME_AUDITORIA.md` | Auditoría OWASP (16 hallazgos `SEC-001`–`SEC-016`), suite E2E inicial (35 tests) y reglas de trazabilidad |
| **Fase 1 — Remediación Crítica** | 2026-11-02 | `ADR-003` a `ADR-006` (`SEC-001`, `002`, `009`, `014`, `015`) | `.env` con `Env.Class.php`, `.htaccess` perimetral, sentencias preparadas `mysqli_stmt` y restricción del login de pruebas |
| **Fase 2 — Remediación Severidad Alta** | 2026-11-02 | `ADR-007` a `ADR-013` (`SEC-003`–`006`, `008`, `011`, `013`) | Anti-CSRF global, helper `e()` anti-XSS, Magic Bytes en PDF, anti-IDOR, RBAC estricto y restricción CLI |
| **Fase 3 — Endurecimiento de Entorno** | 2026-11-03 | `ADR-014` a `ADR-016` (`SEC-007`, `010`, `012`, `016`) | Cookies `HttpOnly`/`SameSite=Lax`, cabeceras HTTP de seguridad, `display_errors = 0`, `bind-address = 127.0.0.1` |
| **Fase 4 — Modernización DevOps y Dependencias** | 2026-11-03 a 2026-11-04 | `ADR-017` a `ADR-020` | Composer (`PHPMailer 6.12`, `TCPDF 6.11`, `phpdotenv 5.8`), jQuery `3.7.1`, `Dockerfile` (`php:8.2-apache`), `docker-compose.yml` (`mariadb:10.6`) y CI/CD GitHub Actions |
| **Evolución Funcional y Rediseño Visual** | 2026-11-05 a 2026-11-12 | `ADR-021` a `ADR-024` | Múltiples correos VA, distribución final a EaD y Biblioteca, identidad visual UNPA-UARG y Dashboard Gerencial con Excel/PDF enriquecido |
| **Rebranding a TRAZA y Compatibilidad Linux** | 2026-11-27 a 2026-11-29 | `ADR-025` a `ADR-029` | Identidad **TRAZA** (`/traza`, `bdgef_traza`), normalización SQL minúsculas/case-sensitive, 7 requerimientos consolidados y cobertura de 48 pantallas |
| **Preparación Producción UNPA-UARG (`RF-28`)** | 2026-12-01 a 2026-12-08 | `ADR-030` a `ADR-032` | Logo vectorial SVG oficial, jurisdicción dinámica (13 escuelas / 2 deptos) con doble rol, candado `MAIL_REDIRECT_ALL`, restricción a 21 planes actuales y plazos por cuatrimestre sobre 483 asignaturas vigentes (50 tests E2E) |

---

## 9. Observaciones y Recomendaciones de Mantenimiento de Versiones

1. **Etiquetado SemVer en Git al pasar a producción:** Al desplegar en el servidor institucional UNPA-UARG, se recomienda crear una etiqueta formal en Git (por ejemplo `v2.0.0` marcando el lanzamiento de **TRAZA** sobre el histórico VASPA 1.x) y mantener el esquema `MAJOR.MINOR.PATCH` sincronizado con [`CHANGELOG.md`](./CHANGELOG.md).
2. **Unificación final de jQuery a `3.7.1`:** Reemplazar las referencias de los 4 archivos de `gestionarBibliografia/` que aún cargan `lib/JQuery/jquery-3.3.1.min.js` (`v3.3.1`) para que utilicen `v3.7.1`, y eliminar las copias huérfanas (`lib/js/jquery.min.js` y `lib/JQuery/jquery.redirect.js`).
3. **Homogeneización de Bootbox y Bootstrap-Select:** Migrar las referencias de `lib/bootbox/bootbox.js` (`v5.0.0`) hacia `bootbox.min.js` (`v5.1.0`) y retirar las copias no utilizadas (`bootstrap-select.js` `v1.13.7`).
4. **Migración futura de TCPDF (`tecnickcom/tcpdf`):** El propio paquete `tecnickcom/tcpdf` (`6.11.4`) se declara en mantenimiento legado (`Deprecated legacy PDF engine`). A mediano plazo, planificar su migración a `tecnickcom/tc-lib-pdf` o mantener vigilancia sobre actualizaciones de seguridad PHP 8.3/8.4.
5. **Migración futura de Google Sign-In (`platform.js`):** La librería `https://apis.google.com/js/platform.js` corresponde a la generación anterior de Google Sign-In Web; al configurar las credenciales OAuth 2.0 productivas en SIT UNPA-UARG, evaluar la migración a **Google Identity Services (GIS)** (`https://accounts.google.com/gsi/client`).
6. **Sincronización del pipeline CI con las migraciones `05` y `07`:** Verificar periódicamente que los comandos SQL de `.github/workflows/ci.yml` mantengan el mismo orden y nombres exactos que `scriptBD/` (`01` a `07`).
