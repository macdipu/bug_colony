"""Renders portraits for the HUD and the Colony Collection (A5.2, A5.3).

  blender --background --factory-startup --python tool/branding/render_portraits.py \
      [-- --only storage,nursery]

Writes assets/portraits/<id>.png (256 px, transparent) from the generated
models; ids match collection entries and resource names. Run through
scripts/gen_branding.sh after models change.
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import render_lib  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MODELS = os.path.join(ROOT, "assets", "models")
OUT = os.path.join(ROOT, "assets", "portraits")
SIZE = 256

# id: (model, fill, elevation, floor). Rooms look down more and stand on
# their floor tile so the props read as a room; not too steep, so the
# tall identifying props show their silhouettes (A6.1).
PORTRAITS = {
    "worker": ("worker_ant", 0.95, 0.6, None),
    "soldier": ("soldier_ant", 0.95, 0.6, None),
    "queen": ("queen_ant", 0.95, 0.6, None),
    "brood": ("larva", 0.9, 0.8, None),
    "spider": ("spider", 0.95, 0.6, None),
    "storage": ("room_storage", 1.1, 0.7, (3, 3)),
    "nursery": ("room_nursery", 1.1, 0.7, (2, 2)),
    "barracks": ("room_barracks", 1.1, 0.7, (2, 2)),
    "queenChamber": ("room_queen_chamber", 1.1, 0.7, (3, 3)),
    "food": ("food_pile", 1.0, 0.8, None),
    "wood": ("wood_pile", 1.0, 0.8, None),
    "leaves": ("leaves_pile", 1.0, 1.0, None),
    "amber": ("amber_pile", 1.0, 0.8, None),
}

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
# EEVEE output differs by a few bits between runs, so re-render only the
# portraits whose models changed.
only = set(argv[argv.index("--only") + 1].split(",")) if "--only" in argv else None

os.makedirs(OUT, exist_ok=True)
for pid, (model, fill, elevation, floor) in PORTRAITS.items():
    if only and pid not in only:
        continue
    render_lib.render(os.path.join(MODELS, f"{model}.glb"),
                      os.path.join(OUT, f"{pid}.png"), SIZE, fill,
                      elevation=elevation, floor=floor)
print("[portraits] done")
