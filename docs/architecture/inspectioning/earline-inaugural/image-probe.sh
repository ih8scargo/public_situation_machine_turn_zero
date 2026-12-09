#!/usr/bin/env bash
set -euo pipefail
export PSM_BROWSER_MACHINE_URL=http://127.0.0.1:4340/machine
export EIGHTEENTH_EXPECT_BUILD=d6e37b6b165f369da9bcdaa40cbe79e14483495f
export PSM_ROUND27_WITNESS=true PSM_TWENTY_EIGHTH_WITNESS=true
export STEERING_PLAYWRIGHT="${STEERING_PLAYWRIGHT:-/tmp/bill14-recommission-browser/node_modules/playwright/index.mjs}"
export STEERING_CHROMIUM="${STEERING_CHROMIUM:-/home/ih8scargo/.cache/ms-playwright/chromium_headless_shell-1248/chrome-headless-shell-linux64/chrome-headless-shell}"
node /tmp/earline-return/image-probe.mjs > /tmp/earline-return/image-probe.jsonl 2> /tmp/earline-return/image-probe.log
