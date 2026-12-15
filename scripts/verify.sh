#!/usr/bin/env bash
# proves a change is acceptable, run before reporting and in ci
# without arguments it checks everything, with names only those parts: app docs functions infra ui
# not run here: device builds, the size check, emulator tests (run: cd functions && npm run test:emulator), deploys
set -euo pipefail
cd "$(dirname "$0")/.."

check_docs() {
  bash scripts/check_file_size.sh
  bash scripts/check_doc_paths_test.sh
  bash scripts/check_doc_paths.sh
}

check_app() {
  flutter pub get
  flutter gen-l10n
  dart format --output=none --set-exit-if-changed lib test
  flutter analyze
  dart run scripts/check_arb.dart
  bash scripts/check_copy.sh
  bash scripts/check_design.sh
  flutter test --coverage
  bash scripts/coverage_floor.sh coverage/lcov.info "$(cat scripts/coverage_floor.txt)"
  bash scripts/check_time_zones.sh
}

check_functions() {
  (cd functions && npm ci && npm run build && npm test)
}

check_infra() {
  if command -v shellcheck >/dev/null; then
    find infra -name '*.sh' -exec shellcheck {} +
  else
    echo "shellcheck is not installed, skipping infra scripts"
  fi
}

check_ui() {
  (
    cd packages/numer_ui
    flutter pub get
    dart format --output=none --set-exit-if-changed .
    flutter analyze
    flutter test
  )
}

[[ $# -gt 0 ]] || set -- docs app functions infra ui

for part in "$@"; do
  case $part in
    app | docs | functions | infra | ui) ;;
    *)
      echo "unknown part: $part, use app, docs, functions, infra or ui" >&2
      exit 1
      ;;
  esac
done

for part in "$@"; do
  "check_$part"
done
