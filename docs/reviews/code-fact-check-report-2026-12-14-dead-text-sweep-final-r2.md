# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep`)
**Scope:** branch diff `ec0556357c5f899e3a90b0b3120805c1e119889f...HEAD -- . ':!docs/reviews'` (branch `docs/dead-text-sweep-duet`, 3 commits): `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md`, `docs/working/research-2026-12-14-dead-text-sweep.md`, `guides/bare-host-hook-wiring.md`, `workflows/branch-strategy.md`, `workflows/divergent-design.md`, `workflows/pr-prep.md`; plus the commit messages of `ec055635..HEAD`
**Checked:** 2026-12-14
**Commit:** 454652d6
**Replication:** k=3 replicate (final confirming pass), this is replicate r2
**Total claims checked:** 23
**Summary:** 20 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log read first (`docs/reviews/hallucination-patterns.md`); no claim in scope matches a logged pattern. Execution logs are under `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f2/` (`py.txt`, `rg-placeholder.txt`, `rg-real.txt`, `fp_has.txt`, `bats.txt`). Every probe ran under `timeout` and exited; none is still running.

---

## Claim 1: "Decision log row 93 retired the self-improvement loop"

**Location:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:110`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that row 93 retires the loop and keeps 012 as history; does not establish anything about the other records row 93 names (008, 010).
**Legibility-target:** for-orchestrator-synthesis

`docs/decisions/log.md:116`: "| 93 | 2026-12-06 | **The self-improvement loop is retired and removed: `scripts/self-improvement.sh`, …" and later in the same row "Decisions [008]…, [010]… and [012](012-hypothesis-grammar-for-user-surfaced-evaluation.md) lose the loop they describe; the records stay as history." The note's "This record stays as history" matches.

**Evidence:** `docs/decisions/log.md:116`

---

## Claim 2: "the only multi-round context that emitted round claims"

**Location:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:110`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the narrow reading (no other *multi-round* context emitted round claims); does not establish that no round claim was ever emitted elsewhere: one standalone DD under the pre-Q-038 Path C rule did emit one (`archive/docs/2026-08-06-dd-code-intent-claims.md:957` "## 8. Round claim"; its line 4 says "**Calling context:** standalone").
**Legibility-target:** for-orchestrator-synthesis

The removed DD text tied the section to "a multi-round generation/picker context, such as the retired self-improvement loop" (diff, old `workflows/divergent-design.md:445`). A repo-wide search for `multi-round` finds only the loop records, run data, eval transcripts and DD working docs that say "Not emitted: this is a standalone single-shot DD, not a multi-round context" (`docs/working/dd-015-step4-isolation-mechanism.md:387`, `docs/working/dd-branch-verify-without-install.md:204`) (paraphrased — no quote available because the claim covers absence of code: no other multi-round caller in the grep results). The archived standalone DD's round claim was emitted because Path C then required it, not because it was multi-round; it does not refute the narrow claim.

**Evidence:** `archive/docs/2026-08-06-dd-code-intent-claims.md:3-4,957-963`, `docs/working/dd-015-step4-isolation-mechanism.md:387`, `docs/working/dd-branch-verify-without-install.md:204`

---

## Claim 3: "`workflows/divergent-design.md` no longer asks for the `## Hypothesis: this round's claim` section"

