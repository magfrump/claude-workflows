# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep`, branch `docs/dead-text-sweep-duet`)
**Commit:** 454652d6
**Scope:** `git diff ec0556357c5f899e3a90b0b3120805c1e119889f...HEAD -- . ':!docs/reviews'` (6 files: decision 012, research doc, `guides/bare-host-hook-wiring.md`, `workflows/branch-strategy.md`, `workflows/divergent-design.md`, `workflows/pr-prep.md`) plus commit messages `git log ec055635..HEAD` (a905603c, 6a0c389b, 454652d6). Final confirming pass, replicate r1.
**Checked:** 2026-12-14
**Total claims checked:** 23
**Summary:** 16 verified, 6 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 8 entries) was read first; no claim below matches a logged pattern.

Executed-probe captures live under the scratch dir `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f1/` (session scratch, not committed).

---

## Claim 1: "Decision log row 93 retired the self-improvement loop, the only multi-round context that emitted round claims"

**Location:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:110`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that row 93 retires the loop and that no other *multi-round* context emitting round claims exists in live surfaces; does not establish that only the loop ever emitted a round claim (one standalone Path-C DD did, see below).
**Legibility-target:** for-orchestrator-synthesis

Row 93 reads: `docs/decisions/log.md:116` — "| 93 | 2026-12-06 | **The self-improvement loop is retired and removed: `scripts/self-improvement.sh`, ..." and later "Decisions [008] ..., [010] ... and [012] ... lose the loop they describe; the records stay as history." `rg -n "this round's claim|round claim|round-claim|multi-round" scripts skills workflows hooks test global-instructions AGENTS.md --glob '!*.jsonl'` returns nothing at HEAD (paraphrased — no quote available because claim covers absence of code, no matching grep results). Residue for the reader: `archive/docs/2026-08-06-dd-code-intent-claims.md:957` ("## 8. Round claim") was emitted by a DD whose header says "**Calling context:** standalone" (`:4`), triggered by Path C, not by a multi-round context. The note's appositive restricts to multi-round contexts, so it stays true; a reader taking it as "the only emitter of round claims" would be slightly off.

**Evidence:** `docs/decisions/log.md:116`, `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:110`, `archive/docs/2026-08-06-dd-code-intent-claims.md:3-4,957-962`

---

## Claim 2: "`workflows/divergent-design.md` no longer asks for the `## Hypothesis: this round's claim` section: Path C reaches the user through the `questions.md` entry alone"

**Location:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:110`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers DD's text at HEAD (Path C lead-in, bullets, checklists, step 5 record body); does not establish behaviour of agents running older cached copies of the workflow.
**Legibility-target:** for-orchestrator-synthesis

`workflows/divergent-design.md:340`: "The unresolved choice then reaches the user *asynchronously* through one artifact:" followed by the single bullet `:342` "- **A `docs/working/questions.md` entry.** ... This entry is how the choice reaches the user; nothing else in the loop puts it in front of them." `rg -l "this round's claim"` over the repo (excluding `docs/reviews/` and `*.jsonl`) returns only `docs/decisions/012-...md` and `docs/working/questions-archive.md` (paraphrased — no quote available because claim covers absence, grep result list). The Path C checklist clause and step-5 subsection/gate are deleted in the diff.

**Evidence:** `workflows/divergent-design.md:340-344`, `workflows/divergent-design.md:418`

---

## Claim 3: "Git history of the pr-prep note: commit 5c01fc4d7 (2026-05-15), merged as `feat/r2-pr-prep-pre-mortem-fallback`, a round-2 branch of the self-improvement loop"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's existence, date, the merge branch name and that `git log -S` attributes the comment's addition to it; does not independently establish the SI-loop round membership beyond the `r2` naming and the commit body's R1/R2 framing.
**Legibility-target:** for-orchestrator-synthesis

`git log -1 5c01fc4d7`: "5c01fc4d7 2026-05-15 13:04:43 -0700 feat(pr-prep): add skip-by-default pre-mortem fallback gated on missing artifact". `git log -S'pr-prep-pre-mortem-fallback-r2' -- workflows/pr-prep.md` lists only a905603c6 (removal) and 5c01fc4d7 (addition). Merge `4aa408d78 Merge branch 'feat/r2-pr-prep-pre-mortem-fallback'` has parent `5c01fc4d7e90...`. Its body: "An HTML comment embedded in the step records why this is separable from the rejected R1 attempt (commit 6ee0ae8 ...)".

**Evidence:** commit 5c01fc4d7, merge 4aa408d78

---

## Claim 4: "rejected round R1 (commit 6ee0ae8, no longer reachable) ... The step's own prose (skip by default, artifact suppresses it) already says what the note guarded."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:20`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 6ee0ae8's unreachability and that step 1c's remaining prose states skip-by-default and artifact suppression; does not establish whether the suppression is branch-scoped in practice (see Claim 17).
**Legibility-target:** for-orchestrator-synthesis

