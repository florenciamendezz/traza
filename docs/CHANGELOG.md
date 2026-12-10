# Registro de Cambios (Changelog) — TRAZA (ex VASPA)

Todos los cambios relevantes realizados en este proyecto (remediaciones de seguridad, mejoras funcionales, pruebas, rebranding y configuración) se documentan en este archivo en orden cronológico inverso.

---

## [2026-12-09] — Documentación Integral de Versionado del Sistema (`VERSIONADO.md`)

### Creado / Modificado
- **Matriz e Inventario de Versionado (`VERSIONADO.md`)**:
  - Creado documento integral `VERSIONADO.md` con el relevamiento verificado de todo el versionado utilizado en **TRAZA**:
    - Matriz de runtimes y servidores (Entorno local XAMPP: PHP `8.2.12`, Apache `2.4.58`, MariaDB `10.4.32`; Docker: `php:8.2-apache`, `mariadb:10.6`; CI/CD GitHub Actions: `ubuntu-latest`, PHP `8.2`, Node.js `20`, `mariadb:10.6`; compatibilidad producción: PHP `^8.2`, Apache `2.4+`, MariaDB `10.6+` / MySQL `8.0`–`9.5`) junto con extensiones PHP y módulos Apache.
    - Dependencias backend PHP completas de `composer.json` y `composer.lock` (`phpmailer/phpmailer v6.12.0`, `tecnickcom/tcpdf 6.11.4`, `vlucas/phpdotenv v5.8.0`, 5 transitivas de producción, `phpunit/phpunit 11.5.57` y sus 26 transitivas de desarrollo) y documentación del puente retrocompatible sobre copias legacy en `lib/` (`PHPMailer 5.2.23` y `TCPDF 6.2.25`).
    - Inventario verificado de librerías frontend embebidas en `lib/` con conteo real de uso sobre los 238 archivos fuente (`jQuery v3.7.1` en `jquery-3.3.1.js`, `Bootstrap v4.1.1`, `Popper.js v1.x`, `Bootstrap Select v1.13.8`, `Bootbox v5.0.0`, `DataTables v1.10.16` + `Buttons v1.6.2` + `FileSaver v1.3.3` + `JSZip v3.1.3` + `pdfmake v0.1.53`, `Lucide Icons v1.48.0`, `Open Iconic v1.1.1`, `Summernote v0.8.12`, `jQuery Quicksearch`), detección de copias huérfanas/legacy pendientes de unificación y versionado de cache-busting (`premium.css?v=20261202`, `login.js?v=20261201`).
    - Servicios y CDNs externos (`Google Charts 'current'`, `Google Sign-In platform.js`, `Google Fonts CSS API v2` para Outfit y Roboto).
    - Stack de testing E2E (`traza-e2e-tests 1.0.0`, `@playwright/test 1.60.0`, `marked 18.0.5`) y acciones fijadas en `.github/workflows/ci.yml` (`actions/checkout@v4`, `shivammathur/setup-php@v2`, `docker/setup-buildx-action@v3`, `actions/setup-node@v4`, `actions/upload-artifact@v4`).
    - Secuencia de scripts SQL versionados (`scriptBD/01` a `07`), estrategia de trazabilidad histórica (`VASPA` → `TRAZA`, `ADR-001` a `ADR-032`) y recomendaciones de mantenimiento de versiones.
- **Trazabilidad (`CHANGELOG.md`, `MEMORIA_TRABAJO.md`)**:
  - Registrada la creación del documento en el historial de cambios y actualizada la referencia documental en la memoria de trabajo.

### Verificación
- Relevamiento automatizado verificado directamente contra `composer.json`, `composer.lock`, `Dockerfile`, `docker-compose.yml`, `.github/workflows/ci.yml`, `tests/e2e/package.json`, `pruebas-playwright/package-lock.json`, cabeceras de archivos en `lib/`, encabezados de `scriptBD/*.sql` y salidas de `php.exe -v`, `httpd.exe -v` y `mysqld.exe -V`.
- Sin modificaciones en código PHP/JS/SQL de la aplicación (cero riesgo de regresión funcional).

---

## [2026-12-08] — Restricción Exclusiva a Planes Actuales y Control de Plazos por Cuatrimestre (`RF-28` / `ADR-032`)

### Creado / Modificado
- **Esquema y Scripts de Base de Datos (`scriptBD/07_migracion_planes_actuales_y_plazos.sql`, `scriptBD/02_ESTRUCTURA - bdgef_traza.sql`, `scriptBD/04_migracion_circuito_traza.sql`, `scriptBD/06_carga_datos_produccion.sql`)**:
  - Creada migración idempotente `scriptBD/07_migracion_planes_actuales_y_plazos.sql` que agrega la columna `asignatura.cuatrimestre ENUM('1','2','A') NOT NULL DEFAULT '1'`, pre-carga como anuales (`'A'`) las 28 materias con `(A)` en el nombre, registra en `configuracion_sistema` las ventanas institucionales (`plazo_1c_inicio = '11-30'`, `plazo_1c_fin = '03-30'`, `plazo_2c_inicio = '06-30'`, `plazo_2c_fin = '08-31'` y `asignaturas_plazo_habilitado`), marca como finalizados (`anio_fin = 2022`) los planes viejos reemplazados por planes `2023` (`016P1`, `069P1`, `072P1`) y desactiva en `carrera_asignatura` las 24 asignaturas exclusivas de planes viejos.
  - Depurado `scriptBD/06_carga_datos_produccion.sql` eliminando los 3 planes viejos (`016P1`, `069P1`, `072P1`) y sus 24 asignaturas exclusivas, dejando únicamente los **21 planes actuales** y **483 asignaturas vigentes**, más la pre-carga de anuales y configuración de plazos.
- **Helper Central de Planes Vigentes y Plazos (`lib/PlazoHelper.Class.php`, `modeloSistema/Asignatura.Class.php`)**:
  - Creada clase `PlazoHelper` con evaluación de ventanas de fecha (incluyendo cruce de fin de año del 30/11 al 30/03 para 1.° Cuatrimestre y Anuales, y del 30/06 al 31/08 para 2.° Cuatrimestre), gestión de excepciones individuales por VA y validación/cláusula SQL reutilizable de planes actuales (`plan.anio_fin IS NULL`).
  - Incorporada propiedad `cuatrimestre` (`getCuatrimestre()` / `setCuatrimestre()`) en `modeloSistema/Asignatura.Class.php`.
- **Ocultamiento y Bloqueo de Planes Viejos en Todas las Pantallas (`modeloSistema/Profesor.Class.php`, `modeloSistema/Carrera.Class.php`, `controlSistema/ManejadorAsignatura.php`, `vista/carrera.verPlanes.php`, `vista/carrera.verAsignaturas.php`, `vista/revisar.programas.php`, `vista/asignaturas.profesores.php`, `vista/profesor.asignaturas.php`, `vista/inicio.php`, `vista/monitoreo.circuito.php`, `vista/asignaturasDeProfesor.php`, `lib/consultaAjax/`)**:
  - Agregado `Carrera::getPlanesDeEstudioVigentes()` y filtrados todos los listados, selectores y consultas (Carga del Profesor, Buzón de Inicio, Revisar Programas, Monitoreo del Circuito, Gestión de Planes, Materias por Carrera, Asociar Profesores, Informe Gerencial / Reporte 5 Años y Consulta Pública) para mostrar y operar exclusivamente con planes actuales (`anio_fin IS NULL`) y asignaturas pertenecientes a ellos.
- **Control de Plazos por Cuatrimestre y Administración desde VA (`vista/asignaturasDeProfesor.php`, `vista/inicio.php`, `vista/programa.crear.php`, `controlSistema/programa.crear.procesar.pdf.php`, `vista/monitoreo.circuito.php`, `controlSistema/programa.configurar.plazos.php`, `controlSistema/programa.habilitar.plazo.php`, `vista/carreras.materias.php`, `lib/consultaAjax/carrerasMaterias/`)**:
  - Bloqueada en frontend y backend (`HTTP 403`) la carga nueva de programas de asignaturas de planes finalizados o fuera del plazo de su cuatrimestre, permitiendo siempre la corrección/reemplazo de programas **Devueltos al Profesor**, **Borradores / Reentregas habilitadas por VA** y asignaturas con **excepción de plazo habilitada por VA**.
  - Incorporado en **Materias por Carrera** (`vista/carreras.materias.php` + endpoints AJAX) el selector editable de **Cuatrimestre / Régimen** (`1.° Cuatrimestre`, `2.° Cuatrimestre`, `Anual`) por asignatura y en el modal de creación rápida (asociando nuevas materias al plan vigente de la carrera).
  - Incorporado en **Monitoreo del Circuito** (`vista/monitoreo.circuito.php`) el modal **Configurar Plazos** (CSRF + RBAC VA/Admin), indicadores de cuatrimestre/plazo por fila y el botón **Habilitar Plazo / Quitar Excep.** para excepciones individuales fuera de término.
- **Carga Masiva de Regímenes Oficiales por Cuatrimestre (`scriptBD/07_migracion_planes_actuales_y_plazos.sql`, `scriptBD/06_carga_datos_produccion.sql`, `bdgef_traza`)**:
  - Extraídos y cruzados todos los regímenes (`1° C`, `2° C`, `Anual`) desde las disposiciones oficiales de afectaciones 2026 (**Disp. N° 034/2026 DCS** — Anexos I, II y III — y **Disp. N° 07/26 CNE**), desambiguando materias homónimas por carrera/escuela/docente (`Antropología`, `Sociología`, `Estadística`, `Inglés I/II`, `Psicología Evolutiva`, `Introducción a la Psicología`, `Ecología`, `Taller de Práctica Docente`, `Seminario de Tesis`, `Práctica Profesional`).
  - Aplicados sobre las **483 asignaturas vigentes** en `bdgef_traza`, `07_migracion_planes_actuales_y_plazos.sql` y `06_carga_datos_produccion.sql`: **266** de `1.° Cuatrimestre`, **173** de `2.° Cuatrimestre` y **44** `Anuales`.
- **Pruebas E2E (`tests/e2e/helpers/seed_base.php`, `tests/e2e/specs/13-planes-actuales-y-plazos.spec.js`)**:
  - Actualizado `seed_base.php` asegurando la asociación de `0174` y `1108` al plan vigente `016P9` y creada suite dedicada en `13-planes-actuales-y-plazos.spec.js` con 5 casos completos (`CP-E2E-48` a `CP-E2E-52`).

### Verificación
- **Pruebas E2E Playwright en navegador real contra `http://localhost/traza/` (12/12 en verde)**:
  - **Módulo 13 (`13-planes-actuales-y-plazos.spec.js` — 5/5 aprobados)**:
    - `CP-E2E-48`: ocultamiento de planes viejos (`016P1`, `069P1`, `072P1`) y materias exclusivas (`1535`) en Consulta Pública, Gestión de Planes, Revisar Programas, Monitoreo y bloqueo directo en `vista/programa.crear.php?id=1535`.
    - `CP-E2E-49`: control visual y funcional de plazos para Profesor (`2657` 1.° Cuat. y `1682` Anual en plazo con carga habilitada vs `2138` 2.° Cuat. bloqueada fuera de plazo) en Mis Asignaturas, Inicio y `programa.crear.php`.
    - `CP-E2E-50`: habilitación de excepción de plazo por VA desde Monitoreo, desbloqueo inmediato en Mis Asignaturas y `programa.crear.php` para el Profesor, y revocación limpia.
    - `CP-E2E-51`: modal **Configurar Plazos** en Monitoreo (`30/11–30/03` y `30/06–31/08` con guardado CSRF) y edición/restauración en vivo del selector de **Cuatrimestre** en Materias por Carrera (`cambiarDatosMateria.php`).
    - `CP-E2E-52`: rechazo estricto en backend (`HTTP 403`) ante `POST` directo a `programa.crear.procesar.pdf.php` para materia de plan viejo (`1535`) y materia fuera de plazo (`2138`).
  - **No-regresión sobre pantallas afectadas (7/7 aprobados)**: `05-busqueda-publica` (`CP-E2E-16`), `08-monitoreo-reportes` (`CP-E2E-31`, `CP-E2E-32`, `CP-E2E-33`) y `12-cobertura-pantallas-y-enlaces` (`CP-E2E-44`, `CP-E2E-46`, `CP-E2E-47`), confirmando `0` errores PHP y `0` avisos `Deprecated`.
- **Linting PHP (`php -l`)**: 32/32 archivos creados y modificados con `0` errores de sintaxis.
- **Migración y pruebas funcionales sobre `bdgef_traza` local**: `07_migracion_planes_actuales_y_plazos.sql` ejecutada con 0 errores (`21` planes vigentes, `3` finalizados con `anio_fin = 2022`, `24` materias exclusivas de planes viejos bloqueadas con `0` fugas en `Profesor::obtenerAsignaturasDePlanVigente()` y en consultas filtradas, `28` anuales pre-cargadas). Verificadas 17/17 fechas borde de las ventanas `30/11–30/03` y `30/06–31/08`, 7/7 reglas de `PlazoHelper::evaluarPlazoAsignatura()` y alta/baja de excepciones VA.
- **Integridad de `06_carga_datos_produccion.sql`**: verificado con `21` planes actuales y `483` asignaturas vigentes, sin residuos de `016P1`, `069P1`, `072P1` ni sus 24 materias exclusivas.

---

## [2026-12-01] — Jurisdicción por Escuela/Departamento, Doble Rol Director+Profesor, Desvío Seguro de Correos y Carga Integral de Datos (`ADR-031`)

### Creado / Modificado
- **Esquema de Base de Datos y Scripts SQL (`scriptBD/05_migracion_jurisdiccion_y_doble_rol.sql`, `scriptBD/06_carga_datos_produccion.sql`)**:
  - Agregadas columnas `usuario.idEscuela` y `usuario.idDepartamento` de forma idempotente, ampliados `asignatura.nombre` (`VARCHAR(255)`) y `profesor.email` (`VARCHAR(150)`), y corregida tilde en `escuela` (`Psicopedagogía`).
  - Generado script definitivo de producción (`scriptBD/06_carga_datos_produccion.sql`) con los correos reales `@uarg.unpa.edu.ar` (Administrador SIT `lsierpe@uarg.unpa.edu.ar` — Luis Sierpe, 2 departamentos, 13 escuelas, 21 carreras, 24 planes, 507 asignaturas con las 5 institucionales `0012, 0901, 1107, 1108, 4090` marcadas correctamente con `es_institucional = 1`, 755 `carrera_asignatura`, 818 `plan_asignatura`, 165 docentes/directores).
  - Cargados los datos completos en `bdgef_traza` local con correos redirigidos mediante alias seguros (`esstefaniamendez+<alias>@gmail.com`, `0` correos `@uarg.unpa.edu.ar` activos en local) para que todas las notificaciones lleguen exclusivamente a pruebas.
