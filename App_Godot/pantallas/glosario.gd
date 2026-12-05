extends Control
#Glosario son tarjetas con la imagen el nombre y que es cada componente
#Si tocas la imagen te abre el componente en 3D para girarlo. eso lo hace el PopupModelo
#Los terminos estan en datos/glosario.gd
#Version 3: la tarjeta ya es una escena tarjeta_glosario.tscn  ahi esta la imagen el boton con la inicial y los textos

const Glosario = preload("res://datos/glosario.gd")
const TARJETA = preload("res://pantallas/tarjeta_glosario.tscn")

var terminos: Array = []

func _ready() -> void:
	%BtnRegresar.pressed.connect(Global.ir_a.bind("menu"))
	%Buscar.text_changed.connect(func(_t): pintar())
	terminos = Glosario.TERMINOS.duplicate()
	terminos.sort_custom(func(a, b): return String(a["nombre"]).naturalnocasecmp_to(b["nombre"]) < 0)
	pintar()


func pintar() -> void:
	for hijo in %Lista.get_children():
		hijo.queue_free()
	var busqueda: String = %Buscar.text.strip_edges().to_lower()
	var cuantos := 0
	for t in terminos:
		var texto := (String(t["nombre"]) + " " + String(t["descripcion"]) + " " + String(t["kit"])).to_lower()
		if busqueda != "" and not texto.contains(busqueda):
			continue
		%Lista.add_child(crear_tarjeta(t))
		cuantos += 1
	%Conteo.text = "%d término%s" % [cuantos, "" if cuantos == 1 else "s"]

func crear_tarjeta(t: Dictionary) -> Control:
	var tarjeta = TARJETA.instantiate()
	var imagen: TextureButton = tarjeta.get_node("%Imagen")
	var inicial: Button = tarjeta.get_node("%Inicial")
	var ruta: String = t.get("imagen", "")
	if ruta != "" and ResourceLoader.exists(ruta):
		imagen.texture_normal = load(ruta)
		inicial.visible = false
	else:
		#Si todavia no hay foto le meti un boton con la inicial nomas
		imagen.visible = false
		inicial.text = String(t["nombre"]).substr(0, 1)
	imagen.pressed.connect(func(): PopupModelo.mostrar(self, t))
	inicial.pressed.connect(func(): PopupModelo.mostrar(self, t))

	tarjeta.get_node("%Nombre").text = t["nombre"]
	tarjeta.get_node("%Kit").text = t["kit"]
	tarjeta.get_node("%Descripcion").text = t["descripcion"]
	return tarjeta
