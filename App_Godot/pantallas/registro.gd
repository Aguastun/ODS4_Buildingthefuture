extends Control
#Registro aqui se crea la cuenta y ya luego se entra con correo y contraseña
#Lo que revisa si los campos estan llenos la licencia y si el correo esta repetido lo meti en Global.registrar_usuario
#Ejemplo (Hecho por IA): func registrar_usuario(datos: Dictionary, contrasena: String) -> String  regresa "" si todo bien o el texto del error
#El usuario escoge si es estudiante o maestro pero la licencia tiene que ser la de ese rol

func _ready() -> void:
	%Error.text = ""
	%BtnRegistrar.pressed.connect(_on_registrar)
	%Contrasena.text_submitted.connect(func(_texto): _on_registrar()) #para que con enter tambien se registre
	%BtnIrLogin.pressed.connect(Global.ir_a.bind("login"))
	%BtnRegresar.pressed.connect(Global.ir_a.bind("menu"))
	%BtnMaestro.toggled.connect(func(_activo): actualizar_textos())
	actualizar_textos()

func rol_elegido() -> String:
	return "maestro" if %BtnMaestro.button_pressed else "estudiante"


#Si es maestro le cambie el nombre a algunos campos
func actualizar_textos() -> void:
	if rol_elegido() == "maestro":
		%LblMatricula.text = "No. de empleado:"
		%Matricula.placeholder_text = "Ej. M0012345"
		%LblEquipo.text = "Grupo(s):"
		%Equipo.placeholder_text = "Ej. 3° A"
	else:
		%LblMatricula.text = "Matrícula (ID):"
		%Matricula.placeholder_text = "Ej. A0012345"
		%LblEquipo.text = "Equipo:"
		%Equipo.placeholder_text = "Nombre de tu equipo"

func _on_registrar() -> void:
	var datos := {
		"nombre": %Nombre.text.strip_edges(),
		"edad": %Edad.text.strip_edges(),
		"matricula": %Matricula.text.strip_edges(),
		"correo": %Correo.text.strip_edges().to_lower(),
		"equipo": %Equipo.text.strip_edges(),
		"licencia": %Licencia.text.strip_edges().to_upper(),
		"rol": rol_elegido(),
	}
	var error := Global.registrar_usuario(datos, %Contrasena.text)
	if error != "":
		%Error.text = error
		return
	Global.correo_recien = datos["correo"]
	Global.ir_a("login")
