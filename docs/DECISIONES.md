# Registro de Decisiones Técnicas y de Seguridad (DECISIONES.md)

Este documento registra las decisiones arquitectónicas, de seguridad y de calidad (formato ADR — *Architecture Decision Record*) tomadas durante la auditoría y remediación del sistema **VASPA**.

---

## ADR-001: Ejecución de Auditoría Inicial en Modo No Destructivo y Suite E2E Aislada
- **Fecha:** 2026-10-29
- **Estado:** Implementada
- **Contexto:** Se requería auditar la seguridad del código y entorno de VASPA y verificar funcionalmente todos sus flujos sin alterar el código fuente existente ni contaminar los datos académicos reales de la base de datos local `bdgef_vaspa`.
- **Decisión:**
  1. Ejecutar el relevamiento estático (OWASP Top 10) y de infraestructura sin modificar ningún archivo original del repositorio.
  2. Construir la suite automatizada con Playwright en un directorio independiente (`tests/e2e/`) utilizando prefijos aislados (`TEST_E2E_*`, carrera `990`) con rutinas de limpieza automática post-ejecución.
- **Consecuencias:** Se obtuvo una línea base 100% verificable (35/35 tests E2E pasando) que ahora sirve como red de seguridad contra regresiones mientras se aplican las correcciones de código.

---

## ADR-002: Sistema de Trazabilidad Continua (`CHANGELOG.md`, `DECISIONES.md`, `MEMORIA_TRABAJO.md`)
- **Fecha:** 2026-11-02
- **Estado:** Implementada
- **Contexto:** Al iniciar la ejecución del Plan de Remediación (4 fases, 16 hallazgos de seguridad), es indispensable mantener trazabilidad exacta de cada archivo modificado, el motivo de cada decisión técnica y el estado de avance entre sesiones.
- **Decisión:** Establecer reglas obligatorias en [`AGENTS.md`](./AGENTS.md) para que cada modificación se documente en [`CHANGELOG.md`](./CHANGELOG.md), cada definición técnica en [`DECISIONES.md`](./DECISIONES.md) y el progreso paso a paso en [`MEMORIA_TRABAJO.md`](./MEMORIA_TRABAJO.md).
- **Consecuencias:** Cualquier desarrollador o agente puede retomar el trabajo en cualquier punto con contexto completo y auditable.

---

## ADR-003: Carga Centralizada de Variables de Entorno con `Env.Class.php` y Plantilla `.env.example`
- **Fecha:** 2026-11-02
- **Estado:** Implementada
- **Hallazgos:** `SEC-009`, `SEC-015`
- **Contexto:** Las credenciales de MySQL y cuentas de correo SMTP institucionales se encontraban expuestas en texto plano dentro del código versionado (`BDConexion.Class.php`, `BDConexionSistema.Class.php`, `constantesMail.php`) y en un archivo no protegido `tools.yaml` en la raíz del webroot.
- **Decisión:**
  1. Implementar la clase nativa `lib/Env.Class.php` sin dependencias externas (previo a la adopción formal de Composer en Fase 4), con lectura segura de archivos `.env`, sanitización de comillas, tipado booleano y soporte para `$_ENV`, `$_SERVER` y `getenv()`.
  2. Proveer plantilla pública `.env.example` con valores enmascarados y generar `.env` local no versionado.
  3. Desacoplar las conexiones a bases de datos (`BDConexion`, `BDConexionSistema`) y notificaciones por correo para consumir exclusivamente `Env::get(...)`.
  4. Eliminar `tools.yaml` y actualizar `.gitignore` para bloquear taxativamente `.env*` y `tools.yaml`.
- **Consecuencias:** Se eliminaron todos los secretos en texto plano del repositorio versionable y se garantiza la portabilidad entre desarrollo, testing y producción sin exponer credenciales.

---

## ADR-004: Blindaje Perimetral Web con `.htaccess` y Aislamiento de Scripts SQL
- **Fecha:** 2026-11-02
- **Estado:** Implementada
- **Hallazgos:** `SEC-014`, `SEC-015`
- **Contexto:** Volcados de base de datos `.sql` se encontraban expuestos en el webroot accesible mediante HTTP directo, careciendo de archivos `.htaccess` protectores y permitiendo la navegación de directorios (Directory Browsing).
- **Decisión:**
  1. Eliminar de inmediato los volcados sueltos en raíz (`backup_bdgef_vaspa_*.sql`) y aislar `scriptBD/backup_bdgef_vaspa_manual.sql`.
  2. Crear `.htaccess` en la raíz del proyecto desactivando el listado navegable (`Options -Indexes`) y denegando con HTTP 403 Forbidden cualquier acceso a archivos `.env`, `.git`, `.yaml`, `.sql`, `.bak`, `.dump` y `.log`.
  3. Crear `.htaccess` en el directorio `scriptBD/` con regla absoluta `Require all denied` (Apache 2.4+) y compatibilidad con Apache 2.2.
- **Consecuencias:** Todo intento de descarga externa de esquemas o respaldos SQL retorna código de estado 403 Forbidden.

---

## ADR-005: Restricción del Mecanismo de Pruebas a Entorno Local y Saneamiento de Sesiones
- **Fecha:** 2026-11-02
- **Estado:** Implementada
- **Hallazgo:** `SEC-002`
- **Contexto:** La aplicación poseía una puerta trasera estática (`login_pruebas.html`), un acordeón de pruebas expuesto (`collapseLoginPruebas`) y un backend (`ControlAcceso.Class.php`) que admitía cualquier POST con `email` sin contraseña ni verificación, asignando `$_SESSION['usuario'] = ""` cuando el usuario no existía (origen de `SEC-006`).
- **Decisión:**
  1. Eliminar `login_pruebas.html` del webroot.
  2. Implementar `ControlAcceso::esEntornoPruebas()` con política *Fail-Closed*: solo si `APP_ENV === 'local'` o `APP_ENV === 'testing'` se admite la simulación.
  3. En `ControlAcceso::__construct()`, bloquear peticiones de prueba en entornos de producción con HTTP 403 y log de auditoría.
  4. En `creaSesion()`, regenerar el identificador con `session_regenerate_id(true)`, generar token CSRF inicial, y ante usuarios no registrados usar `unset($_SESSION['usuario'])` y fijar bandera transitoria `$_SESSION['auth_error'] = true`.
  5. En `app/index.php`, condicionar la renderización de `#collapseLoginPruebas` a `ControlAcceso::esEntornoPruebas()`.
- **Consecuencias:** Se anula la explotación del bypass en entornos remotos o de producción, manteniendo la capacidad de desarrollo y asegurando el funcionamiento sin regresión de los tests Playwright E2E.

---

## ADR-006: Parametrización Sistemática con Sentencias Preparadas (`mysqli_stmt`) y Helpers en Capa de Datos
- **Fecha:** 2026-11-02
- **Estado:** Implementada
- **Hallazgo:** `SEC-001`
- **Contexto:** Múltiples puntos críticos de la aplicación concatenaban directamente cadenas provenientes de `$_POST` en sentencias SQL, permitiendo inyección SQL tanto en autenticación (`' OR '1'='1`) como en ABM de usuarios, carreras, profesores y endpoints AJAX.
- **Decisión:**
  1. Incorporar en `BDConexion` y `BDConexionSistema` los métodos helpers `queryPrepared` y `executePrepared`.
  2. Parametrizar con `prepare()` y `bind_param()` todas las consultas de `ControlAcceso` (`buscarUsuarioBd`, `registrarUsuario`, `setPermisos`, `setRoles`).
  3. Refactorizar `BDObjetoGenerico` validando nombres de tabla mediante listas blancas regex y parametrizando `$id` como entero (`"i"`).
  4. Parametrizar las operaciones de `usuario.crear.procesar.php`, `usuario.modificar.procesar.php` y `usuario.eliminar.procesar.php`, implementando transacciones atómicas seguras y eliminando llamadas a `die(errno)`.
  5. Parametrizar métodos de `ManejadorCarrera` y `ManejadorProfesor`, y los 7 endpoints AJAX de `lib/consultaAjax/`.
- **Consecuencias:** Se erradica la vulnerabilidad de inyección SQL en todos los flujos de la Fase 1, manteniendo 100% de compatibilidad con las especificaciones y flujos académicos de VASPA.

---

