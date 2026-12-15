# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep`, branch `docs/dead-text-sweep-duet`)
**Commit:** 454652d6
**Scope:** `git diff ec0556357c5f899e3a90b0b3120805c1e119889f...HEAD -- . ':!docs/reviews'` (6 files) plus commit messages `git log ec055635..HEAD` (a905603c, 6a0c389b, 454652d6). Replicate r3, final confirming pass.
**Checked:** 2026-12-14
**Total claims checked:** 27
**Summary:** 22 verified, 4 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first; no logged pattern matches any claim below.

Scratch / captured output: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f3/bats-run.txt`, `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f3/premortem-probe.txt`. No probe left running.

---

## Claim 1: "Decision log row 93 retired the self-improvement loop"

**Location:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:110`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that log row 93 records the loop's retirement and names decision 012 as history; does not establish anything about the other decisions row 93 supersedes.
**Legibility-target:** for-orchestrator-synthesis

`docs/decisions/log.md:116`: "| 93 | 2026-12-06 | **The self-improvement loop is retired and removed: `scripts/self-improvement.sh`, ... Decisions [008]..., [010]... and [012](012-hypothesis-grammar-for-user-surfaced-evaluation.md) lose the loop they describe; the records stay as history.**" (excerpt ends mid-row; the row's remaining rationale/source cells were read).

**Evidence:** `docs/decisions/log.md:116`

---

## Claim 2: "the self-improvement loop, the only multi-round context that emitted round claims"

**Location:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:110` (same claim in `docs/working/research-2026-12-14-dead-text-sweep.md:21`)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers live and pre-removal code: the loop's script required the section, and no script, skill, hook, test, global instruction or AGENTS.md text at HEAD emits or reads it; does not establish what external (non-repo) consumers might have done.
**Legibility-target:** for-orchestrator-synthesis

The removed loop wrote the section: `git show 9c392ac1^:scripts/self-improvement.sh` line 783 holds "`## Hypothesis: this round's claim`", and its branch naming is `TASK_BRANCH="feat/r${ROUND}-${TASK_ID}"` (line 1157). At HEAD, `rg -n -i "this round's claim|round[ -]claim|multi-round"` over the repo (excluding docs/reviews) hits only decision records (010, 012), `runs/dd-cross-model-2026-07-30/` run data, `archive/`, DD eval transcripts under `test/skills/divergent-design/output/*.jsonl`, `docs/working/` records and audits, `docs/roadmap.md` and `docs/working/questions-archive.md` (paraphrased — no quote available because claim covers absence of code across a ~40-line grep result; no hit is in `scripts/`, `skills/`, `hooks/`, `global-instructions/`, `AGENTS.md` or a `.bats` file other than an unrelated `archive/failure-analysis/test/failure-analysis.bats:257` "multi-round fixture" test).

**Evidence:** `scripts/self-improvement.sh@9c392ac1^:783`, `scripts/self-improvement.sh@9c392ac1^:1157`, `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:83`

---

## Claim 3: "`workflows/divergent-design.md` no longer asks for the `## Hypothesis: this round's claim` section: Path C reaches the user through the `questions.md` entry alone"

**Location:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every mention in DD at HEAD; does not establish that older copies of DD embedded elsewhere (e.g. `runs/dd-cross-model-2026-07-30/prompt.md`) were updated (they are run data, not live).
**Legibility-target:** for-orchestrator-synthesis

`rg -n -i "round claim|this round|multi-round" workflows/divergent-design.md` returns nothing at HEAD. Path C now reads `workflows/divergent-design.md:341`: "The unresolved choice then reaches the user *asynchronously* through one artifact:" followed by the single bullet "- **A `docs/working/questions.md` entry.**" (`:343`), and `:345` "What selects Path C over Path B is that no human is present to answer (a build loop, any non-interactive run)." The checklist's (C) clause at `:418` ends at "`Interim:` = the tentative pick)" with no round-claim clause.

**Evidence:** `workflows/divergent-design.md:341-347`, `workflows/divergent-design.md:418`

---

## Claim 4: "Git history of the pr-prep note: commit 5c01fc4d7 (2026-05-15), merged as `feat/r2-pr-prep-pre-mortem-fallback`, a round-2 branch of the self-improvement loop"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers commit existence, date, merge branch name and that the loop named branches `feat/r${ROUND}-…`; does not establish the round number from loop logs (none survive).
**Legibility-target:** for-orchestrator-synthesis

`git log -1 5c01fc4d7`: "5c01fc4d7 2026-05-15 13:04:43 -0700 feat(pr-prep): add skip-by-default pre-mortem fallback gated on missing artifact". Merge: "4aa408d78 Merge branch 'feat/r2-pr-prep-pre-mortem-fallback'". Loop naming: `TASK_BRANCH="feat/r${ROUND}-${TASK_ID}"` (`scripts/self-improvement.sh@9c392ac1^:1157`).

**Evidence:** commit 5c01fc4d7, merge 4aa408d78, `scripts/self-improvement.sh@9c392ac1^:1157`

---

## Claim 5: "It explained why round R2 ... was distinct from the rejected round R1 (commit 6ee0ae8, no longer reachable)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the removed comment's content and 6ee0ae8's unreachability in this clone; does not establish it is absent from every other clone.
**Legibility-target:** for-orchestrator-synthesis

Removed text (diff of `workflows/pr-prep.md`): "This step is intentionally distinct from the rejected R1 attempt (commit 6ee0ae8, ...)". `git cat-file -t 6ee0ae8` → "fatal: Not a valid object name 6ee0ae8". The step's remaining prose keeps the guarded property: `workflows/pr-prep.md:107` "The default action here is **skip**".

**Evidence:** `workflows/pr-prep.md:107-135` (HEAD), diff hunk `@@ -106,28 +106,6 @@`

---

## Claim 6: "step 6b's ... (commit 64625ca77, two minutes before 5c01fc4d7; 3dbcd78 is unreachable). The round and commit pointer were removed and its rationale kept"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers commit times, unreachability, and that the rationale sentence survives; "same loop run" is inferred from the commit's own "Round 1 rejection" wording and timing (the original 8483d418 is unreachable; 64625ca77 is a cherry-pick landed via PR #36).
**Legibility-target:** for-orchestrator-synthesis

64625ca77 author time 13:02:08 vs 5c01fc4d7 13:04:43 (2 min 35 s). Its message: "This re-attempts the Round 1 rejection (commit 3dbcd78)" and "(cherry picked from commit 8483d418…)". `git cat-file -t 3dbcd78` → not a valid object. Kept rationale at `workflows/pr-prep.md:376`: "The value here is the 5-second conscious check before opening review, not the regex — auto-detection added machinery without changing the author's behavior, so the regex was dropped and the prompt kept."

**Evidence:** commits 64625ca77, 5c01fc4d7, `workflows/pr-prep.md:376`

---

## Claim 7: "a repo-wide `rg` for `round claim`, `multi-round` finds no other caller outside the decision records, run data and eval transcripts"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:21`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers "caller" in the sense of something that invokes DD in a multi-round context or consumes the section; does not establish that the enumeration of non-caller hits is complete — mentions also sit in `archive/`, `docs/working/` DD records ("Not emitted: ... not a multi-round context"), `docs/working/questions-archive.md`, `docs/roadmap.md` and the audit feedback file, none of which is a caller.
**Legibility-target:** for-orchestrator-synthesis

(paraphrased — no quote available because claim covers absence of code; see the grep summary under Claim 2.)

**Evidence:** `docs/working/dd-015-step4-isolation-mechanism.md:387`, `docs/working/dd-branch-verify-without-install.md:204`, `archive/docs/2026-08-06-dd-code-intent-claims.md:957`

---

## Claim 8: "No evaluator ever read the section (decision 012 pillar 1b is producer-only)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:21`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers decision 012's own statement and its 2026-09-21 note; does not establish absence of out-of-repo readers.
**Legibility-target:** for-orchestrator-synthesis

`docs/decisions/012-…md:106`: "This pillar is **producer-only** ... The round-claim evaluator that consumes it lives outside this decision and is not yet wired up". `:108`: "Because nothing consumes round claims, the morning summary does not surface them".

**Evidence:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:106-108`

---

## Claim 9: "the dependent checklist item (459) and Path C clause (418) were removed too"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:31` (also implied by `:21`)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line numbers against the audited commit 97d22f96 the doc says it uses; does not affect the removals themselves, which are correct.
**Legibility-target:** for-author

At 97d22f96, line 459 is the removed item ("459: - [ ] *If DD was invoked within a multi-round generation/picker context*…"), but line 418 is the Decision-presentation-block item ("418: - [ ] The Decision presentation block was rendered before any step-5 doc was written…"); the Path C clause sits in the next item, line 419 (at ec055635 the diff hunk `@@ -416,7 +415,7 @@` also places it at 419). Precise: "Path C clause (419)".

**Evidence:** `workflows/divergent-design.md@97d22f96:418-419`, `workflows/divergent-design.md@97d22f96:459`

---

## Claim 10: "Left in place: line ~607's note that the Diamond 1 worked example was a per-round output of the retired loop" (and, by the brief, no other pr-prep/DD text points at the loop)

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:22`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers pr-prep.md and divergent-design.md at HEAD for loop/round/R1/R2/morning-summary/si- vocabulary; does not cover other workflows.
**Legibility-target:** for-orchestrator-synthesis

`workflows/divergent-design.md:608`: "The Diamond 1 record this section used to cite (`docs/working/feature-ideas-round-1.md`) was a gitignored per-round output of the retired self-improvement loop and was never committed". The only other grep hit, `workflows/pr-prep.md:94` "(Q-085 review R1; …)", is a review round, not the loop.

**Evidence:** `workflows/divergent-design.md:608`, `workflows/pr-prep.md:94`

---

## Claim 11: "linking `pr-prep.md#1-gate-checks` (the anchor review-fix-loop.md already uses) ... the heading `#### 1. Gate checks` was checked to exist"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:23`, `:37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers heading existence, the GitHub-style slug, and prior use; does not establish rendering on hosts with non-GitHub slug rules.
**Legibility-target:** for-orchestrator-synthesis

`workflows/pr-prep.md:82`: "#### 1. Gate checks"; `workflows/review-fix-loop.md:78`: "[pr-prep step 1a](pr-prep.md#1-gate-checks) caps a unit at ~400 code lines".

**Evidence:** `workflows/pr-prep.md:82`, `workflows/review-fix-loop.md:78,80`

---

## Claim 12: "the log is about 157 KB (156,570 bytes measured at ec055635; the audit's ~39k tokens)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:24`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers byte size at ec055635 and HEAD and the audit's figure; the token count is the audit's estimate, not re-measured.
**Legibility-target:** for-orchestrator-synthesis

`git cat-file -s ec055635:docs/decisions/log.md` → 156570 (same at HEAD). Audit W7: "Replace the full scan of `docs/decisions/log.md` (157 KB, about 39k tokens)" (`docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:67`).

**Evidence:** `docs/decisions/log.md`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:67`

---

## Claim 13: "the note is written as the drift audit's claim (item 7) with its source path, per acceptance criterion 4 ... states the residual risk ... as constraint S1 asks of a relaxation"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's criterion 4 and S1's wording; whether the residual-risk sentence is itself accurate is Claim 22b.
**Legibility-target:** for-orchestrator-synthesis

Brief criterion 4: "If the triage's claim cannot be confirmed from the audit text it cites, write the note as the audit's claim, with its source." `docs/constraints.md:15`: "a relaxation that states its residual risk is a valid design."

**Evidence:** `docs/working/briefs/2026-12-14-dead-text-sweep.md` (criterion 4), `docs/constraints.md:15`

---

## Claim 14: FP-029 / FP-093 glosses

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:36-38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each gloss matches its library entry's symptom/cause; does not judge relevance.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:171`: "**FP-029** 2026-07-14 symptom:dead-markdown-link-to-unmerged-branch-file cause:path-resolution"; `:235`: "**FP-093** 2026-08-07 symptom:three-instruction-surfaces-contradict-the-conditional-rule cause:instruction-drift".

**Evidence:** `docs/failure-patterns.md:171`, `docs/failure-patterns.md:235`

---

## Claim 15: "Failure-pattern skip: the one fix(...) commit corrects review findings in docs (a missed residue line, a stale decision note, a missing risk sentence), a recurrence of FP-093's instruction-drift class rather than a new pattern."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:39`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the commit count and the three findings' fit to FP-093; does not judge whether a new FP entry is warranted.
**Legibility-target:** for-author

Count verified: `git log --format=%s ec055635..HEAD | rg -c '^fix\('` → 1 (6a0c389b). Two of the three findings fit FP-093's "instruction surfaces contradict" shape (012's 2026-09-21 note vs DD; a residue line that the sweep's own rule covered). The third, "a missing risk sentence" in the SSH note, is an omission, not two surfaces contradicting each other, so "a recurrence of FP-093's instruction-drift class" is loose for it. Precise: two findings recur FP-093; the third is a one-line omission (a legitimate skip on its own).

**Evidence:** commit 6a0c389b, `docs/failure-patterns.md:235`, `workflows/pr-prep.md:50-74`

---

## Claim 16: "Line numbers in the brief are the audit's (at 97d22f96)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 97d22f96 as the audited commit and the brief's cited lines matching content there; does not check every audit line reference.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/triage-2026-12-14-duet-audits.md:6`: "read-only clone at 97d22f96". At 97d22f96, DD:77 is "Before generating, scan `docs/decisions/log.md`…", DD:344 the machine-copy bullet, DD:445 "- **Round claim**", pr-prep:109 "<!--" and :129 "-->", branch-strategy:150 "**Batch your PR openings.**".

**Evidence:** `docs/working/triage-2026-12-14-duet-audits.md:6`, `workflows/divergent-design.md@97d22f96`, `workflows/pr-prep.md@97d22f96:109-129`

---

## Claim 17: CLAUDE.md current-line quote "`--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers verbatim match; does not evaluate the proposed wording.
**Legibility-target:** for-orchestrator-synthesis

`rg -F` of the exact quoted string matches `CLAUDE.md:10`.

**Evidence:** `CLAUDE.md:10`

---

## Claim 18: audit item 11 quote "2.1.340 (Dec 8): acceptEdits asks before every mv; headless needs `Bash(mv *)`"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:50`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers fidelity to the audit text; the upstream changelog itself is not checked (no egress), and the doc says so ("not verified from the sandbox").
**Legibility-target:** for-orchestrator-synthesis

`docs/working/feedback/claude-workflows upstream-drift audit.md:220`: "| 11 | Functional (minor) | 2.1.340 (Dec 8): acceptEdits asks before every mv; headless needs `Bash(mv *)`. |".

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:220`

---

## Claim 19: "Neither live headless call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) passes `acceptEdits` or runs `mv` today (`rg` at ec055635)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:56`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hard-coded argv in both files at ec055635 and HEAD; does not establish what an operator could add through `generate-reports.bash`'s `CLAUDE_FLAGS` pass-through.
**Legibility-target:** for-orchestrator-synthesis

`git grep -n -E 'acceptEdits|\bmv\b' <rev> -- scripts/lite-review.py test/skills/generate-reports.bash` returns nothing at ec055635 or HEAD (paraphrased — no quote available because claim covers absence of code). The calls are `"claude", "-p",` (`scripts/lite-review.py:170`) and `claude_args=(-p --system-prompt-file "$SKILL_FILE"` (`test/skills/generate-reports.bash:227`).

**Evidence:** `scripts/lite-review.py:170`, `test/skills/generate-reports.bash:94,227`

---

## Claim 20: "pr-prep step 1c's pre-mortem fallback is skipped whenever any `docs/working/pre-mortem-*.md` exists, not only one for the branch, and the tracked `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` always matches, so the fallback never fires in this repo"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the snippet's suppression branch in a checkout of this repo; does not establish behavior in other repos or when the tracked file is removed.
**Legibility-target:** for-orchestrator-synthesis

`workflows/pr-prep.md:113`: "PREMORTEM_EXISTS=$(find docs/working -maxdepth 1 -name 'pre-mortem-*.md' -type f 2>/dev/null | head -1)"; `:119`: "if [[ -z "$PREMORTEM_EXISTS" ]] && { … }; then" (enclosing block read to `:126`). `git ls-files 'docs/working/pre-mortem-*.md'` → `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` (also in ec055635's tree). Executed part (a) of the snippet: command `timeout 10 bash -c 'PREMORTEM_EXISTS=$(find docs/working -maxdepth 1 -name "pre-mortem-*.md" -type f 2>/dev/null | head -1); …'`, cwd `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep`, 2026-12-15T00:11:24Z, exit 0, output `PREMORTEM_EXISTS=docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` / `suppressed`.

**Evidence:** `workflows/pr-prep.md:111-126`, `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f3/premortem-probe.txt`

---

## Claim 21: "the upstream-drift audit of 2026-12-14 (item 7, …) reads the Claude Code 2.1.341 changelog as saying sandboxed commands no longer read SSH or cloud logins by default. Expect `git` over SSH to fail inside the bare-host sandbox."

**Location:** `guides/bare-host-hook-wiring.md:127-131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers attribution and that the note says no more than the audit; the 2.1.341 changelog itself is not verified (no egress), which the note states ("not verified from inside the container").
**Legibility-target:** for-orchestrator-synthesis

`docs/working/feedback/claude-workflows upstream-drift audit.md:216`: "| 7 | Functional conflict | 2.1.341 (Dec 9): sandboxed commands no longer read SSH or cloud logins by default. | Bare-host sandbox path only; … | Expect git over SSH to fail in the bare-host sandbox until allowed. |". The note names no setting and no date beyond the audit's.

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:216`, `guides/bare-host-hook-wiring.md:126-133`

---

## Claim 22a: "re-allowing `~/.ssh` reads: that would make the keys readable to every sandboxed command"

**Location:** `guides/bare-host-hook-wiring.md:131-133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the consequence given the audit's description of the new default (sandbox-wide read rule); does not establish Claude Code's per-command scoping, which cannot be checked offline.
**Legibility-target:** for-orchestrator-synthesis

(paraphrased — no quote available because the property is a sandbox-wide read setting described only in the upstream changelog, which the audit summarizes at `…upstream-drift audit.md:216`; a sandbox read allowance is not per-command.)

**Evidence:** `guides/bare-host-hook-wiring.md:123-133`

---

## Claim 22b: "… and undo the credential `denyRead` above."

**Location:** `guides/bare-host-hook-wiring.md:133`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the denyRead as the guide defines it ("mirror the credential deny list") against the deny list the repo ships; does not establish the contents of any particular host's hand-edited `settings.json` (the guide says it "has no history").
**Legibility-target:** for-author

The guide defines the denyRead as a mirror: `guides/bare-host-hook-wiring.md:123` "Set `denyRead` to mirror the credential deny list". The repo's credential deny list has no `~/.ssh` entry: `hooks/wiring.json:136-140` "\"Read(/{{CLAUDE_DIR}}/.credentials.json)\", \"Bash(*.credentials.json*)\", \"Read(~/.config/gcloud/**)\", \"Read(~/.npmrc)\"" (followed by Edit rules only, block ends `:145`). Re-allowing `~/.ssh` reads therefore would not undo that denyRead; it would undo 2.1.341's new default. The note is also internally inconsistent with that reading: if the host denyRead already covered `~/.ssh`, `git` over SSH would have failed before 2.1.341 and the note would be moot. The practical advice (prefer running `git` outside the sandbox) still holds. Precise version: "…readable to every sandboxed command, which is the exposure 2.1.341's default now closes (the credential `denyRead` above does not list `~/.ssh`)" — or add `~/.ssh` to the mirrored list if that is intended.

**Evidence:** `guides/bare-host-hook-wiring.md:123-133`, `hooks/wiring.json:134-146`

---

## Claim 23: "each still within the size cap of [pr-prep step 1a](pr-prep.md#1-gate-checks)"

**Location:** `workflows/branch-strategy.md:150`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the anchor resolves to the section holding step 1a and its cap; does not check rendered-link behavior on any specific host.
**Legibility-target:** for-orchestrator-synthesis

`workflows/pr-prep.md:82` "#### 1. Gate checks" then `:86` "**a. Size gate (hard cap: ~400 code lines per review unit).**" (excerpt ends mid-paragraph; section continues to `:135` — read).

**Evidence:** `workflows/pr-prep.md:82-135`

---

## Claim 24: DD step 1.1 search instruction: "`docs/decisions/log.md` alone is about 157 KB (some 39k tokens, December 2026) … Use the step-1.0 keywords, e.g. `rg -n -i "keyword1|keyword2" docs/decisions/`"

**Location:** `workflows/divergent-design.md:77`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers size, existence of step-1.0 keywords, and that the rg form runs and matches log rows; does not test real-world recall of keyword search vs a full read.
**Legibility-target:** for-orchestrator-synthesis

Step 1.0 exists and defines keywords: `workflows/divergent-design.md:54` "#### 1.0 Pre-generation grep — carry forward prior pruning", `:56` "using 2-4 keywords from the diagnosis". Size: 156,570 bytes (Claim 12). The rg form ran in a fresh temp dir with a fixture `docs/decisions/log.md`: `rg -n -i "cache|baz" docs/decisions/` printed `docs/decisions/log.md:1:| 1 | foo cache |`, exit 0 (2026-12-15, cwd a `mktemp -d` dir; output shown inline in this session only, not captured to a file — treat as static-plus-spot-check).

**Evidence:** `workflows/divergent-design.md:54-77`, `docs/decisions/log.md`

---

## Claim 25: "The template requires a `Decisions referenced:` line … An earlier version tried to auto-detect citations by scanning `Relevant paths` fields in `docs/decisions/*.md`."

**Location:** `workflows/pr-prep.md:376`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the history of the auto-detect attempt in reachable git history; does not affect the kept rationale, which reads correctly.
**Legibility-target:** for-author

`git log -S'Relevant paths' -- workflows/pr-prep.md` returns only 64625ca77 (the commit that added the manual line); no reachable pr-prep version ever shipped auto-detection. The attempt was the rejected Round 1 commit 3dbcd78 ("This re-attempts the Round 1 rejection (commit 3dbcd78) that scanned docs/decisions/*.md for `Relevant paths` fields via awk/grep", 64625ca77 message), which is unreachable. "An earlier version" therefore reads as shipped history when it was a rejected attempt. Precise: "An earlier, rejected attempt tried …". The rationale sentence that follows still reads correctly.

**Evidence:** `workflows/pr-prep.md:374-376`, commit 64625ca77

---

## Claim 26: commit a905603c: "Remove the retired self-improvement loop's residue from pr-prep step 1c (R1/R2 separability note) and divergent-design (round-claim bullet, record subsection, checklist item and Path C clause). Point branch-strategy's PR batching at pr-prep step 1a's cap … Replace DD's full decision-log scan with a targeted rg."

**Location:** commit a905603c
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listed changes against the final diff; does not re-check intermediate states beyond 6a0c389b's blank-line fix.
**Legibility-target:** for-orchestrator-synthesis

All listed removals appear in the diff hunks (`@@ -106,28 +106,6 @@` pr-prep; DD `@@ -338,12 +338,11 @@`, `@@ -416,7 +415,7 @@`, `@@ -442,7 +441,6 @@`, `@@ -456,7 +454,6 @@`, `@@ -74,7 +74,7 @@`; branch-strategy `@@ -147,7 +147,7 @@`).

**Evidence:** `git diff ec055635...HEAD`

---

## Claim 27: commit 6a0c389b: "Remove pr-prep step 6b's Round 1 rejection pointer …, append a dated note to decision 012 …, state the residual risk in the bare-host SSH note, restore a blank line in DD, correct the research doc. Adds the pass-1 review reports and rubric." and "decision 012 amended by an appended dated note, not by editing the 2026-09-21 note."

**Location:** commit 6a0c389b
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's file list and hunks; the accuracy of the residual-risk sentence it added is Claim 22b.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 6a0c389b`: 012 (+2), four `docs/reviews/*-i1.md`/rubric files, research doc, bare-host guide, `workflows/divergent-design.md | 1 +` (the hunk adds the blank line before "## Variant: Epistemic Reasoning"), `workflows/pr-prep.md | 2 +-`. The 012 diff is a pure 2-line addition after `:108`; the 2026-09-21 note is unchanged. Commit 454652d6 adds one line (the Failure-pattern skip, Claim 15).

**Evidence:** commits 6a0c389b, 454652d6; `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:108-110`

---

Test run (context, not a claim): `timeout 300 bats test/pr-prep-size-gate.bats test/pivot-consistency.bats test/workflow-required-sections.bats test/skills/divergent-design-router.bats`, cwd worktree, started 2026-12-15T00:09:54Z, exit 0, 18/18 ok — `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f3/bats-run.txt`. No live test greps for the removed text.

## Claims Requiring Attention

### Incorrect
- **Claim 22b** (`guides/bare-host-hook-wiring.md:133`): re-allowing `~/.ssh` reads would not "undo the credential `denyRead` above": that denyRead mirrors the credential deny list (`hooks/wiring.json:136-140`), which has no `~/.ssh` entry. It would undo 2.1.341's new default. Reword the clause (or add `~/.ssh` to the mirrored list if intended). Low severity: the advice itself stands.

### Stale
- none

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-14-dead-text-sweep.md:31`): Path C checklist clause was audit line 419, not 418.
- **Claim 15** (`docs/working/research-2026-12-14-dead-text-sweep.md:39`): the "missing risk sentence" finding is an omission, not FP-093 instruction drift; two of three findings fit.
- **Claim 25** (`workflows/pr-prep.md:376`): "An earlier version" was a rejected, never-shipped attempt; say "an earlier, rejected attempt".

### Unverifiable
- none (the 2.1.340/2.1.341 changelog content is attributed to the audit in both places, not asserted, so it is not verdicted as a claim)

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to the OUTPUT path below, structured per the code-fact-check skill, with `Commit: 454652d6` in its header.
- Answered: yes — all nine flagged claim areas and the three commit messages checked; report saved with `Commit: 454652d6`.
- Out of scope: files under docs/reviews/ (context only); whether workflow edits count as "instruction files" under the brief's out-of-scope list (a policy question, not a factual claim); the brief's status line (to change at merge).
- Escalate: Claim 22b (one clause in the bare-host SSH note contradicts the shipped deny list).
- Decisions I made: read "the credential deny list" as `hooks/wiring.json`'s `permissions.deny`, the only one the repo ships; split Claim 22 because its consequence holds while its mechanism does not.
