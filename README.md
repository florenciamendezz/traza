# TRAZA — Sistema de Trazabilidad de Programas Analíticos (UNPA-UARG)

> **Documento Maestro de Roles, Pantallas Activas y Flujos del Sistema**  
> **Unidad Académica Río Gallegos — Universidad Nacional de la Patagonia Austral
> **Última actualización:** 2026-11-27

---

## 1. Descripción General del Sistema

**TRAZA** (*Sistema de Trazabilidad de Programas Analíticos*, evolución integral del proyecto base histórico VASPA) es la plataforma institucional de la **UNPA-UARG** destinada a la carga, trazabilidad, revisión secuencial con firma digital/escaneada, aprobación, publicación comunitaria y monitoreo gerencial de los **Programas Analíticos de Asignaturas** de las carreras de la Unidad Académica.

> **Regla de Mantenimiento Documental (`AGENTS.md`)**:  
> Este archivo (`README.md`) constituye la **fuente única de verdad sobre los roles, pantallas activas y flujos funcionales del sistema**. Cualquier modificación en un flujo de negocio, rol, permiso o pantalla del sistema **debe actualizar obligatoriamente este documento**, además de [`CHANGELOG.md`](./CHANGELOG.md), [`DECISIONES.md`](./DECISIONES.md) y [`MEMORIA_TRABAJO.md`](./MEMORIA_TRABAJO.md).

---

## 2. Roles del Sistema y Matriz de Permisos y Jurisdicción

El sistema cuenta actualmente con **5 roles autenticados** (definidos en `PermisosSistema` dentro de [`lib/ControlAcceso.Class.php`](./lib/ControlAcceso.Class.php)) más el **acceso público comunitario** (sin necesidad de iniciar sesión).

