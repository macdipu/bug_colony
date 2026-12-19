"""Resource piles (asset tasks A3.1, A3.2).

Each pile fills most of a grid cell (radius ~0.35) and sits on z = 0. The
game shrinks it by the amount left (cube root), so one model covers the
full/half/depleted states. One root bone each: flame_3d's loader is used
with skinned models everywhere, so statics follow the same path.
"""

import math

from lib import kit

ROOT = [("root", (0, 0, 0), (0, 0, 0.2), None)]


def static_budget(tris):
    return {"tris": tris, "bones": 1, "animations": [], "nodes": []}


def finish(p, name, material, ao=0.12):
    """ao: ray length of the occlusion bake against the parts and the floor
    (z = 0), about a third of the model's size; None for carried items,
    which hang in the air and are too small to show it."""
    if ao is not None:
        p.bake_ao(distance=ao)
    mesh = p.to_object(name, material)
    rig = kit.build_armature(name, ROOT)
    kit.bind(mesh, rig)
    return rig


def food(material, name):
    p = kit.PartBuilder()
    # Bread crumbs (golden, lumpy), two seeds and a berry on top.
    crumbs = [(0.0, 0.0, 0.15), (0.17, 0.07, 0.11), (-0.14, 0.12, 0.12),
              (0.05, -0.17, 0.1), (-0.11, -0.1, 0.09)]
    for x, y, r in crumbs:
        p.sphere("food_crumb", "root", (x, y, r * 0.75), (r, r * 0.95, r * 0.8), 7, 5)
    for x, y, a in ((0.2, -0.12, 0.6), (-0.2, -0.02, -0.4)):
        p.sphere("seed", "root", (x, y, 0.05), (0.07, 0.04, 0.04), 6, 4)
    p.sphere("berry", "root", (0.02, 0.03, 0.27), (0.08, 0.08, 0.08), 8, 6)
    p.sphere("leaf", "root", (0.03, 0.03, 0.35), (0.03, 0.015, 0.01), 4, 3)
    return finish(p, name, material)


def wood(material, name):
    p = kit.PartBuilder()
    # Bundle of twigs with a few side stubs.
    twigs = [((-0.36, -0.1, 0.05), (0.36, 0.12, 0.05), 0.05),
             ((-0.22, 0.25, 0.12), (0.26, -0.24, 0.1), 0.045),
             ((-0.3, 0.2, 0.04), (0.12, 0.3, 0.04), 0.04),
             ((-0.1, -0.3, 0.16), (0.3, 0.05, 0.17), 0.035)]
    for a, b, r in twigs:
        p.limb("wood", "root", a, b, r, r * 0.8, 6, bevel=0.35)
        mid = tuple((a[i] + b[i]) / 2 for i in range(3))
        stub = (mid[0] + 0.05, mid[1] + 0.07, mid[2] + 0.08)
        p.limb("wood", "root", mid, stub, r * 0.5, r * 0.3, 4)
    return finish(p, name, material)


def leaves(material, name):
    p = kit.PartBuilder()
    # Stack of flat leaves at different angles, each with a darker vein.
    for i, (x, y, rot, z) in enumerate(((0, 0, 0.0, 0.02), (0.05, 0.08, 0.9, 0.05),
                                        (-0.06, -0.05, -0.7, 0.08), (0.02, -0.02, 2.0, 0.11))):
        c, s = math.cos(rot), math.sin(rot)
        p.sphere("leaf", "root", (x, y, z), (0.3 * abs(c) + 0.15 * abs(s),
                                             0.3 * abs(s) + 0.15 * abs(c), 0.018), 8, 3)
        p.limb("grass_dark", "root", (x - 0.25 * c, y - 0.25 * s, z + 0.018),
               (x + 0.25 * c, y + 0.25 * s, z + 0.018), 0.008, 0.004, 3)
    return finish(p, name, material)


def amber(material, name):
    p = kit.PartBuilder()
    # Angular shards, unlike the round food crumbs, so the two piles differ
    # by shape even without colour (A6.1). Bright tips catch the light.
    shards = ((0.0, 0.0, 0.0, 0.3, 0.09), (0.15, 0.08, 0.5, 0.2, 0.07),
              (-0.14, 0.07, -0.6, 0.18, 0.065), (0.05, -0.15, 0.3, 0.16, 0.06),
              (-0.08, -0.1, -0.4, 0.13, 0.05))
    for x, y, lean, h, r in shards:
        tip = (x + lean * 0.12, y + lean * 0.06, h)
        p.limb("amber", "root", (x, y, 0), tip, r, 0.01, 5)
        mid = tuple(a * 0.7 + b * 0.3 for a, b in zip(tip, (x, y, 0)))
        p.limb("highlight", "root", mid, tip, r * 0.35, 0.005, 5)
    return finish(p, name, material)


# Carried versions (A3.1): one item held in the mandibles, centred on the
# origin (the game hangs it from the ant's mouth), about 0.2 units across.

def carried_food(material, name):
    p = kit.PartBuilder()
    p.sphere("food_crumb", "root", (0, 0, 0), (0.06, 0.055, 0.05), 7, 5)
    p.sphere("seed", "root", (0.03, 0.03, 0.03), (0.03, 0.018, 0.018), 5, 3)
    return finish(p, name, material, ao=None)


def carried_wood(material, name):
    p = kit.PartBuilder()
    p.limb("wood", "root", (0, -0.11, 0), (0, 0.11, 0.01), 0.022, 0.018, 6)
    p.limb("wood", "root", (0, 0.03, 0.005), (0.04, 0.07, 0.04), 0.01, 0.006, 4)
    return finish(p, name, material, ao=None)


def carried_leaves(material, name):
    p = kit.PartBuilder()
    p.sphere("leaf", "root", (0, 0, 0), (0.1, 0.07, 0.012), 8, 3)
    p.limb("grass_dark", "root", (-0.09, 0, 0.012), (0.09, 0, 0.012), 0.005, 0.003, 3)
    return finish(p, name, material, ao=None)


def carried_amber(material, name):
    p = kit.PartBuilder()
    p.sphere("amber", "root", (0, 0, 0), (0.05, 0.05, 0.045), 7, 5)
    p.sphere("highlight", "root", (0.015, 0.01, 0.035), (0.015, 0.015, 0.006), 4, 3)
    return finish(p, name, material, ao=None)
