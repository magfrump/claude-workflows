# Code Fact-Check Report

**Repository:** /workspace (claude-workflows), worktree `/workspace/.worktrees/wt-loop-spend-approval`
**Scope:** whole branch diff `main...HEAD` of feat/loop-spend-approval, its commit message, and unchanged text the diff could contradict
**Checked:** 2026-12-28
**Commit:** 391df3ad
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 30
**Summary:** 24 verified, 4 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

Sub-claims count as claims. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`, and none qualifies for it. Captured outputs are in the session scratchpad, not `docs/reviews/execution-logs/`, because this run may write only this report; they do not outlive the session.

---

## Claim 1: "No build loop starts before the owner's go on its brief, one loop runs at a time, loops run on `opus`, each loop's spend is logged, and a brainstorm runs only when the owner asks"

**Location:** `docs/decisions/log.md:122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the skill text and settings line say each of the five things; does not establish that a session follows the text, nor that any script enforces the go (claim 11).
**Legibility-target:** for-orchestrator-synthesis

Each part has its text: `- absent: `--start BRIEF`, only when, on the default branch, the brief's `Applied:` line holds its` (`skills/dev-cycle/SKILL.md:1584`, sentence continues to :1587, read), `Build-loop slots: 1` (`docs/dev-cycle.md:9`), `` `model: opus` whatever this session runs on `` (`skills/dev-cycle/SKILL.md:1595`), `**Spend.** For each build loop whose task notification this session read` (`skills/dev-cycle/SKILL.md:886`), and `it runs only when the user asks, in session or in an answers file` (`skills/dev-cycle/SKILL.md:746`).

**Evidence:** `skills/dev-cycle/SKILL.md:746`, `skills/dev-cycle/SKILL.md:886-890`, `skills/dev-cycle/SKILL.md:1584-1595`, `docs/dev-cycle.md:9`

---

## Claim 2a: "The proposal's third option, hold, is left out"

**Location:** `docs/decisions/log.md:122`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ordinal only; the option's omission is correct.
**Legibility-target:** for-author

The proposal numbers hold second: `**[2] hold** (it stays open and waiting) and **[3] drop**` (`git show 6d147331`, step 8 hunk). Its third option is drop. The same table cell later writes "the proposal's `[2] hold`", so the row disagrees with itself. Precise version: "the proposal's hold option, `[2]`, is left out".

**Evidence:** `docs/decisions/log.md:122`, commit 6d147331

---

## Claim 2b: "`--check-answer` reads `[2]` as drop"

**Location:** `docs/decisions/log.md:122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `[1]`, `[2]`, `[3]`, `go`, `hold`, `keep`, `drop` and options followed by text; does not cover range lines.
**Legibility-target:** for-orchestrator-synthesis

`if (substr(s, 1, 3) == "[2]") return "drop"` (`scripts/lib/dev-cycle-read.sh:1173`; excerpt ends inside option(), which continues to :1183, read). Probe E printed `'[2] hold' -> drop`, `'[1]' -> keep`, `'[3]' -> done`, `'go' -> unrecognized`, `'[1] go, but smaller' -> keep`. Executed: `timeout 300 bats test/scripts/probe.bats` in a `git archive HEAD` copy under a `mktemp -d` directory (removed after), exit 0, 2026-12-29T00:13Z; output `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/probe.txt`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1168-1184`, `scripts/lib/dev-cycle-read.sh:1575-1702`, `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/probe.txt`

---

## Claim 2c: "so the proposal's `[2] hold` would have closed the brief"

**Location:** `docs/decisions/log.md:122`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the proposal's own text plus the reader would do; the counterfactual cannot be run.
**Legibility-target:** for-author

The reader never closes a brief; the session does, on a rule such as `` `drop` closes the brief as step 6's check does `` (`skills/dev-cycle/SKILL.md:1178`), which this branch adds for approve entries. The proposal's diff adds no approve rule to step 7 and does not add approve entries to the IDs step 7 reads, and its step 10 says of `[2] hold` "it is not started" (commit 6d147331; paraphrased — no quote available because the claim covers text absent from that diff). Precise version: `[2]` would have read as `drop`, which step 7 acts on by closing a brief.

