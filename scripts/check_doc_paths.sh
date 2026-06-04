#!/usr/bin/env bash
# every backticked repository path in the docs must exist
set -euo pipefail
cd "${1:-$(dirname "$0")/..}"

roots='^(lib|test|packages|functions|firestore|infra|scripts|docs|backend|ios|android|\.github)/'
# git-ignored files the docs tell the reader to create
local_files='^functions/(\.env|\.env\.local|\.env\.numer-60744|\.secret\.local)$'
fail=0

for doc in AGENTS.md README.md docs/*.md; do
  tokens=$(grep -o '`[^`]*`' "$doc" |
    sed -e 's/`//g' -e 's/^\.\///' -e 's/#.*$//' -e 's/:[0-9][0-9]*\(-[0-9][0-9]*\)\{0,1\}$//' |
    grep -E "$roots" | grep -v '[<>*{}$ ]' | grep -vE "$local_files" || true)
  while IFS= read -r token; do
    if [ -n "$token" ] && [ ! -e "$token" ]; then
      echo "$doc names a missing path: $token"
      fail=1
    fi
  done <<< "$tokens"
done

exit "$fail"
