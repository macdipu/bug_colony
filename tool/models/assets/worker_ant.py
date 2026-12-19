"""Worker ant (asset tasks A1.1, A1.2).

Stylised "toy diorama" ant: big head, glossy dark shell, amber accent band
on the abdomen so the role reads by colour and by shape (soldiers get a
bigger head and mandibles, the queen a long abdomen).

Faces +X, feet on z = 0, about 0.55 units long (a grid cell is 1 unit).
15 deform bones; flame_3d allows at most 16 joints per surface.
"""

import math

from mathutils import Quaternion, Vector

from lib import kit

NAME = "worker_ant"
ACCENT = "worker_accent"
BUDGET = {
    "tris": 800,
    "bones": 16,
    "animations": ["idle", "walk", "carry", "dig", "build"],
    "nodes": ["socket_mandible"],
}

HIP_Z = 0.12
# (id, x of hip, forward reach of the foot)
LEGS = [("1", 0.04, 0.13), ("2", 0.0, 0.0), ("3", -0.04, -0.14)]
SIDES = [("L", 1.0), ("R", -1.0)]
# Tripod gait: these legs move together, the others half a cycle later.
TRIPOD_A = {"L1", "R2", "L3"}


def leg_points(x, reach, s):
    hip = Vector((x, 0.035 * s, HIP_Z))
    knee = Vector((x + reach * 0.45, 0.12 * s, 0.165))
    foot = Vector((x + reach, 0.2 * s, 0.0))
    return hip, knee, foot


def bones():
    out = [
        ("thorax", (-0.04, 0, 0.13), (0.05, 0, 0.13), None),
        ("head", (0.06, 0, 0.145), (0.17, 0, 0.155), "thorax"),
        ("abdomen", (-0.06, 0, 0.15), (-0.28, 0, 0.165), "thorax"),
    ]
    for leg, x, reach in LEGS:
        for side, s in SIDES:
            hip, knee, foot = leg_points(x, reach, s)
            out.append((f"leg_{side}{leg}_upper", hip, knee, "thorax"))
            out.append((f"leg_{side}{leg}_lower", knee, foot,
                        f"leg_{side}{leg}_upper"))
    return out


def build_mesh(material, **variant):
    return build_parts(**variant).to_object(NAME, material)


def build_parts(accent=ACCENT, head_scale=1.0, mandible_scale=1.0,
                abdomen_scale=1.0, shell="ant_shell", mandible="ant_shell_light",
                mandible_spread=0.008):
    """Worker body parts; soldier and queen reuse it with other scales.

    shell and mandible are palette swatches: a role can change its body or
    jaw colour while the worker (and the app icon made from it) stays as is.
    """
    p = kit.PartBuilder()
    hs = head_scale
    # Abdomen with an accent band, petiole, thorax.
    ab = abdomen_scale
    p.sphere(shell, "abdomen", (-0.18 * ab, 0, 0.165), (0.11 * ab, 0.082, 0.085), 9, 6)
    p.sphere(accent, "abdomen", (-0.14 * ab, 0, 0.167), (0.03, 0.087, 0.09), 9, 4)
    p.sphere("ant_shell_light", "thorax", (-0.065, 0, 0.14), (0.028, 0.025, 0.025), 6, 4)
    p.sphere(shell, "thorax", (0, 0, 0.135), (0.065, 0.042, 0.047), 8, 6)
    # Head, eyes, mandibles, antennae.
    p.sphere(shell, "head", (0.125, 0, 0.16), (0.07 * hs, 0.074 * hs, 0.066 * hs), 9, 6)
    # Face features sit on the head's surface, so they move out with hs.
    hx, hz = 0.125, 0.16
    for s in (1, -1):
        ey = 0.056 * hs * s
        p.sphere("ant_eye", "head", (hx + 0.035 * hs, ey, hz + 0.02 * hs),
                 (0.024, 0.02, 0.026), 6, 4)
        # Catch-light dot makes the face read at phone size.
        p.sphere("brood_white", "head", (hx + 0.053 * hs, ey * 1.02, hz + 0.03 * hs),
                 (0.007, 0.007, 0.007), 4, 3)
        ms = mandible_scale
        mx, mz = hx + 0.045 * hs, hz - 0.03 * hs
        p.limb(mandible, "head", (mx, 0.03 * s, mz),
               (mx + 0.055 * ms, mandible_spread * s, mz - 0.012), 0.013 * ms, 0.004, 4)
        base = (hx + 0.025 * hs, 0.035 * s, hz + 0.05 * hs)
        elbow = (base[0] + 0.02, 0.075 * s, base[2] + 0.09)
        p.limb("ant_leg", "head", base, elbow, 0.01, 0.008, 4)
        p.limb("ant_leg", "head", elbow, (elbow[0] + 0.1, 0.11 * s, elbow[2] + 0.03),
               0.008, 0.006, 4)
    # Legs.
    for leg, x, reach in LEGS:
        for side, s in SIDES:
            hip, knee, foot = leg_points(x, reach, s)
            p.limb("ant_leg", f"leg_{side}{leg}_upper", hip, knee, 0.018, 0.014)
            p.limb("ant_leg", f"leg_{side}{leg}_lower", knee, foot, 0.014, 0.007)
    return p


