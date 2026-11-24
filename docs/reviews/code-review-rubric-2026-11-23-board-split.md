# Code Review Rubric — split `scripts/board.sh` under the S8 line cap (brief 2026-11-23-board-split)

**Commit:** 06cfbfc5 (pass 1 reviewed) → 15b6e69d (pass 2 reviewed)
**Scope:** `a49ab14f..HEAD`, branch `refactor/board-split` | **Reviewed:** 2026-11-24 | **Status: ✅ PASSES (pass 2, no red or amber)**. Single-sample review: no findings is not proof that none exist.

One fresh read-only reviewer per pass, given the diff and not the research doc. It covered whether behaviour is preserved, the trust boundary (the libs are sourced from the script's own directory on the host), and the tests. Pass 1 ran the suite against the old and new scripts with every `board` call logged: 113 calls, which matched except for the refusal wording and the commit SHAs. It also injected a `check_answer` failure into both scripts, and both gave the same bytes. Pass 2 compared stdout sent to `/dev/full`, closed stdout and SIGPIPE across a49ab14f, 06cfbfc5 and HEAD, and saw the same exit and run-log line in all three.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | No test covered the stopped-read path, where the parent appends a record after the child's partial ones. `scripts/board.sh:140` | Tests | Coverage gap | Pass 1 | for-author | — | Fixed 15b6e69d | Added "a read that stops part way…": an injected `check_answer` exit 7, with an exact block, exit 1 and `unreadable=1`. |
| A2 | No exact test of main, feedback, weekly and the entries together in one block. `test/scripts/board.bats` | Tests | Coverage gap | Pass 1 | for-author | — | Fixed 15b6e69d | Added "a block's lines in order, byte for byte…". It also passes against a49ab14f. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Two SC2034 disables said to be inert. | Pass 1 | Low | for-author | One is needed: shellcheck flags `IDENT` without it. | Fixed 15b6e69d: scoped to the one command. |
| C2 | File-wide SC2154 disables in the libs covered nothing. | Pass 1 | Low | for-author | — | Fixed 15b6e69d: removed. |
| C3 | The exit-2 refusal's wording changed for the three files that already had it. | Pass 1 | Informational | for-author | Intended (AC3): the message now lists all five files. | Recorded in the research doc and commit. |
| C4 | An unknown record type ended the run before the footer and the run-log line. | Pass 1 | Low | for-author | Unreachable today. | Fixed 15b6e69d: named, the rest rendered, the project counted unreadable. |
| C5 | An unquoted glob-shaped argument in a new test. | Pass 1 | Low | for-author | — | Fixed 15b6e69d. |
| C6 | The libs are sourced before `scrub_reexec`. | Pass 1 | Informational | for-author | Moving them made shellcheck lose sight of `IDENT`'s use, and the files are the same trusted copies. | Not taken. |
| C7 | The unknown-type path has no test; its message names the temp records file rather than the project; stdout gives no reason. | Pass 2 | Informational | for-author | Unreachable: only `rec` writes records, and always with a literal type. | Not taken. |
