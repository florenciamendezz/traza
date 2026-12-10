<?php
include_once __DIR__ . '/../modeloSistema/BDConexionSistema.Class.php';

/**
 * Helper centralizado para TRAZA:
 *  1) Filtrado estricto de Planes de Estudio Actuales / Vigentes (plan.anio_fin IS NULL)
 *  2) Control y configuración de Plazos de Presentación por Cuatrimestre (RF-28 / ADR-032)
 *     - 1.° Cuatrimestre y Anuales: 30 de noviembre al 30 de marzo (11-30 a 03-30)
 *     - 2.° Cuatrimestre:           30 de junio al 31 de agosto   (06-30 a 08-31)
 */
class PlazoHelper {
    const DEFAULT_1C_INICIO = '11-30';
    const DEFAULT_1C_FIN    = '03-30';
    const DEFAULT_2C_INICIO = '06-30';
    const DEFAULT_2C_FIN    = '08-31';

    private static $cacheConfig = null;
    private static $columnaCuatrimestreExiste = null;

    private static $mesesEs = [
        1 => 'enero', 2 => 'febrero', 3 => 'marzo', 4 => 'abril',
        5 => 'mayo', 6 => 'junio', 7 => 'julio', 8 => 'agosto',
        9 => 'septiembre', 10 => 'octubre', 11 => 'noviembre', 12 => 'diciembre'
    ];

    /**
     * Condición SQL reutilizable para incluir únicamente asignaturas que correspondan
     * a al menos un plan de estudio actual/vigente (plan.anio_fin IS NULL),
     * excluyendo toda asignatura que pertenezca exclusivamente a planes finalizados (viejos).
     *
     * Nota: Si una asignatura todavía no está vinculada a ningún plan en `plan_asignatura`
     * (p. ej. recién creada antes de asignarle plan), se mantiene visible para no bloquear altas.
     */
    public static function sqlCondicionAsignaturaPlanVigente($aliasAsignatura = 'a') {
        $alias = preg_replace('/[^a-zA-Z0-9_]/', '', (string) $aliasAsignatura);
        if ($alias === '') {
            $alias = 'a';
        }
        return "(EXISTS (SELECT 1 FROM plan_asignatura pa_vig INNER JOIN plan pl_vig ON pa_vig.idPlan = pl_vig.id WHERE pa_vig.idAsignatura = {$alias}.id AND pl_vig.anio_fin IS NULL) OR NOT EXISTS (SELECT 1 FROM plan_asignatura pa_any WHERE pa_any.idAsignatura = {$alias}.id))";
    }

    /**
     * Verifica si una asignatura pertenece a algún plan de estudio actual/vigente.
     */
    public static function asignaturaTienePlanVigente($idAsignatura) {
        $idAsignatura = trim((string) $idAsignatura);
        if ($idAsignatura === '') {
            return false;
        }
        $db = BDConexionSistema::getInstancia();
        $stmt = $db->prepare(
            "SELECT
                (SELECT COUNT(*) FROM plan_asignatura WHERE idAsignatura = ?) AS total_planes,
                (SELECT COUNT(*) FROM plan_asignatura pa INNER JOIN plan pl ON pa.idPlan = pl.id WHERE pa.idAsignatura = ? AND pl.anio_fin IS NULL) AS planes_vigentes"
        );
        if (!$stmt) {
            return true;
        }
        $stmt->bind_param("ss", $idAsignatura, $idAsignatura);
        $stmt->execute();
        $res = $stmt->get_result();
        $vigente = true;
        if ($res && $row = $res->fetch_assoc()) {
            $total = intval($row['total_planes']);
            $vigentes = intval($row['planes_vigentes']);
            // Solo se bloquea si está asociada a planes y NINGUNO de ellos es vigente
            $vigente = ($total === 0 || $vigentes > 0);
        }
        $stmt->close();
        return $vigente;
    }

    /**
     * Verifica si la columna `cuatrimestre` existe en `asignatura` (cacheado por request).
     */
    public static function existeColumnaCuatrimestre() {
        if (self::$columnaCuatrimestreExiste !== null) {
            return self::$columnaCuatrimestreExiste;
        }
        $db = BDConexionSistema::getInstancia();
        $res = $db->query("SHOW COLUMNS FROM asignatura LIKE 'cuatrimestre'");
        self::$columnaCuatrimestreExiste = ($res && $res->num_rows > 0);
        return self::$columnaCuatrimestreExiste;
    }

