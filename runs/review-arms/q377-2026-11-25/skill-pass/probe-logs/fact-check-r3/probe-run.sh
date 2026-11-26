set -euo pipefail; export LC_ALL=C
source "$1/scripts/lib/board-collect.sh"; source "$1/scripts/lib/board-answer.sh"
export HOME="$2/home"; mkdir -p "$HOME"
TMP="$2/tmp-$3"; rm -rf "$TMP"; mkdir -p "$TMP"; PROJ=alpha QID=Q-001 TEXT=x DRY=""
case "$3" in
  r1) answer() { nope "a refusal"; } ;;
  r2) answer() { exit 2; } ;;
  r3nomove) answer() { exit 3; } ;;
  moved5) answer() { : > "$TMP/moved"; exit 5; } ;;
  r0) answer() { exit 0; } ;;
esac
set +e; run_answer; rc=$?; set -e
echo "AFTER run_answer rc=$rc opts=$-"
