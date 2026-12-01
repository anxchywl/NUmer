#!/usr/bin/env bash
set -euo pipefail

usage="usage: check-module.sh --module <clavis|events|muto> --container <name> --uid <uid> [--db-path <file>] [--db-user <user>] [--db-name <name>]"

module=""
container=""
uid=""
db_path=/data/clavis.sqlite3
db_user=""
db_name=""
status=0

refuse() {
  printf '%s\n%s\n' "$1" "$usage" >&2
  exit 2
}

fail() {
  echo "$1" >&2
  exit 1
}

parse_arguments() {
  while [[ $# -gt 0 ]]; do
    [[ $# -ge 2 ]] || refuse "missing value for $1"
    case $1 in
    --module) module=$2 ;;
    --container) container=$2 ;;
    --uid) uid=$2 ;;
    --db-path) db_path=$2 ;;
    --db-user) db_user=$2 ;;
    --db-name) db_name=$2 ;;
    *) refuse "unknown argument $1" ;;
    esac
    shift 2
  done
}

# a leading dash would be read as an option, and an equals sign as a psql connection string
is_name() {
  local LC_ALL=C
  [[ $1 =~ ^[A-Za-z0-9_][A-Za-z0-9_.-]*$ ]]
}

check_arguments() {
  local LC_ALL=C
  [[ $uid =~ ^[A-Za-z0-9]{1,128}$ ]] || refuse "the uid must be 1 to 128 letters and digits"
  case $module in
  clavis) [[ -n $db_path ]] || refuse "clavis needs a database path" ;;
  events | muto)
    is_name "$db_user" || refuse "postgres needs a valid --db-user"
    is_name "$db_name" || refuse "postgres needs a valid --db-name"
    ;;
  *) refuse "module must be clavis, events or muto" ;;
  esac
  is_name "$container" || refuse "a valid --container is required"
}

require_counts() {
  local count
  for count in "$@"; do
    [[ $count =~ ^[0-9]+$ ]] || fail "cannot read the $module counts"
  done
}

report_rows() {
  if [[ $2 == 0 ]]; then
    echo "ok $1"
    return
  fi
  echo "LEFT $1: $2"
  status=1
}

report_event() {
  if [[ $1 != 0 ]]; then
    echo "ok processed event"
    return
  fi
  echo "MISSING processed event"
  status=1
}

check_clavis() {
  local script output bookings requests limits processed
  script='
import pathlib, sqlite3, sys
db = sqlite3.connect(pathlib.Path(sys.argv[1]).as_uri() + "?mode=ro", uri=True)
queries = (
    ("SELECT count(*) FROM bookings WHERE subject = ?", sys.argv[2]),
    ("SELECT count(*) FROM booking_requests WHERE subject = ?", sys.argv[2]),
    ("SELECT count(*) FROM weekly_limits WHERE subject = ?", sys.argv[2]),
    ("SELECT count(*) FROM processed_account_events WHERE id = ?", "deleted_" + sys.argv[2]),
)
print(*(db.execute(sql, (value,)).fetchone()[0] for sql, value in queries))
'
  output=$(docker exec "$container" python -c "$script" "$db_path" "$uid") ||
    fail "cannot query the clavis database"
  read -r bookings requests limits processed <<<"$output"
  require_counts "$bookings" "$requests" "$limits" "$processed"
  report_rows bookings "$bookings"
  report_rows booking_requests "$requests"
  report_rows weekly_limits "$limits"
  report_event "$processed"
}

# psql substitutes variables only in a script read from stdin, never in -c
check_postgres() {
  local output identities processed
  output=$(
    docker exec -i -e PGOPTIONS='-c default_transaction_read_only=on' "$container" \
      psql -X -q -At -F ' ' -v ON_ERROR_STOP=1 -v uid="$uid" -U "$db_user" -d "$db_name" <<'SQL'
SELECT
  (SELECT count(*) FROM user_identities
    WHERE provider_subject = :'uid' AND provider_issuer LIKE 'https://securetoken.google.com/%'),
  (SELECT count(*) FROM processed_account_events WHERE id = 'deleted_' || :'uid');
SQL
  ) || fail "cannot query the $module database"
  read -r identities processed <<<"$output"
  require_counts "$identities" "$processed"
  report_rows user_identities "$identities"
  report_event "$processed"
}

parse_arguments "$@"
check_arguments
case $module in
clavis) check_clavis ;;
*) check_postgres ;;
esac
exit "$status"
