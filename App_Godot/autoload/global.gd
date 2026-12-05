extends Node
#Aviso de apoyo de IA:
#Para todo lo de guardar datos tipo login y demas me apoye de la IA
#Normalmente yo no estoy acostumbrado a hacer estos tipos de cosas
#Puesto que para juegos (que es como uso yo godot) usas otras funciones de guardado que tienen el progreso en un json o en carpetas locales y privada/publicas
#Pero todo lo que viene siendo temas de registro y ver si es alumno o maestro, no lo conocia
#Por ende, ,me apoye de la IA para ir armando estas funciones y este documento
#Los comentarios son de la IA que me fueron guiando para ir paso a paso entendiendo como se guardan y cargan los datos
#Al igual que de esa manera puede hacerle algunos ajustes, de todas maneras aun con los ajustes que le puse, considero que cuenta como uso de IA que debe de ser declarado.
#A continuacion la explicacion que me dio de lo que deberai de ahnra ir en global (referencte a datos):

# GLOBAL: lo que todas las pantallas necesitan compartir.
#   - Navegación entre pantallas: Global.ir_a("proyectos")
#   - Qué kit se eligió: Global.kit_actual
#   - Progreso de cada kit (se guarda en el teléfono, sin internet)
#   - Cuentas: registro e inicio de sesión (también locales, sin internet)

const Datos = preload("res://datos/kits.gd")

# Nombre corto -> archivo de la escena. Para agregar una ventana, se agrega aquí.
const PANTALLAS := {
	"menu": "res://pantallas/menu_principal.tscn",
	"registro": "res://pantallas/registro.tscn",
	"login": "res://pantallas/login.tscn",
	"mision": "res://pantallas/mision_vision.tscn",
	"proyectos": "res://pantallas/proyectos.tscn",
	"instructivo": "res://pantallas/instructivo.tscn",
	"codigo": "res://pantallas/codigo.tscn",
	"ayuda": "res://pantallas/ayuda.tscn",
	"glosario": "res://pantallas/glosario.tscn",
}
#Esto si lo sabia yo, asi sabe godot donde guardar tus json de progreso
const RUTA_PROGRESO := "user://progreso.json"
const RUTA_USUARIOS := "user://usuarios.json"
const RUTA_MENSAJES := "user://mensajes.json"

# Licencias escolares válidas -> qué tipo de cuenta crean. La licencia decide el rol,
# así un alumno no puede registrarse como maestro.
# UPDATE cambiar por las reales (o validarlas en línea más adelante).
const LICENCIAS := {
	"BTF-DEMO-2026": "estudiante",
	"BTF-MAESTRO-2026": "maestro",
}

# Cuentas de prueba.
#Las declare asi siempre aunque borre todo van a estar estas, para hacer pruebas y no tener que hacer un registro cada vez
#Asi se peude solamente hacer un login y ya esta, puesto que se crean siempre
const CUENTAS_DEMO := [
	{"nombre": "Alumno Demo", "edad": "14", "matricula": "A0000001", "correo": "alumno@demo.mx",
		"equipo": "Equipo Demo", "licencia": "BTF-DEMO-2026", "rol": "estudiante"},
	{"nombre": "Maestra Demo", "edad": "35", "matricula": "M0000001", "correo": "maestro@demo.mx",
		"equipo": "3° A", "licencia": "BTF-MAESTRO-2026", "rol": "maestro"},
]
const CONTRASENA_DEMO := "demo123"

var pantalla_actual := "menu"
var kit_actual := ""
#Apoyo de IA: Este concepto para guardar progreso en una barra nunca lo habia usado, de la misma forma que delcare que me apoye de la IA para aprender lo del login, declaro que me apoye de la IA para poder aprender y emplear este concepto:

# Ejemplo: {"minisumo": {"visto": 6.0, "ultima": 4.5, "total": 8.0}}
#   visto  = lo más lejos que ha llegado (para el porcentaje)
#   ultima = dónde se quedó (para "Continuar")
var progreso := {}

# Cuentas guardadas: {"correo": {nombre, edad, matricula, correo, equipo, licencia, rol, sal, hash}}
# La contraseña NUNCA se guarda: solo su hash (una "huella" que no se puede revertir).
var usuarios := {}
var usuario := {}          # el que inició sesión ({} = nadie). usuario["rol"] = "estudiante" o "maestro"
var correo_recien := ""    # para rellenar el log in justo después de registrarse