    /**
     * Obtiene la configuración de plazos y excepciones desde `configuracion_sistema`.
     */
    public static function obtenerConfiguracionPlazos($forzarRecarga = false) {
        if (self::$cacheConfig !== null && !$forzarRecarga) {
            return self::$cacheConfig;
        }

        $config = [
            'plazo_1c_inicio' => self::DEFAULT_1C_INICIO,
            'plazo_1c_fin'    => self::DEFAULT_1C_FIN,
            'plazo_2c_inicio' => self::DEFAULT_2C_INICIO,
            'plazo_2c_fin'    => self::DEFAULT_2C_FIN,
            'excepciones'     => []
        ];

        $db = BDConexionSistema::getInstancia();
        $res = $db->query(
            "SELECT clave, valor FROM configuracion_sistema
             WHERE clave IN ('plazo_1c_inicio', 'plazo_1c_fin', 'plazo_2c_inicio', 'plazo_2c_fin', 'asignaturas_plazo_habilitado')"
        );
        if ($res) {
            while ($row = $res->fetch_assoc()) {
                $clave = $row['clave'];
                $valor = trim((string) $row['valor']);
                if ($clave === 'asignaturas_plazo_habilitado') {
                    if ($valor !== '') {
                        $items = array_filter(array_map('trim', explode(',', $valor)), function ($v) {
                            return $v !== '';
                        });
                        $config['excepciones'] = array_values(array_unique($items));
                    }
                } elseif (self::esFormatoMDValido($valor)) {
                    $config[$clave] = $valor;
                }
            }
        }

        self::$cacheConfig = $config;
        return $config;
    }

    /**
     * Valida que una cadena tenga formato válido MM-DD (p. ej. '11-30', '03-30', '08-31').
     */
    public static function esFormatoMDValido($md) {
        if (!preg_match('/^(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$/', (string) $md, $m)) {
            return false;
        }
        $mes = intval($m[1]);
        $dia = intval($m[2]);
        // Usar año bisiesto de referencia (2024) para admitir 29/02 si alguna vez se configurara
        return checkdate($mes, $dia, 2024);
    }

