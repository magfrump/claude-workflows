# Research: removing the self-improvement loop (the removal unit)

Brief: `docs/working/briefs/2026-12-06-retire-self-improvement-removal.md` (at d077d614).
Plan source: section 3 and section 4 of
`docs/working/research-2026-12-03-retire-self-improvement-research.md` (the research unit).
Owner answer: Q-423 [2] (retire now, port the outcome check and the subtraction pass later;
it also grants the ~400-line size-cap waiver for this deletion).

## What the unit does

- **Deletes** every path in the research doc's "Delete (whole files)" table except
  `guides/subtraction-checklist.md` (kept, with a retirement note at its top, for the
  subtraction-pass port; none of its lines named a deleted file as runnable, so no line
  was dropped). **Added to the table:** `scripts/lib/json-utils.sh` (17 lines): its only
  caller was `self-improvement.sh` (`git grep json-utils` on the branch finds no live
  caller), so it is one of the loop's helpers the brief's Goal names; leaving it would be
  a step with no call site (constraint S6, a script needs a call site something runs).
- **Edits** every row of section 3's "Edit" table, plus three hits the 2026-12-03 sweep
  missed (below).
- **Rewords** `CLAUDE.md` line 10 with section 4's wording, plus three clauses review pass 1
  added (see Design choices). *(Later correction, 2026-12-06: commit 36f4deee,
  which addressed review pass 2, added two more clauses, "live ones:" before the list of calls and
  "(`scripts/lite-review.py` does not pass it yet)" after the `--strict-mcp-config`
  clause. `CLAUDE.md` line 10 is the source of truth for the wording.)*
- **Repoints** the hermeticity-lint real-tree anchors and teaches the bash adapter one
  more search dir so an indirect anchor survives.
- **Adds** decision-log row 93.

`git diff --stat --diff-filter=D d077d614...HEAD`: 33 files, 10,764 deleted lines (the
2026-12-03 doc's sum of 10,627, less the kept checklist's 146, plus
`docs/working/q125-verify-check.sh`'s 266 that it counted apart and `json-utils.sh`'s 17).

## Sweep (acceptance item 2)

Command, run on the branch after the edits (`git grep`, not `rg`, so files `.gitignore`
matches are included):

```
git grep -n -e 'self-improvement\.sh' -e 'si-functions' -e 'si-commit' -e 'si-input' \
  -e 'si-morning-summary' -e claude_headless_flags -e 'SI loop' -e flag-removal-candidates \
  -e archive-working-docs -e validation-gates -e q125-verify-check -e json-utils \
  -e '<each deleted test file name>'
```

Hits under `archive/`, `runs/`, `docs/reviews/`, `docs/working/cycles/`,
`docs/working/briefs/`, `docs/working/research-*` and `docs/working/weekly/` are dated
history and are not listed. The rest, per file, with what happened:

