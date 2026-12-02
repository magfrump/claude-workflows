Commit: 81056794

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-01-auto-send-back-skips-cap-gate`)
**Scope:** branch `fix/auto-send-back-skips-cap-gate`, full branch `main...HEAD` (main 747d6ddb, HEAD 81056794), excluding `docs/reviews/` review records except the loop rubric's A10/A13 rows; iteration 4 of 4, replicate r2
**Checked:** 2026-12-02
**Total claims checked:** 17
**Summary:** 14 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) consulted; no claim below matches a logged pattern (none asserts a non-existent symbol, flag or API).

Execution logs (scratch, outside the repo because this replicate writes only its report):
- `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/fc-iter4-r2/bats.log` — `bats test/skills/review-fix-discipline.bats`, cwd the worktree, 2026-12-02T09:46:15Z, exit 0.
- `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/fc-iter4-r2/probe.log` — `bash probe.txt block.sh <scratch>` (block extracted from `workflows/review-fix-loop.md` with the bats file's own awk), cwd a `mktemp -d` repo under the scratch dir, hermetic git config, 2026-12-02T09:46:28Z, exit 0. Probe script: `.../fc-iter4-r2/probe.txt`.
- `/tmp/claude-1000/-workspace/a09c982f-3022-41ad-874c-c25ea52da76f/scratchpad/fc-iter4-r2/mutants.log` — `bats -f 'exits 0 only' test/skills/review-fix-discipline.bats` on a scratch copy holding a mutated `workflows/review-fix-loop.md`, 2026-12-02T09:47:55Z, exit codes per line in the log.

---

## Claim 1: "a failure-pattern gap that `scripts/build-loop.sh --check` named"

**Location:** `workflows/review-fix-loop.md:32`
**Type:** Reference / Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which build-loop subcommands print the failure-pattern refusal that dev-cycle step 7 sends back; does not establish anything about the block's behaviour.

The refusal line is produced by `check_line`, which both subcommands call:

```bash
# scripts/build-loop.sh:1793
  fv=""; [[ ${#FP_GAPS[@]} -eq 0 ]] || fv="refuse $a: ${#FP_GAPS[@]} failure-pattern gaps on $br (gap lines follow)"
```

```bash
# scripts/build-loop.sh:2990-3004 (excerpt ends :3004; the merge) case continues to its ;; — read)
  check)
    ...
      check_line "$a" > "$GATE_TMP/line"; cat "$GATE_TMP/line"
  ...
  merge)
    ...
    check_line "$a" > "$GATE_TMP/line"
```

And dev-cycle step 7 sends back failure-pattern refusals from the self-merge path too: "A conflict is `stopped`, and so is a failure-pattern refusal (`gap` lines following), but for an auto send-back (above)" (`skills/dev-cycle/SKILL.md:875-877`, the `**ready**, POLICY self-merge: --merge` bullet). So on a self-merge repo (this repo's policy) the gap is named by `--merge`, not `--check`. The mechanism the paragraph points at (the gate's failure-pattern check) is right; the subcommand name is narrower than the send-back's real sources. Precise version: "that `scripts/build-loop.sh` (`--check` or `--merge`) named". The rest of the sentence's description of the send-back — "for a conflict with the default branch or a failure-pattern gap" — matches step 7 at HEAD after the main merge 7dc186a5: "A ready branch refused below for a conflict with the default branch (`conflicts with the default branch`), or for failure-pattern gaps ... every one of which the loop can fix, goes straight back to its loop" (`skills/dev-cycle/SKILL.md:831-834`); the merge 7dc186a5 changed no send-back trigger wording in step 7 (paraphrased — no quote available because this claim is about the absence of a change: `git diff 75662ca2 7dc186a5 -- skills/dev-cycle/SKILL.md` touches only answer/record lines near "auto send-back").

**Evidence:** `workflows/review-fix-loop.md:32`, `scripts/build-loop.sh:1750`, `scripts/build-loop.sh:1767`, `scripts/build-loop.sh:1793`, `scripts/build-loop.sh:2990-3004`, `skills/dev-cycle/SKILL.md:831-849`, `skills/dev-cycle/SKILL.md:866-900`

---

## Claim 2: links `../skills/dev-cycle/SKILL.md#7-collect`, `../skills/code-review/SKILL.md#step-1-determine-scope`, `#iteration-4-cap-exceeded-decision-gate`

**Location:** `workflows/review-fix-loop.md:30-32`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each target heading exists at HEAD with a GitHub slug equal to the anchor; does not establish that any link checker in the repo tests these anchors.

`skills/dev-cycle/SKILL.md:814` `### 7. Collect` → `7-collect`; `skills/code-review/SKILL.md:95` `### Step 1: Determine scope` → `step-1-determine-scope`; `workflows/review-fix-loop.md` `### Iteration 4: cap-exceeded decision gate` → `iteration-4-cap-exceeded-decision-gate`. Code-review Step 1 does say the clean final pass "adds `Loop closed at <reviewed HEAD sha>` under the rubric's `Commit:` line" and "Each pass rewrites the rubric's `Commit:` line to the HEAD it reviewed" (`skills/code-review/SKILL.md:127-129`), which is what the block reads.

**Evidence:** `skills/dev-cycle/SKILL.md:814`, `skills/code-review/SKILL.md:95`, `skills/code-review/SKILL.md:121-129`

---

## Claim 3: "It exits 0 when, outside `docs/`, the committed tip is the reviewed tip plus what the default branch brought in and every conflict lay under `docs/`."

**Location:** `workflows/review-fix-loop.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the block's final two lines (conflict-path filter, tree diff against `merge-tree(merge-base(HEAD, main), REVIEWED)` outside `docs/`) and the exit-0 outcomes for a clean merge, a docs-only gap fix and a docs-only conflict; does not establish that these are the only exit-0 conditions — the block also requires no `MERGE_HEAD`, no pending change outside `docs/`, a hex `Loop closed at` sha equal to the `Commit:` commit, and ancestry (the next sentence covers those as "any other exit").

```bash
# workflows/review-fix-loop.md:42-44 (the block's last three lines; block :35-44 read in full)
out=$(git merge-tree --write-tree --name-only --no-messages "$(git merge-base HEAD refs/heads/main)" "$REVIEWED")
printf '%s\n' "$out" | tail -n +2 | grep -qv -e '^docs/' -e '^$' && exit 1
git diff --quiet "$(printf '%s\n' "$out" | head -n 1)" HEAD -- ':(top)' ':(top,exclude)docs/'
```

Executed: probe A (clean merge of main that moved code) exit 0; probe B (docs gap fix committed) exit 0; probe E (committed code fix) exit 1; the bats run case's docs-only-conflict exempt and code-conflict / modify-delete refusals all pass (`bats.log`, test 6 ok).

**Evidence:** `workflows/review-fix-loop.md:34-45`, `probe.log`, `bats.log`

---

## Claim 4: "The loop commits the merge or the fix and runs its tests, then runs the block" (with commit 75662ca2 / research doc: "so a code fix after a failed test, committed or not, makes it exit non-zero")

**Location:** `workflows/review-fix-loop.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers tracked edits, staged edits, committed edits and untracked new files outside `docs/` made before the block runs; does not establish coverage of gitignored files (probe H: exit 0, though they cannot enter a commit without `-f`), of a fix that lies under `docs/` (passes by design), or of anything done after the block exits 0 (Claim 5).

```bash
# workflows/review-fix-loop.md:36-37 (block continues to :44 — read)
git rev-parse -q --verify MERGE_HEAD >/dev/null && exit 1   # the committed tip only:
[ -z "$(git status --porcelain -- ':(top)' ':(top,exclude)docs/')" ] || exit 1   # no merge or code edit pending
```

Executed: C uncommitted tracked code fix exit 1; D staged code fix exit 1; E committed code fix exit 1 (diff line); F untracked code file exit 1 (`probe.log`). The previous wording (block before tests) was replaced in 75662ca2 (`git show 75662ca2 -- workflows/`), so the ordering claim in the commit message and the research doc's A10 bullet hold.

**Evidence:** `workflows/review-fix-loop.md:35-47`, `probe.log`, `probe.txt`

---

## Claim 5: "records `Cap-exempt: <REVIEWED sha>` in the body of an empty commit (`git commit --allow-empty`, nothing staged)" / 75662ca2: "the Cap-exempt record goes in an empty commit with nothing staged, so it carries no code the block did not see"

**Location:** `workflows/review-fix-loop.md:47`; commit 75662ca2 body
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what `--allow-empty` does and what the block lets stay staged; does not establish anything about a loop that obeys "nothing staged" (for which the conclusion holds).

`git commit --allow-empty` permits an empty commit but does not require one: it commits whatever is staged. The block itself lets staged changes under `docs/` through (the status pathspec excludes `docs/`, `workflows/review-fix-loop.md:37`). Executed probe G: a staged `docs/x.md` change → block exit 0, then `git commit --allow-empty -m 'Cap-exempt: x'` committed `docs/x.md` (`probe.log`, line "G2"). That is docs, not code, so "no code the block did not see" holds for state present at the block's run; the only way code enters is staging between the run and the commit, which the guarantee rests on the prose "nothing staged", not on any check. The research doc's Residual risk states this window ("a hand edit outside `docs/` could still slip into that commit if the loop staged it in the gap"), but the 75662ca2 commit message presents the property as following from the mechanism. Precise version: "an empty commit, with nothing staged (`--allow-empty` does not enforce this; the block saw everything outside `docs/` up to its own run)".

**Evidence:** `workflows/review-fix-loop.md:37`, `workflows/review-fix-loop.md:47`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:63`, `probe.log`

---

## Claim 6: "On any other exit, a missing `Loop closed at` line's included, the merge or fix commit stays on the branch and the cap decision comes before the next pass."

**Location:** `workflows/review-fix-loop.md:47`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers consistency with the counter-carry paragraph and the cap gate section in the same file, and that a missing line yields a non-zero exit; does not establish that the gate section's "No further fix work, re-review, or test run may proceed" was meant to cover the exemption attempt (it is worded for a loop whose iteration 3 ended without an exit condition, not for a send-back of a ready branch, and it names no exemption).

Counter-carry: "writes the [cap decision](#iteration-4-cap-exceeded-decision-gate) before any further pass, unless the send-back exemption below applies" (`workflows/review-fix-loop.md:30`) — the failed exemption falls back to exactly this. Gate section: "When iteration 3 ends without an exit condition met, the loop is paused at the cap. **No further fix work, re-review, or test run may proceed** until a written decision is recorded" (`workflows/review-fix-loop.md`, `### Iteration 4: cap-exceeded decision gate`). The send-back's merge/fix and tests run before the block, so on a failed block they predate the decision; the doc says that commit "stays", so there is no textual contradiction, only a gate section silent on the case. Missing line: `case $REVIEWED in ''|*[!0-9a-f]*) exit 1 ;; esac` (`workflows/review-fix-loop.md:39`); the bats case "a rubric with no Loop closed at line exited 0" passes (`bats.log`).

**Evidence:** `workflows/review-fix-loop.md:30`, `workflows/review-fix-loop.md:39`, `workflows/review-fix-loop.md:47`, `workflows/review-fix-loop.md:86-104`, `bats.log`

---

## Claim 7: test case 5's four pins match the doc after `flat`

**Location:** `test/skills/review-fix-discipline.bats:73-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each `grep -qF` string occurs in the flattened `workflows/review-fix-loop.md` at HEAD; does not establish that the pins would catch a reworded but semantically changed sentence.

`flat` is `tr -d '\r' < "$1" | tr '\n' ' ' | tr -s ' '` (`test/skills/review-fix-discipline.bats:22-25`). All four strings appear verbatim in lines 30, 32 and 47 of the workflow; test 5 passes (`bats.log`: `ok 5 an auto send-back with an unchanged code diff skips the cap decision`).

**Evidence:** `test/skills/review-fix-discipline.bats:22-25`, `test/skills/review-fix-discipline.bats:73-84`, `bats.log`

---

## Claim 8: test case 6's comments ("A gap fix under docs/, without merging main, after main moved code: exempt."; "A clean merge of main, then a conflict that lies only under docs/: exempt."; "Each of these leads to the cap decision."; "An empty commit with HEAD's tree that no branch holds: same code, not an ancestor.") and "twelve outcomes"

**Location:** `test/skills/review-fix-discipline.bats:95-159`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the comments against the steps beneath them and the outcome count; does not establish that the clean merge before the docs conflict is checked on its own (it is checked only together with the conflict resolution).

```bash
# test/skills/review-fix-discipline.bats:152-154 (case continues to :159 — read)
  # An empty commit with HEAD's tree that no branch holds: same code, not an ancestor.
  side=$(git commit-tree -p HEAD -m side "$(git rev-parse 'HEAD^{tree}')")
  stamp "$side" "$side"
```

`commit-tree -p HEAD` makes a child of HEAD, so `side` is not an ancestor of HEAD — the comment is right. Outcomes: 2 exit-0 checks, 9 non-zero checks, 1 `RUBRIC`-unset check = 12 (paraphrased — no quote available because the count spans the whole case body :95-159, read in full). Test 6 passes (`bats.log`).

**Evidence:** `test/skills/review-fix-discipline.bats:95-159`, `bats.log`

---

## Claim 9: "Mutants checked after iteration 2: deleting any one guard line of the block (merge in progress, pending edits, a non-sha, the `Commit:` match, the ancestor check, the path filter), or using `refs/heads/main` for the merge base, fails the run case."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the seven named mutants at HEAD's block (unchanged since iteration 2: `git diff d0965aff HEAD -- workflows/` changes only the prose sentence); does not establish that unnamed mutants (e.g. dropping `-e '^$'`, the `RUBRIC` guard's message) are killed beyond test 6's `set RUBRIC` check.

Baseline bats exit 0; each of the six single-line deletions and the `refs/heads/main` merge-base substitution gave bats exit 1 (`mutants.log`).

**Evidence:** `workflows/review-fix-loop.md:36-43`, `mutants.log`

---

## Claim 10a: "`bats test/skills/review-fix-discipline.bats`: 7/7 pass (after iteration 2)."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file's test count and result at HEAD 81056794; does not establish the full suite or `confine-tests.sh` result (line :88, not re-run).

`1..7`, all `ok` (`bats.log`). The count still holds at HEAD, so the "(after iteration 2)" qualifier is now merely understated.

**Evidence:** `test/skills/review-fix-discipline.bats`, `bats.log`

---

## Claim 10b: the research doc's "Tests" section (the 7/7 and confine-tests lines)

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:78-88`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the document structure at HEAD; does not establish the truth of the test lines themselves (Claim 10a).

Commit 81056794 replaced the `## Tests` heading with the new section instead of inserting above it:

```diff
# git show 81056794 -- docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md (hunk @@ -75,7 +75,14 @@)
-## Tests
+## Review iteration 4 (owner-granted, Q-400 [3])
...
+- The branch merged the default branch (747d6ddb) before the pass; the merge was clean.
+
 
 - `bats test/skills/review-fix-discipline.bats`: 7/7 pass (after iteration 2).
```

The headings at HEAD are `What I read`, `Design choice`, `Review iteration 1..4`, `Residual risk`, `For the dev cycle` — no `Tests` (paraphrased — no quote available because this is a heading-list result of `grep -n '^## '`). The test lines now read as part of iteration 4 while saying "after iteration 2", and a double blank line marks the lost heading. Fix: restore `## Tests` above the two lines (and update the qualifier to the iteration-4 run if re-run).

**Evidence:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:78-88`, commit 81056794

---

## Claim 11: research doc "Review iteration 4" bullets (escalate with one iteration granted; A10; A13; "the owner's answer did not pick between the entry's [1] and [4]"; "The branch merged the default branch (747d6ddb) before the pass; the merge was clean.")

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:78-85`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the Q-400 entry text, the 75662ca2 body and the merge commit's parents/tree; does not establish that the owner intended [3] as `escalate` (the doc's reading, consistent with the gate's "human reviewer may authorize additional iterations").

Q-400's table has "**[1] merge**" and "**[4] merge with the rubric's `Commit:` stamp also counted**", and its answer is "Q-400: [3]. Owner, verbatim: \"run another review/fix round, if issues seem likely to remain, include them in the question.\"" (`docs/working/questions-archive.md:11950-11961`). 75662ca2's body opens "Iteration 4 of 4. / Cap decision: escalate." `7dc186a5` has parents `75662ca2 747d6ddb`, and `git merge-tree --write-tree --name-only --no-messages 75662ca2 747d6ddb` printed only `ee5f554c…`, equal to `7dc186a5^{tree}` — clean, with no hand change.

**Evidence:** `docs/working/questions-archive.md:11948-11990`, commit 75662ca2, commit 7dc186a5

---

## Claim 12: Residual risk — "Between the block's exit 0 and the empty `Cap-exempt:` commit, a hand edit outside `docs/` could still slip into that commit if the loop staged it in the gap; the block's pending-change guard covers everything up to its own run"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers code outside `docs/`; does not establish that staged `docs/` content present at the block's run also rides along into the record commit (it does, probe G2) — not code by the doc's definition, but also unread by any critic.

Probes C, D, F (`probe.log`) show the guard covers pending code up to the run; `--allow-empty` commits whatever is staged (Claim 5).

**Evidence:** `workflows/review-fix-loop.md:37`, `probe.log`

---

## Claim 13: "`skills/dev-cycle/SKILL.md` step 7 \"Auto send-back\": a ready branch refused for a conflict with the default branch, or for failure-pattern gaps the loop can fix, goes back to its loop."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the step-7 paragraph at HEAD (after main's merge 7dc186a5); does not establish the "only while DISPATCHED under 3" limit, which the research line omits.

"A ready branch refused below for a conflict with the default branch (`conflicts with the default branch`), or for failure-pattern gaps ... every one of which the loop can fix, goes straight back to its loop" (`skills/dev-cycle/SKILL.md:831-834`).

**Evidence:** `skills/dev-cycle/SKILL.md:831-849`

---

## Claim 14: commit 75662ca2 message (Iteration 4 of 4; escalate; Q-400 verbatim quote; "Notes: the pins in test/skills/review-fix-discipline.bats follow the new wording.")

**Location:** commit 75662ca2
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quote, the A13 sentence and the Notes line against the archive and the commit's diff; the A10 sentence's "carries no code the block did not see" is verdicted separately in Claim 5.

The quote matches `docs/working/questions-archive.md:11950` character for character. `git show 75662ca2 --stat`: `test/skills/review-fix-discipline.bats | 4 ++--`, `workflows/review-fix-loop.md | 2 +-`; the two changed pins are exactly the two rewritten sentences.

**Evidence:** commit 75662ca2, `docs/working/questions-archive.md:11950`, `test/skills/review-fix-discipline.bats:77-82`

---

## Claim 15: commit 81056794 message "docs: iteration-4 records for A10 and A13 (research doc, rubric rows)"

**Location:** commit 81056794
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the files and topics the commit touches; does not establish that every change it makes is announced (it also drops the `## Tests` heading — Claim 10b — and the A10/A13 follow-up bullet in "For the dev cycle", and adds the A11 and merge bullets).

`git show --stat 81056794`: the rubric (4 ++--) and the research doc (12 +++---); the rubric's A10 and A13 rows now read "Fixed in the iteration-4 fix commit (75662ca2)".

**Evidence:** commit 81056794, `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:30`, `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:33`

---

## Claim 16: rubric A10/A13 "Fixed in the iteration-4 fix commit (75662ca2)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:30-33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that 75662ca2's text addresses each row's stated defect (A10: no recheck of the carrier commit → block after tests + empty commit; A13: status of a refused commit → "stays on the branch"); does not establish closure of A10's residual window (Claims 5, 12).

A13's finding "The text does not say whether a send-back's merge or fix commit stands when the block then fails, or which commit carries `Cap-exempt:`" is answered by "the merge or fix commit stays on the branch" and "in the body of an empty commit" (`workflows/review-fix-loop.md:47`). A10's "a code fix bundled into it (say after a failed test)" is caught when made before the block runs (probes C–F).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:30-33`, `workflows/review-fix-loop.md:47`, `probe.log`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 1** (`workflows/review-fix-loop.md:32`): the gap is named by `scripts/build-loop.sh --check` *or* `--merge` (both call `check_line`; step 7 sends back self-merge refusals too); naming only `--check` narrows the trigger on self-merge repos such as this one.
- **Claim 5** (`workflows/review-fix-loop.md:47`; commit 75662ca2): `--allow-empty` does not enforce an empty commit; "carries no code the block did not see" rests on the unchecked "nothing staged" (staged `docs/` changes pass the block and ride into the record commit — probe G2).
- **Claim 10b** (`docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:78-88`): 81056794 deleted the `## Tests` heading; the 7/7 and confine-tests lines now sit inside "Review iteration 4". Restore the heading.

### Unverifiable
(none)

---

## Goal-Alignment Note

The goal is to land a final, owner-granted iteration-4 fix that orders the send-back steps so the cap exemption cannot be claimed over unseen code. The branch's central behavioural claims hold when executed: the block exits 0 only for an unchanged code diff (clean merge, docs-only gap or conflict), exits non-zero for any code change before it runs (tracked, staged, committed or untracked), every named mutant is killed, and the bats file passes 7/7 at HEAD. No finding is blocking. The three Mostly-accurate items are wording/records: one subcommand name narrower than the real refusal sources (Claim 1, the only one a reader on a self-merge repo could act on wrongly), a commit-message invariant stated more strongly than the mechanism enforces (Claim 5, whose residual window the research doc already records), and a lost `## Tests` heading in the research doc (Claim 10b). The A11 question (`Loop closed at` vs `Commit:`) stays open as the doc states and is outside this check.