## ADR-007: Restricción CLI en Scripts de Mantenimiento y Protección Integral de Endpoints AJAX
- **Fecha:** 2026-11-02
- **Estado:** Implementada
- **Hallazgo:** `SEC-005`
- **Contexto:** Scripts DDL y de migración estructural (`create_log_table.php`, `migrate_SA_to_VA.php`, `update_db_schema_escuela.php`, `verify_multicast_data.php`, `cron/avisoRetrasoCircuito.php`) residían en el webroot público sin autenticación, exponiendo el esquema de base de datos a ejecuciones externas arbitrarias. Asimismo, múltiples endpoints en `lib/consultaAjax/` permitían consultas y modificaciones de estado sin verificar sesión ni permisos de rol.
- **Decisión:**
  1. Restringir la ejecución de scripts administrativos y tareas cron exclusivamente al modo consola (`CLI`) mediante `php_sapi_name() !== 'cli'` retornando HTTP 403 Forbidden ante cualquier acceso vía navegador o servidor web.
  2. Crear `cron/.htaccess` con directiva absoluta `Require all denied`.
  3. Proteger endpoints de `lib/consultaAjax/` exigiendo `ControlAcceso::verificaLogin()` y permisos de rol específicos. En `revisarPrograma/tablaProgramasAsignaturas.php`, derivar el rol directamente de la sesión activa (`$_SESSION['usuario']`) en lugar de confiar en el parámetro `$_POST['rol']` manipulable por el cliente.
  4. Exigir `ControlAcceso::requierePermiso(PermisosSistema::PERMISO_GENERAR_INFORME_GERENCIAL)` en `generarReporteGerencial.php`.
  5. Preservar intencionalmente sin autenticación los endpoints `visualizar.programa.cargar.carreras.php` y `visualizarPrograma/tablaProgramasAsignaturas.php` para mantener operativa la búsqueda comunitaria pública de programas con triple aprobación (`CP-E2E-16`).
- **Consecuencias:** Los scripts de infraestructura quedan aislados de Internet y los servicios AJAX quedan protegidos contra accesos no autorizados, sin romper la consulta pública reglamentaria.

---

## ADR-008: Descarga y Generación de PDF con RBAC Estricto, Consultas Preparadas y Contención Canónica Anti-Traversal
- **Fecha:** 2026-11-02
- **Estado:** Implementada
- **Hallazgo:** `SEC-006`
- **Contexto:** `vista/programa.descargarPDF.php` y `vista/programa.generarPDF.php` permitían la descarga de programas evaluando un parámetro GET sin comprobar si la sesión de usuario era válida, admitiendo casteo suelto y concatenación directa de rutas de archivos en disco, lo que posibilitaba la enumeración no autorizada de programas analíticos y potenciales ataques de Directory Traversal.
- **Decisión:**
  1. Requerir obligatoriamente `ControlAcceso::verificaLogin()` al inicio de ambos scripts.
  2. Implementar control de acceso basado en roles (RBAC) restringiendo el acceso exclusivamente a roles legítimos: Administrador, Vinculación Académica, Director de Escuela, Secretario de Escuela, Director de Departamento y Profesor.
  3. Sanitizar y tipificar el identificador con `intval($_GET['id'])` y parametrizar la consulta a la base de datos con sentencias preparadas (`bind_param`).
  4. En `programa.descargarPDF.php`, resolver la ruta canónica física del archivo mediante `realpath()` y validar estrictamente que pertenezca al directorio base autorizado (`strpos($rutaReal, $baseDir) === 0`), rechazando con HTTP 403 o 404 cualquier intento de escape de ruta.
- **Consecuencias:** Se erradica el bypass de descarga y la fuga de documentos fuera del circuito académico, garantizando integridad en la entrega de PDFs.

---

## ADR-009: Endurecimiento de Subida de Archivos, Validación Estricta de Magic Bytes y Reglas Perimetrales `.htaccess`
- **Fecha:** 2026-11-02
- **Estado:** Implementada
- **Hallazgo:** `SEC-008`
- **Contexto:** La subida de programas analíticos (`subir.programa.procesar.php` y scripts de `controlSistema/`) dependía del valor reportado por el cliente (`$_FILES['programa']['type']`) y carecía de controles en directorios de almacenamiento (`archivos/` y `programas/`), permitiendo potencialmente la subida de scripts PHP maliciosos disfrazados o ataques de sobrescritura de ficheros del sistema.
- **Decisión:**
  1. Crear archivos `.htaccess` en `archivos/` y `programas/` desactivando la ejecución de scripts (`Options -ExecCGI -Indexes`), bloqueando extensiones ejecutables o de configuración (`FilesMatch`), desactivando el motor PHP (`php_flag engine off`) e inyectando la cabecera defensiva `X-Content-Type-Options: nosniff`.
  2. En todos los procesadores de subida de archivos, exigir autenticación con `ControlAcceso::verificaLogin()`.
  3. Validar la extensión obligatoria `.pdf` (en minúsculas) y comprobar los Magic Bytes reales del archivo en el servidor utilizando `finfo(FILEINFO_MIME_TYPE) === 'application/pdf'`, descartando cualquier archivo cuyo contenido real no sea un documento PDF.
  4. Limitar el tamaño a un máximo de 10 MB y sanitizar los nombres de archivo en disco usando `basename()` y expresiones regulares restrictivas (`preg_replace('/[^a-zA-Z0-9]/', '', ...)`).
- **Consecuencias:** El servidor neutraliza cualquier intento de subida o ejecución de webshells o archivos maliciosos en las carpetas de almacenamiento público.

---

## ADR-010: Control de Acceso Contextual de Jurisdicción Académica (Mitigación Anti-IDOR)
- **Fecha:** 2026-11-02
- **Estado:** Implementada
- **Hallazgo:** `SEC-011`
- **Contexto:** En el circuito secuencial de aprobación de programas, cualquier usuario con rol evaluador podía enviar peticiones POST manipulando el `idPrograma` para aprobar, devolver o modificar programas pertenecientes a otros departamentos, escuelas o cátedras ajenas (Insecure Direct Object Reference). Adicionalmente, existía una discrepancia histórica en `vista/revisar.programas.php:33-38` donde los IDs de los departamentos CNE y CS se encontraban invertidos respecto a la base de datos MySQL.
- **Decisión:**
  1. Corregir la asignación de departamentos en `vista/revisar.programas.php`: asociar `MAIL_DEPTO_CNE` con `idDepartamento = '1'` y `MAIL_DEPTO_CS` con `idDepartamento = '2'`, unificando la lógica con la tabla MySQL y `inicio.php`.
  2. En `controlSistema/programa.revisar.actualizar.estado.pdf.php`, `programa.actualizar.pdf.php` y `programa.enviar.revision.php`, incorporar validación contextual estricta de jurisdicción previa a cualquier mutación de estado:
     - Directores de Departamento: se verifica que el departamento de la asignatura coincida exactamente con el departamento del directivo autenticado.
     - Directores y Secretarios de Escuela: se bloquea cualquier operación sobre asignaturas de carácter institucional (`getEsInstitucional() == 1`).
     - Profesores: se valida contra la base de datos que el usuario pertenezca a la cátedra o sea responsable asignado a la materia.
  3. Denegar con HTTP 403 Forbidden y registrar alertas en los logs de seguridad ante cualquier intento de transgresión de ámbito.
- **Consecuencias:** Se elimina la vulnerabilidad IDOR y se preserva la integridad del flujo académico según las atribuciones reglamentarias de cada autoridad docente.

---

## ADR-011: Sanitización Contextual Universal Anti-XSS mediante Helper `e()`
- **Fecha:** 2026-11-02
- **Estado:** Implementada
- **Hallazgo:** `SEC-004`
- **Contexto:** Diversas variables provenientes de la base de datos, sesiones o parámetros de consulta (`$_SESSION['usuario']->nombre`, mensajes de procesadores en redirecciones `?mensaje=...`, listados de roles y usuarios) se renderizaban en el DOM sin codificación HTML adecuada, exponiendo a los usuarios a ataques de Cross-Site Scripting reflejado y almacenado.
- **Decisión:**
  1. Definir en `lib/ControlAcceso.Class.php` la función helper global `e($valor)` implementando `htmlspecialchars($valor, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8')`.
  2. Refactorizar `gui/navbar.php` para imprimir el nombre y rol del usuario mediante `e(...)`.
  3. Escapar todas las variables dinámicas en tablas y formularios de `app/usuarios.php`, `app/roles.php`, `app/permisos.php`, `vista/carreras.php`, `vista/carrera.verPlanes.php` y `vista/profesores.php`.
  4. En los procesadores que retornan mensajes por parámetro URL o alertas de sesión, sanear los valores salientes con `e()` y codificar parámetros con `urlencode()`.
