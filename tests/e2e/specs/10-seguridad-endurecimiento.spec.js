// @ts-check
const { test, expect } = require('@playwright/test');
const { USUARIOS_PRUEBA, iniciarSesionComo } = require('../helpers/auth.helper');
const { crearMonitor } = require('../helpers/logger.helper');

test.describe('Módulo 10: Controles de Seguridad, Endurecimiento y Protección Perimetral', () => {

  test.afterEach(async ({ page }) => {
    try {
      await page.goto('app/salir.php');
      await page.waitForLoadState('networkidle');
    } catch (e) {
      // Ignorar excepciones al cerrar sesión
    }
  });

  test('CP-E2E-36: Cabeceras HTTP de seguridad perimetrales (X-Content-Type-Options, X-Frame-Options, CSP, Referrer-Policy)', async ({ page, request }) => {
    const monitor = crearMonitor(page, 'CP-E2E-36');

    // 1. Realizar solicitud HTTP al punto de entrada principal
    const response = await request.get('app/index.php');
    expect(response.status()).toBe(200);

    const headers = response.headers();

    // 2. Verificar cabecera X-Content-Type-Options: nosniff
    expect(headers['x-content-type-options']).toBe('nosniff');

    // 3. Verificar cabecera X-Frame-Options: SAMEORIGIN
    expect(headers['x-frame-options']).toBe('SAMEORIGIN');

    // 4. Verificar cabecera Referrer-Policy: strict-origin-when-cross-origin
    expect(headers['referrer-policy']).toBe('strict-origin-when-cross-origin');

    // 5. Verificar presencia de Content-Security-Policy
    expect(headers['content-security-policy']).toBeDefined();
    expect(headers['content-security-policy']).toContain("default-src 'self'");

    // 6. Navegar a la página y capturar evidencia visual
    await page.goto('app/index.php');
    await page.waitForLoadState('networkidle');
    await monitor.tomarCaptura('cabeceras_seguridad_verificadas');
  });

  test('CP-E2E-37: Atributos de seguridad en cookies de sesión (HttpOnly, SameSite=Lax)', async ({ page, context }) => {
    const monitor = crearMonitor(page, 'CP-E2E-37');
    const u = USUARIOS_PRUEBA.admin;

    // 1. Iniciar sesión autenticada
    await iniciarSesionComo(page, u.email, u.nombre);

    // 2. Obtener las cookies del contexto de navegación
    const cookies = await context.cookies();
    const sessionCookie = cookies.find(c => c.name === 'PHPSESSID');

    expect(sessionCookie).toBeDefined();

    // 3. Validar flag HttpOnly activo (inmune a robo de sesión por XSS en DOM)
    expect(sessionCookie?.httpOnly).toBe(true);

    // 4. Validar flag SameSite=Lax activo (mitigación de peticiones entre sitios no confiables)
    expect(sessionCookie?.sameSite).toBe('Lax');

    await monitor.tomarCaptura('cookie_sesion_segura_confirmada');
  });

  test('CP-E2E-38: Bloqueo de acceso perimetral a volcados SQL y directorio scriptBD (HTTP 403 Forbidden)', async ({ request }) => {
    // 1. Intentar acceder a scriptBD/01_estructura_bdgef_traza.sql
    const respSql = await request.get('scriptBD/01_estructura_bdgef_traza.sql');
    expect(respSql.status()).toBe(403);

    // 2. Intentar acceder a scriptBD/05_carga_datos_produccion.sql
    const respProd = await request.get('scriptBD/05_carga_datos_produccion.sql');
    expect(respProd.status()).toBe(403);

    // 3. Intentar acceder al directorio scriptBD/ directamente
    const respDir = await request.get('scriptBD/');
    expect(respDir.status()).toBe(403);
  });

  test('CP-E2E-39: Scripts de mantenimiento retirados y bloqueo perimetral de cron/ (HTTP 403/404)', async ({ request }) => {
    // 1. Los scripts legacy de mantenimiento fueron retirados del repositorio (no accesibles vía HTTP)
    const respLog = await request.get('create_log_table.php');
    expect([403, 404]).toContain(respLog.status());

    const respMigrate = await request.get('migrate_SA_to_VA.php');
    expect([403, 404]).toContain(respMigrate.status());

    const respVerify = await request.get('verify_multicast_data.php');
    expect([403, 404]).toContain(respVerify.status());

    // 2. El directorio cron/ debe permanecer bloqueado vía HTTP (403 Forbidden)
    const respCron = await request.get('cron/');
    expect(respCron.status()).toBe(403);
  });

  test('CP-E2E-40: Protección Anti-CSRF ante peticiones POST forjadas sin token válido', async ({ page, request }) => {
    const monitor = crearMonitor(page, 'CP-E2E-40');
    const u = USUARIOS_PRUEBA.admin;

    // 1. Iniciar sesión como Administrador
    await iniciarSesionComo(page, u.email, u.nombre);

    // 2. Realizar petición POST forjada a un endpoint de cambio de estado omitiendo el token CSRF
    const respPost = await page.request.post('controlSistema/programa.enviar.revision.php', {
      form: {
        idPrograma: 99999,
        // Sin token CSRF
      }
    });

    // 3. El servidor debe rechazar la petición con 403 Forbidden o redirección defensiva
    expect([403, 302]).toContain(respPost.status());

    // 4. Si es 403, verificar que contenga mensaje de token inválido
    if (respPost.status() === 403) {
      const respTexto = await respPost.text();
      expect(respTexto).toMatch(/CSRF|Token|denegad/i);
    }

    await monitor.tomarCaptura('csrf_post_forjado_rechazado');
  });

});
