extends Control
#Mision vision y valores es solo de lectura y los textos estan en la escena. en los Label
#ACUERDATE, que los textos osea, las cosas que sean solamente de lectura, estan en escenas
#Aswi no mueves nada con codigo
#asi se cambian desde el inspector sin tocar codigo

# poner correo real
const CORREO := "A0057392@tec.mx"
const ASUNTO := "Pedido de kits" #Cambialo a el asunto que es la razon por la que van a mandar un correo

func _ready() -> void:
	%BtnCorreo.pressed.connect(_on_correo)
	%BtnRegresar.pressed.connect(Global.ir_a.bind("menu"))

# Abre la app de correo con OS teléfono/PC con la dirección y el asunto ya puestos
func _on_correo() -> void:
	OS.shell_open("mailto:%s?subject=%s" % [CORREO, ASUNTO.uri_encode()])