- **Consecuencias:** Se neutraliza la inyección de código JavaScript o etiquetas HTML no deseadas en el contexto del navegador.

---

## ADR-012: Protección Sincronizada contra Falsificación de Peticiones en Sitios Cruzados (Anti-CSRF)
- **Fecha:** 2026-11-02
- **Estado:** Implementada
- **Hallazgo:** `SEC-003`
- **Contexto:** La totalidad de las operaciones de modificación de estado (creación, edición y baja de usuarios, roles, permisos, carreras, planes, profesores y avance de etapas de programas analíticos) utilizaban formularios POST o llamadas AJAX sin ningún token de validación de procedencia, permitiendo que un atacante engañase al navegador de una víctima autenticada para ejecutar acciones inadvertidas.
- **Decisión:**
  1. Incorporar en `ControlAcceso` la infraestructura criptográficamente segura de Anti-CSRF (`random_bytes(32)` almacenado en `$_SESSION['csrf_token']`), con los métodos `obtenerCsrfToken()`, `campoCsrf()`, `validarCsrfToken()` y `requiereCsrf()`.
  2. En `gui/navbar.php`, exponer el token en una etiqueta `<meta name="csrf-token" content="...">` y enlazarlo globalmente a jQuery mediante `$.ajaxSetup({ headers: { 'X-CSRF-Token': ... } })` para proteger todas las solicitudes asíncronas.
  3. Inyectar `ControlAcceso::campoCsrf()` en todos los formularios POST del sistema:
     - ABM de Carreras (`carrera.crear.php`, `carrera.modificar.php`, `carrera.eliminar.php`).
     - ABM de Planes (`plan.crear.php`, `plan.modificar.php`, `plan.eliminar.php`).
     - ABM de Profesores (`profesor.crear.php`, `profesor.modificar.php`, `profesor.eliminar.php`).
     - ABM de Usuarios (`usuario.crear.php`, `usuario.modificar.php`, `usuario.eliminar.php`).
     - ABM de Roles (`rol.crear.php`, `rol.modificar.php`, `rol.eliminar.php`).
     - ABM de Permisos (`permiso.crear.php`, `permiso.modificar.php`, `permiso.eliminar.php`).
     - Carga y actualización de programas (`programa.crear.php`, `programa.modificar.pdf.php`, `subir.programa.formulario.php`).
     - Modales de revisión, subida de firmado, aprobación final y avance en `revisar.programa.pdf.php`.
     - Formulario de envío a revisión en `vista/inicio.php`.
  4. En los respectivos scripts de procesamiento en backend, invocar `ControlAcceso::requiereCsrf()`, rechazando con HTTP 403 Forbidden cualquier solicitud que carezca de un token válido y coincidente con la sesión activa.
- **Consecuencias:** Se bloquean de raíz los ataques de CSRF en toda la plataforma sin afectar la experiencia de usuario ni la suite de pruebas automatizadas.

---

## ADR-013: Mitigación de Compatibilidad y Saneamiento en Dependencias de Terceros (`lib/`)
- **Fecha:** 2026-11-02
- **Estado:** Implementada
- **Hallazgo:** `SEC-013`
- **Contexto:** Componentes heredados en el directorio `lib/` (tales como `PHPMailer 5.x` y `TCPDF`) presentaban errores de sintaxis obsoleta incompatible con PHP 8.2 (acceso a cadenas y arreglos mediante llaves `{}`) y se habían generado carpetas de respaldo huérfanas en el directorio de librerías.
- **Decisión:**
  1. Corregir puntualmente la sintaxis deprecada en `lib/PHPMailer/extras/htmlfilter.php:351` reemplazando `$attary{$attname}` por la notación de corchetes estándar `$attary[$attname]`.
  2. Verificar la eliminación de carpetas de backup redundantes en `lib/` para asegurar un repositorio limpio y consistente.
  3. Planificar la migración estructural a versiones modernas gestionadas mediante Composer para la Fase 4.
- **Consecuencias:** Se restablece la compatibilidad total con PHP 8.2+ eliminando errores fatales de parseo sin requerir una reestructuración de dependencias prematura.

---

## ADR-014: Manejo Seguro de Sesiones y Atributos de Cookies
- **Fecha:** 2026-11-03
- **Estado:** Implementada
- **Hallazgo:** `SEC-007`
- **Contexto:** Por defecto, PHP emite la cookie de sesión (`PHPSESSID`) sin banderas de seguridad (`HttpOnly`, `SameSite=Lax`, `Secure`), dejándola vulnerable a exfiltración mediante Cross-Site Scripting (XSS) y manipulación en peticiones entre sitios. Asimismo, en el cierre de sesión (`app/salir.php`) no se purgaban las variables en memoria ni se eliminaba la cookie en el cliente, permitiendo el reuso potencial de identificadores de sesión.
- **Decisión:**
  1. Centralizar la inicialización de sesiones en `ControlAcceso::iniciarSesionSegura()` utilizando `session_set_cookie_params()` y directivas de configuración previas a `session_start()`:
     - `httponly = true` para denegar acceso a la cookie desde scripts del DOM.
     - `samesite = 'Lax'` para mitigar CSRF cruzado.
     - `secure = true` condicionado a conexiones cifradas HTTPS (`!empty($_SERVER['HTTPS'])` o puerto 443).
     - `session.use_only_cookies = 1` para impedir la propagación de identificadores por query string.
  2. Garantizar la regeneración de identificadores de sesión (`session_regenerate_id(true)`) tras autenticación válida.
  3. En `app/salir.php`, implementar la destrucción integral en tres pasos: purga de `$_SESSION = []`, borrado explícito de la cookie en el navegador con fecha en el pasado (`time() - 42000`) respetando los atributos del dominio/ruta, e invocación a `session_destroy()`.
- **Consecuencias:** Se blinda el ciclo de vida de la sesión contra ataques de secuestro y fijación de sesión tanto en desarrollo como en despliegues institucionales.

---

## ADR-015: Supresión de Errores en Producción y Cabeceras de Seguridad HTTP
- **Fecha:** 2026-11-03
- **Estado:** Implementada
- **Hallazgos:** `SEC-010`, `SEC-016`
- **Contexto:** Múltiples puntos de entrada y endpoints del sistema forzaban `ini_set('display_errors', 1)` de forma estática, provocando la exposición de trazas de pila, rutas locales del servidor y detalles internos ante excepciones. Adicionalmente, el servidor web y los scripts carecían de cabeceras de respuesta que restrinjan la interpretación de tipos MIME erróneos, clickjacking o scripts externos no confiables.
- **Decisión:**
  1. Centralizar el manejo de errores en `ControlAcceso::configurarEntorno()` vinculándolo estrictamente a la variable de entorno `APP_DEBUG` de `.env`: en entornos no locales o con debug desactivado, se fuerza `display_errors = 0` y `display_startup_errors = 0`, asegurando `log_errors = 1` para auditoría interna en logs.
  2. Retirar directivas `ini_set('display_errors', 1)` hardcodeadas en `app/index.php`, `gui/navbar.php` y endpoints AJAX en `lib/consultaAjax/informeGerencial/`.
  3. Inyectar mediante `mod_headers` en el `.htaccess` perimetral raíz (y como defensa en profundidad en PHP) las siguientes cabeceras:
     - `X-Content-Type-Options: nosniff` (previene ataques MIME sniffing).
     - `X-Frame-Options: SAMEORIGIN` (mitiga clickjacking).
     - `Referrer-Policy: strict-origin-when-cross-origin` (controla fuga de rutas internas en cabecera Referer).
     - `Content-Security-Policy`: política funcional equilibrada que autoriza recursos locales propios, scripts y autenticación de Google APIs (`apis.google.com`, `accounts.google.com`), tipografías de Google Fonts y hojas de estilo locales sin comprometer los plugins Bootstrap/jQuery.
  4. Mantener activa la directiva perimetral `Options -Indexes` en `.htaccess` para bloquear la navegación de directorios y el reconocimiento de archivos.
