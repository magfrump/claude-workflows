# Code Fact-Check Report

**Commit:** af41a535
**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep`)
**Scope:** `git diff ec0556357c5f899e3a90b0b3120805c1e119889f...HEAD -- . ':!docs/reviews'` (6 files) plus commit messages `ec055635..af41a535` (5 commits); final confirming pass, replicate r3
**Checked:** 2026-12-14
**Total claims checked:** 26
**Summary:** 24 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 33 lines) was read first. Its logged patterns are test-count claims in commit messages; none of this branch's commit messages states a test count, so no claim matches a logged pattern.

---

## Claim 1: "Decision log row 93 retired the self-improvement loop, the only multi-round context that emitted round claims, and `workflows/divergent-design.md` no longer asks for the `## Hypothesis: this round's claim` section: Path C reaches the user through the `questions.md` entry alone"

**Location:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:110`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers row 93's retirement, the absence of the section heading from DD at HEAD, Path C's single artifact, and the absence of any live reader; does not establish that no out-of-repo consumer (another user's script) reads the section.

Row 93 states the retirement: `docs/decisions/log.md:116` — "| 93 | 2026-12-06 | **The self-improvement loop is retired and removed: `scripts/self-improvement.sh`, its four `scripts/lib/si-*.sh` libraries ...". `rg -n "Hypothesis: this round" -g '!docs/reviews/**' .` returns hits only in decision 012 (`:83`, `:110`, `:158`), `docs/working/questions-archive.md:1062` and three saved eval transcripts under `test/skills/divergent-design/output/` — none in `workflows/`, `skills/`, `scripts/` or `hooks/` (paraphrased — no quote available because claim covers absence of code). Path C now reads: `workflows/divergent-design.md:341` "The unresolved choice then reaches the user *asynchronously* through one artifact:" followed by the single bullet at `:343` "**A `docs/working/questions.md` entry.**". "Only multi-round context" is not stated by row 93 itself; it rests on a repo-wide `rg -i "round claim|multi-round"` that finds no other multi-round DD caller (see Claim 5) (paraphrased — no quote available because claim covers absence of code). The note is placed after the 2026-09-21 note (`:108`), which is left unedited.

**Evidence:** `docs/decisions/log.md:116`, `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:83`, `:108-110`, `workflows/divergent-design.md:341-345`

---

## Claim 2: "Git history of the pr-prep note: commit 5c01fc4d7 (2026-05-15), merged as `feat/r2-pr-prep-pre-mortem-fallback`, a round-2 branch of the self-improvement loop"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the commit's date, subject and first merge into main; does not establish the loop's internal round numbering beyond the branch name.

`git log -1 5c01fc4d7` → `5c01fc4d7 author=2026-05-15 13:04:43 -0700 ... feat(pr-prep): add skip-by-default pre-mortem fallback gated on missing artifact`. The earliest merge on `--ancestry-path 5c01fc4d7..main` is `4aa408d78 2026-05-15 13:56:27 -0700 Merge branch 'feat/r2-pr-prep-pre-mortem-fallback'`, alongside sibling merges `feat/r2-bug-diagnosis-rpi-pivot-handoff` and `feat/r2-rpi-checkpoint-context-budget-warning` at the same second.

**Evidence:** git objects 5c01fc4d7, 4aa408d78

---

## Claim 3a: "commit 6ee0ae8, no longer reachable" and the note's R1/R2 framing / `feat/r2-...` branch (audit lines 109-129)

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers reachability of 6ee0ae8, the removed comment's location at base, and its R1/R2 wording; does not establish anything about the unreachable commit's content beyond 5c01fc4d7's message.

`git cat-file -t 6ee0ae8` → `fatal: Not a valid object name 6ee0ae8`. At ec055635 and 97d22f96, `workflows/pr-prep.md:110` is `pr-prep-pre-mortem-fallback-r2 (separability note for future self-eval):` and `:129` is `-->`, so the comment spans 109-129. The removed text named "the rejected R1 attempt (commit 6ee0ae8, ...)" (diff hunk `@@ -106,28 +106,6 @@`).

**Evidence:** `git show ec055635:workflows/pr-prep.md` lines 109-129; git object lookup

---

## Claim 3b: "so the loop's validation would not reject it as a repeat"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:20`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the removed comment and its commit say they were for; does not establish how the retired script's validation actually treated repeats (the script is deleted; not traced).

