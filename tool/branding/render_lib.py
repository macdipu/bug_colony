"""Shared headless render of one generated GLB (assets A5.1, A5.2, A5.3)."""

import math

import bpy
from mathutils import Vector


# Room floor, darker than the palette swatch: the two suns overexpose it,
# and the light props (brood lining, gold, crumbs) need the contrast at
# HUD size (A6.1).
FLOOR = (0.17, 0.095, 0.035, 1)


def render(glb, path, size, fill, azimuth=-35, elevation=0.6, floor=None):
    """Transparent orthographic render; fill = share of the frame the
    model's bounding sphere takes. Models face +X; the default view is
    front-right and a little above, so faces lead. floor = (width, depth)
    adds a room-floor tile under the model, framed with it."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=glb)
    scene = bpy.context.scene
    # The palette PNG holds linear values; do not convert them again.
    for img in bpy.data.images:
        img.colorspace_settings.name = "Non-Color"
    # Bounds from posed vertices: skinned objects' bound_box is unreliable.
    deps = bpy.context.evaluated_depsgraph_get()
    pts = []
    for obj in scene.objects:
        # Skip importer bone-shape helpers: only skinned meshes count.
        if obj.type == "MESH" and obj.find_armature():
            ev = obj.evaluated_get(deps)
            pts += [ev.matrix_world @ v.co for v in ev.to_mesh().vertices]
            ev.to_mesh_clear()
    if floor:
        w, d = floor[0] / 2, floor[1] / 2
        corners = [(-w, -d, -0.01), (w, -d, -0.01), (w, d, -0.01), (-w, d, -0.01)]
        mesh = bpy.data.meshes.new("floor")
        mesh.from_pydata(corners, [], [(0, 1, 2, 3)])
        mat = bpy.data.materials.new("floor")
        mat.use_nodes = True
        mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = FLOOR
        mesh.materials.append(mat)
        scene.collection.objects.link(bpy.data.objects.new("floor", mesh))
        pts += [Vector(c) for c in corners]
    mins = Vector([min(p[i] for p in pts) for i in range(3)])
    maxs = Vector([max(p[i] for p in pts) for i in range(3)])
    centre = (mins + maxs) / 2
    radius = (maxs - mins).length / 2

    cam_data = bpy.data.cameras.new("cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = radius * 2 / fill
    cam = bpy.data.objects.new("cam", cam_data)
    scene.collection.objects.link(cam)
    a = math.radians(azimuth)
    d = Vector((math.cos(a), math.sin(a), elevation))
    cam.location = centre + d.normalized() * radius * 4
    cam.rotation_euler = (centre - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam

    for energy, rot in ((4.0, (40, 10, -40)), (1.2, (60, 0, 140))):
        sun_data = bpy.data.lights.new("sun", "SUN")
        sun_data.energy = energy
        sun = bpy.data.objects.new("sun", sun_data)
        sun.rotation_euler = tuple(math.radians(v) for v in rot)
        scene.collection.objects.link(sun)
    world = bpy.data.worlds.new("w")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.9, 0.85, 0.7, 1)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.9
    scene.world = world

    scene.render.engine = "BLENDER_EEVEE_NEXT"
    scene.render.resolution_x = size
    scene.render.resolution_y = size
    scene.render.film_transparent = True
    scene.view_settings.view_transform = "Standard"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
