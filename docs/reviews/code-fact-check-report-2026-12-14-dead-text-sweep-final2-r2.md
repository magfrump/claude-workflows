# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep`)
**Scope:** `git diff ec0556357c5f899e3a90b0b3120805c1e119889f...HEAD -- . ':!docs/reviews'` (6 files) plus commit messages `ec055635..HEAD`
**Commit:** af41a535
**Checked:** 2026-12-14
**Total claims checked:** 24
**Summary:** 23 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) read first. Its entries are commit-message test-count overstatements; no claim here states a count of that kind, and none matches a logged pattern.

Legibility-target for every claim: the human owner reading the merged docs and the research doc (none of these texts is parsed by a script).

---

## Claim 1: "The machine copy is gone. Decision log row 93 retired the self-improvement loop, the only multi-round context that emitted round claims, and `workflows/divergent-design.md` no longer asks for the `## Hypothesis: this round's claim` section ... This record stays as history."

**Location:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:110`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner reading decision 012 as history
**Scope:** Covers row 93's retirement and records-stay wording and the absence of the section from DD at HEAD; does not establish that no project outside this repo still emits the section.

Row 93: `| 93 | 2026-12-06 | **The self-improvement loop is retired and removed ...` and `[012](012-hypothesis-grammar-for-user-surfaced-evaluation.md) lose the loop they describe; the records stay as history.` (`docs/decisions/log.md:116`). `rg -n -i "this round's claim" workflows/divergent-design.md` returns nothing at HEAD (paraphrased — no quote available because the claim covers absence of code). The one archived DD that emitted a round claim is standalone (`**Calling context:** standalone`, `archive/docs/2026-08-06-dd-code-intent-claims.md:4`), so "only multi-round context" holds as qualified.

**Evidence:** `docs/decisions/log.md:116`, `workflows/divergent-design.md:337-345`, `archive/docs/2026-08-06-dd-code-intent-claims.md:4,957`

---

## Claim 2: "the upstream-drift audit of 2026-12-14 (item 7, ...) reads the Claude Code 2.1.341 changelog as saying sandboxed commands no longer read SSH or cloud logins by default. Expect `git` over SSH to fail inside the bare-host sandbox."

**Location:** `guides/bare-host-hook-wiring.md:127-131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** bare-host operator
**Scope:** Covers fidelity of the note to the audit's item 7 and its date; does not establish the upstream changelog itself (no egress), which the note correctly marks "not verified".

Audit header `Dec 14, 2026` (`docs/working/feedback/claude-workflows upstream-drift audit.md:3`); row 7: `| 7 | Functional conflict | 2.1.341 (Dec 9): sandboxed commands no longer read SSH or cloud logins by default. | Bare-host sandbox path only; ... | Low-medium | Expect git over SSH to fail in the bare-host sandbox until allowed. |` (`:216`). The note adds nothing about 2.1.341 beyond this; the rest of the note is the guide's own recommendation.

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:3,216`, `guides/bare-host-hook-wiring.md:120-134`

---

## Claim 3: "the credential `denyRead` above does not list `~/.ssh`, so nothing else would keep them out."

**Location:** `guides/bare-host-hook-wiring.md:131-134`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** bare-host operator
**Scope:** Covers the guide's denyRead instruction ("mirror the credential deny list") against `hooks/wiring.json`'s deny list; does not establish the contents of any operator's hand-edited `settings.json`.

The guide says `Set \`denyRead\` to mirror the credential deny list` (`guides/bare-host-hook-wiring.md:123`). The repo's deny list is `"Read(/{{CLAUDE_DIR}}/.credentials.json)", "Bash(*.credentials.json*)", "Read(~/.config/gcloud/**)", "Read(~/.npmrc)", "Edit(...)"...` (`hooks/wiring.json` `permissions.deny`), with no `~/.ssh` entry; `rg -i ssh hooks/wiring.json guides/bare-host-hook-wiring.md` finds only the new note (paraphrased — no quote available because the claim covers absence of a match).

**Evidence:** `guides/bare-host-hook-wiring.md:123,133`, `hooks/wiring.json` (`permissions.deny`)

---

