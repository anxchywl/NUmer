#!/usr/bin/env bash
# local day logic runs at a fixed utc+5 offset and in a zone with clock changes
set -euo pipefail
cd "$(dirname "$0")/.."

TZ=Etc/GMT-5 flutter test --no-pub test/time_zones/utc_plus_5_test.dart
TZ=Europe/Berlin flutter test --no-pub test/time_zones/dst_*test.dart
