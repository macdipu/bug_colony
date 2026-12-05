"""Room dressing (asset task A2.3).

One prop set per room type, centred on the room's footprint (cell = 1
unit, origin at the footprint centre, floor at z = 0). Props hug the
corners and edges so the middle stays clear for ants and brood, and each
room has one shape that names it at phone size:
storage = goods heaps, nursery = leaf cradles, barracks = thorn palisade,
queen chamber = petal cushion between amber pillars.
"""

import math

from assets.props import finish
from lib import kit


def _corners(half):
    return [(sx * half, sy * half) for sx in (1, -1) for sy in (1, -1)]


def storage(material, name):
    p = kit.PartBuilder()
    k = 1.7  # goods heaps are the storage room's signature: keep them big
    (ax, ay), (bx, by), (cx, cy), (dx, dy) = _corners(1.05)
    # Crumb heap.
    for ox, oy, r in ((0, 0, 0.13), (0.12, -0.05, 0.09), (-0.06, 0.1, 0.08)):
        r *= k
        p.sphere("food_crumb", "root", (ax - ox * k, ay - oy * k, r * 0.7), (r, r, r * 0.75), 7, 4)
    p.sphere("berry", "root", (ax, ay, 0.13 * k * 1.35), (0.06 * k, 0.06 * k, 0.06 * k), 7, 4)
    # Twig bundle.
    for i in range(4):
        y = by + 0.12 * (i - 1.5)
        z = 0.06 + 0.07 * (i % 2)
        p.limb("wood", "root", (bx - 0.4, y, z), (bx + 0.2, y, z), 0.06, 0.05, 5)
    # Leaf stack.
    for i in range(4):
        p.sphere("leaf", "root", (cx * 0.95, cy * 0.95, 0.025 + i * 0.035),
                 (0.32 - i * 0.04, 0.22, 0.016), 8, 3)
    # Amber nuggets.
    for ox, oy, r in ((0, 0, 0.13), (0.17, 0.08, 0.09), (-0.05, 0.16, 0.08)):
        p.sphere("amber", "root", (dx - ox, dy + oy, r * 0.8), (r, r, r * 0.85), 7, 4)
        p.sphere("highlight", "root", (dx - ox + r * 0.3, dy + oy, r * 1.4), (r * 0.3, r * 0.3, r * 0.12), 4, 3)
    return finish(p, name, material)


def nursery(material, name):
    p = kit.PartBuilder()
    for x, y in _corners(0.66):
        # Leaf cradle: a flat bed with a raised rim of two curled leaves.
        p.sphere("leaf", "root", (x, y, 0.015), (0.2, 0.16, 0.015), 8, 3)
        p.limb("grass_dark", "root", (x - 0.17, y + 0.1, 0.03), (x + 0.17, y + 0.12, 0.05), 0.03, 0.02, 5)
        p.limb("grass_dark", "root", (x - 0.15, y - 0.12, 0.03), (x + 0.16, y - 0.1, 0.045), 0.028, 0.018, 5)
    return finish(p, name, material)


def barracks(material, name):
    p = kit.PartBuilder()
    # Thorn palisade along two edges plus a seed-shell shield.
    for i in range(5):
        t = -0.8 + i * 0.4
        for x, y, lx, ly in ((t, 0.88, 0, 0.1), (-0.88, t, -0.1, 0)):
            p.limb("wood", "root", (x, y, 0), (x + lx, y + ly, 0.3 + 0.04 * (i % 2)), 0.04, 0.004, 5)
    p.sphere("seed", "root", (0.7, -0.7, 0.14), (0.04, 0.14, 0.16), 8, 5)
    p.sphere("soldier_accent", "root", (0.74, -0.7, 0.15), (0.012, 0.05, 0.05), 5, 3)
    return finish(p, name, material)


def queen_chamber(material, name):
    p = kit.PartBuilder()
    # Petal cushion at the back wall, the queen rests in front of it.
    for i in range(7):
        a = math.pi * (0.15 + 0.7 * i / 6)
        p.sphere("mushroom_cap" if i % 2 else "berry", "root",
                 (math.cos(a) * 0.45, 0.75 + math.sin(a) * 0.25 - 0.25, 0.05),
                 (0.16, 0.09, 0.04), 7, 3)
    # Amber-topped pillars in the corners.
    for x, y in _corners(1.15):
        p.limb("room_floor", "root", (x, y, 0), (x, y, 0.32), 0.07, 0.06, 6)
        p.sphere("queen_accent", "root", (x, y, 0.36), (0.07, 0.07, 0.06), 6, 4)
    return finish(p, name, material)


def scaffold(material, name):
    """Twig scaffold for a room under construction (A2.4). Unit footprint
    (-0.5..0.5) so the game stretches it over any room size."""
    p = kit.PartBuilder()
    h = 0.32
    corners = _corners(0.45)
    for x, y in corners:
        p.limb("wood", "root", (x, y, 0), (x, y, h), 0.025, 0.02, 5)
    # Cross bars along the four sides, and a lashing knot of leaf.
    order = [corners[0], corners[1], corners[3], corners[2], corners[0]]
    for (ax, ay), (bx, by) in zip(order, order[1:]):
        p.limb("wood", "root", (ax, ay, h), (bx, by, h), 0.018, 0.018, 4)
        p.limb("wood", "root", (ax, ay, 0.04), (bx, by, h * 0.8), 0.012, 0.012, 4)
    for x, y in corners:
        p.sphere("leaf", "root", (x, y, h), (0.035, 0.035, 0.025), 5, 3)
    return finish(p, name, material)
