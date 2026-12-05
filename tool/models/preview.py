"""Renders review images of exported models (asset task A0.8).

  blender --background --factory-startup --python tool/models/preview.py \
      -- assets/models/worker_ant.glb [out_dir] [animation] [frame]

Writes <name>_<animation>.png (front 3/4 view, game-like camera) to out_dir
(default build/asset_previews). Not committed; for human review only.
"""

import math
import os
import sys

import bpy
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
glb = os.path.abspath(argv[0])
out_dir = os.path.abspath(argv[1] if len(argv) > 1 else "build/asset_previews")
anim = argv[2] if len(argv) > 2 else None
frame = int(argv[3]) if len(argv) > 3 else 4
os.makedirs(out_dir, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
scene = bpy.context.scene

if anim:
    for obj in scene.objects:
        if obj.type == "ARMATURE" and anim in bpy.data.actions:
            obj.animation_data_create()
            obj.animation_data.action = bpy.data.actions[anim]
    scene.frame_set(frame)

# Frame everything, from posed vertices: a skinned object's bound_box is
# its rest-space box and misses spread-out props.
mins = Vector((1e9, 1e9, 1e9))
maxs = Vector((-1e9, -1e9, -1e9))
deps = bpy.context.evaluated_depsgraph_get()
for obj in scene.objects:
    if obj.type == "MESH" and obj.visible_get() and obj.find_armature():
        ev = obj.evaluated_get(deps)
        for v in ev.to_mesh().vertices:
            w = ev.matrix_world @ v.co
            mins = Vector(map(min, mins, w))
            maxs = Vector(map(max, maxs, w))
        ev.to_mesh_clear()
center = (mins + maxs) / 2
radius = (maxs - mins).length / 2

ground = bpy.data.meshes.new("ground")
ground.from_pydata([(-5, -5, 0), (5, -5, 0), (5, 5, 0), (-5, 5, 0)], [], [(0, 1, 2, 3)])
gobj = bpy.data.objects.new("ground", ground)
gmat = bpy.data.materials.new("ground")
gmat.diffuse_color = (0.45, 0.32, 0.2, 1)
gmat.use_nodes = True
gmat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.36, 0.2, 0.1, 1)
ground.materials.append(gmat)
scene.collection.objects.link(gobj)

cam_data = bpy.data.cameras.new("cam")
cam_data.lens = 70
cam = bpy.data.objects.new("cam", cam_data)
scene.collection.objects.link(cam)
direction = Vector((math.cos(math.radians(-50)), math.sin(math.radians(-50)), 0.9)).normalized()
cam.location = center + direction * radius * 3.2
cam.rotation_euler = (center - cam.location).to_track_quat("-Z", "Y").to_euler()
scene.camera = cam

sun_data = bpy.data.lights.new("sun", "SUN")
sun_data.energy = 3.5
sun = bpy.data.objects.new("sun", sun_data)
sun.rotation_euler = (math.radians(40), math.radians(15), math.radians(-30))
scene.collection.objects.link(sun)
world = bpy.data.worlds.new("w")
world.use_nodes = True
world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.55, 0.62, 0.7, 1)
world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.8
scene.world = world

# The palette PNG holds linear values; previews must not convert again.
for img in bpy.data.images:
    img.colorspace_settings.name = "Non-Color"

scene.render.engine = "BLENDER_EEVEE_NEXT"
scene.render.resolution_x = 640
scene.render.resolution_y = 480
scene.render.film_transparent = False
name = os.path.splitext(os.path.basename(glb))[0]
scene.render.filepath = os.path.join(out_dir, f"{name}_{anim or 'rest'}.png")
bpy.ops.render.render(write_still=True)
print("[preview]", scene.render.filepath)