**Evidence:** commit 6d147331, `skills/dev-cycle/SKILL.md:1173-1179`

---

## Claim 3: "Owner, `docs/human-author/direction-12-28-26.txt`: "brief approval (Q-493 [1])", replacing the `[3] for now` of 2026-12-22; S10 as reworded at 8551227f ... The slot line landed by hand at 71d9cbf3"

**Location:** `docs/decisions/log.md:122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote, the two commits and the earlier answer; does not judge whether the rationale is sound.
**Legibility-target:** for-orchestrator-synthesis

`This week: one unit only, brief approval (Q-493 [1])` (`docs/human-author/direction-12-28-26.txt:1`); `Q-493: [3] for now; this week is double usage` (`docs/working/questions-archive.md:16574`). 8551227f's diff rewrites S10 to `approving and prioritizing which work gets built`, and 71d9cbf3's diff is `-Build-loop slots: 3` / `+Build-loop slots: 1`.

**Evidence:** `docs/human-author/direction-12-28-26.txt:1`, `docs/working/questions-archive.md:16572-16595`, commits 8551227f and 71d9cbf3

---

## Claim 4: "No loop starts until you answer its brief's `approve-STEM` entry with `[1] go` (Q-493 [1]: loops spend your quota); a brief waiting on that keeps its slot"

**Location:** `docs/dev-cycle.md:41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with steps 8 and 10; does not establish anything about a brief already under way, which is re-dispatched with no go.
**Legibility-target:** for-orchestrator-synthesis

Step 8 counts `loop step 7 read as absent (one waiting on its go included) or working` (`skills/dev-cycle/SKILL.md:1208`), and step 10 gates `--start` on the go (`skills/dev-cycle/SKILL.md:1584`). A brief whose branch exists goes through `--prompt`, which the go does not gate; that agrees with "One go covers every run" (`skills/dev-cycle/SKILL.md:1278`).

**Evidence:** `docs/dev-cycle.md:39-45`, `skills/dev-cycle/SKILL.md:1204-1212`, `skills/dev-cycle/SKILL.md:1584-1587`

---

## Claim 5: "Step 5 reads these when it brainstorms, which it does only when you ask"

**Location:** `docs/dev-cycle.md:83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 5's gate; does not cover other text about brainstorms (claim 9).
**Legibility-target:** for-orchestrator-synthesis

`it runs only when the user asks, in session or in an answers file.` (`skills/dev-cycle/SKILL.md:746`).

**Evidence:** `skills/dev-cycle/SKILL.md:743-765`

---

## Claim 6: "2026-12-28: the owner chose [1] ..., so the unit on `feat/loop-spend-approval` replaces this Idea: a brainstorm only on request, and the owner's go before each loop"

**Location:** `docs/roadmap.md:136`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the added sentence; the Idea stays listed under Ideas, which the sentence does not deny.
**Legibility-target:** for-orchestrator-synthesis

The branch name and both changes match the diff (`docs/human-author/direction-12-28-26.txt:1` reads `brief approval (Q-493 [1])`). The rest of the roadmap line is unchanged (paraphrased — no quote available because the claim covers absence of other edits in the diff).

**Evidence:** `docs/roadmap.md:136`, `docs/human-author/direction-12-28-26.txt:1`

---

## Claim 7: "Q-497: met — the owner answered before the cycle asked: ... (8551227f, 2026-12-28) ..., and 71d9cbf3 set one slot. Built on `feat/loop-spend-approval` (decision log row 99)"

**Location:** `docs/working/watching.md:570`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the close's facts, the unchanged entry body and the index; does not establish that the entry's 'When it fires' step (file a new question with costs) was done, which the line says was overtaken.
**Legibility-target:** for-orchestrator-synthesis

Both commits are dated 2026-12-28 (-0800). Between main and HEAD the entry differs only in `**Status:** ANSWERED` and the added `Q-497: met` line. `timeout 60 bash scripts/questions.sh check`, in the worktree, exit 0, printed "questions: structure valid, indexes current"; `questions.sh open` no longer lists Q-497 (2026-12-29T00:15Z; short output seen in the session, the two entry copies compared are kept).

**Evidence:** `docs/working/watching.md:568-578`, `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/w-main`, `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/w-HEAD`

---

## Claim 8: "the cycle's next iteration adds its In flight line to `docs/roadmap.md` and files an `approve-STEM` question for it, as it does for a brief it wrote itself; once you answer `[1] go` and a loop slot is free, it dispatches a build loop"

**Location:** `guides/parallel-sessions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a hand-written brief whose loop reads absent; does not cover one whose branch already exists.
**Legibility-target:** for-orchestrator-synthesis