The comment addresses a future self-eval, not loop validation: removed text "separability note for future self-eval" and "The polarity differs in a way self-eval can mechanically verify", ending "R2 has regressed toward R1 and should be re-evaluated." 5c01fc4d7's message says the same: "An HTML comment embedded in the step records why this is separable from the rejected R1 attempt". Neither names the loop's validation or a repeat-rejection mechanism. The precise version: "so a later self-eval could check it was not a repeat of the rejected R1". Low stakes: the removal rationale (row 93 retired the loop; nothing reads the note) is unaffected.

**Evidence:** diff of `workflows/pr-prep.md` (`ec055635` :109-129), commit 5c01fc4d7 message

---

## Claim 4: "commit 64625ca77, about 2.5 minutes before 5c01fc4d7; 3dbcd78 is unreachable). It landed through PR #36 rather than an r2 branch"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers author-date gap, reachability and merge route; does not establish that 64625ca77 came from the same loop run (the doc itself only says the tie "rests on its 'Round 1 rejection' wording and timing").

`64625ca77 author=2026-05-15 13:02:08 -0700 committer=2026-06-24 12:22:29 -0700`, and 5c01fc4d7's author date is 13:04:43: a 2 min 35 s gap (author dates; committer dates differ by weeks because 64625ca77 is a cherry-pick: "(cherry picked from commit 8483d418e5d9c0f72a3f64d08a904570a7668fc1)", itself not in the repo). `git cat-file -t 3dbcd78` → "Not a valid object name". Earliest merge on the ancestry path: `c69f4a043 2026-06-24 12:28:26 -0700 Merge pull request #36 from magfrump/feat/land-triaged-merges`. Its message says "This re-attempts the Round 1 rejection (commit 3dbcd78) that scanned docs/decisions/*.md for `Relevant paths` fields via awk/grep."

**Evidence:** git objects 64625ca77, 5c01fc4d7, c69f4a043

---

## Claim 5: "a repo-wide `rg` for `round claim`, `multi-round` finds no other caller; its hits are decision records, archived docs and DD records, run data, eval transcripts, the questions archive, the roadmap and the audit feedback, none of which reads the section. One archived standalone DD did emit a round claim ..."

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:22`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the hit list and the no-live-reader conclusion; does not establish that hits outside the listed categories are readers (they are not; see below).

The conclusion holds: no hit is in `scripts/`, `hooks/`, `skills/` or a live test. The category list is incomplete and slightly misattributed (paraphrased — no quote available because claim is about a file list): `rg -l -i "round claim|multi-round" -g '!.git' .` (excluding `docs/reviews/`) also hits `docs/working/proposal-2026-09-27-smaller-review-units.md:97` ("~1h per multi-round loop", an unrelated review-loop sense) and `archive/failure-analysis/test/failure-analysis.bats:257` (`@test "multi-round fixture produces complete output"`, an archived test of a different tool), plus ~25 `docs/reviews/` files. Conversely, `docs/roadmap.md` and the audit feedback file do not match the stated patterns; they match only the hyphenated `round-claim` (`docs/roadmap.md:528` "the divergent-design round-claim section"; audit `:18` "Round-claim sections"). The "one archived standalone DD" is `archive/docs/2026-08-06-dd-code-intent-claims.md:3` "(Path C) ... round claim in §8" with `:957` "## 8. Round claim" — verified. Precise version: add "review records, a working proposal and an archived test" and note the roadmap/audit hits come from `round-claim`.

**Evidence:** `docs/roadmap.md:528`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:18,66`, `docs/working/proposal-2026-09-27-smaller-review-units.md:97`, `archive/failure-analysis/test/failure-analysis.bats:257`, `archive/docs/2026-08-06-dd-code-intent-claims.md:3,957`

---