| File (hits) | Outcome |
|---|---|
| `.gitignore` (2) | Leave alone: the loop's local files still sit in old checkouts (research Leave-alone list) |
| `devcontainer-config/Dockerfile` (1) | Leave alone: history comment in decision 015's package list; an enforcement file |
| `docs/constraints.md` (1) | Leave alone: H4's success `rg` keeps printing nothing; the owner's file |
| `docs/decisions/005`, `008`, `010`, `012`, `015`, `017`, `020` | Leave alone: decision records, superseded or annotated by log row 93, not rewritten |
| `docs/decisions/log.md` (6) | Rows 24, 57 and others are history; new row 93 supersedes them |
| `docs/roadmap.md` (15) | Leave alone: the dev cycle's file (out of scope) |
| `docs/spikes/invocation-logger-hook-point.md` (4) | Edited: deleted path dropped from Relevant paths; body notes the removal |
| `docs/thoughts/code-review-evaluation-state.md` (3) | Edited: same |
| `docs/working/audit-test-constraint-2026-09-26.md`, `constraints-draft-2026-10-19.md`, `constraints-sources-2026-10-15.md`, `proposal-2026-09-27-smaller-review-units.md`, `si-trust-evidence-2026-10-14.md`, `subtraction-proposals-2026-12-04.md`, `triage-2026-09-17-backlog.md` | Leave alone: dated working docs (history) |
| `docs/working/canon-issue-ledger.md` / `.csv` (1 each) | Leave alone: review-canon record |
| `docs/working/idea-log.md` (2), `docs/working/questions.md` (1), `docs/working/questions-archive.md` (123) | Leave alone: the cycle's files (out of scope) |
| `docs/working/live-check-q125.sh` (1) | Leave alone, **new to the list**: a comment in another loop's Q-125 probe naming the deleted check's canary as history; that probe does not source or run the deleted file |
| `global-instructions/CLAUDE.md` (1 before the edit, 0 after) | Edited, **missed on 2026-12-03**: its PATH-shim pointer named the deleted `test/round-log-functions.bats`; now `test/generate-reports.bats` |
| `guides/sandbox-tool-map.md` (2 before the edit, 0 after) | Edited, **missed on 2026-12-03**: the same pointer, in its Relevant paths and its table |
| `guides/test-hermeticity.md` (1) | Leave alone: 4d39475 incident history |
| `scripts/hermeticity/adapters/bash.json` (2) | Line 24 left as history; line 38 reworded (its pattern's source suite is deleted) |
| `scripts/skill-usage-report.sh` (1) | Edited: the comment now says the caller is retired |
| `test/hermeticity-lint.bats` (1, line 466) | Leave alone: 4d39475 incident history |
| `test/scripts/board.bats` (1) | Leave alone: asserts the board does not call the helper, still true |
| `test/skills/divergent-design/output/*.transcript.jsonl` (3) | Leave alone, **new to the list**: recorded eval transcripts that quote the workflow file as it was when the eval ran |

Other leave-alone items from the research list hold as written (`hooks/guard-trusted-writes.py`
262-263, `devcontainer-config/link-claude-home.sh` line 26, `docs/working/research-build-loop-handoff.md`).
`skills/code-review/SKILL.md` line 510 was reworded with line 620, as that list allowed,
because the contract it cited (Gate 1h) is gone; the fields stay required.

A second, wider sweep for the loop's concepts (`morning summary`, `hypothesis-log`,
`self-improvement`) over live code and docs found only the edits above, generic
hypothesis-log mentions in guides (a project may still keep one), and history.

## Design choices

**The indirect hermeticity anchor (acceptance item 4).** `scripts/hermeticity-lint --root .
--closure` over every tracked `.bats` file on the branch, before any adapter change,
reported only two spawn sites: `test/auto-approve-allowed-commands.bats spawns: curl` and
`test/lite-review-fix-drift-prompt.bats spawns: claude`, both direct. No indirect shape
survived, as the research predicted. Options:

1. **Add `test/skills` to the bash adapter's `search_dirs`** (pick). `generate-reports.bats`
   runs `GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"`, an assignment the closure
   already follows; the basename now resolves to the real runner, a `claude -p` call site.
   One config token, the existing mechanism (S3, reuse the reviewed mechanism).
2. Teach the lint a `$REPO_ROOT/...` prefix. It does not reach this shape: the
   `$REPO_ROOT/...` path sits in a `cp` argument, which the closure does not follow
   (only directives, command position and assignments), so it would need a new
   "copied files count" rule in the tokenizer (S8, small units; more code to review).
3. A synthetic fixture suite that sources a script with a `claude` call. Not a real-tree
   anchor, which is the point of the section.

Option 1 dominates (Path A). After it, the closures report
`test/skills/generate-reports.bash spawns: claude` for both `generate-reports.bats` and
`generate-reports-web-grant.bats`, and the whole-tree lint stays green (138 bash test files, no
unstubbed spawns: both suites' PATH-shim stubs are recognized).

Anchors now in `test/hermeticity-lint.bats` (the "real-tree anchors" section):

- indirect positive: the closure of `test/generate-reports.bats` has
  `test/skills/generate-reports.bash  spawns: claude` on its own line, and the suite's own
  line has no `spawns:`; verified to fail with `test/skills` removed from `search_dirs`;
- direct positive: `test/lite-review-fix-drift-prompt.bats  spawns: claude`;
- stub-recognized: the whole-tree `--lang bash` lint exits 0 while those suites reach a
  `claude` call site.

**`.shellcheckrc`'s SC1091 reason.** Two options (keep the suppression with a true
reason, or drop it). One line: a `shellcheck --norc -x -i SC1091` run over the tree still
reports `Not following` notes (for example `devcontainer-config/cc-push.sh` sourcing
`cc-gitdir.sh` by a hint the run cannot open, and probes under `docs/reviews/`), so the
suppression keeps its job; reworded with that reason.