| Rol | Alcance / Jurisdicción | Responsabilidades Principales |
| :--- | :--- | :--- |
| **Comunidad / Público (Sin Login)** | Público general | Consultar asignaturas por Departamento y Carrera en la portada (`app/index.php`) y descargar en PDF los programas analíticos oficialmente aprobados y vigentes. |
| **1. Profesor** (`ROL_PROFESOR`) | Exclusivamente las asignaturas donde figura como docente asignado/responsable (`profesor_asignatura` / `asignatura_responsable`). | • Ver sus asignaturas pendientes y vigentes en `vista/inicio.php` y en el menú **«Mis Asignaturas»** (`vista/asignaturasDeProfesor.php`).<br>• Subir el archivo PDF del programa analítico (`programa.crear.php`).<br>• Modificar/reemplazar el PDF mientras esté en borrador o cuando haya sido devuelto (`programa.modificar.pdf.php`).<br>• Enviar el programa a revisión (`programa.enviar.revision.php`).<br>• Consultar el seguimiento y las observaciones de devolución o notas de aprobación (`programa.seguirPdf.php`). |
| **2. Director de Escuela** (`ROL_DIRECTOR_ESCUELA`) | Exclusivamente las asignaturas pertenecientes a su **Escuela** (`usuario.idEscuela`, 1 a 13), excluyendo asignaturas institucionales (`es_institucional = 0`). **Soporta doble rol** junto con `ROL_PROFESOR` cuando el director también es docente responsable (habilitando «Mis Asignaturas»). | • **Etapa 2 del Circuito Estándar**: Revisar los programas enviados por los profesores de su Escuela (`vista/revisar.programas.php` y `vista/revisar.programa.pdf.php`) mediante **visualización previa en visor PDF embebido** antes de descargar.<br>• **Comentarios en los 3 estados (exclusivo Escuela y VA)**:<br>  1. *Aprobado*: Subir PDF firmado con comentario opcional.<br>  2. *Desaprobado*: Devolver al Profesor con observaciones obligatorias.<br>  3. *Sin aprobar ni desaprobar*: Dejar comentario/observación al docente (envía correo automático) con casilla opcional para habilitarle la recarga del PDF.<br>• Consultar el **Informe Gerencial** (`vista/informeGerencial.programas.php`, incluido historial de 5 años por Escuela, Carrera y Docente). |
| **3. Vinculación Académica** (`ROL_VINCULACION_ACADEMICA`) | **Rol único transversal** que representa y unifica a **Vinculación Académica y Secretaría Académica** sobre todas las Escuelas y Departamentos de la UARG. **Exige y acepta al menos 2 correos institucionales distintos (`@uarg.unpa.edu.ar`)**, permitiendo iniciar sesión con cualquiera de ellos y enviando notificaciones a todos. | • **Etapa 3 del Circuito (Acreditación)**: Previsualizar el PDF embebido, subir PDF firmado por VA (con comentario opcional), dejar comentario sin aprobar/desaprobar (con opción de recarga) o devolver al Profesor.<br>• **Etapa 5 del Circuito (Firma Final y Cierre)**: Confirmar la aprobación definitiva (`aprobado_va_firma = 1`) con comentario final opcional, disparando el envío automático del PDF aprobado (adjunto + enlace público directo sin login) al **Profesor**, a **Secretaría Académica / Vinculación Académica**, a **Educación a Distancia UARG / Rectorado (`rfarias@unpa.edu.ar`)** y a **Biblioteca (`biblioteca@uarg.unpa.edu.ar`)**.<br>• **Carga en Vacancia / Institucionales**: Subir programas desde el **Panel de Vigencias** (`vista/panelVA.php`).<br>• Acceder a **Vigencias**, **Monitoreo del Circuito**, **Informe Gerencial** (con historial de 5 años por Escuela, Carrera y Docente) y gestión académica (**Carreras, Materias, Planes y Profesores**). |
| **4. Director de Departamento** (`ROL_DIRECTOR_DEPARTAMENTO`) | Exclusivamente las asignaturas de su **Departamento Académico** (`usuario.idDepartamento`):<br>• `1`: Ciencias Exactas y Naturales (`Prof. Julio Soto`)<br>• `2`: Ciencias Sociales (`Mg. Viviana Navarro`)<br>**Soporta doble rol** junto con `ROL_PROFESOR` cuando también dicta asignaturas. | • **Etapa 4 del Circuito**: Revisar mediante **visualización previa embebida** los programas acreditados por Vinculación Académica correspondientes a su Departamento.<br>• **Aprobar etapa**: Subir el PDF con su firma de Departamento y enviarlo al paso final (VA Firma Final).<br>• **Desaprobar / Devolver**: Solicitar correcciones a través de Vinculación Académica.<br>• Consultar el **Informe Gerencial** (`vista/informeGerencial.programas.php`). |
| **5. Administrador** (`ROL_ADMIN`) | Acceso total al sistema (Superusuario). | • Administración de seguridad: **Usuarios** (`app/usuarios.php`), **Roles** (`app/roles.php`) y **Permisos** (`app/permisos.php`).<br>• Administración académica completa: **Carreras**, **Materias**, **Planes de Estudio** y **Profesores**.<br>• Acceso total a revisión de programas, **Vigencias**, **Monitoreo del Circuito** y **Dashboard / Informe Gerencial**. |

---

## 3. Catálogo de Pantallas Activas del Sistema (`app/` y `vista/`)

A continuación se listan las pantallas vigentes del sistema actual (accesibles desde la barra de navegación [`gui/navbar.php`](./gui/navbar.php) y los flujos activos).

### 3.1. Módulo de Acceso Público, Autenticación y Sesión (`app/`)
| Pantalla / Archivo | Roles con Acceso | Función Principal |
| :--- | :--- | :--- |
| [`app/index.php`](./app/index.php) | Público / Todos | Portada institucional `TRAZA — UNPA-UARG`, buscador comunitario de programas vigentes por Año, Carrera y Plan de Estudio (opcional), acceso al Manual de Uso e inicio de sesión con cuenta institucional Google (`@uarg.unpa.edu.ar`). |
| [`app/salir.php`](./app/salir.php) | Todos los autenticados | Cierre seguro de sesión, purga de variables `$_SESSION` y expiración de cookie `PHPSESSID`. |