## Claim 4: "Git history of the pr-prep note: commit 5c01fc4d7 (2026-05-15), merged as `feat/r2-pr-prep-pre-mortem-fallback`, a round-2 branch of the self-improvement loop"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner/dev cycle reading the research doc
**Scope:** Covers the commit date and merge branch; does not establish the round semantics beyond the branch name and R1/R2 note text.

`git show -s 5c01fc4d7` → `A:2026-05-15 13:04:43 -0700 ... feat(pr-prep): add skip-by-default pre-mortem fallback gated on missing artifact`; first merge on its ancestry path to main: `4aa408d78 ... Merge branch 'feat/r2-pr-prep-pre-mortem-fallback'`.

**Evidence:** `git show 5c01fc4d7`, `git log --merges --ancestry-path 5c01fc4d7..main`

---

## Claim 5: "the rejected round R1 (commit 6ee0ae8, no longer reachable)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner/dev cycle
**Scope:** Covers reachability in this clone and the attribution in 5c01fc4d7; does not establish whether the object exists on any remote.

`git show 6ee0ae8` → `fatal: ambiguous argument '6ee0ae8': unknown revision`; 5c01fc4d7 itself wrote `(commit 6ee0ae8, "feat(pr-prep): fire pre-mortem on high-risk PRs at gate-check` (diff line 44).

**Evidence:** `git show 5c01fc4d7`

---

## Claim 6: "step 6b's ... (commit 64625ca77, about 2.5 minutes before 5c01fc4d7; 3dbcd78 is unreachable). It landed through PR #36 rather than an r2 branch, so its tie to the loop rests on its 'Round 1 rejection' wording and timing."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner/dev cycle
**Scope:** Covers author-date gap, reachability, and first merge; does not establish why the commit's committer date is 2026-06-24 (a rebase), which the "timing" caveat tolerates.

`64625ca77 A:2026-05-15 13:02:08 -0700 C:2026-06-24 12:22:29 -0700` vs `5c01fc4d7 A:2026-05-15 13:04:43` (2 min 35 s by author date). `git show 3dbcd78` → `unknown revision`. Oldest merge on its path: `c69f4a043 2026-06-24 12:28:26 -0700 Merge pull request #36 from magfrump/feat/land-triaged-merges`.

**Evidence:** `git show -s --format='%h A:%ai C:%ci' 5c01fc4d7 64625ca77`, `git log --merges --ancestry-path 64625ca77..main`

---

## Claim 7: "a repo-wide `rg` for `round claim`, `multi-round` finds no other caller; its hits are decision records, archived docs and DD records, run data, eval transcripts, the questions archive, the roadmap and the audit feedback, none of which reads the section"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:22`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner/dev cycle
**Scope:** Covers the "no caller reads the section" conclusion (true) and the enumerated hit categories; does not establish hits under spellings beyond the three tried (`round claim`, `round-claim`, `multi-round`, `this round's claim`).

The conclusion holds: no script, hook, skill or live test matches `this round's claim` (paraphrased — no quote available because the claim covers absence of matches outside `docs/`, `archive/`, `runs/` and `test/skills/*/output/` transcripts). The category list is imprecise for the patterns it names: `rg -l -i "round claim|multi-round"` (excluding `docs/reviews/`) hits `docs/working/proposal-2026-09-27-smaller-review-units.md` (`~1h per multi-round loop`, `:97`, a review-loop sense) and `archive/failure-analysis/test/failure-analysis.bats` (`@test "multi-round fixture produces complete output"`, `:257`), neither listed; while `docs/roadmap.md` and the audit feedback hit only the hyphenated `round-claim` (`docs/roadmap.md:528`; `...weaker models.md:18,66`), not the stated patterns. None of the extra hits reads the section. Precise version: add "a review-loop proposal and an archived test" and note the roadmap/audit hits come from `round-claim`.

