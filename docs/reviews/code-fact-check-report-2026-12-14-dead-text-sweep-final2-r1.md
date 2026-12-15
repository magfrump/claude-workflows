# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep`, branch `docs/dead-text-sweep-duet`)
**Commit:** af41a535
**Scope:** `git diff ec0556357c5f899e3a90b0b3120805c1e119889f...HEAD -- . ':!docs/reviews'` (6 files: decision 012, research doc, `guides/bare-host-hook-wiring.md`, `workflows/branch-strategy.md`, `workflows/divergent-design.md`, `workflows/pr-prep.md`) plus commit messages `git log ec055635..HEAD` (a905603c, 6a0c389b, 454652d6, fc28d1bf, af41a535). Final confirming pass 2, replicate r1.
**Checked:** 2026-12-14
**Total claims checked:** 23
**Summary:** 20 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 8 entries) was read first. Claim 6b is a miscount, closest to the logged count-claim entries (for example "mode1-equiv 33" claimed but the suite holds 25). It is not a fabrication, so it does not go in the log.

Execution captures are in the scratch dir `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-g1/` (session scratch, not committed). Every executed command ran with cwd `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep` under `timeout`.

---

## Claim 1: "The machine copy is gone. Decision log row 93 retired the self-improvement loop, the only multi-round context that emitted round claims, and `workflows/divergent-design.md` no longer asks for the `## Hypothesis: this round's claim` section: Path C reaches the user through the `questions.md` entry alone"

