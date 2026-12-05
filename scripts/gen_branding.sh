#!/usr/bin/env bash
# Renders the app icon from the generated ant model (asset task A5.1).
# Run after scripts/gen_assets.sh when the ant changes.
set -euo pipefail
cd "$(dirname "$0")/.."
BLENDER="${BLENDER:-C:/Program Files/Blender Foundation/Blender 4.5/blender.exe}"
"$BLENDER" --background --factory-startup --python tool/branding/render_icon.py