**Evidence:** `docs/working/proposal-2026-09-27-smaller-review-units.md:97`, `archive/failure-analysis/test/failure-analysis.bats:257`, `docs/roadmap.md:528`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:18,66`

---

## Claim 8: "One archived standalone DD did emit a round claim under the old Path C rule, but it was not multi-round. No evaluator ever read the section (decision 012 pillar 1b is producer-only)."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner/dev cycle
**Scope:** Covers the archived DD's calling context and the producer-only wording; does not re-trace the deleted loop scripts.

`**Calling context:** standalone` (`archive/docs/2026-08-06-dd-code-intent-claims.md:4`); `## 8. Round claim` / `Emitted because this decision resolved down Path C` (`:957-959`). The removed DD text itself said `decision 012 pillar 1b is producer-only, and no script reads the section` (base `workflows/divergent-design.md:344`).

**Evidence:** `archive/docs/2026-08-06-dd-code-intent-claims.md:4,957-962`, `git show ec055635:workflows/divergent-design.md` line 344

---

## Claim 9: "Left in place: line ~607's note that the Diamond 1 worked example was a per-round output of the retired loop." (with "no other text in pr-prep or DD points at the retired loop")

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:23`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner/dev cycle
**Scope:** Covers `rg` for self-improvement/round/R1/R2/multi-round/retired in both files at HEAD; does not cover pr-prep's `r[0-9]*` branch filter (named separately, Claim 19).

Only hits: `workflows/divergent-design.md:608` `...was a gitignored per-round output of the retired self-improvement loop...` and `workflows/pr-prep.md:94` `(Q-085 review R1; ...)`, which is a review round, not the loop. "~607" vs actual 608 is within the tilde.

**Evidence:** `workflows/divergent-design.md:608`, `workflows/pr-prep.md:94`

---

## Claim 10: "linking `pr-prep.md#1-gate-checks` (the anchor review-fix-loop.md already uses)"; "the heading `#### 1. Gate checks` was checked to exist"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:24,39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers heading existence and prior use; does not render the anchor on GitHub.

`workflows/pr-prep.md:82` `#### 1. Gate checks`; `workflows/review-fix-loop.md:78` `[pr-prep step 1a](pr-prep.md#1-gate-checks) caps a unit at ~400 code lines`.

**Evidence:** `workflows/pr-prep.md:82`, `workflows/review-fix-loop.md:78`

---

## Claim 11: "the log is about 157 KB (156,570 bytes measured at ec055635; the audit's ~39k tokens)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:25` (same figures at `workflows/divergent-design.md:77`)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner; DD user
**Scope:** Covers byte count at ec055635 and HEAD and the audit source; token count is the audit's estimate (bytes/4 = 39,142), not a tokenizer run.

`git show ec055635:docs/decisions/log.md | wc -c` → `156570`; audit W7: `docs/decisions/log.md\` (157 KB, about 39k tokens)` (`...weaker models.md:67`).

**Evidence:** `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:67`

---

## Claim 12: "constraint S1 counts a relaxation as valid design when it states its residual risk"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the paraphrase of S1's clause; not S1's other clauses.

`docs/constraints.md:15`: `a relaxation that states its residual risk is a valid design.`

**Evidence:** `docs/constraints.md:15`

---

## Claim 13: "The final confirming pass found that the first wording ('undo the credential `denyRead` above') was wrong ... the note now says so."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the before/after wording in fc28d1bf; see Claim 3 for the substance.

fc28d1bf diff: `-  every sandboxed command and undo the credential \`denyRead\` above.` / `+  every sandboxed command, and the credential \`denyRead\` above does not list`.

**Evidence:** `git show fc28d1bf -- guides/bare-host-hook-wiring.md`

---

## Claim 14: "the dependent checklist item (459) and Path C clause (419) were removed too"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers base line numbers at ec055635 (the brief's audit-era numbers are stated separately at `:42`).

At ec055635, `grep -n` places the Path C bullet at 344, the checklist path clause at 419 (`- [ ] The decision resolved down exactly one path:`) and the Round claim subsection at 445; the diff removes the 459 checklist item (`*If DD was invoked within a multi-round generation/picker context*`).

**Evidence:** `git show ec055635:workflows/divergent-design.md` lines 344, 419, 445, 459

---

## Claim 15: FP-029 gloss "a markdown link to a file that does not exist on the target branch"; FP-093 gloss "instruction surfaces that contradict each other"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:39-40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the glosses against the library slugs.

