"""Renders the app icon from the generated worker ant (asset task A5.1).

  blender --background --factory-startup --python tool/branding/render_icon.py

Writes:
  assets/branding/icon_1024.png         square store icon (Play masks it)
  android/app/src/main/res/mipmap-*/ic_launcher.png   rounded legacy icons
  android/app/src/main/res/mipmap-*/ic_launcher_foreground.png  adaptive
Run through scripts/gen_branding.sh. EEVEE output can differ in the last
bit between GPUs, so the PNGs are committed and only rerun on art changes.
"""

import math
import os

import bpy
import numpy as np
from mathutils import Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
GLB = os.path.join(ROOT, "assets", "models", "worker_ant.glb")
RES = os.path.join(ROOT, "android", "app", "src", "main", "res")
SIZE = 1024
# Launcher sizes per density: legacy icon and adaptive foreground layer.
DENSITIES = {"mdpi": (48, 108), "hdpi": (72, 162), "xhdpi": (96, 216),
             "xxhdpi": (144, 324), "xxxhdpi": (192, 432)}
# Background gradient, sRGB 0-1: warm sunlit centre to leaf-green edge.
CENTRE = np.array([0.98, 0.82, 0.42])
EDGE = np.array([0.36, 0.62, 0.25])


def render_ant(path, fill):
    """Transparent render of the ant's 3/4 face; fill = share of frame."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=GLB)
    scene = bpy.context.scene
    for img in bpy.data.images:
        img.colorspace_settings.name = "Non-Color"
    # Bounds from posed vertices: skinned objects' bound_box is unreliable.
    deps = bpy.context.evaluated_depsgraph_get()
    pts = []
    for obj in scene.objects:
        # Skip importer bone-shape helpers: only the skinned ant counts.
        if obj.type == "MESH" and obj.find_armature():
            ev = obj.evaluated_get(deps)
            pts += [ev.matrix_world @ v.co for v in ev.to_mesh().vertices]
            ev.to_mesh_clear()
    mins = Vector([min(p[i] for p in pts) for i in range(3)])
    maxs = Vector([max(p[i] for p in pts) for i in range(3)])
    centre = (mins + maxs) / 2
    radius = (maxs - mins).length / 2

    cam_data = bpy.data.cameras.new("cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = radius * 2 / fill
    cam = bpy.data.objects.new("cam", cam_data)
    scene.collection.objects.link(cam)
    # The ant faces +X: look from front-right, a little above, so the face
    # and mandibles lead.
    d = Vector((math.cos(math.radians(-35)), math.sin(math.radians(-35)), 0.6))
    cam.location = centre + d.normalized() * radius * 4
    cam.rotation_euler = (centre - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam

    for energy, rot in ((4.0, (40, 10, -40)), (1.2, (60, 0, 140))):
        sun_data = bpy.data.lights.new("sun", "SUN")
        sun_data.energy = energy
        sun = bpy.data.objects.new("sun", sun_data)
        sun.rotation_euler = tuple(math.radians(a) for a in rot)
        scene.collection.objects.link(sun)
    world = bpy.data.worlds.new("w")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.9, 0.85, 0.7, 1)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.9
    scene.world = world

    scene.render.engine = "BLENDER_EEVEE_NEXT"
    scene.render.resolution_x = SIZE
    scene.render.resolution_y = SIZE
    scene.render.film_transparent = True
    scene.view_settings.view_transform = "Standard"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def load(path):
    img = bpy.data.images.load(path)
    px = np.array(img.pixels[:], dtype=np.float32).reshape(img.size[1], img.size[0], 4)
    bpy.data.images.remove(img)
    return px


def save(px, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    h, w = px.shape[:2]
    img = bpy.data.images.new("out", w, h, alpha=True)
    img.colorspace_settings.name = "sRGB"
    img.pixels[:] = np.clip(px, 0, 1).ravel()
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def background(n):
    y, x = np.mgrid[0:n, 0:n] / (n - 1) - 0.5
    # Light from upper left, like the in-game sun.
    t = np.clip(np.hypot(x + 0.12, y - 0.12) / 0.75, 0, 1)[..., None]
    rgb = CENTRE * (1 - t) + EDGE * t
    return np.concatenate([rgb, np.ones((n, n, 1))], axis=2)


def over(top, bottom):
    a = top[..., 3:4]
    rgb = top[..., :3] * a + bottom[..., :3] * (1 - a)
    alpha = a + bottom[..., 3:4] * (1 - a)
    return np.concatenate([rgb, alpha], axis=2)


def resize(px, n):
    """Box filter down by an integer factor after a nearest pre-scale."""
    src = px.shape[0]
    k = max(1, src // n)
    idx = (np.arange(n * k) * src / (n * k)).astype(int)
    big = px[idx][:, idx]
    a = big[..., 3:4]
    # Average premultiplied colour so edges do not darken.
    pre = np.concatenate([big[..., :3] * a, a], axis=2)
    pre = pre.reshape(n, k, n, k, 4).mean(axis=(1, 3))
    alpha = pre[..., 3:4]
    rgb = np.where(alpha > 0, pre[..., :3] / np.maximum(alpha, 1e-6), 0)
    return np.concatenate([rgb, alpha], axis=2)


def rounded(px, radius=0.18):
    n = px.shape[0]
    y, x = (np.mgrid[0:n, 0:n] + 0.5) / n
    r = radius
    dx = np.maximum(np.maximum(r - x, x - (1 - r)), 0)
    dy = np.maximum(np.maximum(r - y, y - (1 - r)), 0)
    dist = np.hypot(dx, dy) - r
    mask = np.clip(0.5 - dist * n, 0, 1)[..., None]
    out = px.copy()
    out[..., 3:4] *= mask
    return out


def main():
    tmp = os.path.join(ROOT, "build", "branding")
    os.makedirs(tmp, exist_ok=True)
    # Blender images are bottom-up; every array below stays bottom-up and
    # is saved the same way, so no flips are needed.
    render_ant(os.path.join(tmp, "ant_icon.png"), fill=0.95)
    render_ant(os.path.join(tmp, "ant_fg.png"), fill=0.6)
    ant = load(os.path.join(tmp, "ant_icon.png"))
    fg = load(os.path.join(tmp, "ant_fg.png"))
    icon = over(ant, background(SIZE))
    save(icon, os.path.join(ROOT, "assets", "branding", "icon_1024.png"))
    for density, (legacy, adaptive) in DENSITIES.items():
        folder = os.path.join(RES, f"mipmap-{density}")
        save(rounded(resize(icon, legacy)), os.path.join(folder, "ic_launcher.png"))
        save(resize(fg, adaptive), os.path.join(folder, "ic_launcher_foreground.png"))
    print("[icon] done")


main()
