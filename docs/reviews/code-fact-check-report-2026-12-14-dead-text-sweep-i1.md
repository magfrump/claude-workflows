# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep`)
**Scope:** branch diff `ec0556357c5f899e3a90b0b3120805c1e119889f...HEAD` (branch `docs/dead-text-sweep-duet`, 1 commit): `docs/working/research-2026-12-14-dead-text-sweep.md`, `guides/bare-host-hook-wiring.md`, `workflows/branch-strategy.md`, `workflows/divergent-design.md`, `workflows/pr-prep.md`
**Checked:** 2026-12-14
**Commit:** a905603c
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 14
**Summary:** 12 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log read first (`docs/reviews/hallucination-patterns.md`); no claim in scope matches a logged pattern. Execution logs are under `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-i1/`; no probe is still running.

---

## Claim 1: "commit 5c01fc4d7 (2026-05-15), merged as `feat/r2-pr-prep-pre-mortem-fallback`, a round-2 branch of the self-improvement loop" / "(commit 6ee0ae8, no longer reachable)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:16`, `:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's date and content, the merge branch name, that `feat/r<N>-*` was the self-improvement loop's branch naming, and that 6ee0ae8 does not resolve; does not establish anything about what R1 contained beyond 5c01fc4d7's own message.

`git show 5c01fc4d7` gives `Date: Fri May 15 13:04:43 2026` and the message "An HTML comment embedded in the step records why this is separable from the rejected R1 attempt (commit 6ee0ae8 ...)". The merge is `4aa408d78 ... Merge branch 'feat/r2-pr-prep-pre-mortem-fallback'`, one of eight `feat/r2-*` merges that day alongside `feat/r1-*` and `feat/r3-*` merges. The loop's script at that time named branches that way:

```bash
# 4aa408d78~1:scripts/self-improvement.sh:803
git worktree add "$WT_DIR" -b "feat/r${ROUND}-${TASK_ID}" main 2>/dev/null || {
```

`git cat-file -t 6ee0ae8` returns `fatal: Not a valid object name 6ee0ae8`. Log row 93 (`docs/decisions/log.md:116`) records "The self-improvement loop is retired and removed ... 2026-12-06".

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** commit 5c01fc4d7, merge 4aa408d78, `4aa408d78~1:scripts/self-improvement.sh:803`, `docs/decisions/log.md:116`

---

## Claim 2: "Nothing else in pr-prep pointed at the loop."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:20`
**Type:** Architectural / Staleness
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether `workflows/pr-prep.md` at HEAD still carries text tied to the retired loop's rounds; does not establish that the brief or audit required this line's removal (the audit W6 row names only `pr-prep.md:109-129`).

Step 6b of pr-prep still holds a sibling of the removed note, from the same loop run:

