#!/bin/bash
set -euo pipefail
TMP="$(mktemp -d "$PWD/t.XXXXXX")"; echo "base=$TMP"
trap 'rm -rf -- "$TMP"' EXIT
answer() { exit 5; }
nope() { echo "NOT WRITTEN"; exit 1; }
run_answer() { local - rc; set +e; ( set -e; answer ); rc=$?; set -e
  if [[ $rc -gt 1 ]]; then ( nope ); return 1; fi; return "$rc"; }
base="$TMP"; for i in 1 2; do TMP="$base/f$i"; mkdir -- "$TMP"; set +e; run_answer; rc=$?; set -e; TMP="$base"; echo "line $i rc=$rc"; done
echo footer