`An open brief that step 7 read as absent and that has none (written by hand, or before this rule) gets one here too` (`skills/dev-cycle/SKILL.md:1271-1272`, whitespace joined). The In flight half is the Rules' `whose path no In flight line names (compared as text) gets one` (skill, "Paths from repo text" paragraph).

**Evidence:** `skills/dev-cycle/SKILL.md:1269-1279`, `skills/dev-cycle/SKILL.md:1584-1587`

---

## Claim 9: "new seeds count toward the brainstorm trigger, and the brainstorm moves surviving ideas to the roadmap's Ideas"

**Location:** `guides/harness-feedback.md:143`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this unchanged guide sentence against the new step 5; the seed count itself is unchanged.
**Legibility-target:** for-author

Seeds no longer trigger a brainstorm: `These are signals that one may be worth asking for` (`skills/dev-cycle/SKILL.md:746-747`) and `Not asked: nothing runs` (`skills/dev-cycle/SKILL.md:760`). So a copied feedback entry stays in the idea log until the owner asks. The digest heading in gate code uses the same old word, `Step 5 (brainstorm triggers; the thresholds are the skill's;` (`scripts/dev-cycle.sh:713`), less misleadingly, since it only prints counts.

**Evidence:** `guides/harness-feedback.md:143-144`, `skills/dev-cycle/SKILL.md:745-762`, `scripts/dev-cycle.sh:713`

---

## Claim 10: "So is the owner's quota: no build loop starts without their go (step 8, The owner's go)"

**Location:** `skills/dev-cycle/SKILL.md:122`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers every place in the skill, docs/dev-cycle.md, guides/ and workflows/ that starts, counts or describes a loop start; does not cover the gate script, which starts a brief with no go (claim 11), nor historical docs.
**Legibility-target:** for-orchestrator-synthesis

No contradicting rule found (paraphrased — no quote available because the claim covers absence across the 1,683-line skill and grep hits in `guides/`, `workflows/`, `AGENTS.md`). One sentence is left unqualified: `- **absent**: not dispatched yet; step 10 takes it.` (`skills/dev-cycle/SKILL.md:912`); step 10 then applies the go, so nothing starts early. `workflows/codebase-onboarding.md:453` speaks of loops "the dev cycle starts" without the go, but only about merging.

**Evidence:** `skills/dev-cycle/SKILL.md:122-123`, `skills/dev-cycle/SKILL.md:912`, `skills/dev-cycle/SKILL.md:1584-1587`, `workflows/codebase-onboarding.md:453-455`

---

## Claim 11: "absent: `--start BRIEF`, only when, on the default branch, the brief's `Applied:` line holds its `approve-STEM` entry's `Q-NNN=go` and `--check-answer Q-NNN` prints `keep`"

**Location:** `skills/dev-cycle/SKILL.md:1584`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both conditions are readable after step 9's land and that --start then works; does not establish enforcement: `--start` itself never looks at the go.
**Legibility-target:** for-orchestrator-synthesis

