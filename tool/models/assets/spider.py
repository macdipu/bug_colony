"""Predator spider (asset task A3.3).

Hunched body, big round abdomen with a yellow warning mark, four eyes with
catch-lights, long bent legs: unmistakably the threat, but toy-like rather
than creepy so it fits a casual game.

Faces +X, feet on z = 0, legs span about one grid cell. 10 bones: body,
abdomen and one per leg (each leg's two segments move as a rigid bent
unit), well within flame_3d's 16 joints per surface.
"""

import math

from mathutils import Quaternion, Vector

from lib import kit

NAME = "spider"
BUDGET = {
    "tris": 1400,
    "bones": 16,
    "animations": ["idle", "walk", "attack", "hit", "die"],
    "nodes": [],
}

HIP_Z = 0.22
# (index, hip x, forward reach of the foot)
LEGS = [("1", 0.11, 0.32), ("2", 0.07, 0.12), ("3", 0.03, -0.1), ("4", -0.01, -0.3)]
SIDES = [("L", 1.0), ("R", -1.0)]
# Alternating tetrapod gait.
GROUP_A = {"L1", "R2", "L3", "R4"}


def leg_points(x, reach, s):
    hip = Vector((x, 0.06 * s, HIP_Z))
    knee = Vector((x + reach * 0.5, 0.28 * s, 0.42))
    foot = Vector((x + reach, 0.5 * s, 0.0))
    return hip, knee, foot


def bones():
    out = [
        ("body", (-0.02, 0, HIP_Z), (0.16, 0, HIP_Z), None),
        ("abdomen", (-0.04, 0, 0.26), (-0.44, 0, 0.3), "body"),
    ]
    for leg, x, reach in LEGS:
        for side, s in SIDES:
            hip, knee, _foot = leg_points(x, reach, s)
            out.append((f"leg_{side}{leg}", hip, knee, "body"))
    return out


def build_mesh(material):
    p = kit.PartBuilder()
    p.sphere("spider", "body", (0.07, 0, HIP_Z), (0.13, 0.11, 0.085), 10, 7)
    p.sphere("spider", "abdomen", (-0.25, 0, 0.3), (0.22, 0.19, 0.17), 12, 8)
    p.sphere("spider_mark", "abdomen", (-0.27, 0, 0.455), (0.09, 0.065, 0.03), 8, 4)
    for s in (1, -1):
        for ex, ey, ez, r in ((0.19, 0.035, 0.27, 0.022), (0.17, 0.07, 0.29, 0.016)):
            p.sphere("ant_eye", "body", (ex, ey * s, ez), (r, r, r), 6, 4)
            p.sphere("brood_white", "body", (ex + r * 0.7, ey * s * 1.05, ez + r * 0.5),
                     (0.006, 0.006, 0.006), 4, 3)
        # Fangs.
        p.limb("ant_shell_light", "body", (0.19, 0.03 * s, 0.19),
               (0.23, 0.018 * s, 0.12), 0.016, 0.004, 4)
    for leg, x, reach in LEGS:
        for side, s in SIDES:
            hip, knee, foot = leg_points(x, reach, s)
            bone = f"leg_{side}{leg}"
            p.limb("spider", bone, hip, knee, 0.024, 0.02)
            p.limb("spider", bone, knee, foot, 0.02, 0.008)
    return p.to_object(NAME, material)


def rel(rig, bone, q):
    """World-space rotation q expressed in the bone's rest frame."""
    rest = rig.data.bones[bone].matrix_local.to_quaternion()
    return rest.inverted() @ q @ rest


def leg(rig, name, s, swing, lift):
    """swing: radians forward around Z; lift: radians up (positive raises)."""
    q = Quaternion(Vector((1, 0, 0)), lift * s) @ Quaternion(Vector((0, 0, 1)), swing * s)
    return rel(rig, f"leg_{name}", q)


def body(rig, pitch=0.0, offset=(0, 0, 0)):
    """Positive pitch rears the front up."""
    rest = rig.data.bones["body"].matrix_local.to_quaternion()
    return (rel(rig, "body", Quaternion(Vector((0, 1, 0)), -pitch)),
            rest.inverted() @ Vector(offset))


def add_actions(rig):
    def walk(t):
        poses = {}
        for name, _x, _r in LEGS:
            for side, s in SIDES:
                n = f"{side}{name}"
                phase = (t if n in GROUP_A else t + 0.5) * kit.TAU
                poses[f"leg_{n}"] = leg(rig, n, s, math.sin(phase) * 0.3,
                                        max(0.0, math.cos(phase)) * 0.25)
        poses["body"] = body(rig, offset=(0, 0, abs(math.sin(t * kit.TAU * 2)) * 0.015))
        poses["abdomen"] = rel(rig, "abdomen", Quaternion(Vector((0, 0, 1)),
                                                        math.sin(t * kit.TAU) * 0.08))
        return poses

    def idle(t):
        a = t * kit.TAU
        return {
            "body": body(rig, offset=(0, 0, math.sin(a) * 0.008)),
            "abdomen": rel(rig, "abdomen", Quaternion(Vector((0, 1, 0)), math.sin(a) * 0.05)),
            # Front legs taste the air.
            "leg_L1": leg(rig, "L1", 1, 0, 0.12 + math.sin(a * 2) * 0.1),
            "leg_R1": leg(rig, "R1", -1, 0, 0.12 + math.sin(a * 2 + 1) * 0.1),
        }

    def attack(t):
        a = t * kit.TAU
        rear = (1 - math.cos(a)) * 0.5
        poses = {"body": body(rig, pitch=rear * 0.35, offset=(rear * 0.06, 0, rear * 0.03))}
        for side, s in SIDES:
            poses[f"leg_{side}1"] = leg(rig, f"{side}1", s, rear * 0.3, rear * 0.9)
            poses[f"leg_{side}2"] = leg(rig, f"{side}2", s, rear * 0.15, rear * 0.4)
        return poses

    def hit(t):
        a = t * kit.TAU
        jolt = math.sin(a) if t < 0.5 else 0.0
        return {"body": body(rig, pitch=-jolt * 0.15, offset=(-jolt * 0.05, 0, -jolt * 0.03))}

    kit.Action(rig, "idle", 32).loop(idle)
    kit.Action(rig, "walk", 16).loop(walk)
    kit.Action(rig, "attack", 20).loop(attack)
    kit.Action(rig, "hit", 10).loop(hit)

    # Die: one-shot, legs curl up over the body as it sinks.
    die = kit.Action(rig, "die", 20)
    for f in range(0, 21, 2):
        k = f / 20
        poses = {"body": body(rig, offset=(0, 0, -k * 0.12))}
        for name, _x, _r in LEGS:
            for side, s in SIDES:
                poses[f"leg_{side}{name}"] = leg(rig, f"{side}{name}", s, 0, k * 1.1)
        die.key(f, poses)
    die.finish()


def build(material):
    mesh = build_mesh(material)
    rig = kit.build_armature(NAME, bones())
    kit.bind(mesh, rig)
    add_actions(rig)
    return rig