# AYUDA: chats alumno <-> profesor. Se guardan en el dispositivo (ver nota en pantallas/ayuda.gd).
# {"correo_alumno": {"nombre", "equipo", "mensajes": [{de, autor, texto, proyecto, fecha, leido}]}}
var conversaciones := {}
var ayuda_desde := "menu"   # a dónde regresa la pantalla de Ayuda ("menu" o "instructivo")


func _ready() -> void:
	get_tree().quit_on_go_back = false #Esto es para android, sale en la documentacion que es para salir en android
	progreso = cargar_json(RUTA_PROGRESO) #Para cargar el progreso , usuarios y chats
	usuarios = cargar_json(RUTA_USUARIOS)
	conversaciones = cargar_json(RUTA_MENSAJES)
	for cuenta in CUENTAS_DEMO:
		if not usuarios.has(cuenta["correo"]):#Esto es para lo que habia dicho antes, el sistema para siempre generar cuentas demo
			registrar_usuario(cuenta.duplicate(), CONTRASENA_DEMO)

  # Sistema de navegación
func ir_a(nombre: String) -> void:
	if not PANTALLAS.has(nombre):
		push_error("No existe la pantalla: " + nombre)
		return #ES com un error handler la idea me la dio la IA, para evitar errores, ya luego puse un placeholder para ventanas en cosntruccion, pero decidi mantener este codigo
	pantalla_actual = nombre
	get_tree().change_scene_to_file(PANTALLAS[nombre]) #Y ya si si hay una pantalla con ese nombre, pues que se vaya para alla

func _notification(what: int) -> void: #Este funcion fue propuesta con la IA
	# Botón "atrás" de Android
	if what == NOTIFICATION_WM_GO_BACK_REQUEST: #Para notificaciones (solo en android porque godot tiene soporte de funciones manuales para android)
		if pantalla_actual == "menu":
			get_tree().quit()
		elif pantalla_actual == "instructivo":
			ir_a("proyectos")
		elif pantalla_actual == "codigo":
			ir_a("instructivo")
		elif pantalla_actual == "ayuda" and ayuda_desde == "instructivo":
			ir_a("instructivo")
		else:
			ir_a("menu")
#Estas dos funciones para las ids y los datos gueron propuestas por la IA, apra facilitar obtener ciertos datos que se usan en toda la app, que de hecho para eso es global, para cosas que toda la app usa, como un main
func ids_kits() -> Array:
	return Datos.ORDEN
	
func datos_kit(id: String) -> Dictionary:
	return Datos.KITS.get(id, {})


#  Estas 4 funciones fueron hechas con la IA como tutor, la IA me decia que deberai de poner y el porque y yo lo escribia
#Dejo la formula que me puso para la funcion de progreso para ejemplificar como me iba enseñando la IA
#Dicha metodologia la use en todas las secciones de apoyo con IA y dejare todos los comentarios que peuda que ejemplifiquen como utilize la IA:

# FORMULA: progreso[id] = {"paso": dónde se quedó, "max": el paso más lejano que vio, "total": cuántos pasos hay}
func porcentaje(id: String) -> int:
	var p: Dictionary = progreso.get(id, {})
	var total := int(p.get("total", 0))
	if total <= 0 or not p.has("max"):
		return 0
	return clampi(int(round(100.0 * (int(p["max"]) + 1) / total)), 0, 100)

func paso_guardado(id: String) -> int:
	return int(progreso.get(id, {}).get("paso", 0))

func guardar_paso(id: String, paso: int, total: int) -> void:
	var antes := int(progreso.get(id, {}).get("max", -1))
	progreso[id] = {"paso": paso, "max": maxi(antes, paso), "total": total}
	guardar_progreso()

func guardar_progreso() -> void:
	guardar_json(RUTA_PROGRESO, progreso)