**Location:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:110`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every mention of the section, `multi-round`, `round claim`, `hypothesis_window`, `hypothesis_source` and `012` in DD at HEAD; does not establish other workflows' wording.
**Legibility-target:** for-orchestrator-synthesis

`rg -n '012|Hypothesis: this round|hypothesis_window|hypothesis_source' workflows/divergent-design.md` and `rg -n -i 'round claim|multi-round' workflows/divergent-design.md` both return nothing at HEAD (paraphrased — no quote available because the claim covers absence of text: zero grep hits). The diff removes the Path C machine-copy bullet, the step-5 "Round claim" subsection and both checklist references.

**Evidence:** `workflows/divergent-design.md:341-345,418,444-457`

---

## Claim 4: "Path C reaches the user through the `questions.md` entry alone"

**Location:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers DD's Path C text and the Path-C checklist clause; does not establish that a build loop actually files the entry at run time.
**Legibility-target:** for-orchestrator-synthesis

`workflows/divergent-design.md:341`: "The unresolved choice then reaches the user *asynchronously* through one artifact:" followed by the single bullet at `:343` "**A `docs/working/questions.md` entry.** … This entry is how the choice reaches the user; nothing else in the loop puts it in front of them." No `morning summary` text remains in DD (zero grep hits; paraphrased — absence).

**Evidence:** `workflows/divergent-design.md:341-345`, `workflows/divergent-design.md:418`

---

## Claim 5: "commit 5c01fc4d7 (2026-05-15), merged as `feat/r2-pr-prep-pre-mortem-fallback`, a round-2 branch … rejected round R1 (commit 6ee0ae8, no longer reachable)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:16,20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit, date, merge branch and unreachability of 6ee0ae8 in this clone; does not establish 6ee0ae8 is absent from every other clone.
**Legibility-target:** for-orchestrator-synthesis

`git log -1 5c01fc4d7`: "5c01fc4d7 2026-05-15 13:04:43 -0700 feat(pr-prep): add skip-by-default pre-mortem fallback gated on missing artifact"; its body says "the rejected R1 attempt (commit 6ee0ae8 …)". Merge `4aa408d78` "Merge branch 'feat/r2-pr-prep-pre-mortem-fallback'" has parents `31ee100b… 5c01fc4d7…`. `git cat-file -t 6ee0ae8`: "fatal: Not a valid object name 6ee0ae8".

**Evidence:** commits `5c01fc4d7`, `4aa408d78`

---

## Claim 6: "step 6b's 'This re-attempts a Round 1 rejection (commit `3dbcd78`)' (commit 64625ca77, two minutes before 5c01fc4d7; 3dbcd78 is unreachable)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the commit, timing (155 s) and unreachability of 3dbcd78; the attribution to the self-improvement loop rests on the commit's own "Round 1 rejection" wording, not on an `r2` merge branch (64625ca77 landed through PR #36 `feat/land-triaged-merges`).
**Legibility-target:** for-orchestrator-synthesis

`git log -1 64625ca77`: "2026-05-15 13:02:08 -0700 feat(pr-prep): require manual Decisions-referenced checklist line"; body: "This re-attempts the Round 1 rejection (commit 3dbcd78)". 13:04:43 − 13:02:08 = 155 s (`py.txt`). `git cat-file -t 3dbcd78`: "fatal: Not a valid object name 3dbcd78".

**Evidence:** commits `64625ca77`, `c69f4a043`; `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f2/py.txt`

---

## Claim 7: "No evaluator ever read the section" / nothing in scripts, skills, workflows, hooks, tests, global-instructions or AGENTS.md reads or requires it

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:22`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers live code and instruction surfaces at HEAD; does not establish what the deleted loop scripts read before row 93 (012 pillar 1b says "producer-only").
**Legibility-target:** for-orchestrator-synthesis

`rg -n -i "Hypothesis:|round claim|multi-round|round's claim" scripts skills workflows hooks test global-instructions AGENTS.md` (eval transcripts excluded) returns only unrelated `HYPOTHESIS:` lines in `workflows/user-testing-workflow.md:206,223-224` and a debugging line in `global-instructions/CLAUDE.md:125` (paraphrased — no quote available because the claim covers absence of any consumer in grep results). 012 itself: "This pillar is **producer-only**" (`docs/decisions/012-…:104`).

**Evidence:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:104`

---

## Claim 8: "a repo-wide `rg` for `round claim`, `multi-round` finds no other caller outside the decision records, run data and eval transcripts"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:22`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that no hit is a caller; does not establish the exclusion list is complete — hits also fall in archive docs, the questions archive, the roadmap, the audit feedback file and DD working docs.
**Legibility-target:** for-author

Non-caller hits outside the three named classes: `archive/docs/2026-08-06-dd-code-intent-claims.md:957` ("## 8. Round claim", an emitted claim from a standalone DD), `docs/working/questions-archive.md:1057`, `docs/roadmap.md:528` ("the loop asks them to decide the divergent-design round-claim section"), `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:18,66`, `archive/failure-analysis/test/failure-analysis.bats:257` ("multi-round fixture", unrelated). None reads or requires the section, so the conclusion holds; the precise version is "no other caller; the remaining hits are history, archives and planning docs".

