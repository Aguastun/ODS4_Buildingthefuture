extends "res://kits/kit_placeholder.gd"
#Como mencuone en el mimnisumo nor,mal, esto es lo mismo que el del minusumo pero ahora si con las posiciones y todo ams accurate al modelo y disñeo de hecho en solidworks
#De hecho esto se parece mas al del brazo robot, ya que pues, el de brazo simepre tieamos su archivo en doli y no hubo necesidad de hacer uno "A ojo"
const RUTA_ENSAMBLE := "res://modelos/minisumo/ensamble_minisumo.glb"

# El ensamble trae arriba = -Z y frente = -Y. Este giro lo acomoda como Godot: arriba = +Y, frente = +Z.
var giro_ensamble := Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0))
var _ensamble: Node3D   # el ensamble cargado; solo se usa para copiar sus piezas


func _init() -> void:
	segundos_por_paso = 3.0


func _ready() -> void:
	super()   # el motor arma todo (llama a crear_pieza para cada pieza)
	if _ensamble:
		_ensamble.free()   # ya se copiaron las piezas: el ensamble cargado sobra
		_ensamble = null


func definir_pasos() -> Array:
	return [
		{"texto": "Coloca la base de PLA: es el chasis donde va todo lo demás.", "camara": [30, -35, 5.0]},
		{"texto": "Coloca las placas de acero y aluminio. Le dan peso para que no lo empujen.", "camara": [35, -30, 5.0]},
		{"texto": "Acomoda la batería LiPo en su hueco de la base, antes de lo demás. Conéctala hasta el final y con tu profesor.", "camara": [45, -30, 4.5]},
		{"texto": "Monta los 2 motorreductores, uno de cada lado.", "camara": [25, -60, 4.5]},
		{"texto": "Inserta las llantas en los ejes de los motores.", "camara": [20, -70, 5.0]},
		{"texto": "Por abajo, pon los 2 sensores de línea QTR-1A mirando al piso.", "camara": [-50, 20, 4.5]},
		{"texto": "Pon la placa E-Robots arriba de la base. Si hay que soldar, hazlo con tu profesor.", "camara": [45, -20, 4.5]},
		{"texto": "Conecta el Arduino Nano y el driver de motores TB6612 en la placa.", "camara": [50, -20, 4.0]},
		{"texto": "Coloca el módulo de arranque: recibe la señal del juez para empezar.", "camara": [45, 30, 4.0]},
		{"texto": "Conecta los cables de los motores y de los sensores de línea a la placa.", "camara": [40, -40, 5.0],
			"resaltar": ["MotorIzq", "MotorDer", "SensorLineaIzq", "SensorLineaDer", "PlacaERobots"]},
		{"texto": "Cierra con la tapa impresa en 3D.", "camara": [30, -35, 5.0]},
		{"texto": "Coloca los 5 sensores de proximidad (3 al frente y 1 en cada lado) y conecta sus cables a la placa.", "camara": [20, 20, 4.5],
			"resaltar": ["SensorFrenteIzq", "SensorFrente", "SensorFrenteDer", "SensorLadoIzq", "SensorLadoDer", "PlacaERobots"]},
		{"texto": "Al final, atornilla la cuchilla (katana) al frente. ¡Cuidado con el filo!", "camara": [15, 25, 5.0]},
		{"texto": "Carga el código al Arduino (botón «Código»). ¡Tu minisumo está listo para pelear!", "camara": [30, -35, 5.0],
			"resaltar": ["ArduinoNano"]},
	]


