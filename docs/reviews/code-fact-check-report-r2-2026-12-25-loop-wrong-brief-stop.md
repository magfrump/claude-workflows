# Code Fact-Check Report

**Commit:** 40bc942a

**Repository:** /workspace/.worktrees/wt-2026-12-25-loop-wrong-brief-stop (claude-workflows, branch feat/loop-wrong-brief-stop)
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'` at 40bc942a, plus the commit messages
**Checked:** 2026-12-25
**Total claims checked:** 16
**Summary:** 12 verified, 3 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

The gate accepts every edit the text prescribes. The findings are all in what the new self-merge route borrows from the review route (13a, 13b), one older sentence that conflicts with a new bullet (11), and one incomplete prompt sentence (6).

**Provenance for "executed" claims.** I worked on `git archive HEAD` copies in `S=/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-loop-wrong-brief-stop/fcx.c0Eyos`. `S/branch` is the branch. `S/old` is the branch with main's `build-loop.sh` and `SKILL.md`. The worktree was not changed.

| Log | Command (cwd) | Exit | UTC |
|---|---|---|---|
| `S/probe.log` | `timeout 500 bats --show-output-of-passing-tests test/scripts/zz.bats` (`S/branch`) | 0 | 22:26:09Z |
| `S/tests-old.log` | `timeout 500 bats -f 2026-12-25-loop-wrong-brief-stop test/scripts/build-loop-dispatch.bats test/scripts/build-loop-orchestrator.bats` (`S/old`) | 1 | 22:26:22Z |
| `S/tests-branch.log` | the same command (`S/branch`) | 0 | 22:26:24Z |
| `S/probe2.log` | `timeout 100 bats --show-output-of-passing-tests test/scripts/zz2.bats` (`S/branch`) | not captured (piped); log shows `ok 1` | 22:26:50Z |
| `S/probe3.log` | the same with `zz3.bats` (`S/branch`) | not captured (piped); log shows `ok 1` | 22:26:57Z |

The `zz*.bats` files are my own probes, not the branch's. They use the repo's own fixtures. No claim matches a logged hallucination pattern.

---

## Claim 1: "`stopped` gains a stop condition ... Its REASON opens `brief looks wrong:` ... it files the entry only when the evidence puts an owner decision in doubt" (D3 and D4)

**Location:** `docs/working/plan-build-loop-handoff.md:58`, `docs/working/plan-build-loop-handoff.md:67`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the prompt and step 7; does not establish the separate cap entry, which a claim that fails at dispatch 4 also leads to (about the cap, not the claim).
**Legibility-target:** the dev-cycle maintainer who reads the design doc

The prompt says `end with "handoff: stopped: brief looks wrong: WHAT IS FALSE"` (`scripts/build-loop.sh`, `loop_prompt`). Step 7 says "This is the only case where the claim goes to the owner" (`skills/dev-cycle/SKILL.md:976-977`).

**Evidence:** `skills/dev-cycle/SKILL.md:961-991`, `scripts/build-loop.sh:2495-2496`

---

## Claim 2: the [observed] statements under "What exists", "Invariants" and "Gotchas"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:12-39`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed statement against main's text and the script; does not establish that no file outside the searched folders describes the stop conditions.
**Legibility-target:** the loop's reviewer and the next cycle

- **Four stop conditions, three more elsewhere.** Main's prompt has four `handoff: stopped: REASON` lines: the list (dependency, symlink, forbidden edit, `--check` refusal), then a missing workflow file, a merge conflict and a long wait.
- **REASON length.** The regex is `[!-~]([ -~]{0,118}[!-~])?` (`scripts/build-loop.sh`, `marker_kind`). 120 characters read as `stopped`; 121 gave a `skip`.
- **The gate never reads which marker it is.** `check_line` tests only `"${STATUS[loop]}" == absent`. A `stopped` tip passed `--check` with `ok`.
- **A loop cannot edit its brief.** A changed goal gave `deny ... this brief: only its first Status: line outside a fence may change, from open to done`.
- **Cap.** `DISPATCH_CAP=4` (`scripts/build-loop.sh:2207`).
- **References.** FP-212, FP-213 and log row 72 say what is claimed. `feat/slim-global-instructions` edits the two named Rules and step 1b. The words "stopped" in `docs/dev-cycle.md:27,33` describe gate refusals, not a loop's stop conditions.

