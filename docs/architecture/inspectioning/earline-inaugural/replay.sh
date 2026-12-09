#!/usr/bin/env bash
set -euo pipefail
cd "${EARLINE_GIT_DIR:-/tmp/earline-git}"
export PSM_BROWSER_MACHINE_URL=http://127.0.0.1:4340/machine
export EIGHTEENTH_EXPECT_BUILD=d6e37b6b165f369da9bcdaa40cbe79e14483495f
export PSM_ROUND27_WITNESS=true PSM_TWENTY_EIGHTH_WITNESS=true
export STEERING_PLAYWRIGHT="${STEERING_PLAYWRIGHT:-/tmp/bill14-recommission-browser/node_modules/playwright/index.mjs}"
export STEERING_CHROMIUM="${STEERING_CHROMIUM:-/home/ih8scargo/.cache/ms-playwright/chromium_headless_shell-1248/chrome-headless-shell-linux64/chrome-headless-shell}"
export PSM_SIXTH_RESTART_FILE="${EARLINE_PRIVATE_DIR:-/tmp/earline-private}/restart.json"
export PSM_INAUGURAL_VISUALS=/tmp/earline-return/replay-images
umask 077
mkdir -p "$(dirname "$PSM_SIXTH_RESTART_FILE")"
node "${EARLINE_BROWSER_SCRIPT:-test/browser/gobs_inaugural.mjs}" "$@" > "$(dirname "$PSM_SIXTH_RESTART_FILE")/replay${1:+-$1}.json" 2> "/tmp/earline-return/${EARLINE_LOG_PREFIX:-replay}${1:+-$1}.log"
