# Code Fact-Check Report

**Repository:** /workspace (claude-workflows), worktree `/workspace/.worktrees/wt-loop-spend-approval`
**Scope:** whole branch diff `main...HEAD` of feat/loop-spend-approval without the review reports (override-log rows included), its three commit messages, and the code and text those claims rest on
**Checked:** 2026-12-28
**Commit:** 2db38759
**Total claims checked:** 40
**Summary:** 36 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Sub-claims count as claims. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`, and none qualifies for it. Captured outputs are in the session scratchpad, not `docs/reviews/execution-logs/`, because this run may write only this report; they do not outlive the session.

---

## Claim 1: "No build loop starts before the owner's go on its brief, one loop runs at a time, loops run on `opus`, each loop's spend is logged, and a brainstorm runs only when the owner asks"

**Location:** `docs/decisions/log.md:122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the skill and settings text say each of the five things; does not establish that a session follows them, or that a script enforces the go (`--start` does not).
**Legibility-target:** for-orchestrator-synthesis

Quoted: "a brief's first run (absent, or DISPATCHED 0) starts only when, on the default branch" (`skills/dev-cycle/SKILL.md:1586`), "`model: opus` whatever this session runs on" (`skills/dev-cycle/SKILL.md:1598`), "it runs only when the user asks, in session" (`skills/dev-cycle/SKILL.md:746`), "**Spend.** For each build loop" (`skills/dev-cycle/SKILL.md:886`), and "Build-loop slots: 1" (`docs/dev-cycle.md:9`).

**Evidence:** `skills/dev-cycle/SKILL.md:746`, `skills/dev-cycle/SKILL.md:886`, `skills/dev-cycle/SKILL.md:1586-1589`, `skills/dev-cycle/SKILL.md:1598`, `docs/dev-cycle.md:9`

---

## Claim 2: "One slot is this repo's setting; the rest applies in every repo that uses the skill ... `[2] hold` is left out: an unanswered entry already is the hold, and `--check-answer` reads `[2]` as drop"

**Location:** `docs/decisions/log.md:122`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where each rule sits and how `[2]` reads; does not establish how the go is weighed in repos with other slot counts.
**Legibility-target:** for-orchestrator-synthesis