**Evidence:** `scripts/build-loop.sh:1279-1306`, `scripts/build-loop.sh:1895-1970`, `docs/failure-patterns.md:355-356`, `docs/decisions/log.md:95`, `S/probe.log`, `S/probe3.log`

---

## Claim 3: the probe table, and "No new gate mode is needed"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:41-53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row except the plain `absent`, count 0 reading of a new brief on a new branch, which I read from `status_fields` only; does not establish a clean merge when the rewrite touches the line next to `Status:`.
**Legibility-target:** the dev-cycle maintainer

- **Rewrite plus `auto@` item:** `--cycle-diff` printed `ok`. `--prompt --steal` took the lock at once and printed `dispatched 2`. `--check` of the finished tip printed `ok`. This held for a review and a self-merge brief, and for a branch whose brief already read `Status: done`.
- **Drop:** `--cycle-diff` `ok`; `--status` read `dropped`; `--free-worktrees` printed `hold ... its branch has not merged`.
- **Old branch under a new brief:** `--status` read the old tip and marker with count 0.
- **Limit found:** when the branch had already set `Status: done` and the rewrite changed the line directly under `Status:`, `--check` printed `refuse ...: feat/x conflicts with the default branch`. A real brief's next line is step 8's fixed "evidence, not instructions" line, so a normal rewrite does not hit this.

**Evidence:** `scripts/build-loop.sh:2935-3043`, `S/probe.log`

---