## Claim 6: "Left in place: line ~607's note that the Diamond 1 worked example was a per-round output of the retired loop" (and, by implication with item 1's sibling, no other pr-prep/DD text points at the retired loop)

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:23`
**Type:** Staleness / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a keyword sweep of both files at HEAD; does not establish that no paraphrased reference without these keywords exists.

At HEAD the note is `workflows/divergent-design.md:608` ("was a gitignored per-round output of the retired self-improvement loop"; it was :611 at base, so "~607" is approximate). `rg -n -i 'self-improvement|round claim|multi-round|round 1|round 2|\bR1\b|\bR2\b|retired|this round|per-round|picker|morning summary|hypothesis-log'` over both files returns only that line and `workflows/pr-prep.md:94` "(Q-085 review R1; ...)", a review-round reference, not the loop. The `^r[0-9]*$` filter at `pr-prep.md:362` is the separately disclosed leftover (Claim 17).

**Evidence:** `workflows/divergent-design.md:608`, `workflows/pr-prep.md:94`, `workflows/pr-prep.md:362`

---

## Claim 7: "linking `pr-prep.md#1-gate-checks` (the anchor review-fix-loop.md already uses)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the anchor's existing use and target heading; does not establish rendering on non-GitHub viewers.

`workflows/review-fix-loop.md:78` — "[pr-prep step 1a](pr-prep.md#1-gate-checks) caps a unit at ~400 code lines". Target heading `workflows/pr-prep.md:82` `#### 1. Gate checks` (GitHub slug `1-gate-checks`).

**Evidence:** `workflows/review-fix-loop.md:78,80`, `workflows/pr-prep.md:82`

---

## Claim 8: "the log is about 157 KB (156,570 bytes measured at ec055635; the audit's ~39k tokens)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:25`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers byte size at ec055635 and HEAD and the audit's figure; does not establish actual tokenizer count.

`git show ec055635:docs/decisions/log.md | wc -c` → `156570`; same at HEAD. Audit W7 row: "Replace the full scan of `docs/decisions/log.md` (157 KB, about 39k tokens)" (`... scaffolding for weaker models.md:67`). 156570/4 = 39142.

**Evidence:** `docs/decisions/log.md`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:67`

---

## Claim 9: SSH item 5 — "written as the drift audit's claim (item 7) ... It names no setting, since the audit names none ... constraint S1 counts a relaxation as valid design when it states its residual risk ... that deny list has no `~/.ssh` entry"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the audit row's wording, S1's wording and the deny list; does not establish the upstream changelog itself (not fetchable).

Audit row 7: "| 7 | Functional conflict | 2.1.341 (Dec 9): sandboxed commands no longer read SSH or cloud logins by default. | ... | Expect git over SSH to fail in the bare-host sandbox until allowed. |" (`upstream-drift audit.md:216`) — no setting named. `docs/constraints.md:15` S1: "a relaxation that states its residual risk is a valid design". Deny list: see Claim 19. Acceptance criterion 4 (`docs/working/briefs/2026-12-14-dead-text-sweep.md:19`): "write the note as the audit's claim, with its source."

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:216`, `docs/constraints.md:15`, brief `:19`, `hooks/wiring.json:136-146`

---

## Claim 10: "the dependent checklist item (459) and Path C clause (419) were removed too"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers line numbers at ec055635/97d22f96 (identical) and removal; does not cover HEAD line numbers.

At ec055635: `:419` "- [ ] The decision resolved down exactly one path:", `:459` "- [ ] *If DD was invoked within a multi-round generation/picker context*:"; `:344` machine-copy bullet, `:445` "**Round claim**". The final diff removes the 459 item and the 419 clause's "— when the multi-round trigger applies — the `## Hypothesis: this round's claim` section emitted as the machine copy" (HEAD `:418`).

**Evidence:** `git show ec055635:workflows/divergent-design.md` :344, :419, :445, :459; `workflows/divergent-design.md:418`

---

## Claim 11: FP glosses — "FP-029 (a markdown link to a file that does not exist on the target branch ...)", "FP-093 (instruction surfaces that contradict each other)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:39-40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the gloss against each entry's symptom/cause tags; does not read the entries' ref commits.

`docs/failure-patterns.md:171` "**FP-029** 2026-07-14 symptom:dead-markdown-link-to-unmerged-branch-file cause:path-resolution"; `:235` "**FP-093** 2026-08-07 symptom:three-instruction-surfaces-contradict-the-conditional-rule cause:instruction-drift". The heading `#### 1. Gate checks` exists (`workflows/pr-prep.md:82`).

**Evidence:** `docs/failure-patterns.md:171,235`

---

## Claim 12: "Failure-pattern skip: the one fix(...) commit corrects review findings in docs (a missed residue line and a stale decision note ...; and a missing risk sentence ...)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:41`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fix-commit count, its content, and that the gate's line matcher accepts a bulleted line; does not run `scripts/build-loop.sh --check` (this is a review-policy branch, not a build-loop gate run).

