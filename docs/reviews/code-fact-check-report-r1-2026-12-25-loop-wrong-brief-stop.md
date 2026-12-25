# Code Fact-Check Report

**Commit:** 40bc942a

**Repository:** /workspace/.worktrees/wt-2026-12-25-loop-wrong-brief-stop (branch feat/loop-wrong-brief-stop, HEAD 40bc942a, merge base bdae9d73)
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'`, each claim read against the code or skill text that uses it
**Checked:** 2026-12-25
**Total claims checked:** 21 (Claim 8 is split into 8a and 8b)
**Summary:** 14 verified, 6 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Provenance for every `executed` claim (cwd for both: `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-loop-wrong-brief-stop`):
- **PROBE**: `timeout 300 bash fcx-probe.sh`, 2026-12-25T22:26:07Z, exit 0. It drives the branch's `scripts/build-loop.sh` in a throwaway repo. Output: `.../2026-12-25-loop-wrong-brief-stop/fcx-probe.log` (sections A to F).
- **TESTS**: `timeout 580 bash fcx-run.sh`, 2026-12-25T22:26:17Z, exit 0. It runs the two new bats cases on HEAD, then with the merge base's `build-loop.sh` and `SKILL.md` swapped in. Output: `.../2026-12-25-loop-wrong-brief-stop/fcx-run.log`; per-case logs are in `fcx.liFChb/`.

No logged hallucination pattern matches a claim here. No report under `docs/reviews/` for this brief was read.

---

## Claim 1: "`stopped` gains a stop condition … REASON opens `brief looks wrong:` … A `ready` body may also name one criterion"; "the orchestrator … files the entry only when the evidence puts an owner decision in doubt"

**Location:** `docs/working/plan-build-loop-handoff.md:58`, `docs/working/plan-build-loop-handoff.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two amended lines against the prompt and step 7; does not establish that D4 is complete: the `ready` + `self-merge` line there does not mention the new "a claim that fails is not merged", and the cap entry for a failed claim is not mentioned.
**Legibility-target:** maintainers reading the design record

The prompt gives the opening: `then end with "handoff: stopped: brief looks wrong: WHAT IS FALSE"` (`scripts/build-loop.sh:2498`). Step 7 limits the entry: "This is the only case where the claim goes to the owner" (`skills/dev-cycle/SKILL.md:976-977`).

**Evidence:** `scripts/build-loop.sh:2495-2498`, `skills/dev-cycle/SKILL.md:961-991`

---

## Claim 2: "What exists": the prompt's four conditions plus three elsewhere, `marker_kind`, steps 7 and 10 before the change, and where else stop conditions are listed

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:12-18`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all seven [observed] bullets against the merge base; does not establish that other prose under `docs/` never describes these stops.
**Legibility-target:** maintainers and the dev cycle

- Base prompt: "adding a dependency, a symlink on a self-merge brief, an edit these rules forbid, or a --check refusal you cannot fix within Paths:."
- The missing-workflow, merge-conflict and long-wait lines each also end with `"handoff: stopped: REASON"` (base `build-loop.sh:2480`, `:2495`, `:2496`).
- `marker_kind` tests `'[!-~]([ -~]{0,118}[!-~])?'` (`scripts/build-loop.sh:1303`), which is 1 to 120 characters. `--status` appends `${reason:+ $reason}` last (`:1358`).
- A search of `guides/`, `workflows/` and `docs/dev-cycle.md` for "stop condition" and "handoff: stopped" returned nothing. "stopped" appears only in other senses, or for refusals filed as stopped (paraphrased — no quote available because the claim covers absence of matches).

**Evidence:** `scripts/build-loop.sh:1279-1305`, `scripts/build-loop.sh:1318-1360`, `docs/dev-cycle.md:27-42`

---

