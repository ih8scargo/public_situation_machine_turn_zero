#!/usr/bin/env bash
set -euo pipefail
umask 077

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "${PSM_WORKSHOP_ACTIVATE:-/workspace/.psm-runtime/activate.sh}"
revision=fb64afe4789287271ce34316d3e68a94aafea95a
origin=https://github.com/ih8scargo/public_situation_machine_turn_zero.git

if [[ $# != 2 || "$2" != /* || ! -d "$2" || -L "$2" ]]; then
  printf '%s\n' 'Usage: workshop.sh {prepare|start|preview|status|stop-db} /absolute/isolated-directory' >&2
  exit 2
fi

action=$1
root=$(cd -- "$2" && pwd -P)
marker=$root/.psm-workshop
if [[ "$action" == prepare && ! -e "$marker" ]]; then
  if [[ -n "$(find "$root" -mindepth 1 -maxdepth 1 ! -name prepare.log -print -quit)" ]]; then
    printf '%s\n' 'Preparation requires a new isolated directory' >&2
    exit 2
  fi
  printf '%s\n' "$revision" > "$marker"
fi
[[ -f "$marker" && ! -L "$marker" && "$(cat "$marker")" == "$revision" ]]
repo=$root/repo
database=psm_thirtieth_cloud_workshop
export MIX_ENV=dev
export PSM_DB_HOST=127.0.0.1 PSM_DB_USER=postgres PSM_DB_PASSWORD=postgres
export PGPORT="${PSM_WORKSHOP_DB_PORT:-15432}" PSM_DEV_DATABASE="$database"
export PSM_TEST_DATABASE="${database}_test"
export PSM_GROUNDWARD_CABINET_ROOT="$root/cabinet"
export PSM_THIRTIETH_PORT="${PSM_WORKSHOP_BACKEND_PORT:-15555}"
export PSM_CONSTITUTIONAL_SHELL=1 PSM_CONSTITUTIONAL_SUCCESSION=1 PSM_TWO_ZERO_LOCALITIES=1
unset PSM_MACHINE_DB
for port in "$PGPORT" "$PSM_THIRTIETH_PORT"; do
  [[ "$port" =~ ^[1-9][0-9]{0,4}$ && "$port" -le 65535 ]]
done

validate_repo() {
  [[ "$(git -C "$repo" remote get-url origin)" == "$origin" ]]
  [[ "$(git -C "$repo" rev-parse HEAD)" == "$revision" ]]
  [[ -z "$(git -C "$repo" status --porcelain)" ]]
}

start_db() {
  if [[ ! -s "$root/pgdata/PG_VERSION" ]]; then
    initdb -D "$root/pgdata" --username=postgres --auth-local=trust --auth-host=scram-sha-256 \
      --locale=C.UTF-8 --pwfile=<(printf '%s\n' "$PSM_DB_PASSWORD")
  fi
  if ! pg_ctl -D "$root/pgdata" status >/dev/null; then
    pg_ctl -D "$root/pgdata" -l "$root/postgres.log" \
      -o "-h 127.0.0.1 -p $PGPORT -k ''" -w start
  fi
  [[ "$(PGPASSWORD="$PSM_DB_PASSWORD" psql -X -h 127.0.0.1 -p "$PGPORT" -U postgres -d postgres -Atc 'SHOW data_directory')" == "$root/pgdata" ]]
}

prepare() {
  if [[ ! -d "$repo/.git" ]]; then
    git init --quiet "$repo"
    git -C "$repo" remote add origin "$origin"
  fi
  if ! git -C "$repo" cat-file -e "$revision^{commit}" 2>/dev/null; then
    git -C "$repo" fetch --no-tags --depth=1 origin "$revision"
  fi
  if ! git -C "$repo" rev-parse --verify HEAD >/dev/null 2>&1; then
    git -C "$repo" switch --detach "$revision"
  fi
  validate_repo
  cd "$repo"
  mkdir -p _build "$root/cabinet"
  if [[ -n "$(find "$root/cabinet" -mindepth 1 -print -quit)" ]]; then
    printf '%s\n' 'Workshop Cabinet must be empty' >&2
    exit 1
  fi

  export HEX_HOME="$root/hex" npm_config_cache="$root/npm-cache"
  mkdir -p "$HEX_HOME" "$npm_config_cache"
  local temporary
  temporary=$(mktemp -d "$root/downloads.XXXXXX")
  python3 "$here/hex_mirror.py" "$temporary/port" >"$root/hex-mirror.log" 2>&1 &
  mirror_pid=$!
  trap 'kill "$mirror_pid" 2>/dev/null || true; wait "$mirror_pid" 2>/dev/null || true' EXIT
  for attempt in {1..30}; do
    [[ -s "$temporary/port" ]] && break
    kill -0 "$mirror_pid"
    sleep 0.2
  done
  [[ -s "$temporary/port" ]]
  export HEX_MIRROR="http://127.0.0.1:$(cat "$temporary/port")"
  export NO_PROXY="127.0.0.1,${NO_PROXY:-}" no_proxy="127.0.0.1,${no_proxy:-}"

  local tailwind=_build/tailwind-linux-x64-4.3.0
  local tailwind_sha=73f0e5459054e5cfaa8ab6f3b940f3fbe0f13cc7fd83bc24e7c655033c203400
  if ! printf '%s  %s\n' "$tailwind_sha" "$tailwind" | sha256sum --check --status 2>/dev/null; then
    curl -fsSL --retry 2 https://github.com/tailwindlabs/tailwindcss/releases/download/v4.3.0/tailwindcss-linux-x64 -o "$temporary/tailwind"
    printf '%s  %s\n' "$tailwind_sha" "$temporary/tailwind" | sha256sum --check
    install -m 755 "$temporary/tailwind" "$tailwind"
  fi
  local esbuild_sha=6e0cvXwzOnVWJHq+mskP8DNSrKBr1bULBvnFLpc1KY+d+irZSgZ02TGse5FsafKS5jg2e4pbvK6TPXaF/A6+CA==
  curl -fsSL --retry 2 https://registry.npmjs.org/@esbuild/linux-x64/-/linux-x64-0.25.4.tgz -o "$temporary/esbuild.tgz"
  [[ "$(openssl dgst -sha512 -binary "$temporary/esbuild.tgz" | openssl base64 -A)" == "$esbuild_sha" ]]
  tar -xOzf "$temporary/esbuild.tgz" package/bin/esbuild >"$temporary/esbuild"
  install -m 755 "$temporary/esbuild" _build/esbuild-linux-x64

  mix setup
  start_db
  mix ecto.create
  mix ecto.migrate
  validate_repo
}

case "$action" in
  prepare) prepare ;;
  start)
    validate_repo
    [[ -d "$root/cabinet" && -z "$(find "$root/cabinet" -mindepth 1 -print -quit)" ]]
    start_db
    cd "$repo"
    PSM_APPLIANCE_SECRET="$(openssl rand -hex 48)"
    export PSM_APPLIANCE_SECRET
    exec mix run --no-start --no-halt scripts/thirtieth-at-rest.exs
    ;;
  preview)
    validate_repo
    "$0" status "$root"
    export PSM_WORKSHOP_BACKEND_PORT="$PSM_THIRTIETH_PORT"
    exec python3 "$here/preview_ingress.py"
    ;;
  status)
    [[ "$(curl --noproxy '*' -fsS --max-time 8 "http://127.0.0.1:$PSM_THIRTIETH_PORT/machine/status")" == "PSM private appliance $revision" ]]
    printf 'PSM private appliance %s\n' "$revision"
    ;;
  stop-db) pg_ctl -D "$root/pgdata" -m fast -w stop ;;
  *) exit 2 ;;
esac
