# DESCOMPRIMIR MODELOS (.glb de SolidWorks con Draco -> .glb que Godot puede abrir)
# Cómo usarlo:
#   1. Abre Blender.
#   2. Arriba, pestaña "Scripting".
#   3. Botón "Open" -> elige este archivo (extras/descomprimir_modelos.py).
#   4. Botón ▶ (Run Script).  Tarda unos segundos.
# Toma todo lo de  modelos_draco/minisumo  y  modelos_draco/brazo
# y lo guarda sin compresión en  modelos/minisumo  y  modelos/brazo.

import bpy, os, glob

# La carpeta del proyecto se calcula sola (este archivo está en extras/)
PROYECTO = os.path.dirname(os.path.dirname(os.path.abspath(bpy.context.space_data.text.filepath)))

def vaciar_escena():
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for coleccion in (bpy.data.meshes, bpy.data.materials, bpy.data.cameras, bpy.data.lights):
        for dato in list(coleccion):
            coleccion.remove(dato)

hechos, fallas = 0, []
for kit in ["minisumo", "brazo"]:
    origen = os.path.join(PROYECTO, "modelos_draco", kit)
    destino = os.path.join(PROYECTO, "modelos", kit)
    os.makedirs(destino, exist_ok=True)
    for ruta in sorted(glob.glob(os.path.join(origen, "*.glb"))):
        try:
            vaciar_escena()
            bpy.ops.import_scene.gltf(filepath=ruta)
            bpy.ops.export_scene.gltf(
                filepath=os.path.join(destino, os.path.basename(ruta)),
                export_format='GLB',
                export_draco_mesh_compression_enable=False,  # <- lo importante
                export_cameras=False,
                export_lights=False,
            )
            hechos += 1
            print("OK:", ruta)
        except Exception as e:
            fallas.append(os.path.basename(ruta))
            print("FALLÓ:", ruta, e)

print("\n=== Listo: %d modelos convertidos. Fallaron: %s ===" % (hechos, fallas or "ninguno"))