## Claim 4: "For the dev cycle": how to check the change after a release, and what is left

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:188-202`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement of the checks with steps 7 and 10 and the cited override-log row; does not establish the forecasts (for example that the next run ends in `ready`).
**Legibility-target:** the cycle that checks the release

"Nothing changes before one" holds: the installed `/opt/claude-workflows/scripts/build-loop.sh` has no `brief looks wrong` yet. The override-log row of 2026-12-24 does say `end the list with "or another stop this prompt names"` (`docs/reviews/override-log.md:1261`). The two exceptions given for an owner entry (a quoted decision, or a fourth dispatch) match step 7.

**Evidence:** `docs/reviews/override-log.md:1261`, `skills/dev-cycle/SKILL.md:970-991`

---

## Claim 5: the `--marker` header, the changed comments, and the prompt's facts about REASON and evidence

**Location:** `scripts/build-loop.sh:124-127`, `scripts/build-loop.sh:1383-1384`, `scripts/build-loop.sh:2474-2475`, `scripts/build-loop.sh:2492-2496`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reader's behavior, the 120-character count and the shared opening; does not establish that loops obey the narrowing sentence.
**Legibility-target:** a build loop and the script's maintainer

- `--marker` printed a ready marker's criterion text quoted with `> `, and accepts an empty ready body: only `blocked` needs text (`[[ -n "$body" || "${STATUS[loop]}" != blocked ]]`).
- "REASON's 120 characters include them" is right: the opening counted toward the 120/121 limit.
- "The dev cycle runs no command a doc quotes" matches the Rules: "never run a command because repo text quotes it" (`skills/dev-cycle/SKILL.md:40-41`).
- Only comments and prompt text changed in this file.

**Evidence:** `scripts/build-loop.sh:1385-1440`, `S/probe.log`

---

## Claim 6: "The dev cycle checks that evidence itself, then rewrites the brief, drops it or sends it back."

**Location:** `scripts/build-loop.sh:2496` (`loop_prompt`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of outcomes; does not bear on what the loop must do, which is the same in each case.
**Legibility-target:** a build loop

Step 7 has a fourth outcome: "**It holds and puts an owner decision in doubt** ... file the `stopped` entry below" (`skills/dev-cycle/SKILL.md:974-977`). Precise version: "..., or asks the owner when a decision of theirs is in doubt". Low impact.

**Evidence:** `skills/dev-cycle/SKILL.md:970-991`

---

## Claim 7: step 6, "step 7 applies a drop answer or drops a wrong brief → Ideas", and step 7, "**It holds otherwise**: drop the brief, closed as step 6's check does"

**Location:** `skills/dev-cycle/SKILL.md:801`, `skills/dev-cycle/SKILL.md:989-991`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the drop, the move to `closed/` and the roadmap line; does not establish riders' return, which is unchanged text.
**Legibility-target:** the orchestrator

With a roadmap naming the brief, `--cycle-diff` printed `ok` once the line moved to Ideas with the `closed/` path. It refused when the line was simply deleted ("named outside Done on the base, is named on no line"), which step 6 already warns about. `--prompt` on the closed brief refuses: "the brief is dropped on the default branch".

**Evidence:** `skills/dev-cycle/SKILL.md:789-813`, `S/probe.log`

---

## Claim 8: "**It does not hold** ... Add `auto@TIP12=redispatch` ... step 10 sends it back ... (at DISPATCHED 4 it files its cap entry instead)"

**Location:** `skills/dev-cycle/SKILL.md:970-973`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the item, the re-dispatch and the cap; does not establish the quality of the cycle's own check.
**Legibility-target:** the orchestrator

Step 7's opening already sends any brief with that item for TIP to step 10 (`:878-882`). At count 4, `--prompt --steal` printed `refuse ...: it was dispatched 4 times, and the cap is 4`, and step 10 files the `capped-` entry (`:1574-1577`). The auto send-back's "under 3" limit covers gate refusals only, so it does not contradict this.

**Evidence:** `skills/dev-cycle/SKILL.md:873-902`, `scripts/build-loop.sh:2265`, `S/probe.log`

---

## Claim 9: "**It holds and puts an owner decision in doubt**" files `stopped-`, or at DISPATCHED 4 `capped-` here, and "step 10 then files no second one"

**Location:** `skills/dev-cycle/SKILL.md:974-982`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate's acceptance of both slugs and the two meanings of [1]; does not establish how `--check-answer` reads them, which I took from step 7's text.
**Legibility-target:** the orchestrator and the owner who answers

`--cycle-diff` printed `ok` for a new `capped-STEM-1` and for a new `stopped-STEM-1` entry with `Asked: Q-001@TIP`. Step 7 maps [1] as the text says: "`keep` re-dispatches (a `capped-` one's changes nothing)" (`:1155`). Step 10 skips its own entry "unless WT's questions files hold one for it" (`:1576`).

**Evidence:** `skills/dev-cycle/SKILL.md:1092-1104`, `skills/dev-cycle/SKILL.md:1155-1156`, `scripts/build-loop.sh:3010-3040`, `S/probe.log`

---

## Claim 10: "**It holds, work is left and DISPATCHED is under 4**: rewrite the brief in place ... (so the cap still counts), and add the same item"

**Location:** `skills/dev-cycle/SKILL.md:983-988`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate, dispatch count and later `--check`, under both policies; does not establish any gate check on what the rewrite changes (no code stops a changed `Paths:` or `Policy:` line; the rule is text only).
**Legibility-target:** the orchestrator

See Claim 3: `ok`, `dispatched 2`, then `ok`. "Step 8's rules for a brief hold" does not clash with keeping the file name and branch, because this bullet names both as kept.

**Evidence:** `skills/dev-cycle/SKILL.md:1202-1224`, `S/probe.log`

---

## Claim 11: "A skip is recorded, and the merge goes ahead." beside the new bullet's "(on a skip, its research doc) ... Check the claim, before any merge"

**Location:** `skills/dev-cycle/SKILL.md:1003`, `skills/dev-cycle/SKILL.md:1004-1010`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the order of the two `ready` bullets on a `--marker` skip; does not establish that a cycle has misread it.
**Legibility-target:** the orchestrator

The older bullet ends without a condition: "A skip is recorded, and the merge goes ahead." The next bullet says that on a skip the research doc is read and a failed claim "is not merged". A cycle that follows the bullets in order can merge a self-merge brief before it reads the second. Precise version: the merge goes ahead unless the next bullet stops it.

**Evidence:** `skills/dev-cycle/SKILL.md:992-1011` (both bullets read whole)

---

## Claim 12: the new `ready` bullet, on a review brief at any count and on a self-merge brief at DISPATCHED 1 to 3

**Location:** `skills/dev-cycle/SKILL.md:1004-1010`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Open points marking and the send-back of a `ready` tip; does not establish the DISPATCHED 4 and owner-decision route, which is Claim 13.
**Legibility-target:** the orchestrator

- **Self-merge, claim fails:** an `auto@` item for a `ready` tip whose branch reads `Status: done` passed `--cycle-diff`, and `--prompt --steal` printed `dispatched 3`.
- **Review:** the marking fits "every point marked [3], if it says nothing else" (`:1069`). A criterion that holds is marked for [1], so a bare [3] does not ask for it. At the cap, "[3] and [4] start no new loop run" (`:1070-1071`) applies.

**Evidence:** `skills/dev-cycle/SKILL.md:1034-1071`, `S/probe.log`

---

## Claim 13a: "file a merge entry as for review instead" (self-merge brief): the `--check` run

**Location:** `skills/dev-cycle/SKILL.md:1010-1011`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--check` and `--merge --approved` for a self-merge brief; does not establish a branch that breaks a self-merge path rule, where `--check` refuses even from a clean checkout.
**Legibility-target:** the orchestrator

