"""Room dressing (asset task A2.3).

One prop set per room type, centred on the room's footprint (cell = 1
unit, origin at the footprint centre, floor at z = 0). Each room gets a
shell (packed-earth banks rounding its four corners, see _shell) and one
tall shape that names it at phone size, also in greyscale (A6.1):
storage = goods heaps, nursery = white-lined leaf cradles, barracks =
thorn palisade with a seed shield, queen chamber = petal throne between
amber pillars. Props hug the corners and edges so the middle stays clear
for ants and brood.
"""

import math

from mathutils import Matrix, Vector

from assets.props import finish
from lib import kit

# No baked occlusion in rooms: with per-face darkening the bank ends and
# the shield behind its boss turned into dark blotches, not soft shade.
AO = None


def _corners(half):
    return [(sx * half, sy * half) for sx in (1, -1) for sy in (1, -1)]


def _shell(p, half, span, depth, height, steps=6):
    """Packed-earth banks in the four corners of a room.

    Rooms are dug out of soil, so the soil blocks around them already are
    the walls; the banks round the inside corners so a room reads as a
    chamber, not a wide tunnel. The middle of each edge stays open, where
    tunnels usually join. Each bank runs `span` along both walls from the
    corner; its wall side follows the square footprint edge, its foot an
    arc `depth` in from the wall at the ends (thicker in the corner). The
    wall-facing side is closed too: the portraits show rooms without the
    soil around them.
    """
    for sx, sy in ((1, 1), (-1, 1), (-1, -1), (1, -1)):
        cx, cy = sx * (half - span), sy * (half - span)
        rings = []
        for i in range(steps + 1):
            t = i / steps
            a = t * math.pi / 2
            dx, dy = sx * math.cos(a), sy * math.sin(a)
            # Distance from the arc centre to the square wall along (dx, dy).
            wall = span / max(math.cos(a), math.sin(a))
            foot = span - depth
            # Lower at the ends so each bank blends into the open edges.
            h = height * (0.45 + 0.55 * math.sin(math.pi * t))
            rings.append([
                p.bm.verts.new((cx + dx * foot, cy + dy * foot, 0.0)),
                p.bm.verts.new((cx + dx * (wall - depth * 0.45), cy + dy * (wall - depth * 0.45), h * 0.8)),
                p.bm.verts.new((cx + dx * wall, cy + dy * wall, h)),
                p.bm.verts.new((cx + dx * wall, cy + dy * wall, 0.0)),
            ])
        for r0, r1 in zip(rings, rings[1:]):
            for j in range(3):
                quad = [r0[j], r0[j + 1], r1[j + 1], r1[j]]
                # Wind so faces point out of the bank for either corner.
                if sx * sy < 0:
                    quad.reverse()
                p.bm.faces.new(quad)
        for ring in (rings[0], rings[-1]):
            p.bm.faces.new(ring[::-1] if sx * sy > 0 else ring)
        verts = [v for r in rings for v in r]
        p._finish(verts, "soil", "root", Matrix.Identity(4), False)


def _shard(p, base, lean, h, r):
    x, y = base
    tip = (x + lean * 0.12, y + lean * 0.06, h)
    p.limb("amber", "root", (x, y, 0), tip, r, 0.01, 5)
    mid = tuple(a * 0.7 + b * 0.3 for a, b in zip(tip, (x, y, 0)))
    p.limb("highlight", "root", mid, tip, r * 0.35, 0.005, 4)


def storage(material, name):
    p = kit.PartBuilder()
    _shell(p, 1.5, 0.9, 0.3, 0.26)
    (ax, ay), (bx, by), (cx, cy), (dx, dy) = _corners(0.9)
    # Goods heaps are the storage room's signature: each corner holds a
    # different good, piled high so the room reads as "full".
    # Crumb mound with a berry on top.
    for ox, oy, r in ((0, 0, 0.4), (0.3, -0.14, 0.23), (-0.16, 0.3, 0.22)):
        p.sphere("food_crumb", "root", (ax - ox, ay - oy, r * 0.75), (r, r, r * 0.95), 7, 4)
    p.sphere("berry", "root", (ax, ay, 0.76), (0.15, 0.15, 0.14), 7, 4)
    # Log pyramid: 4, 3, 2 and 1 twigs, a woodpile from any side.
    for layer, count in enumerate((4, 3, 2, 1)):
        for i in range(count):
            y = by + 0.17 * (i - (count - 1) / 2)
            z = 0.085 + layer * 0.15
            p.limb("wood", "root", (bx - 0.4, y, z), (bx + 0.34, y, z), 0.085, 0.08, 5)
    # Leaf stack.
    for i in range(5):
        p.sphere("leaf", "root", (cx, cy, 0.04 + i * 0.08),
                 (0.42 - i * 0.035, 0.3 - i * 0.018, 0.035), 8, 3)
    # Amber shards, the same shape as the amber pile (A6.1).
    for base, lean, h, r in (((dx, dy), 0.0, 0.8, 0.15), ((dx - 0.26, dy + 0.06), 0.7, 0.5, 0.12),
                             ((dx + 0.05, dy + 0.26), -0.6, 0.45, 0.11)):
        _shard(p, base, lean, h, r)
    return finish(p, name, material, ao=AO)