- **Soporte de Jurisdicción y Doble Rol (`modelo/Usuario.Class.php`, `lib/ControlAcceso.Class.php`, `gui/navbar.php`, `vista/inicio.php`, `vista/revisar.programas.php`, `lib/consultaAjax/revisarPrograma/tablaProgramasAsignaturas.php`, `controlSistema/programa.revisar.actualizar.estado.pdf.php`)**:
  - Declaradas las propiedades `idEscuela` e `idDepartamento` directamente en `UsuarioSesion`, agregado `#[AllowDynamicProperties]` en `PermisoSesion`, `RolSesion` y `UsuarioSesion` (compatibilidad PHP 8.2 al deserializar sesiones previas sin avisos `Deprecated`), y agregados helpers `ControlAcceso::tieneRol()`, `obtenerIdEscuelaUsuario()` y `obtenerIdDepartamentoUsuario()` con priorización del rol directivo en `roles[0]` cuando un usuario tiene doble rol (*Director de Escuela / Depto + Profesor*).
  - Habilitado acceso a **«Mis Asignaturas»** en `gui/navbar.php` para todo usuario que posea el rol `Profesor` (aunque su rol principal sea directivo) y corregidos `controlSistema/programa.enviar.revision.php`, `controlSistema/profesor.informar.revista.php` y `controlSistema/programa.actualizar.pdf.php` para soportar envío a revisión, solicitud de modificación de situación de revista y validación anti-IDOR por `idEscuela`/`idDepartamento` cuando un Director actúa con doble rol Profesor (además de inicializar variables defensivas en `vista/asignaturasDeProfesor.php`).
  - Aplicado filtrado estricto por `a.idEscuela` y `a.es_institucional = 0` para los 13 Directores de Escuela y por `a.idDepartamento` para los 2 Directores de Departamento en bandejas, tablas de revisión y control anti-IDOR.
- **ABM de Usuarios (`app/usuario.crear.php`, `app/usuario.crear.procesar.php`, `app/usuario.modificar.php`, `app/usuario.modificar.procesar.php`)**:
  - Incorporados selectores de **Escuela** y **Departamento**, casilla de **doble rol Profesor Responsable** y ampliación del patrón de validación de correo institucional (`^[a-zA-Z0-9._%+-]+@uarg.unpa.edu.ar$`).
- **Corrección Integral de Suite E2E Playwright en CI (`scriptBD/02_datos_base_bdgef_traza.sql`, `tests/e2e/specs/06-operaciones-crud.spec.js`, `tests/e2e/specs/08-monitoreo-reportes.spec.js`, `tests/e2e/helpers/db.helper.js`)**:
  - Resuelta colisión de correo en `scriptBD/02_datos_base_bdgef_traza.sql` donde el docente `(42, 'hreinaga')` compartía `esstefaniamendez@gmail.com` con la cuenta de Vinculación Académica `(44, 'fmendez')`, haciendo que el login E2E de VA ingresara con rol Profesor (`hreinaga`). Normalizado `(42, 'hreinaga')` a `esstefaniamendez+profesor@gmail.com` al igual que el resto de los docentes de prueba.
  - Eliminados listeners duplicados de `page.on('dialog')` en `06-operaciones-crud.spec.js` y `08-monitoreo-reportes.spec.js` que colisionaban con la aceptación automática ya registrada por `crearMonitor(page)` en `logger.helper.js` (`Cannot accept dialog which is already handled`).
  - Actualizada la expectativa de patrón de correo institucional en `CP-E2E-23` (`06-operaciones-crud.spec.js`) a `^[a-zA-Z0-9._%+-]+@uarg.unpa.edu.ar$` (acorde al patrón ampliado en `app/usuario.crear.php`).
  - Verificada la carga secuencial de CI (`01` → `04`) en base temporal MySQL (`bdgef_traza_ci_check`) confirmando 0 errores y mapeo exacto de los 6 perfiles de prueba (`admin`, `vinculacion`, `escuela`, `depto_cne`, `depto_cs`, `profesor`).
- **Renumeración Limpia de Scripts SQL (`01..05`) y Sincronización de Seguridad E2E (`scriptBD/`, `.github/workflows/ci.yml`, `.gitignore`, `tests/e2e/specs/10-seguridad-endurecimiento.spec.js`)**:
  - Renumerados y normalizados los 5 scripts oficiales de `scriptBD/` en orden correlativo sin espacios (`01_estructura_bdgef_traza.sql` a `05_carga_datos_produccion.sql`).
  - Actualizados `.github/workflows/ci.yml`, `.gitignore` y `10-seguridad-endurecimiento.spec.js` (`CP-E2E-38` con los nombres nuevos de `scriptBD/` y `CP-E2E-39` verificando ausencia/bloqueo de scripts de mantenimiento retirados + bloqueo HTTP 403 en `cron/`).
- **Retiro de Script Obsoleto `01_bdusuarios.sql` (`scriptBD/`, `.github/workflows/ci.yml`, `.gitignore`)**:
  - Eliminado `scriptBD/01_bdusuarios.sql` del repositorio `traza` ya que todo el sistema y las tablas de seguridad (`usuario`, `rol`, `permiso`, `usuario_rol`, `rol_permiso`) operan unificadas en la única base `bdgef_traza` (`02` → `06`), evitando confusiones durante el despliegue del SIT.
- **Sincronización de Pipeline CI/CD y Pruebas E2E Playwright (`.github/workflows/ci.yml`, `tests/e2e/specs/`)**:
  - Actualizado `.github/workflows/ci.yml` eliminando la verificación de la carpeta legacy `programas/.htaccess` (retirada) e incorporando `05_migracion_jurisdiccion_y_doble_rol.sql` en el job E2E.
  - Sincronizados los 5 specs de Playwright (`06-operaciones-crud`, `07-circuito-programas`, `08-monitoreo-reportes`, `11-circuito-completo-y-requerimientos`, `12-cobertura-pantallas-y-enlaces`) con las nuevas alertas `confirm()` de seguridad en ABM/vacancia y la recarga automática por defecto al enviar observaciones sin checkbox manual.
- **Corrección de Nombre/Doble Rol VA y Retiro de 9 Archivos Legacy de Bibliografía/Carga Masiva (`scriptBD/06_carga_datos_produccion.sql`, `modeloSistema/Programa.Class.php`, `modeloSistema/MYPDF.php`)**:
  - Corregido el nombre de **Guillermo Leonardo Melgarejo** (`gmelgarejo@uarg.unpa.edu.ar`) y unificada la creación de usuarios Admin/VA que también dictan materias en un único registro con doble rol (`11 + 9` / `8 + 9`), evitando cualquier correo duplicado en `usuario`.
  - Eliminados del repositorio `traza` los 9 archivos obsoletos del VASPA viejo (`controlSistema/ManejadorLibro.php`, `modeloSistema/Libro.Class.php`, `Revista.Class.php`, `Recurso.Class.php`, `OtroMaterial.Class.php`, `vista/cargarBibliografia.php`, `cargarBibliografiaProgramaAnterior.php`, `programa.formulario.cargaMasiva.php`, `programa.procesar.cargaMasiva.php`) y limpiados sus `include_once` en `Programa.Class.php` y `MYPDF.php`.
- **Limpieza Transaccional y Ensayo Real de Instalación de Base de Datos de Producción (`scriptBD/06_carga_datos_produccion.sql`)**:
  - Agregado `TRUNCATE TABLE` en `06_carga_datos_produccion.sql` para las tablas transaccionales y de auditoría heredadas de pruebas (`programa_devoluciones`, `programa_pdf_detalle`, `programa`, `registro_notificacion`, `log_informes`, `plan_pdf`) y reinicio limpio de `configuracion_sistema` (`vacancia_escuela = 0`, `asignaturas_ocultas_panel_va = ''`).
  - Verificada la instalación completa en secuencia (`02` → `03` → `04` → `05` → `06`) en una base temporal MySQL aislada (`bdgef_traza_verify`) con 0 errores.
- **Reorganización y Limpieza Integral del Repositorio `traza` (`README.md`, `.gitignore`, `docs/`, `archivos/programas/.gitkeep`)**:
  - Simplificado `README.md` al estilo minimalista de referencia (título + descripción concisa del sistema).
  - Reubicados los archivos de documentación técnica/gestión (`CHANGELOG.md`, `DECISIONES.md`, `DOCUMENTACION_TECNICA.md`, `INFORME_AUDITORIA.md`, `MEMORIA_TRABAJO.md`) dentro de `docs/` en el repositorio `traza`.
  - Eliminados de la raíz del repositorio `traza` los archivos y carpetas obsoletos sin uso (`create_log_table.php`, `get_valid_asignatura.php`, `migrate_SA_to_VA.php`, `update_db_schema_escuela.php`, `verify_multicast_data.php`, `generarReporteGerencial.php`, `index.html`, `nbproject/`, `gestionarBibliografia/`, `planes_de_estudio/`, `programas/`, `.agents/`, `AGENTS.md`).
  - Desversionados de Git (`git rm --cached`) los 600 PDFs históricos/de prueba en `archivos/` agregando `archivos/programas/.gitkeep` y reglas explícitas en `.gitignore` (conservando los archivos locales sin borrarlos).
- **Simplificación del `README.md` (`README.md`)**:
  - Reducido `README.md` a una presentación breve y clara de qué trata el sistema TRAZA y sus roles principales, mejorando la legibilidad de la portada del repositorio en GitHub.
- **Pulido Responsivo Móvil y Alertas de Confirmación Obligatorias en Todas las Modificaciones Sensibles (`gui/footer.php`, `lib/css/premium.css`, `vista/inicio.php`, `vista/monitoreo.circuito.php`, `vista/asignaturas.profesores.php`, `vista/carreras.materias.php`, `vista/asignaturasDeProfesor.php`, y 20 formularios ABM en `app/` y `vista/`)**:
  - **Corrección de superposiciones en celular (`gui/footer.php`, `vista/inicio.php`, `lib/css/premium.css`)**: en móvil (`<= 767.98px`) el footer pasa a `position: relative` para nunca superponerse con tablas ni botones inferiores; corregidos contenedores rígidos (`min-width: 260px` / `170px`) de `.card-pendiente` y `.detail-tag` en `vista/inicio.php`; añadidas reglas móviles para pestañas `.nav-tabs`, filtros `.form-inline`, wrappers de DataTables, toasts y modales.
  - **Confirmaciones obligatorias en acciones inmediatas (AJAX / switches)**:
    - `vista/monitoreo.circuito.php`: agregada confirmación con reversión automática al switch **Vacancia de Escuela** y al botón **Ocultar / Mostrar asignatura**.
    - `vista/asignaturas.profesores.php`: agregada confirmación obligatoria antes de guardar/notificar cambios de profesores responsables, revirtiendo el desplegable si se cancela.
    - `vista/carreras.materias.php`: agregada confirmación con reversión automática en activar/desactivar materia (`.toggle-activo`), cambio de departamento o responsables (`.depto-select`, `.responsables-select`), asociación y creación de materias.
    - `vista/asignaturasDeProfesor.php`: agregada confirmación al enviar solicitud de modificación de situación de revista.
  - **Confirmaciones obligatorias en 20 formularios ABM sensibles**: incorporada alerta `confirm()` previa al envío en `usuario.{crear,modificar,eliminar}.php`, `rol.{crear,modificar,eliminar}.php`, `permiso.{crear,modificar,eliminar}.php`, `carrera.{crear,modificar,eliminar}.php`, `plan.{crear,modificar,eliminar}.php`, `profesor.{crear,modificar,eliminar}.php`, `asignatura.equipoCatedra.php` y `programa.modificar.php`.
- **Adaptación Responsiva Integral (Celular/Tablet) y Optimización de Correos para Gmail Móvil (`gui/navbar.php`, `gui/footer.php`, `lib/css/premium.css`, `app/index.php`, `vista/inicio.php`, `vista/revisar.programa.pdf.php`, 73 vistas en `app/` y `vista/`, `lib/notificacionesMail/plantillaMail/mail_circuito_base.html`, `lib/notificacionesMail/notificacionCircuitoTraza.php`)**:
  - **Menú táctil responsivo (`gui/navbar.php`)**: agregados estilos `@media (max-width: 991.98px)` y toggle por clic/toque para los submenús desplegables (*Usuarios* y *Programas*), evitando la dependencia exclusiva de `:hover` en pantallas táctiles.
  - **Pie de página responsivo (`gui/footer.php`, `app/index.php`)**: altura flexible con salto de línea controlado en móvil para que no recorte texto ni tape botones inferiores.
  - **Meta `viewport` completo**: incorporada la etiqueta `<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">` en las 73 vistas de `vista/` y `app/` que carecían de ella (incluyendo *Mis Asignaturas*, *Informe Gerencial*, *Carreras*, *Planes*, *Profesores* y ABM de *Usuarios/Roles/Permisos*).
  - **Estilos móviles y visor PDF (`lib/css/premium.css`, `vista/inicio.php`, `vista/revisar.programa.pdf.php`)**: añadidas media queries móviles/tablet para tarjetas, botones largos, controles DataTables, stepper de 5 pasos en `inicio.php` y altura adaptativa del visor PDF + botón **«Abrir PDF en pantalla completa»**.
  - **Correos optimizados para Gmail móvil (`mail_circuito_base.html`, `notificacionCircuitoTraza.php`)**: aplicado `table-layout: fixed`, `overflow-wrap: anywhere` en el banner de pruebas (evitando el zoom-out forzado por direcciones largas en celular), bloque apilado de detalles de asignatura sin columna fija de `155px`, paddings compactos y botón al 100% en móvil (`<= 600px`).
