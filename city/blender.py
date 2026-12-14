import bpy, json
from pathlib import Path
work=Path(__file__).resolve().parent/'work'
def box(dimensions,position):
    bpy.ops.mesh.primitive_cube_add(size=1,location=position)
    ob=bpy.context.object
    ob.dimensions=dimensions
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    return ob
bpy.ops.wm.read_factory_settings(use_empty=True)
for i,m in enumerate(json.loads((work/'models.json').read_text())):
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()
    body=box(m['dims'],(0,0,0))
    tools=[box(m['hole'],p) for p in m['points']]
    for ob in tools: ob.select_set(True)
    bpy.ops.object.join()
    tool=bpy.context.object
    bpy.context.view_layer.objects.active=body
    mod=body.modifiers.new('Windows','BOOLEAN')
    mod.operation='DIFFERENCE'
    mod.object=tool
    bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.data.objects.remove(tool,do_unlink=True)
    bpy.ops.export_scene.gltf(filepath=str(work/'Blender'/'data'/f'{i}.glb'),export_texcoords=False,export_materials='NONE',export_format='GLB')
