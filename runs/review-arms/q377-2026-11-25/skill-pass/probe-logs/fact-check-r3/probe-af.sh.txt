set -euo pipefail; export LC_ALL=C
source "$1/scripts/lib/board-collect.sh"; source "$1/scripts/lib/board-answer.sh"; source "$1/scripts/lib/board-answer-file.sh"
export HOME="$2/home-af"; rm -rf "$HOME"; mkdir -p "$HOME"
TMP="$2/tmp-af"; rm -rf "$TMP"; mkdir -p "$TMP"
REG="$2/reg"; printf '/x/alpha\n/x/beta\n' > "$REG"
AFILE="$2/answers.txt"; printf '== beta\n   Q-001  you: judgment     s1: one\n== alpha\n   Q-002  you: judgment     s2: two\n' > "$AFILE"
DRY=""
trap 'echo "TRAP TMP=$TMP"' EXIT
# beta crashes unmodelled (exit 2, nothing moved); alpha is written behind (3)
answer() { if [[ "$PROJ" == beta ]]; then exit 2; else : > "$TMP/moved"; exit 3; fi; }
answer_file