### 3.2. Módulo de Seguridad: Usuarios, Roles y Permisos (`app/`)
| Pantalla / Archivo | Roles con Acceso | Función Principal |
| :--- | :--- | :--- |
| [`app/usuarios.php`](./app/usuarios.php) | Administrador | Menú **«Usuarios → Usuarios»**: Listado general y buscador de usuarios registrados en el sistema. |
| [`app/usuario.crear.php`](./app/usuario.crear.php) / [`app/usuario.modificar.php`](./app/usuario.modificar.php) / [`app/usuario.ver.php`](./app/usuario.ver.php) / [`app/usuario.eliminar.php`](./app/usuario.eliminar.php) | Administrador | Alta, modificación (incluyendo rol y Escuela asociada), consulta y baja de usuarios. |
| [`app/roles.php`](./app/roles.php) | Administrador | Menú **«Usuarios → Roles»**: Listado de los 5 roles del sistema. |
| [`app/rol.crear.php`](./app/rol.crear.php) / [`app/rol.modificar.php`](./app/rol.modificar.php) / [`app/rol.ver.php`](./app/rol.ver.php) / [`app/rol.eliminar.php`](./app/rol.eliminar.php) | Administrador | ABM de roles y asignación de permisos a cada rol. |
| [`app/permisos.php`](./app/permisos.php) | Administrador | Menú **«Usuarios → Permisos»**: Listado de permisos del sistema. |
| [`app/permiso.crear.php`](./app/permiso.crear.php) / [`app/permiso.modificar.php`](./app/permiso.modificar.php) / [`app/permiso.ver.php`](./app/permiso.ver.php) / [`app/permiso.eliminar.php`](./app/permiso.eliminar.php) | Administrador | ABM de permisos individuales. |

### 3.3. Módulo Principal y Circuito de Programas Analíticos (`vista/`)
| Pantalla / Archivo | Roles con Acceso | Función Principal |
| :--- | :--- | :--- |
| [`vista/inicio.php`](./vista/inicio.php) | Todos los autenticados | **Panel Principal personalizado según el rol**:<br>• **Profesor**: Tarjetas de sus asignaturas con programas pendientes de carga, en borrador o devueltos con observaciones, más buscador de programas.<br>• **Director de Escuela / VA / Director de Depto / Admin**: Bandeja rápida con programas pendientes de su firma/revisión y buscador general. |
| [`vista/asignaturasDeProfesor.php`](./vista/asignaturasDeProfesor.php) | Profesor | Menú **«Mis Asignaturas»**: Listado de todas las asignaturas del docente, estado actual del programa del año en curso y accesos directos para subir PDF, modificar borrador, enviar a revisión o descargar PDF. |
| [`vista/programa.crear.php`](./vista/programa.crear.php) y [`vista/subir.programa.formulario.php`](./vista/subir.programa.formulario.php) | Profesor, VA, Admin | Formulario de carga del archivo PDF del programa analítico de una asignatura (valida formato `.pdf`, Magic Bytes reales `%PDF-` y tamaño máximo 10 MB). |
| [`vista/programa.modificar.pdf.php`](./vista/programa.modificar.pdf.php) | Profesor, VA, Admin | Reemplazo del archivo PDF cuando el programa está en estado Borrador o fue Devuelto al Profesor para corrección. |
| [`vista/programa.seguirPdf.php`](./vista/programa.seguirPdf.php) | Profesor, Revisores | Seguimiento visual del estado de avance del programa PDF e historial de devoluciones/observaciones. |
| [`vista/revisar.programas.php`](./vista/revisar.programas.php) | Director de Escuela, VA, Director de Depto, Admin | Menú **«Programas → Revisar Programa»**: Bandeja general de revisión filtrada por Carrera/Plan y por la jurisdicción del revisor conectado. |
| [`vista/revisar.programa.pdf.php`](./vista/revisar.programa.pdf.php) | Director de Escuela, VA, Director de Depto, Admin | **Pantalla de Evaluación y Firma del Programa PDF**:<br>• Muestra barra de progreso de las 5 etapas del circuito.<br>• **Visor PDF embebido** para visualización previa completa antes de descargar (disponible para Escuelas, Vinculación y Departamentos).<br>• Botones de acción según etapa: **`Subir PDF Firmado`** (con **comentario opcional exclusivo para Escuela y VA**), **`Dejar Comentario (Sin aprobar/desaprobar)`** (exclusivo Escuela y VA, envía correo al docente y ofrece casilla opcional para habilitarle la recarga del PDF), **`Enviar al Siguiente Paso`**, **`Reemplazar PDF Firmado`**, **`Desaprobar y Devolver`** (motivo obligatorio) y **`Confirmar Aprobación Final`** (comentario final opcional).<br>• **Historial de Comentarios** con insignias diferenciadas: **`Comentario / Observación`** (celeste), **`Pendiente de Corrección`** (rojo) y **`Resuelto`** (colapsable). |
| [`vista/programa.descargarPDF.php`](./vista/programa.descargarPDF.php) | Público (si aprobado) / Autenticados | Descarga segura del documento PDF almacenado en `archivos/programas/` con protección contra *Path Traversal*: los **programas con aprobación definitiva (`aprobado_va_firma = 1`)** permiten descarga pública directa sin iniciar sesión (accesible desde el enlace del correo para Biblioteca, EaD/Rectorado y comunidad); los borradores o trámites en revisión exigen sesión y rol autorizado. |

