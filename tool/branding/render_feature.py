"""Renders the Play Store feature graphic, 1024 x 500 (task M8.3).

  blender --background --factory-startup --python tool/branding/render_feature.py

Queen and workers on the left facing a spider on the right, the title in
between, over the icon's sunlit gradient. Writes
assets/branding/feature_graphic.png.
"""

import math
import os

import bpy
import numpy as np
from mathutils import Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MODELS = os.path.join(ROOT, "assets", "models")
OUT = os.path.join(ROOT, "assets", "branding", "feature_graphic.png")
W, H = 1024, 500
CENTRE = np.array([0.98, 0.82, 0.42])
EDGE = np.array([0.36, 0.62, 0.25])

# (model, x, y, turn in degrees, scale); ants face +X by default.
CAST = [
    ("queen_ant", -1.05, 0.05, 15, 1.6),
    ("worker_ant", -0.55, -0.35, 5, 1.0),
    ("worker_ant", -0.6, 0.45, 25, 1.0),
    ("soldier_ant", -0.15, 0.05, 0, 1.0),
    ("spider", 1.15, 0.0, 180, 1.1),
]


def place(model, x, y, turn, scale):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, f"{model}.glb"))
    new = [o for o in bpy.data.objects if o not in before]
    for o in new:
        if o.parent is None:
            o.location = (x, y, 0)
            # glTF import sets quaternion mode; the Euler turn below needs XYZ.
            o.rotation_mode = "XYZ"
            o.rotation_euler = (o.rotation_euler[0], o.rotation_euler[1], math.radians(turn))
            o.scale = (scale,) * 3
        # Hide importer bone-shape helpers.
        if o.type == "MESH" and not o.find_armature():
            o.hide_render = True


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    for c in CAST:
        place(*c)
    for img in bpy.data.images:
        img.colorspace_settings.name = "Non-Color"

    title = bpy.data.curves.new("title", "FONT")
    title.body = "Bug Colony"
    title.align_x = "CENTER"
    title.size = 0.36
    title.extrude = 0.02
    tobj = bpy.data.objects.new("title", title)
    tmat = bpy.data.materials.new("title")
    tmat.use_nodes = True
    tmat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.02, 0.01, 0.005, 1)
    title.materials.append(tmat)
    scene.collection.objects.link(tobj)

    cam_data = bpy.data.cameras.new("cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = 4.0
    cam = bpy.data.objects.new("cam", cam_data)
    scene.collection.objects.link(cam)
    target = Vector((0, 0, 0.45))
    cam.location = target + Vector((0, -1, 0.75)).normalized() * 6
    cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam
    # Title stands up facing the camera, above the cast.
    tobj.rotation_euler = cam.rotation_euler
    tobj.location = (0.05, 0.4, 0.95)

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
    scene.render.resolution_x = W
    scene.render.resolution_y = H
    scene.render.film_transparent = True
    scene.view_settings.view_transform = "Standard"
    scene.render.image_settings.color_mode = "RGBA"
    tmp = os.path.join(ROOT, "build", "branding", "feature_cast.png")
    os.makedirs(os.path.dirname(tmp), exist_ok=True)
    scene.render.filepath = tmp
    bpy.ops.render.render(write_still=True)

    img = bpy.data.images.load(tmp)
    px = np.array(img.pixels[:], dtype=np.float32).reshape(H, W, 4)
    y, x = np.mgrid[0:H, 0:W]
    t = np.clip(np.hypot((x - W * 0.45) / W, (y - H * 0.6) / W) / 0.6, 0, 1)[..., None]
    bg = CENTRE * (1 - t) + EDGE * t
    a = px[..., 3:4]
    out = np.concatenate([px[..., :3] * a + bg * (1 - a), np.ones((H, W, 1))], axis=2)
    res = bpy.data.images.new("out", W, H, alpha=False)
    res.colorspace_settings.name = "sRGB"
    res.pixels[:] = np.clip(out, 0, 1).ravel()
    res.filepath_raw = OUT
    res.file_format = "PNG"
    res.save()
    print("[feature] done")


main()
