extends Node3D
#Me apoye de la IA usando un tutor, puse algunos comentarios suyos, pero revise todo y lo comente para demostrar que entiendo la app, su codigo y declare las partes delas que me ayude con IA, no cosndirero que debo de declarar tutoriales y asi que utilize para lo demas, pero si me apoye de tutoriales y de la documentacion de Godot, lo dejo aca declarado y aque es el primer secipt que hago, ya para los sigientes solo pondre en que me apoye y asi
# [tutor] Este visor NO sabe qué robot muestra: el instructivo le pasa el modelo con cargar_kit().
@export var rotarx : float = 0.01 #Las unidades son radianes por pixel
@export var rotary : float = 0.01 #Si es muy alta revisa si estas sumando dos a al vez
# [tutor] Con @export se ajustan en el Inspector sin tocar código.

@export var vel_zoom_pellizco : float = 0.01 # [tutor] unidades por pixel que juntas/separas los dedos
@export var paso_zoom_rueda : float = 0.5 # [tutor] solo para probar en la PC con la rueda del mouse
@export var distancia_min : float = 2.0 # [tutor] lo más cerca que llega la cámara
@export var distancia_max : float = 10.0 # [tutor] lo más lejos
@export var limite_vertical : float = 1.4 # [tutor] ~80°, para que no dé vuelta de campana
@export var rotacion_x_inicial : float = 0.4 # [tutor] vista inicial un poco desde arriba (~23°)…
@export var rotacion_y_inicial : float = -0.6 # [tutor] …y un poco de lado, para que se vea en 3D

var rotacion_x : float = 0.0
var rotacion_y : float = 0.0 #Guarda el valor de la posicion de rotar
var distancia : float = 5.0 # [tutor] tu "zoom": distancia de la cámara al centro
var distancia_inicial : float = 5.0 # [tutor] para el reset
var distancia_dedos_anterior : float = 0.0 # [tutor] 0 = "todavía no hay medición"

@export var puede_rx : bool = true
@export var puede_ry : bool = true #Habilidad para rotar
@export var puede_zoom : bool = true

var dedos : Dictionary = {}
@onready var pivote : Node3D = $Pivote
@onready var camara : Camera3D = $Camera3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	distancia_inicial = camara.position.z # [tutor] toma la distancia que le diste a la cámara en el editor
	distancia = distancia_inicial
	rotacion_x = rotacion_x_inicial
	rotacion_y = rotacion_y_inicial
	crear_ambiente()
	pivot_rot()
	pivot_pos()

#Antes era _input. Con _unhandled_input, al parecer si le picas al boton o cerca, el botón se come el inpiut y no gira por culpa del boton
func _unhandled_input(event: InputEvent):
	if event is InputEventScreenTouch: #Uso is en vez de ==
		touch_handler(event)
	elif event is InputEventScreenDrag:
		drag_handler(event)
	elif event is InputEventMouseButton and event.pressed: # [tutor] rueda del mouse = zoom (solo para la PC)
		if event.button_index == MOUSE_BUTTON_WHEEL_UP: #Lo habia dejaro para hacer debugging pero asi ya se pude portear a PC nativamente
			cambiar_zoom(-paso_zoom_rueda)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cambiar_zoom(paso_zoom_rueda)
	 # Ya vi, pass solo pasa y return te saca

func touch_handler(event: InputEventScreenTouch):
	if event.pressed:
		dedos[event.index] = event.position
	# no llama a pivot_pos() pq al tocar no necesitamos arrastrar
	else:
		dedos.erase(event.index) #Lo borro si es que lo salte
	distancia_dedos_anterior = 0.0 # [tutor] cambió el número de dedos: el pellizco empieza de cero (no se que error tenia dejaro como antes, me funcionaba bien, pero en el tutorial tambine lo tenia asi, la IA propuso el cambio pero al final tambien vi que el cambio era necesario con un tutorial que vi de usar diccionarios para tener un control de donde uy cuantos dedos hay en la pantalla)

func drag_handler(event: InputEventScreenDrag):
	dedos[event.index] = event.position #De nuevo, tomamos nota de en donde estan nuestros dedos para hacer cosas
	if dedos.size() == 1:
		if puede_rx:
			#que gire en x
			rotacion_x +=  event.relative.y * rotarx
			rotacion_x = clamp(rotacion_x, -limite_vertical, limite_vertical) # [tutor] tu paso 2: límite vertical
		if puede_ry:
			rotacion_y +=  event.relative.x * rotary #Le quito el event. relative? y ya hago pivote rotation x y el valor de la rotacion?
			# [tutor] Respuesta: no se quita. relative = lo que se movió el dedo en ESTE evento, y se suma al total.
			#Que gire en y
		pivot_rot()
	elif dedos.size() == 2 and puede_zoom:
		var dedos_pos : Array = dedos.values()
		var distancia_dedos : float = dedos_pos[0].distance_to(dedos_pos[1])
		# [tutor] Tu versión comparaba POSICIONES (dedos_pos[0] > dedos_pos[1]). Lo que importa es la DISTANCIA
		# entre los dedos ahora, contra la de antes.
		if distancia_dedos_anterior > 0.0:
			#pinch
			cambiar_zoom((distancia_dedos_anterior - distancia_dedos) * vel_zoom_pellizco) # [tutor] juntar dedos -> positivo -> se aleja
		distancia_dedos_anterior = distancia_dedos