- **Retiro de Sección Obsoleta «Vigencias» (`panelVA.php`) y Corrección en Informe Gerencial por Profesor (`gui/navbar.php`, `vista/panelVA.php`, `lib/consultaAjax/vigenciaProgramas/tablaProgramaAsignaturas.php`, `lib/ControlAcceso.Class.php`, `lib/Constantes.Class.php`, `scriptBD/05_migracion_jurisdiccion_y_doble_rol.sql`, `lib/consultaAjax/informeGerencial/cargaAniosProf.php`, `tests/e2e/`, `README.md`)**:
  - Eliminado del menú superior el enlace **«Vigencias»** y depurado el permiso heredado **`Ver Vigencia de Programas`** en BD, `05_migracion_jurisdiccion_y_doble_rol.sql` y `PermisosSistema` (su funcionalidad quedó reemplazada por **Monitoreo del Circuito** e **Informe Gerencial**).
  - Redirigida `vista/panelVA.php` hacia `monitoreo.circuito.php`, deshabilitado el endpoint legacy `vigenciaProgramas/tablaProgramaAsignaturas.php` (HTTP 410), actualizadas redirecciones de controladores (`programa.aviso.manual.php`, `programa.habilitar.reentrega.php`, `programa.ocultar.asignatura.php`, `programa.vacancia.php`, `monitoreo.circuito.php`, `Constantes::HOME_VA`) hacia `vista/inicio.php` y sincronizados `README.md` y los specs E2E (`04-navegacion.spec.js`, `12-cobertura-pantallas-y-enlaces.spec.js`).
  - Corregido el error fatal `Unknown column 'a.idProfesor'` en `lib/consultaAjax/informeGerencial/cargaAniosProf.php`, migrando la consulta a `asignatura_responsable` con sentencia preparada y `SELECT DISTINCT`.
- **Notificación Automática al Docente tras Modificación de Situación de Revista (`lib/notificacionesMail/notificacionCircuitoTraza.php`, `controlSistema/asignatura.cambiar.profesor.php`, `vista/asignaturas.profesores.php`)**:
  - Incorporado método `notificarCambioSituacionRevista()` (alta o baja de asignatura) usando la plantilla institucional TRAZA a ancho completo.
  - Actualizado `asignatura.cambiar.profesor.php` para calcular las altas y bajas reales respecto a los responsables previos y enviar automáticamente un correo de confirmación únicamente a los profesores agregados o desvinculados, actualizando el aviso visual (toast) en `vista/asignaturas.profesores.php`.
- **Comentarios y Recarga Automática en Revisión (`vista/revisar.programa.pdf.php`, `controlSistema/programa.revisar.actualizar.estado.pdf.php`)**:
  - Eliminada la casilla manual *«Permitir al profesor volver a cargar el PDF (habilitar recarga)»* del modal *Dejar Comentario / Observación (Sin aprobar ni desaprobar)*. Ahora enviar una observación al docente habilita automáticamente la recarga del PDF por defecto para que pueda aplicar las correcciones sin pasos extra.
- **Plantilla de Correos Electrónicos con Identidad TRAZA a Ancho Completo (`lib/notificacionesMail/plantillaMail/mail_circuito_base.html`, `lib/notificacionesMail/notificacionCircuitoTraza.php`)**:
  - Rediseñada la plantilla base y las notificaciones de reportes/modificación de revista para ocupar el **100% del ancho disponible en Gmail** (eliminado el límite angosto `max-width: 600px` centrado) con estilos inline compatibles con clientes de correo.
  - Adoptada la paleta oficial de TRAZA (UNPA-UARG): cabecera oscura `#1d262d → #263238` con borde inferior `#9ab300` (`TRAZA UNPA-UARG`), bloque de **Detalles de la Asignatura** en `#f4f7f9` con borde izquierdo `#9ab300`, botón institucional `#1d262d` con acento inferior `#9ab300`, y pie `TRAZA© Servicio de Informática y Telecomunicaciones (SIT) - UNPA UARG`.
  - Migrado el envío de `PHPMailer` a **`UTF-8` nativo** (eliminando `utf8_decode()` que generaba signos `?` en caracteres como `—`), agregado `nl2br()` para respetar saltos de línea en comentarios/devoluciones, separado el aviso `[MODO PRUEBAS]` en un banner propio y reemplazadas URLs `localhost` hardcodeadas por `Constantes::APPURL`.
- **Notificaciones y Seguridad de Pruebas (`lib/notificacionesMail/notificacionCircuitoTraza.php`, `lib/PHPMailer/PHPMailerAutoload.php`, `.env.example`, `.env`)**:
  - Corregido `notificarEnvioAEscuela()` para dirigir los correos al Director asignado a la `idEscuela` exacta de la asignatura (reemplazando el `LIMIT 1` genérico) y `notificarEnvioADepto()` para consultar dinámicamente por `idDepartamento`.
  - Incorporado candado de seguridad **`MAIL_REDIRECT_ALL`** tanto en `notificacionCircuitoTraza::enviarCorreo()` como **globalmente a nivel de transporte en `PHPMailer::send()`** (`lib/PHPMailer/PHPMailerAutoload.php`), impidiendo que cualquier módulo del sistema (incluyendo cierre final hacia Biblioteca/EaD, avisos automáticos o solicitudes de modificación de revista) pueda enviar correos a destinatarios reales mientras `MAIL_REDIRECT_ALL` esté definido en `.env` (vacío en `.env.example` para producción).
- **Consulta Pública por Plan de Estudio (`app/index.php`, `lib/consultaAjax/visualizarPrograma/cargarPlanesPublico.php`, `lib/consultaAjax/visualizarPrograma/tablaProgramasAsignaturas.php`)**:
  - Incorporado selector desplegable opcional **`Plan de Estudio`** (`Todos los planes` por defecto) en la sección de Consulta Pública de la portada.
  - Creado endpoint público seguro `cargarPlanesPublico.php` (con sentencias preparadas) que lista los planes de la carrera elegida y adaptado `tablaProgramasAsignaturas.php` para filtrar por `plan_asignatura` cuando se elige un plan específico.
- **Depuración de Permisos Heredados de VASPA (`lib/ControlAcceso.Class.php`, `scriptBD/05_migracion_jurisdiccion_y_doble_rol.sql`, `vista/`)**:
  - Eliminados de `bdgef_traza` (`permiso` y `rol_permiso`), de la migración SQL y de `PermisosSistema` los 4 permisos obsoletos del VASPA viejo: **`Gestionar Programa`**, **`Gestionar Bibliografia`**, **`Seguir Programa`** y **`Carga Masiva Programas`**.
  - Reemplazado el chequeo de `PERMISO_SEGUIR_PROGRAMA` por `PERMISO_REVISAR_PROGRAMA` en `vista/programa.seguirPdf.php`, `vista/visualizar.programaPdf.listar.seguimiento.php` y `vista/visualizar.programaPdf.listar.ubicacion.php`, y deshabilitadas con HTTP 410 las 4 vistas heredadas en desuso (`cargarBibliografia.php`, `cargarBibliografiaProgramaAnterior.php`, `programa.formulario.cargaMasiva.php`, `programa.procesar.cargaMasiva.php`).
- **Cuentas de Acceso Rápido para Pruebas y Usuarios Individuales de VA (`app/index.php`, `scriptBD/06_carga_datos_produccion.sql`)**:
  - Corregida la vinculación de las cuentas de prueba de profesores en la carga local (`accesoriosperlados@gmail.com` → 5 materias reales de Sandra Casas en Sistemas `1652, 1677, 1679, 1682, 2741` en lugar del código obsoleto inexistente `0174`; `esstefaniamendez+profesor@gmail.com` → dado de alta en `profesor` con las 6 materias reales de Albert Sofia `1667, 1668, 1681, 1682, 2138, 2657`).
  - Incorporados en el panel de **Acceso Rápido para Pruebas (Desarrollo)** de `app/index.php` dos accesos adicionales para facilitar las pruebas manuales de extremo a extremo: **Profesor de materia institucional** (`esstefaniamendez+vcorbacho@gmail.com` — Verónica Corbacho, `0012` / `1107`) y **Director de Escuela + Profesor con doble rol** (`esstefaniamendez+hsoto@gmail.com` — Héctor Soto Pérez).
  - Separado el rol **Vinculación Académica** en `scriptBD/06_carga_datos_produccion.sql` (y en carga local) en **dos registros individuales** (`gmelgarejo@uarg.unpa.edu.ar` y `fgarcia@uarg.unpa.edu.ar`, ambos con rol `11`) en lugar de un único registro con correos separados por coma, garantizando el inicio de sesión con Google Sign-In en producción.
- **Excel Oficial en Google Drive (`Carreras_Asignaturas_Planes_Responsables.xlsx`) y Padrón Docente (`Disp. N° 07/26 CNE` y `Disp. N° 034/2026 DCS`)**:
  - Actualizado en Google Drive incorporando nuevas hojas **`ESCUELAS_Y_DIRECTORES`** (2 Directores de Depto + 13 Directores de Escuela con correos `@uarg.unpa.edu.ar`) y **`DOCENTES`** (padrón completo de **165 docentes** con `Apellido`, `Nombre` y `Categoría` reales extraídos de las Disposiciones 07/26 CNE y 034/2026 DCS, manteniendo intactos los correos electrónicos), mapeo de Escuela e Institucional (`0012`, `1107`, `1108`, `0901`, `4090`; carrera `076` en Escuela 1 Enfermería), fusión de 31 pendientes completados, confirmación de `1622` (`jnaguil`, CNE), confirmación de `1221 Estadística` en **Ciencias Exactas y Naturales** (ambas responsables `msandoval` y `mforchino` pertenecen a CNE) y códigos provisorios `S001..S005` para los 5 seminarios sin código SIU.
  - Regenerados `scriptBD/06_carga_datos_produccion.sql` y la carga local en `bdgef_traza` para mostrar todos los profesores como `Apellido, Nombre` en selectores y listados (sin comas iniciales ni usuarios sin apellido).

### Verificación
- **Integridad OOXML del Excel**: 13/13 archivos XML internos validados sin errores y actualizado en Drive preservando enlace/permisos.
- **Ejecución SQL en `bdgef_traza` local**: `05` y carga local ejecutadas con 0 errores (`507` asignaturas, `24` planes, `21` carreras, `13` escuelas, `167` profesores, `175` usuarios, `0` correos `@uarg.unpa.edu.ar` en BD local); verificado `Profesor::obtenerAsignaturasDePlanVigente()` para todas las cuentas de prueba (`accesoriosperlados@gmail.com`: 5 materias, `esstefaniamendez+profesor@gmail.com`: 6 materias, `esstefaniamendez+vcorbacho@gmail.com`: 5 materias, `esstefaniamendez+hsoto@gmail.com`: 8 materias).
- **Linting PHP (`php scripts/lint.php`)**: 100% de archivos PHP sin errores de sintaxis en `vaspa` y `traza`.

---

## [2026-12-01] — Diseño, Vectorización e Integración del Nuevo Logo Institucional TRAZA (`ADR-030`)

### Creado / Modificado
- **Activos vectoriales definitivos en `lib/img/` (Variante 2B — Opción B: Documento + Firma + Estilográfica Esbelta)**:
  - `lib/img/traza-isotipo.svg`: Isotipo geométrico minimalista (documento blanco con esquina doblada, capa trasera azul institucional `#0088cc`, firma fluida y pluma estilográfica esbelta inclinada a 45° en verde lima `#9ab300`, con contorno `#1d262d` adaptable a barra oscura y favicon).
  - `lib/img/traza-logo-oscuro.svg`: Logo completo vertical para fondos oscuros (`#1d262d`).
  - `lib/img/traza-logo-claro.svg`: Logo completo vertical adaptado a fondos claros (PDFs, documentos e impresión).
  - `lib/img/traza-logo-horizontal-oscuro.svg`: Variante horizontal para encabezados sobre fondo oscuro.
  - `lib/img/traza-logo-horizontal-claro.svg`: Variante horizontal para encabezados sobre fondo claro.
- **Integración en interfaz (`gui/navbar.php`, `app/index.php`, `gui/footer.php`)**:
  - Reemplazado el ícono genérico `TRAZA_isotipo.png` por `../lib/img/traza-isotipo.svg` (con `viewBox` ajustado al encuadre real para mayor presencia visual) en la barra de navegación global (`48×48`), barra de portada (`52×52`) y pie de página (`26×26`).
  - Simplificado y agrandado el texto del brand en barra de navegación (`gui/navbar.php` y `app/index.php`) a **`TRAZA`** con subtítulo **`UNPA-UARG`** más grande y visible (`0.98rem` en portada y `0.92rem` en navbar interna).
  - Rediseñada la portada (`app/index.php`) retirando los recuadros oscuros anidados y diferenciando visualmente **Visualizar Programa de Asignatura** mediante un panel suave (`#f4f7f9`) con borde izquierdo de acento verde lima (`#9ab300`) e insignia *Consulta Pública*, separado de **Ingreso al Sistema** (*Acceso Institucional*).
  - Incorporado **Director de Escuela** en el texto descriptivo de roles de *Ingreso al Sistema* en `app/index.php`, cartel destacado (`aviso-correo-institucional`) indicando que el acceso requiere correo `@uarg.unpa.edu.ar` y ancho `210px` en el botón de Google Sign-In para evitar recorte del texto.
  - Agregada validación de dominio institucional en `lib/login.js` (`@uarg.unpa.edu.ar`): al seleccionar una cuenta no institucional en Google Sign-In, cierra la sesión de Google (`auth2.signOut()`), muestra la alerta `Por favor elija un correo institucional (@uarg.unpa.edu.ar)` y bloquea el envío del login (sin afectar el panel de pruebas locales ni la suite E2E). Versionado `?v=20261201` en `app/index.php`.
  - Actualizado el pie de página (`app/index.php` y `gui/footer.php`) conservando el isotipo SVG junto al texto `TRAZA© Servicio de Informática y Telecomunicaciones (SIT) - UNPA UARG`.
  - Incorporado favicon SVG (`<link rel="icon" type="image/svg+xml" href="../lib/img/traza-isotipo.svg">`) de forma directa en `app/index.php` y mediante inyección dinámica en `document.head` desde `gui/navbar.php` para todas las vistas autenticadas.
  - Sincronizados todos los archivos en `c:\xampp\htdocs\traza`.

