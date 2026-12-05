extends Control
# Recordatorio de funciones que tengo que poner
# Arriba "Paso _ de _" y la instrucción. (Como tipo un contador de monedas en un juego, voy a sacar de alli el script porque creo que deberia de ser igual)
# En medio deberai de ir el kit en 3D. Se puede girar y hacer zoom en cualquier momento, osea metele el visor como nodo hijo (Voy a poenr une sapcio en blanco para el visro, lo pongo aca para que me acuede cuadno este leyendo el scripr de meter el visro tambien alli, o dejar un espacio en blanco)
#UPDATE: Me apoye de la IA para definir si lo dejaba como un nodo (en el arbol de escenas) o si lo dejaba en blanco y ya lo cargaba en el codigo

# Cada paso es una animación corta que se repite: entran las piezas nuevas (brillan en azul claro, pero depende ede lo que me diga max, cambio la colorimetria).
#Me apoye de la IA, apra las animaciones, ya que no sabia como exportarlas desde Solid para blender
#Estaban comprimidas en tro formato y no me dejaba abriras la IA me apso un script en blender para descomprimirlas y ponerlas en un formato que acepta Godot
#Al igual que me audo a escribir als animaciones con las especificacione que tenia el ensamble de Solid, ya que, no se animar en 3D
#Esta parte de animacion fue el apyoo ams grande con IA, los parpadeos y todo, pero como tal el hehco de que gire y haga szoom y funcione no fue con IA
# Solamente declaro la parte de la animacion como tal
#Pero la funcionalidad esta todo en pivote, no en la animacion
#La animacon fue hecha en solid y desde esa animacon si hecha por nosotors la IA me ayudo a escribirla en forma de pasos en el codigo

#La barra nomas recorre el paso en el que estas asi puedes regresar a un momento sin esperar a que acabe toda la animacion
#Me apoye de la IA para usar una funcion que si suigiera en tiempo real la barra, antes como yo lo tenia, la barra se pasuaba y brincaba al soltar y queria que si se fuera para atras

# Botones de Anterior / Siguiente para cambiar de paso tmb estaria padre meterle puntitos abajo que salten a cualquier paso.
# Los pasos y las piezas vienen del script de cada kit, como el del minusumo, segun yo la ruta es: kits/minisumo_v2.gd).

const ESPERA_AL_FINAL := 1.2 #lo que se queda armado en segundos antes de que se repita el paso

var id := ""
var datos := {}
var kit: Node3D
var anim_player: AnimationPlayer
var anim_nombre := ""
var duracion := 0.0
var pasos: Array = []
var seg := 3.0
var paso := 0
var inicio := 0.0
var fin := 0.0
var posicion := 0.0
var pausado := false
var arrastrando := false
var actualizando := false #para que no cuente cuando la barra la movemos desde el codigo. este truco lo aprendi con la documentacion y un poco de ayuda de la IA
var espera := 0.0

@onready var visor = %Visor