Probes A and B: after the land, `--check-answer` printed `keep Q-130` and `--start` printed `dispatched 1`. Probe F: `--start` with the entry still open also printed `dispatched 1`, exit 0, as dispatch() has no such check (paraphrased — no quote available because the claim covers absence in `scripts/build-loop.sh:2256-2301`). Executed: `timeout 300 bats test/scripts/probe.bats` in a `git archive HEAD` copy under a `mktemp -d` directory (removed after), exit 0, 2026-12-29T00:13Z; output `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/probe.txt`.

**Evidence:** `scripts/build-loop.sh:2256-2301`, `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/probe.txt`

---

## Claim 12: "it runs only when the user asks, in session or in an answers file ... the `5.` line reads `not due`, naming each signal that holds"

**Location:** `skills/dev-cycle/SKILL.md:746`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers step 5's own text and the record template; does not establish that a request in an answers file is ever noticed.
**Legibility-target:** for-orchestrator-synthesis

The template line `5. brainstorm: <ran: trigger / not due>` (`skills/dev-cycle/SKILL.md:1470`) still fits, with the signals as added words. Residue: answers files are read only for lines naming a Q-ID (`a line `Q-NNN: ANSWER` by the same option rule`, step 7), after step 5 has run; no rule tells the session to read one for a free-text request.

**Evidence:** `skills/dev-cycle/SKILL.md:743-762`, `skills/dev-cycle/SKILL.md:1470`, `scripts/lib/dev-cycle-read.sh:1575-1702`

---

## Claim 13a: "the `7.` line adds `STEM spent: TOKENS tokens, TOOLS tools, MINUTES min`, from the notification's usage figures"

**Location:** `skills/dev-cycle/SKILL.md:887`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that a task notification carries the three figures; does not establish that every completed loop's notification does (the text has `?` for a missing one).
**Legibility-target:** for-orchestrator-synthesis

A recorded task notification holds `"usage":{"total_tokens":3410,"tool_uses":0,"duration_ms":1635}` (`test/skills/matrix-analysis/output/tc-ma1-agpl-library-in-closed-saas.md.transcript.jsonl:39`). The `7.` line and its template accept free text after each brief.

**Evidence:** `skills/dev-cycle/SKILL.md:886-890`, `skills/dev-cycle/SKILL.md:1472`, `test/skills/matrix-analysis/output/tc-ma1-agpl-library-in-closed-saas.md.transcript.jsonl:39`

---

## Claim 13b: "The figure is the loop's own: it leaves out the agents the loop started"

**Location:** `skills/dev-cycle/SKILL.md:889`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the claim's source; does not establish what Claude Code counts.
**Legibility-target:** for-orchestrator-synthesis

The source agrees: `the four whose use was reported spent about 187,000, 288,000, 327,000 and 330,000 tokens, not counting the review agents they started` (`docs/working/questions-archive.md:16580`). That is an earlier session's statement with no measurement behind it in the repo. To verify: run one subagent that starts a nested agent and compare the notification's `total_tokens` with both transcripts.

**Evidence:** `docs/working/questions-archive.md:16580`

---

## Claim 14: "one call with the IDs ... of every brief's `Asked:` items, merge entries and `approve-STEM` entry, less those on its `Applied:` line"

**Location:** `skills/dev-cycle/SKILL.md:1123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that --check-answer reads an approve entry by ID; the slug itself is not looked at by any script.
**Legibility-target:** for-orchestrator-synthesis

check_answer takes only the ID: `if [[ ! "$a" =~ ^Q-[0123456789]+$ ]]` refuses anything else (`scripts/lib/dev-cycle-read.sh`, check_answer; excerpt ends inside the function, which continues to :1702, read). Executed: `timeout 300 bats test/scripts/probe.bats` in a `git archive HEAD` copy under a `mktemp -d` directory (removed after), exit 0, 2026-12-29T00:13Z; output `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/probe.txt`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1575-1702`, `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/probe.txt`

