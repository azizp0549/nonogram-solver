#!/bin/bash
# Finish the nonogram submission after the owner approved the login code.
# Run: bash finish.sh (completes the pending login grant, then submits)
# NOTE: --wait 840 (14 min), NOT the 110 s default (see submit.sh).
set -e
cd "$(dirname "$0")"
export NODE_USE_ENV_PROXY=1
COMMIT=$(cat commit.txt)
REPO_URL=$(cat repo-url.txt)
echo "== 1. complete login (pending grant) =="
node kit-cli/makefun.mjs login --keypair wallet.json --origin "https://make.fun" --wait 840
echo "CONNECTED"
echo "== 2. submit =="
node kit-cli/makefun.mjs submit --competition nonogram-solver-01-run-20261202 --repo-url "$REPO_URL" --commit "$COMMIT" --keypair wallet.json --title "Nonogram Solver"
echo "SUBMITTED commit=$COMMIT"