**Evidence:** `archive/docs/2026-08-06-dd-code-intent-claims.md:957`, `docs/roadmap.md:528`, `docs/working/questions-archive.md:1057`

---

## Claim 9: after the change, no other text in pr-prep or DD points at the retired loop except DD "line ~607"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:23`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers explicit pointers (loop name, rounds, R1/R2, round claims, morning summary) in both files; does not cover the implicit residue in pr-prep 6a's skeleton script, which filters loop-style `r<N>` branch tokens (`workflows/pr-prep.md:362`: `grep -v '^feat$\|^fix$\|^refactor$\|^r[0-9]*$'`) without naming the loop.
**Legibility-target:** for-orchestrator-synthesis

The only hit is `workflows/divergent-design.md:608`: "…was a gitignored per-round output of the retired self-improvement loop and was never committed" (line 608, within "~607"). `workflows/pr-prep.md:94` "(Q-085 review R1; …)" is a review round, not the loop.

**Evidence:** `workflows/divergent-design.md:608`, `workflows/pr-prep.md:94,362`

---

## Claim 10: branch-strategy link `pr-prep.md#1-gate-checks` is "the anchor review-fix-loop.md already uses" and reaches step 1a's cap

**Location:** `workflows/branch-strategy.md:150`; `docs/working/research-2026-12-14-dead-text-sweep.md:24,39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GitHub-style slug resolution and that step 1a sits in that section; does not establish rendering on non-GitHub viewers.
**Legibility-target:** for-orchestrator-synthesis

`workflows/pr-prep.md:82`: "#### 1. Gate checks"; `:86`: "**a. Size gate (hard cap: ~400 code lines per review unit).**". The slug, computed with the GitHub rule (lowercase, drop punctuation, spaces→hyphens), is `1-gate-checks`. `workflows/review-fix-loop.md:78`: "[pr-prep step 1a](pr-prep.md#1-gate-checks) caps a unit at ~400 code lines".
Executed: `python3 -c "…re.sub(r'[^\w\- ]','',h.lower()).replace(' ','-')…"`, cwd worktree root, exit 0, 2026-12-15T00:10:20Z, output `1-gate-checks`.

**Evidence:** `workflows/pr-prep.md:82-86`, `workflows/review-fix-loop.md:78,80`; `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f2/py.txt`

---

## Claim 11: "`docs/decisions/log.md` alone is about 157 KB (some 39k tokens, December 2026)" / "156,570 bytes measured at ec055635; the audit's ~39k tokens"

**Location:** `workflows/divergent-design.md:77`; `docs/working/research-2026-12-14-dead-text-sweep.md:25`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte size at ec055635 and HEAD (decimal KB) and the audit's token figure; does not establish an exact tokenizer count (156,570/4 ≈ 39,142 is consistent).
**Legibility-target:** for-orchestrator-synthesis

`git cat-file -s ec055635:docs/decisions/log.md` → `156570`; `wc -c` at HEAD → `156570`. 156570/1000 = 156.57 (`py.txt`). Audit W7: "Replace the full scan of `docs/decisions/log.md` (157 KB, about 39k tokens) with one targeted grep" (`docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:67`).

**Evidence:** `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:67`, `docs/working/triage-2026-12-14-duet-audits.md:20`; `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f2/py.txt`

---

## Claim 12: "Use the step-1.0 keywords, e.g. `rg -n -i "keyword1|keyword2" docs/decisions/`"

**Location:** `workflows/divergent-design.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that step 1.0 defines keywords and the command is valid ripgrep; does not establish recall of any particular keyword choice.
**Legibility-target:** for-orchestrator-synthesis

`workflows/divergent-design.md:54`: "#### 1.0 Pre-generation grep — carry forward prior pruning"; `:56`: "…using 2-4 keywords from the diagnosis…". Executed `timeout 30 rg -n -i "keyword1|keyword2" docs/decisions/` → exit 1 (no match, valid syntax); `rg -n -i "pre-mortem|worktree" docs/decisions/` → exit 0, 30 lines. cwd worktree root, 2026-12-15T00:10:20Z.

**Evidence:** `workflows/divergent-design.md:54-56`; `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f2/rg-placeholder.txt`, `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f2/rg-real.txt`

---

