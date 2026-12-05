"""Queen ant (asset task A1.4).

Same rig as the worker so the gait code is shared, with a long gold-banded
abdomen and wing stubs: she reads as "the important one" at phone size.
Faces +X, feet on z = 0. The game shows her at 1.6x the worker's scale.
"""

import math

from assets import worker_ant as worker
from lib import kit

NAME = "queen_ant"
BUDGET = {
    "tris": 1000,
    "bones": 16,
    "animations": ["idle", "walk", "lay"],
    "nodes": [],
}

ABDOMEN = 1.75


def build_mesh(material):
    p = worker.build_parts(
        accent="queen_accent", head_scale=1.08, mandible_scale=0.8,
        abdomen_scale=ABDOMEN)
    # Second accent band further back so the long abdomen does not read
    # as one blob.
    p.sphere("queen_accent", "abdomen", (-0.36, 0, 0.17), (0.03, 0.084, 0.087), 9, 4)
    # Wing stubs: flat pale ovals on the thorax.
    for s in (1, -1):
        p.sphere("brood_white", "thorax", (-0.05, 0.05 * s, 0.19),
                 (0.07, 0.03, 0.008), 6, 3)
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