**Location:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:110`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row 93's content, the absence of the heading from `workflows/`, and DD's Path C lead-in at HEAD. It does not establish that no project outside this repo still emits round claims.
**Legibility-target:** for-orchestrator-synthesis

Row 93 retires the loop: `docs/decisions/log.md:116` "| 93 | 2026-12-06 | **The self-improvement loop is retired and removed: `scripts/self-improvement.sh`, ...". The 2026-12-14 run of `rg -l "this round's claim" .` (exit 0, captured) finds the heading in no file under `workflows/`, `skills/`, `scripts/` or `test/*.bats`. Its only hits are decision 012, `docs/reviews/`, the questions archive and eval transcripts under `test/skills/divergent-design/output/`. Path C now reads `workflows/divergent-design.md:341` "The unresolved choice then reaches the user *asynchronously* through one artifact:". The 2026-09-21 note above it (`:108`) is left unedited, as the research doc says.

**Evidence:** `docs/decisions/log.md:116`, `workflows/divergent-design.md:341-345`, `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:108-110`, `fc-g1/rg-round-claim.txt`

---

## Claim 2: "Git history of the pr-prep note: commit 5c01fc4d7 (2026-05-15), merged as `feat/r2-pr-prep-pre-mortem-fallback`, a round-2 branch of the self-improvement loop"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit date and the merge that first brought the commit to main's first-parent line. It does not establish that the loop itself created the branch, beyond its `feat/rN-` naming.
**Legibility-target:** for-orchestrator-synthesis

`git show -s 5c01fc4d7` gives "5c01fc4d7 2026-05-15 13:04:43 -0700 feat(pr-prep): add skip-by-default pre-mortem fallback gated on missing artifact". `git log --first-parent --ancestry-path 5c01fc4d7..main | tail -1` gives "4aa408d78 Merge branch 'feat/r2-pr-prep-pre-mortem-fallback'". It is one of a batch of same-second `feat/r2-*` merges, among them `feat/r2-bug-diagnosis-rpi-pivot-handoff`.

**Evidence:** `fc-g1/git-history.txt`; commit 4aa408d78

---

## Claim 3: "Removed the HTML comment ... It explained why round R2 ... was distinct from the rejected round R1 (commit 6ee0ae8, no longer reachable) ... (audit lines 109-129)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that 6ee0ae8 does not resolve, the removed comment's content, and the audit's line range. It does not establish 6ee0ae8's original content.
**Legibility-target:** for-orchestrator-synthesis

`git cat-file -t 6ee0ae8` prints "fatal: Not a valid object name 6ee0ae8" with exit 128 (captured). The removed block (diff of `workflows/pr-prep.md`, old lines 109-128) opened with "pr-prep-pre-mortem-fallback-r2 (separability note for future self-eval)" and "intentionally distinct from the rejected R1 attempt (commit 6ee0ae8, ...)". The weaker-models audit row W6 cites `pr-prep.md:109-129` (`docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:66`).

**Evidence:** `fc-g1/git-history.txt`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:66`

---

## Claim 4: "step 6b's ... (commit 64625ca77, about 2.5 minutes before 5c01fc4d7; 3dbcd78 is unreachable). It landed through PR #36 rather than an r2 branch"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the timestamps, that 3dbcd78 does not resolve, and the PR #36 merge path. It does not establish where the cherry-pick's source 8483d418 was first committed.
**Legibility-target:** for-orchestrator-synthesis

Captured output: "64625ca77 2026-05-15 13:02:08 -0700" against "5c01fc4d7 2026-05-15 13:04:43 -0700", a gap of 2 min 35 s. `git cat-file -t 3dbcd78` gives "fatal: Not a valid object name 3dbcd78" (exit 128). `git merge-base --is-ancestor 64625ca77 c69f4a043^1` exits 1 and `... c69f4a043` exits 0. So the commit entered main through the second parent of "c69f4a043 Merge pull request #36 from magfrump/feat/land-triaged-merges". The commit body confirms the wording the research doc rests on: "This re-attempts the Round 1 rejection (commit 3dbcd78) that scanned docs/decisions/*.md for `Relevant paths` fields via awk/grep."

**Evidence:** `fc-g1/git-history.txt`; `git show -s 64625ca77`

---

## Claim 5: "Removed the Path C 'machine copy: the round claim' bullet, the step-5 'Round claim' record subsection, its Done-when checklist item, and the Path C checklist clause ... (audit lines 344-346, 445, 459)" and "Path C clause (419)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:22`, `docs/working/research-2026-12-14-dead-text-sweep.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four removals and their old line numbers at ec055635 (the audit's 97d22f9 numbers match). It does not establish line numbers at any other commit.
**Legibility-target:** for-orchestrator-synthesis

The DD diff hunks place the removals at the old file's lines. `@@ -338,12 +338,11 @@` puts the machine-copy bullet at old 344, with the "multi-round context only adds" sentence at 346. In `@@ -416,7 +415,7 @@` the Path C checklist line is old 419. In `@@ -442,7 +441,6 @@` "- **Round claim** *(optional ..." is old 445. In `@@ -456,7 +454,6 @@` the Done-when item is old 459. The audit (`...weaker models.md:66`) cites "DD `:344-346, 445, 459`".

**Evidence:** `git diff ec055635...HEAD -- workflows/divergent-design.md`; `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:66`

---

## Claim 6a: "a repo-wide `rg` for `round claim`, `multi-round` finds no other caller; its hits are decision records, archived docs and DD records, run data, eval transcripts, the questions archive, the roadmap and the audit feedback, none of which reads the section"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:22`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "no caller" conclusion and how complete the hit-category list is. It does not establish callers in other repos, or meanings of "multi-round" outside the DD sense.
**Legibility-target:** for-orchestrator-synthesis

The "no caller" conclusion holds: none of the hits is a script, skill, workflow or live test. The list is not complete, though. Excluding `docs/reviews/`, two hits fall outside its categories. One is `docs/working/proposal-2026-09-27-smaller-review-units.md:97` "~1h per multi-round loop", an unrelated sense: a review loop. The other is `archive/failure-analysis/test/failure-analysis.bats:257` `@test "multi-round fixture produces complete output"`, an archived test rather than an archived doc. Both are harmless to the conclusion. A precise version would add "an unrelated proposal and an archived test".

**Evidence:** `fc-g1/rg-round-claim.txt`, `docs/working/proposal-2026-09-27-smaller-review-units.md:97`, `archive/failure-analysis/test/failure-analysis.bats:257`

---

## Claim 6b: "One archived standalone DD did emit a round claim under the old Path C rule, but it was not multi-round"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:22`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of archived standalone DDs that carry a round-claim section. It does not establish whether any unarchived record does; the two `docs/working/dd-*.md` hits say "Not emitted".
**Legibility-target:** for-orchestrator-synthesis

Two archived standalone DDs emit one, not one:
- `archive/docs/2026-08-06-dd-code-intent-claims.md:957` "## 8. Round claim" ("Emitted because this decision resolved down Path C").
- `archive/docs/2026-09-18-dd-self-improvement-loop-future.md:700` "### Round claim", with the four fields. Its `:596-601` says "This DD ran in a non-interactive sub-agent ... handed to the user asynchronously via the `## Round claim` subsection in step 5."

Neither is multi-round, so the conclusion holds and only the count is wrong. Fix: "Two archived standalone DDs (2026-08-06, 2026-09-18) did emit ...". Severity is low.

**Evidence:** `archive/docs/2026-08-06-dd-code-intent-claims.md:3,957-962`, `archive/docs/2026-09-18-dd-self-improvement-loop-future.md:596-601,700-716`

---

## Claim 7: "Left in place: line ~607's note that the Diamond 1 worked example was a per-round output of the retired loop" (and, per the brief, no other text in pr-prep or DD points at the retired loop)

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:23`
**Type:** Architectural / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers keyword hits in `workflows/pr-prep.md` and `workflows/divergent-design.md` at HEAD. It does not establish indirect references that use none of the searched terms (the `r[0-9]*` filter is Claim 16).
**Legibility-target:** for-orchestrator-synthesis

`rg -n -i 'self-improvement|round claim|multi-round|round 1|round 2|\bR1\b|\bR2\b|retired|this round|picker|overnight|morning summary|hypothesis-log'` over both files hits three lines:
- `workflows/divergent-design.md:608` "was a gitignored per-round output of the retired self-improvement loop and was never committed". This is the kept note, at 608 (the "~" covers it).
- `workflows/pr-prep.md:94` "(Q-085 review R1; ...)", a review-finding ID unrelated to the loop.
- DD `:341` and `:418`, where "overnight" means non-interactive runs, not the loop.

**Evidence:** `workflows/divergent-design.md:608`, `workflows/pr-prep.md:94`

---

## Claim 8: "linking `pr-prep.md#1-gate-checks` (the anchor review-fix-loop.md already uses)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the anchor is already in use and that its heading exists. Link resolution itself is Claim 19.
**Legibility-target:** for-orchestrator-synthesis

`workflows/review-fix-loop.md:78` "[pr-prep step 1a](pr-prep.md#1-gate-checks) caps a unit at ~400 code lines"; the same link is at `:80`.

**Evidence:** `workflows/review-fix-loop.md:78,80`

---

## Claim 9: "the log is about 157 KB (156,570 bytes measured at ec055635; the audit's ~39k tokens)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:25`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the byte count at ec055635 and HEAD and the audit's token figure. It does not establish an actual tokenizer count.
**Legibility-target:** for-orchestrator-synthesis

Command `wc -c docs/decisions/log.md` and `git show ec055635:docs/decisions/log.md | wc -c`, run 2026-12-15T00:18:11Z, both exit 0, both print `156570`. Audit row W7: "`docs/decisions/log.md` (157 KB, about 39k tokens)" (`...weaker models.md:67`).

**Evidence:** `fc-g1/log-size.txt`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:67`

---

## Claim 10: SSH item summary: written as the drift audit's claim (item 7), "It names no setting, since the audit names none", S1 "counts a relaxation as valid design when it states its residual risk", and the first wording "undo the credential `denyRead` above" was wrong

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the S1 paraphrase, the audit row, the note's wording history and that the note names no setting. The upstream changelog is not covered (no egress).
**Legibility-target:** for-orchestrator-synthesis

- S1 says it: `docs/constraints.md:15` "a relaxation that states its residual risk is a valid design."
- The audit row names no setting: `...upstream-drift audit.md:216` "| 7 | Functional conflict | 2.1.341 (Dec 9): sandboxed commands no longer read SSH or cloud logins by default. | ... | Expect git over SSH to fail in the bare-host sandbox until allowed. |"
- The earlier wording is confirmed by `git show 6a0c389b`: "every sandboxed command and undo the credential `denyRead` above."
- The pass-1 security review rated the finding Low (`docs/reviews/security-review-2026-12-14-dead-text-sweep-i1.md:108`).

**Evidence:** `docs/constraints.md:15`, `docs/working/feedback/claude-workflows upstream-drift audit.md:216`, `docs/reviews/security-review-2026-12-14-dead-text-sweep-i1.md:108`

---

## Claim 11: "FP-029 (a markdown link to a file that does not exist on the target branch ...)", "FP-093 (instruction surfaces that contradict each other)", and the "Failure-pattern skip" line ("the one fix(...) commit corrects review findings ...")

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:39-41`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP glosses against their index lines, the count of `fix(` subjects in the branch, and that commit's content. It does not judge whether a new FP entry was warranted.
**Legibility-target:** for-orchestrator-synthesis

- `docs/failure-patterns.md:171` "**FP-029** ... symptom:dead-markdown-link-to-unmerged-branch-file cause:path-resolution".
- `:235` "**FP-093** ... symptom:three-instruction-surfaces-contradict-the-conditional-rule cause:instruction-drift".
- `git log ec055635..HEAD` subjects hold exactly one `fix(`: "6a0c389b fix(docs): address review pass 1 on the dead-text sweep". Its body: "Remove pr-prep step 6b's Round 1 rejection pointer ..., append a dated note to decision 012 ..., state the residual risk in the bare-host SSH note". This matches the three items the skip line names.

**Evidence:** `docs/failure-patterns.md:171,235`; `git log ec055635..HEAD`

---

## Claim 12: CLAUDE.md clause quoted verbatim ("`--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable.") and the audit item 11 quote

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:50,52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte-exact presence of the quoted clause in `CLAUDE.md` at HEAD and at ec055635, and the audit quote. The 2.1.340 behavior is not covered (no egress).
**Legibility-target:** for-orchestrator-synthesis

`grep -c -F -- '<clause>' CLAUDE.md` gives 1 at HEAD and 1 at ec055635. The audit says `...upstream-drift audit.md:220` "2.1.340 (Dec 8): acceptEdits asks before every mv; headless needs `Bash(mv *)`.", and the research doc quotes that text exactly.

**Evidence:** `CLAUDE.md` (Code section, headless rule), `docs/working/feedback/claude-workflows upstream-drift audit.md:220`

---

## Claim 13: "Neither live headless call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) passes `acceptEdits` or runs `mv` today"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:56`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two files `CLAUDE.md` names as live. It does not establish whether other `claude -p` callers exist outside them (archived or `runs/`).
**Legibility-target:** for-orchestrator-synthesis

`rg -n 'acceptEdits|\bmv\b|permission-mode'` over the two files matches only `test/skills/generate-reports.bash:137` `DENY_RECORD_FLAGS=(--disallowedTools 'Bash(**)' --permission-mode dontAsk --permission-prompts none)`. That is `dontAsk`, not `acceptEdits`, and no `mv`.

**Evidence:** `test/skills/generate-reports.bash:137`, `scripts/lite-review.py`

---

## Claim 14: "pr-prep step 1c's pre-mortem fallback is skipped whenever any `docs/working/pre-mortem-*.md` exists, not only one for the branch, and the tracked `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` always matches"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the glob in the step-1c snippet and the tracked file list. It does not establish behavior in other repos that use the workflow.
**Legibility-target:** for-orchestrator-synthesis

`workflows/pr-prep.md:112` `PREMORTEM_EXISTS=$(find docs/working -maxdepth 1 -name 'pre-mortem-*.md' -type f 2>/dev/null | head -1)`. The trigger at `:118` requires `[[ -z "$PREMORTEM_EXISTS" ]]`. I read the enclosing block through `:124`. `git ls-files 'docs/working/pre-mortem-*'` prints `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`.

**Evidence:** `workflows/pr-prep.md:108-124`

---

## Claim 15: "`docs/roadmap.md:528` still lists 'the divergent-design round-claim section' as a decision for the two ported Ideas (outcome check, subtraction pass)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line's content at HEAD. It does not establish whether the dev cycle has since edited it on main.
**Legibility-target:** for-orchestrator-synthesis

`docs/roadmap.md:528`: "The Ideas "Outcome check for merged changes" and "Subtraction pass at the deep audit" can now be briefed; the loop asks them to decide the divergent-design round-claim section, `scripts/skill-usage-report.sh` and `classify_skill_path`".

**Evidence:** `docs/roadmap.md:528`

---

## Claim 16: "pr-prep 6a's skeleton script filters `r<N>` tokens out of branch names (`workflows/pr-prep.md:362`), a leftover from the loop's `feat/rN-...` branch naming"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:63`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the line number, the filter, and that loop `feat/rN-` branches predate the filter. The motive for the filter is inferred; the adding commit does not state it.
**Legibility-target:** for-orchestrator-synthesis

`workflows/pr-prep.md:362` `KEYWORDS=$(echo "$BRANCH" | tr '/-' '\n' | grep -v '^feat$\|^fix$\|^refactor$\|^r[0-9]*$' | grep -v '^$')`. `git log -S` traces the filter to 0eb279b7e (2026-04-08). Merges of `feat/r1-hypothesis-evaluation-tests` and `feat/r2-onboarding-tiers` date from 2026-03-24, so the loop's naming came first. That makes the "leftover" reading plausible (paraphrased — no quote available because the motive is inferred from dates across several commits, not stated in 0eb279b7e's body).

**Evidence:** `workflows/pr-prep.md:362`; commit 0eb279b7e

---

## Claim 17: "the upstream-drift audit of 2026-12-14 (item 7, `docs/working/feedback/claude-workflows upstream-drift audit.md`) reads the Claude Code 2.1.341 changelog as saying sandboxed commands no longer read SSH or cloud logins by default. Expect `git` over SSH to fail inside the bare-host sandbox."

**Location:** `guides/bare-host-hook-wiring.md:126-131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the note says no more about 2.1.341 than the audit does, and that the path and item number are right. The changelog itself is not covered (no egress; the note labels itself unverified).
**Legibility-target:** for-orchestrator-synthesis

The audit says `...upstream-drift audit.md:216` "2.1.341 (Dec 9): sandboxed commands no longer read SSH or cloud logins by default." and gives the action "Expect git over SSH to fail in the bare-host sandbox until allowed." Its dry-run header (`:206`) says "Changelog lines are quoted from the CHANGELOG", which supports "reads the ... changelog as saying". The note drops "until allowed" and names no setting. It adds nothing about 2.1.341 beyond the audit.

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:206,216`, `guides/bare-host-hook-wiring.md:126-134`

---

## Claim 18: "re-allowing `~/.ssh` reads: that would make the keys readable to every sandboxed command, and the credential `denyRead` above does not list `~/.ssh`, so nothing else would keep them out."

**Location:** `guides/bare-host-hook-wiring.md:132-134`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guide's denyRead instruction, `hooks/wiring.json`'s deny list, and every hook shipped in `hooks/`. It does not establish what a user's own hand-added rules contain.
**Legibility-target:** for-orchestrator-synthesis

- The guide's instruction is `guides/bare-host-hook-wiring.md:123` "Set `denyRead` to mirror the credential deny list".
- That list is `hooks/wiring.json:136-140` `"Read(/{{CLAUDE_DIR}}/.credentials.json)", "Bash(*.credentials.json*)", "Read(~/.config/gcloud/**)", "Read(~/.npmrc)"`. I read the rest of the block through `:145`; it holds Edit rules only. No `~/.ssh`.
- `rg -n -i '\.ssh' hooks/ install.sh` finds nothing (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `guides/bare-host-hook-wiring.md:123`, `hooks/wiring.json:135-147`

---

## Claim 19: "each still within the size cap of [pr-prep step 1a](pr-prep.md#1-gate-checks)"

**Location:** `workflows/branch-strategy.md:150`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers GitHub-style anchor resolution and that step 1a holds the cap. It does not establish rendering in other Markdown viewers.
**Legibility-target:** for-orchestrator-synthesis

`workflows/pr-prep.md:82` is `#### 1. Gate checks`, which slugs to `1-gate-checks`. Step 1a sits under it at `:86`: "**a. Size gate (hard cap: ~400 code lines per review unit).**"

**Evidence:** `workflows/pr-prep.md:82,86`

---

## Claim 20: "`docs/decisions/log.md` alone is about 157 KB (some 39k tokens, December 2026) ... Use the step-1.0 keywords, e.g. `rg -n -i "keyword1|keyword2" docs/decisions/`"

**Location:** `workflows/divergent-design.md:77`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size, that step 1.0 has keywords, and that the rg form runs. It does not establish that a keyword search finds every relevant prior decision.
**Legibility-target:** for-orchestrator-synthesis

- Size: 156,570 bytes (Claim 9).
- Step 1.0 defines the keywords: `workflows/divergent-design.md:56` "using 2-4 keywords from the diagnosis", with `:58` `grep ... | rg -i "keyword1|keyword2"`.
- The rg form runs. Command `timeout 30 rg -n -i "sandbox|worktree" docs/decisions/`, run 2026-12-15T00:16:56Z, exit 0, 58 lines (captured). The literal placeholder form exits 1 (no match), as expected.

**Evidence:** `workflows/divergent-design.md:54-58,77`, `fc-g1/rg-example.txt`, `fc-g1/log-size.txt`

---

## Claim 21: Nothing live reads or requires `## Hypothesis: this round's claim` (premise of the DD removals at `:341-345`, `:418`)

**Location:** `workflows/divergent-design.md:341`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers scripts, skills, workflows, hooks and bats tests in this repo. It does not establish readers in other repos.
**Legibility-target:** for-orchestrator-synthesis

The heading search (Claim 1, captured) finds no hit in `scripts/`, `skills/`, `workflows/`, `hooks/` or any `.bats` file. The only test-tree hits are eval transcripts under `test/skills/divergent-design/output/*.transcript.jsonl`, which are recorded output, not readers (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `fc-g1/rg-round-claim.txt`

---

## Claim 22: "An earlier, rejected attempt tried to auto-detect citations by scanning `Relevant paths` fields in `docs/decisions/*.md`."

**Location:** `workflows/pr-prep.md:376`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with commit 64625ca77's message. Commit 3dbcd78 is unreachable, so the attempt's content is known only from that message.
**Legibility-target:** for-orchestrator-synthesis

64625ca77's body: "This re-attempts the Round 1 rejection (commit 3dbcd78) that scanned docs/decisions/*.md for `Relevant paths` fields via awk/grep." "Rejected" and the mechanism both match. 3dbcd78 does not resolve (Claim 4), so medium confidence.

**Evidence:** commit 64625ca77; `fc-g1/git-history.txt`

---

## Claim 23: Commit messages a905603c, 6a0c389b, 454652d6, fc28d1bf, af41a535 match their diffs

**Location:** `git log ec055635..HEAD`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each body's named changes against `git show --stat` and the hunks. Omissions of minor changes are not counted as mismatches (for example, a905603c's body does not mention that it adds the research doc).
**Legibility-target:** for-orchestrator-synthesis

- **a905603c:** touches pr-prep (-22, the 1c comment), DD (round-claim bullet, subsection, checklist item, Path C clause, rg), branch-strategy, and the guide (+5, "until you allow it" note), as the body says.
- **6a0c389b:** touches 012 (+2), pr-prep 6b, the guide residual-risk sentence, DD (+1 blank line), the research doc and four review files, as listed.
- **454652d6:** adds one line to the research doc (the skip line).
- **fc28d1bf:** the guide's "undo the credential `denyRead`" becomes "does not list `~/.ssh`". 6b's "An earlier version" becomes "An earlier, rejected attempt". The research doc changes 418 to 419, rewrites the S1 wording, expands the rg hit list, adds the PR #36 caveat, rewrites the FP skip and adds the "Also found" follow-ups. Three final-r* reports are added.
- **af41a535:** changes the rubric only.

**Evidence:** `git show --stat` and `git show` for each of the five commits

---

## Claims Requiring Attention

### Incorrect
- **Claim 6b** (`docs/working/research-2026-12-14-dead-text-sweep.md:22`): says "One archived standalone DD" emitted a round claim, but two did (`archive/docs/2026-08-06-dd-code-intent-claims.md:957` and `archive/docs/2026-09-18-dd-self-improvement-loop-future.md:700`). The conclusion (neither multi-round) holds. Low severity.

### Stale
- (none)

### Mostly Accurate
- **Claim 6a** (`docs/working/research-2026-12-14-dead-text-sweep.md:22`): the rg hit-category list omits `docs/working/proposal-2026-09-27-smaller-review-units.md` (an unrelated "multi-round loop") and `archive/failure-analysis/test/failure-analysis.bats`. The "no caller" conclusion holds.

### Unverifiable
- (none; the 2.1.341 and 2.1.340 upstream behaviors are labelled unverified in the text itself and were checked only against the audit)

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to the OUTPUT path below, structured per the code-fact-check skill, with `Commit: af41a535` in its header.
- Answered: yes. All 9 caller-flagged areas and all five commit messages were checked. Flagged areas 1, 2, 5, 7 and 9 are fully verified. The SSH note's corrected sentence now matches `hooks/wiring.json`, and the 6b wording matches 64625ca77. The two findings are research-doc details (Claims 6a, 6b), neither blocking on correctness.
- Out of scope: the content of `docs/reviews/` (context only), and the upstream Claude Code changelog (no egress).
- Escalate: none blocking. Claim 6b ("One" should be "Two") is a one-word research-doc fix the author may take or leave.
- Decisions I made: I split Claim 6 into 6a and 6b because the hit list (Mostly accurate) and the count (Incorrect) earn different verdicts. I verdicted the miscount Incorrect rather than Mostly accurate, because the stated fact is wrong even though the conclusion holds.
