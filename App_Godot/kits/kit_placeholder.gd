extends Node3D
# AVISO DE IA:
#Se utilizo IA para los kits, este placeholder tambine esta incluido
#En estos esta toda la logica de la animacion, pero es en el kit placeholder, en donde la IA, me propuso todo el esquema y esqueleto de como ibamos a ir definiendo als animaciones
#En el kit placeholder, esta toda la logica de animacion de los kits
#Ya los demas kits solamente heredaan este scrpt de kit placeholder y ya en los demas solamente es definir en un diccionario las especificaciones
#Cada kit ya solamnete usa definir piezas y pasos, pera definir las piesas que este utiliza, y la definiciond e los apsos, cuantos pasos son, el angulo y las piezas que se resaltan
#NOTA: Mas adelante, quiero meterle sondios y canciones, en este kit palceholder tambien voy a poner eso en el defninir paso, que junto con ñas peizasz que se resaltan, se ponga una sondidot, como en nintendo labo

#A continuacion voy a poner el esquema que me porpuso la IA para armar los diciconaro,s mismo esquema que seguramente dejare declarado en los ktis individuales
#Nota extra: antes habia dos minusmos, uno era porque la animacion estaba construida a ojo, prque no me habian pasado para la presentacion de la feria, el ensamble comleto, solammente las piezas
#Ya con el ensamble nuevo, nuevamente voliv a pedir que me ayudara con las animaciones y diccionarios pero ahora usando los datos de posoicion del ensamble ya hecho.

# Diccionario propuesto:
#   texto     instrucción para el alumno
#   camara    [inclinación°, giro°, distancia]  (ángulo con el que arranca ese paso)
#   resaltar  (opcional) nombres de piezas YA puestas que deben brillar en este paso

const TAMANO := 2.6                        # tamaño final del kit en el visor
const COLOR_RESALTE := Color(0.58, 0.77, 0.99, 0.5)   # azul del logo

var segundos_por_paso := 3.0
var pasos: Array = []
var resalte: StandardMaterial3D
var _tiempo := 0.0


func definir_piezas() -> Array: #Esta y definir pasos, lo vamos a usar en los demas scripts que ya si son kits de armado
	return [
		{"nombre": "Base", "forma": "caja", "tam": Vector3(100, 10, 60), "color": "#3b82f6",
			"final": Vector3(0, 10, 0), "viene": Vector3(0, -120, 0), "paso": 0},
		{"nombre": "RuedaIzq", "forma": "cilindro", "radio": 18, "alto": 10, "color": "#222222",
			"giro": Vector3(0, 0, 90), "final": Vector3(-56, 10, 0), "viene": Vector3(-120, 0, 0), "paso": 1},
		{"nombre": "RuedaDer", "forma": "cilindro", "radio": 18, "alto": 10, "color": "#222222",
			"giro": Vector3(0, 0, 90), "final": Vector3(56, 10, 0), "viene": Vector3(120, 0, 0), "paso": 2},
		{"nombre": "Tapa", "forma": "caja", "tam": Vector3(70, 25, 50), "color": "#80aef9",
			"final": Vector3(0, 28, 0), "viene": Vector3(0, 140, 0), "paso": 3},
	]


func definir_pasos() -> Array:
	return [
		{"texto": "Paso 1: Coloca la base.", "camara": [25, -35, 5.0]},
		{"texto": "Paso 2: Monta la rueda izquierda.", "camara": [20, -60, 4.5]},
		{"texto": "Paso 3: Monta la rueda derecha.", "camara": [20, 60, 4.5]},
		{"texto": "Paso 4: Coloca la cubierta.", "camara": [30, -35, 5.0]},
	]


func _ready() -> void:
	resalte = StandardMaterial3D.new()
	resalte.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	resalte.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	resalte.albedo_color = COLOR_RESALTE
	resalte.no_depth_test = true   # se ve a través de otras piezas segun documentaciond e godot
	
	pasos = definir_pasos()
	var piezas := definir_piezas()
	var num_pasos := pasos.size()
	for p in piezas:
		num_pasos = maxi(num_pasos, int(p["paso"]) + 1)
	
	# Hacemos las piezas armadas en la pose final
	var nodos := {}
	for p in piezas:
		nodos[p["nombre"]] = crear_pieza(p)

	# Usamos escalar tamaño, esta definida la funocion ahsta el final del script a, justamente esacalar todo
	ajustar_tamano()

	#Ahora si hacemos la animacion, con esto me ayudo la IA
	var animacion := Animation.new()
	animacion.length = segundos_por_paso * num_pasos
	for p in piezas:
		var nodo: Node3D = nodos[p["nombre"]]
		var paso_pieza := int(p["paso"])
		var destino: Vector3 = p["final"]
		var desde: Vector3 = destino + p.get("viene", Vector3(0, 100, 0))
		var inicio := paso_pieza * segundos_por_paso
		var pista := animacion.add_track(Animation.TYPE_VALUE)
		animacion.track_set_path(pista, NodePath(String(p["nombre"]) + ":position"))
		animacion.track_insert_key(pista, 0.0, desde)
		if inicio > 0.0:
			animacion.track_insert_key(pista, inicio, desde)
		animacion.track_insert_key(pista, inicio + segundos_por_paso * 0.6, destino)
	  
		var vis := animacion.add_track(Animation.TYPE_VALUE)
		animacion.track_set_path(vis, NodePath(String(p["nombre"]) + ":visible"))
		#Creo que el error esta aca en update discrete, creo que no se necesita esto pq salto keyframes
		animacion.value_track_set_update_mode(vis, Animation.UPDATE_CONTINUOUS
		) #Antes era discrete, por si muevo mucho recuerda que esto era discrete antes
		animacion.track_insert_key(vis, 0.0, inicio == 0.0)
		if inicio > 0.0:
			animacion.track_insert_key(vis, inicio, true)
		#L epedi que me explicara la aprte de los psos y el birrlo, dejo aqui el comentario con la pregunta:
		# ¿En qué pasos brilla esta pieza? En el que entra y en los que la pidan en "resaltar"
		var brilla := []
		for i in num_pasos:
			var lista: Array = pasos[i].get("resaltar", []) if i < pasos.size() else []
			brilla.append(i == paso_pieza or lista.has(p["nombre"]))
		for malla in nodo.find_children("*", "MeshInstance3D", true, false):
			var pista_r := animacion.add_track(Animation.TYPE_VALUE)
			animacion.track_set_path(pista_r, NodePath(String(get_path_to(malla)) + ":material_overlay"))
			animacion.value_track_set_update_mode(pista_r, Animation.UPDATE_CONTINUOUS)#Tambien ere discrete
			var anterior = null
			for i in num_pasos:
				var valor = resalte if brilla[i] else null
				if i == 0 or valor != anterior:
					animacion.track_insert_key(pista_r, i * segundos_por_paso, valor)
				anterior = valor

	var biblioteca := AnimationLibrary.new()
	biblioteca.add_animation("ensamble", animacion)
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	add_child(player)
	player.add_animation_library("", biblioteca)