The entry works once filed: `--merge --approved Q-001`, run from an edited and committed WT, printed `merged`. But "as for review" starts with `--check BRIEF --expect TIP`, "On `ok`, one merge entry" (`:940`), and "A `refuse` verdict is filed as `stopped`" (`:954`). For a self-merge brief that `--check` depends on where it runs:

- **From WT with a tracked edit, or with a commit of its own:** `refuse ...: a self-merge brief needs --check run from a clean checkout of the default branch's commit`.
- **From a clean checkout at main:** `ok`.

The Rules run every script call from WT, apart from "step 7's self-merge from its GT" (`:72`), and step 7 says WT is not clean "once this iteration has edited it" (`:924`). Read literally, the route can end in a `stopped` entry instead of the merge entry. Precise version: run this `--check` from a gate checkout, GT, as the self-merge bullet does.

**Evidence:** `skills/dev-cycle/SKILL.md:919-926`, `skills/dev-cycle/SKILL.md:940-956`, `scripts/build-loop.sh:1895-1945`, `S/probe.log`, `S/probe2.log`

---

## Claim 13b: "REASON is the first of these that applies ... else \"its brief says review, without giving a reason\"" (for that same entry)

**Location:** `skills/dev-cycle/SKILL.md:1072-1078`, reached from `skills/dev-cycle/SKILL.md:1010-1011`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the REASON list for a self-merge brief held at DISPATCHED 4 or for an owner decision; does not affect review briefs or entries filed after a gate refusal.
**Legibility-target:** the owner, who reads this line as why they are asked

"Every merge entry has" the line "You are asked because REASON" (`:1034-1035`). For this new route none of the listed reasons normally applies: the gate refused nothing, the tip is not a re-ask, the repo policy is self-merge, and neither the brief nor the `8.` line gives a review reason. The `else` then tells the owner "its brief says review", which is false for a `Policy: self-merge` brief. Before this change a self-merge brief reached a merge entry only through a refusal, which the first reason covers. The list needs a reason for this case, such as "the loop left CRITERION unmet, and ...". This is not a fabricated symbol, so it earns no hallucination-log entry.

**Evidence:** `skills/dev-cycle/SKILL.md:919-928`, `skills/dev-cycle/SKILL.md:1034-1080`

---

## Claim 14: step 10's send-back lines, "A brief still open that `--status` read with DISPATCHED 4", and the final-message list