- **Consecuencias:** Se elimina la fuga de información técnica a usuarios finales y atacantes, blindando al navegador contra ataques modernos del lado del cliente.

---

## ADR-016: Mitigación de Exposición de Base de Datos y Endurecimiento de Entorno
- **Fecha:** 2026-11-03
- **Estado:** Implementada
- **Hallazgo:** `SEC-012`
- **Contexto:** En la instalación base de MariaDB/MySQL bajo XAMPP, el servicio escucha por omisión en todas las interfaces de red (`0.0.0.0:3306`), lo que expone el puerto de la base de datos ante eventuales equipos en la red local. Además, se requiere estandarizar lineamientos de hardening para Apache, PHP y MariaDB previo a producción.
- **Decisión:**
  1. Configurar en `c:\xampp\mysql\bin\my.ini` la directiva `bind-address = 127.0.0.1` dentro del bloque `[mysqld]`, asegurando que el motor de base de datos responda exclusivamente a conexiones originadas desde la interfaz loopback local.
  2. Generar el documento técnico [`docs/seguridad/hardening-entorno-xampp.md`](./docs/seguridad/hardening-entorno-xampp.md) que establece lineamientos para menores privilegios de usuarios MySQL, remoción de cuentas anónimas, configuración de `ServerTokens Prod`, `ServerSignature Off`, `expose_php = Off` y checklist de verificación.
- **Consecuencias:** Se neutraliza la exposición del puerto MySQL a vectores de ataque provenientes de la red, facilitando un traspaso seguro hacia la infraestructura de producción.

---

## ADR-017: Gestión Estándar de Dependencias y Autoloading con Composer
- **Fecha:** 2026-11-03
- **Estado:** Implementada
- **Contexto:** El proyecto VASPA carecía de un manifiesto formal de dependencias (`composer.json`), basando la carga de librerías en inclusión manual o rutas fijas en `lib/`. Además, el código legado presentaba inconsistencias sintácticas con PHP 8.2 (notación de llaves para acceso a elementos de arreglos/cadenas en `lib/tcpdf/`) y no existían scripts estandarizados para linting o validación del empaquetado.
- **Decisión:**
  1. Crear `composer.json` especificando versión base PHP `^8.2`, extensiones obligatorias del sistema (`ext-mysqli`, `ext-pdo`, `ext-pdo_mysql`, `ext-mbstring`, `ext-fileinfo`, `ext-json`), y librerías base (`phpmailer/phpmailer: ^6.9`, `vlucas/phpdotenv: ^5.6`).
  2. Configurar autoloading estándar mediante `classmap` abarcando las clases del dominio en `modelo/`, `modeloSistema/`, `controlSistema/`, `lib/` y utilitarios.
  3. Crear el script multiplataforma optimizado `scripts/lint.php` invocable vía `composer lint` que valida sintácticamente con `php -l` el 100% de los archivos PHP del proyecto excluyendo dependencias externas de prueba.
  4. Corregir los 7 accesos con llaves deprecados en `lib/tcpdf/tcpdf_barcodes_1d.php` y `lib/tcpdf/tcpdf_parser.php`, garantizando conformidad absoluta con PHP 8.2+.
- **Consecuencias:** El proyecto adquiere un estándar moderno de empaquetado PHP, interoperabilidad con gestores de paquetes y verificación estricta con `composer validate --strict`.

---

## ADR-018: Contenedorización Multi-Entorno con Docker y Docker Compose
- **Fecha:** 2026-11-03
- **Estado:** Implementada
- **Contexto:** Se requería garantizar la reproducibilidad exacta del entorno de ejecución de VASPA tanto para desarrollo, pruebas automatizadas y despliegue en producción sin depender exclusivamente de una instalación local de XAMPP.
- **Decisión:**
  1. Crear `Dockerfile` basado en la imagen oficial `php:8.2-apache`, configurando las extensiones requeridas (`mysqli`, `pdo_mysql`, `mbstring`, `fileinfo`, `gd`, `zip`, `opcache`), habilitando los módulos Apache `mod_rewrite`, `mod_headers` y `ssl`, y aplicando directivas estrictas de seguridad (`ServerTokens Prod`, `ServerSignature Off`, `expose_php = Off`, `display_errors = Off`).
  2. Crear `.dockerignore` excluyendo rigurosamente secretos (`.env`), directorios de agentes, dependencias de Node.js, artefactos de pruebas y volcados de bases de datos.
  3. Crear `docker-compose.yml` para orquestar los servicios `app` (VASPA web en puerto configurable `8080`) y `db` (MariaDB 10.6 en puerto host `3307` con inicialización automática desde `scriptBD/` montado en `/docker-entrypoint-initdb.d/`), persistencia de volúmenes para base de datos y archivos PDF, y healthchecks para sincronización de arranque.
- **Consecuencias:** Cualquier desarrollador o servidor puede desplegar la infraestructura completa de VASPA mediante un único comando `docker compose up -d`, asegurando paridad de entornos y aislamiento de servicios.

---

## ADR-019: Pipeline Automatizado de Integración Continua (CI/CD) con GitHub Actions y Suite E2E Renovada
- **Fecha:** 2026-11-03
- **Estado:** Implementada
- **Contexto:** Para evitar regresiones de código y vulnerabilidades en futuras iteraciones, es necesario contar con un pipeline automatizado de integración continua que valide sintaxis, reglas de seguridad y ejecución de pruebas de extremo a extremo (E2E) en cada cambio.
- **Decisión:**
  1. Crear el flujo de trabajo en `.github/workflows/ci.yml` con ejecución en eventos `push` y `pull_request` sobre ramas principales (`main`, `master`, `develop`).
  2. Implementar 4 jobs modulares:
     - `php-lint-and-composer`: Validación estricta de `composer.json` y linting sintáctico total mediante `php scripts/lint.php`.
     - `security-audit`: Verificación de ausencia de archivos de secretos `.env`, presencia de `.env.example` y existencia de todos los archivos perimetrales `.htaccess`.
     - `docker-build`: Construcción y verificación de la imagen de producción/desarrollo desde `Dockerfile`.
     - `e2e-playwright-tests`: Despliegue de servicio MariaDB efímero, inicialización de esquemas `scriptBD/`, arranque de servidor web PHP y ejecución completa de la suite Playwright.
  3. Renovar y expandir la suite de pruebas E2E incorporando el módulo `tests/e2e/specs/10-seguridad-endurecimiento.spec.js` con 5 nuevos casos de prueba automatizados (`CP-E2E-36` a `CP-E2E-40`), alcanzando 40 pruebas automatizadas que cubren exhaustivamente cabeceras de seguridad, flags de sesión, bloqueo de scripts CLI, denegación perimetral a bases de datos y protección Anti-CSRF.
- **Consecuencias:** Se establece una garantía continua de calidad, estabilidad y seguridad respaldada por pruebas automatizadas y trazabilidad completa.

---

## ADR-020: Integración Retrocompatible de PHPMailer 6.12, TCPDF 6.11 y jQuery 3.7.1 (`SEC-013`)
- **Fecha:** 2026-11-04
- **Estado:** Implementada
- **Hallazgo:** `SEC-013`
- **Contexto:** Tras crear `composer.json`, las vistas y clases de envío de correo y generación de PDF seguían apuntando a las copias antiguas en `lib/PHPMailer` (v5.2), `lib/tcpdf` (v6.2) y `lib/JQuery/jquery-3.3.1.js` (v3.3.1). Cambiar el nombre de archivo de jQuery o reescribir todas las instanciaciones `new PHPMailer` implicaba tocar decenas de vistas innecesariamente.
- **Decisión:**
  1. Instalar vía Composer `phpmailer/phpmailer` (`v6.12.0`), `tecnickcom/tcpdf` (`v6.11.4`) y `vlucas/phpdotenv` (`v5.8.0`), versionando `composer.lock`.
  2. Adaptar `lib/PHPMailer/PHPMailerAutoload.php` para que cargue `vendor/autoload.php` y declare `class_alias` de `\PHPMailer\PHPMailer\PHPMailer` a `PHPMailer`, actualizando transparentemente toda la aplicación a PHPMailer 6.12 sin romper código existente.
  3. Actualizar `modeloSistema/MYPDF.php` para cargar `vendor/tecnickcom/tcpdf/tcpdf.php` cuando esté disponible.
  4. Actualizar `lib/JQuery/jquery-3.3.1.js` in-place con el código oficial de **jQuery v3.7.1**, eliminando las vulnerabilidades de Prototype Pollution/XSS sin romper los `<script src>` de las vistas.
