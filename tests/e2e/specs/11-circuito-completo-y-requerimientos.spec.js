// @ts-check
const { test, expect } = require('@playwright/test');
const path = require('path');
const { USUARIOS_PRUEBA, iniciarSesionComo, cerrarSesion } = require('../helpers/auth.helper');
const { asegurarAsignaturasBase, limpiarDatosPruebaAislados } = require('../helpers/db.helper');

test.describe.serial('Módulo 11: Circuito Completo de 5 Etapas y 7 Requerimientos Funcionales (ADR-028)', () => {
  test.describe.configure({ timeout: 180000 });
  const rutaPDF = path.resolve(__dirname, '../assets/programa_prueba.pdf');
  let idProgramaAprobado = null;

  test.beforeAll(async () => {
    asegurarAsignaturasBase();
    limpiarDatosPruebaAislados();
  });

  test.afterAll(async () => {
    limpiarDatosPruebaAislados();
  });

  test('CP-E2E-41: Circuito completo (Profesor → Escuela con 3er estado + recarga + firma → VA → Depto sin comentarios → VA Firma Final)', async ({ page }) => {
    test.setTimeout(120000);
    // Aceptar automáticamente diálogos alert/confirm del flujo nativo
    page.on('dialog', async (dialog) => {
      await dialog.accept();
    });

    // =========================================================================
    // 1. PROFESOR (Req. 1: Planes no bloquean el circuito) — Subir y enviar 0174
    // =========================================================================
    await iniciarSesionComo(page, USUARIOS_PRUEBA.profesor.email, USUARIOS_PRUEBA.profesor.nombre);
    await page.goto('vista/asignaturasDeProfesor.php');
    await page.waitForLoadState('networkidle');

    // Verificar que la materia 0174 aparece visible independientemente de planes
    const fila0174 = page.locator('tr.fila-asignatura', { hasText: '0174' }).first();
    await expect(fila0174).toBeVisible();

    // Ir a subir PDF de 0174
    await page.goto('vista/programa.crear.php?id=0174');
    await page.waitForLoadState('networkidle');
    await page.setInputFiles('input#archivoPDF', rutaPDF);
    await page.click('button[type="submit"]');
    const btnConfirmarBootbox = page.locator('.bootbox button.btn-success, .bootbox-accept');
    await expect(btnConfirmarBootbox.first()).toBeVisible();
    await btnConfirmarBootbox.first().click();
    await page.waitForLoadState('networkidle');

    // Volver a Mis Asignaturas y enviar a revisión (Etapa 1 -> Etapa 2 Escuela)
    await page.goto('vista/asignaturasDeProfesor.php');
    await page.waitForLoadState('networkidle');
    const filaBorrador = page.locator('tr.fila-asignatura', { hasText: '0174' }).first();
    await expect(filaBorrador).toContainText('Borrador');
    await filaBorrador.locator('button[title="Enviar a Revisión"]').click();
    await page.waitForLoadState('networkidle');

    // Verificar que quedó Pendiente de revisión de Escuela
    await page.goto('vista/asignaturasDeProfesor.php');
    await page.waitForLoadState('networkidle');
    await expect(page.locator('tr.fila-asignatura', { hasText: '0174' }).first()).toContainText('Escuela');
    await cerrarSesion(page);

    // =========================================================================
    // 2. DIRECTOR DE ESCUELA (Req. 3 Visor previo + Req. 4 Comentario 3er estado)
    // =========================================================================
    await iniciarSesionComo(page, USUARIOS_PRUEBA.escuela.email, USUARIOS_PRUEBA.escuela.nombre);
    const linkRevisarEscuela = page.locator('a[href*="revisar.programa.pdf.php"]').first();
    await expect(linkRevisarEscuela).toBeVisible();
    const hrefPrograma = await linkRevisarEscuela.getAttribute('href');
    const matchId = hrefPrograma && hrefPrograma.match(/id=(\d+)/);
    expect(matchId).not.toBeNull();
    idProgramaAprobado = matchId[1];

    await linkRevisarEscuela.click();
    await page.waitForURL(/revisar\.programa\.pdf\.php/);

    // Req. 3: Visor PDF embebido visible antes de descargar
    await expect(page.locator('iframe.embed-responsive-item')).toBeVisible();

    // Req. 4a: Dejar comentario SIN aprobar ni desaprobar (SIN tildar recarga)
    await page.click('button[data-target="#modalSoloComentario"]');
    await expect(page.locator('#modalSoloComentario textarea#comentarioObservacion')).toBeVisible();
    await page.fill('#modalSoloComentario textarea#comentarioObservacion', 'TEST E2E: Comentario informativo de Escuela sin cambiar estado.');
    await page.click('#modalSoloComentario button[name="guardarComentarioAvanzado"]');
    await page.waitForURL(/vista\/inicio\.php/);

    // Volver al programa y verificar que sigue en etapa Escuela y muestra el comentario en historial
    await page.goto(`vista/revisar.programa.pdf.php?id=${idProgramaAprobado}`);
    await page.waitForLoadState('networkidle');
    await expect(page.locator('body')).toContainText('TEST E2E: Comentario informativo de Escuela sin cambiar estado.');

    // Req. 4b: Dejar comentario SIN aprobar ni desaprobar TILDANDO recarga del PDF (Opción A)
    await page.click('button[data-target="#modalSoloComentario"]');
    await page.fill('#modalSoloComentario textarea#comentarioObservacion', 'TEST E2E: Por favor ajustar bibliografía y volver a subir el PDF.');
    await page.locator('label[for="habilitarReentregaObs"]').click();
    await page.click('#modalSoloComentario button[name="guardarComentarioAvanzado"]');
    await page.waitForURL(/vista\/inicio\.php/);
    await cerrarSesion(page);

    // =========================================================================
    // 3. PROFESOR — Ve la observación y recarga el PDF corregido
    // =========================================================================
    await iniciarSesionComo(page, USUARIOS_PRUEBA.profesor.email, USUARIOS_PRUEBA.profesor.nombre);
    await page.goto('vista/asignaturasDeProfesor.php');
    await page.waitForLoadState('networkidle');
    const filaRecarga = page.locator('tr.fila-asignatura', { hasText: '0174' }).first();
    await expect(filaRecarga).toContainText('TEST E2E: Por favor ajustar bibliografía');
    await expect(filaRecarga.locator('a[title="Reemplazar PDF"]')).toBeVisible();

    // Re-subir PDF corregido y reenviar a revisión
    await filaRecarga.locator('a[title="Reemplazar PDF"]').click();
    await page.waitForURL(/programa\.crear\.php/);
    await page.setInputFiles('input#archivoPDF', rutaPDF);
    await page.click('button[type="submit"]');
    await expect(btnConfirmarBootbox.first()).toBeVisible();
    await btnConfirmarBootbox.first().click();
    await page.waitForLoadState('networkidle');

    await page.goto('vista/asignaturasDeProfesor.php');
    await page.waitForLoadState('networkidle');
    await page.locator('tr.fila-asignatura', { hasText: '0174' }).first().locator('button[title="Enviar a Revisión"]').click();
    await page.waitForLoadState('networkidle');
    await cerrarSesion(page);

    // =========================================================================
    // 4. DIRECTOR DE ESCUELA — Sube PDF firmado con comentario opcional y envía a VA
    // =========================================================================
    await iniciarSesionComo(page, USUARIOS_PRUEBA.escuela.email, USUARIOS_PRUEBA.escuela.nombre);
    await page.goto(`vista/revisar.programa.pdf.php?id=${idProgramaAprobado}`);
    await page.waitForLoadState('networkidle');

    await page.click('button[data-target="#modalSubirFirmado"]');
    await page.setInputFiles('#modalSubirFirmado input#archivoPdf', rutaPDF);
    await expect(page.locator('#modalSubirFirmado textarea#comentarioAprobacion')).toBeVisible();
    await page.fill('#modalSubirFirmado textarea#comentarioAprobacion', 'TEST E2E: Aprobado por Escuela con firma digital.');
    await page.click('#modalSubirFirmado button[type="submit"]');
    await page.waitForURL(/vista\/inicio\.php/);

    // Enviar al siguiente paso (Escuela -> VA)
    await page.goto(`vista/revisar.programa.pdf.php?id=${idProgramaAprobado}`);
    await page.waitForLoadState('networkidle');
    await page.click('button:has-text("Enviar al Siguiente Paso")');
    await page.waitForLoadState('networkidle');
    await cerrarSesion(page);

    // =========================================================================
    // 5. VINCULACIÓN ACADÉMICA (Etapa 3) — Previsualiza, firma con comentario y envía a Depto
    // =========================================================================
    await iniciarSesionComo(page, USUARIOS_PRUEBA.vinculacion.email, USUARIOS_PRUEBA.vinculacion.nombre);
    await page.goto(`vista/revisar.programa.pdf.php?id=${idProgramaAprobado}`);
    await page.waitForLoadState('networkidle');

    await expect(page.locator('iframe.embed-responsive-item')).toBeVisible();
    await expect(page.locator('button[data-target="#modalSoloComentario"]').first()).toBeVisible();

    await page.click('button[data-target="#modalSubirFirmado"]');
    await page.setInputFiles('#modalSubirFirmado input#archivoPdf', rutaPDF);
    await expect(page.locator('#modalSubirFirmado textarea#comentarioAprobacion')).toBeVisible();
    await page.fill('#modalSubirFirmado textarea#comentarioAprobacion', 'TEST E2E: Acreditado por Vinculación Académica.');
    await page.click('#modalSubirFirmado button[type="submit"]');
    await page.waitForURL(/vista\/inicio\.php/);

    // Enviar al siguiente paso (VA -> Depto CNE)
    await page.goto(`vista/revisar.programa.pdf.php?id=${idProgramaAprobado}`);
    await page.waitForLoadState('networkidle');
    await page.click('button:has-text("Enviar al Siguiente Paso")');
    await page.waitForLoadState('networkidle');
    await cerrarSesion(page);

    // =========================================================================
    // 6. DIRECTOR DEPTO CNE (Etapa 4) — Visor previo, SIN comentarios (solo Escuela/VA), firma y envía
    // =========================================================================
    await iniciarSesionComo(page, USUARIOS_PRUEBA.depto_cne.email, USUARIOS_PRUEBA.depto_cne.nombre);
    await page.goto(`vista/revisar.programa.pdf.php?id=${idProgramaAprobado}`);
    await page.waitForLoadState('networkidle');

    // Visor PDF embebido visible para Departamento (Req. 3)
    await expect(page.locator('iframe.embed-responsive-item')).toBeVisible();

    // Req. 4: Departamento NO tiene botón de comentario sin aprobar/desaprobar ni caja de comentario al aprobar
    await expect(page.locator('button[data-target="#modalSoloComentario"]')).toHaveCount(0);
    await page.click('button[data-target="#modalSubirFirmado"]');
    await expect(page.locator('#modalSubirFirmado textarea#comentarioAprobacion')).toHaveCount(0);
    await page.setInputFiles('#modalSubirFirmado input#archivoPdf', rutaPDF);
    await page.click('#modalSubirFirmado button[type="submit"]');
    await page.waitForURL(/vista\/inicio\.php/);

    // Enviar al siguiente paso (Depto -> VA Firma Final)
    await page.goto(`vista/revisar.programa.pdf.php?id=${idProgramaAprobado}`);
    await page.waitForLoadState('networkidle');
    await page.click('button:has-text("Enviar al Siguiente Paso")');
    await page.waitForLoadState('networkidle');
    await cerrarSesion(page);

    // =========================================================================
    // 7. VINCULACIÓN ACADÉMICA (Etapa 5 — Firma Final) — Confirmar cierre y envío completo (Req. 5)
    // =========================================================================
    await iniciarSesionComo(page, USUARIOS_PRUEBA.vinculacion.email, USUARIOS_PRUEBA.vinculacion.nombre);
    await page.goto(`vista/revisar.programa.pdf.php?id=${idProgramaAprobado}`);
    await page.waitForLoadState('networkidle');

    await page.click('button[data-target="#modalAprobarFinal"]');
    const modalFinal = page.locator('#modalAprobarFinal');
    await expect(modalFinal).toBeVisible();
    await expect(modalFinal).toContainText('Secretaría Académica / Vinculación Académica');
    await expect(modalFinal).toContainText('Educación a Distancia UARG / Rectorado');
    await expect(modalFinal).toContainText('Biblioteca');
    await page.fill('#modalAprobarFinal textarea#comentarioAprobacionFinal', 'TEST E2E: Aprobación definitiva del circuito completo.');
    await page.click('#modalAprobarFinal button[name="aprobarPrograma"]');
    await page.waitForURL(/vista\/inicio\.php/);
    await page.goto(`vista/revisar.programa.pdf.php?id=${idProgramaAprobado}`);
    await page.waitForLoadState('networkidle');
    await expect(page.locator('body')).toContainText('Circuito finalizado (Programa Aprobado)');
    await expect(page.locator('body')).toContainText('TEST E2E: Aprobación definitiva del circuito completo.');
    await cerrarSesion(page);
  });

  test('CP-E2E-42: Acceso externo SIN login al PDF aprobado (enlace del correo y portada pública — Req. 6)', async ({ browser, baseURL }) => {
    expect(idProgramaAprobado).not.toBeNull();
    const ctxAnon = await browser.newContext({ baseURL });
    const pageAnon = await ctxAnon.newPage();

    // 1. Descarga directa sin sesión (enlace enviado a Biblioteca / EaD UARG / Rectorado)
    const resp = await ctxAnon.request.get(`vista/programa.descargarPDF.php?id=${idProgramaAprobado}&tipo=pdf`);
    expect(resp.status()).toBe(200);
    expect(resp.headers()['content-type']).toContain('application/pdf');
    const bodyBuf = await resp.body();
    expect(bodyBuf.slice(0, 5).toString('utf-8')).toBe('%PDF-');

    // 2. Consulta en portada pública sin login (app/index.php)
    const anioActual = String(new Date().getFullYear());
    await pageAnon.goto('app/index.php');
    await pageAnon.waitForLoadState('networkidle');

    const respCarrerasPromise = pageAnon.waitForResponse(r =>
      r.url().includes('visualizar.programa.cargar.carreras.php') && r.status() === 200
    );
    await pageAnon.locator('select#selectAnio').selectOption(anioActual);
    await pageAnon.locator('select#selectAnio').dispatchEvent('change');
    await respCarrerasPromise;
    await pageAnon.waitForLoadState('networkidle');

    // Seleccionar la carrera 016 (Analista de Sistemas) y esperar el AJAX de programas
    const respProgPromise = pageAnon.waitForResponse(r =>
      r.url().includes('tablaProgramasAsignaturas.php') && r.status() === 200
    );
    await pageAnon.locator('select#selectCarrera').selectOption('016');
    await pageAnon.locator('select#selectCarrera').dispatchEvent('change');
    await respProgPromise;
    await pageAnon.waitForLoadState('networkidle');

    const btnVerProgramas = pageAnon.locator('button:has-text("Ver Programas de Asignaturas")');
    await expect(btnVerProgramas).toBeVisible({ timeout: 10000 });
    await btnVerProgramas.click();

    const filaPublica = pageAnon.locator('.modal tr.fila-asig', { hasText: '0174' }).first();
    await expect(filaPublica).toBeVisible();
    await expect(filaPublica.locator('a[href*="../archivos/programas/"]')).toBeVisible();

    await ctxAnon.close();
  });

  test('CP-E2E-43: Reporte Histórico de 5 Años filtrado por Escuela, Carrera y Docente (Req. 2)', async ({ page }) => {
    await iniciarSesionComo(page, USUARIOS_PRUEBA.vinculacion.email, USUARIOS_PRUEBA.vinculacion.nombre);
    await page.goto('vista/informeGerencial.programas.php');
    await page.waitForLoadState('networkidle');

    await page.click('#historial-tab');
    await expect(page.locator('#escuelaHist')).toHaveCount(1);

    // Filtrar por Escuela "Sistemas e Informática" (id = 8)
    await page.evaluate(() => {
      const sel = document.getElementById('escuelaHist');
      if (sel) {
        sel.value = '8';
        window.jQuery(sel).selectpicker('refresh');
        window.jQuery(sel).trigger('change');
      }
    });

    const tabla5 = page.locator('#tablaReporte5AniosTable');
    await expect(tabla5).toBeVisible({ timeout: 10000 });
    await expect(tabla5.locator('thead')).toContainText('Escuela');
    await expect(tabla5.locator('tbody')).toContainText('Sistemas e Informática');
    await expect(tabla5.locator('tbody')).toContainText('0174');
    await expect(tabla5.locator('tbody tr', { hasText: '0174' }).first()).toContainText('Aprobado');

    // Combinar con filtro de Profesor Responsable (Sandra Casas)
    await page.evaluate(() => {
      const selProf = document.getElementById('profesorHist');
      if (selProf) {
        for (const opt of selProf.options) {
          if (opt.text.toLowerCase().includes('casas')) {
            selProf.value = opt.value;
            break;
          }
        }
        window.jQuery(selProf).selectpicker('refresh');
        window.jQuery(selProf).trigger('change');
      }
    });

    await expect(page.locator('#tablaReporte5AniosTable tbody')).toContainText('0174', { timeout: 10000 });
  });
});