### 3.4. Módulo de Vigencias, Monitoreo y Dashboard Gerencial (`vista/`)
| Pantalla / Archivo | Roles con Acceso | Función Principal |
| :--- | :--- | :--- |
| [`vista/panelVA.php`](./vista/panelVA.php) | VA, Admin | Menú **«Vigencias»**: Panel de control de vigencia de programas analíticos, filtros por estado/escuela y carga directa de programas en asignaturas vacantes o institucionales. |
| [`vista/monitoreo.circuito.php`](./vista/monitoreo.circuito.php) | VA, Admin | Menú **«Programas → Monitoreo del Circuito»**: Tablero de seguimiento en tiempo real de programas en revisión, detección de demoras (+15 días) y bitácora de auditoría de correos enviados (`log_correos`). |
| [`vista/informeGerencial.programas.php`](./vista/informeGerencial.programas.php) | Director de Escuela, VA, Director de Depto, Admin | Menú **«Programas → Informe Gerencial»**: **Dashboard Ejecutivo** con 3 pestañas:<br>1. **Programas por Carrera**: 8 tarjetas KPI anchas sin recorte de texto, gráfico de Dona, gráfico de Barras Comparativas y tabla detallada.<br>2. **Programas por Profesor Responsable**: KPIs, gráficos y tabla por docente.<br>3. **Historial de Presentaciones (Últimos 5 Años)**: Matriz histórica de cumplimiento filtrable por **Escuela**, **Carrera**, Plan de Estudio (opcional) y **Profesor Responsable (Docente)**.<br>• Incluye exportación avanzada a **Excel (`.xlsx` estilo *"Dashboard Academy"* con barra Azul Marino `#1B4965`, Verde Salvia `#9BC586` y Salmón `#F2A679`)** y **PDF Ejecutivo (`.pdf` con gráficos en Alta Definición `1200x780 px` ~350 DPI)**. |

### 3.5. Módulo de Gestión Académica: Carreras, Materias, Planes y Profesores (`vista/`)
| Pantalla / Archivo | Roles con Acceso | Función Principal |
| :--- | :--- | :--- |
| [`vista/carreras.php`](./vista/carreras.php) | VA, Admin | Menú **«Carreras»**: Listado general de carreras de la Unidad Académica y acceso a sus planes y asignaturas (`carrera.verPlanes.php`, `carrera.verAsignaturas.php`, y ABM `carrera.crear.php`, `carrera.modificar.php`, `carrera.eliminar.php`). |
| [`vista/carreras.materias.php`](./vista/carreras.materias.php) | VA, Admin | Menú **«Materias»**: Gestión integral de asignaturas por carrera y plan: creación y edición rápida de materias en modal, asignación de Departamento, Escuela, **Profesor Responsable**, marca de asignatura institucional (`es_institucional`) y vigencia. |
| [`vista/planes.php`](./vista/planes.php) | VA, Admin | Menú **«Planes»**: Listado y ABM de planes de estudio (`plan.crear.php`, `plan.modificar.php`, `plan.eliminar.php`), vinculación de asignaturas al plan (`plan.asignaturas.php`) y revisión de vigencia (`plan.revisiones.php`). |
| [`vista/profesores.php`](./vista/profesores.php) | VA, Admin | Menú **«Profesores»**: Padrón de docentes de la Unidad Académica, ABM de profesores (`profesor.crear.php`, `profesor.modificar.php`, `profesor.eliminar.php`) y vinculación de asignaturas a cargo de cada profesor (`profesor.asignaturas.php`). |

