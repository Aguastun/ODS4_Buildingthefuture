extends "res://kits/kit_placeholder.gd"
# BRAZO ROBOT: armado paso a paso con las piezas reales de SolidWorks (modelos/brazo/),
# siguiendo el orden del video de ensamble. Los servomotores aún no tienen modelo:
# usan una forma de respaldo del tamaño de un servo SG90.

#AVISO DE IA: Nuevamente, an el tema de las anaimacions, nos apoyamos de la IA, mandandole las piezas individuales cargadas en blender
#Y las instrucciones de armado con sus textos y un video de ejemplo
#Esto aplica para todas las animaciones, por eso la falta de comentarios extras mios aparte de los del tutor, a diferencia de los codigos que NO son de animaciones
#Esto fue con el fin de agilizar la animacion ya que no es un tema del curso y consideramos correcto apoyarnos de la IA para animar, puesto que los archivosm, diseños, pasos y modo de ensamblaje son de nostors, la IA nos ayudo a traerlo a la realidad mediante la animacion.
#La animacion ya estaba hecha a mano en solid, pero hubieron problemas al pasarlo a godot, por eso nos apoyamos de la IA para recrear la animacion de solid, a blender y pasarlo a godot.
# posiciones en mm con el ENSAMBLE de SolidWorks que se ajustan.
# x = izquierda/derecha, y = arriba, z = hacia el frente.  "giro" en grados.

const M := "res://modelos/brazo/"
const AZUL_SERVO := "#1f3b8f"


func _init() -> void:
	segundos_por_paso = 3.0


func definir_pasos() -> Array:
	return [
		{"texto": "Coloca el servo de la base: es el que hace girar todo el brazo.", "camara": [20, -35, 5.0]},
		{"texto": "Pon encima la placa base del servo.", "camara": [35, -35, 5.0]},
		{"texto": "Atornilla las 2 placas laterales que forman la caja del hombro.", "camara": [20, -50, 5.0]},
		{"texto": "Mete el servo del hombro entre las placas laterales.", "camara": [20, -60, 4.5]},
		{"texto": "Monta las 2 placas largas: son el brazo.", "camara": [10, -40, 5.5]},
		{"texto": "Coloca el servo del codo y sus 2 placas de soporte.", "camara": [10, -40, 5.0]},
		{"texto": "Arriba, pon la placa de la pinza y su servo.", "camara": [30, -40, 5.0]},
		{"texto": "Termina con los 2 dedos de la pinza.", "camara": [30, -55, 5.0]},
		{"texto": "Conecta los 4 servos al Arduino, con ayuda de tu profesor.", "camara": [15, -35, 5.5],
			"resaltar": ["ServoBase", "ServoHombro", "ServoCodo", "ServoPinza"]},
	]


func definir_piezas() -> Array:
	return [
		# Paso 1
		{"nombre": "ServoBase", "forma": "caja", "tam": Vector3(23, 23, 12.5), "color": AZUL_SERVO,
			"final": Vector3(0, 11.5, 0), "viene": Vector3(0, -90, 0), "paso": 0},
		# Paso 2
		{"nombre": "PlacaBase", "modelo": M + "pieza1_servobase.glb", "giro": Vector3(-90, 0, 0),
			"forma": "caja", "tam": Vector3(50.8, 3, 31.7), "color": "#9aa0a6",
			"final": Vector3(0, 25, 0), "viene": Vector3(0, 90, 0), "paso": 1},
		# Paso 3
		{"nombre": "LateralIzq", "modelo": M + "pieza3.glb", "giro": Vector3(0, 90, 0),
			"forma": "caja", "tam": Vector3(3, 39.3, 41.7), "color": "#9aa0a6",
			"final": Vector3(-17, 46, 0), "viene": Vector3(-90, 0, 0), "paso": 2},
		{"nombre": "LateralDer", "modelo": M + "pieza3.2.glb", "giro": Vector3(0, 90, 0),
			"forma": "caja", "tam": Vector3(3, 39.3, 41.7), "color": "#9aa0a6",
			"final": Vector3(17, 46, 0), "viene": Vector3(90, 0, 0), "paso": 2},
		# Paso 4
		{"nombre": "ServoHombro", "forma": "caja", "tam": Vector3(23, 12.5, 23), "color": AZUL_SERVO,
			"final": Vector3(0, 46, 0), "viene": Vector3(0, 0, 90), "paso": 3},
		# Paso 5
		{"nombre": "BrazoIzq", "modelo": M + "pieza2.glb", "giro": Vector3(0, 90, 90),
			"forma": "caja", "tam": Vector3(3, 90, 15), "color": "#9aa0a6",
			"final": Vector3(-21, 100, 0), "viene": Vector3(-90, 40, 0), "paso": 4},
		{"nombre": "BrazoDer", "modelo": M + "pieza2.glb", "giro": Vector3(0, 90, 90),
			"forma": "caja", "tam": Vector3(3, 90, 15), "color": "#9aa0a6",
			"final": Vector3(21, 100, 0), "viene": Vector3(90, 40, 0), "paso": 4},
		# Paso 6
		{"nombre": "ServoCodo", "forma": "caja", "tam": Vector3(23, 12.5, 23), "color": AZUL_SERVO,
			"final": Vector3(0, 140, 0), "viene": Vector3(0, 0, 90), "paso": 5},
		{"nombre": "SoporteCodoIzq", "modelo": M + "pieza4.glb", "giro": Vector3(0, 90, 0),
			"forma": "caja", "tam": Vector3(3, 31.8, 28.6), "color": "#9aa0a6",
			"final": Vector3(-17, 140, 0), "viene": Vector3(-80, 0, 0), "paso": 5},
		{"nombre": "SoporteCodoDer", "modelo": M + "pieza4.2.glb", "giro": Vector3(0, 90, 0),
			"forma": "caja", "tam": Vector3(3, 31.8, 28.6), "color": "#9aa0a6",
			"final": Vector3(17, 140, 0), "viene": Vector3(80, 0, 0), "paso": 5},
		# Paso 7
		{"nombre": "PlacaPinza", "modelo": M + "pieza6.glb", "giro": Vector3(-90, 0, 0),
			"forma": "caja", "tam": Vector3(47.5, 3, 25.4), "color": "#9aa0a6",
			"final": Vector3(-8, 158, 0), "viene": Vector3(0, 80, 0), "paso": 6},
		{"nombre": "ServoPinza", "forma": "caja", "tam": Vector3(23, 12.5, 12.5), "color": AZUL_SERVO,
			"final": Vector3(-10, 166, 0), "viene": Vector3(0, 80, 0), "paso": 6},
		# Paso 8
		{"nombre": "DedoIzq", "modelo": M + "pieza7.glb", "giro": Vector3(-90, 0, 0),
			"forma": "caja", "tam": Vector3(59.6, 3, 15.6), "color": "#9aa0a6",
			"final": Vector3(-45, 174, -8), "viene": Vector3(-70, 0, -40), "paso": 7},
		{"nombre": "DedoDer", "modelo": M + "pieza7.2.glb", "giro": Vector3(-90, 0, 0),
			"forma": "caja", "tam": Vector3(59.6, 3, 15.6), "color": "#9aa0a6",
			"final": Vector3(-45, 174, 8), "viene": Vector3(-70, 0, 40), "paso": 7},
	]