func _ready() -> void:
	id = Global.kit_actual
	datos = Global.datos_kit(id)
	if datos.is_empty():
		Global.ir_a("proyectos")
		return
	%Proyecto.text = datos["nombre"]

	%BtnAnterior.pressed.connect(func(): ir_a_paso(paso - 1))
	%BtnSiguiente.pressed.connect(_on_siguiente)
	%BtnPlay.pressed.connect(_on_play)
	%Barra.value_changed.connect(_on_barra_movida)
	%Barra.drag_started.connect(_on_barra_agarrada)
	%Barra.drag_ended.connect(_on_barra_soltada)
	%BtnCentrar.pressed.connect(func(): visor.reset_vista())
	%BtnRegresar.pressed.connect(Global.ir_a.bind("proyectos"))
	%BtnMateriales.pressed.connect(func(): PopupMateriales.mostrar(self, id))
	%BtnAyuda.pressed.connect(_on_ayuda)
	#Video y codigo solo salen si el kit los tiene en kits.gd
	#Apoyo de IA, me ayudo para el metodo para poder sacar los datos
	# Lo de %COSA se esta refiriendo a nodos, eso si no es un metodo eso si es de godot
	#Basicamente se refiere a nodos que estan en la escena (cosas como botones)
	#No se ocmo lo tengan en el templadte de vs code en python, pero me imagino que es algo similar
	#UPDATE, si es similar, hasta usan Button para botones (esto es por si alguien lee esto que no sea yo, que sepa a aue me refieron cuando digo nodos y escenas)
	#En el proyecot son las cosas que salen en la barra lateral, esa es una escan y cada escena tiene un nodo y las escenas se pueden podedr dentro de escenas
	#Como por ejemplo el visor es una escena y la puedo meter en el instructivo
	#Lo dejo aqui para explicar masomenos que es cada cosa, por si en una presentacion o algo no puedo explciar, para demostrar minimo por aca que si se lo que son y que se usarlas
	#En godot es lo mismo si es 2D y 3D minimoo para nodos, solo que esots son rojos, los nodos verdes si los se usar pero normalmente uso los azules pq esos son lso nodos en 2D
	%BtnVideo.visible = datos.has("video")
	%BtnVideo.pressed.connect(_on_video)
	%BtnCodigo.visible = datos.has("codigo")
	%BtnCodigo.pressed.connect(Global.ir_a.bind("codigo"))

	if cargar_kit():
		crear_puntos()
		ir_a_paso(clampi(Global.paso_guardado(id), 0, pasos.size() - 1))


func cargar_kit() -> bool:
	var ruta: String = datos.get("escena", "")
	if not ResourceLoader.exists(ruta):
		sin_animacion("No se encontró el modelo de este kit.")
		return false
	kit = load(ruta).instantiate()
	visor.cargar_kit(kit)

	var players := kit.find_children("*", "AnimationPlayer", true, false)
	if players.is_empty():
		sin_animacion("Este kit aún no tiene animación.")
		return false
	anim_player = players[0]
	var lista := anim_player.get_animation_list()
	if lista.is_empty():
		sin_animacion("Este kit aún no tiene animación.")
		return false
	anim_nombre = lista[0]
	duracion = anim_player.get_animation(anim_nombre).length

	if kit.has_method("get_pasos"):
		pasos = kit.get_pasos()
		seg = kit.get("segundos_por_paso")
	if pasos.is_empty(): #si el kit no tiene pasos lo toma como un solo paso con toda la animacion
		seg = duracion
		pasos = [{"texto": ""}]
	return true

# La parte de los pasos en el instructivo
func ir_a_paso(i: int) -> void:
	if anim_player == null:
		return
	paso = clampi(i, 0, pasos.size() - 1)
	inicio = paso * seg
	fin = minf((paso + 1) * seg, duracion) - 0.05
	posicion = inicio
	espera = 0.0
	pausado = false

	actualizando = true
	%Barra.min_value = 0.0
	%Barra.max_value = fin
	%Barra.min_value = inicio
	%Barra.set_value_no_signal(inicio)
	actualizando = false

	anim_player.play(anim_nombre)
	anim_player.seek(inicio, true)

	var datos_paso: Dictionary = pasos[paso]
	%NumPaso.text = "Paso %d de %d" % [paso + 1, pasos.size()] #Para que cambie conforme cambie los numeros de paso, de los pasos disponibles
	%TextoPaso.text = datos_paso.get("texto", "")
	var camara: Array = datos_paso.get("camara", [])
	if camara.size() >= 3:
		visor.ir_a_vista(camara[0], camara[1], camara[2])

	%BtnAnterior.disabled = paso == 0
	%BtnSiguiente.text = "Terminar" if paso == pasos.size() - 1 else "Siguiente >"
	Global.guardar_paso(id, paso, pasos.size())
	actualizar_puntos()
	actualizar_play()

