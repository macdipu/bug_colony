"""Chapter 1 surface decor (asset task A2.5).

Small statics scattered on grass cells: a grass tuft, a pebble cluster
and a daisy. Each fits well inside a quarter cell and sits on z = 0, so
several can share a cell without touching the ants' path. Same one-bone
setup as the resource piles (assets/props.py).
"""

import math

from assets.props import finish
from lib import kit

# Decor is a few centimetres across, so occlusion rays stay short.
AO = 0.05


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
    return finish(p, name, material, ao=AO)


def pebbles(material, name):
    p = kit.PartBuilder()
    for x, y, r, swatch in ((0, 0, 0.055, "rock"), (0.07, 0.03, 0.035, "rock_dark"),
                            (-0.05, 0.05, 0.03, "rock"), (0.02, -0.06, 0.025, "rock_dark")):
        p.sphere(swatch, "root", (x, y, r * 0.55), (r, r * 0.85, r * 0.6), 6, 4)
    return finish(p, name, material, ao=AO)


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
    return finish(p, name, material, ao=AO)


# Chapter 2, Mushroom Forest (A4.1).

def mushroom(material, name):
    p = kit.PartBuilder()
    p.limb("mushroom_stem", "root", (0, 0, 0), (0.01, 0, 0.16), 0.04, 0.032, 7)
    p.sphere("mushroom_cap", "root", (0.01, 0, 0.17), (0.12, 0.12, 0.065), 10, 5)
    # White spots on the cap so it reads as a toadstool at phone size.
    for a, r in ((0.3, 0.07), (2.2, 0.08), (4.1, 0.06), (5.4, 0.04)):
        p.sphere("mushroom_stem", "root",
                 (0.01 + math.cos(a) * r, math.sin(a) * r, 0.17 + 0.065 * (1 - (r / 0.12) ** 2) ** 0.5),
                 (0.018, 0.018, 0.006), 5, 3)
    return finish(p, name, material, ao=AO)


def moss(material, name):
    p = kit.PartBuilder()
    for x, y, r in ((0, 0, 0.09), (0.08, 0.05, 0.06), (-0.07, 0.04, 0.05), (0.02, -0.08, 0.055)):
        p.sphere("moss", "root", (x, y, r * 0.25), (r, r * 0.9, r * 0.4), 7, 3)
    return finish(p, name, material, ao=AO)


# Chapter 3, Rocky Underground (A4.2).

def boulder(material, name):
    p = kit.PartBuilder()
    p.sphere("rock", "root", (0, 0, 0.09), (0.15, 0.12, 0.11), 7, 5)
    p.sphere("rock_dark", "root", (0.12, 0.08, 0.05), (0.07, 0.06, 0.055), 6, 4)
    p.sphere("rock_dark", "root", (-0.1, -0.09, 0.04), (0.05, 0.05, 0.04), 5, 3)
    return finish(p, name, material, ao=AO)


def crystal(material, name):
    p = kit.PartBuilder()
    # Six-sided spikes leaning out of one base; light tips catch the eye.
    for i, (lean, h, r) in enumerate(((0.0, 0.26, 0.04), (0.08, 0.19, 0.03),
                                       (0.07, 0.15, 0.028), (0.09, 0.12, 0.022))):
        a = i * 2.1
        tip = (math.cos(a) * lean, math.sin(a) * lean, h)
        p.limb("crystal", "root", (0, 0, 0), tip, r, 0.002, 6)
        p.limb("crystal_light", "root",
               tuple(t * 0.75 for t in tip), tip, r * 0.3, 0.001, 6)
    return finish(p, name, material, ao=AO)


def roots(material, name):
    p = kit.PartBuilder()
    # A few gnarled root segments snaking over the floor.
    for path in (((-0.2, -0.05, 0.02), (-0.05, 0.03, 0.05), (0.1, -0.02, 0.03), (0.22, 0.06, 0.01)),
                 ((-0.12, 0.15, 0.01), (0.0, 0.05, 0.04), (0.08, -0.12, 0.02))):
        for a, b in zip(path, path[1:]):
            p.limb("root", "root", a, b, 0.022, 0.016, 5)
    return finish(p, name, material, ao=AO)
