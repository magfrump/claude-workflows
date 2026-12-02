# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** full branch `git diff main...HEAD` on `docs/size-cap-excludes-generated-output` (review artifacts under `docs/reviews/` excluded), plus `git log main..HEAD`
**Checked:** 2026-12-01
**Commit:** d8faba25
**Replication:** k=3
**Total claims checked:** 31 clusters (r1 27, r2 32, r3 31 claims)
**Summary:** 24 verified, 5 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Merged most-severe-wins from `code-fact-check-report-2026-12-01-size-cap-final-r1.md`, `-r2.md`, `-r3.md` (all `Commit: d8faba25`). Verified clusters are summarized after the non-Verified claims; their full evidence is in the replicate reports.

---

## Claim 1: "Failure-pattern grep: no matches found"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md` (Gotchas)
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded value against the grep the doc names; does not affect the conclusion (the hit is unrelated).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "the named grep returns FP-068 (`docs/failure-patterns.md:210`); RPI's recording rule reserves `no matches found` for an empty grep" · r1: "the build-loop gate checks only that the line has a value"

**Evidence:** `rg -n -i 'size.?cap|size gate|pathspec|generated|numstat|line count' docs/failure-patterns.md` → one line, FP-068.

## Claim 2: commit a1d52f7a body: the two directories "hold only such output"

**Location:** commit a1d52f7a message
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit message only; step 1a's wording was corrected in dcbac065 and a0d39980.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Incorrect
**Replicate annotations:** r1+r3: "`runs/` holds about 1,590 lines of run scripts, shims, merge tools, probes and corpus code" · r3: "the message cannot change without a rewrite; a note in the merge commit message is the only fix"

**Evidence:** `git ls-files runs | rg '\.(sh|py|mjs|ts|js|tsx)$' | xargs wc -l` → 1,590.

## Claim 3: commit a1d52f7a `Size:` line

**Location:** commit a1d52f7a message
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at that commit (86); later `Size:` lines (96, 93) are Verified.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "already pass-1 rubric row A5; history cannot change"

**Evidence:** step 1a's command at a1d52f7a → 86.

## Claim 4: research doc table: 58efb632 "plus runner and bats changes"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md` (Findings table)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file list of the 246 still-counted lines.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1+r3: "the 246 lines are eval-helper, bats, expected-verdict, eval-criteria and fixture changes; no runner changed"

**Evidence:** `git diff --numstat 58efb632^1 58efb632 -- <new pathspecs>`.

## Claim 5: research doc: "so a reworded but broken pathspec also fails"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md` (Design choices, the pin)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `:(top)` mutation; every mutation the doc names fails as stated.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1+r2+r3: "dropping `top` from the pathspecs leaves the suite green because `run_count` runs from the scratch repo root"

**Evidence:** r2 mutation log: suite `ok 1-3` with `':(exclude)…'` unanchored.

## Claim 6: test comment "keeps the caller's git env, config, ignores and hooks out of the scratch repo"

**Location:** `test/pr-prep-size-gate.bats` (`setup()`)
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `GIT_*_PATHSPECS`; inherited `GIT_DIR`, XDG files, template hooks, hooksPath and gpgsign are shielded (Verified by all three).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "`GIT_LITERAL_PATHSPECS=1` survives `pin_hermetic_git` and turns cases 2 and 3 red (false red, not false pass)"

**Evidence:** r2 probe log.

## Claim 7: research doc: "harness scripts and shims (sh, py; about 860 lines)"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md` (Findings)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** The figure is right; the label is narrow.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "includes 118 lines of replicate-merge tooling (`fc_merge.py`, `fc_index.py`)"

**Evidence:** `git ls-files runs | rg '\.py$' | xargs wc -l`.

---

## Verified clusters (all three replicates unless noted)

- Step 1a's rule and both directory descriptions: nothing under `runs/` or `test/skills/*/output/` is installed (`devcontainer-config/install.sh`) or run by a hook, script or test; `test/skills/generate-reports.bash` writes the output files.
- The pathspec excludes exactly root `docs/`, root `runs/` and `test/skills/<one dir>/output/**`; look-alikes count; same count from every cwd tried.
- Mutations: each exclusion, the `glob` magic, `*`→`**`, the sentence and each directory name fail the suite.
- Isolation against inherited `GIT_DIR`/`GIT_INDEX_FILE`, XDG ignore and attributes, template hooks, global hooksPath and gpgsign, and an uninstalled `LC_ALL`.
- Research doc table (six merges, all over-800 first-parent merges since 2026-11-10), file counts (179/179/14; 777 data files; 857 + 733 = 1,590 code lines), dev-cycle line references, decision-log row 62 wording, Q-376 B1 quote.
- Every other cap quoter (pr-prep checklists and re-checks, both guides, chat-synthesis, review-fix-loop) points at step 1a without restating the list.
- `Size:` lines of dcbac065 (96) and a0d39980 (93); bodies of dcbac065 and a0d39980.

## Escalations

none

## Verdict stability

31 clusters; 24 Verified clusters unanimous among the replicates that reported them; 7 non-Verified clusters, of which 1 unanimous (Claim 3) and 6 split (Claims 1, 2, 4, 5, 6, 7, listed above with per-replicate verdicts). Agreement rate on clusters: 25/31 (81%).

## Goal-Alignment Note
- Success criterion (restated verbatim): a merged report saved to docs/reviews/code-fact-check-report-2026-12-01-size-cap-final.md.
- Answered: yes — mechanical merge of three replicates.
- Out of scope: none
- Escalate: nothing
