Commit: f11bfedb
Loop closed at f11bfedb

# Code Review Rubric

**Scope:** feat/board-answer-file, 9ab7ae14..f11bfedb | **Reviewed:** 2026-11-24 | **Status: 🟢 PASSES** — 0 red, 0 amber unresolved

Three passes by fresh general-purpose reviewers (correctness, errexit and exit-code order, the single write path through `answer` (S3), tests, docs against code). Round 1 over the feature; round 2 over its fix; round 3 over the merge with main's `board.sh html` (e3c0d605). Details: `docs/working/research-2026-11-24-board-answer-file.md`, "Review rounds" and "Dispatch 2".

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| — | none | — | — | — | — | — | — | — |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Under errexit, an unexpected stop on one answer line ended the run, dropping later lines, the footer and an earlier exit 3 | Correctness | Medium | reviewer round 1 | for-author | — | ✅ Fixed in 693117be | — |
| A2 | After the merge, `board_line` did not skip html's `board: wrote the page …`, so a saved html run exited 1 with an IGNORED LINE | Correctness | Medium | reviewer round 3 | for-author | — | ✅ Fixed in 498651b4 | — |

---

## 🟢 Consider

| # | Finding | Status |
|---|---|---|
| G1 | `board.sh html --dry-run` writes a page named `--dry-run` | outside this brief: html's argument handling (unit 3) |
| G2 | The page's `(nothing open)` copied into a file is an IGNORED LINE | accepted: exit is 1 either way (no answered line) |
| G3 | The listing footer names only `answer`, not `answer-file` | accepted: the guide documents both |
