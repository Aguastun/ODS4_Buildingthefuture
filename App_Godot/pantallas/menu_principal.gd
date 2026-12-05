extends Control
#Menu principal  el logo el titulo los 5 botones y salir
#Cada boton solo le dice a Global a que pantalla ir

func _ready() -> void:
	if not Global.usuario.is_empty(): #si ya inicio sesion
		var tipo := " (maestro)" if Global.es_maestro() else ""
		%Indicacion.text = "Hola, %s%s. Elige una opción para comenzar" % [Global.usuario["nombre"], tipo]
	%BtnRegistro.pressed.connect(Global.ir_a.bind("registro"))
	%BtnMision.pressed.connect(Global.ir_a.bind("mision"))
	%BtnProyectos.pressed.connect(Global.ir_a.bind("proyectos"))
	%BtnIA.pressed.connect(_on_ayuda)
	#Al alumno le sale Ayuda y al maestro Mensajes de alumnos con cuantos mensajes nuevos tiene. esto lo cambiamos cuando quitamos lo de apoyo con IA
	%BtnIA.text = "Mensajes de alumnos" if Global.es_maestro() else "Ayuda"
	var nuevos := Global.total_sin_leer()
	if nuevos > 0:
		%BtnIA.text += "  (%d)" % nuevos
	%BtnGlosario.pressed.connect(Global.ir_a.bind("glosario"))
	%BtnSalir.pressed.connect(_on_salir)
	%BtnSalir.visible = OS.get_name() != "iOS" #en iPhone no sale pq Apple no deja que las apps se cierren solas


func _on_salir() -> void:
	get_tree().quit()

func _on_ayuda() -> void:
	Global.ayuda_desde = "menu"
	Global.ir_a("ayuda")
