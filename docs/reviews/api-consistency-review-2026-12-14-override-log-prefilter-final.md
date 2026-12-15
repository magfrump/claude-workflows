Commit: 3a725bde

# API Consistency Review: feat/override-log-prefilter (final confirming pass)

**Scope:** `ec055635...3a725bde`, the whole branch: `scripts/override-log-prefilter.py`, `skills/code-review/SKILL.md` Step 3.5, `skills/code-review/references/rubric.md`, `test/skills/code-review/rubric-current-format.md`, `test/scripts/override-log-prefilter.bats`
**Date:** 2026-12-14
**Based on:** the final-pass fact-check items in the brief (`--text`, the `-- `/`++ ` header parse, `xfuncname`, and the doc counts). Those are being fixed and are not re-reported here. Pass-2 report: `docs/reviews/api-consistency-review-2026-12-14-override-log-prefilter-pass2.md`.

## Baseline Conventions

The baseline is the same as pass 2, re-checked at 3a725bde. Sibling CLIs (`scripts/canon-instance.py`, `scripts/lite-review.py`, `scripts/cross-model-review.py`, `scripts/harness-feedback.py`) use long kebab-case flags. `--range` is the diff-range flag. Each script prefixes its stderr line with `<script>: `. Docstring-headed scripts show their whole header on `--help`. Installed skills call tools as `~/.claude/scripts/<name>` (`skills/dev-cycle/SKILL.md`, `skills/constraints-builder/SKILL.md`). A machine-read rubric line such as `Fact-check runs:` has four parts:

- its grammar, stated once in `references/rubric.md` ("Grammar, exact:")
- a copy in the golden fixture
- a placement-and-grammar case in `test/skills/code-review-format-contract.bats:42-56`

### Pass-2 fixes: do they hold?

| Pass-2 finding | Status at 3a725bde |
|---|---|
| F1 repo-relative script path | **Holds.** SKILL.md:173 calls `python3 ~/.claude/scripts/override-log-prefilter.py` and says a missing installed copy falls through. `~/.claude/scripts` → `/opt/claude-workflows/scripts`, which does not have the script yet, so until the image ships every run is a full read (expected, rubric A7). |
| F2 `Scan:` line missing from fixture and test, grammar not stated once | **Partly holds.** The fixture now has the line (`rubric-current-format.md:48`). There is still no contract case, and no single exact grammar. See F1 below. |
| F3 exit codes, F4 no `--repo`, F6 tag names | Won't-Fix, recorded in rubric C9. Not re-reported. |
| F5 `<rule>` vs `<rules>` | **Holds.** SKILL.md:173 now says `L<line> <rules>`. |
| F7 `--help` one line and `RNG` | **Holds.** Probe: `usage: pf.py [-h] --range RANGE [--log LOG] [--branch BRANCH]`, then the full header, exit 0. |

## Name-Pattern Audit