`git log ec055635..HEAD` subjects: one `fix(docs): address review pass 1 on the dead-text sweep` (6a0c389b); others are `docs:`/`docs(...)`. 6a0c389b changes pr-prep 6b, adds the 012 note, and edits the SSH note — matching the three items. The gate matcher strips a bullet: `scripts/build-loop.sh:1813` `fp_has() { ... sub(/^[ \t]*/, ""); sub(/^[-*] /, "") } index($0, k) == 1 && substr($0, length(k) + 1) ~ /[^ \t]/ ...`, so `- Failure-pattern skip: ...` satisfies it.

**Evidence:** commit 6a0c389b, `scripts/build-loop.sh:1811-1813`, `:1884`

---

## Claim 13: "Line numbers in the brief are the audit's (at 97d22f96)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the audit's commit stamp and line agreement; does not re-check every audit row.

Audit `:163` "[magfrump/claude-workflows](...) at commit 97d22f9 (2026-12-10)". At 97d22f96 the cited lines (pr-prep 110/129, DD 77/344/445/459, branch-strategy 150) hold the named text (rg run above).

**Evidence:** `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:163`, `git show 97d22f96:workflows/*.md`

---

## Claim 14: CLAUDE.md clause quoted verbatim; drift audit item 11 quoted; "Neither live headless call ... passes `acceptEdits` or runs `mv` today (`rg` at ec055635)"; brief keeps CLAUDE.md out of scope; triage [D11]

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:46-56`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers verbatim match, audit wording, brief scope and the two named scripts; does not verify the 2.1.340 changelog (no egress; the doc flags it as unverified).

`rg -F` finds the quoted clause in `CLAUDE.md:10` (the "## Code" headless rule). Audit `:220`: "2.1.340 (Dec 8): acceptEdits asks before every mv; headless needs `Bash(mv *)`." — quoted exactly. `git grep -E 'acceptEdits|\bmv\b' ec055635 -- scripts/lite-review.py test/skills/generate-reports.bash` → no hits (rc=1). Brief `:21` "Do not edit the repo's `CLAUDE.md`. Put the triage's proposed headless-line change ... in the research doc's 'For the dev cycle' section"; `:33` out of scope "The repo `CLAUDE.md`". Triage `:63` "[D11] `mv` under acceptEdits added to the headless rule text".

**Evidence:** `CLAUDE.md:10`, `docs/working/feedback/claude-workflows upstream-drift audit.md:220`, brief `:21,:33`, `docs/working/triage-2026-12-14-duet-audits.md:63`

---

## Claim 15: "pr-prep step 1c's pre-mortem fallback is skipped whenever any `docs/working/pre-mortem-*.md` exists ... and the tracked `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` always matches"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the glob and the tracked file; does not establish behavior in other repos without such a file.

`workflows/pr-prep.md:112` `PREMORTEM_EXISTS=$(find docs/working -maxdepth 1 -name 'pre-mortem-*.md' -type f 2>/dev/null | head -1)` and `:117` `if [[ -z "$PREMORTEM_EXISTS" ]] && ...` (block read to `:124`). `git ls-files 'docs/working/pre-mortem-*'` → `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`.

**Evidence:** `workflows/pr-prep.md:110-124`

---

## Claim 16: "`docs/roadmap.md:528` still lists 'the divergent-design round-claim section' as a decision for the two ported Ideas"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line's text; does not establish the roadmap's line number on main after other merges.

`docs/roadmap.md:528`: "The Ideas 'Outcome check for merged changes' and 'Subtraction pass at the deep audit' can now be briefed; the loop asks them to decide the divergent-design round-claim section, `scripts/skill-usage-report.sh` and `classify_skill_path`".

**Evidence:** `docs/roadmap.md:528`

---

## Claim 17: "pr-prep 6a's skeleton script filters `r<N>` tokens out of branch names (`workflows/pr-prep.md:362`)"

**Location:** `docs/working/research-2026-12-14-dead-text-sweep.md:63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the filter's presence at HEAD line 362; does not establish its origin commit.

`workflows/pr-prep.md:362` `KEYWORDS=$(echo "$BRANCH" | tr '/-' '\n' | grep -v '^feat$\|^fix$\|^refactor$\|^r[0-9]*$' | grep -v '^$')` (enclosing block `:344-372` read).

