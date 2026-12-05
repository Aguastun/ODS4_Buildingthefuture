extends Control
#Pantalla del codigo de cada kit sale la explicacion por partes y abajo el codigo completo
#Los textos salen de datos/codigo_minisumo.gd o bueno del que tenga cada kit y las notas del profe solo las ve el maestro
#Version 3: la tarjeta de cada seccion ya es una escena tarjeta_codigo.tscn y la letra del codigo ya la puse en el nodo Codigo desde el inspector

const TARJETA = preload("res://pantallas/tarjeta_codigo.tscn")

var datos_codigo #aqui guardo el script de codigo del kit

func _ready() -> void: #Setup para que se vea bonito y mantener el kit instructivo y codigo respectivo de cada kit, como un "template de los que estaban en el codigo de Camilo en Python"
	var datos := Global.datos_kit(Global.kit_actual)
	%BtnRegresar.pressed.connect(Global.ir_a.bind("instructivo"))
	%BtnCopiar.pressed.connect(_on_copiar)
	var ruta: String = datos.get("codigo", "")
	if ruta == "" or not ResourceLoader.exists(ruta):
		%Subtitulo.text = "Este kit aún no tiene código."
		%BtnCopiar.visible = false
		return
	datos_codigo = load(ruta)
	%Subtitulo.text = "%s · %s" % [datos.get("nombre", ""), datos_codigo.ARCHIVO]

	for seccion in datos_codigo.SECCIONES:
		%Secciones.add_child(crear_tarjeta(seccion["titulo"], seccion["lineas"], seccion["texto"]))

	if Global.es_maestro():
		var notas := ""
		for nota in datos_codigo.NOTAS_PROFESOR:
			notas += "•  " + nota + "\n\n"
		%Secciones.add_child(crear_tarjeta("Notas para el profesor", "Solo visible para maestros", notas.strip_edges()))

	%Codigo.text = datos_codigo.CODIGO

func crear_tarjeta(titulo: String, lineas: String, texto: String) -> Control:
	var tarjeta = TARJETA.instantiate()
	tarjeta.get_node("%Titulo").text = titulo
	tarjeta.get_node("%Lineas").text = lineas
	tarjeta.get_node("%Texto").text = texto
	return tarjeta

func _on_copiar() -> void:
	if datos_codigo:
		DisplayServer.clipboard_set(datos_codigo.CODIGO)
		%BtnCopiar.text = "¡Copiado!"
