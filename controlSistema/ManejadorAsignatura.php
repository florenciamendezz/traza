<?php

include_once '../modeloSistema/BDConexionSistema.Class.php';
include_once '../modeloSistema/Asignatura.Class.php';
include_once '../modeloSistema/Profesor.Class.php';

/**
 * Description of ManejadorAsignatura
 *
 * @author fabricio
 */
class ManejadorAsignatura {

    private $query;

    /**
     *
     * @var mysqli_result
     */
    private $datos;

    /**
     *
     * @var Asignatura[] 
     */
    protected $coleccion;

    function __construct() {
        $this->setColeccion();
    }

    function setColeccion() {
        $this->query = "SELECT * FROM asignatura";
        $this->datos = BDConexionSistema::getInstancia()->query($this->query);

        for ($x = 0; $x < $this->datos->num_rows; $x++) {
            $this->addElemento($this->datos->fetch_object("Asignatura"));
        }
    }

    function addElemento($elemento_) {
        $this->coleccion[] = $elemento_;
    }

    /**
     * 
     * @return Asignatura[]
     */
    function getColeccion() {
        return $this->coleccion;
    }

    //Funcion para Alta de Asignaturas
    function alta($datos) {

        //Creo objeto sin enviar ID y enviando todos los datos del formulario
        $Asignatura = new Asignatura(null, $datos);
                
        $Asignatura->setId($this->completaConCeros($Asignatura->getId()));
        if ($this->validaEspaciosEnBlanco($Asignatura->getNombre())) {
            if ($this->chequearInexistencia($Asignatura->getId())) {
                $this->query = "INSERT INTO asignatura (id, nombre, idDepartamento, idEscuela) "
                        . "VALUES ('{$Asignatura->getId()}', '{$Asignatura->getNombre()}', '{$Asignatura->getIdDepartamento()}', '{$Asignatura->getIdEscuela()}')";
                $consulta = BDConexionSistema::getInstancia()->query($this->query);
                if ($consulta) {
                    if (isset($datos['idProfesor']) && !empty($datos['idProfesor'])) {
                        $idProf = intval($datos['idProfesor']);
                        BDConexionSistema::getInstancia()->query("INSERT INTO asignatura_responsable (idAsignatura, idProfesor) VALUES ('{$Asignatura->getId()}', {$idProf})");
                    }
                    return true;
                } else {
                    return false;
                }
            } else {
                throw new Exception("El c&oacute;digo  " . $Asignatura->getId() . " ya corresponde a una Asignatura en la Base de Datos");
            }
        } else {
            throw new Exception("El nombre de la carrera no puede estar en blanco");
        }
    }

    function baja($id_) {
        
        $asignatura = new Asignatura($id_);
        
        if (!is_null($asignatura->getPlanesDeEstudio())){
            // pertenece a planes de estudio lanzamos un excepcion
            throw new Exception("No se pudo llevar a cabo la operaci&oacute;n dado que la asignatura <b>{$id_} - {$asignatura->getNombre()}</b> "
            . "se encuentra vinculado a Planes de Estudio.");
        }
        
        if ($asignatura->tieneCorrelativas()){
            // tiene correlativas lanzamos un excepcion
            throw new Exception("No se pudo llevar a cabo la operaci&oacute;n dado que la asignatura <b>{$id_} - {$asignatura->getNombre()}</b> "
            . "tiene asignaturas correlativas.");
        }
        
        $this->query = "DELETE FROM asignatura WHERE id = '{$id_}'";
        $consulta = BDConexionSistema::getInstancia()->query($this->query);
        if ($consulta) {
            return true;
        } else {
            return false;
        }
    }

    //Funcion para Modificación de Asignaturas
    function modificacion($datos, $id_) {

        $Asignatura = new Asignatura(null, $datos);
        $Asignatura->setId($this->completaConCeros($Asignatura->getId()));
        if ($this->validaEspaciosEnBlanco($Asignatura->getNombre())) {
            if ($Asignatura->getId() == $id_) {
                $this->query = "UPDATE asignatura "
                        . "SET nombre = '{$Asignatura->getNombre()}', "
                        . "idDepartamento = '{$Asignatura->getIdDepartamento()}' , "
                        . "idEscuela = '{$Asignatura->getIdEscuela()}' "
                        . "WHERE id = '{$id_}'";
            } else {
                if ($this->chequearInexistencia($Asignatura->getId())) {
                    $this->query = "UPDATE asignatura "
                            . "SET id = '{$Asignatura->getId()}', "
                            . "nombre = '{$Asignatura->getNombre()}', "
                            . "idDepartamento = '{$Asignatura->getIdDepartamento()}' , "
                            . "idEscuela = '{$Asignatura->getIdEscuela()}' "
                            . "WHERE id = '{$id_}'";
                } else {
                    throw new Exception("El c&oacute;digo  " . $Asignatura->getId() . " ya corresponde a una Asignatura en la Base de Datos");
                }
            }
            $consulta = BDConexionSistema::getInstancia()->query($this->query);
            if ($consulta) {
                if (isset($datos['idProfesor'])) {
                    $db = BDConexionSistema::getInstancia();
                    $db->query("DELETE FROM asignatura_responsable WHERE idAsignatura = '{$Asignatura->getId()}'");
                    if (!empty($datos['idProfesor'])) {
                        $idProf = intval($datos['idProfesor']);
                        $db->query("INSERT INTO asignatura_responsable (idAsignatura, idProfesor) VALUES ('{$Asignatura->getId()}', {$idProf})");
                    }
                }
                return true;
            } else {
                return false;
            }
        } else {
            throw new Exception("El nombre de la Asignatura no puede estar en blanco");
        }
    }

