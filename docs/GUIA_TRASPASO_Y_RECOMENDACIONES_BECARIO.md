# Guía de Traspaso y Recomendaciones Técnicas — TRAZA

> **Sistema:** TRAZA — Sistema de Trazabilidad de Programas Analíticos (UNPA-UARG)  
> **Destinatarios:** Futuro/a alumno/a becario/a, Área de Vinculación Académica (DEPVA) y Servicio de Informática y Telecomunicaciones (SIT UNPA-UARG)  
> **Fecha:** 27 de noviembre de 2026

---

## 1. Estado Actual de Entrega (Línea Base Verificada)

Al momento de esta entrega, el sistema **TRAZA** (evolución integral del proyecto base histórico VASPA de 2018) se encuentra **funcionalmente completo, endurecido en seguridad y verificado de extremo a extremo**:

- **Repositorio GitHub:** `https://github.com/florenciamendezz/traza` (rama `main`)
- **Identidad y despliegue estándar:** Ruta `/traza` (`http://localhost/traza`), esquema de base de datos unificado `bdgef_traza` (24 tablas InnoDB compatibles con MariaDB 10.6+ y MySQL 8/9).
- **Pipeline CI/CD en GitHub Actions (`TRAZA CI/CD Pipeline`):** **4/4 checks aprobados en verde** sobre Ubuntu Linux:
  1. Verificación de secretos y reglas perimetrales (`.htaccess`).
  2. Linting de sintaxis PHP (`299/299` archivos sin errores) y validación estricta de Composer.
  3. Construcción verificada de la imagen Docker (`Dockerfile` PHP 8.2 + Apache 2.4).
  4. **41/41 pruebas automatizadas E2E de Playwright aprobadas** sobre Apache 2.4 + MariaDB 10.6 reales.
- **Carpeta oficial en Google Drive:** `PROGRAMAS ANALÍTICOS UNPA-UARG` → `SISTEMA DE GESTIÓN DE PROGRAMA ANALÍTICOS` → `TRAZA - Sistema de Trazabilidad de Programas Analíticos (2025-2026)` (ID: `127UGEnCSG7HzYP2vkMJz4dH9L-JkiPSD`).

---

## 2. Checklist de Traspaso para el Próximo Becario (Día 1)

### 2.1 Accesos e Infraestructura
1. **Repositorio GitHub (`florenciamendezz/traza`):**
   - Solicitar acceso como **Colaborador** en el repositorio o coordinar la **transferencia definitiva del repositorio** a una cuenta/organización institucional de la **UNPA-UARG / SIT** para garantizar continuidad institucional independiente de cuentas personales de alumnos.
2. **Carpeta compartida en Google Drive:**
   - Solicitar a **Vinculación Académica** (`vinculacionacademica@uarg.unpa.edu.ar`) permiso de **Editor** sobre la carpeta `PROGRAMAS ANALÍTICOS UNPA-UARG`.
   - No modificar ni eliminar la carpeta histórica `VASPA - PROYECTO BASE CREADO EN 2018`.

### 2.2 Puesta en Marcha Local (5 minutos)
- **Opción A — XAMPP (Windows):**
  1. Clonar el repositorio en `C:\xampp\htdocs\traza`.
  2. Ejecutar `composer install`.
  3. Copiar `.env.example` a `.env` y configurar `APP_ENV=local`, `APP_URL=http://localhost/traza` y `DB_NAME=bdgef_traza` (el archivo `.env` nunca debe subirse a Git ni a Drive).
  4. Importar en MySQL/MariaDB los 4 scripts de `scriptBD/` en orden estricto:
     - `01_bdusuarios.sql`
     - `02_ESTRUCTURA - bdgef_traza.sql`
     - `03_DATOS - bdgef_traza.sql`
     - `04_migracion_circuito_traza.sql`
  5. Abrir `http://localhost/traza` y, para validar cambios, ejecutar las pruebas E2E:
     ```powershell
     cd C:\xampp\htdocs\traza\tests\e2e
     npm install
     npx playwright test
     ```
- **Opción B — Docker:**
  1. Copiar `.env.example` a `.env`.
  2. Ejecutar `docker compose up -d --build` y acceder en `http://localhost:8080`.

---

## 3. Pendientes Conocidos Antes de Salida a Producción

1. **Carga definitiva de datos de profesores responsables (`bdgef_traza`):**
   - Los scripts SQL actuales contienen la estructura completa y datos base de referencia/pruebas.
   - La asignación definitiva de profesores responsables por asignatura se realiza en base a las **afectaciones docentes emitidas por la universidad** y depende de recibir la totalidad de dicha información por parte de los **Directores de ambos Departamentos Académicos** (Ciencias Exactas y Naturales, y Ciencias Sociales). Ver nota detallada en Drive (`02_Scripts_Base_de_Datos/Para la carga de datos a traza.../NOTA - Estado de Carga de Datos Iniciales`).