## Claim 13: research item 5's summary of the SSH note ("expect `git` over SSH to fail in the bare-host sandbox until allowed"; "as constraint S1 asks of a relaxation")

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:26`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the summary against the note at HEAD and constraint S1's text; does not re-verify the note itself (Claims 19-20).
**Legibility-target:** for-author

The note at HEAD no longer says "until allowed": `guides/bare-host-hook-wiring.md:130-131` "Expect `git` over SSH to fail inside the bare-host sandbox. Prefer running that `git` outside the sandbox…". The research text's later sentence does describe the pass-1 change, so the first sentence reads as the pre-fix wording. S1 does not "ask": `docs/constraints.md:15` "a relaxation that states its residual risk is a valid design". Precise version: drop "until allowed", and "as constraint S1 counts valid".

**Evidence:** `guides/bare-host-hook-wiring.md:127-133`, `docs/constraints.md:15`

---

## Claim 14: FP-029 and FP-093 glosses

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:38-40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the glosses against the library entries; does not judge the relevance argument beyond its factual parts.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:171`: "**FP-029** 2026-07-14 symptom:dead-markdown-link-to-unmerged-branch-file cause:path-resolution"; `:235`: "**FP-093** 2026-08-07 symptom:three-instruction-surfaces-contradict-the-conditional-rule cause:instruction-drift". The "heading `#### 1. Gate checks` was checked to exist" part holds (`workflows/pr-prep.md:82`).

**Evidence:** `docs/failure-patterns.md:171,235`, `workflows/pr-prep.md:82`

---

## Claim 15: "Failure-pattern skip: the one fix(...) commit corrects review findings in docs (a missed residue line, a stale decision note, a missing risk sentence) …"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fix-commit count, no new FP entry, the three listed corrections and that the line satisfies build-loop's `fp_has` parser; does not establish the build-loop gate's other conditions.
**Legibility-target:** for-orchestrator-synthesis

`git log --oneline ec055635..HEAD --grep='^fix'` → only `6a0c389b fix(docs): address review pass 1 on the dead-text sweep`; `git diff --stat` on `docs/failure-patterns.md` is empty. The commit's body lists the 6b pointer, the 012 note and the residual-risk sentence. The parser, `scripts/build-loop.sh:1813` `fp_has() { LC_ALL=C awk -v k="$1" '{ sub(/\r$/, ""); sub(/^[ \t]*/, ""); sub(/^[-*] /, "") } index($0, k) == 1 && …`, strips the leading "- ". Executed that awk program on the research doc for `Failure-pattern skip:` and `Failure-pattern grep:` → exit 0 both; cwd worktree root, 2026-12-15T00:11:02Z.

**Evidence:** `scripts/build-loop.sh:1813,1884-1887`; `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f2/fp_has.txt`

---

## Claim 16: CLAUDE.md clause quoted verbatim; drift-audit item 11 quoted; brief keeps CLAUDE.md out of scope; triage's [D11]

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:46-52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exact-string presence and the cited sources; does not verify the 2.1.340 changelog itself (no egress; the doc already says "not verified from the sandbox").
**Legibility-target:** for-orchestrator-synthesis

`grep -c -F -- '`--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable.' CLAUDE.md` → `1` (cwd worktree root, exit 0, 2026-12-15T00:10Z; CLAUDE.md unchanged since ec055635). Audit row 11: "2.1.340 (Dec 8): acceptEdits asks before every mv; headless needs `Bash(mv *)`." (`…upstream-drift audit.md:220`), matching the quote. Brief out-of-scope: "The repo `CLAUDE.md` and any instruction file." Triage A7: "[D11] `mv` under acceptEdits added to the headless rule text" (`docs/working/triage-2026-12-14-duet-audits.md:63`).

**Evidence:** `CLAUDE.md`, `docs/working/feedback/claude-workflows upstream-drift audit.md:220`, `docs/working/briefs/2026-12-14-dead-text-sweep.md`, `docs/working/triage-2026-12-14-duet-audits.md:63`

---

## Claim 17: "Neither live headless call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) passes `acceptEdits` or runs `mv` today"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two named files at ec055635 and HEAD (unchanged); does not establish that these are the only headless calls.
**Legibility-target:** for-orchestrator-synthesis

`rg -n 'acceptEdits|\bmv\b|permission-mode'` over both files returns only `test/skills/generate-reports.bash:137`: `DENY_RECORD_FLAGS=(--disallowedTools 'Bash(**)' --permission-mode dontAsk --permission-prompts none)` — a `dontAsk` mode, not acceptEdits, and no `mv`.

**Evidence:** `test/skills/generate-reports.bash:137`, `scripts/lite-review.py`

---

## Claim 18: pr-prep 1c fallback is skipped whenever any `docs/working/pre-mortem-*.md` exists; a tracked one always matches

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the find glob and the tracked file in this repo; does not establish behaviour in other repos without such a file.
**Legibility-target:** for-orchestrator-synthesis

`workflows/pr-prep.md:114`: `PREMORTEM_EXISTS=$(find docs/working -maxdepth 1 -name 'pre-mortem-*.md' -type f 2>/dev/null | head -1)` and `:120` `if [[ -z "$PREMORTEM_EXISTS" ]] && …` — no branch filter. `git ls-files 'docs/working/pre-mortem-*.md'` → `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`. The removal left this code unchanged (diff touches only the HTML comment).

**Evidence:** `workflows/pr-prep.md:107-131`

---

## Claim 19: bare-host note attribution — "the upstream-drift audit of 2026-12-14 (item 7, …) reads the Claude Code 2.1.341 changelog as saying sandboxed commands no longer read SSH or cloud logins by default"

**Location:** `guides/bare-host-hook-wiring.md:127-131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers attribution and that the note adds nothing about 2.1.341 beyond the audit; does not establish the changelog's actual content (no egress; labelled "not verified").
**Legibility-target:** for-orchestrator-synthesis

