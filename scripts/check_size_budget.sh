#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ $# -gt 1 || ( $# -eq 1 && $1 != --record ) ]]; then
  echo "usage: $0 [--record]" >&2
  exit 1
fi

baseline_file=scripts/size_baseline.txt
budget=1048576
byte_pattern='(0|[1-9][0-9]{0,17})'
date_pattern='[0-9]{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])'
version_pattern='[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?'

measurement=$(./scripts/measure_size.sh)
if [[ ! $measurement =~ ^apkDownloadBytes=$byte_pattern$ || ${BASH_REMATCH[1]} == 0 ]]; then
  echo "measure_size.sh did not report a positive apkDownloadBytes value" >&2
  exit 1
fi
bytes=${BASH_REMATCH[1]}
printf 'apkDownloadBytes=%s\n' "$bytes"

if [[ ${1:-} == --record ]]; then
  version=$(awk '/^version:/ { print $2 }' pubspec.yaml)
  if [[ ! $version =~ ^$version_pattern$ ]]; then
    echo "pubspec.yaml has no valid app version" >&2
    exit 1
  fi
  printf '%s %s %s\n' "$bytes" "$(date -u +%F)" "$version" > "$baseline_file"
  printf 'recorded baseline: %s\n' "$(cat "$baseline_file")"
  exit 0
fi

if [[ ! -f $baseline_file ]]; then
  printf 'size baseline is missing: %s\n' "$baseline_file" >&2
  exit 1
fi

baseline_pattern="^$byte_pattern $date_pattern $version_pattern$"
if ! baseline=$(awk 'NR == 1 { print } END { if (NR != 1) exit 1 }' "$baseline_file") ||
   [[ $baseline != '0 0000-00-00 unmeasured' && ! $baseline =~ $baseline_pattern ]]; then
  printf 'size baseline is malformed: %s\n' "$baseline_file" >&2
  exit 1
fi
baseline_bytes=${baseline%% *}
if [[ $baseline_bytes == 0 ]]; then
  echo "size baseline is not recorded yet. Run ./scripts/check_size_budget.sh --record in CI and commit the result." >&2
  exit 1
fi

difference=$((bytes - baseline_bytes))
printf 'baseline: %s\ndifference: %+d bytes\nbudget: %d bytes\n' "$baseline" "$difference" "$budget"
if (( difference > budget )); then
  echo "APK download size is over budget" >&2
  exit 1
fi