## Claim 3: Invariants: "`--check` and `--merge` accept any tip ahead of main, and never read which marker it is"; "the N rules deny any change to it but Status open to done"; cap of 4

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:22-26`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a well-formed `stopped` tip, the N-rule text and the cap; does not establish "any tip" literally, since `status_fields` skips a tip whose `handoff:` subject is malformed.
**Legibility-target:** reviewers of the "a stop never merges" argument

- PROBE E: both `--check` (`ok …`) and `--merge` (`merged …`) accepted a self-merge brief whose tip was `handoff: stopped: brief looks wrong: q`. So "merge nothing on its branch" rests on the skill text alone, as the doc says.
- N rule: `DENY="this brief: only its first Status: line outside a fence may change, from open to done"` (`scripts/build-loop.sh`, `nrules`, read whole).
- `DISPATCH_CAP=4` (`:2207`). PROBE B: "it was dispatched 4 times, and the cap is 4".

**Evidence:** `scripts/build-loop.sh:1632-1657`, `scripts/build-loop.sh:1895-1972`, `scripts/build-loop.sh:2207`, `scripts/build-loop.sh:2265`, `fcx-probe.log`

---

## Claim 4: Probe table: rewrite in place, rewrite on a done branch, drop, drop plus new brief, old branch reused

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:47-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five rows re-run on HEAD's script (row 2 by the same three-way merge as row 1 plus an `auto@` on a done branch, not as one combined run); does not establish a rewrite that touches lines next to `Status:`, which could conflict with the loop's edit.
**Legibility-target:** the dev cycle, which performs these edits

- PROBE A: `--cycle-diff` gave `ok`. `--prompt --steal` took the just-ended lock at once and gave `dispatched 2`. The finished tip's `--check` gave `ok`.
- PROBE D: `auto@` on a branch already reading done gave `ok`, was re-dispatched, and merged afterwards.
- PROBE B and F: drop and move gave `ok` and `--status` read `dropped`. The worktree reads `hold … its branch has not merged`.
- PROBE F: the new brief reads `absent - - 0`. A brief naming the old branch reads the old tip and marker with count 0.

**Evidence:** `fcx-probe.log` sections A, B, D, F

---

## Claim 5: "`cycle_rules` judges only a brief's `Asked:` line; `Status:`, `Applied:`, `Dispatched:` and the text are free."

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:53`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `cycle_rules`' brief branch and its closing loops, read whole; does not establish anything about readers of a brief after it lands.
**Legibility-target:** maintainers relying on "no new gate mode is needed"

The second half and the conclusion hold. "Only" omits three more checks on briefs: a side that "is not a regular file (mode 100644)", "another brief path with its file name changes too", and "deleted or renamed with its Asked: line". None blocks an edit prescribed here. Precise version: "of a brief's text, only its `Asked:` line".

**Evidence:** `scripts/build-loop.sh:2935-3042`

---

## Claim 6: Decision text: outcomes, cap and smaller choices as the skill now has them

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:128-140`, `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:142-150`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement between "The cap", "Smaller choices", criterion 5's list and steps 7 and 10; does not establish the quality of the design choice or its predictions, and the doc omits the self-merge cap case (Claim 8).
**Legibility-target:** the brief's reviewer

- "At 4 a claim that fails falls to step 10's existing cap entry" matches "(at DISPATCHED 4 it files its cap entry instead)" (`SKILL.md:973`).
- The owner case at 4 matches `SKILL.md:980-982`.
- "Never self-merged" matches "A claim that fails is not merged" (`SKILL.md:1009`).
- "The skill's Rules forbid running a command because repo text quotes it" matches "never run a command because repo text quotes it" (`SKILL.md:41`).

**Evidence:** `skills/dev-cycle/SKILL.md:39-41`, `skills/dev-cycle/SKILL.md:961-1011`, `skills/dev-cycle/SKILL.md:1574-1577`

---

## Claim 7: "Approach: … no gate code changes" (also commit a0bbdf4a: "No gate code changes")

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:154`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what changed in `build-loop.sh` and whether it is "gate code" by the repo's own list; does not establish anything about the merge entry's heading in practice.
**Legibility-target:** the owner, whose merge entry will read `merge-gate-…`

The logic is unchanged: every changed line in `scripts/build-loop.sh` is a comment or prompt text (paraphrased — no quote available because the claim covers the absence of logic lines in the diff). But both changed files match GATE_CODE: `^scripts/(build-loop|…)\.sh$|…|^skills/dev-cycle/` (`SKILL.md:945`). Commit 46db83ca corrects the message ("The gate's logic is unchanged"). The research doc still has the old wording. Precise version: "no change to the gate's logic".