### Verificación
- **Validación XML/SVG**: 5/5 archivos en `lib/img/traza-*.svg` válidos sin errores ni advertencias.
- **Linting PHP (`php -l`)**: 0 errores de sintaxis en `app/index.php`, `gui/navbar.php` y `gui/footer.php`.
- **No regresión E2E**: Verificado que los selectores y textos validados en `tests/e2e/` (`Visualizar Programa de Asignatura`, `#selectAnio`, `#selectCarrera`, `#programasAsignaturas`) permanecen intactos.

---

## [2026-11-30] — Elaboración del Informe Final de Actividades de Beca (Res. Nº 0870/17-R-UNPA, Art. 28º inc. 5)

### Creado / Actualizado
- **`docs/Informe_Final_Beca_TRAZA_Florencia_Mendez.pdf` y `docs/Informe_Final_Beca_TRAZA_Florencia_Mendez.docx`**:
  - Generado y adaptado el Informe Final de Actividades de la Beca para la Formación en el Campo Profesional/Laboral del sector Vinculación Académica según datos oficiales de la **Disposición Nº 271/2026** (13/05/2026, **Expediente Nº 77.767/26**, Convocatoria Disp. Nº 195/2026): Becaria **Florencia Estefanía Mendez Garai** (DNI `42.499.019`), Responsables/Directoras de Beca **Ing. Cecilia Fretes** (mayo a julio de 2026) y **Lic. Fernanda García** (agosto a noviembre de 2026 — actual firmante), período del 14/05 al 10/07/2026 y del 27/07 al 27/11/2026 (6 meses — 10 hs semanales), dirigido a la **Dirección de Acceso y Permanencia y Bienestar Universitario — UNPA-UARG**, redactado en lenguaje institucional claro y accesible para áreas no técnicas.

### Verificación
- **Inspección visual del PDF**: Verificados márgenes, encabezado/pie institucional, tablas, flechas Unicode, espaciado tipográfico y bloque de firmas.
- **Validación estructural del `.docx`**: 0 errores XML en todos los componentes OOXML internos.

---

## [2026-11-29] — Ajuste Definitivo de Desplegables `bootstrap-select` con Textos Largos (`asignaturas.profesores.php` y Vistas Relacionadas)

### Corregido / Modificado
- **Estilos globales de desplegables (`lib/css/premium.css`)**:
  - Limitado el ancho de `.bootstrap-select .dropdown-menu` exactamente al del botón contenedor (`width: 100% !important; min-width: 100% !important; max-width: 100% !important; box-sizing: border-box !important;`), con `overflow-x: hidden !important;` en `.inner` y salto de línea automático (`white-space: normal !important; overflow-wrap: break-word;`) en las opciones. Evita que nombres de carreras extensos desborden el menú y desplacen la pantalla o la barra de navegación.
- **Asociar Profesores a Asignaturas (`vista/asignaturas.profesores.php`)**:
  - Reordenado `<link rel="stylesheet" href="../lib/css/premium.css?v=20261129b" />` después de `bootstrap-select.min.css` para respetar la precedencia de estilos.
  - Eliminado doble recuadro visual de `.select-premium` en los selectores de profesor de la tabla y agregado `data-container="body"` para evitar recortes dentro de `.table-responsive`.
- **Cobertura de estilos y cache-busting (`vista/`, `app/`)**:
  - Incorporado `premium.css?v=20261129b` en 3 vistas adicionales con `selectpicker` que no lo cargaban (`vista/asignatura.equipoCatedra.php`, `vista/programa.seguirPdf.php`, `vista/subir.programa.formulario.php`) y actualizado el versionado de caché a `?v=20261129b` en todas las vistas.
- **Pruebas E2E (`tests/e2e/specs/12-cobertura-pantallas-y-enlaces.spec.js`)**:
  - Ampliado `CP-E2E-45` para validar geométrica y visualmente el despliegue de `#filtroCarrera` en `vista/asignaturas.profesores.php` (ancho del menú ≤ ancho del botón y cero scroll horizontal).

### Verificación
- **Linting PHP (`php scripts/lint.php`)**: 299/299 archivos sin errores.
- **Pruebas E2E Playwright (`12-cobertura-pantallas-y-enlaces.spec.js`)**: 4/4 pruebas aprobadas (incluyendo `CP-E2E-45` sobre `asignaturas.profesores.php`, `carreras.materias.php` y `carreras.php`) + inspección visual de capturas.

---

## [2026-11-29] — Correcciones Visuales Globales (DataTables y Dropdowns), Pestañas de Revisión, Monitoreo y Cobertura Total de 48 Pantallas (`ADR-029`)

### Corregido / Agregado
- **UI Global (`lib/css/premium.css`, `lib/consultaAjax/revisarPrograma/planesDeCarrera.php`)**:
  - Corregido el recorte vertical en el selector **«Mostrar [10] registros»** de DataTables en todas las vistas con tablas (`height: 36px`, padding y alineación limpia).
  - Corregido el desborde horizontal de los menús desplegables `bootstrap-select` con `data-container="body"` (que se estiraban al 100% del ancho corriendo la pantalla), excluyendo `.bs-container` de `width: 100% !important`.
  - Eliminado doble paréntesis `((...))` en las opciones de planes de estudio (`planesDeCarrera.php`).
  - Agregado versionado de caché (`premium.css?v=20261129`) en las 41 vistas (`vista/` y `app/`) para forzar la recarga inmediata de estilos en los navegadores sin depender de vaciado manual de caché.
- **Pestañas de Revisión (`vista/revisar.programas.php`, `lib/consultaAjax/revisarPrograma/tablaProgramasAsignaturas.php`)**:
  - Corregida la condición de rol `DEscuela` / `Director de Escuela` en *Pendientes de Revisión* y agregada compatibilidad con materias institucionales en *Pendientes Acreditación (1° Paso)* y `getStatusInfo()`.
  - Corregida cabecera HTTP a `UTF-8` e inicializado DataTables en las 5 tablas de pestañas (*Estado General*, *Pendientes Acreditación*, *Pendientes Firma Final*, *Aprobados*, *Desaprobados*).
- **Monitoreo del Circuito (`vista/monitoreo.circuito.php`, `controlSistema/programa.vacancia.php`, `programa.habilitar.reentrega.php`, `programa.aviso.manual.php`, `programa.ocultar.asignatura.php`)**:
  - Retirado el filtro implícito por planes vigentes cuando *Plan = Todos* (respetando `RF-23`) y agrupados planes por materia con `GROUP_CONCAT` para evitar filas duplicadas.
  - Incorporado `lib/css/premium.css` y tokens Anti-CSRF (`campoCsrf()` / `requiereCsrf()`) en el switch de **Vacancia de Escuela** y en los botones de acciones de la tabla.
- **Suite E2E Ampliada (`tests/e2e/specs/12-cobertura-pantallas-y-enlaces.spec.js`)**:
  - Agregado el Módulo 12 (`CP-E2E-44` a `CP-E2E-47`) verificando clics reales sobre menús y botones internos de todas las pantallas, geometría sin desborde de DataTables y `bootstrap-select`, las 5 pestañas de `revisar.programas.php` y la tabla + switch de Vacancia de `monitoreo.circuito.php` (**48 pruebas E2E en total**).

### Verificación
- **Linting PHP (`php scripts/lint.php`)**: 299/299 archivos sin errores.
- **Suite E2E Playwright**: 48/48 pruebas aprobadas + inspección visual de capturas en `carreras.php` y `carreras.materias.php`.

---

## [2026-11-27] — Alineación Integral de los 7 Requerimientos Funcionales y Actualización Documental Completa (`ADR-028`)

### Modificado
- **Independencia de Planes de Estudio en el Circuito (Req. 1)**:
  - `modeloSistema/Profesor.Class.php`: Eliminado el filtro por vigencia de plan (`anio_inicio`/`anio_fin`) en `obtenerAsignaturasDePlanVigente()` para mostrar todas las asignaturas activas del profesor sin que un plan vencido o ausente bloquee el circuito.
  - `vista/asignaturasDeProfesor.php`: Actualizado aviso de estado vacío y agregada visualización directa de la última observación pendiente registrada por Escuela o Vinculación Académica.
- **Reporte Histórico de 5 Años por Escuela, Carrera y Docente (Req. 2)**:
  - `vista/informeGerencial.programas.php`: Agregado selector de **Escuela** (`#escuelaHist`) junto a Carrera, Plan (opcional) y Profesor Responsable en la pestaña *Historial de Presentaciones (5 Años)*, reflejado también en encabezados de exportación Excel y PDF.
  - `lib/consultaAjax/informeGerencial/reporteHistorial5Anios.php`: Incorporado filtro SQL por `a.idEscuela`, `LEFT JOIN escuela` y columna **Escuela** en la matriz de los últimos 5 años.
- **Comentarios en los 3 Estados Exclusivos para Escuela y Vinculación Académica (Req. 4)**:
  - `vista/revisar.programa.pdf.php`: Incorporado el botón y modal `#modalSoloComentario` (*Dejar Comentario — Sin aprobar ni desaprobar*) exclusivo para Escuela y Vinculación Académica con casilla opcional *«Permitir al profesor volver a cargar el PDF»* (`habilitarReentrega`) y envío de correo automático al docente; ocultado el campo de comentario opcional en `#modalSubirFirmado` para el rol Director de Departamento.
  - `controlSistema/programa.actualizar.pdf.php` y `controlSistema/programa.revisar.actualizar.estado.pdf.php`: Reforzada en backend la restricción de comentarios (en aprobación y sin cambio de estado) exclusivamente para Escuela, Vinculación Académica y Administrador.
- **Envío Final Completo y Acceso Público Seguro para Entidades Externas (Req. 5 y Req. 6)**:
  - `lib/notificacionesMail/notificacionCircuitoTraza.php`: Incluidos los correos del rol unificado **Secretaría Académica / Vinculación Académica** (`obtenerDestinatariosVA()`) en `obtenerDestinatariosFinales()` junto a Educación a Distancia UARG / Rectorado (`rfarias@unpa.edu.ar`) y Biblioteca (`biblioteca@uarg.unpa.edu.ar`); corregido el enlace `$downloadUrl` incorporando `&tipo=pdf` y ajustada la redacción de `notificarComentarioDocente()`.
  - `vista/programa.descargarPDF.php`: Habilitada la descarga pública directa sin login exclusivamente para programas PDF con aprobación definitiva (`aprobado_va_firma = 1`), manteniendo bloqueo RBAC para borradores y programas en revisión.
  - `controlSistema/ManejadorProgramaPDF.php`: Actualizada la consulta de portada pública para listar todo programa con aprobación definitiva (`aprobado_va_firma = 1`), corrigiendo la visibilidad de asignaturas institucionales y en vacancia de Escuela.
- **Pruebas E2E y Documentación Viva**:
  - `tests/e2e/specs/07-circuito-programas.spec.js` y `08-monitoreo-reportes.spec.js`: Agregadas aserciones para visor PDF embebido, botón/modal de comentario sin aprobar/desaprobar con recarga opcional y reporte histórico de 5 años filtrado por Escuela.
  - Actualizados `README.md`, `DOCUMENTACION_TECNICA.md`, `DECISIONES.md` (`ADR-028`), `MEMORIA_TRABAJO.md`, `docs/Manual de Uso_TRAZA_UNPA UARG.docx` y los PDFs oficiales en `docs/` (`Especificación de requerimientos funcionales.pdf` ampliado a `RF-01`..`RF-27` y 14 Reglas de Negocio, `TRAZA - Sistema de Trazabilidad de Programas Analiticos.pdf`, `Guia para personal administrativo - TRAZA.pdf` y `Modelo de Casos de Uso.pdf`).

### Verificación
- **Sintaxis PHP (`php -l`)**: 10/10 archivos modificados sin errores de sintaxis.
- **Corrección Anti-CSRF en `vista/asignaturasDeProfesor.php`**: Agregado `ControlAcceso::campoCsrf()` faltante en `#formEnviarRevision` (detectado al automatizar el circuito completo de punta a punta).
- **Corrección de Descarga Pública y Portada Pública (`vista/programa.descargarPDF.php`, `lib/consultaAjax/visualizar.programa.cargar.carreras.php`, `controlSistema/ManejadorAsignatura.php`)**: Evaluada la descarga pública de programas aprobados antes de instanciar `ControlAcceso` (evitando redirección al login desde el enlace del correo) y desacoplada la consulta pública de carreras y asignaturas respecto de la vigencia de planes de estudio (`carrera_asignatura.activo = 1`).
- **Nuevo Módulo 11 de Pruebas E2E (`tests/e2e/specs/11-circuito-completo-y-requerimientos.spec.js`)**: Agregados `CP-E2E-41`, `CP-E2E-42` y `CP-E2E-43` validando el circuito completo de 5 etapas, los 3 estados de comentario (solo Escuela y VA), recarga opcional, descarga pública sin login, portada pública y reporte 5 años por Escuela/Docente (**44 pruebas E2E en total**).
- **Documentación del Requerimiento Pendiente (`RF-28`)**: Documentado formalmente en `Especificación de requerimientos funcionales.pdf`, `TRAZA - Sistema de Trazabilidad de Programas Analiticos.pdf` y `docs/GUIA_TRASPASO_Y_RECOMENDACIONES_BECARIO.md` el requerimiento pendiente de **plazos diferenciados por 1.° y 2.° cuatrimestre por asignatura** (período aún no definido institucionalmente).

---

## [2026-11-27] — Guía de Traspaso para Futuro Becario, Recomendación Segura de `rclone` y Cierre Verificado CI 4/4