---

## Claim 15: "`keep` is the go, item `Q-NNN=go`, and step 10 starts the brief ... A go given in session is applied as its answer is written, note and item together, so step 9 lands them and step 10 starts the brief in the same iteration. `drop` closes the brief as step 6's check does"

**Location:** `skills/dev-cycle/SKILL.md:1173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate's acceptance and order for an in-session go, an answers-file go with a note, and a drop; does not establish that a session carries it out.
**Legibility-target:** for-orchestrator-synthesis

Probe A: an answers file line `[1] but leave the guide alone` read `keep Q-130 from ...:1`; the close, a brief edit and `Applied: Q-130=go` passed `--cycle-diff --file-answered` in one land, then `--start` worked. Probe B: the in-session form refused without `--answered` and passed with it, then started. Probe D: `[2]` landed, read `drop`, the brief moved to `closed/` as `dropped`, and `--start` refused it. The in-session `[2]` is acted on one iteration later, which the Wait paragraph provides for. Executed: `timeout 300 bats test/scripts/probe.bats` in a `git archive HEAD` copy under a `mktemp -d` directory (removed after), exit 0, 2026-12-29T00:13Z; output `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/probe.txt`.

**Evidence:** `skills/dev-cycle/SKILL.md:1173-1179`, `scripts/build-loop.sh:2844-3135`, `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/probe.txt`

---

## Claim 16: "ACTION being `redispatch`, `merged`, `go`, `drop` or `noted`"

**Location:** `skills/dev-cycle/SKILL.md:1192`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers scripts/, hooks/ and the step 7 and 10 re-dispatch rules; does not cover archived docs.
**Legibility-target:** for-orchestrator-synthesis

No script parses `Applied:` (paraphrased — no quote available because the claim covers no matching grep results for `Applied:`, `=redispatch` or `=merged` in `scripts/` and `hooks/`). In prose, re-dispatch needs `Q-NNN=redispatch` as the last item applied among the IDs asked at TIP; a go is applied before any TIP exists, so it cannot be that item, and the dispatch prompt names only the `Applied:` IDs "for TIP".

**Evidence:** `skills/dev-cycle/SKILL.md:869-884`, `skills/dev-cycle/SKILL.md:1190-1194`, `skills/dev-cycle/SKILL.md:1596-1600`

---

## Claim 17: "open briefs whose loop step 7 read as absent (one waiting on its go included) or working"

**Location:** `skills/dev-cycle/SKILL.md:1208`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a waiting brief reads `absent`; the count itself is done by the session.
**Legibility-target:** for-orchestrator-synthesis

Probe B's `--status` before any start printed `open review feat/x absent - - 0`, with the go already on the brief. The code sets `loop=absent` when the branch does not exist (`scripts/build-loop.sh`, status_fields; excerpt ends inside the function :1318-1360, read). Executed: `timeout 300 bats test/scripts/probe.bats` in a `git archive HEAD` copy under a `mktemp -d` directory (removed after), exit 0, 2026-12-29T00:13Z; output `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/probe.txt`.

**Evidence:** `scripts/build-loop.sh:1318-1360`, `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/probe.txt`

---

## Claim 18: "so with every slot held that way no other work is offered ... the final message lists it until it is answered. One go covers every run of the brief up to the cap"

**Location:** `skills/dev-cycle/SKILL.md:1274`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers steps 7, 8 and 10 and the Final message; a failed check's fix brief is still written with the queue full, which step 10 says.
**Legibility-target:** for-orchestrator-synthesis

Step 8 briefs only `while the queue is shorter than `--settings`' `slots` line`; step 7 says `open`: wait; the final message lists it with its brief; the go gates only the `absent` case (`skills/dev-cycle/SKILL.md:1584-1587`), so later runs need none.

**Evidence:** `skills/dev-cycle/SKILL.md:1204-1212`, `skills/dev-cycle/SKILL.md:1269-1279`, `skills/dev-cycle/SKILL.md:1584-1588`