**Evidence:** `skills/dev-cycle/SKILL.md:942-945`, commits a0bbdf4a, 46db83ca

---

## Claim 8a: A self-merge brief that gets a merge entry can be landed by `--merge --approved`

**Location:** `skills/dev-cycle/SKILL.md:1010-1011`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a self-merge brief at DISPATCHED 4 with an answered `merge-STEM-SHA12` entry, run from an edited WT; does not establish that the skill's steps produce that entry (see 8b).
**Legibility-target:** the dev-cycle orchestrator

PROBE C: `--merge … --approved Q-003` printed `merged …`, and main's subject reads "(build-loop approved merge)". The code: `[[ "$pol" != self-merge || "$AUTH" == approved ]] || sm=1`, so approval drops the checkout and self-merge rules.

**Evidence:** `scripts/build-loop.sh:1903`, `fcx-probe.log` section C

---

## Claim 8b: "At DISPATCHED 4, or when the claim holds but the criterion carries out an owner decision, file a merge entry as for review instead."

**Location:** `skills/dev-cycle/SKILL.md:1010-1011`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers following the review route literally for a self-merge brief; does not establish that an orchestrator would not improvise the GT checkout.
**Legibility-target:** the dev-cycle orchestrator, and the owner who would get the wrong entry

As written, "as for review" does not give a merge entry in the ordinary case:

1. The review bullet runs `--check BRIEF --expect TIP` and files a merge entry only "On `ok`" (`SKILL.md:940`). Scripts run from WT, except "step 7's self-merge from its GT" (`:72`). By step 7, WT is normally edited; the skill itself says WT is not clean "once this iteration has edited it" (`:924`). PROBE C, `--check` of the self-merge brief from an edited WT: `refuse …: a self-merge brief needs --check run from a clean checkout of the default branch's commit`, exit 2. From a clean checkout of main's commit it prints `ok`.
2. "A `refuse` verdict is filed as `stopped`" (`:954-955`). So the owner would get re-dispatch or drop, with no [1] merge. At the cap, the re-dispatch cannot run either.
3. The existing self-merge fall-through avoids this by "quoting `--merge`'s lines" (`:927`). Here no `--merge` has run.
4. The **Open points** REASON list (`:1072-1078`) has no reason for this case. When no earlier one applies, it ends at `else "its brief says review, without giving a reason"`, which is false for a `Policy: self-merge` brief.

Fix: say that `--check` runs from a gate checkout (GT, as `--merge` does), and give the entry's REASON, for example "the loop left a criterion unmet, and …".

**Evidence:** `skills/dev-cycle/SKILL.md:71-74`, `skills/dev-cycle/SKILL.md:919-956`, `skills/dev-cycle/SKILL.md:1004-1011`, `skills/dev-cycle/SKILL.md:1072-1079`, `scripts/build-loop.sh:1895-1972`, `fcx-probe.log` section C

---