`docs/failure-patterns.md:171` `FP-029 ... symptom:dead-markdown-link-to-unmerged-branch-file`; `:235` `FP-093 ... symptom:three-instruction-surfaces-contradict-the-conditional-rule cause:instruction-drift`.

**Evidence:** `docs/failure-patterns.md:171,235`

---

## Claim 16: "Failure-pattern skip: the one fix(...) commit corrects review findings in docs (a missed residue line and a stale decision note ...; and a missing risk sentence ...)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:41`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner; pr-prep step 0 fix-commit count
**Scope:** Covers the count of `fix(` subjects and 6a0c389b's content; does not judge whether a new FP was warranted.

`git log --format=%s ec055635..HEAD | grep -c '^fix('` → `1` (6a0c389b). Its diff touches pr-prep 6b, decision 012, the SSH note, a DD blank line and the research doc (paraphrased — no quote available because the content spans five files; see `git show --stat 6a0c389b`). fc28d1bf is `docs:`, so "one" holds.

**Evidence:** `git log ec055635..HEAD`, `git show --stat 6a0c389b`

---

## Claim 17: CLAUDE.md "Current line ... `--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable." and audit item 11 quote

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:48-52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner deciding [D11]
**Scope:** Covers verbatim match of both quotes; not the upstream 2.1.340 behavior (no egress; the doc marks it unverified).

`CLAUDE.md` Code section: `` `--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable.`` — identical. Audit row 11: `2.1.340 (Dec 8): acceptEdits asks before every mv; headless needs \`Bash(mv *)\`.` (`upstream-drift audit.md:220`) — identical.

**Evidence:** `CLAUDE.md` (Code, headless bullet), `docs/working/feedback/claude-workflows upstream-drift audit.md:220`

---

## Claim 18: "Neither live headless call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) passes `acceptEdits` or runs `mv` today"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:56`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers literal `acceptEdits`/`\bmv\b` in both files (unchanged on this branch); does not trace indirect `mv` via called helpers.

`rg -n 'acceptEdits|\bmv\b' scripts/lite-review.py test/skills/generate-reports.bash` → no matches, exit 1 (paraphrased — no quote available because the claim covers absence of matches). Neither file is in the branch diff.

**Evidence:** `scripts/lite-review.py`, `test/skills/generate-reports.bash`

---

## Claim 19: pre-mortem fallback "is skipped whenever any `docs/working/pre-mortem-*.md` exists ... the tracked `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` always matches"; "`docs/roadmap.md:528` still lists 'the divergent-design round-claim section'"; "pr-prep 6a's skeleton script filters `r<N>` tokens (`workflows/pr-prep.md:362`)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:58,62,63`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** dev cycle
**Scope:** Covers the glob, the tracked file, the roadmap line and pr-prep line number at HEAD; does not execute the pre-mortem check.

`PREMORTEM_EXISTS=$(find docs/working -maxdepth 1 -name 'pre-mortem-*.md' -type f 2>/dev/null | head -1)` (`workflows/pr-prep.md:113`), gated `if [[ -z "$PREMORTEM_EXISTS" ]] && ...` (`:119`; block read from `:109` through `:135`); `git ls-files docs/working/pre-mortem-*` → `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`. `docs/roadmap.md:528`: `the loop asks them to decide the divergent-design round-claim section`. `workflows/pr-prep.md:362`: `grep -v '^feat$\|^fix$\|^refactor$\|^r[0-9]*$'`, inside `**a. Generate skeleton (automated).**` (`:344`).

**Evidence:** `workflows/pr-prep.md:109-135,344,362`, `docs/roadmap.md:528`

---

## Claim 20: "grouping related features into fewer, larger PRs at end of day, each still within the size cap of [pr-prep step 1a](pr-prep.md#1-gate-checks)"

**Location:** `workflows/branch-strategy.md:150`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** branch-strategy reader
**Scope:** Covers that the anchor's section holds step 1a's cap.

`workflows/pr-prep.md:82-84`: `#### 1. Gate checks` ... `**a. Size gate (hard cap: ~400 code lines per review unit).**`.