func _on_siguiente() -> void:
	if paso < pasos.size() - 1:
		ir_a_paso(paso + 1)
	else:
		Global.ir_a("proyectos")   # Acabaron los pasos, ya se termino el proyectio


# Reproduce solo el tramo del paso actual cuando se acaba espera un momento y lo repite
func _process(delta: float) -> void:
	if anim_player == null or pausado or arrastrando: #Que pare antes que nada
		return
	if anim_player.is_playing():
		posicion = anim_player.current_animation_position
		#Para despues arrelgar: me salen visibles al final de la animacion, algo hize mal al acceder a ciertas keyframes
		#print(posicion, " Katana visible: ", kit.get_node("Katana").visible)
		if posicion >= fin:
			anim_player.pause()
			anim_player.seek(fin, true)
			posicion = fin
	else:
		espera += delta #Delta es comom milis, este ve los segundos que pasan entre cada frame
		if espera >= ESPERA_AL_FINAL: #Esperar 1.2 segundos
			espera = 0.0
			posicion = inicio
			anim_player.play(anim_nombre)
			anim_player.seek(inicio, true)
	%Barra.set_value_no_signal(posicion)

#Controles
func _on_play() -> void:
	if anim_player == null:
		return
	pausado = not pausado
	if pausado:
		anim_player.pause()
	else:
		espera = 0.0
		if posicion >= fin:
			posicion = inicio
		anim_player.play(anim_nombre)
		anim_player.seek(posicion, true)
	actualizar_play()

func actualizar_play() -> void:
	%BtnPlay.text = "Play" if pausado else "Pausa"

func _on_barra_movida(valor: float) -> void:
	if actualizando or anim_player == null:
		return
	posicion = clampf(valor, inicio, fin)
	anim_player.seek(posicion, true)

func _on_barra_agarrada() -> void:
	arrastrando = true
	if anim_player:
		anim_player.pause()


func _on_barra_soltada(_cambio: bool) -> void:
	arrastrando = false
	espera = 0.0
	if anim_player and not pausado:
		anim_player.play(anim_nombre)
		anim_player.seek(posicion, true)

#Los puntitos de abajo que habia dicho arriba hay uno por paso y si le picas a uno te manda a ese paso

func crear_puntos() -> void:
	for hijo in %Puntos.get_children():
		hijo.queue_free()
	for i in pasos.size():
		var punto := Button.new()
		punto.custom_minimum_size = Vector2(24, 24)
		punto.focus_mode = Control.FOCUS_NONE
		punto.pressed.connect(ir_a_paso.bind(i))
		%Puntos.add_child(punto)

func actualizar_puntos() -> void:
	var visto := int(Global.progreso.get(id, {}).get("max", 0))
	var i := 0
	for punto in %Puntos.get_children():
		if i == paso:
			punto.theme_type_variation = "PuntoActual"
		elif i <= visto:
			punto.theme_type_variation = "PuntoVisto"
		else:
			punto.theme_type_variation = "Punto"
		i += 1

#Apoyo de IA, lo declaro aqui, se me complico hacer la funcion de sin_animacion
#No sabia que podia hacer un for y referirme a los botones, la IA me sugirio hacerlo de esa manera para no meter mas codig asumiendo los botones y su posicion
#Como habia mencionado en los primero comentarios %Es para refererme a cosas de la escena
#En este caso a los botones
func _on_video() -> void:
	if anim_player and not pausado:
		_on_play() #se pausa mientras ven el video
	PopupVideo.mostrar(self, datos["video"], datos["nombre"])

func _on_ayuda() -> void:
	Global.ayuda_desde = "instructivo" #asi cuando regresen de ayuda vuelven aqui y ya sale este proyecto
	Global.ir_a("ayuda")

func sin_animacion(mensaje: String) -> void: #Esta funcion es la que se me complico
	%TextoPaso.text = mensaje
	for boton in [%BtnPlay, %BtnAnterior, %BtnSiguiente]:
		boton.disabled = true
	%Barra.editable = false
