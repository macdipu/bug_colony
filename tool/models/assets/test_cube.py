"""A0 acceptance asset: a two-bone column with a looping wave."""

import math

from mathutils import Quaternion

from lib import kit

NAME = "test_cube"
BUDGET = {"tris": 200, "bones": 2, "animations": ["wave"], "nodes": []}


def build(material):
    parts = kit.PartBuilder()
    parts.sphere("test_red", "base", (0, 0, 0.25), (0.25, 0.25, 0.25), 6, 4,
                 smooth=False)
    parts.sphere("test_blue", "top", (0, 0, 0.75), (0.25, 0.25, 0.25), 6, 4,
                 smooth=False)
    mesh = parts.to_object(NAME, material)
    rig = kit.build_armature(NAME, [
        ("base", (0, 0, 0), (0, 0, 0.5), None),
        ("top", (0, 0, 0.5), (0, 0, 1.0), "base"),
    ])
    kit.bind(mesh, rig)

    def wave(t):
        a = math.sin(t * kit.TAU) * 0.4
        return {
            "base": kit.armature_rotation(rig, "base", (1, 0, 0), a * 0.5),
            "top": kit.armature_rotation(rig, "top", (1, 0, 0), a),
        }

    kit.Action(rig, "wave", 24).loop(wave)
    return rig
