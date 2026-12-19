"""Egg, larva and pupa (asset task A1.5).

Egg: pale oval, one root bone, still. Larva: plump three-segment grub
that wiggles; the game swaps egg for larva when the stage changes.
Both lie on z = 0, facing +X, sized for one nursery cell.
"""

import math

from lib import kit


def egg(material, name):
    p = kit.PartBuilder()
    p.sphere("brood_white", "root", (0, 0, 0.055), (0.075, 0.05, 0.05), 10, 7)
    p.sphere("highlight", "root", (0.02, 0.015, 0.095), (0.02, 0.012, 0.008), 4, 3)
    mesh = p.to_object(name, material)
    rig = kit.build_armature(name, [("root", (0, 0, 0), (0, 0, 0.1), None)])
    kit.bind(mesh, rig)
    return rig


LARVA_BONES = [
    ("tail", (-0.15, 0, 0.06), (-0.05, 0, 0.065), None),
    ("mid", (-0.05, 0, 0.065), (0.05, 0, 0.07), "tail"),
    ("head", (0.05, 0, 0.07), (0.15, 0, 0.065), "mid"),
]


def larva(material, name):
    p = kit.PartBuilder()
    p.sphere("brood_white", "tail", (-0.1, 0, 0.055), (0.06, 0.055, 0.055), 8, 6)
    p.sphere("brood_white", "mid", (0, 0, 0.07), (0.07, 0.068, 0.068), 9, 6)
    p.sphere("brood_white", "head", (0.1, 0, 0.06), (0.05, 0.05, 0.05), 8, 6)
    p.sphere("ant_shell_light", "head", (0.145, 0, 0.065), (0.012, 0.02, 0.012), 4, 3)
    mesh = p.to_object(name, material)
    rig = kit.build_armature(name, LARVA_BONES)
    kit.bind(mesh, rig)

    def wiggle(t):
        a = t * kit.TAU
        return {
            "tail": kit.armature_rotation(rig, "tail", (0, 0, 1), math.sin(a) * 0.25),
            "mid": kit.armature_rotation(rig, "mid", (0, 0, 1), math.sin(a + 1.2) * 0.2),
            "head": kit.armature_rotation(rig, "head", (0, 1, 0), math.sin(a * 2) * 0.15),
        }

    kit.Action(rig, "wiggle", 24).loop(wiggle)
    return rig


def pupa(material, name):
    """Silk cocoon: longer and plumper than the egg so the two read apart
    at nursery zoom, with the dark spot real ant cocoons show at the tail
    end. Still, like the egg: a pupa does not move."""
    p = kit.PartBuilder()
    p.sphere("brood_white", "root", (0, 0, 0.06), (0.1, 0.058, 0.055), 10, 7)
    p.sphere("ant_shell_light", "root", (-0.092, 0, 0.06), (0.018, 0.026, 0.024), 5, 4)
    p.sphere("highlight", "root", (0.03, 0.02, 0.108), (0.026, 0.012, 0.007), 4, 3)
    mesh = p.to_object(name, material)
    rig = kit.build_armature(name, [("root", (0, 0, 0), (0, 0, 0.1), None)])
    kit.bind(mesh, rig)
    return rig