    /* La siguiente funcion lo que hace es devolver una coleccion de asignaturas, con las asignaturas que
     * pertenecen a una determinada Carrera (codCarrera), y para un determinado Plan, de acuerdo al año.
     * Nota: podria haberlo hecho en el contructor (PHP no admite la sobrecarga de metodos), y no
     * queria modificar el constructor, ya que se verian afectados aquellas parte del codigo que utilicen
     * esta clase. Lo ideal (para mi) seria modifcar el contructor, ya que seria mas eficiente el codigo.
     */

    /**
     * 
     * @return Asignatura[]
     */
    function getAsignaturasDeCarrera($codCarrera, $anio) {
        // Devuelve únicamente asignaturas activas correspondientes a planes de estudio actuales/vigentes (plan.anio_fin IS NULL).
        include_once __DIR__ . '/../lib/PlazoHelper.Class.php';
        $db = BDConexionSistema::getInstancia();
        $anioInt = intval($anio);
        $condPlanVigente = PlazoHelper::sqlCondicionAsignaturaPlanVigente('a');
        $stmt = $db->prepare(
            "SELECT DISTINCT a.id, a.nombre
             FROM asignatura a
             LEFT JOIN carrera_asignatura ca ON a.id = ca.idAsignatura AND ca.idCarrera = ? AND ca.activo = 1
             LEFT JOIN plan_asignatura pa ON a.id = pa.idAsignatura
             LEFT JOIN plan p ON pa.idPlan = p.id AND p.idCarrera = ? AND p.anio_fin IS NULL AND p.anio_inicio <= ?
             WHERE (ca.idAsignatura IS NOT NULL OR p.id IS NOT NULL)
               AND {$condPlanVigente}
             ORDER BY a.nombre ASC"
        );
        $Asignaturas = NULL;
        if ($stmt) {
            $stmt->bind_param("ssi", $codCarrera, $codCarrera, $anioInt);
            $stmt->execute();
            $this->datos = $stmt->get_result();
            if ($this->datos && $this->datos->num_rows > 0) {
                while ($resultado = $this->datos->fetch_assoc()) {
                    $Asignaturas[] = new Asignatura($resultado['id'], null);
                }
            }
            $stmt->close();
        }
        unset($this->query);
        unset($this->datos);

        return $Asignaturas;
    }

    function chequearInexistencia($idAsignatura_) {
        $this->resultado = BDConexionSistema::getInstancia()->query("SELECT 1 FROM asignatura WHERE id = {$idAsignatura_} LIMIT 1");
        if ($this->resultado->num_rows == 1) {
            //El registro existe en la BD. No se puede insertar
            return false;
        } else {
            //El registro no existe en la BD. Se puede insertar
            return true;
        }
    }

    function validaEspaciosEnBlanco($nombre_) {
        $nombre = trim($nombre_);
        if ($nombre == "") {
            return false;
        } else {
            return true;
        }
    }

    function completaConCeros($id_) {
        //Se convierte a String
        $idAsignatura = (String) $id_;

        //Se quitan los 0 a la 
        $idAsignatura = ltrim($idAsignatura, '0');

        if (strlen($idAsignatura) == 3) {
            $idAsignatura = "0" . $idAsignatura;
        } else {
            if (strlen($idAsignatura) == 2) {
                $idAsignatura = "00" . $idAsignatura;
            } else {
                if (strlen($idAsignatura) == 1) {
                    $idAsignatura = "000" . $idAsignatura;
                }
            }
        }
        return $idAsignatura;
    }
    
    
    
    
    function getAsignaturasSegunProfesor($idProfesor) {
        $asignaturas = NULL;
        if (!empty($this->coleccion)){
            foreach ($this->coleccion as $asignatura) {
                if ($asignatura->esResponsable($idProfesor)){
                    $asignaturas[] = $asignatura;
                }
            }
        }
        return $asignaturas;
    }
    
    function getIDsProfesoresResponsables(){
        $profesores = [];
        $this->query = "SELECT DISTINCT idProfesor FROM asignatura_responsable";
        $this->datos = BDConexionSistema::getInstancia()->query($this->query);

        if ($this->datos && $this->datos->num_rows > 0) {
            for ($x = 0; $x < $this->datos->num_rows; $x++) {
                $result = $this->datos->fetch_array();
                $profesor = new Profesor($result['idProfesor']);
                array_push($profesores, $profesor);
            }
        }
        return $profesores;
    }
}
