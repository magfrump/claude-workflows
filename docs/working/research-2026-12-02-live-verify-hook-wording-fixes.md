# Research: the live-verify hook header's five wording fixes

- **Brief**: `docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md` (at 97935398)
- **Problem framing**: the previous unit's review (rubric `docs/reviews/code-review-rubric-2026-12-01-live-verify-hook-says-what-it-sees.md`, rows A7 to A11) left five "mostly accurate" sentences about `hooks/live-verify-gate.sh`; this unit rewords them in comment and prose lines only.

## What exists

- `hooks/live-verify-gate.sh`: header section "WHICH COMMITS IT SEES" (lines 53 to 75 at 97935398) and the comment above the commit pattern (lines 87 to 90). The code reads `git diff --cached --name-only`, and adds `git diff --name-only` (unstaged changes to tracked files) when the command matches `(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)` (lines 99 to 104).
- `guides/devcontainer-setup.md` (around line 266) and `guides/cc-isolated-usage.md` (around line 976): one sentence each saying the hook "reads only the index of the worktree it runs in".
- `test/hooks/live-verify-gate.bats`: the KNOWN GAP cases run the hook from a directory that is no repository (lines 580, 596) and from a second clean repository (lines 588, 604, 649). No case runs it from a linked worktree; `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md` section 3 and its plan step 1 (line 244) record the linked-worktree case as probed by hand.
- `test/scripts/live-verify-trailer-scan.bats` line 296: digest of the hook with comment and blank lines dropped and the `enforcement=` / `host_tools=` values blanked.

## Design choices

No choice here has 3 or more viable options; each fix is worded as the earlier research doc's "For the dev cycle" section words it, with these notes:

- A7 ("the full list is section 5"): now "section 5 and the bypass-family table ("Bypass families a plan must cover") of" that doc. The table's own heading is quoted so the reader can find it.
- A8 ("reads the index"): the earlier wording "with `-a`" becomes "when the command carries `-a` or `--all`", because the code keys on the command text and accepts both spellings (and option clusters such as `-am`); "unstaged changes to tracked files" is what `git diff --name-only` lists.
- A9 ("pin the first two"): as worded. The other-worktree case is probed (2026-11-25 doc, section 3 and plan step 1), not tested: checked by grepping the suite.
- A10 (`-cKEY=VALUE`): replaced by `-p` alone, which already stood next to it. Probed: `git -cuser.name=x status` prints `unknown option: -cuser.name=x`; `git -p log` runs.
- A11 (Gotchas line of the 2026-12-01 research doc): reworded to name comment lines, blank lines and the two pattern values as what the digest ignores (matches the test's `grep -vE '^[[:space:]]*(#|$)'` and its `sed` over the two pattern lines).

## Gotchas

- Failure-pattern grep: no matches found (`grep -inE 'live-verify|trailer|comment-only|wording' docs/failure-patterns.md`).
- Failure-pattern skip: the branch has no fix(...) commits; it is a wording change only.
- The hook is not one of the files it gates (its patterns cover only `devcontainer-config/` paths), so a comment-only change needs no trailer.

## Verification

- Comment-only check: `git diff -U0 97935398 -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'` prints nothing, so every added or removed hook line starts with `#`.
- `bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats`: exit 0, no `not ok` (the scan suite's digest case, "the hook's code is the code the scan was written against", passes).
- `scripts/hermeticity-lint --root .`: exit 0.
- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So I rely on `scripts/run-tests.sh` plus the lint, as the brief says.

## For the dev cycle

- All five follow-up wordings from rubric rows A7 to A11 are applied; no open wording item remains on the hook's header from that review.
