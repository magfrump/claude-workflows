# Plan: priority levels as the owner's go

- **Goal**: The owner sorts ideas and briefs into priority levels in one file, many at a time, and level 1 is their go for everything in it.
- **Project state**: This branch delivers the file's reader, its refusals and the dev cycle's switch to it · standalone · not blocked (cite: d5579a6d)
- **Task status**: complete

Research: docs/working/research-2026-12-29-priority-levels.md

## Approach

One awk reader in the shared lib prints a list's items or why it is malformed. `dev-cycle.sh --check-level` answers from it, `build-loop.sh` compares two sides with it and refuses dispatch by it, and the skill points at both.

## Steps

1. Tests that fail on today's code: `--check-level`, the `--cycle-diff` and `--land-cycle` refusals, a build branch, dispatch, and the skill's sentences. ~140 lines.
2. The reader, `check_level` and `writable` in `scripts/lib/dev-cycle-read.sh`; the mode in `scripts/dev-cycle.sh`. ~70 lines.
3. `levels_kept`, `--sorted` and the dispatch refusal in `scripts/build-loop.sh`. ~60 lines.
4. The skill's switch and one bullet in `guides/owner-questions.md`. ~70 lines.
5. The first list and the text for `docs/dev-cycle.md`, in the research doc (outside the size count).

Implementation order: `1 → 2 → 3 → 4`; 5 needs 2 (the reader checks the list).

The three scripts and the skill are already over 500 lines; a new lib file would need an entry in `scripts/d6.sh`'s list, or its own check before use, so the additions stay where the reader is. The whole unit is planned under the 400-line cap, so it does not need the split criterion 12 allows.

- **Estimated context cost**: Research ~120k, Implementation ~60k, Review ~100k
- **Actual context cost (post-implementation)**: Review about 3.3M subagent tokens over three passes (the summed totals the agents reported); research and implementation not measured

## Test specification

Written by hand, not by the `test-strategy` skill: the brief's criterion 9 lists the cases.

| Test case | Expected | Level | On failure |
|---|---|---|---|
| order and words of `--check-level` | `go BRIEF N` in file order, `no BRIEF LEVEL`, `unlisted`, `none` | integration | wanted and printed output |
| each malformation | `skip` naming the line | integration | same |
| the cycle adds, moves in, reorders, rewords or loses a sorted line | `refuse` naming the title | integration | same |
| the owner's word in session | passes with `--sorted LEVEL:TITLE`, but not at another level or with a changed text | integration | same |
| a build branch changes the file | `deny` | integration | same |
| an item leaves level 1 | `--start` refuses | integration | same |
| the skill's rules | each sentence present | text pin | the missing sentence |

## Failure modes considered

| Failure | Guard |
|---|---|
| a typo in one line hides an item and the rest still starts | every unread line under a heading makes the file malformed (malformation cases) |
| the cycle tidies a level 1 line and builds something else | the text rule (reworded case) |
| a stale cycle branch puts back an item the owner just moved out | `--land-cycle` judges the merge against main (land case) |
| level 2 briefs written ahead fill the queue and level 1 waits | the skill counts only level 1 briefs (text pin) |
| no list is read as an empty list and the questions stop | `none` is its own word (first case) |

`/pre-mortem`: not triggered; no path here matches the enforcement pattern in `hooks/live-verify-gate.sh`, and the unit is under 500 lines. Bypass families, for the record: the cycle's commit (covered), the merge (covered), a build branch (covered by the cycle-file rule), another session committing on main by hand (out: it is how the owner commits), a hostile loop (out of scope, constraint S1). `/architecture-review`: not triggered; the code is in one module, `scripts/`, and the review pass picks the critic if it applies.

## Risks

The skill is long, and a rule stated far from where it is used is missed. Each step that changes has a pointer to the one paragraph.

## Rollback

`git revert -m 1` of this branch's merge commit, then the usual release (`install.sh`). A list already on main then sits unread, and the go questions come back; nothing else holds state.
