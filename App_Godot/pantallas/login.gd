extends Control
#Login entras con tu correo escolar y contraseña
func _ready() -> void:
	%Error.text = ""
	if Global.correo_recien != "": #si viene de registrarse
		%Correo.text = Global.correo_recien
		%Error.text = "¡Cuenta creada! Ahora inicia sesión."
		%Error.theme_type_variation = "TextoAviso"
		Global.correo_recien = ""
	%BtnEntrar.pressed.connect(_on_entrar)
	%Contrasena.text_submitted.connect(func(_texto): _on_entrar())
	%BtnOlvide.pressed.connect(_on_olvide)
	%BtnIrRegistro.pressed.connect(Global.ir_a.bind("registro"))
	%BtnRegresar.pressed.connect(Global.ir_a.bind("menu"))


func _on_entrar() -> void:
	if Global.iniciar_sesion(%Correo.text, %Contrasena.text):
		Global.ir_a("menu")
	else:
		mostrar_error("Correo o contraseña incorrectos.")

#Apoyo de IA, para la parte de sin internet, dejo aca el mensaje que me puso como comentario y su solucion propuesta:
# Sin internet no se puede mandar un correo de recuperación: lo resuelve el profesor.
func _on_olvide() -> void:
	mostrar_error("Pídele a tu profesor que restablezca tu cuenta.")

func mostrar_error(texto: String) -> void:
	%Error.theme_type_variation = "TextoError"
	%Error.text = texto