**Evidence:** `workflows/pr-prep.md:82-96`

---

## Claim 21: "Use the step-1.0 keywords, e.g. `rg -n -i \"keyword1|keyword2\" docs/decisions/`, then read only the matching log rows and the `NNN-*.md` records"

**Location:** `workflows/divergent-design.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** DD user
**Scope:** Covers that step 1.0 defines keywords and the rg form runs and returns line-numbered hits; does not establish recall of relevant decisions.

Step 1.0: `using 2-4 keywords from the diagnosis` (`workflows/divergent-design.md:56`). Executed: `timeout 30 rg -n -i "sandbox|worktree" docs/decisions/ > .../fc-g2/rg-example.txt`, cwd `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep`, exit 0, 2026-12-14T16:16:39-08:00, 58 lines of `path:line:` hits.

**Evidence:** `workflows/divergent-design.md:54-58,77`, `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-g2/rg-example.txt`

---

## Claim 22: Path C "reaches the user *asynchronously* through one artifact" / "What selects Path C over Path B is that no human is present"

**Location:** `workflows/divergent-design.md:341-345`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** DD user; build loop
**Scope:** Covers that no live script/hook/skill reads `## Hypothesis: this round's claim` and that the Path C checklist (now `:418`) no longer requires it; does not cover other repos.

`rg -n -i "this round's claim"` outside `docs/`, `archive/`, `runs/` hits only eval transcripts under `test/skills/divergent-design/output/` (paraphrased — no quote available because the claim covers absence of a live reader). The checklist clause ends at `` `Interim:` = the tentative pick) `` (`workflows/divergent-design.md:418`).

**Evidence:** `workflows/divergent-design.md:341-347,418`

---

## Claim 23: "An earlier, rejected attempt tried to auto-detect citations by scanning `Relevant paths` fields in `docs/decisions/*.md`."

**Location:** `workflows/pr-prep.md:376`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** pr-prep reader
**Scope:** Covers agreement with 64625ca77's own record; 3dbcd78 is unreachable, so the rejected attempt is attested only by that record.

64625ca77's message: `This re-attempts the Round 1 rejection (commit 3dbcd78) that scanned docs/decisions/*.md for \`Relevant paths\` fields via awk/grep.`

**Evidence:** `git show 64625ca77`

---

## Claim 24: Commit messages a905603c, 6a0c389b, 454652d6, fc28d1bf, af41a535 describe their diffs

**Location:** `git log ec055635..HEAD`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer reading history
**Scope:** Covers each subject/body against `git show --stat` and the relevant hunks; does not re-verify the review reports the commits add.

a905603c touches pr-prep (−22), DD, branch-strategy, the guide and the research doc as listed; 6a0c389b's "restore a blank line in DD" is its single DD hunk `+` before `## Variant: Epistemic Reasoning`, plus 012, 6b, SSH note, research doc and pass-1 reports; 454652d6 adds one research-doc line (the skip line); fc28d1bf's SSH, 6b ("An earlier version" → "An earlier, rejected attempt"), line 418→419, rg-list, 64625ca77-caveat and FP-skip changes and three `final-r*` reports all appear in its diff; af41a535 touches only the rubric (paraphrased — no quote available because the evidence spans five commit diffs).

**Evidence:** `git show --stat a905603c 6a0c389b 454652d6 fc28d1bf af41a535`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 7** (`docs/working/research-2026-12-14-dead-text-sweep.md:22`): hit-category list omits a review-loop proposal (`docs/working/proposal-2026-09-27-smaller-review-units.md:97`) and an archived failure-analysis test, and the roadmap/audit hits come from `round-claim`, not the stated patterns; the "no reader" conclusion stands. Non-blocking.

### Unverifiable
(none)

## Goal-Alignment Note

The branch's goal is to remove the retired loop's residue and drifted text without leaving new dead or wrong text. Every behavioral and reference claim the brief flagged (SSH note, step 6b, commit history, anchor, log size, rg example, line numbers, CLAUDE.md quote) checks out at af41a535. The one imprecision is a research-doc enumeration whose conclusion holds; it does not mislead a reader of the workflows themselves.