---

## Claim 19: "Step 10's entries land after this test and are not tested: ... or a fix brief's `approve-STEM` entry"

**Location:** `skills/dev-cycle/SKILL.md:1438`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the last land takes a new fix brief, its open entry and the `10.` line together; does not cover listing the entry in that block.
**Legibility-target:** for-orchestrator-synthesis

Probe C1: `--cycle-diff` printed `ok` for the three edits after the block was on main. Residue: a line added under `### Questions filed` in that land is refused (probe C2), so the entry can be named only on the `10.` line; that already holds for `capped-` entries. Executed: `timeout 300 bats test/scripts/probe.bats` in a `git archive HEAD` copy under a `mktemp -d` directory (removed after), exit 0, 2026-12-29T00:13Z; output `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/probe.txt`.

**Evidence:** `skills/dev-cycle/SKILL.md:1438-1441`, `scripts/build-loop.sh:2823-2836`, `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/probe.txt`

---

## Claim 20: "A merge or `approve-STEM` entry's answer counts only when ..., or is a batched answer ... The batch answers only entries of those two kinds that block listed"

**Location:** `skills/dev-cycle/SKILL.md:1513`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the batch rule against the Final message paragraph that defines the block; a batch by ID works for approve entries.
**Legibility-target:** for-author

The block is described for merge entries only: `(merge entries marked, with their open points and anything not checked, if any; several open ones also as one block, offered as `Q-235..237: [1]`` (`skills/dev-cycle/SKILL.md:1659-1660`, whitespace joined; excerpt ends inside the Final message paragraph, read to :1668). Nothing tells the session to put approve entries in a block, so the half of the rule that answers approve entries through "that block" has nothing to act on. Precise version: approve entries can be batched by naming their IDs; for the block route, the Final message must list them in it.

**Evidence:** `skills/dev-cycle/SKILL.md:1513-1521`, `skills/dev-cycle/SKILL.md:1656-1668`

---

## Claim 21: "start one background subagent (Agent tool, no isolation, `model: opus` whatever this session runs on"

**Location:** `skills/dev-cycle/SKILL.md:1595`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `opus` is an accepted value; does not establish which model version it resolves to.
**Legibility-target:** for-orchestrator-synthesis

The Agent tool schema in this session lists `model` with the values sonnet, opus, haiku and fable, ignored only for forks (paraphrased — no quote available because the schema is part of the harness, not a file in the repo). Step 10 starts an ordinary subagent, not a fork.

**Evidence:** `skills/dev-cycle/SKILL.md:1594-1595`

---

## Claim 22: "with its `approve-STEM` entry, whose question opens by saying that the health check failed; once the owner gives the go it takes the next free slot, ahead of all others"

**Location:** `skills/dev-cycle/SKILL.md:1637`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement among step 10's fill order, the fix-brief text and the Wait paragraph.
**Legibility-target:** for-orchestrator-synthesis

The fill order still puts the fix brief first `while it is open and absent or sent back`; the `absent` bullet then holds it for its go, and Wait starts at once only for a `brief that has its go and that step 10 can dispatch` (`skills/dev-cycle/SKILL.md:1672`). A waiting fix brief does not block the ones behind it.

**Evidence:** `skills/dev-cycle/SKILL.md:1580-1587`, `skills/dev-cycle/SKILL.md:1633-1640`, `skills/dev-cycle/SKILL.md:1670-1684`

---

## Claim 23: "or an `approve-STEM` entry's [2] this iteration landed through `--answered` (step 7 acts on it next), one wakeup"

**Location:** `skills/dev-cycle/SKILL.md:1680`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the in-session [2] and [1] cases; a [1] whose note cannot be applied ends the loop and waits on the owner, as step 7 says.
**Legibility-target:** for-orchestrator-synthesis