def nursery(material, name):
    p = kit.PartBuilder()
    _shell(p, 1.0, 0.6, 0.22, 0.22)
    for x, y in _corners(0.55):
        # Leaf cradle: soft white lining in a leaf bed, with a tall curled
        # leaf hood on the wall side. White is the brightest value on the
        # room floor, so it names the nursery even in greyscale.
        sx, sy = (1 if x > 0 else -1), (1 if y > 0 else -1)
        p.sphere("leaf", "root", (x, y, 0.02), (0.27, 0.25, 0.025), 8, 3)
        p.sphere("brood_white", "root", (x, y, 0.06), (0.19, 0.18, 0.06), 8, 3)
        tilt = Vector((sx, sy, 0)).normalized()
        rot = Vector((0, 0, 1)).rotation_difference(Vector((-tilt.x * 0.5, -tilt.y * 0.5, 1)))
        yaw = Matrix.Rotation(math.atan2(sy, sx) + math.pi / 2, 4, "Z")
        p.sphere("leaf", "root", (x + sx * 0.17, y + sy * 0.15, 0.3), (0.28, 0.04, 0.32), 8, 4,
                 rotation=(rot.to_matrix().to_4x4() @ yaw).to_quaternion())
        p.limb("grass_dark", "root", (x + sx * 0.14, y + sy * 0.12, 0.02),
               (x + sx * 0.15, y + sy * 0.14, 0.52), 0.03, 0.008, 4)
    return finish(p, name, material, ao=AO)


def barracks(material, name):
    p = kit.PartBuilder()
    _shell(p, 1.0, 0.6, 0.22, 0.22)
    # Tall thorn palisade along the two back edges, lashed with a rail.
    for i in range(5):
        t = -0.8 + i * 0.4
        for x, y, lx, ly in ((t, 0.86, 0, 0.08), (-0.86, t, -0.08, 0)):
            p.limb("wood", "root", (x, y, 0), (x + lx, y + ly, 0.85 + 0.1 * (i % 2)), 0.09, 0.005, 5)
    p.limb("wood", "root", (-0.86, 0.84, 0.3), (0.82, 0.84, 0.3), 0.03, 0.03, 4)
    p.limb("wood", "root", (-0.84, 0.86, 0.3), (-0.84, -0.82, 0.3), 0.03, 0.03, 4)
    # Upright seed-shell shield with a red boss, and crossed thorn spears.
    face = Matrix.Rotation(math.radians(-45), 4, "Z").to_quaternion()
    p.sphere("seed", "root", (0.58, -0.58, 0.34), (0.08, 0.26, 0.34), 8, 5, rotation=face)
    p.sphere("soldier_accent", "root", (0.645, -0.645, 0.36), (0.03, 0.11, 0.11), 6, 3, rotation=face)
    for a, b in (((0.25, -0.8, 0), (0.8, -0.25, 0.68)), ((0.8, -0.8, 0), (0.25, -0.25, 0.68))):
        p.limb("wood", "root", a, b, 0.03, 0.005, 4)
    return finish(p, name, material, ao=AO)


def queen_chamber(material, name):
    p = kit.PartBuilder()
    _shell(p, 1.5, 0.9, 0.3, 0.26)
    # Petal throne at the back wall, the queen rests in front of it: a
    # raised gold cushion with a fan of upright petals as a backrest.
    p.sphere("queen_accent", "root", (0, 0.78, 0.12), (0.55, 0.35, 0.15), 9, 4)
    for i in range(7):
        a = math.pi * (0.1 + 0.8 * i / 6)
        x, y = math.cos(a) * 0.52, 0.74 + math.sin(a) * 0.3
        yaw = Matrix.Rotation(a + math.pi / 2, 4, "Z")
        lean = Matrix.Rotation(math.radians(-20), 4, "X")
        p.sphere("mushroom_cap" if i % 2 else "berry", "root", (x, y, 0.36),
                 (0.15, 0.045, 0.36), 6, 4, rotation=(yaw @ lean).to_quaternion())
    # Tall amber-topped pillars in the corners.
    for x, y in _corners(1.15):
        p.limb("room_floor", "root", (x, y, 0), (x, y, 1.0), 0.13, 0.11, 6)
        p.sphere("queen_accent", "root", (x, y, 1.1), (0.17, 0.17, 0.14), 7, 4)
    return finish(p, name, material, ao=AO)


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
    return finish(p, name, material, ao=AO)
