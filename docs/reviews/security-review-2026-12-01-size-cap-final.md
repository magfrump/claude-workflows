# Security Review — docs/size-cap-excludes-generated-output (pass 3, final confirming pass)

**Scope:** full branch, `git diff main...HEAD` without the `docs/reviews/` records of passes 1 and 2 (workflows/pr-prep.md, test/pr-prep-size-gate.bats, guides/completion-signals.md, guides/pr-prep-quick-ref.md, skills/code-review/references/chat-synthesis.md, the research doc, the brief)
**Date:** 2026-12-01
**Based on:** Stage 1 merged code-fact-check summary (k=3; `docs/reviews/code-fact-check-report-2026-12-01-size-cap-final-r{1,2,3}.md`), threat-model lines H1 and S1 from `docs/constraints.md` on main, as pasted in the brief
Commit: d8faba25a7e32640ca87fdd365eb99ee8fbb78a7

The branch does not edit `docs/constraints.md` (`git diff main...HEAD -- docs/constraints.md` is empty).

## Trust Boundary Map

```
B1: [workflows/pr-prep.md step 1a count line (branch-writable text)] → [bats setup: grep -F, exactly one matching line] → [bash -- count.sh, run in a scratch repo]
B2: [caller environment (GIT_*, XDG_CONFIG_HOME, locale, BASH_ENV)]  → [pin_hermetic_git / pin_hermetic_locale]           → [git commands in the scratch repo, the asserted count]
B3: [the unit's changed paths (branch-writable)]                      → [step 1a pathspec: :(top) minus docs/, runs/, test/skills/*/output/** (changed)] → [size count → split / waiver / chat-synthesis rule 2]
B4: [environment of the session running step 1a (GIT_*_PATHSPECS)]    → [git pathspec parsing]                              → [the size count]
```

| Label | Source | Mutability | Trust classification per sink class |
|---|---|---|---|
| S1 | step 1a count line in `workflows/pr-prep.md` | branch-writable (each unit can edit it) | UNTRUSTED toward exec in general; the test executes it under H1's interim exception Q-149 [2] (the health check runs the branch's own `test/`). A hostile edit is out of scope (S1); an honest slip that changes the line runs inside a scratch repo |
| S2 | file paths and contents of the unit under count | request-time (the unit's own commits) | untrusted toward the gate decision; trusted for nothing else here (the count reads only numstat numbers) |
| S3 | caller environment variables | session/process env | untrusted toward the test's assertions (pinned by B2); in B4, unpinned in the doc's command |
| S4 | the exclusion list `docs/`, `runs/`, `test/skills/*/output/**` | code-constant in the doc (read by the operator, not set by the unit) | trusted (all sinks); H1-consistent, unlike the rejected `.gitattributes` option C |

What crosses: the bats suite turns doc text (S1) into a shell process, and the size gate turns unit-chosen paths (S2) into a pass/split decision. The diff assumes the doc line is honest (S1 constraint) and that nothing under `runs/` or `test/skills/*/output/` ships; the Stage 1 fact-check executed the latter ("nothing in runs/ or test/skills/*/output/ is installed or run").

## Findings

#### Size count prints 0 under an inherited `GIT_LITERAL_PATHSPECS=1` (pre-existing, widened by two more magic pathspecs)

**Severity:** Informational
**Location:** `workflows/pr-prep.md:91`
**Boundary:** B4
**Move:** #11 (bypass enumeration), #3 (error path)
**Confidence:** Medium (the mechanism is executed; no traced path puts the variable in the environment of a session that runs step 1a)

Evidence (verbatim line under review):

```
git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'
```

Executed in a scratch repo (7 + 4 + 1 counted lines expected): no variable → `12`; `GIT_LITERAL_PATHSPECS=1` → `0`; `GIT_ICASE_PATHSPECS=1` → `8` (also drops `Runs/`); `GIT_NOGLOB_PATHSPECS=1` and `GIT_GLOB_PATHSPECS=1` → `12`. Under literal pathspecs git reads `:(top)` as a file name, matches nothing, and the `n+0` prints 0, so the gate passes silently: it fails open rather than erroring. The repo treats this variable as a real inherited value: `scripts/lib/dev-cycle-read.sh:359` exports it in `git_harden`, and `scripts/lib/si-commit.sh:40` and `scripts/self-improvement.sh:214` guard against inheriting it. I found no path where a Claude session running pr-prep inherits it (`build-loop.sh` and `dev-cycle.sh` export it inside their own process and launch no session). The behaviour predates the branch: main's line already starts with `':(top)'`. It stays Informational because the cap is a review-size control, not a security control (override review/q085), and review coverage does not depend on the count.

**Recommendation:** Optional. Prefix the count with `GIT_LITERAL_PATHSPECS=0 GIT_ICASE_PATHSPECS=0` (the pattern `si-commit.sh` uses), or leave it as is and record it next to Stage 1 cluster M6 (the same variable turns the new test red, a false red rather than a false pass).

## Untested bypass candidates

None. Every candidate enumerated for the B3 exclusion pathspec and the B1 single-line selection was traced or executed, with results below.

| Candidate | Result |
|---|---|
| Shipped code reached via a symlink in `scripts/` that points into `runs/` | Executed: the link counts 1 line and the target's lines are left out. Nothing under `runs/` is installed or run (Stage 1, executed), so the excluded code does not ship. Cleared |
| Case variant `Runs/` | Executed: counted (fail-closed), except under `GIT_ICASE_PATHSPECS=1` (the finding) |
| `output/` two levels below `test/skills/`, or outside it | Covered by suite case 3 (counted) and Stage 1 mutation runs (dropping `glob` or widening `*` to `**` fails it) |
| `GIT_LITERAL_PATHSPECS=1` in the environment | Executed: count 0 (the finding) |
| `.gitattributes` `-diff` on a code file | Executed: numstat prints `- -`, and awk adds 0. Pre-existing, already Won't-Fix in passes 1–2; marking needs a deliberate attribute (out of scope, constraint S1) |
| A second doc line containing the grep string (e.g. prose quoting the command) | Traced: setup's `grep -c .` check refuses anything but exactly one line, so the suite fails before execution (fail-closed) |
| `BASH_ENV` inherited by the test's `bash -- count.sh` | Executed: a sourced file's output prefixes the count (`INJECTED 6`), so the exact-match assertion goes red. A false red, not a false pass; not pinned by `pin_hermetic_*` |

## Endorsement Claims

- **Claim:** The step 1a pathspec leaves out root `docs/`, root `runs/` and `test/skills/<one directory>/output/**`, and counts everything else, including an `output/` directory elsewhere and one two levels below `test/skills/`.
  **Location:** `workflows/pr-prep.md:91`, `test/pr-prep-size-gate.bats:58-75`
  **Evidence:** executed
  **Verified:** `bats test/pr-prep-size-gate.bats` passes 3/3 at d8faba25. My own scratch-repo run of the doc line gives 12 from the root and from a subdirectory. Stage 1 ran each mutation and found it fails.
  **Not verified:** a run under an environment carrying `GIT_LITERAL_PATHSPECS=1` or `GIT_ICASE_PATHSPECS=1` (see the finding)
  **route: code-fact-check**

- **Claim:** The test runs the doc's count line as a script file argument (`bash -- "$BATS_TEST_TMPDIR/count.sh"`), not spliced into a `bash -c` string, inside a scratch repo under `BATS_TEST_TMPDIR`, with the caller's git env, global/system config, XDG ignore/attributes and template hooks unset or emptied.
  **Location:** `test/pr-prep-size-gate.bats:9-36`, `test/hooks/hermetic-git.bash` (`pin_hermetic_git`)
  **Evidence:** read-static (Stage 1 executed the isolation against GIT_DIR, XDG files, template hooks, hooksPath, gpgsign and a bad LC_ALL)
  **Verified:** read setup, `run_count` and `pin_hermetic_git` in full
  **Not verified:** `BASH_ENV` and `GIT_LITERAL_PATHSPECS`, which the pin does not clear (both give false reds when set, per the bypass table)
  **route: code-fact-check**

- **Claim:** The change names generated paths by a directory list in the doc, not by `.gitattributes` or another file the unit under count can write, so the exclusion logic is not sourced from agent-writable git attributes (H1).
  **Location:** `workflows/pr-prep.md:86-91`; research doc option C
  **Evidence:** read-static
  **Verified:** the pathspec contains no `attr:` magic; the research doc rejects option C on H1 grounds
  **Not verified:** a pre-existing `-diff` attribute still zeroes a file's numstat (passes 1–2, Won't-Fix, hostile-author class)