> **Nota sobre archivos heredados del VASPA viejo (en desuso / fuera del menú actual)**:  
> En la carpeta `vista/` existen archivos remanentes de la versión antigua del sistema que **ya no forman parte del flujo actual ni están enlazados en la navegación**, tales como: `programa.formulario.cargaMasiva.php` / `programa.procesar.cargaMasiva.php` (carga masiva vieja), `asignatura.equipoCatedra.php` (reemplazado por la asignación de profesor en *Materias* y *Profesores*), `programa.modificar.php`, `revisar.programa.php`, `cargarBibliografia.php`, `cargarBibliografiaProgramaAnterior.php`, `programa.crear.datosUltimoPrograma.php` y `programa.generarPDF.php`.

---

## 4. Flujos Funcionales Detallados del Circuito de Programas Analíticos

```mermaid
flowchart TD
    P["1. Profesor (o VA en Vacancia)<br/>Sube PDF Borrador y Envía a Revisión"] --> C{"¿Asignatura Estándar o<br/>Institucional / Vacante?"}
    C -- "Estándar" --> E["2. Director de Escuela<br/>Evalúa PDF"]
    C -- "Institucional o Vacante<br/>(Salta Escuela)" --> VA1["3. Vinculación Académica (Acreditación)<br/>Evalúa PDF"]
    
    E -- "Aprueba: Sube PDF Firmado<br/>(+ Comentario Opcional) y Envía" --> VA1
    E -- "Desaprueba con Comentario" --> DEV["Devuelto al Profesor<br/>(fue_desaprobado = 1)"]
    
    VA1 -- "Aprueba: Sube PDF Firmado<br/>(+ Comentario Opcional) y Envía" --> D["4. Director de Departamento (CNE / CS)<br/>Evalúa PDF"]
    VA1 -- "Desaprueba con Comentario" --> DEV
    
    D -- "Aprueba: Sube PDF Firmado y Envía" --> VA2["5. Vinculación Académica (Firma Final)<br/>Confirmar Aprobación Final (+ Comentario Opcional)"]
    D -- "Desaprueba con Comentario (vía VA)" --> DEV
    
    VA2 -- "Confirma Aprobación Final" --> OK["PROGRAMA APROBADO Y PUBLICADO<br/>PDF en archivos/programas/ (acceso público) + Correo con adjunto a:<br/>1. Profesor Responsable<br/>2. Secretaría Académica / Vinculación Académica<br/>3. Educación a Distancia UARG / Rectorado (rfarias@unpa.edu.ar)<br/>4. Biblioteca UARG (biblioteca@uarg.unpa.edu.ar)"]
    DEV -- "Profesor corrige PDF y reenvía<br/>(Comentarios previos pasan a 'Resuelto')" --> C
```

### Reglas Clave y Detalle de los Caminos del Circuito:

- **Independencia respecto de los Planes de Estudio**: Los **planes de estudio no influyen ni bloquean** el circuito de aprobación de programas analíticos. El sistema gestiona un único programa por `asignatura + año` y muestra al profesor todas sus materias activas asignadas sin filtrarlas por vencimiento del plan de estudio; los selectores de Plan cumplen un rol exclusivamente informativo/de consulta opcional.
- **Almacenamiento y Accesibilidad para Entidades Externas**: Todos los PDFs aprobados se resguardan en `archivos/programas/` (con ejecución de scripts bloqueada por `.htaccess`) y quedan accesibles para Secretaría Académica, Biblioteca y Educación a Distancia UARG / Rectorado sin requerir cuenta en TRAZA mediante: (1) el **archivo PDF adjunto** en el correo de cierre, (2) el **enlace público directo** (`vista/programa.descargarPDF.php?id=X&tipo=pdf`, habilitado sin login solo si el programa tiene aprobación definitiva), y (3) la **consulta pública en portada** (`app/index.php`), que incluye materias estándar, institucionales y en vacancia.

