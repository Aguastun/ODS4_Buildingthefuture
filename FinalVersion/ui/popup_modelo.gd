class_name PopupModelo
extends Control
#Popup que enseña un componente en 3D  usa el mismo visor que el instructivo osea girar zoom con dos dedos y centrar
#Se abre con PopupModelo.mostrar mandandole el termino que es uno de los diccionarios de glosario.gd
#Ejemplo (Hecho por IA): static func mostrar(padre: Node, termino: Dictionary) -> PopupModelo.mostrar(self, {"nombre": "Sensor", "modelo": "res://modelos/sensor.glb"})
#Si existe el .glb sale el modelo de Solid si no sale una figura sencilla del color del componente
#Version 3: el cuadro el SubViewport con el visor y los botones de centrar y cerrar ya estan en popup_modelo.tscn como nodos  el boton de centrar lo conecte directo al visor desde la escena

const TAMANO := 2.2 #tamaño al que ajusto el modelo pq los de solid vienen en metros

static func mostrar(padre: Node, termino: Dictionary) -> void:
	var popup = load("res://ui/popup_modelo.tscn").instantiate()
	padre.add_child(popup)
	popup.construir(termino)

func construir(termino: Dictionary) -> void:
	%Titulo.text = termino.get("nombre", "")
	var modelo := cargar_modelo(termino)
	%Visor.cargar_kit(modelo)
	ajustar_tamano(modelo)
	if es_modelo_real(termino):
		%Ayuda.text = "Arrastra para girarlo · pellizca para acercar"
	else:
		%Ayuda.text = "Arrastra para girarlo · (modelo 3D real: próximamente)"


static func es_modelo_real(termino: Dictionary) -> bool:
	var ruta: String = termino.get("modelo", "")
	return ruta != "" and ResourceLoader.exists(ruta)

func cargar_modelo(termino: Dictionary) -> Node3D:
	if es_modelo_real(termino):
		var escena = load(termino["modelo"])
		if escena is PackedScene:
			var nodo = escena.instantiate()
			if nodo is Node3D:
				#Los .glb de Solid traen su propia camara asi que la quito para que use la del visor
				for camara in nodo.find_children("*", "Camera3D", true, false):
					camara.queue_free()
				return nodo
	return crear_forma(termino.get("forma", {}))

#Figura de respaldo tipo caja o cilindro con el color del componente
func crear_forma(forma: Dictionary) -> Node3D:
	var raiz := Node3D.new()
	var malla := MeshInstance3D.new()
	if forma.get("forma", "caja") == "cilindro":
		var cilindro := CylinderMesh.new()
		cilindro.top_radius = forma.get("radio", 0.5)
		cilindro.bottom_radius = forma.get("radio", 0.5)
		cilindro.height = forma.get("alto", 1.0)
		malla.mesh = cilindro
	else:
		var caja := BoxMesh.new()
		caja.size = forma.get("tam", Vector3.ONE)
		malla.mesh = caja
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(forma.get("color", "#888888"))
	malla.material_override = material
	raiz.add_child(malla)
	return raiz


#Esto escala y centra el modelo para que mida lo de TAMANO venga en metros o milimetros
#Aviso de IA: lo de AABB y affine_inverse lo aprendi de la documentacion y con la IA que me ayudo en como se puede usar en la app
#Ejemplo (Hecho por IA): func ajustar_tamano(modelo: Node3D) -> ajustar_tamano(modelo)  con TAMANO = 2.2 un modelo de 500 mm queda de 2.2 unidades
func ajustar_tamano(modelo: Node3D) -> void:
	var inversa: Transform3D = modelo.global_transform.affine_inverse()
	var total := AABB()
	var primero := true
	for malla in modelo.find_children("*", "MeshInstance3D", true, false):
		var caja: AABB = (inversa * malla.global_transform) * malla.get_aabb()
		total = caja if primero else total.merge(caja)
		primero = false
	if primero:
		return
	var lado := maxf(total.size.x, maxf(total.size.y, total.size.z))
	if lado <= 0.0:
		return
	var escala := TAMANO / lado
	modelo.scale = Vector3.ONE * escala
	modelo.position = -total.get_center() * escala

func _on_sombra_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		queue_free()
