# Run with blender --background --factory-startup --python models/build.py
from pathlib import Path
import bpy
from math import pi, cos, sin

def cylinder(r, h, x=0, y=0):
    bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=r, depth=h, location=(x,y,0))
    return bpy.context.object

def cut(body, tool):
    bpy.context.view_layer.objects.active = body
    mod = body.modifiers.new("Bore", "BOOLEAN")
    mod.operation = "DIFFERENCE"
    mod.object = tool
    bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.data.objects.remove(tool, do_unlink=True)

for kind in ["gate", "rotor"]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if kind == "gate":
        bpy.ops.mesh.primitive_cube_add(size=1)
        body = bpy.context.object
        body.dimensions = (2.4, 1.4, .36)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        for x in [-.76, 0, .76]:
            cut(body, cylinder(.27, 1, x))
    else:
        body = cylinder(1, .3)
        cut(body, cylinder(.29, 1))
        for i in range(6):
            cut(body, cylinder(.18, 1, .66*cos(i*pi/3), .66*sin(i*pi/3)))
    body.name = kind
    path = Path(__file__).resolve().parents[1] / "assets" / ("blender_"+kind+".glb")
    bpy.ops.export_scene.gltf(filepath=str(path), export_format="GLB")