1. **Camino 1 — Circuito Estándar Completo (5 Etapas)**:
   - **Etapa 1 (`Profesor`)**: Sube el PDF en borrador (`en_revision = 0`) y presiona **`Enviar a Revisión`** (`en_revision = 1`). Se envía email automático al Director de la Escuela correspondiente.
   - **Etapa 2 (`Director de Escuela`)**: Abre `vista/revisar.programa.pdf.php` con **visualización previa del PDF embebido**, hace clic en **`Subir PDF Firmado`**, selecciona el PDF con su firma y opcionalmente escribe un comentario (`aprobado_escuela = 1, en_revision = 0`). Luego hace clic en **`Enviar al Siguiente Paso`** (`en_revision = 1`), notificando a todos los correos configurados del rol Vinculación Académica.
   - **Etapa 3 (`Vinculación Académica` — Acreditación)**: Previsualiza el PDF, sube el PDF con la firma de acreditación de VA (con comentario opcional) (`aprobado_va = 1, en_revision = 0`) y presiona **`Enviar al Siguiente Paso`** (`en_revision = 1`), notificando al Director del Departamento correspondiente (`MAIL_DEPTO_CNE` o `MAIL_DEPTO_CS`).
   - **Etapa 4 (`Director de Departamento`)**: Previsualiza el PDF, sube el PDF con su firma de Departamento (`aprobado_depto = 1, en_revision = 0`) y presiona **`Enviar al Siguiente Paso`** (`en_revision = 1`), notificando nuevamente a Vinculación Académica para el cierre.
   - **Etapa 5 (`Vinculación Académica` — Firma Final)**: Hace clic en **`Confirmar Aprobación Final`**, agrega un comentario final opcional y confirma (`aprobado_va_firma = 1, en_revision = 0`). El sistema publica el programa y envía por correo (con el PDF adjunto y enlace público directo sin login) al **Profesor Responsable**, a **Secretaría Académica / Vinculación Académica**, a **Educación a Distancia UARG / Rectorado (`rfarias@unpa.edu.ar`)** y a **Biblioteca (`biblioteca@uarg.unpa.edu.ar`)**.

2. **Camino 2 — Comentarios en los 3 Estados (Exclusivo Escuela y Vinculación) y Devolución con Reentrega**:
   - **Aprobado con comentario**: Escuela o VA dejan una nota opcional al firmar/aprobar; se guarda en el historial y se envía correo al docente.
   - **Sin aprobar ni desaprobar (solo observación)**: Escuela o VA presionan **`Dejar Comentario (Sin aprobar/desaprobar)`**, registran la observación (se envía correo al Profesor) y eligen opcionalmente la casilla **`Permitir al profesor volver a cargar el PDF`**: si se tilda, el docente puede subir una nueva versión corregida desde *Mis Asignaturas*; si no se tilda, el estado del circuito se mantiene intacto.
   - **Desaprobado / Devuelto**: El revisor presiona **`Desaprobar y Devolver`** con motivo obligatorio; el sistema marca `fue_desaprobado = 1`, `en_revision = 0`, registra el comentario en `programa_devoluciones` con `resuelto = 0` y notifica por correo al Profesor (o a VA si devolvió Departamento). Cuando el Profesor sube el nuevo PDF corregido y lo reenvía, los comentarios pendientes pasan a `resuelto = 1`.

3. **Camino 3 — Circuito de Asignatura Institucional o en Vacancia**:
   - Si la asignatura es institucional (`es_institucional = 1`) o no posee docente responsable y es cargada por Vinculación Académica desde el Panel de Vigencias (`panelVA.php`), el método `determinarCircuito()` selecciona el circuito `institucional` o `vacancia`, omitiendo la Etapa 2 (Director de Escuela) e iniciando la revisión directamente en la Etapa 3 (VA Acreditación).

---

## 5. Suite de Pruebas Automatizadas E2E (Playwright)

Las pruebas de extremo a extremo se encuentran en [`tests/e2e/specs/`](./tests/e2e/specs/) y cubren todos los módulos del sistema:

| Archivo de Prueba (`tests/e2e/specs/`) | Casos de Prueba | Qué Verifica |
| :--- | :--- | :--- |
| [`01-autenticacion.spec.js`](./tests/e2e/specs/01-autenticacion.spec.js) | `CP-E2E-01` a `CP-E2E-07` | Login por cada uno de los 5 roles, rechazo de usuario no registrado, bloqueo de usuario dado de baja. |
| [`02-sesion-logout.spec.js`](./tests/e2e/specs/02-sesion-logout.spec.js) | `CP-E2E-08` a `CP-E2E-10` | Persistencia de sesión, cierre de sesión (`salir.php`) e invalidación tras logout. |
| [`03-control-acceso.spec.js`](./tests/e2e/specs/03-control-acceso.spec.js) | `CP-E2E-11` a `CP-E2E-16` | RBAC por rol, bloqueo de vistas administrativas a roles no autorizados, protección de scripts CLI/cron. |
| [`04-navegacion.spec.js`](./tests/e2e/specs/04-navegacion.spec.js) | `CP-E2E-17` a `CP-E2E-20` | Barra de navegación institucional `SIT UNPA-UARG`, enlaces del menú por rol y pie de página. |
| [`05-busqueda-publica.spec.js`](./tests/e2e/specs/05-busqueda-publica.spec.js) | `CP-E2E-21` a `CP-E2E-23` | Portada pública, filtro AJAX Departamento → Carrera → Asignaturas y descarga comunitaria de PDFs. |
| [`06-operaciones-crud.spec.js`](./tests/e2e/specs/06-operaciones-crud.spec.js) | `CP-E2E-24` a `CP-E2E-26` | ABM de Usuarios, consulta de Carreras/Planes/Materias y gestión de Profesores. |
| [`07-circuito-programas.spec.js`](./tests/e2e/specs/07-circuito-programas.spec.js) | `CP-E2E-27` a `CP-E2E-30` | Subida de PDF por Profesor, envío a revisión, aprobación con firma y comentario opcional, y devolución con observaciones. |
| [`08-monitoreo-reportes.spec.js`](./tests/e2e/specs/08-monitoreo-reportes.spec.js) | `CP-E2E-31` a `CP-E2E-33` | Monitoreo del circuito, Panel de Vigencias (`panelVA.php`) e Informe Gerencial (KPIs, gráficos HD, exportación Excel y PDF). |
| [`09-manejo-errores.spec.js`](./tests/e2e/specs/09-manejo-errores.spec.js) | `CP-E2E-34` a `CP-E2E-35` | Rechazo de archivos no-PDF (validación MIME real) y manejo limpio de parámetros inválidos sin exponer errores fatales. |
| [`10-seguridad-endurecimiento.spec.js`](./tests/e2e/specs/10-seguridad-endurecimiento.spec.js) | `CP-E2E-36` a `CP-E2E-40` | Cabeceras HTTP de seguridad, cookies `HttpOnly/SameSite`, bloqueo HTTP 403 en `scriptBD/`, protección Anti-CSRF y soporte multi-email en VA. |
| [`11-circuito-completo-y-requerimientos.spec.js`](./tests/e2e/specs/11-circuito-completo-y-requerimientos.spec.js) | `CP-E2E-41` a `CP-E2E-43` | Circuito completo de 5 etapas con 3.° estado de comentario (solo Escuela y VA) + recarga opcional, bloqueo de comentarios en Depto, firma final con envío completo, acceso externo sin login y reporte 5 años por Escuela y Docente. |
| [`12-cobertura-pantallas-y-enlaces.spec.js`](./tests/e2e/specs/12-cobertura-pantallas-y-enlaces.spec.js) | `CP-E2E-44` a `CP-E2E-47` | Cobertura exhaustiva de botones/enlaces internos de todas las pantallas, verificación geométrica de DataTables y dropdowns sin desborde, las 5 pestañas de Revisar Programas y tabla + switch de Vacancia en Monitoreo del Circuito. |

### Cómo ejecutar todas las pruebas de Playwright:
```powershell
cd c:\xampp\htdocs\traza\tests\e2e
npx playwright test
```