`IDs filed this iteration are not read` and `--check-answer` reads main's commit, so a drop landed by step 9 is first read next iteration, and the wakeup is needed. A [1] needs none, since step 10 starts it in the same iteration (`skills/dev-cycle/SKILL.md:1177-1178`).

**Evidence:** `skills/dev-cycle/SKILL.md:1120-1130`, `skills/dev-cycle/SKILL.md:1173-1179`, `skills/dev-cycle/SKILL.md:1676-1684`

---

## Claim 24: "the paragraph sits outside the block the brief convention is fingerprinted from"

**Location:** `test/scripts/build-loop-orchestrator.bats:1905`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five fingerprints on main and HEAD and the registry check.
**Legibility-target:** for-orchestrator-synthesis

`bash scripts/lib/migrations.sh fingerprint` gave the same five values for HEAD and a copy of main (brief e46e5dd05e85ad95, record 6aa0314ca174b86b, roadmap 1178ca230944fb9f, questions 47e9bd8f3916be62, library de71e707492a0dc7), and `check` exited 0 (2026-12-29T00:12Z). The block ends at the line matching `line a loop.s merge changes\.` in conv_source, above the new paragraph. The migration tests also pass. Executed: `timeout 580 bats -j 8 test/scripts/build-loop-orchestrator.bats test/scripts/convention-migrations.bats test/agents-gemini-sync.bats` in `/workspace/.worktrees/wt-loop-spend-approval`, exit 0, 101 ok and 0 not ok, 2026-12-29T00:14:55Z to 00:15:08Z; output `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/suites-inplace.txt`.

**Evidence:** `scripts/lib/migrations.sh:75-115`, `skills/dev-cycle/SKILL.md:1269`, `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/suites-inplace.txt`

---

## Claim 25: "SKILL.md starts no build loop before the owner's go on its brief, logs what each loop spent, runs loops on opus and brainstorms only when asked; the gate reads the entry's two options as keep and drop and takes the edits"

**Location:** `test/scripts/build-loop-orchestrator.bats:1902`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the clauses the title names; does not pin the drop's close in step 7, the batched and in-session answer rule, the Wait changes, the Rules sentence or the final-message offer.
**Legibility-target:** for-orchestrator-synthesis

