extends Control
#Ventana de ayuda es un chat entre el alumno y el profe. antes era lo de "Apoyo con IA" pero lo cambiamos
#El alumno ve su chat y escoge de que proyecto es su duda  el maestro ve la lista de alumnos que le escribieron y les contesta
# Por ahora los mensajes se guardan en el dispositivo (user://mensajes.json), osea solo funciona si usan el mismo telefono, despeus lo cambiare viendo como lo meto a un servidor o algo as, pero para los showcases no lo veo necesario
#Para que lleguen de un cel a otro se ocupa un servidor tipo Firebase pero ahi solo cambiaria las funciones de mensajes en global.gd y esta pantalla se queda igual

const BURBUJA = preload("res://pantallas/burbuja.tscn")

var chat_abierto := "" #el correo del alumno del chat que esta abierto

func _ready() -> void:
	%BtnRegresar.pressed.connect(_on_regresar)
	%BtnEnviar.pressed.connect(_on_enviar)
	%Texto.text_submitted.connect(func(_t): _on_enviar())
	%BtnVolverLista.pressed.connect(mostrar_lista)
	%BtnIniciar.pressed.connect(Global.ir_a.bind("login"))

	if Global.usuario.is_empty():
		%Titulo.text = "Ayuda"
		%Subtitulo.text = "Inicia sesión para escribirle a tu profesor."
		%Lista.get_parent().visible = false
		%Chat.visible = false
		return
	%BtnIniciar.visible = false

	if Global.es_maestro():
		%Titulo.text = "Mensajes de alumnos"
		%Subtitulo.text = "Las preguntas que te mandan tus alumnos."
		mostrar_lista()
	else:
		%Titulo.text = "Ayuda"
		%Subtitulo.text = "Escríbele a tu profesor. Dile en qué paso vas y qué no te sale."
		llenar_proyectos()
		abrir_chat(Global.usuario["correo"])

#Lista de alumnos esto solo lo ve el maestro
func mostrar_lista() -> void:
	chat_abierto = ""
	%Chat.visible = false
	%Lista.get_parent().visible = true
	for hijo in %Lista.get_children():
		hijo.queue_free()
	%ListaVacia.visible = Global.conversaciones.is_empty()
	for correo in Global.conversaciones:
		var conv: Dictionary = Global.conversaciones[correo]
		var mensajes: Array = conv.get("mensajes", [])
		var ultimo: Dictionary = mensajes.back() if not mensajes.is_empty() else {}
		var nuevos := Global.sin_leer(correo)
		var boton := Button.new()
		boton.theme_type_variation = "BotonSecundario"
		boton.alignment = HORIZONTAL_ALIGNMENT_LEFT
		boton.custom_minimum_size.y = 110
		boton.clip_text = true
		boton.text = "%s%s%s\n%s: %s" % [
			conv.get("nombre", correo),
			("  ·  " + conv["equipo"]) if conv.get("equipo", "") != "" else "",
			("   (%d nuevo%s)" % [nuevos, "s" if nuevos > 1 else ""]) if nuevos > 0 else "",
			ultimo.get("proyecto", ""),
			ultimo.get("texto", ""),
		]
		boton.pressed.connect(abrir_chat.bind(correo))
		%Lista.add_child(boton)


func abrir_chat(correo_alumno: String) -> void:
	chat_abierto = correo_alumno
	%Lista.get_parent().visible = false
	%ListaVacia.visible = false
	%Chat.visible = true
	var es_maestro := Global.es_maestro()
	%BtnVolverLista.visible = es_maestro
	%FilaProyecto.visible = not es_maestro
	%ChatCon.text = Global.conversaciones.get(correo_alumno, {}).get("nombre", "") if es_maestro else "Tu profesor"
	Global.marcar_leidos(correo_alumno)
	pintar_mensajes()

func pintar_mensajes() -> void:
	for hijo in %Mensajes.get_children():
		hijo.queue_free()
	var mensajes: Array = Global.conversaciones.get(chat_abierto, {}).get("mensajes", [])
	%ChatVacio.visible = mensajes.is_empty()
	var yo := "maestro" if Global.es_maestro() else "alumno"
	for m in mensajes:
		%Mensajes.add_child(crear_burbuja(m, m["de"] == yo))
	await get_tree().process_frame #espera un frame a que se acomoden los mensajes y ya baja el scroll. lo del await aprendi el concepto con la documentacion y ayuda de la IA
	%ScrollMensajes.scroll_vertical = int(%ScrollMensajes.get_v_scroll_bar().max_value)

#Las burbujas las tuyas salen a la derecha en azul y las del otro a la izquierda. lo puse tipo whats pq asi se entiende mas rapido
func crear_burbuja(m: Dictionary, mia: bool) -> Control:
	var burbuja = BURBUJA.instantiate()
	burbuja.add_theme_constant_override("margin_left" if mia else "margin_right", 110)
	burbuja.get_node("%Panel").theme_type_variation = "BurbujaMia" if mia else "BurbujaOtro"
	var encabezado: Label = burbuja.get_node("%Encabezado")
	var hora: String = m.get("fecha", "").substr(11, 5)
	encabezado.text = "%s  ·  %s  ·  %s" % ["Tú" if mia else m.get("autor", ""), m.get("proyecto", ""), hora]
	if not mia:
		encabezado.theme_type_variation = "TextoSuave"
	burbuja.get_node("%Texto").text = m.get("texto", "")
	return burbuja


func llenar_proyectos() -> void:
	%Proyecto.clear()
	%Proyecto.add_item("General")
	for id in Global.ids_kits():
		%Proyecto.add_item(Global.datos_kit(id)["nombre"])
	#Si llegas desde el instructivo ya te deja selecionado ese proyecto
	if Global.ayuda_desde == "instructivo" and Global.kit_actual != "":
		%Proyecto.select(Global.ids_kits().find(Global.kit_actual) + 1)

func proyecto_elegido() -> String:
	if Global.es_maestro():
		#Hice que el maestro conteste sobre el proyecto del ultimo mensaje
		var mensajes: Array = Global.conversaciones.get(chat_abierto, {}).get("mensajes", [])
		return mensajes.back().get("proyecto", "General") if not mensajes.is_empty() else "General"
	return %Proyecto.get_item_text(%Proyecto.selected)

func _on_enviar() -> void:
	var texto: String = %Texto.text.strip_edges()
	if texto == "" or chat_abierto == "":
		return
	Global.enviar_mensaje(chat_abierto, texto, proyecto_elegido())
	%Texto.text = ""
	pintar_mensajes()


func _on_regresar() -> void:
	if Global.es_maestro() and chat_abierto != "":
		mostrar_lista()
		return
	Global.ir_a("instructivo" if Global.ayuda_desde == "instructivo" else "menu")
