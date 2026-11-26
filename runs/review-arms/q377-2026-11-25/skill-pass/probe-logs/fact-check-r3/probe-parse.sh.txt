set -euo pipefail; export LC_ALL=C
source "$1/scripts/lib/board-collect.sh"; source "$1/scripts/lib/board-answer-file.sh"
for l in 'Q-001  you: judgment     pick-a-name: today' $'Q-001  you: judgment     pick-a-name:\t$x' 'Q-001  you: judgment     pick-a-name: a: b' 'Q-001  you: judgment     pick a name' 'Q-001  you: judgment     pick a name: [1]' 'Q-001  you: judgment     a:b' 'Q-001  you: judgment     pick-a-name:' 'Q-001  you: judgment     pick-a-name' 'Q-001  garbage  x: y' ; do
  E_ID= E_SLUG= E_TEXT=; rc=0; entry_line "$l" || rc=$?; printf 'rc=%s id=[%s] slug=[%s] text=[%s]  <- %q\n' "$rc" "$E_ID" "$E_SLUG" "$E_TEXT" "$l"
done
for l in 'feedback typo Q-001: x' 'UNREADABLEx' 'weekly:whatever' 'main 2026-11-12 · 1 open watch' 'main 2026-11-12 · 3 open watches' '1 project, 2 open for you, 0 unreadable or refused; exit 0' 'feedback: 1 entry, all copied' 'no questions doc on main: main has no docs/working/questions.md'; do
  board_line "$(trim "$l")" && echo "skip: $l" || echo "not-skip: $l"; done