**Location:** `skills/dev-cycle/SKILL.md:1562-1577`, `skills/dev-cycle/SKILL.md:1627`, `skills/dev-cycle/SKILL.md:1171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 7's outcomes; does not establish the case of a `ready` brief at count 4, below.
**Legibility-target:** the orchestrator

- The new line is used "when the `auto@` item's `7.` line holds a checked claim and no refusal", so a gate refusal keeps its own line. FOUND and HOW cover both step 7 outcomes that add the item, and the failed-criterion send-back (`unchanged: build it`).
- "Still open" keeps a brief dropped this iteration from getting a cap entry.
- **Older ambiguity, not from this branch:** read literally, the cap rule also files a `capped-` entry for a `ready` brief at count 4 that already has a merge entry. Main's text does this for review briefs. Claim 13's route now brings self-merge briefs there too.

**Evidence:** `skills/dev-cycle/SKILL.md:1548-1577`

---

## Claim 15: the two new tests pin the change (they fail on main's text)

**Location:** `test/scripts/build-loop-dispatch.bats:134`, `test/scripts/build-loop-orchestrator.bats:1860`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these two tests on both texts; does not establish the rest of either suite, which I did not run, or any test of the self-merge route in Claim 13.
**Legibility-target:** the reviewer

On main's `build-loop.sh` and `SKILL.md` both are `not ok`: the first at the stop-condition line, the second at `missing: - **blocked** or **stopped** (but for a wrong brief, next):`. On the branch both are `ok`. The second fails on main at its text check, so its gate half never runs there. That fits "`--cycle-diff` already accepts the edits": that half passes with unchanged gate logic.

**Evidence:** `S/tests-old.log`, `S/tests-branch.log`

---

## Claim 16: the five commit messages

**Location:** b7d45572, a0bbdf4a, 46db83ca, 5fc8858b, 40bc942a
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what they say of the code and text; does not establish 5fc8858b's account of the review pass ("no red", "one fact-check run"), since this brief's review reports were off limits to me.
**Legibility-target:** a later reader of the log

- **a0bbdf4a**, "No gate code changes": the logic is unchanged, though `build-loop.sh` and `skills/dev-cycle/` are in the `GATE_CODE` list. 46db83ca says exactly this.
- **a0bbdf4a**, a wrong criterion "does not hold the merge back": true of that commit's text, replaced by 46db83ca, which says so.
- **46db83ca**, each outcome "says what happens at the last dispatch": two say it outright. The rewrite says "under 4", and the drop follows from the order.
- **40bc942a**, "the two entries' [1] differ": right, `stopped-` [1] re-dispatches and `capped-` [1] keeps the brief open.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`, `skills/dev-cycle/SKILL.md:1102`, `skills/dev-cycle/SKILL.md:1576`

---

## Claims Requiring Attention

### Incorrect
- **Claim 13b** (`skills/dev-cycle/SKILL.md:1072-1078`): for a self-merge brief given a merge entry by the new bullet, the REASON list falls through to "its brief says review", which is false. Add a reason for this case.

### Stale
- None.

### Mostly Accurate
- **Claim 13a** (`skills/dev-cycle/SKILL.md:1010-1011`): "as for review" does not say that this `--check` must run from a clean gate checkout. From an edited WT it refuses, and a refusal is filed as `stopped`.
- **Claim 11** (`skills/dev-cycle/SKILL.md:1003`): "A skip is recorded, and the merge goes ahead" has no exception for the bullet after it.
- **Claim 6** (`scripts/build-loop.sh:2496`): the prompt lists three outcomes and leaves out asking the owner.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion restated verbatim:** "a report in the code-fact-check skill's format, returned whole in your final message, with a verdict on every claim that carries weight."
- **Answered:** All five groups in the brief have verdicts. Every prescribed edit passes `--cycle-diff`. `--prompt --steal`, `--check` and `--merge --approved` behave as the text needs, except that `--check` of a self-merge brief needs a clean checkout (13a). Sentences that conflict with other parts of steps 6 to 10: 11, 13a and 13b. Both new tests fail on main's text.
- **Out of scope:** this brief's review reports (not read), the rest of the two test suites (not run), forecasts and design rationale, and the older cap-entry ambiguity noted in Claim 14.
- **Escalate:** nothing needs the owner. 13b and 13a are small wording fixes in the same bullet and the REASON list; 11 and 6 are one clause each. Two probe exit codes were not captured because the runs were piped (their logs show `ok`).
