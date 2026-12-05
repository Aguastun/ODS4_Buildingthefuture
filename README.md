# Building The Future: prototipo en Godot

**Versión final:** la presentación y todo el código del proyecto están en la carpeta [`FinalVersion/`](FinalVersion). La app para Windows (`BuildingTheFuture.exe`) se descarga en [Releases](../../releases/latest).

Hecho para Godot 4.7 o más nuevo, con el renderer **Compatibility**, que es el que más teléfonos soporta.

## Declaracion de apoyo con IA:
Este proyecto fue hecho en parte con ayuda de tutoriales para algunso scripts  
al igual que con el apoyo de Claude, una IA generativa, no se si sea necesario declarar la version pero es el plan gratis  
La IA tuvo el rol de un tutor con el fin de guiarnos y ayudarnos manejando las funciones disponibles en godot  
Ya tenia yo experiencia usando godot, pero nunca para una app y no para cosas en 3D  
Donde mas ayudo fue en el formato de la lsita de diccionarios en kits.gd  
Y en guiarme en como poner y stupear todo para cambiar en un futuro cosas como los colores (haciendo cosas transparentes y asi)  

A continuacion pongo las respuestas que me dio para conceptos tecnicos que no sabia  
Exportar, lo de las cuentas, ejemplos, ventanas en processo (en esta verison no existen pero aun asi las declaro aqui)  
El resto de usos de apoyo con IA, estan en cada script individual  

Por ejemplo, me apoye de la IA en la parte del visor, para hacer que la luz funcionara, porque yo usaba godot en 2D y 3D si era nuevo para mi  

Me ayudo a meter las animacions par por paso (tambien esta comentado en la animacion del seguidor en linea)  
Pero me tome la tarea de revisar als animaciones y realizar ajustes, habian muhos bugs que tuve que cambiar y el proceso esta decalrado en sus respectivos archivos  
El comodo de los nodos y las escenas fue guiado con tutoriales en la parte de los nodos 3D  
Algunos acomodos fueron propuestos por la IA, y aunque no fueron usados, declaro que me base de algunos acomodos para que viera mas coherente las escenas  
Por ejemplo, yo iba a poner cada pieza de cada como como nodo, la IA, me ayudo a redecatar un diciconario para poder guardar todos los datos y que, al mover algo o agregar algo como una pieza o un kit nuevo, se agragara solo en la escena sin poner otro nodo  

Cosas que no son de codigo y son mas de conceptos y demas estan declarados con sus respectivos mensajes de la IA a continuación:  

## Cuentas y licencias de prueba
| Tipo | Correo | Contraseña |
|---|---|---|
| Estudiante | `alumno@demo.mx` | `demo123` |
| Maestro | `maestro@demo.mx` | `demo123` |

Para registrar cuentas nuevas: licencia de estudiante `BTF-DEMO-2026`, licencia de maestro `BTF-MAESTRO-2026`.

## Modelos 3D de SolidWorks (.glb)
SolidWorks los exporta con compresión **Draco**, que Godot no puede abrir. Están guardados en
`modelos_draco/` (Godot ignora esa carpeta). Para usarlos:
1. Blender → File → Import → glTF 2.0 → elige el .glb.
2. File → Export → glTF 2.0 → en *Data → Compression* **desactiva** la compresión → guarda con el MISMO nombre en `modelos/minisumo/`.
3. Listo: el glosario lo encuentra solo (ruta en `datos/glosario.gd`).

## Para cambiar el look, como todo esta en transparente, solo cambialo en
**`ui/tema.tres`** (se abre con el editor de temas de Godot). El fondo de cada pantalla es su nodo `Fondo`.

## Agregar o cambiar un kit
En `datos/kits.gd` van el nombre, la imagen, los materiales, el video y el código de cada kit. Los pasos y las piezas de la animación van en el script del kit (`kits/minisumo_v2.gd`, `kits/brazo.gd`): `definir_pasos()` y `definir_piezas()`.

**Los materiales del minisumo son los reales; los del brazo son de ejemplo (por confirmar).**

## Animación del minisumo
Las piezas salen del ensamble de SolidWorks (`modelos/minisumo/ensamble_minisumo.glb`) con sus posiciones reales. `kits/minisumo_v2.gd` arma la animación paso a paso por código (usa el motor de `kits/kit_placeholder.gd`). El brazo todavía está armado a ojo con sus piezas reales (`kits/brazo.gd`).

## Hacer una ventana nueva
1. Crea su escena en `pantallas/`.
2. En `autoload/global.gd` → `PANTALLAS`, agrega su nombre y su ruta.
3. Para regresar: `Global.ir_a("menu")`.
