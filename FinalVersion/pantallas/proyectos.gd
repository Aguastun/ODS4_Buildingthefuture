extends Control
#Proyectos es el catalogo con una tarjeta por kit. cada una tiene circulo nombre boton de comenzar o continuar materiales y progreso
#Las tarjetas las hice desde codigo con lo de kits.gd  por ende si se agrega un kit no hay que mover nada aqui
#Version 3: el diseño de la tarjeta ya esta en tarjeta_proyecto.tscn  aqui nomas se llenan los datos de cada kit
#El circulo se recorta solo pq el panel tiene clip_children prendido desde el inspector

const TARJETA = preload("res://pantallas/tarjeta_proyecto.tscn")

func _ready() -> void:
	%BtnRegresar.pressed.connect(Global.ir_a.bind("menu"))
	for id in Global.ids_kits():
		%Tarjetas.add_child(crear_tarjeta(id))

func crear_tarjeta(id: String) -> Control:
	var datos: Dictionary = Global.datos_kit(id)
	var pct: int = Global.porcentaje(id)
	var tarjeta = TARJETA.instantiate()

	tarjeta.get_node("%Nombre").text = datos["nombre"]
	var ruta: String = datos.get("imagen", "")
	if ruta != "" and ResourceLoader.exists(ruta):
		tarjeta.get_node("%Imagen").texture = load(ruta)

	#Boton de comenzar o continuar depende del progreso
	var boton: Button = tarjeta.get_node("%BtnComenzar")
	boton.text = "Comenzar" if pct == 0 else "Continuar"
	boton.pressed.connect(abrir_kit.bind(id))
	tarjeta.get_node("%BtnMateriales").pressed.connect(func(): PopupMateriales.mostrar(self, id))

	tarjeta.get_node("%Progreso").text = "Progreso: %d%%" % pct
	tarjeta.get_node("%Barra").value = pct
	return tarjeta


func abrir_kit(id: String) -> void:
	Global.kit_actual = id
	Global.ir_a("instructivo")
