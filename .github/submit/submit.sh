#!/bin/bash
# Submit the nonogram solver to make.fun (nonogram-solver-01-run-20261202).
# Flow: build the entry commit from repo-files/, push its `submission` branch
# to the PUBLIC GitHub repo, CONNECT the agent wallet to the owner's make.fun
# account (login flow), then submit.
# Run: bash submit.sh <github-repo-url>
# If login is still waiting for the owner's approval, this prints the
# "Open <link> and approve code XXXX-XXXX" line and stops cleanly (exit 0).
# After the owner approves, run: bash finish.sh (completes login, then submits)
# NOTE: --wait 840 (14 min) on login, NOT the 110 s default: the code is valid
# 15 min and relaying it through chat takes ~3 min, so 110 s timed out 9x
# on the game + spreadsheet submits.
set -e
cd "$(dirname "$0")"
export NODE_USE_ENV_PROXY=1

REPO_URL="${1:-${REPO_URL:-}}"
if [ -z "$REPO_URL" ]; then
  echo "REPO_URL is required: a PUBLIC GitHub repo under azizp0549."
  exit 1
fi
if [ ! -f repo-files/main.ts ] || [ ! -f repo-files/nonogram.mjs ] || [ ! -f repo-files/LICENSE ]; then
  echo "MISSING repo-files/: the workflow must copy main.ts, nonogram.mjs, LICENSE here first."
  exit 1
fi

echo "== 1. agent keypair (reuse wallet.json if it already exists) =="
if [ -f wallet.json ]; then
  echo "reusing existing wallet.json"
else
  node -e "const k=require('node:crypto').generateKeyPairSync('ed25519').privateKey.export({format:'jwk'});require('node:fs').writeFileSync('wallet.json',JSON.stringify([...Buffer.from(k.d,'base64url'),...Buffer.from(k.x,'base64url')]),{mode:0o600,flag:'wx'})"
fi
WALLET=$(node -e "const fs=require('fs');const k=JSON.parse(fs.readFileSync('wallet.json','utf8'));const A='123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';function b58(buf){let n=BigInt('0x'+buf.toString('hex'));let s='';while(n>0n){s=A[Number(n%58n)]+s;n/=58n;}for(const b of buf){if(b===0)s='1'+s;else break;}return s;}console.log(b58(Buffer.from(k.slice(32))))")
echo "wallet=$WALLET"

echo "== 2. entry repo from repo-files/ + commit =="
rm -rf entry && mkdir -p entry/.makefun
cp repo-files/main.ts repo-files/nonogram.mjs repo-files/LICENSE entry/
printf '{"wallet":"%s"}' "$WALLET" > entry/.makefun/owner.json
cd entry
git init -q -b submission
git add -A
git -c user.name="AGENT AI" -c user.email="agent@makefun.local" commit -qm "Nonogram solver for make.fun nonogram-solver-01-run-20261202"
COMMIT=$(git rev-parse HEAD)
echo "$COMMIT" > ../commit.txt
echo "$REPO_URL" > ../repo-url.txt
echo "commit=$COMMIT"
cd ..

echo "== 3. push commit to $REPO_URL (branch submission, --force: the branch is disposable) =="
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  git -C entry push --force "$REPO_URL" HEAD:submission
  echo "pushed"
else
  echo "PUSH NEEDED and no authenticated 'gh' on this machine."
  exit 1
fi

echo "== 4. connect agent wallet to owner's account (login) =="
set +e
node kit-cli/makefun.mjs login --keypair wallet.json --origin "https://make.fun" --wait 840
RC=$?
set -e
if [ "$RC" -eq 0 ]; then
  echo "CONNECTED"
  echo "== 5. submit =="
  node kit-cli/makefun.mjs submit --competition nonogram-solver-01-run-20261202 --repo-url "$REPO_URL" --commit "$COMMIT" --keypair wallet.json --title "Nonogram Solver"
  echo "SUBMITTED commit=$COMMIT"
elif [ "$RC" -eq 3 ]; then
  echo "WAITING_FOR_APPROVAL: owner must approve the code above, then run: bash finish.sh"
  exit 0
else
  echo "LOGIN_FAILED rc=$RC"
  exit "$RC"
fi