# "ensamble" = nombre de la pieza dentro del archivo de SolidWorks. Su posición sale de ahí,
# así que esas piezas no llevan "final". "viene" (desde dónde llega volando) sigue siendo a mano.
# Si una pieza no se encuentra en el ensamble, se dibuja como una caja de 20 mm (se ve el aviso en Salida).
func definir_piezas() -> Array:
	return [
		{"nombre": "BasePLA", "ensamble": "BasePLA-1", "viene": Vector3(0, -120, 0), "paso": 0},
		{"nombre": "PlacaAluminio", "ensamble": "PlacaAluminio-1", "viene": Vector3(0, -90, 0), "paso": 1},
		{"nombre": "PlacaAcero", "ensamble": "Placa 2 Acero-1", "viene": Vector3(0, 90, 0), "paso": 1},
		{"nombre": "MotorIzq", "ensamble": "CoreMotor-1", "viene": Vector3(-110, 0, 0), "paso": 3},
		{"nombre": "MotorDer", "ensamble": "CoreMotor-2", "viene": Vector3(110, 0, 0), "paso": 3},
		{"nombre": "LlantaIzq", "ensamble": "Llanta_26mm-2", "viene": Vector3(-90, 0, 0), "paso": 4},
		{"nombre": "LlantaDer", "ensamble": "Llanta_26mm-1", "viene": Vector3(90, 0, 0), "paso": 4},
		{"nombre": "SensorLineaIzq", "ensamble": "SensordeLínea-1", "viene": Vector3(0, -70, 0), "paso": 5},
		{"nombre": "SensorLineaDer", "ensamble": "SensordeLínea-2", "viene": Vector3(0, -70, 0), "paso": 5},
		{"nombre": "SensorFrenteIzq", "ensamble": "JS40fSensorDigital-6", "viene": Vector3(0, 0, 90), "paso": 11},
		{"nombre": "SensorFrente", "ensamble": "JS40fSensorDigital-4", "viene": Vector3(0, 0, 90), "paso": 11},
		{"nombre": "SensorFrenteDer", "ensamble": "JS40fSensorDigital-5", "viene": Vector3(0, 0, 90), "paso": 11},
		{"nombre": "SensorLadoIzq", "ensamble": "JS40fSensorDigital-1", "viene": Vector3(-90, 0, 0), "paso": 11},
		{"nombre": "SensorLadoDer", "ensamble": "JS40fSensorDigital-7", "viene": Vector3(90, 0, 0), "paso": 11},
		# Electrónica: no está en el ensamble, va con formas de respaldo (mm, x = lado, y = arriba, z = frente)
		{"nombre": "PlacaERobots", "forma": "caja", "tam": Vector3(75, 1.6, 32), "color": "#c0392b",
			"final": Vector3(17, 26, -4), "viene": Vector3(0, 110, 0), "paso": 6},
		{"nombre": "ArduinoNano", "forma": "caja", "tam": Vector3(43, 7, 18), "color": "#1f6fb2",
			"final": Vector3(5, 30.5, -10), "viene": Vector3(0, 90, 0), "paso": 7},
		{"nombre": "DriverTB6612", "forma": "caja", "tam": Vector3(20, 4, 20), "color": "#7b241c",
			"final": Vector3(32, 29, 4), "viene": Vector3(0, 90, 0), "paso": 7},
		{"nombre": "ModuloArranque", "forma": "caja", "tam": Vector3(14, 8, 10), "color": "#2d2d2d",
			"final": Vector3(36, 31, -14), "viene": Vector3(0, 90, 0), "paso": 8},
		{"nombre": "Bateria", "ensamble": "Bateria-1", "viene": Vector3(0, 100, 0), "paso": 2},
		{"nombre": "Tapa", "ensamble": "TapaMiniSumo-1", "viene": Vector3(0, 130, 0), "paso": 10},
		{"nombre": "Katana", "ensamble": "Katana-1", "viene": Vector3(0, 0, 110), "paso": 12},
	]


# Igual que la del motor, pero si la pieza tiene "ensamble" la copia del archivo de SolidWorks
# con su posición y giro reales, en vez de usar "modelo" + "final" + "giro".
func crear_pieza(p: Dictionary) -> Node3D:
	if not p.has("ensamble"):
		return super(p)   # electrónica: forma de respaldo, como siempre
	var original := buscar_en_ensamble(p["ensamble"])
	if original == null:
		push_warning("No encontré en el ensamble: " + String(p["ensamble"]))
		p["forma"] = "caja"
		p["tam"] = Vector3(20, 20, 20)
		p["final"] = Vector3.ZERO
		return super(p)

	var pieza := Node3D.new()   # el nodo que se anima
	pieza.name = p["nombre"]
	add_child(pieza)
	var contenido := Node3D.new()
	contenido.name = "Contenido"
	pieza.add_child(contenido)

	# Dónde está la pieza dentro del ensamble (en metros), ya girado al "arriba" de Godot
	var t := Transform3D(giro_ensamble, Vector3.ZERO) * transform_en_ensamble(original)
	var copia := original.duplicate() as Node3D
	copia.transform = Transform3D(t.basis.scaled(Vector3.ONE * 1000.0), Vector3.ZERO)   # metros -> mm
	contenido.add_child(copia)

	# Centrar la pieza en su nodo animado y guardar su lugar final (el motor lo usa para la animación)
	var centro := caja_de(contenido, pieza).get_center()
	contenido.position = -centro
	p["final"] = t.origin * 1000.0 + centro
	pieza.position = p["final"]
	return pieza


# Busca una pieza por su nombre dentro del ensamble (lo carga la primera vez)
func buscar_en_ensamble(nombre: String) -> Node3D:
	if _ensamble == null:
		if not ResourceLoader.exists(RUTA_ENSAMBLE):
			return null
		var escena = load(RUTA_ENSAMBLE)
		if not escena is PackedScene:
			return null
		_ensamble = escena.instantiate()
	return _ensamble.find_child(nombre, true, false) as Node3D


# Posición y giro de un nodo respecto a la raíz del ensamble (suma los de todos sus padres)
func transform_en_ensamble(nodo: Node3D) -> Transform3D:
	var t := nodo.transform
	var padre := nodo.get_parent()
	while padre != null and padre != _ensamble:
		if padre is Node3D:
			t = (padre as Node3D).transform * t
		padre = padre.get_parent()
	return t