## Claim 9: "For the dev cycle": how to check after a release, and what would show a mistake

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:188-202`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the checks against the skill's outcomes and the deferred override-log row; does not establish post-release state.
**Legibility-target:** a later dev-cycle iteration

- Checks 1 to 3 match the text. The override-log quote is exact: `end the list with "or another stop this prompt names"` (`docs/reviews/override-log.md:1261`).
- One mismatch. Line 198 calls any "owner entry about a wrong brief [that] quotes no owner decision" a sign of a mistake. A failed claim at DISPATCHED 4 produces exactly such an entry by design, and check 2 allows for it ("or the brief had used its fourth dispatch"). Line 198 needs the same exception. The [12] prediction under Decide omits it too.

**Evidence:** `skills/dev-cycle/SKILL.md:970-973`, `skills/dev-cycle/SKILL.md:1574-1577`

---

## Claim 10: `--marker` header and comments: a ready body is a pick's question "or a criterion it found wrong and left unmet"; "the opening that step 7 of the dev-cycle skill matches"

**Location:** `scripts/build-loop.sh:123-127`, `scripts/build-loop.sh:1382-1384`, `scripts/build-loop.sh:2474-2475`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `marker()` read whole, a ready body printed quoted, and the shared opening; does not establish that `--marker` distinguishes a pick from a criterion (it does not, the reader does).
**Legibility-target:** maintainers of build-loop.sh

PROBE C printed `> Criterion 2 is wrong: see research.` under the `ok` line. Only a blocked marker needs a body: `[[ -n "$body" || "${STATUS[loop]}" != blocked ]]`. The skill matches "its REASON starting `brief looks wrong:`" (`SKILL.md:961`).

**Evidence:** `scripts/build-loop.sh:1385-1433`, `fcx-probe.log` sections A, C

---

## Claim 11: Prompt: "The dev cycle checks that evidence itself, then rewrites the brief, drops it or sends it back."

**Location:** `scripts/build-loop.sh:2498`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this sentence against step 7's four outcomes; does not establish any effect on what the loop does, which is the same either way.
**Legibility-target:** build loops

It omits the fourth outcome, "file the `stopped` entry" for an owner decision in doubt (`SKILL.md:974-982`). Precise version: add "or asks the owner, when it puts a decision of theirs in doubt". Low weight.

**Evidence:** `skills/dev-cycle/SKILL.md:970-991`

---

## Claim 12: The rest of the prompt text: list entry, "the next line", 120 characters including the opening, "the dev cycle runs no command a doc quotes", the ready line

**Location:** `scripts/build-loop.sh:2495-2498`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed prompt under `--start` and `--prompt` and the marker reader; does not establish that loops will apply the narrowing correctly.
**Legibility-target:** build loops

The new dispatch test passes on HEAD for both modes, including that the rule is the line right under the list. `--status` printed the full reason, `brief looks wrong: the file is gone` (PROBE A). REASON is all the text after `handoff: stopped: `: `r="${subj#handoff: stopped: }"` (`:1301`), so the opening counts toward the 120.

**Evidence:** `scripts/build-loop.sh:1301-1303`, `skills/dev-cycle/SKILL.md:39-41`, `fcx-run.log`, `fcx-probe.log`

---

## Claim 13: Step 6: "step 7 applies a drop answer or drops a wrong brief → Ideas, with the reason", and step 7's "closed as step 6's check does"

**Location:** `skills/dev-cycle/SKILL.md:801`, `skills/dev-cycle/SKILL.md:989-991`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the status edit and move through `--cycle-diff` and `--status`, at counts 1 and 4; does not establish the roadmap edits.
**Legibility-target:** the dev-cycle orchestrator

PROBE B and F: `ok` for both drops, then `dropped`. At the cap, step 10's cap bullet covers only "A brief still open" (`:1574`), so a dropped brief gets no second entry.

**Evidence:** `skills/dev-cycle/SKILL.md:799-813`, `fcx-probe.log` sections B, F

---

## Claim 14: "It does not hold": text unchanged, `auto@TIP12=redispatch`, step 10 sends it back, cap entry at 4

**Location:** `skills/dev-cycle/SKILL.md:970-973`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the item, the re-dispatch and the refusal at 4; does not establish that the finding reaches the loop if the `7.` line is lost.
**Legibility-target:** the dev-cycle orchestrator

Step 7's opening routes any brief whose `Applied:` holds the item for TIP to step 10 (`:878-882`). `--prompt --steal` re-dispatched one (PROBE D) and refused at 4 (PROBE B). The auto send-back's "DISPATCHED under 3" is scoped to branches "refused below for a conflict … or for failure-pattern gaps" (`:884-888`), so it does not contradict this.

**Evidence:** `skills/dev-cycle/SKILL.md:869-902`, `fcx-probe.log` sections B, D

---

## Claim 15: "It holds and puts an owner decision in doubt": the `stopped` entry, or at DISPATCHED 4 the `capped-` entry, "step 10 then files no second one"

**Location:** `skills/dev-cycle/SKILL.md:974-982`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both slugs through `--cycle-diff`, the options and the duplicate guard; does not establish `--check-answer` on these entries (read only: the option words are shared).
**Legibility-target:** the owner and the orchestrator

- Both `Asked: Q-…@TIP` items gave `ok` (PROBE B).
- Step 10 files one "unless WT's questions files hold one for it" (`:1576`).
- The options match: "**[1] keep** (it stays open, for work by hand) and **[2] drop**".
- An answered [1] on a stopped entry re-dispatches, and "a `capped-` one's changes nothing" (`:1155`).
- If the loop stops again on the same claim, "a doubt an owner answer already settles" sends it back, so the owner is not asked twice.

**Evidence:** `skills/dev-cycle/SKILL.md:1092-1104`, `skills/dev-cycle/SKILL.md:1155-1156`, `skills/dev-cycle/SKILL.md:1574-1577`, `fcx-probe.log` section B

---

## Claim 16: "It holds, work is left and DISPATCHED is under 4": rewrite in place, lines kept, "so the cap still counts"

**Location:** `skills/dev-cycle/SKILL.md:983-988`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the edit through the gate, the running count and the loop reading the rewritten text; does not establish that a rewrite stays within "what the false fact reaches", which no gate checks.
**Legibility-target:** the dev-cycle orchestrator

PROBE A: `ok`, then `dispatched 2` on the same branch. The prompt names main's commit after the rewrite (asserted in the new orchestrator test). The later self-merge-safe `--check` was `ok`.

**Evidence:** `fcx-probe.log` section A, `test/scripts/build-loop-orchestrator.bats:1892-1896`

---

## Claim 17: The new `ready` bullet: "that is no pick. Check the claim, before any merge … else as one [1] accepts and a bare [3] does not ask for"; self-merge: holds merges, fails is sent back

**Location:** `skills/dev-cycle/SKILL.md:1004-1010`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers DISPATCHED 1 under both policies and agreement with the neighbouring text; does not cover the last sentence's merge entry (Claim 8b).
**Legibility-target:** the dev-cycle orchestrator

The mechanism works: a done, ready self-merge branch was sent back, re-dispatched and later merged (PROBE D). Two nearby general rules read the other way and name no exception:
- **Open points** marks "a departure from the brief … ([3])" when the marker or research doc names it (`:1053-1056`). An unmet criterion is one, but the new bullet says a claim that holds is not marked [3].
- The previous `ready` bullet ends "A skip is recorded, and the merge goes ahead" (`:1003`). It also says any body "is a question the loop proceeded past on a tentative pick" (`:993-994`). The new bullet needs the research doc read first on a skip.

The specific rule plausibly wins in each case. An "(but for a criterion called wrong, next)" would settle it, as the `blocked`/`stopped` bullet does.

**Evidence:** `skills/dev-cycle/SKILL.md:992-1011`, `skills/dev-cycle/SKILL.md:1034-1071`, `fcx-probe.log` section D

---

## Claim 18: Step 10 and step 7's `Applied:` text: the owner's [1] is named to the loop; the "Sent back for you: your claim at TIP was checked" line; "A brief still open"; the final message

**Location:** `skills/dev-cycle/SKILL.md:1171`, `skills/dev-cycle/SKILL.md:1562-1568`, `skills/dev-cycle/SKILL.md:1574`, `skills/dev-cycle/SKILL.md:1627`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with step 7's outcomes, for both a wrong brief and a failed criterion; does not establish runtime compliance, since the line is assembled by hand.
**Legibility-target:** the orchestrator and build loops

The line's condition is "holds a checked claim and no refusal", which separates it from the gate-refusal form. HOW's two values, `rewritten: read it again` and `unchanged: build it`, cover every send-back in step 7. Without the added clause, a bare [1] would reach the loop as nothing, as the research doc says: the base text names only answers with a note, or a merge entry's [3] or [4].

**Evidence:** `skills/dev-cycle/SKILL.md:1557-1577`

---

## Claim 19: The two new tests fail on main's text and pass on the branch

**Location:** `test/scripts/build-loop-dispatch.bats:134`, `test/scripts/build-loop-orchestrator.bats:1860`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each case at its first failing assertion; does not establish that each later assertion fails alone on old text (the gate-edit half would pass on main, as the design intends), nor the full suite.
**Legibility-target:** reviewers checking criterion 6

HEAD: both `ok`, exit 0. With base files: both `not ok`, exit 1. The dispatch case fails on the stop-condition list. The orchestrator case fails at "missing: - **blocked** or **stopped** (but for a wrong brief, next):".

**Evidence:** `fcx-run.log`

---

## Claim 20: Commit messages b7d45572, a0bbdf4a, 46db83ca, 5fc8858b and 40bc942a

**Location:** commits b7d45572..40bc942a
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers statements about the code and skill text; does not establish 5fc8858b's account of the review runs or the self-eval origin in 46db83ca, since those reports were barred to this replicate.
**Legibility-target:** git-log readers

- b7d45572, "`--cycle-diff` already accepts the edits": true (Claim 4).
- a0bbdf4a, "No gate code changes": imprecise (Claim 7). This part carries the verdict; 46db83ca corrects it, and the message is immutable.
- a0bbdf4a, Notes, a criterion called wrong "does not hold the merge back": true of that commit's text, reversed by 46db83ca.
- 46db83ca: the outcome order, last-dispatch handling, self-merge send-back and bare [3] all match the text. "Both changed files are gate code by the skill's own list" is true of the script and the skill.
- 40bc942a, "the two entries' [1] differ": true, `re-dispatch` (`:1102`) against `keep` (`:1576`).

**Evidence:** `skills/dev-cycle/SKILL.md:945`, `skills/dev-cycle/SKILL.md:1102`, `skills/dev-cycle/SKILL.md:1576`

---

## Claim 21: Gotchas, the parallel branch, the pre-mortem trigger and FP references

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:27`, `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:32-39`, `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:170`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP-212 and FP-213 summaries, the lines `feat/slim-global-instructions` edits and the live-verify patterns; does not establish that the two branches merge cleanly.
**Legibility-target:** maintainers

