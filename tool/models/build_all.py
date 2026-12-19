"""Builds every 3D asset (ADR-0003). Run through scripts/gen_assets.sh:

  blender --background --factory-startup --python tool/models/build_all.py \
      -- [--out assets/models] [--only worker_ant]

Refuses to run on a Blender other than BLENDER_VERSION, exports one .glb per
asset module, then checks each file against the module's BUDGET.
"""

import importlib
import json
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import bpy  # noqa: E402

from lib import kit, palette  # noqa: E402

ASSETS = [
    "test_cube", "worker_ant", "soldier_ant", "queen_ant", "spider", "egg", "larva", "pupa",
    "food_pile", "wood_pile", "leaves_pile", "amber_pile",
    "grass_tuft", "pebbles", "daisy", "mushroom", "moss", "boulder", "crystal",
    "roots", "room_storage", "room_nursery", "room_barracks", "room_queen_chamber",
    "carried_food", "carried_wood", "carried_leaves", "carried_amber",
    "scaffold",
]


def args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out, only = os.path.join(HERE, "..", "..", "assets", "models"), None
    i = 0
    while i < len(argv):
        if argv[i] == "--out":
            out = argv[i + 1]
            i += 1
        elif argv[i] == "--only":
            only = argv[i + 1]
            i += 1
        i += 1
    return os.path.abspath(out), only


def check_version():
    want = open(os.path.join(HERE, "BLENDER_VERSION")).read().strip()
    have = ".".join(str(n) for n in bpy.app.version)
    if have != want:
        sys.exit(f"Blender {have} found, {want} required (tool/models/BLENDER_VERSION)")


def read_glb(path):
    with open(path, "rb") as f:
        data = f.read()
    magic, _version, _length = struct.unpack_from("<III", data, 0)
    assert magic == 0x46546C67, "not a GLB"
    length, kind = struct.unpack_from("<II", data, 12)
    assert kind == 0x4E4F534A, "first chunk is not JSON"
    return json.loads(data[20:20 + length])


def canonicalize(path):
    """Sorts each primitive's triangles into a fixed order.

    Blender's glTF exporter emits identical vertices but a varying triangle
    order between runs; sorting (with each triangle rotated to start at its
    lowest index, which keeps winding) makes re-exports byte-identical.
    """
    with open(path, "rb") as f:
        data = bytearray(f.read())
    json_len = struct.unpack_from("<I", data, 12)[0]
    gltf = json.loads(data[20:20 + json_len])
    bin_start = 20 + json_len + 8
    for mesh in gltf.get("meshes", []):
        for prim in mesh["primitives"]:
            idx = prim.get("indices")
            if idx is None or prim.get("mode", 4) != 4:
                continue
            acc = gltf["accessors"][idx]
            view = gltf["bufferViews"][acc["bufferView"]]
            fmt = {5121: "B", 5123: "H", 5125: "I"}[acc["componentType"]]
            size = struct.calcsize(fmt)
            start = bin_start + view.get("byteOffset", 0) + acc.get("byteOffset", 0)
            count = acc["count"]
            values = struct.unpack_from(f"<{count}{fmt}", data, start)
            tris = []
            for i in range(0, count, 3):
                t = values[i:i + 3]
                k = t.index(min(t))
                tris.append(t[k:] + t[:k])
            tris.sort()
            flat = [v for t in tris for v in t]
            struct.pack_into(f"<{count}{fmt}", data, start, *flat)
            assert size * count <= view["byteLength"]
            # Normals carry ~1e-5 float noise between runs; snapping them to
            # a 1/4096 grid (invisible in shading) makes them stable too.
            normal = prim["attributes"].get("NORMAL")
            if normal is not None:
                nacc = gltf["accessors"][normal]
                nview = gltf["bufferViews"][nacc["bufferView"]]
                nstart = bin_start + nview.get("byteOffset", 0) + nacc.get("byteOffset", 0)
                n = nacc["count"] * 3
                vals = struct.unpack_from(f"<{n}f", data, nstart)
                snapped = [round(v * 4096) / 4096 for v in vals]
                struct.pack_into(f"<{n}f", data, nstart, *snapped)
    with open(path, "wb") as f:
        f.write(data)


def stats(gltf):
    tris = 0
    for mesh in gltf.get("meshes", []):
        for prim in mesh["primitives"]:
            if prim.get("mode", 4) != 4:
                continue
            idx = prim.get("indices")
            count = gltf["accessors"][idx]["count"] if idx is not None else \
                gltf["accessors"][prim["attributes"]["POSITION"]]["count"]
            tris += count // 3
    bones = max((len(s["joints"]) for s in gltf.get("skins", [])), default=0)
    return {
        "tris": tris,
        "bones": bones,
        "materials": len(gltf.get("materials", [])),
        "primitives": sum(len(m["primitives"]) for m in gltf.get("meshes", [])),
        "animations": sorted(a.get("name", "") for a in gltf.get("animations", [])),
        "nodes": sorted(n.get("name", "") for n in gltf.get("nodes", [])),
    }


def check(name, budget, s):
    errors = []
    if s["tris"] > budget["tris"]:
        errors.append(f"{s['tris']} tris > {budget['tris']}")
    if s["bones"] > budget["bones"]:
        errors.append(f"{s['bones']} bones > {budget['bones']}")
    if s["materials"] > 1:
        errors.append(f"{s['materials']} materials (palette only, want 1)")
    for anim in budget["animations"]:
        if anim not in s["animations"]:
            errors.append(f"missing animation '{anim}'")
    for node in budget["nodes"]:
        if node not in s["nodes"]:
            errors.append(f"missing node '{node}'")
    return [f"{name}: {e}" for e in errors]


def main():
    check_version()
    out, only = args()
    os.makedirs(out, exist_ok=True)
    png = palette.write(out)
    report, errors = {}, []
    for name in ASSETS:
        if only and name != only:
            continue
        module = importlib.import_module(f"assets.{name}")
        kit.reset_scene()
        material = kit.palette_material(png)
        module.build(material)
        path = os.path.join(out, f"{module.NAME}.glb")
        kit.export_glb(path)
        canonicalize(path)
        s = stats(read_glb(path))
        report[name] = s
        errors += check(name, module.BUDGET, s)
        print(f"[models] {name}: {s['tris']} tris, {s['bones']} bones, "
              f"{s['primitives']} primitives, anims {s['animations']}")
    with open(os.path.join(out, "models_report.json"), "w", newline="\n") as f:
        json.dump(report, f, indent=2, sort_keys=True)
        f.write("\n")
    if errors:
        print("\n".join("[models] FAIL " + e for e in errors))
        sys.exit(1)
    print("[models] all budgets OK")


try:
    main()
except SystemExit as e:
    # Blender ignores the script's exit code unless we force it.
    if e.code:
        os._exit(e.code if isinstance(e.code, int) else 1)
    raise