**Evidence:** `workflows/pr-prep.md:344-372`

---

## Claim 18: "the upstream-drift audit of 2026-12-14 (item 7, ...) reads the Claude Code 2.1.341 changelog as saying sandboxed commands no longer read SSH or cloud logins by default. Expect `git` over SSH to fail inside the bare-host sandbox."

**Location:** `guides/bare-host-hook-wiring.md:127-131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers attribution and that the note says no more than the audit row; does not establish the changelog's actual content (no egress; the note says "not verified from inside the container").

Audit `:216` row 7: "2.1.341 (Dec 9): sandboxed commands no longer read SSH or cloud logins by default." and recommendation "Expect git over SSH to fail in the bare-host sandbox until allowed." The note adds no setting name, version range or mechanism beyond that; it drops "(Dec 9)" and "until allowed" (the latter replaced by the run-outside recommendation). Path `docs/working/feedback/claude-workflows upstream-drift audit.md` exists.

**Evidence:** `guides/bare-host-hook-wiring.md:122-134`, `docs/working/feedback/claude-workflows upstream-drift audit.md:216,227`

---

## Claim 19: "re-allowing `~/.ssh` reads: that would make the keys readable to every sandboxed command, and the credential `denyRead` above does not list `~/.ssh`, so nothing else would keep them out."

**Location:** `guides/bare-host-hook-wiring.md:132-134`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the documented credential deny list the guide tells users to mirror (`hooks/wiring.json`, guide `:123`, archived procedure); does not establish the contents of any user's live host `settings.json` (not visible), nor whether the sandbox's own re-allow mechanism is per-path.

The guide's instruction: `guides/bare-host-hook-wiring.md:123` "Set `denyRead` to mirror the credential deny list". That list, `hooks/wiring.json:136-140`: `"Read(/{{CLAUDE_DIR}}/.credentials.json)", "Bash(*.credentials.json*)", "Read(~/.config/gcloud/**)", "Read(~/.npmrc)",` (block continues with Edit rules to `:146` — read). `rg -n -i ssh hooks/wiring.json` → no hits; the only `ssh` hits in the guide are the note itself. The archived procedure (`archive/docs/2026-08-06-wire-security-hooks.md:96-100`) lists the same three read denies. So, within the documented configuration, no other rule would block `~/.ssh` once re-allowed.

**Evidence:** `guides/bare-host-hook-wiring.md:123-134`, `hooks/wiring.json:136-146`, `archive/docs/2026-08-06-wire-security-hooks.md:96-100`

---

## Claim 20: "consider grouping related features into fewer, larger PRs at end of day, each still within the size cap of [pr-prep step 1a](pr-prep.md#1-gate-checks)"

**Location:** `workflows/branch-strategy.md:150`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the anchor resolves to the section holding step 1a and that 1a holds the cap; does not establish the cap's value is restated nowhere else.

`workflows/pr-prep.md:82` `#### 1. Gate checks`, then `:86` "**a. Size gate (hard cap: ~400 code lines per review unit).**". No number is restated in branch-strategy.

**Evidence:** `workflows/pr-prep.md:80-96`, `workflows/branch-strategy.md:150`

---

## Claim 21: "`docs/decisions/log.md` alone is about 157 KB (some 39k tokens, December 2026) ... Use the step-1.0 keywords, e.g. `rg -n -i \"keyword1|keyword2\" docs/decisions/`"

**Location:** `workflows/divergent-design.md:77`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers file size, that step 1.0 defines keywords, and that the rg form runs and recurses; does not establish that targeted results stay small (long single-line rows can still return tens of KB, rubric C6).

Size: 156,570 bytes (Claim 8). Step 1.0 defines them: `workflows/divergent-design.md:56` "grep `docs/decisions/*.md` for `Pruned candidates` sections using 2-4 keywords from the diagnosis". Executed the example form: command `timeout 30 rg -n -i "round claim|sandbox" docs/decisions/`, cwd `/workspace/.worktrees/wt-2026-12-14-dead-text-sweep`, exit 0, 2026-12-14 (UTC timestamp in log), 45 matching lines across the directory.

**Evidence:** `workflows/divergent-design.md:54-77`, `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-dead-text-sweep/fc-g3/rg-example.log`

---

