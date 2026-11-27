# 📘 DOCUMENTACIÓN TÉCNICA - SISTEMA TRAZA
### *Sistema de Trazabilidad de Programas Analíticos*
**Universidad Nacional de la Patagonia Austral (UNPA)**

---

## 📑 Tabla de Contenidos
1. [Introducción](#1-introducción)
2. [Descripción General del Sistema](#2-descripción-general-del-sistema)
3. [Arquitectura del Software](#3-arquitectura-del-software)
4. [Tecnologías Utilizadas](#4-tecnologías-utilizadas)
5. [Estructura del Proyecto](#5-estructura-del-proyecto)
6. [Base de Datos](#6-base-de-datos)
7. [Roles y Permisos (RBAC)](#7-roles-y-permisos-rbac)
8. [Circuito de Programas Analíticos](#8-circuito-de-programas-analíticos)
9. [Principales Funcionalidades](#9-principales-funcionalidades)
10. [Gestión de Documentos PDF](#10-gestión-de-documentos-pdf)
11. [Sistema de Notificaciones por Correo](#11-sistema-de-notificaciones-por-correo)
12. [Configuración del Sistema](#12-configuración-del-sistema)
13. [Instalación y Despliegue](#13-instalación-y-despliegue)
14. [Mantenimiento y Resolución de Problemas](#14-mantenimiento-y-resolución-de-problemas)
15. [Estrategia de Pruebas](#15-estrategia-de-pruebas)
16. [Historial de Cambios](#16-historial-de-cambios)

---

## 1. Introducción
El presente documento constituye la **Documentación Técnica Integral** del sistema **TRAZA** (*Sistema de Trazabilidad de Programas Analíticos*). Su propósito es servir como guía de referencia técnica y arquitectónica para desarrolladores, administradores de sistemas y personal de soporte técnico encargados del mantenimiento, evolución y despliegue de la plataforma.

---

## 2. Descripción General del Sistema
**TRAZA** es una plataforma web desarrollada para informatizar, centralizar, agilizar y auditar el flujo de presentación, revisión, validación académica, aprobación departamental y archivo de los programas analíticos de las asignaturas pertenecientes a las diversas carreras y planes de estudio universitarios.

### Objetivos Principales:
- **Estandarización del Circuito:** Implementar un circuito secuencial transparente de revisión y aprobación con trazabilidad completa.
- **Control de Vigencias:** Monitorear el vencimiento de los programas vigentes (validez académica trienal).
- **Flexibilidad Curricular:** Administrar carreras, planes de estudio con sus respectivas materias y reglas de correlatividad.
- **Auditoría e Inteligencia Gerencial:** Proveer paneles de control (KPIs, estadísticas de avance, alarmas de retraso y reportes exportables en Excel y PDF).

---

## 3. Arquitectura del Software
TRAZA implementa una **Arquitectura en Tres Capas** con separación de responsabilidades basada en el patrón Modelo-Vista-Controlador (MVC adaptado a PHP):

```
┌─────────────────────────────────────────────────────────────┐
│                 CAPA DE PRESENTACIÓN (VISTA)                │
│  - Vistas PHP / HTML5 / CSS3 / Bootstrap 4                  │
│  - DataTables, SelectPicker, Lucide Icons, Chart.js         │
└──────────────────────────────┬──────────────────────────────┘
                               │  Peticiones AJAX / Form POST
                               ▼
┌─────────────────────────────────────────────────────────────┐
│                 CAPA DE CONTROL Y SERVICIOS                 │
│  - Controladores: /controlSistema/                          │
│  - Endpoints AJAX: /lib/consultaAjax/                       │
│  - Control de Acceso y Seguridad: /lib/ControlAcceso.Class  │
└──────────────────────────────┬──────────────────────────────┘
                               │  Invocación de Objetos y Métodos
                               ▼
┌─────────────────────────────────────────────────────────────┐
│                  CAPA DE MODELO Y DATOS                     │
│  - Clases del Dominio: /modeloSistema/ (Carrera, Plan, etc) │
│  - Gestor de Conexión Singleton: BDConexionSistema.Class    │
│  - Persistencia: MySQL / MariaDB Relacional                 │
└─────────────────────────────────────────────────────────────┘
```

### Principios de Diseño:
- **Control de Acceso Centralizado:** Validación de sesión y permisos granulares al inicio de cada script.
- **Interacción Dinámica (SPA-like):** Carga y actualización de tablas y formularios mediante AJAX sin recargas completas de pantalla.
- **Patrón Singleton:** Gestión eficiente de conexiones a la base de datos a través de `BDConexionSistema::getInstancia()`.

---

## 4. Tecnologías Utilizadas

| Componente | Tecnología | Versión / Detalle |
| :--- | :--- | :--- |
| **Lenguaje Backend** | PHP | 7.4 / 8.x (POO, extensiones `mysqli`, `mbstring`, `openssl`) |
| **Base de Datos** | MySQL / MariaDB | 5.7+ / 10.4+ |
| **Servidor Web** | Apache | Compatible con XAMPP / WampServer / LAMP stack |
| **Frontend Framework** | Bootstrap | 4.1.3 + Estilos personalizados |
| **Librería JS Base** | jQuery | 3.3.1 |
| **Tablas Dinámicas** | DataTables | 1.10+ (Con soporte Buttons: Excel y PDF) |
| **Selects Mejorados** | Bootstrap Select | 1.13.8 (Live Search, Data Container) |
| **Iconografía** | Lucide Icons / Open Iconic | SVG embebido e íconos vectoriales |
| **Visualización PDF** | Visor Nativo / PDF.js | Embebido en modales y pestañas seguras |
| **Mailing** | PHPMailer / Mail PHP | Notificaciones automáticas HTML vía SMTP |

---

## 5. Estructura del Proyecto

```
vaspa/
├── app/                        # Módulos de administración de usuarios y seguridad
│   ├── login.php               # Inicio de sesión
│   ├── salir.php               # Cierre de sesión y destrucción de cookies
│   ├── usuarios.php            # ABM de usuarios del sistema
│   ├── roles.php               # Asignación de roles
│   └── permisos.php            # Definición de permisos
├── controlSistema/             # Controladores de lógica de negocio y acciones directas
│   ├── ManejadorPlan.php       # Gestión y clonación de planes de estudio
│   ├── ManejadorCarrera.php    # Gestión de carreras
│   ├── programa.avanzar.circuito.php # Aprobación secuencial en el circuito
│   ├── programa.desaprobar.php # Devolución de programa con observaciones
│   ├── programa.vacancia.php   # Switch de vacancia de escuela
│   └── programa.habilitar.reentrega.php # Reseteo de entrega para reenvío
├── gui/                        # Componentes comunes de la interfaz de usuario
│   ├── navbar.php              # Menú de navegación dinámico según permisos
│   └── footer.php              # Pie de página y scripts compartidos
├── lib/                        # Librerías de soporte, assets y endpoints AJAX
│   ├── ControlAcceso.Class.php # Control de permisos y sesión (RBAC)
│   ├── Constantes.Class.php    # Constantes globales del sistema
│   ├── bootstrap-4.1.1-dist/   # Framework CSS/JS Bootstrap
│   ├── datatable/              # Scripts y estilos de DataTables
│   ├── consultaAjax/           # Endpoints asíncronos divididos por módulo
│   │   ├── revisarPrograma/    # AJAX para revisión y visor de programas
│   │   ├── planAsignatura/     # AJAX para materias de planes y creación al vuelo
│   │   ├── asignaturaCorrelativa/ # AJAX para gestión de correlatividades
│   │   ├── carrerasMaterias/   # AJAX para gestión de materias por carrera
│   │   ├── informeGerencial/   # AJAX para dashboard y reportes de 5 años
│   │   └── vigenciaProgramas/  # AJAX para vigencias de programas
│   └── notificacionesMail/     # Scripts de envío de correo SMTP
├── modelo/                     # Clases abstractas genéricas de persistencia
│   └── BDColeccionGenerica.Class.php
├── modeloSistema/              # Clases de dominio del negocio
│   ├── BDConexionSistema.Class.php # Singleton de conexión a BD
│   ├── Asignatura.Class.php    # Entidad Asignatura
│   ├── Carrera.Class.php       # Entidad Carrera
│   ├── Plan.Class.php          # Entidad Plan de Estudio
│   ├── Profesor.Class.php      # Entidad Docente
│   ├── ProgramaPDFDetalle.Class.php # Entidad y máquina de estados del Circuito
│   ├── Departamento.Class.php  # Entidad Departamento
│   └── Escuela.Class.php       # Entidad Escuela
├── uploads/                    # Almacenamiento de archivos PDF subidos
└── vista/                      # Vistas principales del sistema
    ├── inicio.php              # Panel de bienvenida
    ├── panelVA.php             # Panel de Vigencias (Vinculación Académica)
    ├── revisar.programas.php   # Bandeja de revisión secuencial de programas
    ├── monitoreo.circuito.php  # Tablero de control de monitoreo de circuito
    ├── informeGerencial.programas.php # Dashboard gerencial e historial
    ├── carreras.php            # ABM de Carreras
    ├── carreras.materias.php   # Gestión de materias y asignación por plan
    ├── planes.php              # Listado y administración de planes
    ├── plan.crear.php          # Asistente de creación y clonación de planes
    ├── plan.asignaturas.php    # Editor de asignaturas de un plan
    ├── asignaturas.correlativas.php # Matriz de correlatividades
    └── profesores.php          # ABM de Docentes
```

---

## 6. Base de Datos

### Diagrama Entidad-Relación Conceptual:
```mermaid
erDiagram
    CARRERA ||--o{ PLAN : tiene
    CARRERA ||--o{ CARRERA_ASIGNATURA : contiene
    ASIGNATURA ||--o{ CARRERA_ASIGNATURA : pertenece
    PLAN ||--o{ PLAN_ASIGNATURA : estructura
    ASIGNATURA ||--o{ PLAN_ASIGNATURA : compone
    ASIGNATURA ||--o{ ASIGNATURA_RESPONSABLE : asigna
    PROFESOR ||--o{ ASIGNATURA_RESPONSABLE : dicta
    PLAN ||--o{ CORRELATIVA_DE : define
    ASIGNATURA ||--o{ CORRELATIVA_DE : requiere
    ASIGNATURA ||--o{ PROGRAMA_PDF_DETALLE : genera
    DEPARTAMENTO ||--o{ ASIGNATURA : agrupa
    ESCUELA ||--o{ ASIGNATURA : supervisa
```

### Tablas Principales:
1. **`carrera`**: Define las carreras universitarias (`id`, `nombre`, `idDirector`, etc.).
2. **`plan`**: Planes de estudio asociados a una carrera (`id`, `idCarrera`, `anio_inicio`, `anio_fin`).
3. **`asignatura`**: Materias dictadas (`id`, `nombre`, `idDepartamento`, `idEscuela`, `es_institucional`).
4. **`carrera_asignatura`**: Vínculo entre carreras y materias con bandera de actividad (`idCarrera`, `idAsignatura`, `activo`).
5. **`plan_asignatura`**: Asignaturas asociadas a un plan específico (`idPlan`, `idAsignatura`, `tieneCorrelativa`).
6. **`correlativa_de`**: Reglas de correlatividad (`id`, `requisito`, `idAsignatura`, `idAsignatura_Correlativa_Anterior`, `idPlan`).
7. **`profesor`**: Docentes del cuerpo académico (`id`, `nombre`, `apellido`, `email`, `telefono`).
8. **`asignatura_responsable`**: Asignación de profesores responsables a cada materia (`idAsignatura`, `idProfesor`).
9. **`programa_pdf_detalle`**: Historial y estado del circuito de cada programa (`id`, `id_asignatura`, `anio`, `ruta_archivo`, `en_revision`, `aprobado_escuela`, `aprobado_va`, `aprobado_depto`, `aprobado_va_firma`, `fue_desaprobado`, `comentario_desaprobacion`, `fecha_ultimo_movimiento_circuito`, `fecha_carga`).
10. **`configuracion_sistema`**: Parámetros globales clave-valor (`vacancia_escuela`, `asignaturas_ocultas_panel_va`).

---

## 7. Roles y Permisos (RBAC)

El sistema implementa un control de acceso basado en roles definido en [`lib/ControlAcceso.Class.php`](file:///c:/xampp/htdocs/traza/lib/ControlAcceso.Class.php):

| Rol | Descripción | Permisos Principales |
| :--- | :--- | :--- |
| **Administrador** | Control total de la plataforma | Acceso irrestricto a todos los módulos y configuraciones |
| **Vinculación Académica** | Rol unificado con **Secretaría Académica** (exige y acepta al menos **2 correos institucionales** `@uarg.unpa.edu.ar`, con login y notificaciones para todos) | Monitoreo, Vigencias, Informe Gerencial, Validación y Firma de Programas, comentarios en los 3 estados, ABM Carreras/Planes/Materias/Profesores |
| **Director de Escuela** | Validación de programas de su escuela | Revisión y Aprobación de programas en Etapa 1 |
| **Director de Departamento**| Validación disciplinar | Revisión y Aprobación de programas en Etapa 3 |
| **Profesor** | Responsable de cátedra | Carga de programas analíticos PDF y consulta de sus asignaturas |

---

## 8. Circuito de Programas Analíticos

El circuito de aprobación sigue una máquina de estados secuencial auditada:

```mermaid
stateDiagram-v2
    [*] --> CargaProfesor: Docente sube PDF
    CargaProfesor --> PendienteEscuela: Notificación automática
    
    state "Etapa 1: Escuela" as PendienteEscuela {
        [*] --> RevisionEscuela
        RevisionEscuela --> EscuelaAprobado: Aprobar
        RevisionEscuela --> DevueltoProfesor: Desaprobar con Observaciones
    }
    
    state "Etapa 2: Vinculación Académica" as PendienteVA {
        [*] --> RevisionVA
        RevisionVA --> VAAprobado: Validación Acreditación
        RevisionVA --> DevueltoProfesor: Desaprobar con Observaciones
    }
    
    state "Etapa 3: Departamento" as PendienteDepto {
        [*] --> RevisionDepto
        RevisionDepto --> DeptoAprobado: Aprobar
        RevisionDepto --> DevueltoProfesor: Desaprobar con Observaciones
    }
    
    state "Etapa 4: Firma Final VA" as PendienteFirmaVA {
        [*] --> FirmaVA
        FirmaVA --> ProgramaAprobado: Firma y Cierre
        FirmaVA --> DevueltoProfesor: Desaprobar
    }

    PendienteEscuela --> PendienteVA: Aprobado por Escuela
    PendienteVA --> PendienteDepto: Aprobado por VA
    PendienteDepto --> PendienteFirmaVA: Aprobado por Depto
    PendienteFirmaVA --> ProgramaAprobado: Programa Aprobado y Vigente
    
    DevueltoProfesor --> CargaProfesor: Docente corrige y reenvía
    ProgramaAprobado --> [*]
```

### Reglas y Casos Especiales del Circuito:
1. **Independencia de los Planes de Estudio:** Los planes de estudio no influyen ni restringen el circuito de aprobación. El circuito opera por `asignatura + año` y `Profesor::obtenerAsignaturasDePlanVigente()` retorna todas las asignaturas activas del docente sin filtrar por vencimiento de plan.
2. **Comentarios en los 3 Estados (Exclusivo Escuela y Vinculación):** Escuela y Vinculación Académica pueden registrar comentarios al **aprobar**, al **desaprobar** y **sin aprobar ni desaprobar** (con casilla opcional `habilitarReentrega` para habilitar al docente a volver a cargar el PDF), siempre notificando por correo al profesor. El Director de Departamento no dispone de comentarios de aprobación al docente.
3. **Vacancia de Escuela:** Si la configuración `vacancia_escuela = 1` está activa, los programas saltan automáticamente la etapa de Escuela y van directo a Vinculación Académica.
4. **Materias Institucionales:** Asignaturas transversales (`es_institucional = 1`) omiten la revisión de Escuela.
5. **Reentrega Habilitada:** Vinculación Académica (o Escuela al dejar comentario) puede habilitar al docente a presentar una nueva versión corregida.

---

## 9. Principales Funcionalidades

### A. Revisión de Programas (`vista/revisar.programas.php` y `vista/revisar.programa.pdf.php`)
- Bandeja dinámica filtrada por Carrera y Plan de Estudio (opcional, sin influir en el circuito).
- **Visualización previa embebida** (`<iframe>`) del documento PDF antes de descargar para Escuelas, Vinculación Académica y Departamentos.
- Acciones contextuales por rol: *Subir PDF Firmado*, *Dejar Comentario sin aprobar/desaprobar* (exclusivo Escuela y VA, con opción de recarga de PDF), *Desaprobar y Devolver*, *Confirmar Aprobación Final* e *Historial de Comentarios*.

### B. Monitoreo del Circuito (`vista/monitoreo.circuito.php`)
- Panel de control en tiempo real del estado de todas las asignaturas para el año lectivo.
- Filtros por Año, Carrera y Plan de Estudio.
- Cálculo automático de días de retraso con alertas visuales para programas con más de 15 días sin movimiento.
- Switch interactivo de *Vacancia de Escuela* y botón para enviar aviso manual de retraso.

### C. Informe Gerencial y Dashboard (`vista/informeGerencial.programas.php`)
- **KPIs Ejecutivos:** Total de asignaturas, porcentaje de avance, programas aprobados, en revisión, devueltos y retrasados.
- **Gráficos de Distribución:** Gráficos de torta y barras interactivos.
- **Exportación Enriquecida:** Generación de planillas Excel (`xlsx`) y reportes PDF con cabeceras institucionales y resumen de KPIs incorporados.
- **Historial Quinquenal (Últimos 5 Años):** Matriz de presentaciones de los últimos 5 años filtrable por **Escuela**, **Carrera**, Plan de Estudio (opcional) y **Profesor Responsable (Docente)**, exportable a Excel y PDF.

### D. Gestión de Carreras, Materias y Planes
- **Clonación de Planes:** Copia completa de la estructura de materias y reglas de correlatividad desde un plan origen a uno nuevo en un solo paso.
- **Búsqueda y Creación al Vuelo:** Posibilidad de vincular asignaturas existentes o darlas de alta en el momento desde la edición del plan.
- **Matriz Dinámica de Correlatividades:** Agregar, modificar condición (*Regular* / *Aprobada*) y eliminar correlatividades de forma interactiva vía AJAX.
- **Gestión de Materias por Carrera:** Asignación de directores, departamento, docentes responsables y control de estado activo/inactivo por plan.

---

## 10. Gestión de Documentos PDF y Accesibilidad para Entidades Externas
- **Almacenamiento Seguro:** Los archivos PDF se almacenan en `archivos/programas/` con nombres sanitizados (`prg_{idAsignatura}_{anio}_firmado-{Rol}_{timestamp}.pdf`) y protección `.htaccess` contra ejecución de scripts (`php_flag engine off`, `Options -Indexes`).
- **Validación de Archivos:** Verificación estricta de extensión `.pdf`, Magic Bytes reales mediante `finfo(FILEINFO_MIME_TYPE) === 'application/pdf'` y límite de 10 MB.
- **Visualización Previa Segura:** Visor PDF embebido en `vista/revisar.programa.pdf.php` antes de la descarga para Escuelas, Vinculación y Departamentos.
- **Acceso para Entidades Externas (Biblioteca, EaD UARG / Rectorado y Comunidad):** Los programas con **aprobación definitiva (`aprobado_va_firma = 1`)** quedan accesibles sin cuenta en TRAZA por tres vías: (1) **archivo PDF adjunto** en el correo de cierre, (2) **descarga pública directa** mediante `vista/programa.descargarPDF.php?id={id}&tipo=pdf` (habilitada sin login solo para programas aprobados definitivamente, bloqueando borradores y trámites en revisión), y (3) **buscador público en `app/index.php`** (`ManejadorProgramaPDF`), que abarca materias estándar, institucionales y en vacancia.

---

## 11. Sistema de Notificaciones por Correo
Ubicado en [`lib/notificacionesMail/notificacionCircuitoTraza.php`](file:///c:/xampp/htdocs/traza/lib/notificacionesMail/notificacionCircuitoTraza.php):
- **Soporte Multi-Correo en Vinculación Académica:** `obtenerDestinatariosVA()` reúne todos los correos institucionales del rol 11 (Secretaría Académica + Vinculación Académica).
- **Disparadores Automáticos:**
  - Envío de email al siguiente revisor cuando un programa avanza de etapa.
  - Envío de correo al Profesor ante comentarios registrados por Escuela o VA en cualquiera de los 3 estados (aprobado, desaprobado o sin aprobar/desaprobar, indicando si se habilitó recarga del PDF).
  - **Cierre y distribución final (`notificarAprobacionFinal`)**: Envía el PDF aprobado adjunto y el enlace de descarga pública directa al **Profesor responsable**, a **Secretaría Académica / Vinculación Académica**, a **Educación a Distancia UARG / Rectorado (`rfarias@unpa.edu.ar`)** y a **Biblioteca UARG (`biblioteca@uarg.unpa.edu.ar`)**.
  - Aviso automático diario CLI (+15 días sin movimiento) y avisos manuales desde Monitoreo.
- **Plantillas HTML:** Formato institucional responsive con datos de la asignatura y botones de acción directa.

---

## 12. Configuración del Sistema
Los parámetros operativos se gestionan en la tabla `configuracion_sistema`:
- `vacancia_escuela`: `1` (Activa, omite paso de escuela) o `0` (Inactiva, circuito estándar).
- `asignaturas_ocultas_panel_va`: Lista separada por comas de IDs de asignaturas descartadas del monitoreo principal.

---

## 13. Instalación y Despliegue

### Requisitos del Servidor:
- Apache 2.4+
- PHP 7.4 o PHP 8.0+ con extensiones: `mysqli`, `mbstring`, `openssl`, `gd`, `fileinfo`.
- MySQL 5.7+ o MariaDB 10.4+.

### Pasos de Instalación:
1. **Clonación / Copia:** Copiar el directorio `vaspa` en la raíz pública del servidor (ej. `c:/xampp/htdocs/traza` o `/var/www/html/traza`).
2. **Base de Datos:**
   - Crear la base de datos `bdgef_traza` (cotejamiento `utf8_general_ci` o `utf8mb4_unicode_ci`).
   - Importar el archivo `.sql` de estructura y datos iniciales.
3. **Configuración de Conexión:**
   - Editar [`modeloSistema/BDConexionSistema.Class.php`](file:///c:/xampp/htdocs/traza/modeloSistema/BDConexionSistema.Class.php) con las credenciales correspondientes (Host, Usuario, Password, Base de datos).
4. **Permisos de Directorios:**
   - Otorgar permisos de lectura y escritura (`775` o `777`) al directorio `uploads/` y `descargas/`.

---

## 14. Mantenimiento y Resolución de Problemas

### `sql_mode=only_full_group_by`
- **Diagnóstico:** Errores en consultas `GROUP BY` de MariaDB/MySQL moderno.
- **Solución:** Todas las consultas del sistema han sido optimizadas para incluir en `GROUP BY` todas las columnas no agregadas presentes en `SELECT`.

### Configuración de Límites PHP (`php.ini`):
```ini
upload_max_filesize = 20M
post_max_size = 25M
memory_limit = 256M
max_execution_time = 120
```

### Logs de Errores:
- Los errores de PHP se canalizan en `php_error_log` configurado en el inicio de los scripts para facilitar el rastreo de incidencias en producción.

---

## 15. Estrategia de Pruebas
1. **Verificación Sintáctica:** Ejecución automatizada de `php -l` sobre todos los controladores, modelos y vistas.
2. **Pruebas de Integración AJAX:** Validación de códigos de estado HTTP (200 OK) y formato de payloads JSON devueltos por los endpoints de `/lib/consultaAjax/`.
3. **Pruebas Funcionales de Circuito:** Comprobación del ciclo de vida completo: Subida $\rightarrow$ Escuela $\rightarrow$ VA $\rightarrow$ Departamento $\rightarrow$ Firma VA $\rightarrow$ Archivo.

---

## 16. Historial de Cambios

### Versión Actual (Septiembre 2026):
- **Filtrado Multi-Plan Completo:** Incorporación de selector dinámico por Plan de Estudio en *Revisar Programas*, *Monitoreo del Circuito*, *Materias* e *Informe Gerencial*.
- **Gestión Ágil de Planes:** Función de clonación de planes de estudio y correlatividades con un solo clic.
- **Carga al Vuelo de Asignaturas:** Motor inteligente de búsqueda y alta automática de materias en la diagramación de planes.
- **Gestión Interactiva de Correlatividades:** Retiro del bloqueo estático e incorporación de alta, cambio de condición (*Regular* / *Aprobada*) y desvinculación en tiempo real.
- **Modernización Visual:** Incorporación de métricas ejecutivas, diseño *card-premium*, fuentes *Outfit/Inter* y paleta institucional.
- **Compatibilidad MySQL Estricta:** Adaptación total de las consultas de reportes a `only_full_group_by`.
