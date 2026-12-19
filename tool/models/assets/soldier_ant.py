"""Soldier ant (asset task A1.3).

Worker rig and gait with a much bigger head, long red mandibles, a red
brow plate, thorax spines and a red accent band, so defenders read apart
from workers by shape and colour (A6.1). Faces +X,
feet on z = 0; the game shows it at the worker's scale.
"""

import math

from mathutils import Quaternion

from assets import worker_ant as worker
from lib import kit

NAME = "soldier_ant"
BUDGET = {
    "tris": 850,
    "bones": 16,
    "animations": ["idle", "walk", "attack", "hit", "die"],
    "nodes": [],
}


HEAD = 1.6


def build_mesh(material):
    # A6.1: at 24 px the soldier must not read as a worker, so the head is
    # clearly the widest part and the jaws are red, long and open.
    p = worker.build_parts(
        accent="soldier_accent", head_scale=HEAD, mandible_scale=2.3,
        mandible="soldier_accent", mandible_spread=0.04)
    # Red brow plate on top of the head: armour, and a light patch that
    # keeps the head's outline readable on dark panels.
    top = 0.16 + 0.066 * HEAD
    p.sphere("soldier_accent", "head", (0.135, 0, top - 0.016),
             (0.085, 0.1, 0.026), 7, 3)
    # Thorax spines break the smooth worker back line.
    for s in (1, -1):
        p.limb("ant_shell_light", "thorax", (-0.01, 0.02 * s, 0.17),
               (-0.04, 0.045 * s, 0.235), 0.013, 0.003, 4)
    return p.to_object(NAME, material)


def add_actions(rig):
    def idle(t):
        a = t * kit.TAU
        # Alert stance: head sweeps wider than a worker's.
        return {
            "head": kit.armature_rotation(rig, "head", (0, 0, 1), math.sin(a) * 0.2)
            @ worker.head_pitch(rig, -0.08),
        }

    def walk(t):
        return worker.gait(rig, t, stride=0.4, lift=0.3)

    def attack(t):
        a = t * kit.TAU
        # Lunge: thorax pushes forward, head snaps down to bite.
        lunge = max(0.0, math.sin(a))
        poses = {
            "head": worker.head_pitch(rig, -0.25 + lunge * 0.6),
            "thorax": (
                kit.armature_rotation(rig, "thorax", (0, 1, 0), lunge * 0.12),
                worker.body_offset(rig, "thorax", (lunge * 0.04, 0, -lunge * 0.01)),
            ),
        }
        for side, s in worker.SIDES:
            poses[f"leg_{side}1_upper"] = worker.leg_pose(
                rig, f"{side}1", s, lunge * 0.3, lunge * 0.2)
        return poses

    def hit(t):
        jolt = math.sin(t * kit.TAU) if t < 0.5 else 0.0
        return {
            "thorax": (
                Quaternion(),
                worker.body_offset(rig, "thorax", (-jolt * 0.04, 0, jolt * 0.01)),
            ),
            "head": worker.head_pitch(rig, -jolt * 0.3),
        }

    kit.Action(rig, "idle", 24).loop(idle)
    kit.Action(rig, "walk", 12).loop(walk)
    kit.Action(rig, "attack", 16).loop(attack)
    kit.Action(rig, "hit", 10).loop(hit)

    # Die: one-shot, the body sinks and the legs fold in.
    die = kit.Action(rig, "die", 20)
    for f in range(0, 21, 2):
        k = f / 20
        poses = {
            "thorax": (Quaternion(), worker.body_offset(rig, "thorax", (0, 0, -k * 0.09))),
            "head": worker.head_pitch(rig, k * 0.4),
        }
        for leg, _x, _reach in worker.LEGS:
            for side, s in worker.SIDES:
                poses[f"leg_{side}{leg}_upper"] = worker.leg_pose(
                    rig, f"{side}{leg}", s, 0, k * 0.9)
        die.key(f, poses)
    die.finish()


def build(material):
    mesh = build_mesh(material)
    rig = kit.build_armature(NAME, worker.bones())
    kit.bind(mesh, rig)
    # Same socket as the worker, pushed out with the bigger head so carried
    # items sit at the jaw tips instead of inside the head (A1.6).
    kit.add_socket(rig, "socket_mandible", "head", (0, 0.06 * HEAD, -0.03))
    add_actions(rig)
    return rig