## Claim 22: "The unresolved choice then reaches the user *asynchronously* through one artifact" / "What selects Path C over Path B is that no human is present to answer"

**Location:** `workflows/divergent-design.md:341-345`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers internal consistency of Path C text, its checklist (`:418`) and the record section (step 5); does not establish any agent's compliance.

Only one bullet follows (`:343` "**A `docs/working/questions.md` entry.**"), and the checklist clause `:418` now ends "(one options row per surviving candidate, `Interim:` = the tentative pick)" with no machine-copy clause. No step-5 Round-claim subsection or checklist item remains (rg in Claim 1).

**Evidence:** `workflows/divergent-design.md:341-347`, `:418`, `:430-457`

---

## Claim 23: "An earlier, rejected attempt tried to auto-detect citations by scanning `Relevant paths` fields in `docs/decisions/*.md`."

**Location:** `workflows/pr-prep.md:376`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what 64625ca77's message records about the rejected attempt; does not establish the attempt's actual code (3dbcd78 is unreachable).

64625ca77's message: "This re-attempts the Round 1 rejection (commit 3dbcd78) that scanned docs/decisions/*.md for `Relevant paths` fields via awk/grep." 3dbcd78 is not in the object store (Claim 4), so the only evidence is that message (hence Medium). "rejected" and "scanning `Relevant paths` fields in `docs/decisions/*.md`" both match it.

**Evidence:** commit 64625ca77, `workflows/pr-prep.md:376`

---

## Claim 24: Commit messages a905603c, 6a0c389b, 454652d6, fc28d1bf, af41a535 describe their diffs

**Location:** `git log ec055635..af41a535`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each message's enumerated changes against `git show --stat` and the per-file diffs; does not verify claims inside the added review reports.

- a905603c: stat touches research doc, guide (+5), branch-strategy, DD (14), pr-prep (-22); the four DD removals and the rg replacement are in it (6a0c389b only adds a blank line to DD: hunk `@@ -454,6 +454,7 @@` `+`). "Notes: also removed DD's dependent checklist item and Path C clause" — matches.
- 6a0c389b: pr-prep 6b (2 lines), 012 note (+2), guide (4), DD blank line (+1), research doc, plus pass-1 reports and rubric — matches every listed item. "same retired-loop residue" is a firmer link than the research doc's caveat (Claim 4) but not contradicted.
- 454652d6: research doc +1 (the skip line) — matches.
- fc28d1bf: guide denyRead wording, step 6b "An earlier version" → "An earlier, rejected attempt", research doc 418→419, S1 wording, rg list, 64625ca77 caveat, FP skip reasoning, dev-cycle follow-ups, three final-r reports — matches.
- af41a535: only the rubric (`Commit: 454652d6`, pass-2 rows) — matches "record review pass 2 in the rubric".

(paraphrased — no quote available because claim spans five commits' diffs; each element was checked with `git show --stat` and `git show --format= <sha> -- <paths>`.)

**Evidence:** commits a905603c, 6a0c389b, 454652d6, fc28d1bf, af41a535

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 3b** (`docs/working/research-2026-12-14-dead-text-sweep.md:20`): the removed note was addressed to "future self-eval" checking separability, not to "the loop's validation" rejecting repeats; reword if touched.
- **Claim 5** (`docs/working/research-2026-12-14-dead-text-sweep.md:22`): hit list omits `docs/reviews/`, `docs/working/proposal-2026-09-27-smaller-review-units.md` and `archive/failure-analysis/test/failure-analysis.bats`; roadmap and audit hits come from `round-claim`, not the stated patterns. Conclusion (no live reader) holds.

### Unverifiable
None. (The upstream 2.1.341 / 2.1.340 changelog content is out of reach without egress; both doc sites present it as the audit's claim, which is what was verified.)

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to the OUTPUT path below, structured per the code-fact-check skill, with `Commit: af41a535` in its header.
- Answered: yes — all nine flagged claim areas checked; 24 Verified, 2 Mostly accurate (research-doc wording only), no Incorrect or Stale.
- Out of scope: content of `docs/reviews/` reports (context only); upstream changelog (no egress).
- Escalate: nothing blocking; the two Mostly-accurate items are optional research-doc wording fixes.
- Decisions I made: treated "the credential denyRead above" as the list the guide says to mirror (`hooks/wiring.json` read denies), since a user's live host settings are not visible; treated "~607" as an approximation of HEAD :608.