**`CLAUDE.md` line 10.** Section 4's wording (Path A there), with three additions from
review pass 1: Bash counts as a write tool unless `--disallowedTools` denies it; `--tools`
does not remove account MCP connectors (`--strict-mcp-config` does, as
`test/skills/generate-reports.bash:81-83` records) and `--restricted --safe-mode` drop the
user's settings and hooks (security critic, Medium); the envelope clause names `subtype`
only where a caller reads it and keeps the exit code as an extra signal (fact-check). A
host check of the `--add-dir` clause is not possible in this container (no live `claude`
per constraint H3), so the conservative "treated as writable" wording stays. *(Later
correction, 2026-12-06: commit 36f4deee, which addressed review pass 2, added two more clauses, "live
ones:" before the list of calls and "(`scripts/lite-review.py` does not pass it yet)"
after the `--strict-mcp-config` clause; `CLAUDE.md` line 10 is the source of truth.)*

**Health check numbering.** Check 10 is removed; checks 11 to 14 keep their numbers
(other docs cite "check 11"), and the header says 10 is retired.

**Paste-check fixture.** `test/guides-paste-check.bats` deleted `guides/validation-gates.md`
from a copy to exercise the "stale list entry" failure; it now deletes
`guides/pr-prep-quick-ref.md`, a guide with exactly one listed block.

## Gotchas

Failure-pattern grep: FP-008, FP-168, FP-024 (keywords: `hermeticity|anchor|vacuous|removal|deleted file`)
*(Later correction, 2026-12-06: FP-168, not FP-023 as first written, is the bare `! grep`
entry; FP-023 is a `run !` assertion without a version floor.)*

- FP-008 (a dangling reference fails a test after a removal): the sweep, and the full
  suite, are what catch it here; the three missed pointers above were this shape.
- FP-168 (a bare `! grep` in bats cannot fail the test): the indirect anchor's negative check
  fails explicitly instead.
- FP-024 (a lint gate green having scanned nothing): the reason the anchors are repointed,
  never dropped.

## Verification

- `scripts/hermeticity-lint --root .`: 139 test files (138 bash, 1 python), no unstubbed
  network spawns.
- `scripts/health-check.sh` on the branch: see the marker and the commit body for the
  run's result; no "not found, skipping" warning from check 10 (it is gone).
- `scripts/confine-tests.sh --probe` refuses in this container (decision 017 finding 1:
  no namespace can be created), so the suite ran under the health check's bats run, not
  under confinement. A host run of
  `scripts/confine-tests.sh -- scripts/run-tests.sh --all` stays to do.

## For the dev cycle

- `docs/dev-cycle.md` line 89 lists the loop's `docs/working/feature-ideas*.md` files as a
  brainstorm idea source; they stay on disk as a historical backlog. Whether to drop the
  row is the owner's settings file (out of scope here).
- `scripts/skill-usage-report.sh` lost its only scripted caller with
  `flag-removal-candidates.sh`. It keeps its tests and can run by hand; a call site is
  a possible roadmap Idea under S6, or part of the subtraction-pass port.
- The roadmap Idea "The commit helper can commit a tree the tests did not see" and
  `docs/working/idea-log.md` line 318 are moot now (the research's section 5).
- The two ports (the outcome check, the subtraction pass at the deep audit) are their own
  briefs. The outcome-check brief should decide the divergent-design workflow's round-claim
  section (`workflows/divergent-design.md` step 5), which no live run now produces; the
  subtraction-pass brief should decide `scripts/skill-usage-report.sh` and
  `classify_skill_path` in `scripts/lib/skill-paths.sh`, whose only caller was the deleted
  morning summary.
- `scripts/lite-review.py`, which `CLAUDE.md` names as a headless caller, lacks
  `--strict-mcp-config` (pre-existing, outside this unit; adding it needs a live check that
  subscription auth still works). A possible roadmap Idea.