- **Consecuencias:** `composer audit` reporta 0 vulnerabilidades y la aplicación ejecuta las últimas versiones estables de PHPMailer, TCPDF y jQuery con compatibilidad total.

---

## ADR-021: Soporte de Múltiples Correos Institucionales (Secretaría + Vinculación) para el Rol Vinculación Académica
- **Fecha:** 2026-11-05
- **Estado:** Implementada
- **Contexto:** El usuario con rol **Vinculación Académica** (`id_rol = 11`) representa institucionalmente tanto a **Secretaría Académica** como a **Vinculación Académica**. El formulario de alta y modificación de usuarios solo admitía un único correo con regex estricta `^[a-z]+@uarg.unpa.edu.ar$`, y tanto el login (`ControlAcceso.Class.php`) como las notificaciones (`notificacionCircuitoVaspa.php`) operaban sobre un único string de correo.
- **Decisión:**
  1. En `app/usuario.crear.php` y `app/usuario.modificar.php`, detectar dinámicamente la selección del rol **Vinculación Académica** para exigir **al menos 2 correos institucionales** (`@uarg.unpa.edu.ar`) con posibilidad de agregar correos institucionales adicionales, permitiendo caracteres válidos de cuentas institucionales (`^[a-zA-Z0-9._%+-]+@uarg\.unpa\.edu\.ar$`).
  2. En `app/usuario.crear.procesar.php` y `app/usuario.modificar.procesar.php`, validar en backend que cuando el rol es Vinculación Académica se reciban mínimo 2 correos institucionales distintos, comprobar que ninguno colisione con correos ya asignados a otros usuarios, y persistirlos normalizados (`correo1@uarg.unpa.edu.ar, correo2@uarg.unpa.edu.ar`) en la columna `usuario.email` (`VARCHAR(255)`), manteniendo total compatibilidad con el esquema de base de datos actual.
  3. En `lib/ControlAcceso.Class.php` (`UsuarioSesion::buscarUsuarioBd()`), admitir coincidencia exacta o búsqueda sobre listas de correos separados por coma/punto y coma, permitiendo que tanto Secretaría Académica como Vinculación Académica inicien sesión con su propio correo institucional.
  4. En `lib/notificacionesMail/notificacionCircuitoVaspa.php`, implementar `normalizarDestinatarios()` y `obtenerDestinatariosVA()` para que todas las notificaciones dirigidas a Vinculación Académica / Secretaría Académica se envíen a todos los correos institucionales asociados al rol.
- **Consecuencias:** El rol de Vinculación Académica soporta de extremo a extremo (ABM, login y notificaciones por correo) al menos 2 correos institucionales representando a Secretaría y Vinculación sin requerir migraciones destructivas de base de datos.

---

## ADR-022: Despacho Automático del Programa Aprobado a Educación a Distancia / Rectorado y Biblioteca en el Cierre del Circuito
- **Fecha:** 2026-11-05
- **Estado:** Implementada
- **Contexto:** Al finalizar el circuito de aprobación (Paso 5: Firma Final de Vinculación Académica), el sistema únicamente enviaba el correo de aprobación final al profesor responsable. Se requiere que en ese último paso el programa aprobado se envíe automáticamente también a **Educación a Distancia / Rectorado** (`rfarias@unpa.edu.ar`) y a **Biblioteca** (`biblioteca@uarg.unpa.edu.ar`).
- **Decisión:**
  1. Incorporar las constantes `MAIL_EDUCACION_DISTANCIA` (`rfarias@unpa.edu.ar`) y `MAIL_BIBLIOTECA` (`biblioteca@uarg.unpa.edu.ar`) en `constantesMail.php` y `.env.example`.
  2. Extender `notificacionCircuitoVaspa::enviarCorreo()` para admitir adjuntos (`$mail->addAttachment()`) del archivo PDF final firmado.
  3. Actualizar `notificacionCircuitoVaspa::notificarAprobacionFinal()` y `notificacionProgramaAprobadoDesaprobado.php` para que, al confirmarse la aprobación definitiva, se despache automáticamente el programa aprobado (con su archivo PDF adjunto y enlace de descarga) a `rfarias@unpa.edu.ar` y `biblioteca@uarg.unpa.edu.ar`.
- **Consecuencias:** Cada vez que un programa alcanza la aprobación final en el último paso del circuito, Educación a Distancia / Rectorado y Biblioteca reciben automáticamente el programa aprobado.

---

## ADR-023: Adopción de la Identidad Visual Institucional UNPA-UARG (`SIT UNPA-UARG`)
- **Fecha:** 2026-11-12
- **Estado:** Implementada
- **Contexto:** Se solicitó alinear el diseño visual de VASPA con el estándar institucional de los sistemas de la UNPA-UARG (como `eRecibo UARG` — `SIT UNPA-UARG`), además de corregir los selectores de filtros que se veían desalineados por el bloqueo de CDN externo en CSP.
- **Decisión:**
  1. Reemplazar todas las referencias externas a `cdnjs.cloudflare.com` (`popper.min.js`, `bootstrap-select.min.css`, `bootstrap-select.min.js`) por las copias locales en `lib/popper/` y `lib/bootstrap-select/` en las 14 vistas del sistema.
  2. Rediseñar `lib/css/premium.css`, `gui/navbar.php`, `gui/footer.php`, `app/index.php` y `vista/inicio.php` siguiendo la paleta y estructura oficial de **SIT UNPA-UARG**:
     - Barra superior oscura (`#1d262d`) con línea inferior verde lima institucional (`#9ab300`), título `VASPA UARG`, subtítulo `SIT UNPA-UARG` y pestañas activas/hover en bloque verde lima (`#9ab300`).
     - Fondo general gris claro plano (`#f2f2f2`) y tarjetas blancas rectangulares (`#ffffff`, `border-radius: 2px`, sombra suave) con títulos en azul marino institucional (`#003366`) y subtítulos de sección en azul celeste (`#0088cc`).
     - Pie de página institucional oscuro (`#1d262d`) con borde superior verde lima (`#9ab300`), leyenda `© Servicio de Informática y Telecomunicaciones (SIT) - UARG` y enlaces institucionales (`Portal UARG :: Manual de Uso`).
- **Consecuencias:** Todo el sistema VASPA comparte la misma estética institucional de los sistemas oficiales de la UNPA-UARG sin romper ningún flujo funcional ni prueba automatizada E2E.

---

## ADR-024: Rediseño Ejecutivo del Dashboard Gerencial y Exportación Avanzada a Excel (OpenXML) y PDF (Gráficos Incrustados)
- **Fecha:** 2026-11-12
- **Estado:** Implementada
- **Contexto:** Se solicitó evolucionar el Dashboard de Informes Gerenciales (`vista/informeGerencial.programas.php`) y sus reportes descargables en **PDF** y **Excel** para que adopten una presentación ejecutiva tipo *Dashboard Financiero / DRE Detallado*, con bloques KPI coloreados por estado, gráficos con porcentajes e informes exportados con diseño tabular coloreado.
- **Decisión:**
  1. Rediseñar las tarjetas `.kpi-card` en pantalla con fondos diferenciados por estado semafórico (verde para Aprobados, rosa/rojo para Sin PDF, cian para Con PDF, azul para En Revisión, amarillo para Devueltos, rojo para En Atraso) e indicadores porcentuales secundarios.
  2. Capturar la representación PNG en base64 (`chart.getImageURI()`) de los gráficos de Google Charts (Dona y Barras Comparativas) al finalizar su renderizado en las pestañas *Por Carrera* y *Por Profesor Responsable*, e incrustarlos directamente dentro del documento `pdfmake` junto con la grilla 2x4 de tarjetas KPI coloreadas y la tabla detallada con celdas semafóricas.
  3. Extender el `customize` de `excelHtml5` mediante `personalizarExcelEjecutivo(xlsx, config)`, inyectando definiciones de fuentes, rellenos (`<fills>`) y estilos (`<cellXfs>`) en `styles.xml` para generar una hoja de cálculo con encabezado oscuro institucional (`#1D262D`), resumen ejecutivo de KPIs coloreados, anchos de columna personalizados y coloreado condicional automático en cada fila de las 3 pestañas (*Por Carrera*, *Por Profesor* e *Historial 5 Años*).
