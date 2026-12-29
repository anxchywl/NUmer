#!/usr/bin/env bash
# takes the real screens the Campus panels show
# usage: scripts/take_campus_looks.sh, needs cwebp and macOS for the tenge sign
set -euo pipefail

cd "$(dirname "$0")/.."
flutter_root="$(cd "$(dirname "$(readlink "$(command -v flutter)" || command -v flutter)")/.." && pwd)"
shots="$(mktemp -d)"
trap 'rm -rf "$shots"' EXIT

FONTS="$flutter_root/bin/cache/artifacts/material_fonts" \
  TENGE_FONT="${TENGE_FONT:-/System/Library/Fonts/SFNS.ttf}" \
  OUT="$shots" flutter test test/campus_looks/take_looks.dart

mkdir -p assets/campus
for shot in "$shots"/*.png; do
  cwebp -quiet -q 82 "$shot" -o "assets/campus/$(basename "$shot" .png).webp"
done
du -sh assets/campus