Audit header: "Dec 14, 2026" (`…upstream-drift audit.md:3`); row 7: "| 7 | Functional conflict | 2.1.341 (Dec 9): sandboxed commands no longer read SSH or cloud logins by default. | Bare-host sandbox path only; … | Expect git over SSH to fail in the bare-host sandbox until allowed. |" (`:216`). The note says the same and drops "until allowed".

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:3,216`

---

## Claim 20: "re-allowing `~/.ssh` reads: that would make the keys readable to every sandboxed command and undo the credential `denyRead` above"

**Location:** `guides/bare-host-hook-wiring.md:131-133`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the "undo the credential denyRead" mechanism against the deny list the guide says denyRead mirrors; the "keys readable to every sandboxed command" half and the advice to run `git` outside the sandbox are not refuted; does not establish the owner's actual host `settings.json`, which has no history.
**Legibility-target:** for-author

The guide's instruction above: `guides/bare-host-hook-wiring.md:123` "Set `denyRead` to mirror the credential deny list". That list, `hooks/wiring.json:136-140`:

```json
"Read(/{{CLAUDE_DIR}}/.credentials.json)",
"Bash(*.credentials.json*)",
"Read(~/.config/gcloud/**)",
"Read(~/.npmrc)",
```

(excerpt ends :140; enclosing `deny` array continues to :145 with Edit rules — read). No entry names `~/.ssh` (`rg ssh hooks/wiring.json` → no hits; paraphrased — absence). So re-allowing `~/.ssh` reads would undo the *new upstream default*, not the guide's `denyRead`, whose entries stay in force. A reader may infer the repo's `denyRead` already covers SSH keys when it does not. Precise version: "…readable to every sandboxed command, which the credential `denyRead` above exists to prevent" (or add `~/.ssh` to that list). The wording came from pass-1 security review's recommendation (`docs/reviews/security-review-2026-12-14-dead-text-sweep-i1.md:51`).

**Evidence:** `guides/bare-host-hook-wiring.md:121-133`, `hooks/wiring.json:135-145`

---

## Claim 21: DD Path C now names one artifact and its checklist no longer requires a removed section; no dangling step-5 reference

**Location:** `workflows/divergent-design.md:341-345,418,444-457`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers DD's internal consistency and the bats suites that read DD/pr-prep; does not run the full repo suite.
**Legibility-target:** for-orchestrator-synthesis

`:345`: "The live prompt is reserved for Path B. What selects Path C over Path B is that no human is present to answer (a build loop, any non-interactive run)." The Path C checklist clause at `:418` ends at "(one options row per surviving candidate, `Interim:` = the tentative pick)". `:456` (last checklist item) is followed by a blank line and `## Variant: Epistemic Reasoning`. Executed `timeout 300 bats test/pr-prep-size-gate.bats test/skills/divergent-design-router.bats test/skills/divergent-design-eval.bats test/pivot-consistency.bats test/workflow-required-sections.bats test/skills/review-fix-discipline.bats test/skills/subagent-context-delivery.bats`, cwd worktree root, exit 0, 34 ok, 0 not ok, 2026-12-15T00:11Z.