- **Consecuencias:** Los reportes exportados en Excel y PDF reflejan fielmente el diseño visual del Dashboard Ejecutivo sin requerir librerías pesadas adicionales en el servidor.

---

## ADR-025: Rebranding Integral del Sistema de VASPA a TRAZA (*Sistema de Trazabilidad de Programas Analíticos*)
- **Fecha:** 2026-11-27
- **Estado:** Implementada
- **Contexto:** Tras culminar la modernización integral, el circuito secuencial de 5 etapas con trazabilidad completa, el endurecimiento de seguridad, la contenedorización Docker y la suite de pruebas E2E (2025–2026), se definió adoptar la nueva identidad oficial **TRAZA — Sistema de Trazabilidad de Programas Analíticos**, diferenciándola claramente del proyecto base histórico de 2018 (VASPA).
- **Decisión:**
  1. Actualizar la identidad del sistema en todas las capas:
     - **Constantes y rutas URL**: `Constantes::NOMBRE_SISTEMA = "TRAZA"`, `Constantes::NOMBRE_SISTEMA_COMPLETO = "Sistema de Trazabilidad de Programas Analíticos"`, `APPDIR = "traza"`, `APPURL = "http://localhost/traza"`, `WEBROOT = "/var/www/html/traza/"`, `BD_SCHEMA = "bdgef_traza"`.
     - **Base de datos y scripts SQL**: Renombrar los scripts oficiales a `scriptBD/02_ESTRUCTURA - bdgef_traza.sql`, `scriptBD/03_DATOS - bdgef_traza.sql` y `scriptBD/04_migracion_circuito_traza.sql`, actualizando el esquema por defecto a `bdgef_traza` en `BDConexion.Class.php`, `BDConexionSistema.Class.php`, `.env.example`, `.gitignore`, `docker-compose.yml` y `.github/workflows/ci.yml`.
     - **Interfaz visual y reportes**: Actualizar `app/index.php`, `gui/navbar.php`, `gui/navbar2.php`, `gui/footer.php`, `vista/panelVA.php`, `vista/informeGerencial.programas.php`, `generarReporteGerencial.php`, `lib/consultaAjax/informeGerencial/`, `modeloSistema/MYPDF.php`, `lib/css/premium.css` y el isotipo (`lib/img/TRAZA_isotipo.png`, eliminando logos heredados con texto VASPA).
     - **Notificaciones por correo y controladores**: Renombrar `lib/notificacionesMail/notificacionCircuitoVaspa.php` a `lib/notificacionesMail/notificacionCircuitoTraza.php` (clase `notificacionCircuitoTraza`), actualizar las 8 invocaciones en `controlSistema/` y `cron/avisoRetrasoCircuito.php`, asuntos `TRAZA:` y plantillas HTML de correo.
     - **Infraestructura y QA**: Actualizar `Dockerfile`, `docker-compose.yml` (`traza-app`, `traza-db`, `traza-net`, volúmenes `traza_*`), `composer.json` (`uarg-unpa/traza`), `.htaccess`, `.github/workflows/ci.yml` y la suite E2E en `tests/e2e/` (con `PLAYWRIGHT_BASE_URL` y rutas portables `__DIR__` en helpers PHP).
  2. Publicar el repositorio completo y su documentación navegable bajo la nueva marca en Google Drive dentro de la carpeta compartida institucional (`SISTEMA DE GESTIÓN DE PROGRAMA ANALÍTICOS / TRAZA - Sistema de Trazabilidad de Programas Analíticos (2025-2026)`).
- **Consecuencias:** Toda la base de código, despliegue Docker/XAMPP, base de datos, correos, reportes ejecutivos y documentación responden de forma unificada a la identidad **TRAZA**. Para despliegues en XAMPP local, la carpeta en `htdocs/` debe llamarse `traza` (o ajustar `APP_URL` y `DB_NAME` en `.env` si se mantiene temporalmente una ruta heredada).

---

## ADR-026: Reparación del Pipeline CI/CD E2E (Apache Real en `/traza`, SQL Consolidado Compatible MariaDB y Helper Multiplataforma)
- **Fecha:** 2026-11-27
- **Estado:** Implementada
- **Contexto:** El job `e2e-playwright-tests` de GitHub Actions fallaba a los 37 segundos por cuatro causas combinadas: (1) `scriptBD/02_ESTRUCTURA` tenía el esquema heredado de 2018 sin las tablas del circuito ni usuarios unificados y `04_migracion` carecía de `USE bdgef_traza;`; (2) `actions/setup-node@v4` referenciaba `tests/e2e/package-lock.json` inexistente en Git; (3) `tests/e2e/helpers/db.helper.js` hardcodeaba `c:\xampp\php\php.exe` (Windows); y (4) el servidor `php -S 127.0.0.1:8000` no procesa `.htaccess` ni coincide con `http://localhost/traza/`.
- **Decisión:**
  1. Consolidar `scriptBD/02_ESTRUCTURA - bdgef_traza.sql` (24 tablas completas), `scriptBD/03_DATOS - bdgef_traza.sql` (28 usuarios y datos de referencia) y `scriptBD/04_migracion_circuito_traza.sql` (idempotente con `USE bdgef_traza;`) con collations compatibles con MariaDB 10.6+ y MySQL 8/9.
  2. Hacer `tests/e2e/helpers/db.helper.js` multiplataforma (`process.env.PHP_BIN || (win32 ? xampp : 'php')`).
  3. Actualizar `.github/workflows/ci.yml` para instalar dependencias Composer, quitar el cache de `package-lock.json` ausente y ejecutar Apache 2.4 + PHP 8.2 real vía Docker en `http://localhost/traza/` (`--network host`) para validar todas las reglas `.htaccess` y las 41 pruebas Playwright.
- **Consecuencias:** Los 4 jobs del pipeline CI/CD de GitHub Actions (`php-lint-and-composer`, `security-audit`, `docker-build` y `e2e-playwright-tests`) reproducen fielmente el entorno real de producción y permiten instalación limpia desde `scriptBD/`.

---