The diff introduces no new public names since pass 2; the pass-2 audit table stands. These are the rows whose status changed:

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--range RANGE` (metavar) | CLI flag | `--range` (lite-review, cross-model-review) | `scripts/lite-review.py:192`, `scripts/cross-model-review.py:397` | Consistent (fixed since pass 2) |
| `~/.claude/scripts/override-log-prefilter.py` | skill → script call | `~/.claude/scripts/build-loop.sh`, `~/.claude/scripts/questions.sh` | `skills/constraints-builder/SKILL.md:88-90`, `skills/dev-cycle/SKILL.md` | Consistent (fixed since pass 2) |
| `Scan: pre-filter, <N> of <M> rows` / `Scan: full read (…)` | rubric line | `Fact-check runs:`, `Commit:` | `skills/code-review/references/rubric.md:31-44`, `test/skills/code-review-format-contract.bats:42-56` | Consistent in shape, but enforcement is still missing (F1) |
| `--branch` | CLI flag | none in `scripts/*.py` | none: searched `scripts/*.py` add_argument calls | New. Step 3.5 never passes it (F2) |

## Findings

#### F1. The `Scan:` line has no exact grammar and no contract case, and the branch's own rubric already writes a form outside the two documented ones

**Severity:** Minor
**Location:** `skills/code-review/references/rubric.md:120,131-132`; `skills/code-review/SKILL.md:173`; `test/skills/code-review-format-contract.bats`
**Move:** 3 (test drift), 7 (asymmetry with `Fact-check runs:`)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
skills/code-review/references/rubric.md:120: Scan: pre-filter, 41 of 1052 rows
skills/code-review/references/rubric.md:131: The `Scan:` line stays either way; when the pre-filter could not run, it reads
skills/code-review/references/rubric.md:132: `Scan: full read (<its stderr line, or the scope>)` (SKILL.md Step 3.5).
docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:61: Scan: pre-filter, 326 of 1052 rows (this branch's own script, run by hand; the installed skill still says full read)
test/skills/code-review-format-contract.bats:42: @test "fixture carries one Fact-check runs line, in the header block; rubric.md states the line's grammar once" {
```
`git grep 'Scan' 3a725bde -- test/skills/code-review-format-contract.bats` finds no match.

Rubric A9 fixed the fixture half of pass-2 F2. The other half, a contract case plus a grammar stated once, is still open, and the C-rows do not record it as declined. The two forms of the line appear only in prose: the `pre-filter` form as a worked example at rubric.md:120, and the `full read` form at rubric.md:132 and SKILL.md:173. Nowhere does it say "nothing else on the line". The branch's own rubric (line 61) adds a trailing parenthetical that neither form allows. This shows the contract is already drifting, before any parser depends on it. The `Fact-check runs:` precedent closes exactly this gap with "Grammar, exact:" and a bats case. The impact is low today because no script reads `Scan:`. It matters once the dev cycle or `rubric-check.sh` quotes the line, as they do for `Fact-check runs:`.

**Recommendation:** Pick one of two options:
- Add one sentence of exact grammar to rubric.md (either form, then end of line, or explicitly allow a trailing note), plus one contract case that matches the fixture's line against it.
- Record the omission as Won't-Fix next to C9.

#### F2. The `branch` rule depends on an argument Step 3.5 never passes, so it turns off silently on a detached HEAD

**Severity:** Minor
**Location:** `scripts/override-log-prefilter.py:191-192, 164-165`; `skills/code-review/SKILL.md:173`
**Move:** 3 (consumer contract), 8 (nullability: the empty branch)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
scripts/override-log-prefilter.py:191:         branch = (args.branch if args.branch is not None
scripts/override-log-prefilter.py:192:                   else git(["branch", "--show-current"], top).strip())
scripts/override-log-prefilter.py:164:     if branch and len(cells) > 2 and cells[2].strip().strip("`") == branch:
scripts/override-log-prefilter.py:165:         tags.append("branch")
skills/code-review/SKILL.md:173: … `python3 ~/.claude/scripts/override-log-prefilter.py --range <scope>` (run from the repository root; …
```
Probe (scratch repo, one row with PR ref `feat/x`, range `main...HEAD`):
- On branch `feat/x`: `1 of 1 rows … branch feat/x`, `L5 branch …`.
- After `git switch --detach HEAD`, same range: `0 of 1 rows … branch (none)`, `# no row reaches this diff by any rule`, rc=0.

The script's own interface treats the branch as an input (`--branch`), but the only consumer's documented call leaves it out, so the value comes from the checkout state. Reviews pinned to a commit, such as this pass's `git show 3a725bde:` discipline or a worktree checked out at a sha, run detached. In that case the rule the docstring says covers "earlier loop passes" drops out with exit 0. The only trace is `branch (none)` in the summary, and the `Scan:` line does not carry it. Under H2 this is not "no rows for unread input", because the log was read. It is a silent narrowing of one documented rule, caused by how the caller invokes the script. Step 1 already knows the branch under review, from the scope or from `--pr`'s head ref.

**Recommendation:** Pass the branch explicitly in Step 3.5 (`--branch <branch under review>`). Alternatively, have the script refuse (exit 2) when `--branch` is absent and HEAD is detached, so the fallback is a full read rather than a narrower scan.

## What Looks Good

- These pass-2 fixes hold: the installed-copy call with an explicit missing-copy fallthrough, `L<line> <rules>`, the full `--help` header with metavar `RANGE`, and the fixture's `Scan:` line. `[unverified — submitted as claim]` that the installed path will work once the image ships; the script is not under `/opt/claude-workflows/scripts` today.
- One-revision ranges are now refused (`".." not in args.rng`) with a bats case (`override-log-prefilter.bats:143`). This keeps the `--range` contract the same as its siblings' A..B / A...B form.
- The failure contract is uniform: every refusal is `override-log-prefilter: …` on stderr, exit 2, empty stdout, pinned by the `refuses` helper (`override-log-prefilter.bats:129-135`).
- The template change stays additive. The headings and table header are unchanged, so `code-review-format.bats` and the contract heading checks are unaffected.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `Scan:` line: no exact grammar, no contract case; the branch's own rubric writes a third form | Minor | `skills/code-review/references/rubric.md:120,131-132` | High |
| 2 | Step 3.5 omits `--branch`; a detached HEAD silently disables the `branch` rule with exit 0 | Minor | `scripts/override-log-prefilter.py:191-192`; `skills/code-review/SKILL.md:173` | High |

## Overall Assessment

The interface is now consistent with its siblings and with the installed-skill convention. Three pass-2 fixes hold (F1, F5, F7), F2 partly holds, and F3, F4 and F6 are recorded Won't-Fix. Two Minor items remain. The `Scan:` line's contract is only half-closed compared with its `Fact-check runs:` precedent. The skill's call leaves the branch to checkout state, which narrows one rule silently on a detached HEAD. Neither breaks a consumer: every failure path still ends in a full read, and the template change is additive. Both can be fixed in place in a line or two, or recorded as Won't-Fix.

## Goal-Alignment Note
- Success criterion (verbatim): "A report saved at /workspace/.worktrees/wt-2026-12-14-override-log-prefilter/docs/reviews/<CRITIC>-review-2026-12-14-override-log-prefilter-final.md (first line `Commit: 3a725bde`), structured per the skill."
- Answered: yes. The report covers the whole branch at 3a725bde, re-checks each pass-2 API finding, and adds two Minor findings.
- Out of scope: the fact-check items listed in the brief (`--text`, the header parse, `xfuncname`, the doc counts, exit-0 layout, undocumented `--help`/exit 1), the C9 Won't-Fix items, and hostile-author concerns (S1).
- Escalate: none. The image rebuild that makes the installed path exist is a deploy step outside this branch (rubric A7 already notes it).
- Decisions I made: I reported the unfinished half of pass-2 F2 as a new Minor finding instead of silently counting it as fixed, because rubric A9 marks only the fixture half. I rated F2 Minor rather than Inconsistent because the summary line does show `branch (none)` and other rules may still reach those rows.
