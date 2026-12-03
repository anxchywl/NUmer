#!/usr/bin/env bash
# runs the doc path check against throwaway trees
set -euo pipefail

script=$(cd "$(dirname "$0")" && pwd)/check_doc_paths.sh
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

mkdir -p "$workdir/docs" "$workdir/lib" "$workdir/scripts"
touch "$workdir/README.md" "$workdir/docs/GUIDE.md" "$workdir/lib/ab.dart" "$workdir/scripts/run.sh"
status=0

# expect <exit code> <doc line> <case name>
expect() {
  local actual=0
  printf '%s\n' "$2" > "$workdir/AGENTS.md"
  bash "$script" "$workdir" > /dev/null || actual=$?
  if [ "$actual" -ne "$1" ]; then
    echo "check_doc_paths: $3: expected exit $1, got $actual"
    status=1
  fi
}

expect 0 '`lib/ab.dart`' 'existing path'
expect 1 '`lib/nope.dart`' 'missing path'
expect 0 '`lib/ab.dart:3` and `lib/ab.dart:3-9`' 'line suffix'
expect 0 '`lib/<name>.dart`, `lib/*.dart` and `lib/a b.dart`' 'patterns are skipped'
expect 1 '`lib/a?.dart`' 'question mark is not a glob'
expect 1 '`lib/a[b].dart`' 'bracket is not a glob'
expect 0 '`./scripts/run.sh`' 'existing dot slash path'
expect 1 '`./scripts/nope.sh`' 'missing dot slash path'
expect 0 '`lib/ab.dart#part`' 'anchor on an existing path'
expect 1 '`lib/nope.dart#part`' 'anchor on a missing path'

exit "$status"