Minor positives (not rubric anchors): the four cross-references now point at step 1a's count rather than restating the path list, so a future change to the exclusions has a single place to edit (read-static, the four hunks).

## Primitive sweep

Primitive: process exec (shell)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/pr-prep-size-gate.bats:34` `bash -- "$BATS_TEST_TMPDIR/count.sh"` | S1 | exactly-one-line check (`:18-20`); scratch cwd; argv, not `bash -c` | cleared: honest slips run in a scratch repo; hostile doc edit is out of scope (S1); H1 interim Q-149 [2] |
| `test/pr-prep-size-gate.bats:24-27` `git init/config/commit` | S4 constants | `pin_hermetic_git` | cleared: constant argv |
| `test/pr-prep-size-gate.bats:29-32` `mkdir -p "$(dirname "$2")"`, `seq … > "$2"` | S4 constant paths in test bodies | quoted | cleared: constant paths under the scratch repo |
| `workflows/pr-prep.md:91` `git diff --numstat` (operator runs it) | S2 paths, S3 env | none for env | Finding 1 (pre-existing, Informational) |

Primitive: path construction: covered by the `lines()` row above; no other occurrence in scope.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Size count prints 0 under inherited `GIT_LITERAL_PATHSPECS=1` (pre-existing; ICASE also widens the exclusions) | Informational | B4 | `workflows/pr-prep.md:91` | Medium |

## Overall Assessment

This is a documentation and test change. It moves no security boundary and adds no new shipped code path. The one new exec sink, the bats suite running the doc's count line, uses an argv script file in a scratch repo with git isolation. It sits within H1's interim exception and outside the S1 threat model for hostile edits. The exclusion uses a doc-held directory list and not unit-writable attributes. That choice is H1-consistent, and the code it leaves uncounted under `runs/` is neither installed nor run, so it is still reviewed and does not ship. The only item is Informational and predates the branch: the count fails open under an inherited `GIT_LITERAL_PATHSPECS=1`. Nothing blocks merge. No findings above Informational within the code paths read; the first endorsement claim is executed, and the other two are pending execution verification for their named `Not verified` hops.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output/docs/reviews/security-review-2026-12-01-size-cap-final.md, structured per the security-reviewer skill.
- Answered: yes; full branch diff (excluding prior-pass review records), with probes executed in scratch
- Out of scope: hostile-author bypasses such as a deliberate `-diff` attribute (S1); decision-log row 62 wording (not security)
- Escalate: nothing
- Decisions I made: rated the `GIT_LITERAL_PATHSPECS` fail-open Informational, not Medium under the floor rule, because the cap is a review-size control and the behaviour predates the branch (alternative: Medium as a named fail-open mechanism)