# [tutor] Acumulador + clamp: el mismo patrón que ya usas en la rotación.
func cambiar_zoom(cantidad: float) -> void:
	distancia = clamp(distancia + cantidad, distancia_min, distancia_max)
	pivot_pos() #Zoom and pinch handler

func pivot_rot(): #Quiero que rote el objeto, voy a hacerlo de forma ablsouta
	#El event relative es cuando se sumo relativamente y el povote rotation x es para guardarlo de forma abosoluta
	# Lo cambie para la rotacion ahnte era pivote.rotation.x = rotacion_x y pivote.rotation.y = rotacion_y.
	# Con eso, después de girar 180° el arrastre vertical se sentía al revés.
	#CVreo que asi va a girrar primero sobre si y luego ya se posiciona fdrente la pantalla, de que se inclina 
	pivote.basis = Basis(Vector3.RIGHT, rotacion_x) * Basis(Vector3.UP, rotacion_y)
#Estan invertidos, voy a ver como desinvertirlos
#Update, me imagino quitando el =- y poner un =+

func pivot_pos(): #Esto es para hacer el "zoom", aunque reo que una camara sera mejor, ya que no planeo portearloa  AR mas, debido a problemas de tiempo
	camara.position.z = distancia # se mueve la cámara para hacer zoom y no zoom

# [tutor] Cada paso del instructivo debe traer su propio ángulo de cámara.
# inclinacion y giro deben de ser en grados y distancia en unidades del visor.
var _tween : Tween

func ir_a_vista(inclinacion: float, giro: float, dist: float) -> void:
	rotacion_x_inicial = deg_to_rad(inclinacion)
	# Para no dar vueltas de más elegir el giro equivalente más cercano al actual (aca si me popuso el cambio la IA para facilitar la rotacion)
	rotacion_y_inicial = rotacion_y + wrapf(deg_to_rad(giro) - rotacion_y, -PI, PI)
	distancia_inicial = clamp(dist, distancia_min, distancia_max)
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(self, "rotacion_x", rotacion_x_inicial, 0.7)
	_tween.tween_property(self, "rotacion_y", rotacion_y_inicial, 0.7)
	_tween.tween_property(self, "distancia", distancia_inicial, 0.7)

func _process(_delta: float) -> void:
	if _tween and _tween.is_running():  # mientras la cámara se mueve, actualiza la vista
		pivot_rot()# rotacion y posicion (de camara), la rotacion no de camara 
		pivot_pos()#No l voy a cambiar a camara, pero pivot pos se refiere a la posiciciond e la camara referente al pivote, si es que meto algo del pivote si cambialo, pero no creo


# Reset para el boton de cnetrar que ponga.
func reset_vista() -> void:
	if _tween:
		_tween.kill()
	rotacion_x = rotacion_x_inicial
	rotacion_y = rotacion_y_inicial
	distancia = distancia_inicial
	pivot_rot()
	pivot_pos()

# Quita el modelo anterior y pone el nuevo dentro del Pivote (lo que gira).
#No sabia pirque tenia que hacer esto, pesne que podia crear mas instancias, al aprecer visor puede tener mas hijos, pero solo uno por escena para poder verlos bien
#Recordatorio de revisar si esto si funciona sin quitar el hijo anterior
#UPDATE no funciona, lo cambie a queue free a ver si eso cambia algo, no borrarlo como tal, antes era object free
func cargar_kit(kit: Node3D) -> void:
	for hijo in pivote.get_children():
		hijo.queue_free()
	pivote.add_child(kit)

# Luz ambiental para que las caras que no ve la luz no queden negras.
# Segun yo el fondo es trasnaparente asi que se usa ek fiondo de la app.
#Recordartorio de preguntar sobre la colorimetria de la app, y ya solo cambio los colores base y ya se cambia todo
func crear_ambiente() -> void: #Me apoye de la IA para hacer esta funcion, no sabia muy bien donde poner la luz y como referirme a los colores
	var ambiente := Environment.new() #Esta demas decir eso hasta aca, pero por si me pierdo el := es como dejarlo vacio, en vez de declarar algo en medio se deja asi, no con el igual suelto, si pones de todas formas el :
	ambiente.background_mode = Environment.BG_CLEAR_COLOR
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(1, 1, 1)
	ambiente.ambient_light_energy = 0.5
	camara.environment = ambiente