```markdown
<!-- workflows/pr-prep.md:376 -->
The template requires a `Decisions referenced:` line — a manual, conscious check the author fills in. This re-attempts a Round 1 rejection (commit `3dbcd78`) that tried to auto-detect citations by scanning `Relevant paths` fields in `docs/decisions/*.md`. ...
```

It was added by 64625ca77 (`Fri May 15 13:02:08 2026`, two minutes before 5c01fc4d7), whose message says "This re-attempts the Round 1 rejection (commit 3dbcd78)" — the same R1/R2 framing the research doc itself cites as the loop's rounds. `git cat-file -t 3dbcd78` returns `fatal: Not a valid object name 3dbcd78`, the same unreachable-commit shape as 6ee0ae8. The surviving sentence also carries live rationale (why the prompt was kept and the regex dropped), so it may warrant a rewording rather than deletion; either way the "nothing else" statement is not true as written. Medium confidence because "pointed at the loop" could be read narrowly as naming the loop; the line names a loop round and an unreachable loop commit, which is the same thing the research doc called residue in item 1.

**Legibility-target:** for-author
**Evidence:** `workflows/pr-prep.md:376`, commit 64625ca77, `git cat-file -t 3dbcd78`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:66`

---

## Claim 3: "the only such context was the self-improvement loop (a repo-wide `rg` for `round claim`, `multi-round` finds no other caller outside the decision records, run data and eval transcripts). No evaluator ever read the section (decision 012 pillar 1b is producer-only)."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:21`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers scripts, skills, workflows, hooks, guides, global-instructions and bats tests at HEAD (no reader or assertion of the round-claim section or the removed text) and the touched-suite test run; does not establish behaviour of eval transcripts under `test/skills/*/output/`, which quote the old DD text but are run records, not callers.

`rg -n -i "this round|hypothesis_window|hypothesis_source|separability|pre-mortem-fallback-r2|6ee0ae8|two artifacts|machine copy" test scripts skills workflows hooks global-instructions guides --glob '!**/output/**'` returns one unrelated fixture line (`test/skills/business-plan-critique-moat/fixtures/tc-moat1-veterinary-booking.md:38`, "most of this round goes to sales"). Outside `docs/decisions/`, `runs/`, `archive/` and `docs/reviews/`, the `round claim|multi-round|machine copy` hits are eval transcripts (`test/skills/divergent-design/output/*.transcript.jsonl`) and working docs that mention rather than consume the section (e.g. `docs/working/dd-015-step4-isolation-mechanism.md:387` "Not emitted: this is a standalone single-shot DD"). `scripts/self-improvement.sh` is gone at ec055635 (`git show ec055635:scripts/self-improvement.sh` fails). Decision 012 confirms the producer-only status:

```markdown
<!-- docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:155-156 -->
- The target-resolvability rule (pillar 1) is **producer-grammar specification only** in this revision ...
- The ideas-generation prompt earlier in `scripts/self-improvement.sh` is extended to require a `## Hypothesis: this round's claim` section ...
```

No bats test asserts the removed text: `rg` for `path c|round|3-4|log\.md|scan|decisions/|fallback|candidate 0|status quo|user-facing copy|larger PRs` over `test/pivot-consistency.bats`, `test/skills/divergent-design-router.bats`, `test/skills/divergent-design-eval.bats`, `test/workflow-required-sections.bats`, `test/pr-prep-size-gate.bats` returns nothing. Executed: `timeout 300 bats test/pivot-consistency.bats test/skills/divergent-design-router.bats test/workflow-required-sections.bats test/pr-prep-size-gate.bats test/skills/divergent-design-eval.bats`, cwd `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep`, 2026-12-15T00:01:17Z, exit 0, plan line `1..23`, no `not ok`.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:155-156`, `docs/working/dd-015-step4-isolation-mechanism.md:387`, `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-i1/bats.txt`

---

## Claim 4: "Left in place: line ~607's note that the Diamond 1 worked example was a per-round output of the retired loop. It explains why no example ships; it does not point a reader at the loop as live. Out of the brief's named lines."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line's location at HEAD, its content and that the brief names DD lines 344 and 445 only; does not establish that the "gitignored ... never committed" history in that line is accurate (pre-existing text, not in this diff).

```markdown
<!-- workflows/divergent-design.md:607 (HEAD; 611 at ec055635) -->
No worked example ships with this repo. The Diamond 1 record this section used to cite (`docs/working/feature-ideas-round-1.md`) was a gitignored per-round output of the retired self-improvement loop and was never committed; use the "Output: chosen framing record" template above as the reference shape.
```

The brief's criterion 1 names "`workflows/divergent-design.md` (near lines 344 and 445)" (`docs/working/briefs/2026-12-14-dead-text-sweep.md`, Acceptance criteria 1).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `workflows/divergent-design.md:605-607`, `docs/working/briefs/2026-12-14-dead-text-sweep.md` (Acceptance criteria 1)

---

## Claim 5: "linking `pr-prep.md#1-gate-checks` (the anchor review-fix-loop.md already uses)" / "the heading `#### 1. Gate checks` was checked to exist"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:23`, `:38`; `workflows/branch-strategy.md:150`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the anchor resolves under GitHub slug rules to a unique heading whose section holds step 1a's ~400-line cap, and that review-fix-loop uses the same link; does not establish rendering in non-GitHub viewers.

```markdown
<!-- workflows/pr-prep.md:82, :86 -->
#### 1. Gate checks
**a. Size gate (hard cap: ~400 code lines per review unit).** ...
```

```markdown
<!-- workflows/review-fix-loop.md:78 -->
[pr-prep step 1a](pr-prep.md#1-gate-checks) caps a unit at ~400 code lines before the loop starts
```

The other `**a. ...**` items in pr-prep are bold paragraphs, not headings, so `1-gate-checks` is unique among `rg -n '^#+ ' workflows/pr-prep.md` headings.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `workflows/pr-prep.md:82-86`, `workflows/review-fix-loop.md:78`, `workflows/branch-strategy.md:150`

---

## Claim 6: "the log is about 157 KB (156,570 bytes measured at ec055635; the audit's ~39k tokens)" / "`docs/decisions/log.md` alone is about 157 KB (some 39k tokens, December 2026)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:24`; `workflows/divergent-design.md:77`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the byte size at ec055635, HEAD and the audit's 97d22f96, and that 39k tokens matches the audit's figure and a 4-bytes-per-token estimate; does not establish an actual tokenizer count.

`git cat-file -s ec055635:docs/decisions/log.md` → `156570`; `wc -c < docs/decisions/log.md` at HEAD → `156570`; `git cat-file -s 97d22f96:docs/decisions/log.md` → `156570`. `156570/4 = 39142.5`. The audit row reads "Replace the full scan of `docs/decisions/log.md` (157 KB, about 39k tokens)" (`docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:67`). Commands run in the worktree at 2026-12-15T00:01Z, exit 0 each (output quoted inline; short single-number outputs).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/decisions/log.md`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:67`

---

## Claim 7: "Use the step-1.0 keywords, e.g. `rg -n -i "keyword1|keyword2" docs/decisions/`, then read only the matching log rows and the `NNN-*.md` records the matches point to."

**Location:** `workflows/divergent-design.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that step 1.0 defines the keywords and that the command form runs and returns per-line hits across log.md and records; does not establish that the hits stay small (log.md rows are single long lines, so each matching row prints whole).

```markdown
<!-- workflows/divergent-design.md:54-58 -->
#### 1.0 Pre-generation grep — carry forward prior pruning
Before generating new candidates, grep `docs/decisions/*.md` for `Pruned candidates` sections using 2-4 keywords from the diagnosis ...
    grep -B 1 -A 20 "Pruned candidates" docs/decisions/*.md | rg -i "keyword1|keyword2"
```

Executed `timeout 30 rg -n -i "self-improvement|pre-mortem" docs/decisions/`, cwd the worktree, 2026-12-15T00:01:39Z, exit 0: 41 lines, 35,068 bytes, 12 hits in `docs/decisions/log.md` and the rest in `008-`, `012-`, `020-`, `017-` records. Observation, not a verdict change: for common keywords the "read only the matching rows" output can still be tens of KB because each log row is one long line.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `workflows/divergent-design.md:54-58`, `workflows/divergent-design.md:77`, `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-i1/rg-example.txt`

---

## Claim 8: "the upstream-drift audit of 2026-12-14 (item 7, ...) reads the Claude Code 2.1.341 changelog as saying sandboxed commands no longer read SSH or cloud logins by default. Expect `git` over SSH to fail inside the bare-host sandbox until you allow it."

**Location:** `guides/bare-host-hook-wiring.md:127-131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the attribution (audit date, item number, path) and that the note adds nothing beyond the audit's row; does not establish the upstream changelog itself (no egress; the note correctly flags it as unverified).

```markdown
<!-- docs/working/feedback/claude-workflows upstream-drift audit.md:216 -->
| 7 | Functional conflict | 2.1.341 (Dec 9): sandboxed commands no longer read SSH or cloud logins by default. | Bare-host sandbox path only; overlaps `Read(~/.config/gcloud/**)` deny | Low-medium | Expect git over SSH to fail in the bare-host sandbox until allowed. |
```

The audit's header reads "Dec 14, 2026" (`:3`). The guide note restates the version, the claim and the suggested action and names no setting, matching the row.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:3`, `:216`; `guides/bare-host-hook-wiring.md:127-131`

---

## Claim 9: "Pruned the "3-4 larger PRs" ... '3-4 well-described PRs' became 'a few'" and the audit line numbers "(at 97d22f96)" — "audit lines 109-129", "344-346, 445, 459", "150", "77"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:20-24`, `:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each cited audit line at 97d22f96 is the text the branch removed or changed; does not establish line numbers at ec055635 (the doc says text was found by content).

At 97d22f96: `workflows/pr-prep.md:109` is `<!--` and `:129` is `-->`; `workflows/divergent-design.md:344` starts `- **The machine copy: the round claim.**`, `:346` starts `The live prompt is reserved for Path B.`, `:445` starts `- **Round claim** *(optional`, `:459` starts `- [ ] *If DD was invoked within a multi-round`; `workflows/branch-strategy.md:150` starts `**Batch your PR openings.**`; `workflows/divergent-design.md:77` starts `Before generating, scan \`docs/decisions/log.md\``. Each matches a hunk in the diff.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `97d22f96:workflows/pr-prep.md:109-129`, `97d22f96:workflows/divergent-design.md:77,344-346,445,459`, `97d22f96:workflows/branch-strategy.md:150`

---

## Claim 10: "FP-029 (a markdown link to a file or anchor that does not resolve)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:38`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gloss against the FP-029 entry; does not establish whether the cited fix commit generalised to anchors.

```markdown
<!-- docs/failure-patterns.md:171 -->
- **FP-029** 2026-07-14 symptom:dead-markdown-link-to-unmerged-branch-file cause:path-resolution fix:fix-the-path ref:9a749bd
```

The entry is a dead link to a file that existed only on an unmerged branch (fix commit 9a749bd: "de-link broken forward-reference to test-hermeticity.md"). The gloss broadens it to "file or anchor"; the anchor case is not in the entry. A precise gloss: "a markdown link to a file that does not exist on the target branch".

**Legibility-target:** for-author
**Evidence:** `docs/failure-patterns.md:171`, commit 9a749bd

---

## Claim 11: "FP-093 (instruction surfaces that contradict each other)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gloss against the FP-093 entry's symptom and cause; does not establish the entry's original context beyond its tag line.

```markdown
<!-- docs/failure-patterns.md:235 -->
- **FP-093** 2026-08-07 symptom:three-instruction-surfaces-contradict-the-conditional-rule cause:instruction-drift fix:align-the-contract ref:49de1ec
```

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/failure-patterns.md:235`

---

## Claim 12: Quoted current clause "`--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the quote is verbatim in repo `CLAUDE.md` at ec055635 and HEAD (unchanged on the branch); does not establish the upstream 2.1.340 claim in the proposed wording, which the doc flags as not verified.

`grep -c -F` of the exact quoted string returns `1` against `CLAUDE.md` at HEAD and `1` against `ec055635:CLAUDE.md`; `git diff --quiet ec055635 HEAD -- CLAUDE.md` succeeds. The proposed wording's source matches `docs/working/feedback/claude-workflows upstream-drift audit.md:220` ("2.1.340 (Dec 8): acceptEdits asks before every mv; headless needs `Bash(mv *)`.").

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `CLAUDE.md` (Code section, headless rule), `docs/working/feedback/claude-workflows upstream-drift audit.md:220`

---

## Claim 13: "Neither live headless call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) passes `acceptEdits` or runs `mv` today"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:54`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both files' argv construction and any `mv`/move call in them; does not establish that no other headless `claude -p` caller exists (the CLAUDE.md rule names these two as the live ones).

`rg -n -i 'acceptEdits|permission-mode|\bmv\b|rename|shutil\.move|os\.replace'` over both files returns only:

```bash
# test/skills/generate-reports.bash:137
DENY_RECORD_FLAGS=(--disallowedTools 'Bash(**)' --permission-mode dontAsk --permission-prompts none)
```

`scripts/lite-review.py:174` passes `"--tools", "",` (no tools, so no `mv`). generate-reports builds `--tools "$TOOLS_ARG"` (`:236`) from the runner's list, documented as "never a write-capable tool" (`:85`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `test/skills/generate-reports.bash:85,137,236`, `scripts/lite-review.py:174`

---

## Claim 14: DD after the change: Path C "reaches the user *asynchronously* through one artifact" with no remaining reference to the round claim, the multi-round trigger or the machine copy

**Location:** `workflows/divergent-design.md:341-345`, `:418`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers dangling references in `workflows/divergent-design.md` at HEAD and the coherence of Path C prose with its step-4 checklist item; does not establish anything about other files that describe DD's Path C (none found by the Claim 3 grep).

`rg -n -i "round|machine|multi-round|012|self-improvement|retired|loop"` over the file at HEAD returns no `round claim`, `multi-round`, `machine copy` or `012` hit; the only loop mentions are the build loop and line 607 (Claim 4). Path C now reads:

```markdown
<!-- workflows/divergent-design.md:341-345 -->
... The unresolved choice then reaches the user *asynchronously* through one artifact:
- **A `docs/working/questions.md` entry.** File one entry per unresolved Path-C decision, ...
The live prompt is reserved for Path B. What selects Path C over Path B is that no human is present to answer (a build loop, any non-interactive run).
```

and the step-4 checklist item at `:418` ends "**(C)** ... the choice filed as a `you: judgment` entry in `docs/working/questions.md` (one options row per surviving candidate, `Interim:` = the tentative pick)", consistent with the prose. The axis-of-disagreement paragraph (`:347`) still says "on Path C it is what the `questions.md` entry asks the user to settle", consistent.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `workflows/divergent-design.md:341-347`, `:418`, `:607`

---

## Claims Requiring Attention

### Incorrect
- **Claim 2** (`docs/working/research-2026-12-14-dead-text-sweep.md:20`): "Nothing else in pr-prep pointed at the loop" — `workflows/pr-prep.md:376` still says "This re-attempts a Round 1 rejection (commit `3dbcd78`)", same loop run (64625ca77, May 15) and an unreachable commit; reword that sentence to keep its rationale without the round/commit pointer, or correct the research doc's statement.

### Mostly Accurate
- **Claim 10** (`docs/working/research-2026-12-14-dead-text-sweep.md:38`): FP-029 is a dead link to a file on an unmerged branch; drop "or anchor" from the gloss.

### Formatting observation (not a claim)
- `workflows/divergent-design.md:456-457`: removing the last checklist item also removed the blank line, so the `- [ ] The decision is referenced ...` item now runs directly into `## Variant: Epistemic Reasoning`. ATX headings interrupt list paragraphs, so it still renders as a heading, but every other section boundary in the file has a blank line.

## Goal-Alignment Note

The branch's goal is to remove the retired self-improvement loop's residue and drifted text named by triage A7 without leaving new dead text. The DD round-claim removal, branch-strategy link, DD step-1.1 search and bare-host note all check out against the code and docs that exercise them, and no test or script reads the removed text (23 touched-suite tests pass). The one gap against the goal is Claim 2: pr-prep step 6b keeps a "Round 1 rejection (commit `3dbcd78`)" pointer of the same kind as the removed note, while the research doc states nothing else remains. It is outside the audit's named lines (W6 named `pr-prep.md:109-129` only), so the author can either sweep it or narrow the research doc's statement; nothing else blocks merge from a fact-check standpoint.
