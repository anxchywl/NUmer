#!/usr/bin/env bash
# proves a change is acceptable, run before reporting and in ci
# not run here: device builds, the size check, emulator tests (run: cd functions && npm run test:emulator), deploys
set -euo pipefail
cd "$(dirname "$0")/.."

flutter pub get
flutter gen-l10n
dart format --output=none --set-exit-if-changed lib test
flutter analyze
dart run scripts/check_arb.dart
bash scripts/check_copy.sh
bash scripts/check_design.sh
bash scripts/check_file_size.sh
bash scripts/check_doc_paths_test.sh
bash scripts/check_doc_paths.sh
flutter test --coverage
bash scripts/coverage_floor.sh coverage/lcov.info "$(cat scripts/coverage_floor.txt)"
bash scripts/check_time_zones.sh
(cd functions && npm ci && npm run build && npm test)
if command -v shellcheck >/dev/null; then
  find infra -name '*.sh' -exec shellcheck {} +
else
  echo "shellcheck is not installed, skipping infra scripts"
fi
(
  cd packages/numer_ui
  flutter pub get
  dart format --output=none --set-exit-if-changed .
  flutter analyze
  flutter test
)
