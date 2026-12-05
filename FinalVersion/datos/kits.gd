extends RefCounted
# DATOS DE LOS KITS

#AVISO DE APOYO CON IA
#Aca si me apoye de la IA, para que me ayudara escribiendo toda la lsita de diccionarios
#Mantuve como comentarios lo que me puso en el chat, para 1, registrar el apoyo con IA
#Y 2, que se entienda que es todo esto y porque esta asi
#Porrque en godot hubiera podido ser poner nodos y cargarlos, pero asi puedes meter y quitar kits, para que en un futuro agregemos mas
#Tambien deje asi la estructura para guiarme por si llego a meter alguna otra cosa, ya se como meterlo, osea, si se que es y como se usa, solo que me ayudo con el formato y como ponerlo y ordenralro de una forma limpia, como un autocorrectos
#Es una lista de diccionarios

#Estructura propuesta (de la IA):

# agregar un robot = agregar un diccionario aquí, SIN tocar el código de las pantallas.
# Campos de cada kit:
#   nombre      texto que ve el alumno
#   imagen      imagen dentro del círculo del catálogo
#   escena      escena 3D del kit (.tscn o .glb). Debe tener un AnimationPlayer con el ensamble.
#   materiales  lista de {nombre, cantidad}
#   (los PASOS ya no van aquí: cada kit los define en su script, ej. kits/minisumo.gd)
#   video       (opcional) video .ogv del ensamble; aparece el botón "Video" en el instructivo
#   codigo      (opcional) script con el código del robot explicado; aparece el botón "Código"

# OJO: el minisumo ya tiene sus materiales reales. Los del brazo y el seguidor son DE EJEMPLO.

const ORDEN := ["brazo", "minisumo"]   # orden en el catálogo (como en el boceto)

const KITS := {
	"brazo": {
		"nombre": "Brazo robot",
		"imagen": "res://assets/kits/brazo.png",
		"escena": "res://kits/brazo.tscn",   # armado a ojo con las piezas reales
		"video": "res://videos/brazo_ensamble.ogv",   # render de SolidWorks
		# OJO: materiales típicos de un brazo con servos. POR CONFIRMAR con el equipo de diseño.
		"materiales": [
			{"nombre": "Servomotor (tipo SG90 / MG90S)", "cantidad": 4},
			{"nombre": "Placas y soportes del brazo", "cantidad": 1},
			{"nombre": "Base para servo", "cantidad": 1},
			{"nombre": "Pinza", "cantidad": 1},
			{"nombre": "Arduino Nano", "cantidad": 1},
			{"nombre": "Fuente o batería de 5 V", "cantidad": 1},
			{"nombre": "Tornillos", "cantidad": 1},
		],
	},
	"minisumo": {
		"nombre": "Mini sumo",
		"imagen": "res://assets/kits/minisumo.png",
		"escena": "res://kits/minisumo_v2.tscn",   # v2: posiciones del ensamble de SolidWorks
		# En esto del v2, fue porque, como habia mencionado, la IA me ayudo a hacer las animaciones
		#Usando los assets de solid que creamos pasandolos a blender, ante shabia hecho yo un preeliminar haciendolo a ojo
		#Pero, ya el v2, se referia a una version hecha milimetricamente usando las posiciones exactas con solid
		"video": "res://videos/minisumo_ensamble.ogv",   # render de SolidWorks (Max)
		"codigo": "res://datos/codigo_minisumo.gd",
		"materiales": [
			{"nombre": "Base de PLA (impresa en 3D)", "cantidad": 1},
			{"nombre": "Placa de acero", "cantidad": 1},
			{"nombre": "Placa de aluminio", "cantidad": 1},
			{"nombre": "Motorreductor", "cantidad": 2},
			{"nombre": "Llanta de 26 mm (impresa en 3D)", "cantidad": 2},
			{"nombre": "Sensor de línea QTR-1A", "cantidad": 2},
			{"nombre": "Sensor de proximidad JS40F", "cantidad": 5},
			{"nombre": "Placa E-Robots para minisumo", "cantidad": 1},
			{"nombre": "Arduino Nano", "cantidad": 1},
			{"nombre": "Driver de motores TB6612", "cantidad": 1},
			{"nombre": "Módulo de arranque", "cantidad": 1},
			{"nombre": "Batería LiPo 3S 11.1 V 500 mAh", "cantidad": 1},
			{"nombre": "Tapa (impresa en 3D)", "cantidad": 1},
			{"nombre": "Cuchilla (katana)", "cantidad": 1},
			{"nombre": "Cables y tornillos", "cantidad": 1},
			{"nombre": "Estaño para soldar", "cantidad": 1},
		],
	}
	}