**Evidence:** `workflows/divergent-design.md:341-345,418,456-458`; `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-f2/bats.txt`

---

## Claim 22: pr-prep step 6b rewording keeps the rationale ("An earlier version tried to auto-detect citations …")

**Location:** `workflows/pr-prep.md:376`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sentence and its neighbours in step 6b; does not cover the skeleton script residue noted in Claim 9.
**Legibility-target:** for-orchestrator-synthesis

`workflows/pr-prep.md:376`: "The template requires a `Decisions referenced:` line — a manual, conscious check the author fills in. An earlier version tried to auto-detect citations by scanning `Relevant paths` fields in `docs/decisions/*.md`. The value here is the 5-second conscious check before opening review, not the regex — auto-detection added machinery without changing the author's behavior, so the regex was dropped and the prompt kept." "the regex" still has an antecedent (the scanning version), so it reads correctly.

**Evidence:** `workflows/pr-prep.md:374-378`

---

## Claim 23: commit messages of a905603c, 6a0c389b, 454652d6

**Location:** commits `a905603c`, `6a0c389b`, `454652d6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each stated change against `git show --stat` and the diffs; "Review policy brief" checked against the brief's `Policy: review`; does not judge the Confidence tags.
**Legibility-target:** for-orchestrator-synthesis

a905603c lists the pr-prep 1c note, the DD bullet/subsection/checklist item/Path C clause, branch-strategy, the targeted rg and the SSH note — all present in the diff. 6a0c389b: stat shows `docs/decisions/012…` +2, four `docs/reviews/*` files ("Adds the pass-1 review reports and rubric"), `workflows/divergent-design.md | 1 +` (the restored blank line before `## Variant: Epistemic Reasoning`), `workflows/pr-prep.md | 2 +-` (the 6b pointer); "appended dated note, not by editing the 2026-09-21 note" matches 012:108 left intact. Brief: "Policy: review". 454652d6 touches only the research doc (+1, the skip line).

**Evidence:** `docs/working/briefs/2026-12-14-dead-text-sweep.md`, `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:108-110`

---

## Claims Requiring Attention

### Incorrect
- **Claim 20** (`guides/bare-host-hook-wiring.md:131-133`): the guide's `denyRead` mirrors `hooks/wiring.json`'s deny list, which has no `~/.ssh` entry, so re-allowing SSH reads does not "undo" it. Reword to "which the credential `denyRead` above exists to prevent", or add `~/.ssh` to that list.

### Mostly Accurate
- **Claim 8** (`docs/working/research-2026-12-14-dead-text-sweep.md:22`): the rg also hits archives, the questions archive, the roadmap and audit feedback (none a caller); widen the exclusion phrase.
- **Claim 13** (`docs/working/research-2026-12-14-dead-text-sweep.md:26`): the note no longer says "until allowed"; S1 counts a stated residual risk as valid rather than asking for it.

## Goal-Alignment Note

The branch's goal is to remove the retired self-improvement loop's residue and the drifted text triage A7 names without leaving new dead text. Every removal checks out: no script, skill, hook, test or instruction file reads the round-claim section, DD's Path C now names one artifact, decision 012 carries a correct dated note, the branch-strategy anchor resolves to step 1a's cap, DD's targeted rg is valid, the research doc's dev-cycle facts (verbatim CLAUDE.md clause, headless calls, pre-mortem glob) hold, and the touched bats suites pass. The one Incorrect (Claim 20) is a single clause in the new SSH note: it says re-allowing SSH reads would undo the guide's credential `denyRead`, which has no SSH entry. It is low-severity, and a one-phrase fix keeps the safe advice. Two Mostly-accurate research-doc wordings are optional. Two things outside this diff, for awareness: `docs/roadmap.md:528` still lists the DD round-claim section as an open choice that this branch now settles (the dev cycle owns the roadmap). pr-prep 6a's skeleton still filters `r<N>` branch tokens, a quiet loop-era leftover that points at nothing.