#Esto no habia entendido porque, la verdad funciona sin lo retiro, pero esta esteticamente mas bonito, aunque esto lo añadi despues de entregarlo y presentarlo en lo de shark tank
# El resaltado "respira" para que se note más
func _process(delta: float) -> void:
	_tiempo += delta
	if resalte:     
		resalte.albedo_color.a = 0.3 + 0.25 * sin(_tiempo * 4.0)


# Para el instructivo
func get_pasos() -> Array:
	return pasos
#Expliacion de la IA, para la parte de crear pieza, dejo su explicacion aquiabajo:
# Una "pieza" es un Node3D vacío (el que se anima) con el modelo o la forma adentro, centrado.
func crear_pieza(p: Dictionary) -> Node3D:
	var pieza := Node3D.new()
	pieza.name = p["nombre"]
	add_child(pieza)
	var contenido := cargar_modelo(p.get("modelo", ""))
	if contenido == null:
		contenido = crear_forma(p)
	if p.has("giro"):
		contenido.rotation_degrees = p["giro"]
	pieza.add_child(contenido)
	# Centrar: que el centro de la pieza quede en el origen del nodo animado
	var caja := caja_de(contenido, pieza)
	contenido.position -= caja.get_center()
	pieza.position = p["final"]
	return pieza

#Lo mismo, dejo la explicacion que me dio para cargar el modelo en formato glb de solid a blender a aca
# Modelo .glb de SolidWorks (viene en metros: se escala x1000 para trabajar en mm)
func cargar_modelo(ruta: String) -> Node3D:
	if ruta == "" or not ResourceLoader.exists(ruta):
		return null
	var escena = load(ruta)
	if not escena is PackedScene:
		return null
	var nodo = escena.instantiate()
	if not nodo is Node3D:
		return null
	for camara in nodo.find_children("*", "Camera3D", true, false):
		camara.free()
	var envoltura := Node3D.new()   # la escala va en la envoltura para no pelear con el giro
	envoltura.name = "Contenido"
	nodo.name = "Modelo"
	nodo.scale = Vector3.ONE * 1000.0
	envoltura.add_child(nodo)
	return envoltura


# Y esto es para que si no se pudo por x o y raon, haya una forma de respaldo que aparece (definida en el else)
func crear_forma(p: Dictionary) -> Node3D:
	var malla := MeshInstance3D.new()
	if p.get("forma", "caja") == "cilindro":
		var cilindro := CylinderMesh.new()
		cilindro.top_radius = p.get("radio", 10)
		cilindro.bottom_radius = p.get("radio", 10)
		cilindro.height = p.get("alto", 10)
		malla.mesh = cilindro
	else:
		var caja := BoxMesh.new()
		caja.size = p.get("tam", Vector3(10, 10, 10))
		malla.mesh = caja
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(p.get("color", "#888888"))
	malla.material_override = material
	malla.name = "Malla"
	var envoltura := Node3D.new()
	envoltura.name = "Contenido"
	envoltura.add_child(malla)
	return envoltura

#Explciacion de IA de la funcion caja de, no esta del todo correcta su eplicacion porque le hize unos tweaks, pero basicamente si hace eso
# Caja que ocupa `nodo`, medida en el espacio de `referencia`
func caja_de(nodo: Node3D, referencia: Node3D) -> AABB: #Solo que su definicaion aca esta mal, los dos son en si unos nodos 3D, pero lo de AABB es un cuadro de alineacion, (sale alli en la documentacion)
	var inversa := referencia.global_transform.affine_inverse()
	var total := AABB()
	var primero := true
	var mallas := nodo.find_children("*", "MeshInstance3D", true, false)
	if nodo is MeshInstance3D:
		mallas.append(nodo)
	for malla in mallas:
		var c: AABB = (inversa * malla.global_transform) * malla.get_aabb()
		total = c if primero else total.merge(c)
		primero = false
	return total


func ajustar_tamano() -> void: #Lo que mencione antes de ajustar tamaño
	var caja := caja_de(self, self) #Hacemos lo del cuadro de referenica con su nodo 3D y asi mismo como delimitador
	var lado := maxf(caja.size.x, maxf(caja.size.y, caja.size.z))
	if lado <= 0.0:
		return #Esto es lo que ya regresa LA pieza ajustada
	var escala := TAMANO / lado
	scale = Vector3.ONE * escala
	position = -caja.get_center() * escala