### Creado / Actualizado
- **`docs/GUIA_TRASPASO_Y_RECOMENDACIONES_BECARIO.md` (Creado en repositorio y publicado como Google Doc en `01_Documentacion/` de Drive)**:
  - Documenta la línea base verificada de TRAZA (`4/4` checks en verde en GitHub Actions Run #6, `41/41` pruebas E2E aprobadas en Linux Apache + MariaDB, `299/299` archivos PHP sin errores).
  - Incluye checklist del Día 1 para el próximo becario (accesos GitHub/Drive, puesta en marcha local XAMPP/Docker y pruebas), pendientes antes de producción (afectaciones docentes de CNE y CS + requerimiento adicional) y guía de recomendaciones seguras para evaluar la automatización opcional con `rclone copy` usando una cuenta institucional/dedicada (evitando cuentas personales de Gmail y prohibiendo `rclone sync`).
- **`TRAZA_Repositorio_Completo_2025-2026.zip` (Actualizado en Google Drive)**: Regenerado incluyendo la normalización SQL Linux (`ADR-027`), la reparación del pipeline CI/CD (`ADR-026`) y la nueva Guía de Traspaso en `docs/`.

### Verificación
- **GitHub Actions Run #6 (`TRAZA CI/CD Pipeline`, commit `683d6e1`)**: 4/4 checks aprobados (`Verificación de Secretos y Reglas Perimetrales`, `Linting PHP y Composer`, `Construcción Dockerfile` y `41/41 Pruebas E2E Playwright`).

---

## [2026-11-27] — Compatibilidad Total con Linux / Docker: Normalización SQL a Minúsculas y Case-Sensitivity PHP (`ADR-027`)

### Corregido
- **37 archivos PHP (`modeloSistema/`, `controlSistema/`, `vista/`, `lib/consultaAjax/`, `gestionarBibliografia/`)**: Normalizadas 96 referencias de nombres de tablas SQL en MAYÚSCULAS (`ASIGNATURA`, `CARRERA`, `PLAN`, `DEPARTAMENTO`, `PROFESOR`, `PROGRAMA`, `PLAN_ASIGNATURA`, `LIBRO`, `REVISTA`, `RECURSO`, `OTRO_MATERIAL`) a minúsculas para compatibilidad estricta con MariaDB/MySQL en Linux (`lower_case_table_names = 0`).
- **`vista/subir.programa.procesar.php`**: Corregida ruta case-sensitive `BDconexionSistema.Class.php` → `BDConexionSistema.Class.php`.
- **`DECISIONES.md`**: Agregado `ADR-027`.

### Verificación
- **Linting PHP (`php scripts/lint.php`)**: 299/299 archivos PHP validados sin errores de sintaxis.
- **Auditoría automatizada**: 0 nombres de tablas SQL en mayúsculas y 0 discrepancias de capitalización en `require/include`.

---

## [2026-11-27] — Reparación de Pipeline CI/CD (`e2e-playwright-tests`), Consolidación SQL Compatible MariaDB y Publicación en GitHub (`ADR-026`)

### Modificado
- **`scriptBD/02_ESTRUCTURA - bdgef_traza.sql`, `scriptBD/03_DATOS - bdgef_traza.sql` y `scriptBD/04_migracion_circuito_traza.sql`**: Consolidado el esquema real de las 24 tablas de `bdgef_traza` y los 28 usuarios/datos de referencia con collations compatibles con MariaDB 10.6+ y MySQL 8/9, más migración idempotente con `USE bdgef_traza;`.
- **`tests/e2e/helpers/db.helper.js`**: Soporte multiplataforma (`PHP_BIN` / Linux `php` / Windows XAMPP) para ejecución en GitHub Actions Ubuntu.
- **`.github/workflows/ci.yml`**: Reparado el job `e2e-playwright-tests` (instalación de Composer, eliminación de `cache-dependency-path` a `package-lock.json` inexistente y ejecución sobre Apache 2.4 + PHP 8.2 real en `http://localhost/traza/` vía Docker `--network host` para validar cabeceras y reglas `.htaccess`).
- **`DECISIONES.md`**: Agregado `ADR-026`.

### Verificación
- **Importación limpia de los 4 scripts SQL**: Verificada sobre base temporal limpia (`24` tablas, `28` usuarios, `0` errores SQL).
- **Commit y push en GitHub (`florenciamendezz/traza`, rama `main`)**: Cambios publicados y pipeline CI/CD disparado para verificación en GitHub Actions.

---

## [2026-11-27] — Actualización Integral de Documentación, Manuales con Capturas TRAZA y Remoto del Repositorio

### Creado / Actualizado
- **Manuales Institucionales (`docs/` y Google Drive `01_Documentacion/`)**:
  - **`Manual de Uso_TRAZA_UNPA UARG.docx`**: Retiradas etiquetas de borrador y marcadores temporales (`[DD/MM/AAAA]`, `[ruta_sistema]`), actualizado subtítulo a *Sistema de Trazabilidad de Programas Analíticos* y reemplazadas **20 capturas de pantalla en alta definición** tomadas directamente sobre `http://localhost/traza/` mostrando `TRAZA UARG` (portada, barras Profesor/VA, Mis Asignaturas, Carga PDF, Revisar Programa, Evaluación/Firma, Vigencias, Monitoreo, Seguimiento, Informe Gerencial con 8 KPIs y gráficos, Carreras, Materias, Planes, Profesores, Usuarios y Roles).
  - **`Manual de Instalacion_TRAZA_UNPA UARG.docx`**: Actualizados todos los comandos, scripts SQL (`bdgef_traza`, `traza_app`, `02_ESTRUCTURA - bdgef_traza.sql`, `03_DATOS - bdgef_traza.sql`, `04_migracion_circuito_traza.sql`), rutas (`/traza`, `C:\xampp\htdocs\traza`, `/var/www/html/traza`), URL del repositorio (`florenciamendezz/traza`) y regeneradas **7 capturas en alta definición** (6 consolas/terminales + portada operativa TRAZA).
- **Documentos Institucionales y de Ingeniería (`docs/` y Google Drive `01_Documentacion/`)**:
  - **`TRAZA - Sistema de Trazabilidad de Programas Analiticos.pdf`** (reemplaza `Sistema de Gestión de Programas Analiticos.pdf`): Actualizado a identidad TRAZA, repositorio `florenciamendezz/traza (rama main)`, stack real PHP 8.2 / Composer 2 / Docker / Playwright 41 E2E, diagrama de arquitectura con `bdgef_traza` y estado de carga pendiente de afectaciones docentes.
  - **`Guia para personal administrativo - TRAZA.pdf`**: Actualizada a identidad oficial TRAZA con diagrama del circuito de 5 etapas, Google Sign-In institucional y distribución final a Profesor, EaD/Rectorado y Biblioteca.
  - **`Especificación de requerimientos funcionales.pdf`**, **`Fuentes base del proyecto.pdf`** y **`Modelo de Casos de Uso.pdf`**: Actualizados a la denominación definitiva **TRAZA — Sistema de Trazabilidad de Programas Analíticos** (retirando notas de denominación provisoria).
- **Repositorio Git y Entrega en Google Drive**:
  - Actualizada la referencia del repositorio a `https://github.com/florenciamendezz/traza.git` en `.git/config` y `LEEME_ENTREGA_2025-2026.md`.
  - Regenerado y actualizado `TRAZA_Repositorio_Completo_2025-2026.zip` en Google Drive incluyendo toda la documentación y manuales actualizados dentro de `docs/`.

### Verificación
- **Auditoría automatizada de ambos `.docx`**: 0 referencias residuales a `vaspa`, `bdgef_vaspa`, `[DD/MM/AAAA]`, `[ruta_sistema]` o `Borrador de Prueba`.
- **Inspección visual de capturas y PDFs**: Verificadas capturas de portada, barras `TRAZA UARG`, revisión de programa, monitoreo, informe gerencial con KPIs y portada/páginas del Documento Informativo PDF.

---

## [2026-11-27] — Rebranding Integral a TRAZA (*Sistema de Trazabilidad de Programas Analíticos*) y Publicación en Google Drive (`ADR-025`)

### Modificado / Renombrado
- **Configuración, Rutas y Base de Datos**:
  - `lib/Constantes.Class.php`: Actualizadas constantes a `NOMBRE_SISTEMA = "TRAZA"`, `NOMBRE_SISTEMA_COMPLETO`, rutas `/traza`, `http://localhost/traza/...` y esquema `bdgef_traza`.
  - `modelo/BDConexion.Class.php`, `modeloSistema/BDConexionSistema.Class.php`, `.env.example`, `.gitignore`: Esquema por defecto actualizado a `bdgef_traza` y URL por defecto a `http://localhost/traza`.
  - `scriptBD/`: Renombrados `02_ESTRUCTURA - bdgef_traza.sql`, `03_DATOS - bdgef_traza.sql` y `04_migracion_circuito_traza.sql` con esquema `bdgef_traza`.
- **Docker, Composer, CI/CD y Seguridad Perimetral**:
  - `Dockerfile`, `docker-compose.yml` (`traza-app`, `traza-db`, `traza-net`, volúmenes `traza_*`, `traza-security.ini`), `composer.json` (`uarg-unpa/traza`), `.github/workflows/ci.yml` (`TRAZA CI/CD Pipeline`), `.htaccess`, `scriptBD/.htaccess`, `programas/.htaccess`, `archivos/.htaccess`, `lib/Env.Class.php` y `scripts/lint.php`.
- **Interfaz Web, Reportes y Activos Visuales**:
  - `lib/img/TRAZA_isotipo.png` (renombrado desde `VASPA_isotipo.png`, eliminados los logos antiguos `VASPA Logo*.png` con texto heredado).
  - `app/index.php`, `gui/navbar.php`, `gui/navbar2.php`, `gui/footer.php`, `lib/css/premium.css`, `modeloSistema/MYPDF.php`, `gestionarBibliografia/ajaxLibros/addRecord.php`.
  - `generarReporteGerencial.php`, `vista/panelVA.php`, `vista/informeGerencial.programas.php`, `lib/consultaAjax/informeGerencial/tablaProgramasPDFporCarrera.php` y `tablaProgramasPDFporProfesor.php` (títulos, hoja Excel `Dashboard_TRAZA`, PDF `reporte-traza-*`, variables `trazaChart*` e isotipo base64 limpio sin texto VASPA).
- **Notificaciones por Correo, Controladores y Cron**:
  - Renombrado `lib/notificacionesMail/notificacionCircuitoVaspa.php` → `lib/notificacionesMail/notificacionCircuitoTraza.php` (clase `notificacionCircuitoTraza`).
  - Actualizadas las invocaciones en los 8 controladores de `controlSistema/` y `cron/avisoRetrasoCircuito.php`, resto de archivos en `lib/notificacionesMail/` y plantillas HTML en `lib/plantillaMail/`.
- **Pruebas E2E (`tests/e2e/`)**:
  - Actualizados `package.json`, `playwright.config.js` (con soporte `PLAYWRIGHT_BASE_URL` y default `http://localhost/traza/`), helpers PHP portables con `__DIR__`, `auth.helper.js`, `db.helper.js`, `01-autenticacion.spec.js` y `10-seguridad-endurecimiento.spec.js`.
- **Documentación y Trazabilidad**:
  - Actualizados `README.md`, `DOCUMENTACION_TECNICA.md`, `docs/seguridad/hardening-entorno-xampp.md`, `DECISIONES.md` (`ADR-025`), `MEMORIA_TRABAJO.md`, `AGENTS.md`, `.agents/rules/trazabilidad-y-memoria.md` y nota de referencia en `INFORME_AUDITORIA.md`.
- **Entrega en Google Drive**:
  - Publicada la carpeta `TRAZA - Sistema de Trazabilidad de Programas Analíticos (2025-2026)` dentro de la carpeta compartida institucional con el paquete limpio `TRAZA_Repositorio_Completo_2025-2026.zip` y documentación navegable.

### Verificación
- **Linting PHP (`php scripts/lint.php`)**: 299/299 archivos PHP del proyecto validados sin errores de sintaxis.
- **Auditoría de referencias residuales**: Verificación automatizada confirmando 0 referencias residuales a `vaspa` / `bdgef_vaspa` en código fuente, SQL oficial, Docker, CI y pruebas E2E.
- **Despliegue local (`C:\xampp\htdocs\traza` + `bdgef_traza`)**: Clonado íntegro de `bdgef_vaspa` → `bdgef_traza` (24/24 tablas, 28 usuarios) y verificación HTTP 200 en `http://localhost/traza/app/index.php`.
- **Suite Automatizada E2E de Playwright (`C:\xampp\htdocs\traza\tests\e2e`)**: **41/41 pruebas aprobadas** (`CP-E2E-01` a `CP-E2E-40`, incluyendo `CP-E2E-26B` y bloqueo HTTP 403 sobre `scriptBD/02_ESTRUCTURA - bdgef_traza.sql`).

---

## [2026-11-23] — Respaldo Completo de la Base de Datos (`bdgef_vaspa`)

### Creado / Respaldo Operativo (no versionado)
- **`scriptBD/backup_bdgef_vaspa_20261123_145338.sql` (Creado, ignorado por `.gitignore`)**:
  - Generado volcado completo de la base de datos activa `bdgef_vaspa` (instancia local MySQL Server 9.5 en `127.0.0.1:3306`) utilizando `mysqldump` con opciones `--single-transaction --routines --triggers --events --hex-blob --add-drop-table --set-gtid-purged=OFF --default-character-set=utf8mb4 --databases bdgef_vaspa`.
  - Ubicado dentro de `scriptBD/`, protegido contra acceso web externo por `scriptBD/.htaccess` (`Require all denied` — cumplimiento `SEC-014`) y excluido del control de versiones mediante `.gitignore` (`scriptBD/backup_*.sql`).

### Verificación
- **Integridad del volcado**: Código de salida `0`, tamaño `2.17 MB` (`2.276.962` bytes), `24/24` definiciones `CREATE TABLE` exportadas, `22` bloques `INSERT INTO` y cierre verificado (`-- Dump completed on 2026-11-23 14:53:40`).

---

## [2026-11-12] — Mejora Ejecutiva del Dashboard Gerencial y Exportación Avanzada a Excel (`.xlsx` tipo DRE Detallado) y PDF (`.pdf` con Gráficos Incrustados)

### Modificado / Dashboard e Informes Gerenciales
- **`vista/informeGerencial.programas.php` (Modificado)**:
  - Rediseñadas las tarjetas de indicadores (`.kpi-card`) en una grilla simétrica **4x2 de tarjetas anchas** (`minmax(235px, 1fr)`), eliminando el recorte de texto (`text-overflow: ellipsis`) y quitando los íconos para que cada título, valor y descripción se lea completo y limpio:
    - **Total de Asignaturas** (`100% del padrón`).
    - **Programas Aprobados** (`% aprobación vigente`).
    - **Sin PDF (Faltantes)** (`% pendiente de carga`).
    - **Con PDF Cargado** (`% con archivo PDF`).
    - **En Revisión Activa** (`En circuito de evaluación`).
    - **Devueltos al Docente** (`Con observaciones`).
    - **En Atraso (+15 Días)** (`Demora mayor a 15 días`).
    - **Avance de Aprobación** (tarjeta institucional UNPA `#1d262d` con acento `#9ab300`).
  - Implementadas las funciones reutilizables `personalizarExcelEjecutivo(xlsx, config)` y `personalizarPdfEjecutivo(doc, config)` conectadas a las 3 pestañas del Informe Gerencial (*Por Carrera*, *Por Profesor Responsable* e *Historial de Presentaciones 5 Años*):
    - **Exportación Excel (`.xlsx` estilo *"Dashboard Academy"*)**:
      - Ocultación automática de las líneas de cuadrícula por defecto de Excel (`showGridLines="0"`) para darle aspecto de aplicación de escritorio y renombrado de hoja a `Dashboard_VASPA`.
      - **Barra superior de navegación en Azul Marino (`#1B4965`)** en la Fila 1 (iniciando directamente desde la Columna A, sin barra lateral izquierda) con bloques tipo pestañas y una **pestaña activa en Blanco (`#FFFFFF`) con texto azul marino en negrita (`Relatorio Detallado`)**.
      - **Encabezados de tabla en Azul Marino (`#1B4965`)** con texto blanco en negrita, columnas descriptivas en gris suave (`#F3F4F6`) y celdas de estado coloreadas con la paleta exacta de referencia: **Verde Salvia (`#9BC586`) con texto blanco en negrita** para `Sí`/`Aprobado`, **Salmón/Coral (`#F2A679`) con texto blanco en negrita** para `No`/`Falta PDF`/`No presentado`/`Devuelto`, y **Gris claro (`#F3F4F6`) con texto oscuro en negrita** para estados neutros (`En revisión`/`Borrador`).
    - **Exportación PDF (`.pdf` Ejecutivo)**: Generación de documento mediante `pdfmake` con banner institucional UNPA-UARG, grilla ejecutiva 2x4 de tarjetas KPI a todo color, **incrustación automática de los gráficos de Dona y Barras Comparativas** en alta resolución (`chart.getImageURI()`) y tabla detallada con celdas semafóricas.
- **`vista/revisar.programa.pdf.php`, `controlSistema/programa.actualizar.pdf.php` y `controlSistema/programa.revisar.actualizar.estado.pdf.php` (Modificados)**:
  - Retirado el bloque inferior duplicado *"Panel de Evaluación y Comentarios (Exclusivo Escuela / Vinculación)"* (que incluía la opción ambigua *"Solo dejar comentario (Mantener estado)"*), unificando todas las acciones de revisión en los botones principales superiores del circuito (**`Subir PDF Firmado`**, **`Enviar al Siguiente Paso`**, **`Desaprobar y Devolver`** y **`Confirmar Aprobación Final`**) y conservando debajo únicamente el **Historial de Comentarios**.
  - Incorporado un campo de texto opcional (**`Comentario u observación (opcional)`** / `name="comentarioAprobacion"`) directamente dentro de los modales **`#modalSubirFirmado`** (*Subir Programa PDF Firmado*) y **`#modalAprobarFinal`** (*Confirmar Aprobación Final*), permitiendo a los revisores dejar observaciones o notas al aprobar un programa sin bloquear el avance del circuito, registrándolas en `programa_devoluciones` (con insignia verde **`Nota de Aprobación`**) y notificándolas por correo al docente.
- **`lib/consultaAjax/informeGerencial/tablaProgramasPDFporCarrera.php` y `lib/consultaAjax/informeGerencial/tablaProgramasPDFporProfesor.php` (Modificados)**:
  - Actualizada la estructura HTML de las tarjetas KPI para mostrar sub-etiquetas de porcentajes (`% aprobación vigente`, `% pendiente de carga`, `% con archivo PDF`, `100% del padrón`, etc.).
  - Mejorados los gráficos de Google Charts (`drawDashboardCharts` / `drawDashboardChartsProf`) e implementado renderizado off-screen en **Alta Definición (`1200 x 780 px` ~ 350 DPI)** con tipografía escalada (`fontSize: 28-30`) para que las imágenes capturadas en `window.vaspaChartDonaURI` / `window.vaspaChartBarrasURI` se vean completamente nítidas al incrustarse y hacer zoom en el PDF exportado.
- **`README.md`, `AGENTS.md` y `.agents/rules/trazabilidad-y-memoria.md` (Creados / Modificados)**:
  - Redactado el documento maestro [`README.md`](./README.md) con el catálogo exhaustivo de **todas las pantallas activas del sistema (`app/` y `vista/`)**, la matriz de los **5 roles autenticados (`Profesor`, `Director de Escuela`, `Vinculación Académica`, `Director de Departamento`, `Administrador`) + acceso público comunitario**, el diagrama y desglose de los **3 caminos del circuito de 5 etapas** (incluyendo devoluciones y comentarios opcionales al aprobar) y el mapa de la suite E2E de Playwright.
  - Incorporada la regla obligatoria en [`AGENTS.md`](./AGENTS.md) y [`.agents/rules/trazabilidad-y-memoria.md`](./.agents/rules/trazabilidad-y-memoria.md) para que cualquier cambio futuro en un flujo, rol o pantalla actualice automáticamente `README.md` junto con `CHANGELOG.md`, `DECISIONES.md` y `MEMORIA_TRABAJO.md`.

### Verificación
- **Linting PHP (`php -l`)**: 0 errores de sintaxis en los 3 archivos modificados.
- **Suite Automatizada E2E (`specs/08-monitoreo-reportes.spec.js`)**: 3/3 pruebas aprobadas (`CP-E2E-31`, `CP-E2E-32` y `CP-E2E-33`).

---

## [2026-11-12] — Rediseño Visual Institucional Estilo UNPA-UARG (`SIT UNPA-UARG`) y Corrección de Filtros de Selección

### Modificado / Identidad Visual y Estilos
- **`app/index.php`, `gui/navbar.php`, `gui/footer.php`, `lib/css/premium.css`, `vista/inicio.php`, `vista/asignaturas.departamentos.php` y `vista/asignaturas.profesores.php` (Modificados)**:
  - Aplicada la identidad visual oficial de los sistemas de la **UNPA-UARG (`SIT UNPA-UARG`)**, siguiendo el diseño de referencia (`eRecibo UARG`):
    - **Encabezado (`navbar`)**: Fondo carbón institucional (`#1d262d`), franja inferior verde lima (`border-bottom: 4px solid #9ab300`), marca `VASPA UARG` con subtítulo `SIT UNPA-UARG` y botones activos/hover en bloque verde lima (`#9ab300`).
    - **Portada y Tarjetas (`.card-premium`, `.uarg-main-card`)**: Fondo de página gris claro (`#f2f2f2`), tarjetas blancas rectangulares con sombra suave, encabezados limpios en azul marino (`#003366`), subtítulos en azul celeste (`#0088cc`), aviso importante en rojo y botonera de acceso estilo UARG (`Manual` + Google Sign-In).
    - **Pie de página (`footer`)**: Fondo `#1d262d` con borde superior verde lima (`#9ab300`), copyright `© Servicio de Informática y Telecomunicaciones (SIT) - UARG` y enlaces `Portal UARG :: Manual de Uso`.
- **`app/salir.php`, `gui/navbar.php`, `gui/footer.php` y `lib/bootstrap-4.1.1-dist/css/bootstrap.css` (Corregidos)**:
  - Eliminado el recuadro blanco duplicado en `.container` (`background-color: #fff; box-shadow: ...`) dentro de `bootstrap.css` y `premium.css`, que generaba un marco blanco extra alrededor de todas las tarjetas `.card-premium`.
  - Corregido el `Warning: Undefined array key "usuario"` en `gui/footer.php` al visitar `app/salir.php` (donde la sesión ya fue destruida), y ocultado el cartel vacío `Conectad@ como` y el botón `Salir` en `gui/navbar.php` cuando no hay sesión activa.
- **`vista/revisar.programas.php` y `vista/carreras.materias.php` (Modificados)**:
  - Reestructurados los bloques de filtros de **Carrera** y **Plan de Estudio** dentro de un contenedor `.filtro-box` con grilla alineada (`row align-items-end`, `col-md-6`), etiquetas superiores de bloque (`d-block mb-2`) y controles `.selectpicker.form-control` de ancho completo (`100%`).
- **`lib/css/premium.css` (Modificado)**:
  - Añadidos estilos unificados para `.filtro-box`, etiquetas de filtros y botones desplegables de `.bootstrap-select > .dropdown-toggle` (altura uniforme de `42px`, bordes redondeados de `10px`, borde `#cbd5e1`, sombra sutil y anillo de foco `#6366f1`), además de estilos de respaldo para `<select>` nativos.
- **Reemplazo de CDN externo por librerías locales en 14 vistas (`vista/*.php`) y ajuste de CSP (`.htaccess`)**:
  - Detectado que la cabecera `Content-Security-Policy` de `.htaccess` bloqueaba la carga de `popper.min.js` y `bootstrap-select` desde `cdnjs.cloudflare.com`, provocando que los selectores se renderizaran como `<select>` nativos sin estilos y desalineados.
  - Reemplazadas las referencias CDN por las copias locales `../lib/popper/popper.min.js`, `../lib/bootstrap-select/bootstrap-select.min.css` y `../lib/bootstrap-select/bootstrap-select.min.js` en `vista/revisar.programas.php`, `vista/panelVA.php`, `vista/carreras.materias.php`, `vista/informeGerencial.programas.php`, `vista/asignatura.equipoCatedra.php`, `vista/asignaturas.correlativas.php`, `vista/asignaturas.departamentos.php`, `vista/asignaturas.profesores.php`, `vista/monitoreo.circuito.php`, `vista/plan.asignaturas.php`, `vista/programa.formulario.cargaMasiva.php`, `vista/programa.procesar.cargaMasiva.php`, `vista/programa.seguirPdf.php`, `vista/subir.programa.formulario.php` y `vista/visualizar.programaPdf.listar.ubicacion.php`.
  - Actualizada la directiva `Content-Security-Policy` en `.htaccess` para permitir también `https://cdnjs.cloudflare.com` y `https://www.gstatic.com` (requerido por Google Charts en Informe Gerencial).

### Verificación
- **Linting PHP (`php -l`)**: 0 errores de sintaxis en las vistas modificadas.
- **Suite Automatizada E2E**: Verificada la navegación y el circuito de revisión de programas sin regresiones.

---

## [2026-11-05] — Mejora Funcional: Envío Automático del Programa Aprobado en el Último Paso a Educación a Distancia / Rectorado (`rfarias@unpa.edu.ar`) y Biblioteca (`biblioteca@uarg.unpa.edu.ar`)

### Modificado / Notificaciones del Circuito
- **`lib/notificacionesMail/constantesMail.php`, `lib/funcionesUtiles/constantesMail.php` y `.env.example` (Modificados)**:
  - Definidas las constantes `MAIL_EDUCACION_DISTANCIA` (por defecto `rfarias@unpa.edu.ar`) y `MAIL_BIBLIOTECA` (por defecto `biblioteca@uarg.unpa.edu.ar`), configurables mediante variables de entorno `MAIL_EDUCACION_DISTANCIA_USER` y `MAIL_BIBLIOTECA_USER`.
- **`lib/notificacionesMail/notificacionCircuitoVaspa.php` (Modificado)**:
  - Añadido soporte en `enviarCorreo()` para adjuntar el archivo PDF físico (`$mail->addAttachment()`) del programa aprobado.
  - Añadido `obtenerDestinatariosFinales()` y actualizado `notificarAprobacionFinal()` (invocado en el último paso cuando Vinculación Académica confirma la firma final) para que, además de notificar al profesor responsable, envíe el programa aprobado (con el PDF adjunto y enlace de descarga) a **Educación a Distancia / Rectorado** (`rfarias@unpa.edu.ar`) y **Biblioteca** (`biblioteca@uarg.unpa.edu.ar`).
- **`lib/notificacionesMail/notificacionProgramaAprobadoDesaprobado.php` (Modificado)**:
  - Actualizado `enviarNotificacionProfesor()` en el flujo legacy para despachar también el aviso de programa aprobado a `rfarias@unpa.edu.ar` y `biblioteca@uarg.unpa.edu.ar`.
- **`vista/revisar.programa.pdf.php` y `controlSistema/programa.revisar.actualizar.estado.pdf.php` (Modificados)**:
  - Actualizado el texto del modal de **Confirmar Aprobación Final** y el mensaje de éxito para informar explícitamente que el programa aprobado se envía al docente responsable, a Educación a Distancia / Rectorado (`rfarias@unpa.edu.ar`) y a Biblioteca (`biblioteca@uarg.unpa.edu.ar`), mostrando dinámicamente los correos configurados en `.env`.
- **`controlSistema/programa.enviar.revision.php` y `controlSistema/programa.revisar.actualizar.estado.pdf.php` (Corregidos)**:
  - Corregidos los nombres de columnas en la consulta de validación de profesor responsable (`ar.idProfesor` y `ar.idAsignatura` en `asignatura_responsable`, y eliminado `a.idProfesor` inexistente en `asignatura`).
- **`controlSistema/programa.enviar.revision.php`, `controlSistema/programa.actualizar.pdf.php`, `controlSistema/programa.revisar.actualizar.estado.pdf.php` y `lib/consultaAjax/revisarPrograma/tablaProgramasAsignaturas.php` (Corregidos)**:
  - Añadida la inclusión explícita de `constantesMail.php` antes de evaluar `MAIL_DEPTO_CS` / `MAIL_DEPTO_CNE` en la validación de jurisdicción del Director de Departamento (evitando que `defined('MAIL_DEPTO_CS')` diera `false` y asignara por error el departamento `1` al Director de Ciencias Sociales `2`).
  - Corregido también el filtro de departamento en `tablaProgramasAsignaturas.php` (`DCNE = 1`, `DCS = 2`).

### Verificación
- **Linting PHP (`php -l`)**: 0 errores de sintaxis en los 6 archivos modificados.
- **Verificación de destinatarios**: `notificacionCircuitoVaspa::obtenerDestinatariosFinales()` devuelve `rfarias@unpa.edu.ar, biblioteca@uarg.unpa.edu.ar`.

---

## [2026-11-05] — Mejora Funcional: Soporte de Múltiples Correos Institucionales (mínimo 2) para el Rol Vinculación Académica (Secretaría + Vinculación)

### Modificado / Funcionalidad y Notificaciones
- **`app/usuario.crear.php` y `app/usuario.modificar.php` (Modificados)**:
  - Al seleccionar el rol **Vinculación Académica** (`id_rol = 11`), la interfaz despliega dinámicamente un segundo campo obligatorio de correo institucional (`@uarg.unpa.edu.ar`) junto con la opción de agregar correos institucionales adicionales (`+ Agregar otro email institucional`), dado que este usuario representa tanto a **Secretaría Académica** como a **Vinculación Académica**.
  - En `usuario.modificar.php`, los correos institucionales guardados se desglosan automáticamente en los campos correspondientes al editar el usuario.
- **`app/usuario.crear.procesar.php` y `app/usuario.modificar.procesar.php` (Modificados)**:
  - Validación de negocio en servidor: para el rol **Vinculación Académica** se exige que se ingresen **al menos 2 correos institucionales distintos** con dominio `@uarg.unpa.edu.ar`.
  - Verificación de unicidad individual de cada correo ingresado contra todos los correos existentes en la tabla `usuario` (evitando colisiones parciales o totales) y almacenamiento normalizado separado por comas en `usuario.email`.
- **`app/usuario.ver.php` (Modificado)**:
  - Visualización estructurada en lista (`<ul><li>`) cuando el usuario posee múltiples correos institucionales asociados.
- **`lib/ControlAcceso.Class.php` (Modificado)**:
  - Actualizado `UsuarioSesion::buscarUsuarioBd()` para permitir que un usuario con múltiples correos institucionales registrados (separados por coma o punto y coma en `usuario.email`) pueda autenticarse e iniciar sesión con cualquiera de sus correos institucionales configurados.
- **`lib/notificacionesMail/notificacionCircuitoVaspa.php` y `controlSistema/programa.aviso.manual.php` (Modificados)**:
  - Añadidos los métodos `normalizarDestinatarios()` y `obtenerDestinatariosVA()` en `notificacionCircuitoVaspa`, que recopilan todos los correos configurados en `MAIL_SA` y todos los correos asociados al rol **Vinculación Académica** (`id_rol = 11`) en la base de datos, agregando cada dirección mediante `$mail->addAddress()` en los envíos a Vinculación Académica / Secretaría Académica.
- **`tests/e2e/specs/06-operaciones-crud.spec.js` (Modificado)**:
  - Añadido caso de prueba automatizado `CP-E2E-26B` que verifica la obligatoriedad de al menos 2 correos institucionales para el rol Vinculación Académica, el alta exitosa y el inicio de sesión efectivo con ambos correos institucionales (`secretaria.qa@uarg.unpa.edu.ar` y `vinculacion.qa@uarg.unpa.edu.ar`).

### Verificación
- **Linting PHP (`php -l`)**: 0 errores de sintaxis en los 8 archivos PHP intervenidos.
- **Suite Automatizada E2E (`specs/06-operaciones-crud.spec.js`)**: Ejecutados los 11 tests del módulo CRUD (incluyendo `CP-E2E-26B`) con 100% de aprobación.

---

## [2026-11-04] — Post-Fase 4: Instalación Efectiva de Dependencias Composer (`vendor/`), Actualización de jQuery 3.7.1 y Limpieza (`SEC-013`)

### Modificado / Seguridad y Dependencias
- **`composer.json` y `composer.lock` (Modificado / Creado)**:
  - Añadido `tecnickcom/tcpdf: ^6.7` y ejecutado `composer update`, instalando en `vendor/` las versiones actualizadas `phpmailer/phpmailer` (`v6.12.0`), `tecnickcom/tcpdf` (`v6.11.4`) y `vlucas/phpdotenv` (`v5.8.0`).
- **`lib/PHPMailer/PHPMailerAutoload.php` (Modificado)**:
  - Conectado automáticamente a `vendor/autoload.php` registrando alias retrocompatibles (`PHPMailer`, `SMTP`, `phpmailerException`) hacia `\PHPMailer\PHPMailer\*` (v6.12.0), manteniendo fallback local si `vendor/` no existe.
- **`modeloSistema/MYPDF.php` (Modificado)**:
  - Actualizado para cargar prioritariamente `vendor/tecnickcom/tcpdf/tcpdf.php` (`v6.11.4`), con fallback a `lib/tcpdf/tcpdf.php`.
- **`lib/JQuery/jquery-3.3.1.js` (Actualizado)**:
  - Reemplazado el contenido por **jQuery v3.7.1** oficial conservando el nombre de archivo para compatibilidad con todas las vistas existentes y mitigando `CVE-2019-11358` y `CVE-2020-11022`.
- **`.agents/teamwork/` (Eliminado)**:
  - Limpiado el directorio local de logs intermedios de subagentes para liberar espacio en disco.

### Verificación
- **`composer audit`**: `No security vulnerability advisories found` (0 vulnerabilidades en dependencias instaladas).
- **`php scripts/lint.php`**: 301/301 archivos PHP validados sin errores de sintaxis.

---

## [2026-11-03] — Fase 4: Mantenimiento Continuo, DevOps, Docker, Composer y CI/CD

### Añadido / DevOps y Configuración
- **`composer.json` (Creado)**:
  - Definido manifiesto formal de dependencias para PHP 8.2+ con extensiones requeridas (`mysqli`, `pdo_mysql`, `mbstring`, `fileinfo`, `json`) y dependencias base (`vlucas/phpdotenv: ^5.6`, `phpmailer/phpmailer: ^6.9`).
  - Configurado `autoload` tipo `classmap` abarcando las clases del sistema en `modelo/`, `modeloSistema/`, `controlSistema/`, `lib/` y utilitarios.
  - Añadidos scripts de proyecto `composer lint` (invoca `scripts/lint.php`), `composer test` (suite Playwright) y `check-composer` (`composer validate --strict`).
- **`scripts/lint.php` (Creado)**:
  - Script de validación sintáctica multiplataforma que recorre el repositorio y ejecuta `php -l` con filtrado inteligente a nivel de directorio, validando el 100% de los archivos PHP del código fuente de VASPA.
- **`Dockerfile` (Creado)**:
  - Contenedor de producción/desarrollo basado en `php:8.2-apache` con extensiones de sistema (`mysqli`, `pdo_mysql`, `mbstring`, `fileinfo`, `gd`, `zip`, `opcache`), módulos Apache habilitados (`rewrite`, `headers`, `ssl`), y endurecimiento de seguridad perimetral (`ServerTokens Prod`, `ServerSignature Off`, `expose_php = Off`, `display_errors = Off`, permisos 755/775 de usuario `www-data` y healthcheck integrado).
- **`docker-compose.yml` (Creado)**:
  - Orquestación de servicios desacoplados: servicio web `app` (VASPA en puerto configurable `8080`) y servicio de base de datos `db` (MariaDB 10.6 en puerto local `3307`), con inicialización automática a partir de los scripts en `scriptBD/` montados en `/docker-entrypoint-initdb.d/`, sincronización por healthcheck (`service_healthy`), red aislada `vaspa-net` y persistencia en volúmenes Docker.
- **`.dockerignore` (Creado)**:
  - Exclusión de secretos (`.env`), repositorios locales (`.git`, `.agents`), dependencias de `node_modules/`, artefactos de testing y respaldos `.sql`.
- **`.github/workflows/ci.yml` (Creado)**:
  - Pipeline de Integración Continua para GitHub Actions con 4 jobs:
    1. `php-lint-and-composer`: Validación de `composer.json` y linting sintáctico total con `scripts/lint.php`.
    2. `security-audit`: Auditoría de no versionado de `.env`, presencia de `.env.example` y verificación de integridad de archivos perimetrales `.htaccess`.
    3. `docker-build`: Construcción y verificación de la imagen de producción en Dockerfile.
    4. `e2e-playwright-tests`: Despliegue de servicio MariaDB efímero, inicialización de esquemas `scriptBD/`, servidor PHP local y ejecución de la suite Playwright completa con publicación de reportes.
- **`tests/e2e/specs/10-seguridad-endurecimiento.spec.js` (Creado)**:
  - Renovación y expansión de la suite E2E con 5 nuevos casos de prueba automatizados (`CP-E2E-36` a `CP-E2E-40`) que validan cabeceras de seguridad HTTP (`nosniff`, `SAMEORIGIN`, `CSP`, `Referrer-Policy`), flags de sesión (`HttpOnly`, `SameSite=Lax`), bloqueo de acceso web a esquemas SQL en `scriptBD/` (HTTP 403), restricción de scripts de mantenimiento a consola CLI (HTTP 403) y protección Anti-CSRF ante peticiones POST forjadas.
- **`.gitignore` (Modificado)**:
  - Añadidas excepciones explícitas para permitir `!docker-compose.yml`, `!docker-compose.*.yml`, `!.github/` e ignorar `/vendor/`.

### Modificado / Corrección de Sintaxis PHP 8.2
- **`lib/tcpdf/tcpdf_barcodes_1d.php` y `lib/tcpdf/tcpdf_parser.php` (Modificados)**:
  - Corregidos 7 accesos con llaves deprecados en PHP 8.2 (reemplazados por notación de corchetes `[]`), erradicando los últimos errores fatales de parseo en librerías PDF heredadas.

### Verificación
- **Composer**: `composer validate --strict` aprobado al 100% sin advertencias ni errores.
- **Linting de Sintaxis PHP**: `php scripts/lint.php` analizó 301 archivos PHP con 0 errores de sintaxis (100% de aprobación).
- **Validación Docker**: `docker compose config` validado exitosamente sin inconsistencias de sintaxis.
- **Suite Automatizada E2E (Playwright)**: Suite completa expandida a 40 pruebas automatizadas (`CP-E2E-01` a `CP-E2E-40`) ejecutada en su totalidad con 100% de aprobación.

---

## [2026-11-03] — Fase 3: Endurecimiento de Entorno y Severidad Media (`SEC-007`, `SEC-010`, `SEC-012`, `SEC-016`)

### Modificado / Seguridad
- **`lib/ControlAcceso.Class.php` (Modificado)**:
  - Implementado `ControlAcceso::iniciarSesionSegura()` que configura parámetros estrictos de cookies de sesión mediante `session_set_cookie_params()` antes de iniciar la sesión: `httponly = true`, `samesite = 'Lax'`, `secure` condicional a conexiones HTTPS y `session.use_only_cookies = 1`.
  - Implementado `ControlAcceso::configurarEntorno()` que centraliza la política de reporte de errores (`display_errors = 0`, `display_startup_errors = 0` y `log_errors = 1` cuando no está en modo debug según `APP_DEBUG` de `.env`) e inyecta cabeceras de seguridad PHP (`X-Content-Type-Options: nosniff`, `X-Frame-Options: SAMEORIGIN`, `Referrer-Policy: strict-origin-when-cross-origin`).
  - Actualizados `obtenerCsrfToken()` y `validarCsrfToken()` para inicializar la sesión mediante `iniciarSesionSegura()`.
  - Asegurada la regeneración de identificadores de sesión (`session_regenerate_id(true)`) tras autenticación válida.
- **`app/salir.php` (Modificado)**:
  - Implementada destrucción de sesión limpia y segura: vaciado de `$_SESSION = []`, borrado explícito de la cookie `PHPSESSID` en el navegador con fecha en el pasado (`time() - 42000`) respetando los parámetros de dominio y ruta, y destrucción de sesión en servidor (`session_destroy()`).
- **`app/index.php` y `gui/navbar.php` (Modificados)**:
  - Eliminado el hardcodeo de `ini_set('display_errors', 1)` y `ini_set('display_startup_errors', 1)`, delegando la configuración en `ControlAcceso::configurarEntorno()`.
  - Añadido chequeo seguro con operador null coalescing (`$UsuarioSes = $_SESSION['usuario'] ?? null;`) en `gui/navbar.php` previniendo advertencias de variables indefinidas.
- **`lib/consultaAjax/informeGerencial/` (Modificados 3 endpoints)**:
  - Retirado `ini_set('display_errors', 1)` en `tablaProgramasPDFporProfesor.php`, `tablaProgramasPDFporCarrera.php` y `reporteHistorial5Anios.php`.
- **`vista/lista.asignaturas.php` y `vista/lista.asignaturas.correlativas.php` (Modificados)**:
  - Sustituida la llamada a `session_start()` directo por `ControlAcceso::iniciarSesionSegura()`.
- **`.htaccess` en la raíz (Modificado)**:
  - Inyectadas cabeceras HTTP de seguridad perimetrales mediante `mod_headers`:
    - `X-Content-Type-Options: nosniff`
    - `X-Frame-Options: SAMEORIGIN`
    - `Referrer-Policy: strict-origin-when-cross-origin`
    - `Content-Security-Policy: default-src 'self'; script-src 'self' 'unsafe-inline' 'unsafe-eval' https://apis.google.com; style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; font-src 'self' https://fonts.gstatic.com data:; img-src 'self' data: https:; connect-src 'self' https://accounts.google.com https://apis.google.com; frame-src 'self' https://accounts.google.com;`
  - Reafirmada la directiva perimetral `Options -Indexes` para bloqueo absoluto de listado de directorios.
- **`c:\xampp\mysql\bin\my.ini` (Modificado)**:
  - Configurada la directiva `bind-address = 127.0.0.1` en la sección `[mysqld]` para mitigar el hallazgo `SEC-012`, restringiendo el motor de base de datos a conexiones locales.
- **`docs/seguridad/hardening-entorno-xampp.md` (Creado)**:
  - Documentación técnica y guía de endurecimiento de entorno (MariaDB/MySQL, Apache, PHP, permisos del sistema de archivos y checklist de producción).

### Verificación
- **Sintaxis PHP**: 100% de los archivos modificados verificados con `php -l` (0 errores de sintaxis).
- **Inspección de Cabeceras HTTP**: Verificado mediante `curl.exe` que las respuestas HTTP incluyen `X-Content-Type-Options: nosniff`, `X-Frame-Options: SAMEORIGIN`, `Referrer-Policy: strict-origin-when-cross-origin`, `Content-Security-Policy` y cookie con `HttpOnly; SameSite=Lax`.
- **Bloqueo de Navegación de Directorios**: Verificada respuesta `403 Forbidden` ante solicitudes a directorios sin archivo índice (ej. `/lib/`).
- **Destrucción de Sesión y Logout**: Verificado mediante `specs/02-sesion-logout.spec.js` (`CP-E2E-09`) que la sesión y la cookie son destruidas efectivamente.
- **Suite Automatizada E2E (Playwright)**: Ejecución completa de los 35 casos de prueba (`CP-E2E-01` a `CP-E2E-35`) con **35 aprobados (100%)** en 4.0 minutos, certificando cero regresiones funcionales.

---

## [2026-11-02] — Fase 2: Remediación de Severidad Alta (`SEC-003`, `SEC-004`, `SEC-005`, `SEC-006`, `SEC-008`, `SEC-011`, `SEC-013`)

### Modificado / Seguridad
- **`lib/ControlAcceso.Class.php` (Modificado)**:
  - Añadido helper universal de sanitización contextual Anti-XSS `e($valor)` con codificación UTF-8 y preservación estricta de cadenas nulas.
  - Añadida infraestructura de tokens sincronizados Anti-CSRF: `obtenerCsrfToken()`, `campoCsrf()`, `validarCsrfToken()` y `requiereCsrf()`, con soporte dual para formularios (`$_POST['csrf_token']`) y peticiones AJAX (`X-CSRF-Token`).
- **SEC-005: Restricción CLI en scripts de mantenimiento y protección de endpoints AJAX**:
  - Restringidos estrictamente al entorno de línea de comandos (`php_sapi_name() !== 'cli'` con HTTP 403 Forbidden): `create_log_table.php`, `migrate_SA_to_VA.php`, `update_db_schema_escuela.php`, `get_valid_asignatura.php`, `verify_multicast_data.php`, `cron/avisoRetrasoCircuito.php`.
  - Creado archivo `cron/.htaccess` con denegación perimetral absoluta (`Require all denied`).
  - Protegido `generarReporteGerencial.php` exigiendo permiso `PERMISO_GENERAR_INFORME_GERENCIAL`.
  - Protegidos con `ControlAcceso::verificaLogin()` y control RBAC granular en `lib/consultaAjax/`: `equipoCatedra/*`, `enviarNotificacion/*`, `revisarPrograma/planesDeCarrera.php`, `revisarPrograma/tablaProgramasAsignaturas.php` (rol obtenido de sesión, no de POST manipulable), `informeGerencial/*`, `vigenciaProgramas/*`, `planAsignatura/*`, `asignaturaCorrelativa/*`, `cargarAsignaturas.php`, `cargarCarreras.php`, `cargarPlanes.php`, `buscar.asignatura.php`, `cargaDatosUltimoPrograma.php`.
  - Protegida vista `vista/carrera.verAsignaturas.php` exigiendo sesión autenticada.
  - **Preservación Comunitaria**: Se mantuvieron intencionalmente sin autenticación los endpoints de consulta pública `visualizar.programa.cargar.carreras.php` y `visualizarPrograma/tablaProgramasAsignaturas.php` para garantizar la funcionalidad de cara al público general (`CP-E2E-16`).
- **SEC-006: Control RBAC estricto, casteo numérico y anti-path traversal en descarga y generación de PDF**:
  - `vista/programa.descargarPDF.php`: Reescrito completamente con `ControlAcceso::verificaLogin()`, verificación estricta de roles autorizados, casteo `intval($_GET['id'])`, consultas preparadas y contención canónica estricta mediante `realpath()` para evitar escape de directorios (`Path Traversal`).
  - `vista/programa.generarPDF.php`: Endurecido con `ControlAcceso::verificaLogin()`, verificación de roles autorizados y casteo numérico seguro.
- **SEC-008: Endurecimiento de subida de archivos PDF, Magic Bytes y reglas perimetrales `.htaccess`**:
  - Creados archivos `.htaccess` en `archivos/.htaccess` y `programas/.htaccess` desactivando ejecución de scripts (`Options -ExecCGI -Indexes`), bloqueando extensiones ejecutables (`FilesMatch`), deshabilitando motores PHP (`php_flag engine off`) e inyectando `X-Content-Type-Options: nosniff`.
  - Validada extensión obligatoria `.pdf` y verificación estricta de Magic Bytes / Tipo MIME Real con `finfo(FILEINFO_MIME_TYPE) === 'application/pdf'` en `controlSistema/programa.crear.procesar.pdf.php`, `controlSistema/programa.actualizar.pdf.php`, `controlSistema/programa.modificar.procesar.pdf.php` y `vista/subir.programa.procesar.php`.
  - Aplicados límites estrictos de tamaño (10 MB) y saneamiento de rutas con `basename()` y `preg_replace`.
- **SEC-011: Autorización contextual de jurisdicción académica (Anti-IDOR)**:
  - Corregida inversión histórica de IDs de departamento en `vista/revisar.programas.php:33-38` (CNE asignado a ID 1 y CS asignado a ID 2, consistente con la tabla MySQL y `inicio.php`).
  - Implementada verificación contextual estricta de jurisdicción en `controlSistema/programa.revisar.actualizar.estado.pdf.php`, `controlSistema/programa.actualizar.pdf.php` y `controlSistema/programa.enviar.revision.php`: rechaza con HTTP 403 si un Director de Departamento opera sobre asignaturas ajenas, si un Director de Escuela opera sobre asignaturas institucionales, o si un Profesor intenta operar sobre asignaturas donde no es responsable ni equipo docente.
- **SEC-004: Sanitización contextual universal Anti-XSS**:
  - Protegido `gui/navbar.php` escapando con `e()` el nombre del usuario y su rol.
  - Escapadas variables dinámicas y mensajes de estado con `e()` y `urlencode()` en `app/usuario.*.procesar.php`, `app/rol.*.procesar.php`, `app/permiso.*.procesar.php`, `app/usuarios.php`, `app/roles.php`, `app/permisos.php`, `vista/carreras.php`, `vista/carrera.verPlanes.php`, `vista/profesores.php`.
- **SEC-003: Protección Anti-CSRF en formularios POST y peticiones asíncronas**:
  - Inyectada etiqueta `<meta name="csrf-token">` y configuración global `$.ajaxSetup` en `gui/navbar.php`.
  - Inyectado `ControlAcceso::campoCsrf()` en todos los formularios POST del sistema: `carrera.*`, `plan.*`, `profesor.*`, `usuario.*`, `rol.*`, `permiso.*`, `programa.crear.php`, `programa.modificar.pdf.php`, `subir.programa.formulario.php`, modales y formularios de revisión en `revisar.programa.pdf.php`, y formulario de envío a revisión en `inicio.php`.
  - Exigida validación estricta con `ControlAcceso::requiereCsrf()` en todos los procesadores de backend correspondientes.
- **SEC-013: Mitigación de compatibilidad y dependencias en `lib/`**:
  - Corregido error de sintaxis en `lib/PHPMailer/extras/htmlfilter.php:351` reemplazando sintaxis obsoleta con llaves por corchetes (`$attary[$attname]`), logrando compatibilidad plena con PHP 8.2+.
  - Verificada la no existencia de carpetas huérfanas de respaldo de librerías (`lib/tcpdf_backup/`).

### Verificación
- **Sintaxis PHP**: 100% de los archivos modificados y creados verificados con `php -l` (0 errores de sintaxis en 85+ archivos auditados).
- **Control de Acceso y CLI**: Confirmado bloqueo HTTP 403 en scripts de mantenimiento y endpoints AJAX sin sesión.
- **Suite Automatizada E2E (Playwright)**: Ejecución completa de los 35 casos de prueba (`CP-E2E-01` a `CP-E2E-35`) con **35 aprobados (100%)** en 4.0 minutos, certificando cero regresiones en autenticación, navegación, CRUD, circuito de programas, reportes y búsqueda pública.

---

## [2026-11-02] — Fase 1: Remediación Crítica (`SEC-001`, `SEC-002`, `SEC-009`, `SEC-014`, `SEC-015`)

### Modificado / Seguridad
- **`lib/Env.Class.php` (Creado)**: Cargador nativo liviano de variables de entorno desde archivo `.env`, poblando `$_ENV`, `$_SERVER` y `getenv()` con sanitización de comillas y conversiones booleanas.
- **`.env` (Creado, no versionado)**: Variables de entorno operativas para el entorno local XAMPP (`APP_ENV=local`, `APP_DEBUG=true`, credenciales MySQL y SMTP locales).
- **`.env.example` (Creado, versionable)**: Plantilla con valores enmascarados para replicabilidad segura del entorno.
- **`modelo/BDConexion.Class.php` y `modeloSistema/BDConexionSistema.Class.php` (Modificados)**:
  - Migradas credenciales a `Env::get(...)`.
  - Corregida fuga de excepciones en `BDConexionSistema` (eliminado `$e` de la salida pública).
  - Añadidos métodos helper seguros: `queryPrepared()` y `executePrepared()`.
- **`lib/notificacionesMail/constantesMail.php` y `lib/funcionesUtiles/constantesMail.php` (Modificados)**: Migradas credenciales de correo y contraseñas de aplicación a variables de entorno con `Env::get(...)`.
- **`tools.yaml` (Eliminado)**: Retirado del webroot archivo con credenciales de base de datos expuestas.
- **`.gitignore` (Modificado)**: Añadida exclusión estricta para `.env*`, `tools.yaml`, respaldos `.sql`, `.bak`, `.dump` y temporales, preservando `!.env.example` y scripts base de `scriptBD/`.
- **`backup_bdgef_vaspa_*.sql` y `scriptBD/backup_bdgef_vaspa_manual.sql` (Eliminados)**: Retirados volcados de datos del webroot público.
- **`.htaccess` en raíz (Creado)**: Bloqueo de navegación de directorios (`Options -Indexes`) y denegación de acceso HTTP a `.env`, `.git`, `.yaml`, `.sql`, `.bak`, `.dump`, `.log`.
- **`scriptBD/.htaccess` (Creado)**: Bloqueo absoluto de acceso web (`Require all denied`).
- **`login_pruebas.html` (Eliminado)**: Eliminada puerta trasera estática del webroot.
- **`lib/ControlAcceso.Class.php` (Modificado)**:
  - Implementado `ControlAcceso::esEntornoPruebas()` con política *Fail-Closed*.
  - Bloqueo en constructor ante intentos de login simulado si `!esEntornoPruebas()`.
  - Saneamiento en `creaSesion()` con `unset($_SESSION['usuario'])`, `$_SESSION['auth_error'] = true`, `session_regenerate_id(true)` y token CSRF.
  - Parametrizadas con sentencias preparadas: `UsuarioSesion::buscarUsuarioBd()`, `UsuarioSesion::registrarUsuario()`, `UsuarioSesion::setRoles()` y `RolSesion::setPermisos()`.
- **`app/index.php` (Modificado)**:
  - Condicionado `#collapseLoginPruebas` exclusivamente a `ControlAcceso::esEntornoPruebas()`.
  - Despliegue seguro de alerta `.alert-danger` "Usuario No Autenticado." ante `auth_error` o cadena vacía con destrucción limpia.
- **`modelo/BDObjetoGenerico.Class.php` (Modificado)**: Validación de lista blanca regex para nombres de tablas e identificadores de vinculación, y parametrización de `$id` numérico en `__construct` y `setColeccionElementos`.
- **`app/usuario.crear.procesar.php`, `app/usuario.modificar.procesar.php`, `app/usuario.eliminar.procesar.php` (Modificados)**:
  - Parametrización completa con sentencias preparadas de todas las consultas (`SELECT`, `INSERT`, `UPDATE`, `DELETE`).
  - Implementadas transacciones atómicas seguras con `begin_transaction`, `commit` y `rollback`.
  - Retiradas todas las llamadas a `die(errno)` que exponían errores internos.
- **`controlSistema/ManejadorCarrera.php` y `controlSistema/ManejadorProfesor.php` (Modificados)**: Parametrizadas sentencias preparadas en operaciones CRUD (`alta`, `baja`, `modificacion`, `chequearExistencia`, `chequearEmail`).
- **`lib/consultaAjax/` (Modificados 7 endpoints)**: Parametrizadas consultas en `equipoCatedra` (alta y desvinculación), `carrerasMaterias` (asociar, quitar y cambiar estado) y `asignaturaCorrelativa` (agregar y eliminar).

### Verificación
- **Sintaxis PHP**: 100% aprobado (`php -l`) en los 20 archivos PHP modificados o creados sin advertencias.
- **Protección HTTP**: Pruebas con `curl.exe` y PowerShell confirmaron respuestas `403 Forbidden` ante solicitudes a `.env` y `scriptBD/01_bdusuarios.sql`.
- **Resistencia a Inyección SQL**: Prueba con payload `' OR '1'='1` en login rechazada limpiamente como "Usuario No Autenticado" sin alterar el AST de la consulta.
- **Pruebas E2E (Playwright)**: Verificación con suite completa en `tests/e2e/`.

---

## [2026-11-02] — Inicialización de Reglas, Trazabilidad y Auditoría Base

### Agregado
- **[`INFORME_AUDITORIA.md`](./INFORME_AUDITORIA.md)**: Informe integral de Auditoría de Seguridad (Parte A: 16 hallazgos `SEC-001` a `SEC-016`) y Verificación Funcional QA E2E (Parte B: 35 flujos evaluados).
- **[`tests/e2e/`](./tests/e2e/)**: Suite automatizada de pruebas End-to-End con Playwright (9 archivos `.spec.js`, 35 casos de prueba aprobados y 50 capturas de pantalla de evidencia en `tests/e2e/screenshots/`).
- **[`AGENTS.md`](./AGENTS.md)** y **`.agents/rules/trazabilidad-y-memoria.md`**: Reglas del espacio de trabajo para exigir el registro continuo de cambios, decisiones y memoria de avance.
- **[`CHANGELOG.md`](./CHANGELOG.md)**: Archivo oficial de registro de cambios del proyecto.
- **[`DECISIONES.md`](./DECISIONES.md)**: Registro de decisiones técnicas y de seguridad (ADR).
- **[`MEMORIA_TRABAJO.md`](./MEMORIA_TRABAJO.md)**: Tablero de seguimiento y memoria persistente del Plan de Remediación en 4 fases.
