"""Queen ant (asset task A1.4).

Same rig as the worker so the gait code is shared, with a lighter shell,
an extra-long gold-banded abdomen, big swept wing stubs and a gold crown:
she reads as "the important one" at phone size (A6.1).
Faces +X, feet on z = 0. The game shows her at 1.6x the worker's scale.
"""

import math

from mathutils import Quaternion

from assets import worker_ant as worker
from lib import kit

NAME = "queen_ant"
BUDGET = {
    "tris": 1000,
    "bones": 16,
    "animations": ["idle", "walk", "lay"],
    "nodes": [],
}

ABDOMEN = 2.0
HEAD = 1.08


def build_mesh(material):
    # A6.1: a lighter "wood" shell sets her apart from the dark worker and
    # soldier even in greyscale; the extra-long abdomen, big wings and crown
    # do it by shape.
    p = worker.build_parts(
        accent="queen_accent", head_scale=HEAD, mandible_scale=0.8,
        abdomen_scale=ABDOMEN, shell="wood")
    # More accent bands further back so the long abdomen does not read as
    # one blob; they shrink as the abdomen tapers.
    cx = -0.18 * ABDOMEN
    for x, k in ((cx - 0.03, 0.97), (cx - 0.13, 0.86)):
        p.sphere("queen_accent", "abdomen", (x, 0, 0.167),
                 (0.026, 0.084 * k, 0.087 * k), 9, 4)
    # Wing stubs: big pale ovals swept back and out over the abdomen, so her
    # outline is wider than any worker's; tipped up at the back to clear it.
    for s in (1, -1):
        turn = Quaternion((0, 0, 1), -0.3 * s) @ Quaternion((0, 1, 0), 0.24)
        p.sphere("brood_white", "thorax", (-0.125, 0.065 * s, 0.225),
                 (0.13, 0.045, 0.009), 7, 3, rotation=turn)
    # Crown: three gold points on top of the head.
    top = 0.16 + 0.066 * HEAD
    for y in (-0.03, 0, 0.03):
        p.limb("queen_accent", "head", (0.12, y, top - 0.01),
               (0.12, y, top + 0.045 - abs(y) * 0.5), 0.014, 0.003, 4)
    return p.to_object(NAME, material)


def add_actions(rig):
    def idle(t):
        a = t * kit.TAU
        # Slow breathing of the abdomen and a gentle head turn.
        return {
            "head": kit.armature_rotation(rig, "head", (0, 0, 1), math.sin(a) * 0.1),
            "abdomen": kit.armature_rotation(rig, "abdomen", (0, 1, 0), math.sin(a) * 0.06),
        }

    def walk(t):
        # Heavier and slower than a worker: shorter stride, less lift.
        poses = worker.gait(rig, t, stride=0.26, lift=0.2)
        poses["abdomen"] = kit.armature_rotation(
            rig, "abdomen", (0, 0, 1), math.sin(t * kit.TAU) * 0.04)
        return poses

    def lay(t):
        a = t * kit.TAU
        # Abdomen tip dips down to the floor and back.
        dip = (1 - math.cos(a)) * 0.5
        return {
            "abdomen": kit.armature_rotation(rig, "abdomen", (0, 1, 0), -dip * 0.35),
            "head": worker.head_pitch(rig, -dip * 0.15),
        }

    kit.Action(rig, "idle", 32).loop(idle)
    kit.Action(rig, "walk", 16).loop(walk)
    kit.Action(rig, "lay", 24).loop(lay)


def build(material):
    mesh = build_mesh(material)
    rig = kit.build_armature(NAME, worker.bones())
    kit.bind(mesh, rig)
    add_actions(rig)
    return rig
