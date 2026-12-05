class_name PopupMateriales
extends Control
#Popup con los materiales del kit lo hice para que se abra desde cualquier pantalla con PopupMateriales.mostrar mandandole la pantalla y el id del kit
#Ejemplo (Hecho por IA): static func mostrar(padre: Node, id: String) -> se usa como PopupMateriales.mostrar(self, "minisumo")
#Se cierra con el boton o picando afuera del cuadro
#Version 3: el fondo el cuadro y el boton de cerrar ya estan como nodos en popup_materiales.tscn  aqui nomas se llenan los datos

static func mostrar(padre: Node, id: String) -> void:
	var popup = load("res://ui/popup_materiales.tscn").instantiate()
	padre.add_child(popup)
	popup.construir(id)

func construir(id: String) -> void:
	var datos: Dictionary = Global.datos_kit(id)
	%Nombre.text = datos.get("nombre", "")
	for material in datos.get("materiales", []):
		var renglon := Label.new()
		renglon.text = "•  %s  (x%d)" % [material["nombre"], material["cantidad"]]
		renglon.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		%Lista.add_child(renglon)


func _on_sombra_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		queue_free()