## ADR-027: Normalización de Identificadores de Tablas SQL a Minúsculas y Rutas `require/include` Case-Sensitive para Compatibilidad Linux / Docker
- **Fecha:** 2026-11-27
- **Estado:** Implementada
- **Contexto:** Al ejecutarse la suite E2E sobre MariaDB 10.6 en Ubuntu (GitHub Actions Run #5, donde `lower_case_table_names = 0` por defecto), 12 de las 41 pruebas fallaron porque 37 archivos PHP heredados de 2018 ejecutaban consultas SQL con nombres de tablas en MAYÚSCULAS (`SELECT * FROM ASIGNATURA`, `CARRERA`, `PLAN`, `DEPARTAMENTO`, `PROFESOR`, `PROGRAMA`, `PLAN_ASIGNATURA`, `LIBRO`, `REVISTA`, `RECURSO`, `OTRO_MATERIAL`), mientras que las tablas físicas en `bdgef_traza` están definidas en minúsculas. Adicionalmente se detectó un `require` con discrepancia de capitalización (`BDconexionSistema.Class.php` en `vista/subir.programa.procesar.php`).
- **Decisión:**
  1. Normalizar las 96 referencias de nombres de tablas SQL en los 37 archivos PHP (`modeloSistema/`, `controlSistema/`, `vista/`, `lib/consultaAjax/`, `gestionarBibliografia/`) estrictamente a minúsculas para coincidir con el esquema real `bdgef_traza`.
  2. Corregir la capitalización en `vista/subir.programa.procesar.php` a `BDConexionSistema.Class.php`.
- **Consecuencias:** **TRAZA** es 100% compatible con servidores Linux LAMP, Docker y MariaDB/MySQL con `lower_case_table_names = 0` sin requerir excepciones de configuración en el motor de base de datos.

## ADR-028: Alineación Integral de los 7 Requerimientos Funcionales del Circuito, Reporte 5 Años por Escuela y Acceso Público Seguro de Programas Aprobados
- **Fecha:** 2026-11-27
- **Estado:** Implementada
- **Contexto:** Al auditar el sistema y su documentación frente a los 7 requerimientos funcionales definidos con Vinculación Académica, se identificaron cinco brechas puntuales: (1) `Profesor::obtenerAsignaturasDePlanVigente()` filtraba materias por año de vigencia del plan de estudio, pudiendo ocultar asignaturas cuyos planes estuvieran vencidos; (2) la pestaña *Historial de Presentaciones (5 Años)* filtraba por Carrera y Docente pero carecía de selector y columna por **Escuela**; (3) la pantalla `vista/revisar.programa.pdf.php` había retirado el botón de comentario **sin aprobar ni desaprobar** y exhibía el comentario de aprobación también al Director de Departamento; (4) el envío final de cierre despachaba a Profesor, `rfarias@unpa.edu.ar` (EaD UARG / Rectorado) y `biblioteca@uarg.unpa.edu.ar` sin copiar a los correos del rol unificado **Secretaría Académica / Vinculación Académica**; y (5) el botón de descarga incluido en el correo apuntaba a `vista/programa.descargarPDF.php` sin `&tipo=pdf` y exigiendo login (impidiendo el acceso directo de Biblioteca y EaD/Rectorado), mientras que `ManejadorProgramaPDF` exigía `aprobado_escuela = 1` omitiendo materias institucionales o en vacancia en la portada pública.
- **Decisión:**
  1. **Independencia de Planes de Estudio:** Modificar `modeloSistema/Profesor.Class.php` para retornar todas las asignaturas activas del profesor sin filtrar por fechas de plan de estudio, reafirmando que los planes no influyen en el circuito.
  2. **Reporte de 5 Años por Escuela, Carrera y Docente:** Incorporar selector `#escuelaHist` (tabla `escuela`) en `vista/informeGerencial.programas.php` y filtro `a.idEscuela` + columna **Escuela** en `lib/consultaAjax/informeGerencial/reporteHistorial5Anios.php` y exportaciones Excel/PDF.
  3. **Comentarios en los 3 Estados (Exclusivo Escuela y VA):** Reincorporar en `vista/revisar.programa.pdf.php` el modal `#modalSoloComentario` (*Sin aprobar ni desaprobar*) exclusivamente para Escuela y Vinculación Académica con casilla opcional `habilitarReentrega` (Opción A) y notificación por correo al profesor; ocultar y bloquear en backend (`programa.actualizar.pdf.php`, `programa.revisar.actualizar.estado.pdf.php`) los comentarios de aprobación y sin cambio de estado para el rol Director de Departamento; mostrar las observaciones recientes al docente en `vista/asignaturasDeProfesor.php`.
  4. **Cierre y Distribución Final Completa:** Incluir `obtenerDestinatariosVA()` (Secretaría Académica + Vinculación) junto con `rfarias@unpa.edu.ar` (EaD UARG / Rectorado) y `biblioteca@uarg.unpa.edu.ar` en `notificacionCircuitoTraza::obtenerDestinatariosFinales()`.
  5. **Almacenamiento y Acceso Público Seguro para Entidades Externas:** Habilitar en `vista/programa.descargarPDF.php` la descarga pública sin login **exclusivamente** para programas PDF con aprobación definitiva (`aprobado_va_firma = 1` o triple aprobación histórica), manteniendo `verificaLogin()` y RBAC para borradores/en revisión; corregir `$downloadUrl` agregando `&tipo=pdf`; y actualizar `controlSistema/ManejadorProgramaPDF.php` para publicar en portada todo programa con `aprobado_va_firma = 1` (incluyendo institucionales y vacantes).
- **Consecuencias:** Los 7 requerimientos quedan 100% cubiertos tanto en el código ejecutable (con validación en pruebas E2E) como en toda la documentación oficial (`README.md`, `DOCUMENTACION_TECNICA.md`, `Especificación de requerimientos funcionales.pdf`, `Manual de Uso` y PDFs institucionales).

## ADR-029: Corrección Visual Global de DataTables / `bootstrap-select`, Pestañas de Revisión y Monitoreo del Circuito + Cobertura Exhaustiva de Pantallas (48 E2E)
- **Fecha:** 2026-11-29
- **Estado:** Implementada
- **Contexto:** Al auditar visual y funcionalmente la totalidad de las 48 pantallas activas y botones internos del sistema, se detectaron cuatro incidencias: (1) en las tablas DataTables, `.card-premium select.form-control` aplicaba padding vertical excesivo sobre `.dataTables_length select`, recortando verticalmente el número `10` en *«Mostrar [10] registros»*; (2) la regla `.bootstrap-select { width: 100% !important }` pisaba el ancho calculado en línea del contenedor flotante `.bs-container` cuando se usa `data-container="body"`, expandiendo los menús desplegables a todo el ancho de la pantalla y generando desplazamiento horizontal (además de dobles paréntesis `((...))` en `planesDeCarrera.php`); (3) en `lib/consultaAjax/revisarPrograma/tablaProgramasAsignaturas.php`, el rol Director de Escuela se asignaba como `'DEscuela'` pero se comparaba contra `'Director de Escuela'` (vaciando su pestaña *Pendientes de Revisión*) y no contemplaba materias institucionales en *Pendientes Acreditación (1° Paso)*; y (4) `vista/monitoreo.circuito.php` filtraba asignaturas por vigencia de planes cuando no se elegía plan, carecía de `premium.css` y omitía tokens Anti-CSRF en los formularios de vacancia, reentrega, aviso manual y ocultamiento.
- **Decisión:**
  1. **UI Global (`lib/css/premium.css` y `planesDeCarrera.php`):** Excluir selectores compactos de DataTables de la regla genérica y dar estilo dedicado a `.dataTables_length select` (`height: 36px`, `min-width: 74px`, `width: auto`); excluir `.bs-container` de `width: 100% !important` para preservar el ancho exacto del botón selector sin desbordar el viewport; limpiar paréntesis duplicados en `planesDeCarrera.php`.
  2. **Pestañas de Revisión (`vista/revisar.programas.php` y `tablaProgramasAsignaturas.php`):** Corregir cabecera a `UTF-8`, inicializar DataTables en las 5 tablas de pestañas, corregir la comparación de rol `DEscuela`/`Director de Escuela` y contemplar asignaturas institucionales en *Pendientes Acreditación (1° Paso)* y `getStatusInfo()`.
  3. **Monitoreo del Circuito (`vista/monitoreo.circuito.php` y controladores `programa.vacancia.php`, `programa.habilitar.reentrega.php`, `programa.aviso.manual.php`, `programa.ocultar.asignatura.php`):** Retirar el filtro por vencimiento de plan (agrupando planes con `GROUP_CONCAT` sin duplicar filas), incorporar `premium.css` y agregar protección Anti-CSRF (`campoCsrf()` / `requiereCsrf()`).
  4. **Cobertura Exhaustiva (`tests/e2e/specs/12-cobertura-pantallas-y-enlaces.spec.js`):** Agregar 4 pruebas (`CP-E2E-44` a `CP-E2E-47`) verificando clics reales sobre menús y botones internos de todas las pantallas, geometría de DataTables y `bootstrap-select`, las 5 pestañas de `revisar.programas.php` y la tabla + switch de Vacancia de `monitoreo.circuito.php` (48 pruebas E2E en total).
- **Consecuencias:** Interfaz sin recortes ni desbordes horizontales en todas las vistas, pestañas de revisión y monitoreo 100% operativos y protegidos con CSRF, y cobertura automatizada de las 48 pantallas activas.

## ADR-030: Identidad Visual Vectorial (SVG) del Logo e Isotipo Oficial de TRAZA
- **Fecha:** 2026-12-01
- **Estado:** Implementada
- **Contexto:** Hasta el momento la barra de navegación (`gui/navbar.php`) y la portada (`app/index.php`) utilizaban un ícono rasterizado genérico de libro abierto (`lib/img/TRAZA_isotipo.png`) heredado de VASPA que no representaba la identidad propia de **TRAZA** ni su circuito de revisión y firma de programas analíticos, además de carecer de favicon vectorial y de variantes claras/oscuras para documentación e informes.
- **Decisión:**
  1. Adoptar un **isotipo vectorial geométrico en SVG puro** (Variante 2B — Opción B *Estilográfica Esbelta*) compuesto por un documento académico blanco con esquina doblada, capa trasera azul institucional (`#0088cc`), firma fluida y estilográfica esbelta inclinada a 45° en verde lima institucional (`#9ab300`) con contorno separador pizarra (`#1d262d`).
  2. Proveer el paquete completo de 5 archivos SVG en `lib/img/` (`traza-isotipo.svg`, `traza-logo-oscuro.svg`, `traza-logo-claro.svg`, `traza-logo-horizontal-oscuro.svg`, `traza-logo-horizontal-claro.svg`).
  3. Integrar `traza-isotipo.svg` en `gui/navbar.php` y `app/index.php` (navbar, footer y favicon SVG global en pestaña de navegador), preservando `TRAZA_isotipo.png` en disco por retrocompatibilidad.
- **Consecuencias:** Identidad gráfica propia, nítida en cualquier resolución (Retina, 4K, impresión PDF y favicon 16 px), coherente con la paleta institucional UNPA-UARG (`#1d262d`, `#9ab300`, `#0088cc`) y con peso mínimo en disco (< 2 KB por archivo).

## ADR-031: Jurisdicción Dinámica por Escuela/Departamento, Doble Rol Director+Profesor, Candado `MAIL_REDIRECT_ALL` y Preparación de Datos Productivos
- **Fecha:** 2026-12-01
- **Estado:** Implementada
- **Contexto:** Al auditar la base de datos `bdgef_traza` y el Excel oficial de Google Drive de cara a la implementación real en la UNPA-UARG, se detectaron tres brechas críticas: (1) la tabla `usuario` carecía de columnas `idEscuela` e `idDepartamento`, lo que impedía aislar las bandejas y notificaciones entre los **13 Directores de Escuela** (con `notificarEnvioAEscuela()` enviando siempre con `LIMIT 1`); (2) los 15 directores (2 de Departamento + 13 de Escuela) también son profesores responsables de asignaturas y accederán con su correo personal `@uarg.unpa.edu.ar`, requiriendo doble rol operativo; y (3) era necesario cargar las 507 asignaturas, 24 planes, 21 carreras y 165 docentes en entorno local sin riesgo de enviar correos a direcciones institucionales reales durante las pruebas previas al despliegue.
- **Decisión:**
  1. **Esquema y Doble Rol:** Agregar `usuario.idEscuela` y `usuario.idDepartamento` (`scriptBD/05_migracion_jurisdiccion_y_doble_rol.sql`), priorizar el rol directivo en `UsuarioSesion::setRoles()` permitiendo coexistencia con el rol `Profesor`, habilitar «Mis Asignaturas» mediante `ControlAcceso::tieneRol(ROL_PROFESOR)` y filtrar estrictamente por `idEscuela`/`idDepartamento` en bandejas, tablas de revisión, control Anti-IDOR y notificaciones por correo.
  2. **Candado de Seguridad para Pruebas (`MAIL_REDIRECT_ALL`):** Implementar en `notificacionCircuitoTraza::enviarCorreo()` una redirección obligatoria cuando `MAIL_REDIRECT_ALL` está definida en `.env`, sumada a la carga local con alias `esstefaniamendez+<usuario>@gmail.com`, mientras se entrega `scriptBD/06_carga_datos_produccion.sql` y el Excel actualizado en Drive con los correos reales `@uarg.unpa.edu.ar` para el pase definitivo a producción.
  3. **Reglas de Normalización de Datos:** Asignar `076` (Tec. Acompañamiento Terapéutico) a Escuela 1 (Enfermería), marcar `0012`, `1107`, `1108`, `0901` y `4090` como institucionales (`es_institucional = 1`), asignar `1622 Cálculo Numérico` a `jnaguil` (CNE), unificar `1221 Estadística` en **Ciencias Exactas y Naturales** conservando a ambas responsables (`msandoval` y `mforchino`, ambas de CNE), normalizar los 165 docentes desde las Disposiciones `07/26` (CNE) y `034/2026` (DCS), y asignar códigos provisorios `S001..S005` (`char(4)`) a los 5 seminarios sin código SIU.
  4. **Depuración de Permisos Obsoletos:** Eliminar de BD, migración SQL (`05_migracion_jurisdiccion_y_doble_rol.sql`) y `PermisosSistema` los 4 permisos heredados de VASPA (`Gestionar Programa`, `Gestionar Bibliografia`, `Seguir Programa` y `Carga Masiva Programas`), migrando seguimiento a `PERMISO_REVISAR_PROGRAMA` y deshabilitando con HTTP 410 las vistas legadas de bibliografía y carga masiva.
- **Consecuencias:** TRAZA queda estructuralmente listo para operar con los 13 Directores de Escuela y 2 Directores de Departamento con sus correos institucionales y doble rol docente, garantizando aislamiento de jurisdicción y cero fugas de correo durante pruebas locales.

## ADR-032: Restricción Exclusiva a Planes de Estudio Actuales y Control de Plazos por Cuatrimestre (`RF-28`)
- **Fecha:** 2026-12-08
- **Estado:** Implementada
- **Contexto:** Tras la normalización del catálogo productivo (24 planes y 507 asignaturas), se detectó que 3 carreras (`016` Analista de Sistemas, `069` Ingeniería Química y `072` Licenciatura en Sistemas) coexistían con planes anteriores (`016P1`, `069P1`, `072P1`) y planes actuales `2023` (`016P2`, `069P2`, `072P2`), exponiendo 24 materias exclusivas de planes viejos para carga de programas. En paralelo, Vinculación Académica definió oficialmente el calendario institucional del requerimiento `RF-28`: **1.° cuatrimestre (y anuales) del 30 de noviembre al 30 de marzo**, y **2.° cuatrimestre del 30 de junio al 31 de agosto**.
- **Decisión:**
  1. **Solo Planes Actuales en Todo el Sistema:** Marcar en BD (`scriptBD/07_migracion_planes_actuales_y_plazos.sql`) como finalizados (`anio_fin = 2022`) los planes viejos reemplazados por planes más recientes, depurarlos junto con sus 24 materias exclusivas de `scriptBD/06_carga_datos_produccion.sql` (quedando 21 planes vigentes y 483 asignaturas) y restringir con `plan.anio_fin IS NULL` y `PlazoHelper::sqlCondicionAsignaturaPlanVigente()` todas las vistas, selectores y controladores (carga del Profesor, Buzón de Inicio, Revisar Programas, Monitoreo, Gestión de Planes, Materias por Carrera, Asociar Profesores, Informe Gerencial / Reporte 5 Años y Consulta Pública).
  2. **Cuatrimestre por Asignatura (`asignatura.cuatrimestre`):** Incorporar `ENUM('1','2','A') NOT NULL DEFAULT '1'` (`1.° Cuatrimestre`, `2.° Cuatrimestre`, `Anual`), poblar oficialmente los regímenes de las 483 asignaturas vigentes a partir de las afectaciones 2026 (**Disp. N° 034/2026 DCS** y **Disp. N° 07/26 CNE**: 266 de 1.° cuatrimestre, 173 de 2.° cuatrimestre y 44 anuales, con las anuales utilizando el plazo del 1.° cuatrimestre) y habilitar su edición por VA/Admin en `vista/carreras.materias.php` (tabla y modal de creación).
  3. **Control de Plazos Configurable y Excepciones (`lib/PlazoHelper.Class.php`):** Almacenar las ventanas en `configuracion_sistema` (`11-30` a `03-30` y `06-30` a `08-31`), bloquear la carga inicial fuera de plazo en frontend y backend (`programa.crear.php` y `programa.crear.procesar.pdf.php`), mantener siempre habilitadas las correcciones de programas **Devueltos al Profesor** y **Borradores / Reentregas habilitadas por VA**, y proveer a VA desde `vista/monitoreo.circuito.php` un modal de configuración de fechas (`programa.configurar.plazos.php`) y un botón de habilitación excepcional por asignatura (`programa.habilitar.plazo.php`).
- **Consecuencias:** Se actualiza parcialmente `ADR-028` (punto 1 sobre planes de estudio): los planes viejos dejan de figurar y admitir carga en todo el sistema, y `RF-28` pasa a estado **Implementado** con control efectivo en tiempo real, flexibilidad administrativa para VA y trazabilidad visual para docentes.
