#!/usr/bin/env bash
set -euo pipefail
cd "${EARLINE_GIT_DIR:-/tmp/earline-git}"
export PGPORT=55470 PSM_TEST_DATABASE=earline_test ERL_FLAGS="+S 4:4"
earline_pg="$(mktemp -d /tmp/earline-test-pg.XXXXXX)"
earline_pg_bin=/usr/lib/postgresql/18/bin
"$earline_pg_bin/initdb" -A trust -U postgres -D "$earline_pg/data" > "$earline_pg/init.log"
"$earline_pg_bin/pg_ctl" -D "$earline_pg/data" -l "$earline_pg/server.log" -o "-h 127.0.0.1 -p $PGPORT -k $earline_pg" start
trap '"$earline_pg_bin/pg_ctl" -D "$earline_pg/data" -m fast stop' EXIT
MIX_ENV=test mix ecto.create
MIX_ENV=test mix ecto.migrate > /tmp/earline-return/test-migrate.log
mix precommit > /tmp/earline-return/precommit-complete.log 2>&1
