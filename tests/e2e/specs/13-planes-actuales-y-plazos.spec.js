// @ts-check
const { test, expect } = require('@playwright/test');
const path = require('path');
const fs = require('fs');
const { USUARIOS_PRUEBA, iniciarSesionComo, cerrarSesion } = require('../helpers/auth.helper');

/**
 * Helper: asegura que la página no tenga errores fatales, warnings ni notices/deprecated de PHP.
 * @param {import('@playwright/test').Page} page
 * @param {string} etiqueta
 */
async function verificarSinErroresPHP(page, etiqueta) {
  const html = await page.content();
  expect(html, `Fatal/Parse error PHP en ${etiqueta}`).not.toMatch(/Fatal error|Parse error|Uncaught Error|Uncaught Exception/i);
  expect(html, `Warning/Notice/Deprecated PHP en ${etiqueta}`).not.toMatch(/<b>(Warning|Notice|Deprecated)<\/b>:/i);
}

test.describe.serial('Módulo 13: Solo Planes Actuales y Plazos por Cuatrimestre (RF-28 / ADR-032)', () => {
  test.describe.configure({ timeout: 120000 });

  test.afterEach(async ({ page }) => {
    try {
      await cerrarSesion(page);
    } catch (_) {
      // Ignorar si ya cerró sesión
    }
  });

  test('CP-E2E-48: Ocultamiento y bloqueo de planes viejos y sus materias exclusivas en TODAS las pantallas', async ({ page }) => {
    const anioActual = String(new Date().getFullYear());

    // 1. Consulta Pública: solo planes actuales en carreras 016, 069 y 072
    await page.goto('app/index.php');
    await page.waitForLoadState('networkidle');
    await verificarSinErroresPHP(page, 'app/index.php');

    const respCarreras = page.waitForResponse(r => r.url().includes('visualizar.programa.cargar.carreras.php') && r.status() === 200);
    await page.locator('select#selectAnio').selectOption(anioActual);
    await page.locator('select#selectAnio').dispatchEvent('change');
    await respCarreras;

    for (const [codCarrera, planViejo, planActual] of [['016', '016P1', '016P2'], ['069', '069P1', '069P2'], ['072', '072P1', '072P2']]) {
      const respPlanesPub = page.waitForResponse(r => r.url().includes('cargarPlanesPublico.php') && r.status() === 200);
      await page.locator('select#selectCarrera').selectOption(codCarrera);
      await page.locator('select#selectCarrera').dispatchEvent('change');
      await respPlanesPub;
      await expect(page.locator('select#selectPlan'), `Consulta pública carrera ${codCarrera} debe mostrar plan actual ${planActual}`).toContainText(planActual);
      await expect(page.locator('select#selectPlan'), `Consulta pública carrera ${codCarrera} no debe mostrar plan viejo ${planViejo}`).not.toContainText(planViejo);
    }

    // 2. Gestión de Planes (VA): no lista planes viejos en 016, 069 ni 072
    await iniciarSesionComo(page, USUARIOS_PRUEBA.vinculacion.email, USUARIOS_PRUEBA.vinculacion.nombre);
    for (const [codCarrera, planViejo, planActual] of [['016', '016P1', '016P2'], ['069', '069P1', '069P2'], ['072', '072P1', '072P2']]) {
      await page.goto(`vista/carrera.verPlanes.php?id=${codCarrera}`);
      await page.waitForLoadState('networkidle');
      await verificarSinErroresPHP(page, `carrera.verPlanes.php?id=${codCarrera}`);
      const tablaPlanesTexto = await page.locator('#tablaPlanes').innerText();
      expect(tablaPlanesTexto).not.toContain(planViejo);
      expect(tablaPlanesTexto).toContain(planActual);
    }

    // 3. Revisar Programas (VA): carrera 069 solo muestra 069P2 y excluye materia exclusiva vieja 1535
    await page.goto('vista/revisar.programas.php');
    await page.waitForLoadState('networkidle');
    await verificarSinErroresPHP(page, 'vista/revisar.programas.php');

    const respTablaRev = page.waitForResponse(r => r.url().includes('revisarPrograma/tablaProgramasAsignaturas.php') && r.status() === 200);
    await page.locator('select#carrera').selectOption('069');
    await page.locator('select#carrera').dispatchEvent('change');
    await respTablaRev;
    await page.waitForLoadState('networkidle');

    const textoPlanRev = await page.locator('select#plan').innerText();
    expect(textoPlanRev).not.toContain('069P1');
    expect(textoPlanRev).toContain('069P2');
    const htmlTablaRev = await page.locator('#estadoGeneral').innerText();
    expect(htmlTablaRev).not.toContain('Química Analítica I');

    // 4. Monitoreo del Circuito (VA): carrera 069 solo muestra 069P2 y excluye materia exclusiva vieja 1535
    await page.goto('vista/monitoreo.circuito.php?carrera=069');
    await page.waitForLoadState('networkidle');
    await verificarSinErroresPHP(page, 'vista/monitoreo.circuito.php?carrera=069');
    const selectPlanMon = await page.locator('#selectPlan').innerText();
    expect(selectPlanMon).not.toContain('069P1');
    expect(selectPlanMon).toContain('069P2');
    const bodyMon = await page.locator('#tablaMonitoreo').innerText();
    expect(bodyMon).not.toContain('1535');

    // 5. Bloqueo directo por URL a materia exclusiva de plan viejo (1535 Química Analítica I)
    await page.goto('vista/programa.crear.php?id=1535');
    await page.waitForLoadState('networkidle');
    await verificarSinErroresPHP(page, 'vista/programa.crear.php?id=1535');
    await expect(page.locator('body')).toContainText('Plan finalizado');
    await expect(page.locator('body')).toContainText('Carga no habilitada');
    await expect(page.locator('input#archivoPDF')).toHaveCount(0);
  });

  test('CP-E2E-49: Control visual y funcional de plazos (1°/Anual en plazo vs 2° fuera de plazo) para Profesor', async ({ page }) => {
    const profEmail = 'esstefaniamendez+profesor@gmail.com';
    const profNombre = 'Profesor Albert Sofia (Pruebas)';
    await iniciarSesionComo(page, profEmail, profNombre);

    // 1. Mis Asignaturas
    await page.goto('vista/asignaturasDeProfesor.php');
    await page.waitForLoadState('networkidle');
    await verificarSinErroresPHP(page, 'vista/asignaturasDeProfesor.php');

    // Banner con ambos plazos oficiales
    await expect(page.locator('body')).toContainText('30 de noviembre al 30 de marzo');
    await expect(page.locator('body')).toContainText('30 de junio al 31 de agosto');
    await expect(page.locator('body')).toContainText('Cuatrimestre / Plazo');

    // 2657 (1° Cuat.) y 1682 (Anual): en plazo hoy (diciembre) -> botón Subir Programa habilitado
    const fila2657 = page.locator('tr.fila-asignatura', { hasText: '2657' }).first();
    await expect(fila2657).toBeVisible();
    await expect(fila2657).toContainText('1.° Cuatrimestre');
    await expect(fila2657).toContainText('En plazo');
    await expect(fila2657.locator('a[title="Subir Programa"]')).toBeVisible();

    const fila1682 = page.locator('tr.fila-asignatura', { hasText: '1682' }).first();
    await expect(fila1682).toBeVisible();
    await expect(fila1682).toContainText('Anual');
    await expect(fila1682).toContainText('En plazo');
    await expect(fila1682.locator('a[title="Subir Programa"]')).toBeVisible();

    // 2138 (2° Cuat.): fuera de plazo hoy (diciembre) -> badge Fuera de plazo y botón deshabilitado
    const fila2138 = page.locator('tr.fila-asignatura', { hasText: '2138' }).first();
    await expect(fila2138).toBeVisible();
    await expect(fila2138).toContainText('2.° Cuatrimestre');
    await expect(fila2138).toContainText('Fuera de plazo');
    await expect(fila2138.locator('a[title="Subir Programa"]')).toHaveCount(0);

    // 2. Inicio / Buzón del Profesor
    await page.goto('vista/inicio.php');
    await page.waitForLoadState('networkidle');
    await verificarSinErroresPHP(page, 'vista/inicio.php (Profesor)');

    const card2138 = page.locator('.pending-card', { hasText: '2138' }).first();
    await expect(card2138).toBeVisible();
    await expect(card2138).toContainText('Fuera de plazo');
    await expect(card2138.locator('button:disabled', { hasText: 'Fuera de Plazo' })).toBeVisible();

    const card2657 = page.locator('.pending-card', { hasText: '2657' }).first();
    await expect(card2657).toBeVisible();
    await expect(card2657).toContainText('En plazo');
    await expect(card2657.locator('a', { hasText: 'Subir Programa' })).toBeVisible();

    // 3. Acceso directo a programa.crear.php para 2138 (fuera de plazo) -> bloqueado sin formulario
    await page.goto('vista/programa.crear.php?id=2138');
    await page.waitForLoadState('networkidle');
    await verificarSinErroresPHP(page, 'vista/programa.crear.php?id=2138');
    await expect(page.locator('body')).toContainText('Fuera de plazo');
    await expect(page.locator('body')).toContainText('Carga no habilitada');
    await expect(page.locator('input#archivoPDF')).toHaveCount(0);

    // 4. Acceso directo a programa.crear.php para 2657 (en plazo) -> habilitado con formulario
    await page.goto('vista/programa.crear.php?id=2657');
    await page.waitForLoadState('networkidle');
    await verificarSinErroresPHP(page, 'vista/programa.crear.php?id=2657');
    await expect(page.locator('body')).toContainText('En plazo');
    await expect(page.locator('input#archivoPDF')).toBeVisible();
  });

  test('CP-E2E-50: Excepción de plazo por VA desde Monitoreo habilita carga al Profesor y luego se revoca limpiamente', async ({ page }) => {
    const profEmail = 'esstefaniamendez+profesor@gmail.com';
    const profNombre = 'Profesor Albert Sofia (Pruebas)';
    page.on('dialog', async (dialog) => {
      await dialog.accept();
    });

    // 1. VA habilita excepción de plazo para 2138 desde Monitoreo del Circuito
    await iniciarSesionComo(page, USUARIOS_PRUEBA.vinculacion.email, USUARIOS_PRUEBA.vinculacion.nombre);
    await page.goto('vista/monitoreo.circuito.php?carrera=072');
    await page.waitForLoadState('networkidle');
    await verificarSinErroresPHP(page, 'vista/monitoreo.circuito.php?carrera=072');

    // Buscar 2138 en DataTables
    const buscadorMon = page.locator('#tablaMonitoreo_filter input');
    await buscadorMon.fill('2138');
    const filaMon2138 = page.locator('#tablaMonitoreo tbody tr', { hasText: '2138' }).first();
    await expect(filaMon2138).toBeVisible();
    await expect(filaMon2138).toContainText('Fuera de plazo');

    const btnHabilitar = filaMon2138.locator('button', { hasText: 'Habilitar Plazo' });
    await expect(btnHabilitar).toBeVisible();
    await Promise.all([
      page.waitForNavigation({ waitUntil: 'load' }),
      btnHabilitar.click(),
    ]);
    await expect(page.locator('.alert-success')).toContainText('Excepción de Plazo Actualizada');
    await cerrarSesion(page);

    // 2. Profesor verifica que 2138 ahora está habilitada por VA tanto en Mis Asignaturas como en programa.crear.php
    await iniciarSesionComo(page, profEmail, profNombre);
    await page.goto('vista/asignaturasDeProfesor.php');
    await page.waitForLoadState('networkidle');
    const filaProf2138 = page.locator('tr.fila-asignatura', { hasText: '2138' }).first();
    await expect(filaProf2138).toContainText('Habilitado por VA');
    await expect(filaProf2138.locator('a[title="Subir Programa"]')).toBeVisible();

    await page.goto('vista/programa.crear.php?id=2138');
    await page.waitForLoadState('networkidle');
    await expect(page.locator('body')).toContainText('Habilitado por VA');
    await expect(page.locator('input#archivoPDF')).toBeVisible();
    await cerrarSesion(page);

    // 3. VA revoca la excepción para dejar el estado original limpio
    await iniciarSesionComo(page, USUARIOS_PRUEBA.vinculacion.email, USUARIOS_PRUEBA.vinculacion.nombre);
    await page.goto('vista/monitoreo.circuito.php?carrera=072');
    await page.waitForLoadState('networkidle');
    await page.locator('#tablaMonitoreo_filter input').fill('2138');
    const filaRevocar = page.locator('#tablaMonitoreo tbody tr', { hasText: '2138' }).first();
    await expect(filaRevocar).toContainText('Habilitado por VA');
    const btnQuitar = filaRevocar.locator('button', { hasText: 'Quitar Excep.' });
    await Promise.all([
      page.waitForNavigation({ waitUntil: 'load' }),
      btnQuitar.click(),
    ]);
    await expect(page.locator('.alert-success')).toContainText('Excepción de Plazo Actualizada');
  });

  test('CP-E2E-51: Gestión de Cuatrimestre en Materias por Carrera y Modal de Configuración de Plazos en Monitoreo', async ({ page }) => {
    page.on('dialog', async (dialog) => {
      await dialog.accept();
    });

    await iniciarSesionComo(page, USUARIOS_PRUEBA.vinculacion.email, USUARIOS_PRUEBA.vinculacion.nombre);

    // 1. Verificar modal Configurar Plazos en Monitoreo del Circuito (y guardar valores vigentes)
    await page.goto('vista/monitoreo.circuito.php');
    await page.waitForLoadState('networkidle');
    await verificarSinErroresPHP(page, 'vista/monitoreo.circuito.php');

    await expect(page.locator('body')).toContainText('30 de noviembre al 30 de marzo');
    await expect(page.locator('body')).toContainText('30 de junio al 31 de agosto');

    await page.locator('button[data-target="#modalConfigurarPlazos"]').click();
    await expect(page.locator('#modalConfigurarPlazos')).toBeVisible();

    // Verificar valores cargados por defecto (30/11 -> 30/03 y 30/06 -> 31/08)
    expect(await page.locator('select[name="plazo_1c_inicio_dia"]').inputValue()).toBe('30');
    expect(await page.locator('select[name="plazo_1c_inicio_mes"]').inputValue()).toBe('11');
    expect(await page.locator('select[name="plazo_1c_fin_dia"]').inputValue()).toBe('30');
    expect(await page.locator('select[name="plazo_1c_fin_mes"]').inputValue()).toBe('3');
    expect(await page.locator('select[name="plazo_2c_inicio_dia"]').inputValue()).toBe('30');
    expect(await page.locator('select[name="plazo_2c_inicio_mes"]').inputValue()).toBe('6');
    expect(await page.locator('select[name="plazo_2c_fin_dia"]').inputValue()).toBe('31');
    expect(await page.locator('select[name="plazo_2c_fin_mes"]').inputValue()).toBe('8');

    await Promise.all([
      page.waitForNavigation({ waitUntil: 'load' }),
      page.locator('#modalConfigurarPlazos button[type="submit"]').click(),
    ]);
    await expect(page.locator('.alert-success')).toContainText('Plazos Actualizados');

    // 2. Cambiar y restaurar cuatrimestre de 1652 en Materias por Carrera
    await page.goto('vista/carreras.materias.php');
    await page.waitForLoadState('networkidle');
    await verificarSinErroresPHP(page, 'vista/carreras.materias.php');

    const respMat = page.waitForResponse(r => r.url().includes('tablaMateriasPorCarrera.php') && r.status() === 200);
    await page.locator('select#carreraSelect').selectOption('016');
    await page.locator('select#carreraSelect').dispatchEvent('change');
    await respMat;
    await page.waitForLoadState('networkidle');

    await expect(page.locator('#tablaCarreraMaterias thead')).toContainText('Cuatrimestre');
    await page.locator('#tablaCarreraMaterias_filter input').fill('1652');
    const selCuat1652 = page.locator('select.cuatrimestre-select[data-id="1652"]');
    await expect(selCuat1652).toHaveCount(1);
    expect(await selCuat1652.inputValue()).toBe('1');

    // Cambiar temporalmente a 2° Cuatrimestre y verificar AJAX 200 success:true
    const respSave2 = page.waitForResponse(r => r.url().includes('cambiarDatosMateria.php') && r.status() === 200);
    await page.evaluate(() => {
      const sel = document.querySelector('select.cuatrimestre-select[data-id="1652"]');
      if (sel) {
        /** @type {HTMLSelectElement} */ (sel).value = '2';
        window.jQuery(sel).selectpicker('refresh');
        window.jQuery(sel).trigger('change');
      }
    });
    const jsonSave2 = await (await respSave2).json();
    expect(jsonSave2.success).toBe(true);

    // Restaurar a 1° Cuatrimestre y verificar AJAX 200 success:true
    const respSave1 = page.waitForResponse(r => r.url().includes('cambiarDatosMateria.php') && r.status() === 200);
    await page.evaluate(() => {
      const sel = document.querySelector('select.cuatrimestre-select[data-id="1652"]');
      if (sel) {
        /** @type {HTMLSelectElement} */ (sel).value = '1';
        window.jQuery(sel).selectpicker('refresh');
        window.jQuery(sel).trigger('change');
      }
    });
    const jsonSave1 = await (await respSave1).json();
    expect(jsonSave1.success).toBe(true);
  });

  test('CP-E2E-52: Bloqueo estricto en backend (HTTP 403) ante POST directo de plan viejo (1535) y fuera de plazo (2138)', async ({ page }) => {
    await iniciarSesionComo(page, 'esstefaniamendez+profesor@gmail.com', 'Profesor Albert Sofia (Pruebas)');
    await page.goto('vista/asignaturasDeProfesor.php');
    await page.waitForLoadState('networkidle');

    const csrfToken = await page.locator('meta[name="csrf-token"]').getAttribute('content');
    expect(csrfToken).toBeTruthy();

    const rutaPDF = path.resolve(__dirname, '../assets/programa_prueba.pdf');
    const pdfBuffer = fs.readFileSync(rutaPDF);
    const anioActual = String(new Date().getFullYear());

    // 1. Intentar POST directo con materia exclusiva de plan viejo (1535)
    const respPlanViejo = await page.request.post('controlSistema/programa.crear.procesar.pdf.php', {
      multipart: {
        csrf_token: csrfToken || '',
        idAsignatura: '1535',
        anio: anioActual,
        archivoPDF: {
          name: 'programa_prueba.pdf',
          mimeType: 'application/pdf',
          buffer: pdfBuffer,
        },
      },
    });
    expect(respPlanViejo.status()).toBe(403);
    expect(await respPlanViejo.text()).toContain('plan de estudio finalizado');

    // 2. Intentar POST directo con materia de 2° cuatrimestre fuera de plazo (2138)
    const respFueraPlazo = await page.request.post('controlSistema/programa.crear.procesar.pdf.php', {
      multipart: {
        csrf_token: csrfToken || '',
        idAsignatura: '2138',
        anio: anioActual,
        archivoPDF: {
          name: 'programa_prueba.pdf',
          mimeType: 'application/pdf',
          buffer: pdfBuffer,
        },
      },
    });
    expect(respFueraPlazo.status()).toBe(403);
    expect(await respFueraPlazo.text()).toContain('Fuera de plazo');
  });
});