`git cat-file -t 6ee0ae8` → "fatal: Not a valid object name 6ee0ae8". `workflows/pr-prep.md:107`: "The default action here is **skip**; the trigger fires only when both conditions below hold." and the snippet `:112` "# (a) Does a branch-scoped pre-mortem artifact already exist?" with `:119` `if [[ -z "$PREMORTEM_EXISTS" ]] && ...`.

**Evidence:** `workflows/pr-prep.md:107-127`

---

## Claim 5: "step 6b's 'This re-attempts a Round 1 rejection (commit `3dbcd78`)' (commit 64625ca77, two minutes before 5c01fc4d7; 3dbcd78 is unreachable)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers 64625ca77 as the commit that added the line, its timestamp, and 3dbcd78's unreachability; does not establish that 64625ca77 came from the same SI loop run beyond same-day timing and its "Round 1 rejection" wording (it landed on main via PR #36, `feat/land-triaged-merges`, 2026-06-24, not with the r2 merges).
**Legibility-target:** for-orchestrator-synthesis

`git log -1 64625ca77` → "2026-05-15 13:02:08 -0700 feat(pr-prep): require manual Decisions-referenced checklist line" (2 min 35 s before 5c01fc4d7's 13:04:43). Its body: "This re-attempts the Round 1 rejection (commit 3dbcd78) that scanned docs/decisions/*.md for `Relevant paths` fields". `git cat-file -t 3dbcd78` → "fatal: Not a valid object name". `git log -S'Round 1 rejection' -- workflows/pr-prep.md` → 6a0c389b1 and 64625ca77 only.

**Evidence:** commits 64625ca77, 6a0c389b, merge c69f4a043

---

## Claim 6: "All of them apply only 'when DD is invoked within a multi-round generation/picker context'; the only such context was the self-improvement loop (a repo-wide `rg` for `round claim`, `multi-round` finds no other caller outside the decision records, run data and eval transcripts)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:22`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that no multi-round caller of DD exists outside the loop; does not establish that the rg's other hits are limited to the three named categories (they are not).
**Legibility-target:** for-author

The conclusion holds: no hit is a multi-round caller. But `rg -l -i 'round claim|multi-round'` (excluding `docs/reviews/`, `*.jsonl`) also hits files outside "decision records, run data and eval transcripts": `archive/docs/2026-08-06-dd-code-intent-claims.md`, `archive/docs/2026-09-18-dd-self-improvement-loop-future.md`, `archive/failure-analysis/test/failure-analysis.bats`, `docs/working/dd-015-step4-isolation-mechanism.md:387` ("Not emitted: this is a standalone single-shot DD, not a multi-round context."), `docs/working/dd-branch-verify-without-install.md:204` (same line), `docs/working/proposal-2026-09-27-smaller-review-units.md:97`, `docs/working/questions-archive.md`. The archived 2026-08-06 DD *emitted* a round claim from a standalone Path-C run (`:957`). Precise version: "finds no other multi-round caller; the other hits are archived DD records, DD outputs that note they did not emit one, and history".

**Evidence:** `archive/docs/2026-08-06-dd-code-intent-claims.md:4,957`, `docs/working/dd-015-step4-isolation-mechanism.md:387`, `docs/working/dd-branch-verify-without-install.md:204`

---

## Claim 7: After the change, no other live doc describes DD as keeping the round-claim section (decision 012 now has a dated note)

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:22` (claim as framed in the review brief)
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers workflows, skills, scripts, hooks, tests, global-instructions, AGENTS.md, decision 012 and `docs/spikes`; does not establish that dev-cycle-owned files are current (roadmap residue below).
**Legibility-target:** for-author

No workflow/skill/script/hook/test file mentions the section (Claim 2 grep). One live dev-cycle file still frames it as an open item: `docs/roadmap.md:528` — "The Ideas 'Outcome check for merged changes' and 'Subtraction pass at the deep audit' can now be briefed; the loop asks them to decide the divergent-design round-claim section, `scripts/skill-usage-report.sh` and `classify_skill_path`, which lost their only callers." This branch has now made that decision. The brief puts `docs/roadmap.md` out of scope ("the dev cycle owns those"), so this is a note for the dev cycle, not a defect of the diff; the research doc does not mention it.

**Evidence:** `docs/roadmap.md:528`, `docs/working/briefs/2026-12-14-dead-text-sweep.md` (Out of scope)

---

## Claim 8: "Left in place: line ~607's note that the Diamond 1 worked example was a per-round output of the retired loop" (and no other pr-prep/DD text points at the retired loop)

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:23`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers pr-prep and DD at HEAD for `self-improvement|round claim|multi-round|R1|R2|Round 1|morning summary`; does not cover other workflows.
**Legibility-target:** for-orchestrator-synthesis

The grep yields two hits only. `workflows/divergent-design.md:608`: "The Diamond 1 record this section used to cite (`docs/working/feature-ideas-round-1.md`) was a gitignored per-round output of the retired self-improvement loop and was never committed" (line 608, "~607" is within tolerance). `workflows/pr-prep.md:94` "(Q-085 review R1; ...)" is a review round, unrelated to the loop.

**Evidence:** `workflows/divergent-design.md:608`, `workflows/pr-prep.md:94`

---

## Claim 9: branch-strategy link `pr-prep.md#1-gate-checks` points at "the size cap of pr-prep step 1a" ("the anchor review-fix-loop.md already uses"; heading `#### 1. Gate checks` checked to exist)

**Location:** `workflows/branch-strategy.md:150`; `docs/working/research-2026-12-14-dead-text-sweep.md:24,39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers anchor slug resolution under GitHub-style slugging and that step 1a (the cap) sits under that heading; does not establish rendering in non-GitHub viewers.
**Legibility-target:** for-orchestrator-synthesis

`workflows/pr-prep.md:82` "#### 1. Gate checks" (slug `1-gate-checks`), then `:86` "**a. Size gate (hard cap: ~400 code lines per review unit).**" `workflows/review-fix-loop.md:78`: "[pr-prep step 1a](pr-prep.md#1-gate-checks) caps a unit at ~400 code lines". No other heading in pr-prep slugs to the same id (heading list paraphrased — no quote available because claim is about file structure, from `rg -n '^#+ '`).

**Evidence:** `workflows/pr-prep.md:82-86`, `workflows/review-fix-loop.md:78`, `workflows/branch-strategy.md:150`

---

## Claim 10: "`docs/decisions/log.md` alone is about 157 KB (some 39k tokens, December 2026)" / "156,570 bytes measured at ec055635; the audit's ~39k tokens"

**Location:** `workflows/divergent-design.md:77`; `docs/working/research-2026-12-14-dead-text-sweep.md:25`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers byte size at ec055635 and HEAD and the audit's token figure; does not establish a tokenizer-measured count.
**Legibility-target:** for-orchestrator-synthesis

`wc -c docs/decisions/log.md` → 156570 at HEAD and at ec055635 (log unchanged on the branch). Audit row W7: `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:67` "Replace the full scan of `docs/decisions/log.md` (157 KB, about 39k tokens)". 156570/4 = 39142.5 (python3), consistent with the ~4 bytes/token heuristic.

**Evidence:** `docs/decisions/log.md`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:67`

---

## Claim 11: "Use the step-1.0 keywords, e.g. `rg -n -i \"keyword1|keyword2\" docs/decisions/`"

**Location:** `workflows/divergent-design.md:77`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that step 1.0 defines keywords and the rg form runs and returns matching log rows and records; does not establish recall for any particular decision topic.
**Legibility-target:** for-orchestrator-synthesis

`workflows/divergent-design.md:54-56`: "#### 1.0 Pre-generation grep — carry forward prior pruning ... using 2-4 keywords from the diagnosis". Executed: command `timeout 20 rg -n -i "self-improvement|round claim" docs/decisions/`, cwd `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep`, exit 0, 2026-12-14T16:10:24-08:00, 39 matching lines.

**Evidence:** `workflows/divergent-design.md:54-58,77`; output `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f1/rg-example.txt`

---

## Claim 12: "After review pass 1 (security, Low) it also states the residual risk of re-allowing SSH reads and prefers running that `git` outside the sandbox, as constraint S1 asks of a relaxation."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:26`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers S1's wording; does not assess the residual-risk sentence's content (Claim 19b).
**Legibility-target:** for-author

`docs/constraints.md:15` S1: "a relaxation that states its residual risk is a valid design." S1 recognises such a relaxation as valid; it does not "ask" one. Precise version: "as constraint S1 allows of a relaxation that states its risk". Also, the note itself recommends against the relaxation rather than making one.

**Evidence:** `docs/constraints.md:15`

---

## Claim 13: "the dependent checklist item (459) and Path C clause (418) were removed too"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:33`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line numbers at ec055635 and 97d22f96; does not affect the removal itself, which is correct.
**Legibility-target:** for-author

At both ec055635 and the audit's 97d22f96, `git show <rev>:workflows/divergent-design.md | rg -n` places "- [ ] The decision resolved down exactly one path" at line 419, not 418; the checklist item "*If DD was invoked within a multi-round ...*" is at 459 as stated. Line 22 of the same doc correctly cites the audit's 344-346, 445, 459.

**Evidence:** `git show ec055635:workflows/divergent-design.md` line 419, `git show 97d22f96:workflows/divergent-design.md` line 419

---

## Claim 14: FP-029 gloss "(a markdown link to a file that does not exist on the target branch ...)" and FP-093 gloss "(instruction surfaces that contradict each other)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:38-40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the glosses against the library entries; does not establish that no other FP entry is relevant.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:171`: "- **FP-029** 2026-07-14 symptom:dead-markdown-link-to-unmerged-branch-file cause:path-resolution ...". `:235`: "- **FP-093** 2026-08-07 symptom:three-instruction-surfaces-contradict-the-conditional-rule cause:instruction-drift fix:align-the-contract".

**Evidence:** `docs/failure-patterns.md:171,235`

---

## Claim 15: "Failure-pattern skip: the one fix(...) commit corrects review findings in docs ..., a recurrence of FP-093's instruction-drift class rather than a new pattern."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:41`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of fix commits, that the gate's `fp_has` accepts this list-item line, and that the reasoning matches FP-093's cause; does not establish the gate's verdict on this branch (not run).
**Legibility-target:** for-orchestrator-synthesis

`git log --format=%s ec055635..HEAD | rg '^fix'` → one line, "fix(docs): address review pass 1 on the dead-text sweep". `scripts/build-loop.sh:1813`: `fp_has() { LC_ALL=C awk -v k="$1" '{ sub(/\r$/, ""); sub(/^[ \t]*/, ""); sub(/^[-*] /, "") } index($0, k) == 1 && substr($0, length(k) + 1) ~ /[^ \t]/ ...` — leading `- ` is stripped, so the list-item form at `:41` satisfies "a line starting 'Failure-pattern skip:'" with a reason. FP-093's `cause:instruction-drift` fits a stale decision note contradicting the workflow.

**Evidence:** `scripts/build-loop.sh:1813,1884-1887`, `docs/failure-patterns.md:235`

---

## Claim 16: Quoted CLAUDE.md clause "`--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable." and drift item 11 quote

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:50,52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers verbatim match of both quotes; does not verify the upstream 2.1.340 changelog (no egress).
**Legibility-target:** for-orchestrator-synthesis

`rg -nF` of the exact clause matches `CLAUDE.md:10`. Audit row: `docs/working/feedback/claude-workflows upstream-drift audit.md:220` "| 11 | Functional (minor) | 2.1.340 (Dec 8): acceptEdits asks before every mv; headless needs `Bash(mv *)`. |" — matches the quoted text.

**Evidence:** `CLAUDE.md:10`, `docs/working/feedback/claude-workflows upstream-drift audit.md:220`

---

## Claim 17: "Neither live headless call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) passes `acceptEdits` or runs `mv` today (`rg` at ec055635)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:56`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two named files (unchanged between ec055635 and HEAD); does not cover helpers they might source or import.
**Legibility-target:** for-orchestrator-synthesis

`rg -n 'acceptEdits|\bmv\b' scripts/lite-review.py test/skills/generate-reports.bash` → no matches, exit 1 (paraphrased — no quote available because claim covers absence, no matching grep results). `git diff ec055635 HEAD --stat` on both files is empty.

**Evidence:** `scripts/lite-review.py`, `test/skills/generate-reports.bash`

---

## Claim 18: "pr-prep step 1c's pre-mortem fallback is skipped whenever any `docs/working/pre-mortem-*.md` exists, not only one for the branch, and the tracked `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` always matches, so the fallback never fires in this repo."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the glob's behaviour on the current tree; does not establish behaviour after that tracked file is removed or archived.
**Legibility-target:** for-author

`workflows/pr-prep.md:113`: `PREMORTEM_EXISTS=$(find docs/working -maxdepth 1 -name 'pre-mortem-*.md' -type f 2>/dev/null | head -1)` and `:119` `if [[ -z "$PREMORTEM_EXISTS" ]] && ...`. Executed: the `PREMORTEM_EXISTS` line plus `git ls-files --error-unmatch docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`, cwd `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep`, exit 0, 2026-12-14T16:11:26-08:00; output `PREMORTEM_EXISTS=docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` and the file is tracked.

**Evidence:** `workflows/pr-prep.md:112-127`; output `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f1/premortem-probe.txt`

---

## Claim 19a: "the upstream-drift audit of 2026-12-14 (item 7, ...) reads the Claude Code 2.1.341 changelog as saying sandboxed commands no longer read SSH or cloud logins by default. Expect `git` over SSH to fail inside the bare-host sandbox."

**Location:** `guides/bare-host-hook-wiring.md:127-131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers attribution to audit item 7 and that the note says no more than the audit about 2.1.341; does not verify the upstream changelog itself (no egress; note is labelled unverified).
**Legibility-target:** for-orchestrator-synthesis

`docs/working/feedback/claude-workflows upstream-drift audit.md:216`: "| 7 | Functional conflict | 2.1.341 (Dec 9): sandboxed commands no longer read SSH or cloud logins by default. | Bare-host sandbox path only; ... | Expect git over SSH to fail in the bare-host sandbox until allowed. |". The note's two sentences restate this and drop "until allowed"; it adds no setting name or version detail beyond the audit.

**Evidence:** `guides/bare-host-hook-wiring.md:127-131`, `docs/working/feedback/claude-workflows upstream-drift audit.md:216`

---

## Claim 19b: "re-allowing `~/.ssh` reads: that would make the keys readable to every sandboxed command and undo the credential `denyRead` above."

**Location:** `guides/bare-host-hook-wiring.md:131-133`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the "undo the credential denyRead above" mechanism against the guide's instruction and the repo's credential deny list; the "keys readable to every sandboxed command" half is consistent; does not establish what a given host's hand-written `denyRead` actually contains.
**Legibility-target:** for-author

The guide's instruction above is `guides/bare-host-hook-wiring.md:123`: "Set `denyRead` to mirror the credential deny list". The repo's credential deny list is `hooks/wiring.json:137-140`: `"Read(/{{CLAUDE_DIR}}/.credentials.json)"`, `"Bash(*.credentials.json*)"`, `"Read(~/.config/gcloud/**)"`, `"Read(~/.npmrc)"`. No entry names `~/.ssh`, and `rg -i ssh` over the guide, `hooks/wiring.json`, `hooks/` and `global-instructions/` hits only the new note (paraphrased — no quote available because claim covers absence, grep results). So re-allowing `~/.ssh` reads would leave that `denyRead` intact; what it would undo is the new 2.1.341 upstream default the note just described. The practical advice (run SSH `git` outside the sandbox) still holds, but a reader may infer that the guide's `denyRead` already protects SSH keys, which on a pre-2.1.341 host it does not. Precise version: "that would make the keys readable to every sandboxed command, which the credential `denyRead` above does not cover." (Security review i1 suggested similar "undoing the credential denyRead" wording; this verdict is independent of it.)

**Evidence:** `guides/bare-host-hook-wiring.md:123,131-133`, `hooks/wiring.json:137-140`

---

## Claim 20: "An earlier version tried to auto-detect citations by scanning `Relevant paths` fields in `docs/decisions/*.md`." (step 6b rewording keeps the rationale)

**Location:** `workflows/pr-prep.md:376`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the rewording asserts about history and that the rationale is kept and still reads; does not judge style.
**Legibility-target:** for-author

The rationale survives: `workflows/pr-prep.md:376` "The value here is the 5-second conscious check before opening review, not the regex — auto-detection added machinery without changing the author's behavior, so the regex was dropped and the prompt kept." The paragraph reads correctly. History: `git log --all -S'Relevant paths' -- workflows/pr-prep.md` → only 64625ca77, the commit that added the manual line, and the auto-detect attempt 3dbcd78 is unreachable (Claim 5). No reachable version of pr-prep ever auto-detected; it was a rejected attempt. Precise version: "An earlier, rejected attempt tried ...".

**Evidence:** `workflows/pr-prep.md:376`, commits 64625ca77, 3dbcd78 (unreachable)

---

## Claim 21: Commit a905603c message: removes step 1c note and DD's round-claim bullet, record subsection, checklist item and Path C clause; branch-strategy points at step 1a's cap; targeted rg; SSH note as the audit's claim

**Location:** commit a905603c
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed change against `git show a905603c`; does not re-check later amendments (Claim 22).
**Legibility-target:** for-orchestrator-synthesis

Each listed edit appears in the diff (paraphrased — no quote available because behavior spans five files; the hunks are those shown in the branch diff for pr-prep 1c, DD :77/:340-345/:419/:445/:459, branch-strategy :150, bare-host :127-130).

**Evidence:** commit a905603c

---

## Claim 22: Commit 6a0c389b message: removes 6b's Round 1 pointer, appends a dated 012 note (2026-09-21 note unedited), states SSH residual risk, "restore a blank line in DD", corrects the research doc, adds pass-1 review reports and rubric

**Location:** commit 6a0c389b
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed change in `git show --stat` and the DD hunk; does not assess the review reports' content.
**Legibility-target:** for-orchestrator-synthesis

`git show 6a0c389b -- workflows/divergent-design.md` adds a single `+` blank line before "## Variant: Epistemic Reasoning" (restoring the one a905603c removed with the checklist item). Stat lists decision 012 (+2), four `docs/reviews/*-i1.md`/rubric files, research doc, bare-host guide, DD (+1), pr-prep (1 line changed). The 012 diff only appends; the 2026-09-21 note at `:108` is unchanged. The brief says "Policy: review", matching "Review policy brief".

**Evidence:** commit 6a0c389b, `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:108-110`, `docs/working/briefs/2026-12-14-dead-text-sweep.md`

---

## Claim 23: Commit 454652d6 "docs(research): record the failure-pattern skip for the review fix"

**Location:** commit 454652d6
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the commit adds the skip line; its reasoning is Claim 15.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 454652d6` → "docs/working/research-2026-12-14-dead-text-sweep.md | 1 +", the `- Failure-pattern skip:` line at `:41`.

**Evidence:** commit 454652d6, `docs/working/research-2026-12-14-dead-text-sweep.md:41`

---

## Claims Requiring Attention

### Incorrect
- **Claim 19b** (`guides/bare-host-hook-wiring.md:131-133`): "undo the credential `denyRead` above" is wrong. That `denyRead` mirrors `hooks/wiring.json:137-140`, which has no `~/.ssh` entry. Re-allowing SSH reads undoes the 2.1.341 default, not the guide's denyRead. Suggested wording: "...readable to every sandboxed command, which the credential `denyRead` above does not cover." Severity low: the advice still holds.

### Stale
- none

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-14-dead-text-sweep.md:22`): the rg also hits archived DD records and DD outputs, not only "decision records, run data and eval transcripts". One standalone Path-C DD (archive, 2026-08-06) did emit a round claim.
- **Claim 7** (`docs/roadmap.md:528`): the roadmap still leaves "the divergent-design round-claim section" as a decision for the ported Ideas, and this branch has now made it. The roadmap is dev-cycle-owned and out of the brief's scope, so this is for the dev cycle to note.
- **Claim 12** (`docs/working/research-2026-12-14-dead-text-sweep.md:26`): S1 says a relaxation that states its residual risk "is a valid design". It does not "ask" for one.
- **Claim 13** (`docs/working/research-2026-12-14-dead-text-sweep.md:33`): the Path C checklist clause was at line 419, not 418.
- **Claim 20** (`workflows/pr-prep.md:376`): "An earlier version" was a rejected attempt (3dbcd78, unreachable), never a shipped version of pr-prep.

### Unverifiable
- none (the 2.1.340/2.1.341 changelog content is upstream and unverifiable offline, but every claim here is attributed to the audit and was checked against the audit text).

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to the OUTPUT path below, structured per the code-fact-check skill, with `Commit: 454652d6` in its header.
- Answered: yes. All 9 caller-flagged claim areas and the three commit messages were checked. One Incorrect (low severity) and five Mostly accurate were found, and none blocks merge on correctness grounds.
- Out of scope: content of `docs/reviews/` pass-1 reports (context only), and the upstream Claude Code changelog (no egress).
- Escalate: Claim 19b wording fix in the bare-host note. Claim 7's roadmap line 528 goes to the dev cycle, since the brief puts the roadmap out of scope.
- Decisions I made: Claim 19b was split from 19a and verdicted Incorrect rather than Mostly accurate, because its stated mechanism (undoing the denyRead) is refuted even though the advice holds. Claim 7 is placed at the research doc because it comes from the caller's brief, not from diff text.