The slot line is in the project file `docs/dev-cycle.md:9`; the other four are in the shared skill. The reader has `if (substr(s, 1, 3) == "[2]") return "drop"` (`scripts/lib/dev-cycle-read.sh`, `OPTION_AWK`, read to its end), and an entry answered `[2]` printed `drop Q-130`. Executed: `timeout 400 bash run2.sh` (runs `bats zz-probe.bats` in a throwaway `git archive` copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:28:18Z.

**Evidence:** `docs/dev-cycle.md:9`, `scripts/lib/dev-cycle-read.sh:1169-1185`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe2.txt`

---

## Claim 3: "Owner, `docs/human-author/direction-12-28-26.txt`: "brief approval (Q-493 [1])", replacing the `[3] for now` of 2026-12-22; S10 as reworded at 8551227f ... The slot line landed by hand at 71d9cbf3"

**Location:** `docs/decisions/log.md:122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotes, dates and commits; does not establish the go-back condition's merit.
**Legibility-target:** for-orchestrator-synthesis

The file reads "one unit only, brief approval (Q-493 [1]): rebuild commit 6d147331" (`docs/human-author/direction-12-28-26.txt:1`). The archive holds "Q-493: [3] for now" (`docs/working/questions-archive.md:16574`), first committed 2026-12-22 (paraphrased — no quote available because it is `git log -S` output). 8551227f's diff rewords S10 to "approving and prioritizing which work gets built" (`docs/constraints.md:31`); 71d9cbf3 changes slots 3 to 1.

**Evidence:** `docs/human-author/direction-12-28-26.txt:1`, `docs/working/questions-archive.md:16572-16594`, `docs/constraints.md:31`

---

## Claim 4: "No loop starts until you answer its brief's `approve-STEM` entry with `[1] go` ...; a brief waiting on that keeps its slot"

**Location:** `docs/dev-cycle.md:41-43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with steps 8 and 10; does not cover a hand-made branch that already ends in a handoff marker, which step 8 does not count.
**Legibility-target:** for-orchestrator-synthesis

Step 8 counts "open briefs whose loop step 7 read as absent (one waiting on its go included) or working" (`skills/dev-cycle/SKILL.md:1209-1210`), and step 10 gates the first run (claim 24).

**Evidence:** `docs/dev-cycle.md:39-45`, `skills/dev-cycle/SKILL.md:1207-1213`, `skills/dev-cycle/SKILL.md:1586-1589`

---

## Claim 5: "Step 5 reads these when it brainstorms, which it does only when you ask"

**Location:** `docs/dev-cycle.md:83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 5; does not establish how a request is recognised.
**Legibility-target:** for-orchestrator-synthesis

Step 5: "it runs only when the user asks, in session" (`skills/dev-cycle/SKILL.md:746`).

**Evidence:** `skills/dev-cycle/SKILL.md:743-771`

---

## Claim 6: "`questions.sh counts` puts each `approve-STEM` entry ... under "real choice""

**Location:** `docs/roadmap.md:101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the class for that slug and that the row's median mixes them; does not measure any real row.
**Legibility-target:** for-orchestrator-synthesis

`ask_class` ends `else printf 'real choice'; fi` (`scripts/questions.sh:951`) after matching only `merge-*`, `stopped-*` and `blocked-*`. The function, sourced alone, printed `real choice` for `approve-2026-10-01-x`. Executed: `timeout 400 bash run2.sh` (runs `bats zz-probe.bats` in a throwaway `git archive` copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:28:18Z.

**Evidence:** `scripts/questions.sh:945-952`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe2.txt`

---

## Claim 7: "2026-12-28: the owner chose [1] ..., so the unit on `feat/loop-spend-approval` replaces this Idea: a brainstorm only on request, and the owner's go before each loop"

**Location:** `docs/roadmap.md:137`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the source and the two behaviours; the Idea's own N setting is not built, which "replaces" implies.
**Legibility-target:** for-orchestrator-synthesis

The direction file and steps 5 and 10 say so (quotes in claims 1 and 3).

**Evidence:** `docs/roadmap.md:137`, `docs/human-author/direction-12-28-26.txt:1`

---

## Claim 8: "Q-497: met — the owner answered before the cycle asked ... says "brief approval (Q-493 [1])", and 71d9cbf3 set one slot. Built on `feat/loop-spend-approval` (decision log row 99)"

**Location:** `docs/working/watching.md:570`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cited sources, the move to Closed and file validity; "built" is true on this branch, not on main until it merges.
**Legibility-target:** for-orchestrator-synthesis

Quotes as in claim 3; the body is moved unchanged (paraphrased — no quote available because it is a diff comparison). Executed: `timeout 100 bash scripts/questions.sh check`, cwd the worktree, exit 0, 2026-12-29T00:24:32Z: "questions: structure valid, indexes current".

**Evidence:** `docs/working/watching.md:28`, `docs/working/watching.md:568-577`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/checks.txt`

---

## Claim 9: "new seeds count toward the signal on which the cycle offers a brainstorm, and a brainstorm, which runs only when the owner asks, moves surviving ideas to the roadmap's Ideas"

**Location:** `guides/harness-feedback.md:143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 5; does not re-check how seeds are counted.
**Legibility-target:** for-orchestrator-synthesis

Step 5 lists "10+ ideas seeded since the last brainstorm" (`skills/dev-cycle/SKILL.md:754`), then "the final message then offers a brainstorm in one line" (`skills/dev-cycle/SKILL.md:760-761`) and "The surviving ideas go to the roadmap's Ideas" (`skills/dev-cycle/SKILL.md:766-767`).

**Evidence:** `skills/dev-cycle/SKILL.md:743-771`

---

## Claim 10: "the cycle's next iteration adds its In flight line ... and files an `approve-STEM` question for it, as it does for a brief it wrote itself; once you answer `[1] go` and a loop slot is free, it dispatches a build loop ... without its `Branch: NAME` line, for one, the brief is not dispatched"

**Location:** `guides/parallel-sessions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the approve entry, the slot condition and the missing-`Branch:` skip; does not cover the other lines step 8 lists.
**Legibility-target:** for-orchestrator-synthesis

Step 8: "An open brief that no loop has run yet ... and that has none gets one here too" (`skills/dev-cycle/SKILL.md:1273-1275`). A brief without the line printed `skip ...: no Branch: line on the default branch`, and step 7 neither collects nor dispatches a skip. Executed: `timeout 400 bash run2.sh` (runs `bats zz-probe.bats` in a throwaway `git archive` copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:28:18Z.

**Evidence:** `skills/dev-cycle/SKILL.md:871-873`, `skills/dev-cycle/SKILL.md:1273-1275`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe2.txt`

---

## Claim 11: "no build loop starts without their go (step 8, **The owner's go**)"

**Location:** `skills/dev-cycle/SKILL.md:122-123`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pointer and the rule's text; instruction text only (rubric C1, settled).
**Legibility-target:** for-orchestrator-synthesis

The target paragraph exists once, at `skills/dev-cycle/SKILL.md:1271`: "**The owner's go.** A brief is cheap to write".

**Evidence:** `skills/dev-cycle/SKILL.md:122-123`, `skills/dev-cycle/SKILL.md:1271-1281`

---

## Claim 12: "it runs only when the user asks, in session. These are signals ... (the digest's section 7 prints the counts and dates ...) ... the `5.` line reads `not due`, naming each signal that holds"

**Location:** `skills/dev-cycle/SKILL.md:746-761`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the digest source and the record template's value; the Final message paragraph does not itself list the offer (rubric C2, settled).
**Legibility-target:** for-orchestrator-synthesis

The digest prints "Step 5 (brainstorm triggers; the thresholds are the skill's" (`scripts/dev-cycle.sh:713`) and the last-brainstorm line (`scripts/dev-cycle.sh:757`). The template reads "5. brainstorm: <ran: trigger / not due>" (`skills/dev-cycle/SKILL.md:1472`).

**Evidence:** `scripts/dev-cycle.sh:713-776`, `skills/dev-cycle/SKILL.md:743-771`, `skills/dev-cycle/SKILL.md:1472`

---

## Claim 13: "from the notification's usage figures ...; `Spent today`, the sum over the `7.` lines in this record ... it may leave out the agents the loop started. The final message repeats the total"

**Location:** `skills/dev-cycle/SKILL.md:886-890`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the record is one file per day, so the sum is a day's, and that the Final message lists it; does not establish that every notification carries all three figures (the text allows `?`) or whether nested agents are counted (the text says "may").
**Legibility-target:** for-orchestrator-synthesis

"one file per day, each iteration appending its own block" (`skills/dev-cycle/SKILL.md:1446-1447`); "`Spent today` (step 7)" (`skills/dev-cycle/SKILL.md:1668`). Earlier probes in this repo record a `subagent_tokens` field in task notifications (paraphrased — no quote available because the harness, not this repo, defines the notification).

**Evidence:** `skills/dev-cycle/SKILL.md:886-890`, `skills/dev-cycle/SKILL.md:1445-1447`, `skills/dev-cycle/SKILL.md:1668`

---

## Claim 14: "**absent**: not dispatched yet; step 10 takes it once it has the owner's go"

**Location:** `skills/dev-cycle/SKILL.md:912`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 10; not the slot condition, which step 10 adds.
**Legibility-target:** for-orchestrator-synthesis

See `skills/dev-cycle/SKILL.md:1586-1589`, quoted in claim 24.

**Evidence:** `skills/dev-cycle/SKILL.md:912`, `skills/dev-cycle/SKILL.md:1586-1589`

---

## Claim 15: "one call with the IDs ... of every brief's `Asked:` items, merge entries and `approve-STEM` entry, less those on its `Applied:` line [and] never a merge or `approve-STEM` entry, each found by its heading"

**Location:** `skills/dev-cycle/SKILL.md:1119-1123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that an approve entry is readable by ID and that its heading names the brief; does not establish that a skip on an already applied ID is re-read (it is not).
**Legibility-target:** for-orchestrator-synthesis

The gate printed `open`, `keep`, `drop` and `unrecognized` for Q-130 headed `approve-2026-10-01-x`. Executed: `timeout 400 bash run2.sh` (runs `bats zz-probe.bats` in a throwaway `git archive` copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:28:18Z.

**Evidence:** `skills/dev-cycle/SKILL.md:1118-1123`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe2.txt`

---

## Claim 16: "text after the option, and lines under it before the next `Q-` line, are a note that changes the brief, so edit the brief to it in WT"

**Location:** `skills/dev-cycle/SKILL.md:1174-1176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the reader drops the note (so reading the line is needed) and that the gate lands the brief edit, the item and the file close together; does not establish that a note is applied well.
**Legibility-target:** for-orchestrator-synthesis

With the file line `[1] skip the doc part`, the reader printed `keep Q-130 from ...:1`. `--cycle-diff --file-answered Q-130` over the close, an edited brief and `Applied: Q-130=go` printed `ok`; after landing, the reader printed `keep Q-130` and `--start` printed `ok`. Executed: `timeout 400 bash run2.sh` (runs `bats zz-probe.bats` in a throwaway `git archive` copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:28:18Z.

**Evidence:** `skills/dev-cycle/SKILL.md:1173-1176`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe2.txt`

---

## Claim 17: "A go given in session is applied as its answer is written, note and item together, so step 9 lands them and step 10 starts the brief in the same iteration"

**Location:** `skills/dev-cycle/SKILL.md:1176-1178`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the landing, which passes, and the two conditions the sentence omits; does not cover constraints or `--start` refusals, which step 10 states.
**Legibility-target:** for-author

The landing works (`--cycle-diff --answered Q-130` printed `ok`, then `keep Q-130`). "Starts in the same iteration" needs two qualifiers. (1) A free slot: step 10 only fills "free slots (`--settings`' `slots` less the loops this session runs)" (`skills/dev-cycle/SKILL.md:1581-1582`), and this repo has one. (2) No answers-file line that reads another option: with an earlier file line `[3]`, a landed session `[1]` printed `skip Q-130: its entry in docs/working/questions.md reads keep but docs/human-author/answers-10-13-26.txt:1 reads done`, so step 10's `keep` test fails. The Final message's label for such an ID, "go, in session: started" (`skills/dev-cycle/SKILL.md:1668`), carries the same gap. Precise version: "starts the brief in the same iteration when a slot is free and `--check-answer` prints `keep`". Executed: `timeout 400 bash run2.sh` (runs `bats zz-probe.bats` in a throwaway `git archive` copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:28:18Z.

**Evidence:** `skills/dev-cycle/SKILL.md:1176-1178`, `skills/dev-cycle/SKILL.md:1581-1589`, `skills/dev-cycle/SKILL.md:1668`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe2.txt`

---

## Claim 18: "`drop` closes the brief as step 6's check does"

**Location:** `skills/dev-cycle/SKILL.md:1178-1179`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reader and the gate on a `Status: dropped` brief moved to `closed/` with item `Q-130=drop`; not the roadmap line.
**Legibility-target:** for-orchestrator-synthesis

The reader printed `drop Q-130` and `--cycle-diff` printed `ok` on the move. Executed: `timeout 400 bash run2.sh` (runs `bats zz-probe.bats` in a throwaway `git archive` copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:28:18Z.

**Evidence:** `skills/dev-cycle/SKILL.md:793-803`, `skills/dev-cycle/SKILL.md:1178-1179`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe2.txt`

---

## Claim 19a: "Any other answer, or a note you cannot apply, starts nothing and gets no `Applied:` item, so it is read again each iteration: the entry stays as it is"

**Location:** `skills/dev-cycle/SKILL.md:1179-1180`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the mechanism against step 7's read rule, the file-close rule and step 10's item test; does not establish that the next session re-judges the note the same way.
**Legibility-target:** for-orchestrator-synthesis

Reads cover IDs "less those on its `Applied:` line" (`skills/dev-cycle/SKILL.md:1123`), a file answer is closed only when "the ID goes on an `Applied:` line" (`skills/dev-cycle/SKILL.md:1138-1139`), and step 10 requires the `Q-NNN=go` item (`skills/dev-cycle/SKILL.md:1587`), so even an answer reading `keep` starts nothing without it. The `noted` rule now carves the entry out: "An `approve-STEM` entry's `unrecognized` answer gets no item (above)" (`skills/dev-cycle/SKILL.md:1196`).

**Evidence:** `skills/dev-cycle/SKILL.md:1121-1123`, `skills/dev-cycle/SKILL.md:1138-1146`, `skills/dev-cycle/SKILL.md:1179-1182`, `skills/dev-cycle/SKILL.md:1194-1196`, `skills/dev-cycle/SKILL.md:1587`

---

## Claim 19b: "the final message asks for a plain [1] or [2], which, given in session, replaces any answer line the entry holds"

**Location:** `skills/dev-cycle/SKILL.md:1180-1182`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers replacement of the entry's own line in every shape tried, and of an answers-file line; does not cover range lines.
**Legibility-target:** for-author

True for the line the entry itself holds: over `go`, `[1] but only docs`, `maybe later` and `[3]`, a session `[1]` or `[2]` passed `--cycle-diff --answered` and then read `keep` or `drop` (8 of 8). But an answer in an answers file is left in that file, since "the entry stays as it is", and `check_answer` still compares it: `if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]; then echo "skip $a: ...` (`scripts/lib/dev-cycle-read.sh`, near the end of `check_answer()`; function continues to :1702 — read).

What main then reads, by the earlier file line:

| File line | session [1] | session [2] |
|---|---|---|
| prose | keep | drop |
| `[1] but ...` (unusable note) | keep | **skip** |
| `[2]` | **skip** | drop |
| `[3]` | **skip** | **skip** |
| bare `Q-130:`, `[2]` on the next line | **skip** | drop |

The `[1] but ...` and `[3]` rows, and the bare-line row with [1], are reached by following this bullet: the owner gives the plain answer it asks for, the gate lands it, and the brief is neither started nor closed. Nothing starts wrongly. A skipped [2] is named each iteration ("A `skip`: the record and the final message", `skills/dev-cycle/SKILL.md:1166`); a skipped [1] is not re-read by step 7, its ID being on `Applied:`, and shows only as `awaiting go`. Precise version: when the earlier answer is in an answers file and reads another option, that line must also be changed or removed. Executed: `timeout 400 bash run2.sh` (runs `bats zz-probe.bats` in a throwaway `git archive` copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:28:18Z.

**Evidence:** `skills/dev-cycle/SKILL.md:1179-1182`, `skills/dev-cycle/SKILL.md:1166-1167`, `scripts/lib/dev-cycle-read.sh:1575-1702`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe2.txt`

---

## Claim 20: "ACTION being `redispatch`, `merged`, `go`, `drop` or `noted` ... An `approve-STEM` entry's `unrecognized` answer gets no item (above)"

**Location:** `skills/dev-cycle/SKILL.md:1194-1196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the gate accepts `=go` and `=drop` items; no script reads the action words.
**Legibility-target:** for-orchestrator-synthesis

Both items passed `--cycle-diff`. Executed: `timeout 400 bash run2.sh` (runs `bats zz-probe.bats` in a throwaway `git archive` copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:28:18Z.

**Evidence:** `skills/dev-cycle/SKILL.md:1193-1197`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe2.txt`

---

## Claim 21: "quota the loop will spend (it is spent before the entry is filed, so no answer to the entry can stop it; the brief's `approve-STEM` entry asks about it before the loop starts)"

**Location:** `skills/dev-cycle/SKILL.md:1255-1257`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers order of the merge entry and the approve entry; not whether loops spend within an estimate.
**Legibility-target:** for-orchestrator-synthesis

Step 8 files the entry "in the iteration that writes it" (`skills/dev-cycle/SKILL.md:1272`), and the merge entry is filed for a ready loop (`skills/dev-cycle/SKILL.md:948` onward, read).

**Evidence:** `skills/dev-cycle/SKILL.md:1255-1257`, `skills/dev-cycle/SKILL.md:1271-1273`

---

## Claim 22: "unless WT's questions files hold one with that slug ... An open brief that no loop has run yet (absent, or DISPATCHED 0 on a branch made by hand) and that has none gets one here too"

**Location:** `skills/dev-cycle/SKILL.md:1272-1275`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `--status` prints in each state; does not cover a lost `Dispatched:` line, which also reads 0 (the stated Q-103 residual), though such a brief already has its go.
**Legibility-target:** for-orchestrator-synthesis

`--status` printed `absent - - 0` with no branch, and `working SHA DATE 0` with a branch at main or ahead of it. The header says "DISPATCHED: the brief's \"Dispatched: N\" (0-99), or 0 without one" (`scripts/build-loop.sh:111-112`). Executed: `timeout 400 bash run2.sh` (runs `bats zz-probe.bats` in a throwaway `git archive` copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:28:18Z.

**Evidence:** `scripts/build-loop.sh:95-112`, `scripts/build-loop.sh:1318-1360`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe2.txt`

---

## Claim 23: "nothing starts and the brief keeps its slot, so with every slot held that way no other work is offered ... One go covers every run of the brief up to the cap"

**Location:** `skills/dev-cycle/SKILL.md:1276-1281`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Now and Next items; two exceptions the skill states elsewhere remain, a failed health check's fix brief and a brief written by hand, each asked "however full the queue".
**Legibility-target:** for-orchestrator-synthesis

Step 8 takes items only "while the queue is shorter than `--settings`' `slots` line" (`skills/dev-cycle/SKILL.md:1208`). The go test applies to "a brief's first run" only (`skills/dev-cycle/SKILL.md:1586`), and `DISPATCH_CAP=4` (`scripts/build-loop.sh:2207`) bounds the rest.

**Evidence:** `skills/dev-cycle/SKILL.md:1207-1213`, `skills/dev-cycle/SKILL.md:1271-1281`, `skills/dev-cycle/SKILL.md:1586`

---

## Claim 24: "a brief's first run (absent, or DISPATCHED 0) starts only when, on the default branch, its `Applied:` line holds ... `Q-NNN=go` and `--check-answer Q-NNN` prints `keep` ...; absent: `--start BRIEF`; any other: `--prompt BRIEF --steal`"

**Location:** `skills/dev-cycle/SKILL.md:1586-1590`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the DISPATCHED values and both commands on a first run; neither command checks the go itself.
**Legibility-target:** for-orchestrator-synthesis

`--start` on an absent brief printed `ok`; on a hand-made branch it refused, "its branch feat/x exists; --prompt re-dispatches it", and `--prompt --steal` then printed `ok` and `dispatched 1`. `--prompt` on an absent branch refused, naming `--start`. The last two ran with no go on main, so the text's test is the only one. Executed: `timeout 400 bash run2.sh` (runs `bats zz-probe.bats` in a throwaway `git archive` copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:28:18Z.

**Evidence:** `scripts/build-loop.sh:2256-2298`, `skills/dev-cycle/SKILL.md:1586-1595`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe2.txt`

---

## Claim 25: "a `capped-` keep-or-drop entry for a brief, or a fix brief's `approve-STEM` entry [land after this test and are not tested]"

**Location:** `skills/dev-cycle/SKILL.md:1441-1443`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers order of steps 9 and 10; not whether such an entry could be high stakes.
**Legibility-target:** for-orchestrator-synthesis

The fix brief and entry are written after the check ends, in step 10 (`skills/dev-cycle/SKILL.md:1636-1641`), after step 9's reader test.

**Evidence:** `skills/dev-cycle/SKILL.md:1441-1443`, `skills/dev-cycle/SKILL.md:1636-1641`

---

## Claim 26: ""merge" alone being [1], and "go" on an `approve-STEM` entry ... The batch answers only entries of the kind that block listed"

**Location:** `skills/dev-cycle/SKILL.md:1515-1521`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement of the batch rule with the Final message's blocks, and why "go" must be translated in session; `--answered` does not check how an ID was reached.
**Legibility-target:** for-orchestrator-synthesis

The Final message lists merge entries "as one block, and several open `approve-STEM` entries as another" (`skills/dev-cycle/SKILL.md:1663`), one block per kind. A committed `Q-130: go` read `unrecognized`, matching the text's reason for translating labels in session. Executed: `timeout 400 bash run2.sh` (runs `bats zz-probe.bats` in a throwaway `git archive` copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:28:18Z.

**Evidence:** `skills/dev-cycle/SKILL.md:1514-1524`, `skills/dev-cycle/SKILL.md:1662-1664`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe2.txt`

---

## Claim 27: "start one background subagent (Agent tool, no isolation, `model: opus` whatever this session runs on, in every repo that uses this skill)"

**Location:** `skills/dev-cycle/SKILL.md:1597-1598`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the Agent tool takes `model` with the value `opus`; does not establish which quota it draws on.
**Legibility-target:** for-orchestrator-synthesis

The Agent tool's schema in this session lists `model` with `opus` among its values, taking precedence over the inherited model (paraphrased — no quote available because the schema is the harness's, not a repo file).

**Evidence:** `skills/dev-cycle/SKILL.md:1597-1599`

---

## Claim 28: "gets a fix brief now ... with its `approve-STEM` entry, whose question opens by saying that the health check failed; once the owner gives the go it takes the next free slot, ahead of all others"

**Location:** `skills/dev-cycle/SKILL.md:1637-1641`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate taking a new fix brief with its open entry, and the dispatch order; does not cover the edit of a landed record.
**Legibility-target:** for-orchestrator-synthesis

`--cycle-diff` printed `ok` on a new brief plus a new open entry. Step 10's order opens "first the fix brief that the newest `10.` line" names (`skills/dev-cycle/SKILL.md:1581-1583`). Executed: `timeout 400 bash run2.sh` (runs `bats zz-probe.bats` in a throwaway `git archive` copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:28:18Z.

**Evidence:** `skills/dev-cycle/SKILL.md:1581-1584`, `skills/dev-cycle/SKILL.md:1636-1641`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe2.txt`

---

## Claim 29: "its [2] "dropped next iteration" ... or an `approve-STEM` entry's [2] this iteration landed through `--answered` (step 7 acts on it next), one wakeup"

**Location:** `skills/dev-cycle/SKILL.md:1668-1683`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement of the label, the wakeup and step 7; with a disagreeing answers-file line the next iteration reads a skip instead (claim 19b).
**Legibility-target:** for-orchestrator-synthesis

Step 7 reads answers from "main's commit: an answer in a working tree is not seen until it lands" (`skills/dev-cycle/SKILL.md:1121-1122`), so a session [2] is read one iteration later; the Wait paragraph schedules it (`skills/dev-cycle/SKILL.md:1682-1684`).

**Evidence:** `skills/dev-cycle/SKILL.md:1121-1122`, `skills/dev-cycle/SKILL.md:1668`, `skills/dev-cycle/SKILL.md:1680-1684`

---

## Claim 30: "a slot is free for a failed check's fix brief that has its go and that step 10 can dispatch"

**Location:** `skills/dev-cycle/SKILL.md:1674-1675`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with step 10; not a go that arrives after the message.
**Legibility-target:** for-orchestrator-synthesis

Step 10 starts no first run without the item (`skills/dev-cycle/SKILL.md:1586-1589`), so waking at once for a brief with no go would do nothing.

**Evidence:** `skills/dev-cycle/SKILL.md:1586-1589`, `skills/dev-cycle/SKILL.md:1673-1677`

---

## Claim 31: "the gate reads the entry's two options as keep and drop and takes the edits [and the test holds the named wording]"

**Location:** `test/scripts/build-loop-orchestrator.bats:1902`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the new test against removal of each phrase its title names and three gate changes; it does not pin every new phrase (below).
**Legibility-target:** for-orchestrator-synthesis

The suite passes. Executed: `timeout 580 bats --jobs 4 test/scripts/build-loop-orchestrator.bats test/agents-gemini-sync.bats`, cwd the worktree, exit 0, 2026-12-29T00:24:33Z, 86 of 86 ok. With one phrase removed at a time, the new test fails for the go, both options, no-hold, no-item, spend, opus and both step 5 phrases, and it fails when `[1]` or `[2]` maps elsewhere or `--answered` is ignored. The phrases it does not notice include "replaces any answer line the entry holds", the `noted` exception, the "go" label, the approve block and the [2] wakeup; the batch rule, the fix brief's go and the Wait phrase are pinned by edited older tests (`test/scripts/build-loop-orchestrator.bats:478`, `:890`, `:905`). Executed: `timeout 580 bash run.sh` (mutations, each on a throwaway copy of 2db38759), cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/`, exit 0, 2026-12-29T00:25:46Z.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1902-1935`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/probe.txt`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/suite.txt`

---

## Claim 32: "the paragraph sits outside the block the brief convention is fingerprinted from"

**Location:** `test/scripts/build-loop-orchestrator.bats:1905`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that no convention fingerprint moved; not future edits.
**Legibility-target:** for-orchestrator-synthesis

Executed: `timeout 300 bats test/scripts/convention-migrations.bats`, cwd the worktree, exit 0, 2026-12-29T00:28Z (15 of 15 ran, none failing); that suite fails on a changed fingerprint with no registry line, and this branch changes no file under `scripts/` (paraphrased — no quote available because it is the absence of a diff).

**Evidence:** `scripts/lib/migrations.sh:6-14`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1/mig.txt`

---

## Claim 33: "[Override rows 1 to 6: A3, A7, C1, C2, C3, C4 and their reasons]"

**Location:** `docs/reviews/override-log.md:1278-1283`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each stated reason that the repo can show; "The owner is told in the hand-off" is a future act and is not covered.
**Legibility-target:** for-orchestrator-synthesis

A3: "A different goal is not a rewrite", and step 8's rules "never turn `Policy: review` into `self-merge`" (step 7's wrong-brief bullet). A7: claim 6. C1: step 10 reads the item and the answer. C2: the template is a fingerprinted source, "record, step 9's record template" (`scripts/lib/migrations.sh:10`). C3: 6d147331 sets "model `opus`" in the skill. C4: onboarding step 13 (`workflows/codebase-onboarding.md:447`) names no go, and the branch touches no `workflows/` file.

**Evidence:** `docs/reviews/override-log.md:1278-1283`, `scripts/lib/migrations.sh:6-14`, `workflows/codebase-onboarding.md:447-460`

---

## Claim 34: "Commit 391df3ad says the change differs from the proposal "in one place"; it differs in several ...; the next commit lists them"

**Location:** `docs/reviews/override-log.md:1284`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that 1a25e7b6 lists differences; its list is not exhaustive (the brainstorm request narrowed to in-session is in its own bullet).
**Legibility-target:** for-orchestrator-synthesis

1a25e7b6: "besides leaving out [2] hold, the text differs from the proposal in needing the go on the brief's Applied: line, in its rules for a note after [1]", and three more.

**Evidence:** commit 1a25e7b6, commit 391df3ad, commit 6d147331

---

## Claim 35a: "Rebuilds 6d147331 on current main ... The one-slot setting already landed by hand at 71d9cbf3 ... a [2] drop closes the brief through step 7 ... A failed health check's fix brief, newer than the proposal, waits for the go too. The revisit watch Q-497 is closed here"

**Location:** commit 391df3ad
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each named fact; the batch coverage it states was completed only in 1a25e7b6 (rubric A5).
**Legibility-target:** for-orchestrator-synthesis

The fix-brief text entered at 88904037 on 2026-12-23, after the proposal's 2026-12-16 (paraphrased — no quote available because it is `git log -S` output); the rest is in claims 1, 3, 8 and 18.

**Evidence:** commit 391df3ad, commit 6d147331, commit 88904037

---

## Claim 35b: "Differs from the proposal in one place: no "[2] hold" option"

**Location:** commit 391df3ad
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of differences; settled as rubric A9 (Won't-Fix), whose reason holds.
**Legibility-target:** for-author

It also differs in the `Applied:` item, the note rules, where hand-written briefs' entries are filed, the fix brief and the [2] wakeup, as 1a25e7b6 says. The commit message cannot change; the next commit corrects it.

**Evidence:** commit 391df3ad, commit 1a25e7b6

---

## Claim 36: "A note under an answers-file [1] is read; a note that cannot be applied, or any answer but [1] or [2], leaves the entry to be read again ... Approve entries have their own batch block and session labels. A brainstorm is asked for in session only ... [and the five differences]"

**Location:** commit 1a25e7b6
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each bullet against HEAD and each difference against 6d147331; not that these close every gap (claim 19b is left).
**Legibility-target:** for-orchestrator-synthesis

See claims 12, 16, 19a and 26. The proposal has "or in session: an `--answered` ID" with no `Applied:` item, files old briefs' entries in step 10, and has no fix brief (paraphrased — no quote available because the comparison spans several hunks of 6d147331).

**Evidence:** commit 1a25e7b6, commit 6d147331

---

## Claim 37a: "name the approve entry's exception in the Applied: rule"

**Location:** commit 2db38759
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one-line diff.
**Legibility-target:** for-orchestrator-synthesis

The commit adds "An `approve-STEM` entry's `unrecognized` answer gets no item (above)." (`skills/dev-cycle/SKILL.md:1196`).

**Evidence:** `skills/dev-cycle/SKILL.md:1196`

---

## Claim 37b: "Found by the fix-drift check."

**Location:** commit 2db38759
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers only that no committed record of that check run was found; does not suggest it is false.
**Legibility-target:** for-orchestrator-synthesis

No file on the branch records the run (paraphrased — no quote available because the claim covers absence of a record). Its output would be needed.

**Evidence:** commit 2db38759

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 17** (`skills/dev-cycle/SKILL.md:1176-1178`): "starts the brief in the same iteration" needs "when a slot is free and `--check-answer` prints `keep`"; the label "go, in session: started" (`skills/dev-cycle/SKILL.md:1668`) has the same gap.
- **Claim 19b** (`skills/dev-cycle/SKILL.md:1180-1182`): the session answer replaces the entry's line, but an answers-file line that reads another option still makes `--check-answer` print a skip, so the plain [1] or [2] the bullet asks for has no effect until that line changes.
- **Claim 35b** (commit 391df3ad): more than one difference from the proposal; settled as rubric A9.

### Unverifiable
- **Claim 37b** (commit 2db38759): the fix-drift check's output would be needed.

## Goal-Alignment Note

- **Answers the request:** yes. Every checkable claim found in the diff, the seven override rows and the three commit messages has a verdict, and each point the brief named was checked against the code that exercises it.
- **Out of scope, not done:** no code quality, design or security judgment; settled rubric rows were checked only for a false reason, and none was found.
- **Assumptions:** the gate was tested from this branch's copy, which the branch does not change against main; the installed image's copy was not compared. "Verified" on skill text means the text agrees with itself and the scripts, not that a session follows it.