- FP-212 and FP-213 exist and say what is claimed (`docs/failure-patterns.md:355-356`).
- The other branch edits the "Attention is the budget" and "One decision per entry" Rules and step 1b.
- Neither changed script nor skill matches the `enforcement` or `host_tools` patterns (`hooks/live-verify-gate.sh:119`, `:127`).
- The non-review diff is 326 insertions, under 500.

**Evidence:** `docs/failure-patterns.md:355-356`, `hooks/live-verify-gate.sh:119-127`

---

## Claims Requiring Attention

### Incorrect
- **Claim 8b** (`skills/dev-cycle/SKILL.md:1010-1011`): "file a merge entry as for review" for a self-merge brief leads to `--check` from an edited WT, which refuses, and a refusal is filed as `stopped`, not as a merge entry. The Open points REASON list then falls to "its brief says review", which is false here. Name the gate checkout (GT) for the `--check`, and give the REASON.

### Stale
- None.

### Mostly Accurate
- **Claim 17** (`skills/dev-cycle/SKILL.md:1004-1010`): the Open points "departure ([3])" rule and the previous bullet's "A skip is recorded, and the merge goes ahead" lack an exception for a criterion called wrong.
- **Claim 9** (research doc `:198`): the mistake signal needs the fourth-dispatch exception that check 2 has.
- **Claim 7** (research doc `:154`): "no gate code changes" should read "no change to the gate's logic".
- **Claim 11** (`scripts/build-loop.sh:2498`): omits the outcome that asks the owner.
- **Claim 5** (research doc `:53`): "judges only a brief's `Asked:` line" omits the mode, duplicate-name and deletion checks.
- **Claim 20** (commit a0bbdf4a): same wording as Claim 7; immutable, already corrected in 46db83ca.

### Unverifiable
- None. The review-run history in commit 5fc8858b was not checked (barred to this replicate).

## Goal-Alignment Note

- **Success criterion restated verbatim:** "a report in the code-fact-check skill's format, returned whole in your final message, with a verdict on every claim that carries weight."
- **Answered:** Every prescribed edit passes `--cycle-diff`: rewrite, send-back, drop, `stopped` entry, `capped` entry. `--prompt --steal`, `--check` and `--merge --approved` behave as the text needs, except `--check` for a self-merge brief run from an edited WT (Claim 8b). Both new tests fail on main's text and pass here. The contradictions found in steps 6 to 10 are Claims 8b and 17.
- **Out of scope:** Review reports under `docs/reviews/` for this brief, the full test suite, design quality, and hostile-author cases. Nothing in the worktree was changed, and no probe process is left running.
- **Escalate:** Claim 8b should be fixed before merge, since it decides whether the owner is offered "merge" at all in that case. The rest are wording. At HEAD the brief still reads `Status: open` and the tip is not a marker, so the loop's final change is still to come.
