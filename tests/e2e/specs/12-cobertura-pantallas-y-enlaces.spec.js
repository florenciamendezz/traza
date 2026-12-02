// @ts-check
const { test, expect } = require('@playwright/test');
const path = require('path');
const { USUARIOS_PRUEBA, iniciarSesionComo, cerrarSesion } = require('../helpers/auth.helper');

/**
 * Helper: asegura que una pantalla cargó HTTP 200 sin errores fatales ni warnings de PHP.
 * @param {import('@playwright/test').Page} page
 * @param {import('@playwright/test').Response|null} resp
 * @param {string} etiqueta
 */
async function verificarPaginaSana(page, resp, etiqueta) {
  if (resp) {
    expect(resp.status(), `HTTP inválido en ${etiqueta}`).toBeLessThan(400);
  }
  const html = await page.content();
  expect(html, `Fatal error PHP en ${etiqueta}`).not.toMatch(/Fatal error|Parse error|Uncaught Error|Uncaught Exception/i);
  expect(html, `Warning/Notice PHP en ${etiqueta}`).not.toMatch(/<b>(Warning|Notice)<\/b>:/i);
}

test.describe('Módulo 12: Cobertura Total de Pantallas, Botones/Enlaces, UI y Monitoreo', () => {
  test.describe.configure({ timeout: 180000 });

  test.afterEach(async ({ page }) => {
    try {
      await cerrarSesion(page);
    } catch (_) {
      // Ignorar si ya cerró sesión
    }
  });

  test('CP-E2E-44: Clic real en menús y botones internos de Administración (Usuarios, Roles, Permisos)', async ({ page }) => {
    const erroresConsola = [];
    page.on('pageerror', (err) => erroresConsola.push(err.message));

    await iniciarSesionComo(page, USUARIOS_PRUEBA.admin.email, USUARIOS_PRUEBA.admin.nombre);
    await expect(page).toHaveURL(/app\/usuarios\.php/);
    await verificarPaginaSana(page, null, 'app/usuarios.php');

    // Verificar selector DataTables "Mostrar [10] registros" sin recorte vertical
    const selectLen = page.locator('.dataTables_length select').first();
    if (await selectLen.count() > 0) {
      const box = await selectLen.boundingBox();
      expect(box && box.height, 'Altura del selector Mostrar registros en usuarios.php').toBeGreaterThanOrEqual(32);
    }

    // Probar todos los botones internos de app/usuarios.php (Crear, Ver, Modificar, Eliminar sin confirmar borrado)
    const enlacesUsuarios = [
      { sel: 'a[href*="usuario.crear.php"]', nombre: 'usuario.crear.php' },
      { sel: 'a[href*="usuario.ver.php"]', nombre: 'usuario.ver.php' },
      { sel: 'a[href*="usuario.modificar.php"]', nombre: 'usuario.modificar.php' },
      { sel: 'a[href*="usuario.eliminar.php"]', nombre: 'usuario.eliminar.php' },
    ];
    for (const item of enlacesUsuarios) {
      await page.goto('app/usuarios.php', { waitUntil: 'load' });
      const link = page.locator(item.sel).first();
      await expect(link, `Botón ${item.nombre} visible en usuarios.php`).toBeVisible();
      const [resp] = await Promise.all([
        page.waitForNavigation({ waitUntil: 'load' }),
        link.click(),
      ]);
      await verificarPaginaSana(page, resp, item.nombre);
    }

    // Clic real al menú Roles y sus 4 botones internos
    const enlacesRoles = [
      { sel: 'a[href*="rol.crear.php"]', nombre: 'rol.crear.php' },
      { sel: 'a[href*="rol.ver.php"]', nombre: 'rol.ver.php' },
      { sel: 'a[href*="rol.modificar.php"]', nombre: 'rol.modificar.php' },
      { sel: 'a[href*="rol.eliminar.php"]', nombre: 'rol.eliminar.php' },
    ];
    for (const item of enlacesRoles) {
      await page.goto('app/roles.php', { waitUntil: 'load' });
      const link = page.locator(item.sel).first();
      if (await link.count() > 0) {
        const [resp] = await Promise.all([
          page.waitForNavigation({ waitUntil: 'load' }),
          link.click(),
        ]);
        await verificarPaginaSana(page, resp, item.nombre);
      }
    }

    // Clic real al menú Permisos y sus 4 botones internos
    const enlacesPermisos = [
      { sel: 'a[href*="permiso.crear.php"]', nombre: 'permiso.crear.php' },
      { sel: 'a[href*="permiso.ver.php"]', nombre: 'permiso.ver.php' },
      { sel: 'a[href*="permiso.modificar.php"]', nombre: 'permiso.modificar.php' },
      { sel: 'a[href*="permiso.eliminar.php"]', nombre: 'permiso.eliminar.php' },
    ];
    for (const item of enlacesPermisos) {
      await page.goto('app/permisos.php', { waitUntil: 'load' });
      const link = page.locator(item.sel).first();
      if (await link.count() > 0) {
        const [resp] = await Promise.all([
          page.waitForNavigation({ waitUntil: 'load' }),
          link.click(),
        ]);
        await verificarPaginaSana(page, resp, item.nombre);
      }
    }

    expect(erroresConsola, `Errores JS en Admin: ${erroresConsola.join('; ')}`).toHaveLength(0);
  });

  test('CP-E2E-45: Pantallas y botones internos de Gestión Académica (VA) + Fix UI DataTables y dropdowns sin desborde', async ({ page }) => {
    const erroresConsola = [];
    page.on('pageerror', (err) => erroresConsola.push(err.message));

    await iniciarSesionComo(page, USUARIOS_PRUEBA.vinculacion.email, USUARIOS_PRUEBA.vinculacion.nombre);
    await expect(page).toHaveURL(/vista\/inicio\.php/);
    await verificarPaginaSana(page, null, 'vista/inicio.php');

    // 1. Verificar Carreras + selector "Mostrar [10] registros" legible + botones internos
    await page.locator('nav a[href*="carreras.php"]').first().click();
    await page.waitForURL(/vista\/carreras\.php/);
    await verificarPaginaSana(page, null, 'vista/carreras.php');

    const selLenCarreras = page.locator('.dataTables_length select').first();
    await expect(selLenCarreras).toBeVisible();
    const boxLen = await selLenCarreras.boundingBox();
    expect(boxLen && boxLen.height, 'Selector Mostrar 10 registros debe medir >= 32px').toBeGreaterThanOrEqual(32);
    await page.screenshot({ path: path.resolve(__dirname, '../screenshots/CP-E2E-45_carreras_mostrar10_arreglado.png') });

    const enlacesCarreras = [
      { sel: 'a[href*="carrera.verPlanes.php"]', nombre: 'carrera.verPlanes.php' },
      { sel: 'a[href*="carrera.verAsignaturas.php"]', nombre: 'carrera.verAsignaturas.php' },
      { sel: 'a[href*="carrera.modificar.php"]', nombre: 'carrera.modificar.php' },
      { sel: 'a[href*="carrera.eliminar.php"]', nombre: 'carrera.eliminar.php' },
    ];
    for (const item of enlacesCarreras) {
      await page.goto('vista/carreras.php', { waitUntil: 'load' });
      const link = page.locator(item.sel).first();
      if (await link.count() > 0) {
        const [resp] = await Promise.all([
          page.waitForNavigation({ waitUntil: 'load' }),
          link.click(),
        ]);
        await verificarPaginaSana(page, resp, item.nombre);
      }
    }

    // 2. Verificar Gestión de Materias por Carrera + dropdown bootstrap-select NO corre la pantalla
    await page.goto('vista/carreras.materias.php', { waitUntil: 'load' });
    await verificarPaginaSana(page, null, 'vista/carreras.materias.php');

    const respPlanes = page.waitForResponse(r => r.url().includes('planesDeCarrera.php') && r.status() === 200);
    await page.locator('select#carreraSelect').selectOption('016');
    await page.locator('select#carreraSelect').dispatchEvent('change');
    await respPlanes;
    await page.waitForLoadState('networkidle');

    // Abrir el selector Plan de Estudio y verificar que el dropdown NO desborda el ancho del viewport
    await page.locator('button[data-id="planSelect"]').click();
    const menuAbierto = page.locator('.bs-container.bootstrap-select.show .dropdown-menu.show, .bootstrap-select.show .dropdown-menu.show').first();
    await expect(menuAbierto).toBeVisible();

    const metricas = await page.evaluate(() => {
      const menu = document.querySelector('.bs-container.bootstrap-select.show .dropdown-menu.show')
        || document.querySelector('.bootstrap-select.show .dropdown-menu.show');
      const rect = menu ? menu.getBoundingClientRect() : null;
      return {
        innerWidth: window.innerWidth,
        scrollWidth: document.documentElement.scrollWidth,
        menuLeft: rect ? rect.left : 0,
        menuRight: rect ? rect.right : 0,
        menuWidth: rect ? rect.width : 0,
        menuText: menu ? menu.innerText : '',
      };
    });

    await page.screenshot({ path: path.resolve(__dirname, '../screenshots/CP-E2E-45_materias_dropdown_arreglado.png') });
    expect(metricas.menuWidth, 'El dropdown debe conservar el ancho legible del selector (>= 250px)').toBeGreaterThanOrEqual(250);
    expect(metricas.menuWidth, 'El dropdown no debe estirarse al ancho total de la pantalla').toBeLessThan(metricas.innerWidth * 0.85);
    expect(metricas.scrollWidth, 'El dropdown no debe generar scroll horizontal').toBeLessThanOrEqual(metricas.innerWidth + 2);
    expect(metricas.menuRight, 'El dropdown no debe salirse del borde derecho').toBeLessThanOrEqual(metricas.innerWidth + 2);
    expect(metricas.menuText, 'No debe haber doble paréntesis ((...)) en los planes').not.toContain('((');

    // 3. Verificar Planes y sus botones internos (Modificar, Eliminar, Asignaturas, Revisiones)
    const enlacesPlanes = [
      { sel: 'a[href*="plan.asignaturas.php"]', nombre: 'plan.asignaturas.php' },
      { sel: 'a[href*="plan.modificar.php"]', nombre: 'plan.modificar.php' },
      { sel: 'a[href*="plan.eliminar.php"]', nombre: 'plan.eliminar.php' },
      { sel: 'a[href*="plan.revisiones.php"]', nombre: 'plan.revisiones.php' },
    ];
    for (const item of enlacesPlanes) {
      await page.goto('vista/planes.php', { waitUntil: 'load' });
      const link = page.locator(item.sel).first();
      if (await link.count() > 0) {
        const [resp] = await Promise.all([
          page.waitForNavigation({ waitUntil: 'load' }),
          link.click(),
        ]);
        await verificarPaginaSana(page, resp, item.nombre);
      }
    }

    // 4. Verificar Profesores y sus botones internos (Asignaturas, Modificar, Eliminar)
    const enlacesProfes = [
      { sel: 'a[href*="profesor.asignaturas.php"]', nombre: 'profesor.asignaturas.php' },
      { sel: 'a[href*="profesor.modificar.php"]', nombre: 'profesor.modificar.php' },
      { sel: 'a[href*="profesor.eliminar.php"]', nombre: 'profesor.eliminar.php' },
    ];
    for (const item of enlacesProfes) {
      await page.goto('vista/profesores.php', { waitUntil: 'load' });
      const link = page.locator(item.sel).first();
      if (await link.count() > 0) {
        const [resp] = await Promise.all([
          page.waitForNavigation({ waitUntil: 'load' }),
          link.click(),
        ]);
        await verificarPaginaSana(page, resp, item.nombre);
      }
    }

    // 5. Verificar Asociar Profesores a Asignaturas: dropdown #filtroCarrera NO debe estirar ni correr la pantalla
    const respAsigProf = await page.goto('vista/asignaturas.profesores.php', { waitUntil: 'load' });
    await verificarPaginaSana(page, respAsigProf, 'vista/asignaturas.profesores.php');
    await page.locator('button[data-id="filtroCarrera"]').click();
    const menuFiltroCarrera = page.locator('.bootstrap-select.show .dropdown-menu.show').first();
    await expect(menuFiltroCarrera).toBeVisible();
    const metricasAsigProf = await page.evaluate(() => {
      const btn = document.querySelector('button[data-id="filtroCarrera"]');
      const menu = document.querySelector('.bootstrap-select.show .dropdown-menu.show');
      const btnRect = btn ? btn.getBoundingClientRect() : null;
      const menuRect = menu ? menu.getBoundingClientRect() : null;
      return {
        innerWidth: window.innerWidth,
        scrollWidth: document.documentElement.scrollWidth,
        btnWidth: btnRect ? btnRect.width : 0,
        menuWidth: menuRect ? menuRect.width : 0,
        menuRight: menuRect ? menuRect.right : 0,
      };
    });
    await page.screenshot({ path: path.resolve(__dirname, '../screenshots/CP-E2E-45_asignaturas_profesores_dropdown.png') });
    expect(metricasAsigProf.menuWidth, 'El menú de Filtrar por Carrera debe tener ancho legible (>= 250px)').toBeGreaterThanOrEqual(250);
    expect(metricasAsigProf.menuWidth, 'El menú de Filtrar por Carrera debe respetar exactamente el ancho de su botón').toBeLessThanOrEqual(metricasAsigProf.btnWidth + 10);
    expect(metricasAsigProf.scrollWidth, 'El menú de Filtrar por Carrera no debe generar scroll horizontal').toBeLessThanOrEqual(metricasAsigProf.innerWidth + 2);
    expect(metricasAsigProf.menuRight, 'El menú de Filtrar por Carrera no debe desbordar a la derecha').toBeLessThanOrEqual(metricasAsigProf.innerWidth + 2);

    // 6. Verificar que panelVA.php (retirada) redirige limpiamente a Monitoreo del Circuito
    const respPanelVA = await page.goto('vista/panelVA.php', { waitUntil: 'load' });
    await verificarPaginaSana(page, respPanelVA, 'vista/monitoreo.circuito.php');

    expect(erroresConsola, `Errores JS en Gestión Académica: ${erroresConsola.join('; ')}`).toHaveLength(0);
  });

  test('CP-E2E-46: Funcionamiento completo de las 5 pestañas en Revisar Programas (VA y Escuela)', async ({ page }) => {
    const erroresConsola = [];
    page.on('pageerror', (err) => erroresConsola.push(err.message));

    // --- A) Como Vinculación Académica: 5 pestañas (Estado General, Pendientes 1° Paso, Pendientes 2° Paso, Aprobados, Desaprobados) ---
    await iniciarSesionComo(page, USUARIOS_PRUEBA.vinculacion.email, USUARIOS_PRUEBA.vinculacion.nombre);
    const respRev = await page.goto('vista/revisar.programas.php', { waitUntil: 'load' });
    await verificarPaginaSana(page, respRev, 'vista/revisar.programas.php (VA)');

    const respTablaVA = page.waitForResponse(r => r.url().includes('revisarPrograma/tablaProgramasAsignaturas.php') && r.status() === 200);
    await page.locator('select#carrera').selectOption('016');
    await page.locator('select#carrera').dispatchEvent('change');
    await respTablaVA;
    await page.waitForLoadState('networkidle');

    // Verificar que aparecen las 5 pestañas de VA
    const tabsVA = [
      { id: '#estadoGeneral-tab', pane: '#estadoGeneral', label: 'Estado General' },
      { id: '#pendientes1-tab', pane: '#pendientes1', label: 'Pendientes Acreditación (1° Paso)' },
      { id: '#pendientes2-tab', pane: '#pendientes2', label: 'Pendientes Firma Final (2° Paso)' },
      { id: '#aprobados-tab', pane: '#aprobados', label: 'Aprobados' },
      { id: '#contact-tab', pane: '#contact', label: 'Desaprobados' },
    ];

    for (const t of tabsVA) {
      await expect(page.locator(t.id)).toBeVisible();
      await page.click(t.id);
      await expect(page.locator(t.pane)).toHaveClass(/active/);
      const textoPane = await page.locator(t.pane).innerText();
      expect(textoPane.trim().length, `Pestaña ${t.label} no debe quedar vacía`).toBeGreaterThan(5);
    }

    // Volver a Estado General y confirmar que hay filas de asignaturas de 016
    await page.click('#estadoGeneral-tab');
    await expect(page.locator('#tablaEstadoGeneral tbody tr').first()).toBeVisible();
    await cerrarSesion(page);

    // --- B) Como Director de Escuela: 4 pestañas (Estado General, Pendientes de Revisión, Aprobados, Desaprobados) ---
    await iniciarSesionComo(page, USUARIOS_PRUEBA.escuela.email, USUARIOS_PRUEBA.escuela.nombre);
    const respRevEsc = await page.goto('vista/revisar.programas.php', { waitUntil: 'load' });
    await verificarPaginaSana(page, respRevEsc, 'vista/revisar.programas.php (Escuela)');

    const respTablaEsc = page.waitForResponse(r => r.url().includes('revisarPrograma/tablaProgramasAsignaturas.php') && r.status() === 200);
    await page.locator('select#carrera').selectOption('016');
    await page.locator('select#carrera').dispatchEvent('change');
    await respTablaEsc;
    await page.waitForLoadState('networkidle');

    for (const tabId of ['#estadoGeneral-tab', '#pendientes-tab', '#aprobados-tab', '#contact-tab']) {
      await expect(page.locator(tabId)).toBeVisible();
      await page.click(tabId);
    }

    expect(erroresConsola, `Errores JS en Revisar Programas: ${erroresConsola.join('; ')}`).toHaveLength(0);
  });

  test('CP-E2E-47: Monitoreo del Circuito — Tabla completa, filtros y conmutación real del Switch de Vacancia de Escuela', async ({ page }) => {
    const erroresConsola = [];
    page.on('pageerror', (err) => erroresConsola.push(err.message));

    await iniciarSesionComo(page, USUARIOS_PRUEBA.vinculacion.email, USUARIOS_PRUEBA.vinculacion.nombre);
    const respMon = await page.goto('vista/monitoreo.circuito.php', { waitUntil: 'load' });
    await verificarPaginaSana(page, respMon, 'vista/monitoreo.circuito.php');

    // Verificar tabla con filas reales y selector Mostrar registros sin recorte
    await expect(page.locator('#tablaMonitoreo')).toBeVisible();
    const filas = await page.locator('#tablaMonitoreo tbody tr').count();
    expect(filas, 'La tabla de Monitoreo debe listar asignaturas activas').toBeGreaterThan(0);

    const selLenMon = page.locator('.dataTables_length select').first();
    if (await selLenMon.count() > 0) {
      const boxM = await selLenMon.boundingBox();
      expect(boxM && boxM.height, 'Selector Mostrar registros en monitoreo.circuito.php').toBeGreaterThanOrEqual(32);
    }

    // Probar filtro por Carrera (016 - Analista de Sistemas)
    await Promise.all([
      page.waitForNavigation({ waitUntil: 'load' }),
      page.locator('select#selectCarrera').selectOption('016'),
    ]);
    await verificarPaginaSana(page, null, 'monitoreo.circuito.php?carrera=016');
    await expect(page.locator('#tablaMonitoreo tbody')).toContainText('Analista de Sistemas');

    // Probar Switch de Vacancia de Escuela (aceptar confirmación, verificar alerta + badge + columna Circuito, luego restaurar)
    page.on('dialog', async (dialog) => {
      await dialog.accept();
    });
    const switchInput = page.locator('#switchVacancia');
    const estadoInicial = await switchInput.isChecked();

    await Promise.all([
      page.waitForNavigation({ waitUntil: 'load' }),
      page.locator('label[for="switchVacancia"]').click(),
    ]);
    await verificarPaginaSana(page, null, 'monitoreo.circuito.php tras activar/desactivar vacancia');
    await expect(page.locator('.alert-success')).toContainText('Configuración Actualizada');
    expect(await page.locator('#switchVacancia').isChecked()).toBe(!estadoInicial);

    if (!estadoInicial) {
      await expect(page.locator('label[for="switchVacancia"]')).toContainText('ACTIVA');
      await expect(page.locator('#tablaMonitoreo tbody')).toContainText('Vacancia Escuela');
    }

    // Restaurar estado original del switch
    await Promise.all([
      page.waitForNavigation({ waitUntil: 'load' }),
      page.locator('label[for="switchVacancia"]').click(),
    ]);
    await verificarPaginaSana(page, null, 'monitoreo.circuito.php tras restaurar vacancia');
    expect(await page.locator('#switchVacancia').isChecked()).toBe(estadoInicial);

    expect(erroresConsola, `Errores JS en Monitoreo: ${erroresConsola.join('; ')}`).toHaveLength(0);
  });
});
