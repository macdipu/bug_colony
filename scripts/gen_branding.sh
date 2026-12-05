#!/usr/bin/env bash
# Renders the app icon, portraits and store feature graphic from the
# generated models (A5.1-A5.3, M8.3).
# Run after scripts/gen_assets.sh when the ant changes.
set -euo pipefail
cd "$(dirname "$0")/.."
BLENDER="${BLENDER:-C:/Program Files/Blender Foundation/Blender 4.5/blender.exe}"
"$BLENDER" --background --factory-startup --python tool/branding/render_icon.py
"$BLENDER" --background --factory-startup --python tool/branding/render_portraits.py
"$BLENDER" --background --factory-startup --python tool/branding/render_feature.py