The test passes, and it failed when the start condition or `model: opus` was changed. These 14 single edits to the skill left this test passing: remove the Rules sentence; change "otherwise it is not started" to "otherwise start it"; drop the brainstorm offer; drop "`drop` closes the brief" from step 7's approve bullet; "Anything else starts it"; remove "once the owner gives the go"; take approve entries out of step 9's answer rule; remove Wait's `[2]` wakeup; remove Wait's "has its go"; remove the untested-entry mention; remove `go` from ACTION; remove "however full the queue"; remove the note-you-cannot-apply rule; remove the repeated total. Two of them (Wait's "has its go", the "once the owner gives the go" sentence) are pinned by the two older tests this branch edits, not by this one; whether another older test pins any of the other twelve was not run. The drop half runs `--check-answer` only; it does not send the close through `--cycle-diff`. Executed: `timeout 120 bats -f "starts no build loop before" test/scripts/build-loop-orchestrator.bats` per edit, in the `mktemp -d` copy, exits as listed, 2026-12-29T00:13Z. Executed: `timeout 580 bats -j 8 test/scripts/build-loop-orchestrator.bats test/scripts/convention-migrations.bats test/agents-gemini-sync.bats` in `/workspace/.worktrees/wt-loop-spend-approval`, exit 0, 101 ok and 0 not ok, 2026-12-29T00:14:55Z to 00:15:08Z; output `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/suites-inplace.txt`.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1902-1934`, `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/mut.txt`, `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/new-test.txt`, `/tmp/claude-1000/s/733115392223/scratchpad/cfc-out/suites-inplace.txt`

---

## Claim 26: "Differs from the proposal in one place: no "[2] hold" option"

**Location:** `commit 391df3ad (message)`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill text of 6d147331 against this branch; the message itself names a second difference in its next sentence.
**Legibility-target:** for-author

It is the one owner-facing option removed, but the rule differs in more places: the go must also be on the brief's `Applied:` line (`skills/dev-cycle/SKILL.md:1584-1585`), a note after `[1]` edits the brief and one that cannot be applied stops the start (`skills/dev-cycle/SKILL.md:1175-1177`), hand-written briefs get their entry in step 8 instead of step 10 (`skills/dev-cycle/SKILL.md:1271`), fix briefs wait too (`skills/dev-cycle/SKILL.md:1637`), and Wait gains the `[2]` wakeup (`skills/dev-cycle/SKILL.md:1680`). None is in the proposal's diff (paraphrased — no quote available because the claim covers text absent from commit 6d147331).

**Evidence:** commit 6d147331, `skills/dev-cycle/SKILL.md:1173-1179`, `skills/dev-cycle/SKILL.md:1269-1279`, `skills/dev-cycle/SKILL.md:1584-1587`

---

## Claim 27: "Rebuilds 6d147331 ... on current main ... The one-slot setting already landed by hand at 71d9cbf3. ... A failed health check's fix brief, newer than the proposal, waits for the go too. The revisit watch Q-497 is closed here so the next cycle does not ask again"

**Location:** `commit 391df3ad (message)`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these statements and the four bullets; the batched-answer statement is claim 20.
**Legibility-target:** for-orchestrator-synthesis

The commit's parent is main's tip 8551227f. The proposal's copy of the skill has no "fix brief" text, which 88904037 added on 2026-12-23 (paraphrased — no quote available because the claim covers absence at commit 6d147331). `questions.sh open` no longer lists Q-497. The bullets match claims 1, 11, 12, 13a and 21, and "a [2] drop closes the brief through step 7" matches claim 15.

**Evidence:** commits 391df3ad, 6d147331, 88904037, `docs/working/watching.md:568`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 9** (`guides/harness-feedback.md:143`): seeds are now a signal behind an offer; a brainstorm runs only when the owner asks.

### Mostly Accurate
- **Claim 2a** (`docs/decisions/log.md:122`): hold is the proposal's option `[2]`, not its third.
- **Claim 2c** (`docs/decisions/log.md:122`): `[2] hold` would have read as `drop`; closing is the session's act under a step 7 rule the proposal lacked.
- **Claim 20** (`skills/dev-cycle/SKILL.md:1513`): the batch rule covers approve entries in "that block", but the Final message puts only merge entries in it.
- **Claim 26** (commit 391df3ad): the skill text differs from the proposal in more than one place.

### Unverifiable
- **Claim 13b** (`skills/dev-cycle/SKILL.md:889`): needs a run of one subagent that starts a nested agent, comparing the notification's total with both transcripts.

## Goal-Alignment Note

**Success criterion (verbatim):** a report saved to docs/reviews/code-fact-check-report-2026-12-28-_feat..loop-spend-approval.md in the code-fact-check format, every checkable claim with a verdict.

**Answered:** every item in the brief's list: the option readings (2b), `--cycle-diff`'s four cases (11, 15, 19), the order and the contradiction sweep (10, 15, 18, 22, 23), `Applied:` items (16), the queue (17), the spend figure's source (13b), `opus` (21), the record template and fingerprints (12, 13a, 24), the docs and commit message (1 to 9, 26, 27), and the new test (25).

**Out of scope:** whether the design is right, whether a session follows the instruction text, and historical docs. Test coverage gaps in claim 25 are for the critics to weigh.

**Escalate:** nothing blocks. Two facts for the synthesis: `--start` does not check the go, so the rule rests on instruction text alone (claim 11), and no step reads a free-text brainstorm request in an answers file (claim 12).

**Decisions I made:** kept captured outputs in the scratchpad; judged claim 13b Unverifiable although its named source agrees, because that source is a statement, not a measurement; ignored three failures seen only in the `git archive` copy (it lacks `.git` and the installer), since the same suites pass in the worktree.