# Esta parte es para las cuentas, como habia dicho al incio, con esto me apoye de la IA ya que no sabia como manejar todo el tema de guardado y obtencion de datos referentes a cuentas y logins:
# Regresa "" si todo salió bien, o el mensaje de error para mostrarlo.
func registrar_usuario(datos: Dictionary, contrasena: String) -> String:
	for campo in ["nombre", "edad", "matricula", "correo", "equipo", "licencia"]:
		if str(datos.get(campo, "")) == "":
			return "Llena todos los campos."
	var texto_edad: String = datos["edad"]
	if not texto_edad.is_valid_int() or texto_edad.to_int() < 8 or texto_edad.to_int() > 99:
		return "Escribe tu edad con número."
	var correo: String = datos["correo"]
	if not correo.contains("@") or not correo.get_slice("@", 1).contains("."):
		return "Escribe un correo válido."
	if contrasena.length() < 6:
		return "La contraseña debe tener al menos 6 caracteres."
	if not LICENCIAS.has(datos["licencia"]):
		return "La licencia escolar no es válida."
	if LICENCIAS[datos["licencia"]] != datos.get("rol", "estudiante"):
		return "Esa licencia es para cuentas de %s." % LICENCIAS[datos["licencia"]]
	if usuarios.has(correo):
		return "Ese correo ya está registrado."

	var nuevo := datos.duplicate()
	nuevo["edad"] = texto_edad.to_int()
	nuevo["sal"] = Crypto.new().generate_random_bytes(16).hex_encode()
	nuevo["hash"] = (nuevo["sal"] + contrasena).sha256_text()
	usuarios[correo] = nuevo
	guardar_json(RUTA_USUARIOS, usuarios)
	return ""


func iniciar_sesion(correo: String, contrasena: String) -> bool:
	correo = correo.strip_edges().to_lower()
	if not usuarios.has(correo):
		return false
	var cuenta: Dictionary = usuarios[correo]
	if (cuenta["sal"] + contrasena).sha256_text() != cuenta["hash"]:
		return false
	usuario = cuenta
	return true


func es_maestro() -> bool:
	return usuario.get("rol", "") == "maestro"


# Para los mensajes, igual entre en cosas que no sabia de manejo de cuentas
#Nuevamente me apoye de la IA para definir el esqueleto de dichas funciones yo solamente llenaba lo uqe necesitaba y los nombres de cada cosa
#De tal manera no me enredaba con sintazxis pero si tengo una idea completa al 100% de como funciona la app sus funciones de guardado y porque y como funcionan
func enviar_mensaje(correo_alumno: String, texto: String, proyecto: String) -> void:
	var conv: Dictionary = conversaciones.get(correo_alumno, {})
	if conv.is_empty():
		var alumno: Dictionary = usuarios.get(correo_alumno, {})
		conv = {"nombre": alumno.get("nombre", correo_alumno), "equipo": alumno.get("equipo", ""), "mensajes": []}
	conv["mensajes"].append({
		"de": "maestro" if es_maestro() else "alumno",
		"autor": usuario.get("nombre", ""),
		"texto": texto,
		"proyecto": proyecto,
		"fecha": Time.get_datetime_string_from_system(false, true),
		"leido": false,
	})
	conversaciones[correo_alumno] = conv
	guardar_json(RUTA_MENSAJES, conversaciones)


# Marca como leídos los mensajes que escribió el OTRO (el lector es el usuario actual)
func marcar_leidos(correo_alumno: String) -> void:
	var yo := "maestro" if es_maestro() else "alumno"
	for m in conversaciones.get(correo_alumno, {}).get("mensajes", []):
		if m["de"] != yo:
			m["leido"] = true
	guardar_json(RUTA_MENSAJES, conversaciones)


func sin_leer(correo_alumno: String) -> int:
	var yo := "maestro" if es_maestro() else "alumno"
	var n := 0
	for m in conversaciones.get(correo_alumno, {}).get("mensajes", []):
		if m["de"] != yo and not m["leido"]:
			n += 1
	return n


# Para el botón del menú: el maestro ve los de todos sus alumnos; el alumno, los suyos
func total_sin_leer() -> int:
	if usuario.is_empty():
		return 0
	if not es_maestro():
		return sin_leer(usuario["correo"])
	var n := 0
	for correo in conversaciones:
		n += sin_leer(correo)
	return n


# Archivos JSON (en user://, la carpeta privada de la app en el teléfono)
#No sabia que guardar y cargan en JSON tambine fucnionaba para el telefono, dicha adaptacion para las dos plataformas (PC y telefono) fue platicada con la IA para definir como hacerlo de la manera mas eficiente
func guardar_json(ruta: String, datos: Dictionary) -> void:
	var archivo := FileAccess.open(ruta, FileAccess.WRITE)
	if archivo:
		archivo.store_string(JSON.stringify(datos))
		
func cargar_json(ruta: String) -> Dictionary:
	if not FileAccess.file_exists(ruta):
		return {}
	var archivo := FileAccess.open(ruta, FileAccess.READ)
	if archivo == null:
		return {}
	var leido = JSON.parse_string(archivo.get_as_text())
	return leido if leido is Dictionary else {}
