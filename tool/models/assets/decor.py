"""Chapter 1 surface decor (asset task A2.5).

Small statics scattered on grass cells: a grass tuft, a pebble cluster
and a daisy. Each fits well inside a quarter cell and sits on z = 0, so
several can share a cell without touching the ants' path. Same one-bone
setup as the resource piles (assets/props.py).
"""

import math

from assets.props import finish
from lib import kit


def grass_tuft(material, name):
    p = kit.PartBuilder()
    # Tapered blades fanning out, two greens so the tuft has depth.
    for i in range(7):
        a = i * 2.4
        lean = 0.05 + (i % 3) * 0.025
        h = 0.13 + (i * 37 % 5) * 0.018
        base = (math.cos(a) * 0.02, math.sin(a) * 0.02, 0)
        tip = (math.cos(a) * lean, math.sin(a) * lean, h)
        p.limb("grass" if i % 2 else "grass_dark", "root", base, tip, 0.014, 0.002, 3)
    return finish(p, name, material)


def pebbles(material, name):
    p = kit.PartBuilder()
    for x, y, r, swatch in ((0, 0, 0.055, "rock"), (0.07, 0.03, 0.035, "rock_dark"),
                            (-0.05, 0.05, 0.03, "rock"), (0.02, -0.06, 0.025, "rock_dark")):
        p.sphere(swatch, "root", (x, y, r * 0.55), (r, r * 0.85, r * 0.6), 6, 4)
    return finish(p, name, material)


def daisy(material, name):
    p = kit.PartBuilder()
    head = (0.01, 0, 0.17)
    p.limb("grass_dark", "root", (0, 0, 0), head, 0.008, 0.006, 4)
    p.sphere("leaf", "root", (0.03, 0.01, 0.05), (0.035, 0.015, 0.006), 5, 3)
    for i in range(6):
        a = i * math.pi / 3
        p.sphere("brood_white", "root",
                 (head[0] + math.cos(a) * 0.028, head[1] + math.sin(a) * 0.028, head[2]),
                 (0.022, 0.011, 0.005), 5, 3)
    p.sphere("highlight", "root", (head[0], head[1], head[2] + 0.006), (0.014, 0.014, 0.008), 5, 3)
    return finish(p, name, material)