def leg_pose(rig, name, s, swing, lift):
    """swing: radians forward around world Z; lift: radians up."""
    upper = f"leg_{name}_upper"
    q_swing = Quaternion(Vector((0, 0, 1)), swing * s)
    q_lift = Quaternion(Vector((1, 0, 0)), lift * s)
    rest = rig.data.bones[upper].matrix_local.to_quaternion()
    return rest.inverted() @ (q_lift @ q_swing) @ rest


def body_offset(rig, bone, world):
    rest = rig.data.bones[bone].matrix_local.to_quaternion()
    return rest.inverted() @ Vector(world)


def gait(rig, t, stride=0.38, lift=0.32):
    poses = {}
    for leg, _x, _reach in LEGS:
        for side, s in SIDES:
            name = f"{side}{leg}"
            phase = t if name in TRIPOD_A else t + 0.5
            angle = phase * kit.TAU
            swing = math.sin(angle) * stride
            # Lift only while the leg swings forward (cos > 0).
            up = max(0.0, math.cos(angle)) * lift
            poses[f"leg_{name}_upper"] = leg_pose(rig, name, s, swing, up)
    bob = abs(math.sin(t * kit.TAU * 2)) * 0.01
    poses["thorax"] = (Quaternion(), body_offset(rig, "thorax", (0, 0, bob)))
    return poses


def head_pitch(rig, angle):
    """Positive tips the head down."""
    return kit.armature_rotation(rig, "head", (0, 1, 0), angle)


def add_actions(rig):
    def idle(t):
        a = t * kit.TAU
        return {
            "head": kit.armature_rotation(rig, "head", (0, 0, 1), math.sin(a) * 0.12),
            "abdomen": kit.armature_rotation(rig, "abdomen", (0, 1, 0), math.sin(a * 2) * 0.05),
        }

    def walk(t):
        poses = gait(rig, t)
        poses["abdomen"] = kit.armature_rotation(
            rig, "abdomen", (0, 0, 1), math.sin(t * kit.TAU) * 0.06)
        return poses

    def carry(t):
        poses = gait(rig, t, stride=0.3, lift=0.26)
        poses["head"] = head_pitch(rig, -0.28)
        return poses

    def dig(t):
        a = t * kit.TAU
        poses = {"head": head_pitch(rig, 0.25 + math.sin(a) * 0.25)}
        for side, s in SIDES:
            # Front legs scrape alternately.
            phase = a if side == "L" else a + math.pi
            poses[f"leg_{side}1_upper"] = leg_pose(
                rig, f"{side}1", s, math.sin(phase) * 0.5, 0.35 + math.cos(phase) * 0.25)
        bob = (math.sin(a) * 0.5 + 0.5) * 0.015
        poses["thorax"] = (
            kit.armature_rotation(rig, "thorax", (0, 1, 0), 0.08),
            body_offset(rig, "thorax", (0, 0, -bob)),
        )
        return poses

    def build(t):
        a = t * kit.TAU
        poses = {
            "head": kit.armature_rotation(rig, "head", (0, 0, 1), math.sin(a) * 0.3)
            @ head_pitch(rig, 0.2),
        }
        poses["thorax"] = (Quaternion(), body_offset(rig, "thorax", (0, 0, abs(math.sin(a)) * 0.012)))
        return poses

    kit.Action(rig, "idle", 24).loop(idle)
    kit.Action(rig, "walk", 12).loop(walk)
    kit.Action(rig, "carry", 14).loop(carry)
    kit.Action(rig, "dig", 12).loop(dig)
    kit.Action(rig, "build", 16).loop(build)


def build(material):
    mesh = build_mesh(material)
    rig = kit.build_armature(NAME, bones())
    kit.bind(mesh, rig)
    kit.add_socket(rig, "socket_mandible", "head", (0, 0.06, -0.03))
    add_actions(rig)
    return rig
