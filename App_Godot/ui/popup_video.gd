class_name PopupVideo
extends Control
#Popup que pone el video del ensamble en bucle. el render de Solid
#Se abre con PopupVideo.mostrar con la ruta y el titulo
#Ejemplo (Hecho por IA): static func mostrar(padre: Node, ruta: String, titulo: String) -> PopupVideo.mostrar(self, "res://videos/minisumo_ensamble.ogv", "Mini sumo")
#Godot solo acepta .ogv para pasar un mp4 a ogv uso esto. lo de ffmpeg aprendi el concepto con la documentacion y ayuda de la IA
#   ffmpeg -i video.mp4 -c:v libtheora -q:v 8 -an video.ogv
#Version 3: todo el cuadro esta en popup_video.tscn y lo de que se repita el video lo conecte en la señal finished del nodo Video

static func mostrar(padre: Node, ruta: String, titulo: String) -> void:
	var popup = load("res://ui/popup_video.tscn").instantiate()
	padre.add_child(popup)
	popup.construir(ruta, titulo)

func construir(ruta: String, titulo: String) -> void:
	%Etiqueta.text = "Ensamble: " + titulo
	if ResourceLoader.exists(ruta):
		%Video.stream = load(ruta)
	%Video.play()

func _on_sombra_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		queue_free()
