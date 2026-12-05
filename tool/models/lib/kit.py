"""Blender helpers for code-built models (ADR-0003).

Models are assembled from rigid parts. Each part is a small bmesh primitive,
UV-mapped to one palette swatch and bound 100% to one bone, so animation
needs no weight painting. Blender is Z-up; the glTF exporter turns that into
glTF Y-up. Models face +X.
"""

import math

import bmesh
import bpy
from mathutils import Matrix, Quaternion, Vector

from . import palette

FPS = 24


def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.fps = FPS
    scene.frame_start = 0
    return scene


def palette_material(png_path):
    """One shared matte material sampling the palette texture."""
    mat = bpy.data.materials.new("palette")
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    bsdf = nodes["Principled BSDF"]
    bsdf.inputs["Metallic"].default_value = 0.0
    bsdf.inputs["Roughness"].default_value = 0.85
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(png_path)
    tex.interpolation = "Closest"
    # Stored linear on purpose (see palette.py); tell Blender not to convert.
    tex.image.colorspace_settings.name = "Non-Color"
    mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    return mat


class PartBuilder:
    """Collects parts into one bmesh with per-vertex bone assignment."""

    def __init__(self):
        self.bm = bmesh.new()
        self.uv_layer = self.bm.loops.layers.uv.new("UVMap")
        self.deform = self.bm.verts.layers.deform.verify()
        self.groups = []

    def _group_index(self, bone):
        if bone not in self.groups:
            self.groups.append(bone)
        return self.groups.index(bone)

    def _finish(self, geom, swatch, bone, matrix, smooth):
        verts = [g for g in geom if isinstance(g, bmesh.types.BMVert)]
        bmesh.ops.transform(self.bm, matrix=matrix, verts=verts)
        u, v = palette.uv(swatch)
        gi = self._group_index(bone)
        vset = set(verts)
        for f in self.bm.faces:
            if all(vv in vset for vv in f.verts):
                f.smooth = smooth
                for loop in f.loops:
                    loop[self.uv_layer].uv = (u, v)
        for vv in verts:
            vv[self.deform][gi] = 1.0

    def sphere(self, swatch, bone, center, radii, segments=10, rings=7,
               rotation=None, smooth=True):
        ret = bmesh.ops.create_uvsphere(
            self.bm, u_segments=segments, v_segments=rings, radius=1.0
        )
        m = Matrix.Translation(Vector(center))
        if rotation is not None:
            m = m @ rotation.to_matrix().to_4x4()
        m = m @ Matrix.Diagonal((*radii, 1.0))
        self._finish(ret["verts"], swatch, bone, m, smooth)

    def limb(self, swatch, bone, a, b, r1, r2=None, sides=5, smooth=False):
        """Tapered capped cylinder from point a to point b."""
        a, b = Vector(a), Vector(b)
        axis = b - a
        length = axis.length
        ret = bmesh.ops.create_cone(
            self.bm, cap_ends=True, segments=sides,
            radius1=r1, radius2=r1 if r2 is None else r2, depth=length,
        )
        rot = Vector((0, 0, 1)).rotation_difference(axis.normalized())
        m = Matrix.Translation((a + b) / 2) @ rot.to_matrix().to_4x4()
        self._finish(ret["verts"], swatch, bone, m, smooth)

    def to_object(self, name, material):
        mesh = bpy.data.meshes.new(name)
        self.bm.to_mesh(mesh)
        self.bm.free()
        mesh.materials.append(material)
        obj = bpy.data.objects.new(name, mesh)
        bpy.context.scene.collection.objects.link(obj)
        # Vertex groups must exist by name for the deform layer indices.
        for bone in self.groups:
            obj.vertex_groups.new(name=bone)
        return obj


def build_armature(name, bones):
    """bones: list of (name, head, tail, parent or None)."""
    arm = bpy.data.armatures.new(name + "_rig")
    obj = bpy.data.objects.new(name + "_rig", arm)
    bpy.context.scene.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.mode_set(mode="EDIT")
    for bname, head, tail, parent in bones:
        eb = arm.edit_bones.new(bname)
        eb.head = Vector(head)
        eb.tail = Vector(tail)
        eb.roll = 0.0
        if parent:
            eb.parent = arm.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    for pb in obj.pose.bones:
        pb.rotation_mode = "QUATERNION"
    return obj


def bind(mesh_obj, rig_obj):
    mesh_obj.parent = rig_obj
    mod = mesh_obj.modifiers.new("Armature", "ARMATURE")
    mod.object = rig_obj


def add_socket(rig_obj, name, bone, offset):
    """Empty parented to a bone; exported as a named glTF node so code can
    attach items (e.g. carried food) to it."""
    empty = bpy.data.objects.new(name, None)
    bpy.context.scene.collection.objects.link(empty)
    empty.parent = rig_obj
    empty.parent_type = "BONE"
    empty.parent_bone = bone
    # BONE parenting places the child at the bone tail; offset from there.
    empty.location = Vector(offset)
    return empty


def armature_rotation(rig_obj, bone_name, axis, angle):
    """Pose quaternion for a rotation given in armature space around the
    bone's head. Lets animation code think in world axes."""
    bone = rig_obj.data.bones[bone_name]
    rest = bone.matrix_local.to_quaternion()
    world = Quaternion(Vector(axis), angle)
    return rest.inverted() @ world @ rest


class Action:
    """Keyframes pose-bone quaternions/locations into one named action."""

    def __init__(self, rig_obj, name, frames):
        self.rig = rig_obj
        self.frames = frames
        self.action = bpy.data.actions.new(name)
        self.action.use_fake_user = True
        rig_obj.animation_data_create()
        rig_obj.animation_data.action = self.action
        for pb in rig_obj.pose.bones:
            pb.rotation_quaternion = (1, 0, 0, 0)
            pb.location = (0, 0, 0)

    def key(self, frame, poses):
        """poses: {bone: Quaternion or (Quaternion, location)}."""
        for pb in self.rig.pose.bones:
            q, loc = Quaternion(), Vector()
            value = poses.get(pb.name)
            if isinstance(value, tuple):
                q, loc = value
            elif value is not None:
                q = value
            pb.rotation_quaternion = q
            pb.location = loc
            pb.keyframe_insert("rotation_quaternion", frame=frame)
            pb.keyframe_insert("location", frame=frame)

    def loop(self, sample):
        """sample(t in [0,1)) -> poses; keys every 2 frames plus the end
        frame equal to the start so the loop is seamless."""
        for f in range(0, self.frames + 1, 2):
            t = (f % self.frames) / self.frames
            self.key(f, sample(t))
        self.finish()

    def finish(self):
        track = self.rig.animation_data.nla_tracks.new()
        track.name = self.action.name
        track.strips.new(self.action.name, 0, self.action)
        self.rig.animation_data.action = None


def export_glb(path):
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        export_yup=True,
        export_apply=True,
        export_animations=True,
        export_animation_mode="ACTIONS",
        export_force_sampling=True,
        export_frame_step=2,
        export_skins=True,
        export_all_influences=False,
        export_def_bones=True,
        export_cameras=False,
        export_lights=False,
        export_extras=False,
        export_image_format="AUTO",
        export_materials="EXPORT",
    )


TAU = math.tau
