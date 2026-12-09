#!/usr/bin/env bash
set -euo pipefail
umask 077
cd "${EARLINE_GIT_DIR:-/tmp/earline-git}"
export PGPORT=55469 PSM_DEV_DATABASE=psm_eighteenth_candidate_earline
export PSM_COMPOSITION_FIXTURE_DB="$PSM_DEV_DATABASE"
export EIGHTEENTH_EXPECT_BUILD=d6e37b6b165f369da9bcdaa40cbe79e14483495f
export PSM_DIORAMA_FIXTURE=true PSM_ROUND27_WITNESS=true PSM_TWENTY_EIGHTH_WITNESS=true
export PSM_APPLIANCE_SECRET="$(openssl rand -hex 64)"
export EARLINE_PRIVATE_DIR="$(mktemp -d /tmp/earline-verified.XXXXXX)"
export PSM_GROUNDWARD_CABINET_ROOT="$EARLINE_PRIVATE_DIR/cabinet"
export PSM_STEERING_ALTERNATE_ROOT="$EARLINE_PRIVATE_DIR/alternate"
mkdir "$PSM_GROUNDWARD_CABINET_ROOT" "$PSM_STEERING_ALTERNATE_ROOT"
printf '%s\n' "$EARLINE_PRIVATE_DIR" > /tmp/earline-return/${EARLINE_LOG_PREFIX:-replay}-private-location.txt
python3 - <<'PY'
import csv, os, shutil
from pathlib import Path
for inventory in ("twenty-sixth/steering-resources.csv", "twenty-seventh/sounding-resources.csv"):
    with open(Path("priv/grounding") / inventory) as readings:
        for row in csv.DictReader(readings):
            source = Path(row["repository_path"])
            target = Path(os.environ["PSM_STEERING_ALTERNATE_ROOT"]) / source
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, target)
PY
earline_pg_bin=/usr/lib/postgresql/18/bin
"$earline_pg_bin/initdb" -A trust -U postgres -D "$EARLINE_PRIVATE_DIR/db" > "$EARLINE_PRIVATE_DIR/init.log"
"$earline_pg_bin/pg_ctl" -D "$EARLINE_PRIVATE_DIR/db" -l "$EARLINE_PRIVATE_DIR/postgres.log" -o "-h 127.0.0.1 -p $PGPORT -k $EARLINE_PRIVATE_DIR" start
preview=
stop_preview() {
  if test -n "$preview"; then
    kill "$preview" 2>/dev/null || true
    wait "$preview" 2>/dev/null || true
    preview=
  fi
}
trap 'stop_preview; "$earline_pg_bin/pg_ctl" -D "$EARLINE_PRIVATE_DIR/db" -m fast stop' EXIT
mix ecto.create
mix ecto.migrate > "$EARLINE_PRIVATE_DIR/migrate.log"
mix assets.build
start_preview() {
  if ss -H -ltn 'sport = :4340' | grep -q .; then
    printf 'Existing listener on port 4340. Witness startup stopped.\n' >&2
    return 1
  fi
  mix run --no-start --no-halt scripts/eighteenth-responsive-private.exs >> "$EARLINE_PRIVATE_DIR/phoenix.log" 2>&1 &
  preview=$!
  status="$(curl --fail --silent --retry 25 --retry-delay 1 --retry-connrefused http://127.0.0.1:4340/machine/status)"
  test "$status" = "PSM private appliance $EIGHTEENTH_EXPECT_BUILD"
  printf '%s\n' "$status"
  ss -H -ltnp 'sport = :4340' | grep -F "pid=$preview," >/dev/null
}
start_preview
bash /tmp/earline-return/replay.sh
stop_preview
start_preview
bash /tmp/earline-return/replay.sh recover-sixth
printf '%s\n' 'Configured browser main and restart journeys passed.'