2. **Requerimiento funcional pendiente (Plazos de entrega por cuatrimestre — `RF-28`):**
   - Resta implementar la funcionalidad para **asignar un plazo de presentación diferenciado a cada asignatura según corresponda al 1.° cuatrimestre o al 2.° cuatrimestre** (ventanas/fechas límite de carga y seguimiento por cuatrimestre).
   - Este requerimiento **no se implementó todavía porque aún no se definió institucionalmente el período exacto** que regirá para cada cuatrimestre. Una vez que Vinculación Académica / Secretaría Académica confirme el criterio de fechas (o si las fechas serán configurables año a año desde el panel de VA), podrá incorporarse como el siguiente incremento sobre la base actual.
3. **Configuración productiva final (SIT UNPA-UARG):**
   - Registrar credenciales reales de **Google Cloud OAuth 2.0** en `app/index.php` con el dominio productivo (`https://www.uarg.unpa.edu.ar`) y cargar la **Contraseña de Aplicación SMTP** institucional en `.env` con `APP_ENV=production` y `APP_DEBUG=false`.
   - Configurar la tarea programada diaria CLI para `cron/avisoRetrasoCircuito.php` (alertas +15 días).

---

## 4. Recomendación Opcional: Automatizar la Actualización de Google Drive con `rclone`

Actualmente la carpeta de TRAZA en Google Drive se actualiza de forma controlada y manual (no automática) por una decisión consciente de seguridad y privacidad. Si en el futuro el área o el próximo becario desean automatizar la copia desde GitHub hacia Google Drive usando **`rclone` + GitHub Actions**, se recomienda seguir estrictamente estos lineamientos:

### 4.1 Por qué NO usar una cuenta personal de Gmail para la automatización
- El permiso estándar de Google Drive para `rclone` otorga acceso a **todo el Drive** de la cuenta que lo autoriza (no puede limitarse a una sola carpeta).
- Si se guarda el token de un Gmail personal en *GitHub Secrets* y luego se agregan colaboradores al repositorio, se expone el Drive personal de ese alumno. Además, si al finalizar la beca se revoca su acceso a la carpeta compartida, la automatización deja de funcionar.

### 4.2 Forma segura recomendada de implementarlo
1. **Usar una cuenta institucional o dedicada exclusivamente al proyecto:**
   - Autorizar `rclone` con la cuenta institucional `vinculacionacademica@uarg.unpa.edu.ar` (propietaria de la carpeta compartida) o con una cuenta de servicio/correo dedicado únicamente a TRAZA que **solo** tenga compartida la carpeta `TRAZA` (ID: `127UGEnCSG7HzYP2vkMJz4dH9L-JkiPSD`).
2. **Workflow separado en GitHub Actions (`.github/workflows/sync-drive.yml`):**
   - Dispararlo únicamente después de que `TRAZA CI/CD Pipeline` termine **4/4 en verde** (`workflow_run`), más un disparador manual (`workflow_dispatch`).
   - Al mantenerlo separado, si alguna vez caduca el token de Drive, los 4 checks de calidad del repositorio no se rompen.
3. **Regla crítica — Usar SIEMPRE `rclone copy` y NUNCA `rclone sync`:**
   - `rclone sync` **eliminaría** en Google Drive los archivos que existen solo en Drive y no en el repositorio (como `Casos de prueba.xlsx`, `Casos de uso.xlsx`, el Google Doc `NOTA - Estado de Carga de Datos Iniciales` y la subcarpeta `Para la carga de datos a traza...`).
   - Con `rclone copy` solo se agregan o actualizan los archivos modificados desde GitHub sin borrar jamás archivos propios de Drive.
4. **Apuntar por Folder ID y filtrar secretos:**
   - Configurar `root_folder_id = 127UGEnCSG7HzYP2vkMJz4dH9L-JkiPSD` (nunca tocar la carpeta hermana `VASPA - PROYECTO BASE CREADO EN 2018`).
   - Armar el paquete `TRAZA_Repositorio_Completo_2025-2026.zip` excluyendo `.env*`, `vendor/`, `node_modules/`, `.git/`, `test-results/` y `scriptBD/backup_*.sql`.
5. **Convención de fuente de verdad:**
   - Todo lo que forma parte del repositorio (código, scripts SQL oficiales, manuales `.docx` y PDFs en `docs/`) se edita desde GitHub; los documentos de seguimiento propios de Vinculación Académica viven solo en Drive y no son sobreescritos.

---

## 5. Reglas Obligatorias de Trabajo y Trazabilidad (`AGENTS.md`)

Quien continúe el desarrollo de **TRAZA** debe mantener estas prácticas establecidas en el repositorio:
- **Documentación viva:** ante cada cambio funcional, de seguridad o de arquitectura, actualizar `CHANGELOG.md`, `DECISIONES.md` (formato ADR), `MEMORIA_TRABAJO.md` y `README.md`.
- **Cero secretos versionados:** jamás subir contraseñas, tokens o el archivo `.env` a Git ni a carpetas compartidas de Drive.
- **Compatibilidad Linux / MariaDB:** escribir todos los nombres de tablas SQL en **minúsculas** (`asignatura`, `carrera`, `plan`, etc.) y respetar estrictamente mayúsculas/minúsculas en `require`/`include` PHP (`ADR-027`).
- **No regresión:** verificar siempre `composer validate --strict`, `php scripts/lint.php` y la suite completa `tests/e2e/` (41 pruebas) antes de dar por cerrado un cambio.