    /**
     * Guarda las fechas de plazo del 1.° y 2.° cuatrimestre en `configuracion_sistema`.
     */
    public static function guardarConfiguracionPlazos($inicio1c, $fin1c, $inicio2c, $fin2c, $idUsuario = null) {
        if (
            !self::esFormatoMDValido($inicio1c) ||
            !self::esFormatoMDValido($fin1c) ||
            !self::esFormatoMDValido($inicio2c) ||
            !self::esFormatoMDValido($fin2c)
        ) {
            return false;
        }

        $pares = [
            'plazo_1c_inicio' => [$inicio1c, 'Fecha de inicio (MM-DD) del plazo de presentación para 1.° Cuatrimestre y Anuales'],
            'plazo_1c_fin'    => [$fin1c,    'Fecha de cierre (MM-DD) del plazo de presentación para 1.° Cuatrimestre y Anuales'],
            'plazo_2c_inicio' => [$inicio2c, 'Fecha de inicio (MM-DD) del plazo de presentación para 2.° Cuatrimestre'],
            'plazo_2c_fin'    => [$fin2c,    'Fecha de cierre (MM-DD) del plazo de presentación para 2.° Cuatrimestre'],
        ];

        $db = BDConexionSistema::getInstancia();
        $stmt = $db->prepare(
            "INSERT INTO configuracion_sistema (clave, valor, descripcion, actualizado_por)
             VALUES (?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE valor = VALUES(valor), actualizado_por = VALUES(actualizado_por)"
        );
        if (!$stmt) {
            return false;
        }

        foreach ($pares as $clave => $info) {
            $val = $info[0];
            $desc = $info[1];
            $stmt->bind_param("sssi", $clave, $val, $desc, $idUsuario);
            if (!$stmt->execute()) {
                $stmt->close();
                return false;
            }
        }
        $stmt->close();
        self::$cacheConfig = null;
        return true;
    }

    /**
     * Habilita o revoca la excepción de carga fuera de plazo para una asignatura específica.
     */
    public static function setExcepcionPlazoAsignatura($idAsignatura, $habilitar, $idUsuario = null) {
        $idAsignatura = preg_replace('/[^a-zA-Z0-9]/', '', trim((string) $idAsignatura));
        if ($idAsignatura === '') {
            return false;
        }

        $cfg = self::obtenerConfiguracionPlazos(true);
        $lista = $cfg['excepciones'];

        if ($habilitar) {
            if (!in_array($idAsignatura, $lista, true)) {
                $lista[] = $idAsignatura;
            }
        } else {
            $lista = array_values(array_filter($lista, function ($item) use ($idAsignatura) {
                return $item !== $idAsignatura;
            }));
        }

        $nuevoValor = implode(',', $lista);
        $clave = 'asignaturas_plazo_habilitado';
        $desc = 'Lista de códigos de asignaturas con carga excepcional habilitada fuera de plazo por VA, separados por coma';

        $db = BDConexionSistema::getInstancia();
        $stmt = $db->prepare(
            "INSERT INTO configuracion_sistema (clave, valor, descripcion, actualizado_por)
             VALUES (?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE valor = VALUES(valor), actualizado_por = VALUES(actualizado_por)"
        );
        if (!$stmt) {
            return false;
        }
        $stmt->bind_param("sssi", $clave, $nuevoValor, $desc, $idUsuario);
        $ok = $stmt->execute();
        $stmt->close();
        self::$cacheConfig = null;
        return $ok;
    }

    public static function normalizarCuatrimestre($cuatrimestre) {
        $val = strtoupper(trim((string) $cuatrimestre));
        if (in_array($val, ['1', '2', 'A'], true)) {
            return $val;
        }
        return '1';
    }

    public static function etiquetaCuatrimestre($cuatrimestre) {
        $c = self::normalizarCuatrimestre($cuatrimestre);
        if ($c === '2') {
            return '2.° Cuatrimestre';
        }
        if ($c === 'A') {
            return 'Anual';
        }
        return '1.° Cuatrimestre';
    }

    public static function etiquetaCuatrimestreCorta($cuatrimestre) {
        $c = self::normalizarCuatrimestre($cuatrimestre);
        if ($c === '2') {
            return '2.° Cuat.';
        }
        if ($c === 'A') {
            return 'Anual';
        }
        return '1.° Cuat.';
    }

    public static function formatearFechaMD($md) {
        if (!self::esFormatoMDValido($md)) {
            return (string) $md;
        }
        list($mes, $dia) = explode('-', $md);
        $mesInt = intval($mes);
        $diaInt = intval($dia);
        $nombreMes = self::$mesesEs[$mesInt] ?? $mes;
        return "{$diaInt} de {$nombreMes}";
    }

    public static function formatearFechaMDCorta($md) {
        if (!self::esFormatoMDValido($md)) {
            return (string) $md;
        }
        list($mes, $dia) = explode('-', $md);
        return "{$dia}/{$mes}";
    }

    /**
     * Evalúa si una fecha (YYYY-MM-DD o actual) cae dentro del rango [inicioMD, finMD] inclusive.
     * Soporta correctamente rangos que cruzan de un año al siguiente (ej. 11-30 al 03-30).
     */
    public static function estaEnVentana($inicioMD, $finMD, $fechaYmd = null) {
        $hoyMD = $fechaYmd ? date('m-d', strtotime($fechaYmd)) : date('m-d');
        if ($inicioMD <= $finMD) {
            return ($hoyMD >= $inicioMD && $hoyMD <= $finMD);
        }
        // Rango que cruza el cambio de año (ej. 30 de noviembre al 30 de marzo)
        return ($hoyMD >= $inicioMD || $hoyMD <= $finMD);
    }

    /**
     * Obtiene el cuatrimestre configurado para una asignatura desde la BD.
     */
    public static function obtenerCuatrimestreAsignatura($idAsignatura) {
        $idAsignatura = trim((string) $idAsignatura);
        if ($idAsignatura === '' || !self::existeColumnaCuatrimestre()) {
            return '1';
        }
        $db = BDConexionSistema::getInstancia();
        $stmt = $db->prepare("SELECT cuatrimestre FROM asignatura WHERE id = ? LIMIT 1");
        if (!$stmt) {
            return '1';
        }
        $stmt->bind_param("s", $idAsignatura);
        $stmt->execute();
        $res = $stmt->get_result();
        $cuat = '1';
        if ($res && $row = $res->fetch_assoc()) {
            $cuat = self::normalizarCuatrimestre($row['cuatrimestre']);
        }
        $stmt->close();
        return $cuat;
    }

    /**
     * Retorna el rango de fechas aplicable a un cuatrimestre ('1', '2' o 'A').
     * Las materias Anuales ('A') utilizan el mismo plazo que el 1.° Cuatrimestre.
     */
    public static function obtenerVentanaParaCuatrimestre($cuatrimestre) {
        $cfg = self::obtenerConfiguracionPlazos();
        $c = self::normalizarCuatrimestre($cuatrimestre);
        if ($c === '2') {
            $ini = $cfg['plazo_2c_inicio'];
            $fin = $cfg['plazo_2c_fin'];
        } else {
            $ini = $cfg['plazo_1c_inicio'];
            $fin = $cfg['plazo_1c_fin'];
        }
        return [
            'inicio'       => $ini,
            'fin'          => $fin,
            'rango_corto'  => self::formatearFechaMDCorta($ini) . ' al ' . self::formatearFechaMDCorta($fin),
            'rango_largo'  => self::formatearFechaMD($ini) . ' al ' . self::formatearFechaMD($fin),
        ];
    }

    /**
     * Evalúa integralmente si una asignatura puede recibir carga/reemplazo de programa por el Profesor.
     *
     * Reglas:
     *  1. Si la asignatura pertenece solo a planes viejos (finalizados), se bloquea siempre.
     *  2. Si ya existe un programa en estado "Devuelto al Profesor" o "Borrador" (incluye reentrega habilitada por VA),
     *     se permite corregir/reemplazar el PDF aunque esté fuera de plazo.
     *  3. Si Vinculación Académica habilitó excepción de plazo para la asignatura, se permite cargar.
     *  4. Si la fecha actual cae dentro de la ventana del cuatrimestre (1°/Anual o 2°), se permite cargar.
     *  5. En caso contrario, se bloquea la carga nueva hasta la apertura del plazo o habilitación de VA.
     *
     * @param string $idAsignatura
     * @param mixed $programaExistente Instancia de ProgramaPDFDetalle, array de datos de programa o null
     * @param string|null $cuatrimestreConocido Si ya se tiene en memoria, evita una consulta extra
     * @param string|null $fechaYmd Fecha opcional para pruebas/evaluación (YYYY-MM-DD)
     * @return array
     */
    public static function evaluarPlazoAsignatura($idAsignatura, $programaExistente = null, $cuatrimestreConocido = null, $fechaYmd = null) {
        $idAsignatura = trim((string) $idAsignatura);
        $cuatrimestre = ($cuatrimestreConocido !== null)
            ? self::normalizarCuatrimestre($cuatrimestreConocido)
            : self::obtenerCuatrimestreAsignatura($idAsignatura);

        $ventana = self::obtenerVentanaParaCuatrimestre($cuatrimestre);
        $cfg = self::obtenerConfiguracionPlazos();
        $enPlazo = self::estaEnVentana($ventana['inicio'], $ventana['fin'], $fechaYmd);
        $excepcionVA = in_array($idAsignatura, $cfg['excepciones'], true);

        $etiqueta = self::etiquetaCuatrimestre($cuatrimestre);
        $etiquetaCorta = self::etiquetaCuatrimestreCorta($cuatrimestre);

        // 1. Verificar plan vigente
        if (!self::asignaturaTienePlanVigente($idAsignatura)) {
            return [
                'permitido'             => false,
                'es_plan_viejo'         => true,
                'en_plazo'              => $enPlazo,
                'excepcion_va'          => $excepcionVA,
                'es_correccion'         => false,
                'cuatrimestre'          => $cuatrimestre,
                'etiqueta_cuatrimestre' => $etiqueta,
                'etiqueta_corta'        => $etiquetaCorta,
                'rango_corto'           => $ventana['rango_corto'],
                'rango_largo'           => $ventana['rango_largo'],
                'estado_badge'          => 'Plan finalizado',
                'badge_class'           => 'badge-dark',
                'motivo'                => 'Esta asignatura corresponde únicamente a un plan de estudio finalizado (plan viejo). Solo se permite la carga de programas de planes actuales.'
            ];
        }

        // 2. Verificar si es corrección / borrador / reentrega habilitada por VA
        $esCorreccion = false;
        if ($programaExistente !== null) {
            if (is_object($programaExistente) && method_exists($programaExistente, 'obtenerEstadoActual')) {
                $estado = $programaExistente->obtenerEstadoActual();
                if ($estado === 'Devuelto al Profesor' || $estado === 'Borrador') {
                    $esCorreccion = true;
                }
            } elseif (is_array($programaExistente)) {
                $fueDesaprobado = !empty($programaExistente['fueDesaprobado']) || !empty($programaExistente['fue_desaprobado']);
                $enRevision = !empty($programaExistente['enRevision']) || !empty($programaExistente['en_revision']);
                $aprobadoFinal = !empty($programaExistente['aprobadoVaFirma']) || !empty($programaExistente['aprobado_va_firma']);
                $aprobadoDepto = !empty($programaExistente['aprobadoDepto']) || !empty($programaExistente['aprobado_depto']);
                $aprobadoVa = !empty($programaExistente['aprobadoVa']) || !empty($programaExistente['aprobado_va']);
                $aprobadoEscuela = !empty($programaExistente['aprobadoEscuela']) || !empty($programaExistente['aprobado_escuela']);
                $esBorradorProfesor = (!$enRevision && !$aprobadoFinal && !$aprobadoDepto && !$aprobadoVa && !$aprobadoEscuela);
                if ($fueDesaprobado || $esBorradorProfesor) {
                    $esCorreccion = true;
                }
            }
        }

        if ($esCorreccion) {
            return [
                'permitido'             => true,
                'es_plan_viejo'         => false,
                'en_plazo'              => $enPlazo,
                'excepcion_va'          => $excepcionVA,
                'es_correccion'         => true,
                'cuatrimestre'          => $cuatrimestre,
                'etiqueta_cuatrimestre' => $etiqueta,
                'etiqueta_corta'        => $etiquetaCorta,
                'rango_corto'           => $ventana['rango_corto'],
                'rango_largo'           => $ventana['rango_largo'],
                'estado_badge'          => $enPlazo ? 'En plazo' : 'Corrección habilitada',
                'badge_class'           => $enPlazo ? 'badge-success' : 'badge-info',
                'motivo'                => $enPlazo
                    ? "Dentro del plazo vigente ({$ventana['rango_largo']})."
                    : "Carga habilitada para corrección / reentrega (plazo regular: {$ventana['rango_largo']})."
            ];
        }

        // 3. Excepción explícita de Vinculación Académica
        if ($excepcionVA) {
            return [
                'permitido'             => true,
                'es_plan_viejo'         => false,
                'en_plazo'              => $enPlazo,
                'excepcion_va'          => true,
                'es_correccion'         => false,
                'cuatrimestre'          => $cuatrimestre,
                'etiqueta_cuatrimestre' => $etiqueta,
                'etiqueta_corta'        => $etiquetaCorta,
                'rango_corto'           => $ventana['rango_corto'],
                'rango_largo'           => $ventana['rango_largo'],
                'estado_badge'          => 'Habilitado por VA',
                'badge_class'           => 'badge-primary',
                'motivo'                => "Carga habilitada excepcionalmente por Vinculación Académica (plazo regular: {$ventana['rango_largo']})."
            ];
        }

        // 4. Dentro del plazo institucional
        if ($enPlazo) {
            return [
                'permitido'             => true,
                'es_plan_viejo'         => false,
                'en_plazo'              => true,
                'excepcion_va'          => false,
                'es_correccion'         => false,
                'cuatrimestre'          => $cuatrimestre,
                'etiqueta_cuatrimestre' => $etiqueta,
                'etiqueta_corta'        => $etiquetaCorta,
                'rango_corto'           => $ventana['rango_corto'],
                'rango_largo'           => $ventana['rango_largo'],
                'estado_badge'          => 'En plazo',
                'badge_class'           => 'badge-success',
                'motivo'                => "Plazo abierto para {$etiqueta} ({$ventana['rango_largo']})."
            ];
        }

        // 5. Fuera de plazo
        return [
            'permitido'             => false,
            'es_plan_viejo'         => false,
            'en_plazo'              => false,
            'excepcion_va'          => false,
            'es_correccion'         => false,
            'cuatrimestre'          => $cuatrimestre,
            'etiqueta_cuatrimestre' => $etiqueta,
            'etiqueta_corta'        => $etiquetaCorta,
            'rango_corto'           => $ventana['rango_corto'],
            'rango_largo'           => $ventana['rango_largo'],
            'estado_badge'          => 'Fuera de plazo',
            'badge_class'           => 'badge-danger',
            'motivo'                => "Fuera de plazo de carga para {$etiqueta} (plazo vigente: {$ventana['rango_largo']}). Para cargar fuera de término solicite habilitación a Vinculación Académica."
        ];
    }
}
