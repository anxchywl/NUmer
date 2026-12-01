#!/usr/bin/env bash
set -euo pipefail

postgres_image=postgres:16-alpine
python_image=python:3.12-slim

script=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/check-module.sh
pg_container=numer_drilltest_pg_$$
py_container=numer_drilltest_py_$$
real_docker=$(command -v docker)
workdir=$(mktemp -d)
uid=DrillUser123
issuer=https://securetoken.google.com/demo-drill
status=0
output=""

cleanup() {
  local name found
  for name in "$pg_container" "$py_container"; do
    found=$(docker ps -aq --filter "name=$name")
    [[ -z $found ]] || docker rm -f -v "$name" >/dev/null
  done
  rm -rf "$workdir"
}
trap cleanup EXIT

fail() {
  printf 'FAILED: %s\n%s\n' "$1" "$output" >&2
  exit 1
}

passed() {
  printf 'passed: %s\n' "$1"
}

check() {
  local module=$1
  shift
  local arguments=(--module "$module" --uid "$uid")
  if [[ $module == clavis ]]; then
    arguments+=(--container "$py_container")
  else
    arguments+=(--container "$pg_container" --db-user postgres --db-name drill)
  fi
  status=0
  output=$(bash "$script" "${arguments[@]}" "$@" 2>&1) || status=$?
}

expect_status() {
  [[ $status -eq $1 ]] || fail "$2 (exit $status)"
}

expect_line() {
  grep -qxF "$1" <<<"$output" || fail "missing line: $1"
}

pg() {
  docker exec "$pg_container" psql -U postgres -d drill -v ON_ERROR_STOP=1 -Atqc "$1"
}

sqlite() {
  docker exec "$py_container" python -c \
    'import sqlite3, sys; db = sqlite3.connect("/data/clavis.sqlite3"); db.executescript(sys.argv[1]); db.close()' "$1"
}

start_containers() {
  local attempt
  docker run -d --name "$pg_container" --network none \
    -e POSTGRES_HOST_AUTH_METHOD=trust "$postgres_image" >/dev/null
  docker run -d --name "$py_container" --network none "$python_image" sleep 600 >/dev/null
  for ((attempt = 0; attempt < 60; attempt++)); do
    # tcp only answers once the image has finished initialising and restarted
    if docker exec "$pg_container" pg_isready -q -h localhost -U postgres; then
      return 0
    fi
    sleep 1
  done
  fail "postgres was not ready after 60 seconds"
}

create_tables() {
  docker exec "$pg_container" createdb -U postgres drill
  pg "create table user_identities (provider_issuer text not null, provider_subject text not null);
    create table processed_account_events (id text primary key);
    insert into user_identities values ('$issuer', 'SomeoneElse'), ('another-issuer', '$uid');
    insert into processed_account_events values ('deleted_$uid')"
  docker exec "$py_container" mkdir -p /data
  # production clavis runs in wal mode
  sqlite "pragma journal_mode = wal;
    create table bookings (subject text not null);
    create table booking_requests (subject text not null);
    create table weekly_limits (subject text primary key);
    create table processed_account_events (id text primary key);
    insert into bookings values ('deleted-account'), ('SomeoneElse');
    insert into processed_account_events values ('deleted_$uid');"
}

test_clean() {
  local module
  check clavis
  expect_status 0 "a clean uid did not pass for clavis"
  expect_line "ok bookings"
  expect_line "ok booking_requests"
  expect_line "ok weekly_limits"
  expect_line "ok processed event"
  for module in events muto; do
    check "$module"
    expect_status 0 "a clean uid did not pass for $module"
    expect_line "ok user_identities"
    expect_line "ok processed event"
  done
}

test_leftovers() {
  local table module
  for table in bookings booking_requests weekly_limits; do
    sqlite "insert into $table values ('$uid');"
    check clavis
    expect_status 1 "a row in $table did not fail"
    expect_line "LEFT $table: 1"
    sqlite "delete from $table where subject = '$uid';"
  done
  pg "insert into user_identities values ('$issuer', '$uid')"
  for module in events muto; do
    check "$module"
    expect_status 1 "an identity did not fail for $module"
    expect_line "LEFT user_identities: 1"
  done
  pg "delete from user_identities where provider_issuer = '$issuer' and provider_subject = '$uid'"
}

test_missing_event() {
  local module
  sqlite "delete from processed_account_events;"
  pg "delete from processed_account_events"
  for module in clavis events muto; do
    check "$module"
    expect_status 1 "a missing event did not fail for $module"
    expect_line "MISSING processed event"
  done
}

# stands in for docker so that a test can see or change what the script runs
shim() {
  mkdir -p "$workdir/shim"
  printf '#!/usr/bin/env bash\n%s\n' "$1" >"$workdir/shim/docker"
  chmod +x "$workdir/shim/docker"
}

test_unreadable_counts() {
  local module
  shim "exit 0"
  for module in clavis events muto; do
    PATH="$workdir/shim:$PATH" check "$module"
    expect_status 1 "empty output did not fail for $module"
    expect_line "cannot read the $module counts"
    if grep -qE '^(ok|LEFT|MISSING) ' <<<"$output"; then
      fail "empty output was reported as a result for $module"
    fi
  done
}

test_refused_input() {
  local bad module
  shim "touch '$workdir/docker-called'; exit 1"
  for bad in "ab'cd" 'ab cd' '' 'ab-cd' "$(printf 'a%.0s' {1..129})"; do
    for module in clavis events; do
      PATH="$workdir/shim:$PATH" check "$module" --uid "$bad"
      expect_status 2 "the uid '$bad' was not refused"
    done
  done
  PATH="$workdir/shim:$PATH" check muto --db-name 'host=elsewhere'
  expect_status 2 "a connection string was accepted as a database name"
  PATH="$workdir/shim:$PATH" check muto --container '--privileged'
  expect_status 2 "an option was accepted as a container name"
  [[ ! -e $workdir/docker-called ]] || fail "docker ran for refused input"
}

test_read_only() {
  local before after
  # the script's own docker arguments run, only the sql on stdin is replaced by a write
  shim "echo \"insert into user_identities values ('$issuer', 'written')\" | '$real_docker' \"\$@\""
  PATH="$workdir/shim:$PATH" check muto
  expect_status 1 "a write through the postgres session did not fail"
  grep -q 'read-only transaction' <<<"$output" || fail "the write failed for another reason"
  [[ $(pg "select count(*) from user_identities where provider_subject = 'written'") == 0 ]] ||
    fail "the write reached the table"

  before=$(docker exec "$py_container" sha256sum /data/clavis.sqlite3)
  check clavis
  after=$(docker exec "$py_container" sha256sum /data/clavis.sqlite3)
  [[ $before == "$after" ]] || fail "the check changed the sqlite file"
  check clavis --db-path /data/absent.sqlite3
  expect_status 1 "an absent sqlite file did not fail"
  docker exec "$py_container" test ! -e /data/absent.sqlite3 || fail "the check created a database"
}

start_containers
create_tables
test_clean
passed "1/6 a clean uid passes for every module"
test_leftovers
passed "2/6 a leftover row in each table fails with its name"
test_missing_event
passed "3/6 a missing processed event fails"
test_unreadable_counts
passed "4/6 output without counts fails"
test_refused_input
passed "5/6 unsafe input is refused before any docker command"
test_read_only
passed "6/6 the database sessions cannot write"
