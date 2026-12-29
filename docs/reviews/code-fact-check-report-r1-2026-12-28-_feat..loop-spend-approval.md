# Code Fact-Check Report

**Commit:** 2f16eca3
**Repository:** /workspace/.worktrees/wt-loop-spend-approval (claude-workflows)
**Scope:** `main...feat/loop-spend-approval`, full branch without `docs/reviews/` (its override-log rows included), and the four commit messages; last confirming pass, replicate 1
**Checked:** 2026-12-28
**Total claims checked:** 38
**Summary:** 35 verified, 1 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Raw output of the executed checks is under `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/` (the brief allows no other file in the repo). Line numbers are HEAD's. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "No build loop starts before the owner's go on its brief, one loop runs at a time, loops run on `opus`, each loop's spend is logged, and a brainstorm runs only when the owner asks ... One slot is this repo's setting; the rest applies in every repo that uses the skill"

**Location:** `docs/decisions/log.md:122`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that the skill text and settings state each of the five rules; does not establish that a script enforces the go (`--start` does not check it, a settled row).

Settings: `Build-loop slots: 1` (`docs/dev-cycle.md:9`). Go: "no build loop starts without their go" (`skills/dev-cycle/SKILL.md:122`). Model: "`model: opus` whatever this session runs on, in every repo that uses this skill" (`skills/dev-cycle/SKILL.md:1600`). Brainstorm: "it runs only when the user asks, in session" (`skills/dev-cycle/SKILL.md:746`). Spend: "`STEM spent: TOKENS tokens, TOOLS tools, MINUTES min`" (`skills/dev-cycle/SKILL.md:887`). The two briefs still in `docs/working/briefs/` both read `Status: done`, so no brief dispatched before this rule is open.

**Evidence:** `docs/dev-cycle.md:9`, `skills/dev-cycle/SKILL.md:122`, `skills/dev-cycle/SKILL.md:746`, `skills/dev-cycle/SKILL.md:887`, `skills/dev-cycle/SKILL.md:1600`

---

## Claim 2: "The proposal's `[2] hold` is left out: an unanswered entry already is the hold, and `--check-answer` reads `[2]` as drop"

**Location:** `docs/decisions/log.md:122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the proposal's option list and the reader's mapping of `[2]`; does not establish anything about prose answers.

6d147331 lists "**[1] go** (step 10 starts it), **[2] hold** (it stays open and waiting) and **[3] drop**" (its `skills/dev-cycle/SKILL.md` step 8). The reader: `if (substr(s, 1, 3) == "[2]") return "drop"` (`scripts/lib/dev-cycle-read.sh:1173`; excerpt is one line of OPTION_AWK's option function — read). The run printed `drop Q-130` and `drop Q-160`. Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.sh`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3` (the script makes and enters its own `mktemp -d` repo), exit 0, 2026-12-29T00:40:25Z.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1173`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.txt`

---

## Claim 3: "replacing the `[3] for now` of 2026-12-22; S10 as reworded at 8551227f puts the owner's attention on approving which work gets built. The slot line landed by hand at 71d9cbf3"

**Location:** `docs/decisions/log.md:122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the three references; does not establish the row's go-back rationale, which is opinion.

"Q-493: [3] for now; this week is double usage with a free reset, we can revisit on 12/27" (`docs/working/questions-archive.md:16574`; the answer is recorded in `docs/working/cycles/cycle-2026-12-22.md:140`). 8551227f's diff has "S10: Spend the user's attention where it steers the most: approving and prioritizing which work gets built." 71d9cbf3's diff has `-Build-loop slots: 3` / `+Build-loop slots: 1`.

**Evidence:** `docs/working/questions-archive.md:16574`, `docs/working/cycles/cycle-2026-12-22.md:140`, `docs/constraints.md`, commits 8551227f and 71d9cbf3

---

## Claim 4: "No loop starts until you answer its brief's `approve-STEM` entry with `[1] go` (Q-493 [1]: loops spend your quota); a brief waiting on that keeps its slot. The queue counts open briefs whose loop is absent (not yet dispatched) or working, plus those sent back"

**Location:** `docs/dev-cycle.md:41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the skill's slot count and first-run rule; does not establish that each later run of a brief is asked about (one go covers all runs up to the cap).

The skill counts "open briefs whose loop step 7 read as absent (one waiting on its go included) or working, plus those it sends back to a loop" (`skills/dev-cycle/SKILL.md:1211-1212`), and gates "a brief's first run (DISPATCHED 0, absent or not)" (`skills/dev-cycle/SKILL.md:1588`).

**Evidence:** `docs/dev-cycle.md:39-45`, `skills/dev-cycle/SKILL.md:1209-1215`, `skills/dev-cycle/SKILL.md:1588-1591`

---

## Claim 5: "Step 5 reads these when it brainstorms, which it does only when you ask"

**Location:** `docs/dev-cycle.md:83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers step 5's trigger; does not establish what an iteration does with the offer.

"it runs only when the user asks, in session." (`skills/dev-cycle/SKILL.md:746`) and "Not asked: nothing runs" (`skills/dev-cycle/SKILL.md:760`).

**Evidence:** `skills/dev-cycle/SKILL.md:745-763`

---

## Claim 6: "`questions.sh counts` puts each `approve-STEM` entry ... under 'real choice' ... an `approve` class in `ask_class` in `scripts/questions.sh` (the gate's own code)"

**Location:** `docs/roadmap.md:101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the class an `approve-` slug gets and that the file is gate code; does not establish how a new class should be reported.

`ask_class` names `merge-*`, then `stopped-*` or `blocked-*`, `else printf 'real choice'; fi` (`scripts/questions.sh:949-951`), and waits are kept per class, `waits[$class]=...` (`scripts/questions.sh:1035`; excerpt ends :1035; enclosing `cmd_counts()` continues — read to its table). `GATE_CODE` matches `^scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh$` (`scripts/lib/dev-cycle-read.sh:1065`).

**Evidence:** `scripts/questions.sh:946-952`, `scripts/questions.sh:1019-1035`, `scripts/lib/dev-cycle-read.sh:1065`

---

## Claim 7: "2026-12-28: the owner chose [1] (`docs/human-author/direction-12-28-26.txt`), so the unit on `feat/loop-spend-approval` replaces this Idea: a brainstorm only on request, and the owner's go before each loop"

**Location:** `docs/roadmap.md:137`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the citation and what the unit does; does not establish that the Idea line has been retired from Ideas (it has not, by design until the merge).

The file reads "This week: one unit only, brief approval (Q-493 [1]): rebuild commit 6d147331" (`docs/human-author/direction-12-28-26.txt:1`).

**Evidence:** `docs/human-author/direction-12-28-26.txt:1`

---

## Claim 8: "Q-497: met — the owner answered before the cycle asked: `docs/human-author/direction-12-28-26.txt` (8551227f, 2026-12-28) says 'brief approval (Q-493 [1])', and 71d9cbf3 set one slot"

**Location:** `docs/working/watching.md:570`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the quoted words, both commits, and that the closed entry and index line pass the structure check; does not establish the watch's cost figures, which were never gathered.

Quote and commits as in Claims 3 and 7. `scripts/questions.sh check` printed "✓ questions: structure valid, indexes current". Executed: `timeout 100 scripts/questions.sh check`, cwd `/workspace/.worktrees/wt-loop-spend-approval`, exit 0, 2026-12-29T00:38Z.

**Evidence:** `docs/working/watching.md:63`, `docs/working/watching.md:568-577`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/qcheck.txt`

---

## Claim 9: "Seven rows for `feat/loop-spend-approval`, among them 'step 10 reads the go from main twice', 'a template edit needs a migration registry line in gate code' and '`ask_class` counts `approve-` entries as 'real choice''"

**Location:** `docs/reviews/override-log.md:1278-1284`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the code facts the rows cite and their match with the rubric's rows A3, A7, A9 and C1 to C4; does not establish "the owner is told in the hand-off", which happens later.

Twice: "its `Applied:` line holds ... `Q-NNN=go` and `--check-answer Q-NNN` prints `keep`" (`skills/dev-cycle/SKILL.md:1589-1590`). Registry: "A change to one of those sources changes its fingerprint, and the test fails until the change adds a registry line" (`scripts/lib/migrations.sh:11-13`), record's source being step 9's template, and `^scripts/lib/` is in `GATE_CODE` (`scripts/lib/dev-cycle-read.sh:1065`). A rewrite keeps the goal, the policy and the count: "never turn `Policy: review` into `self-merge`", "so the cap still counts" (`skills/dev-cycle/SKILL.md`, step 7, wrong-brief bullet).

**Evidence:** `skills/dev-cycle/SKILL.md:1588-1591`, `scripts/lib/migrations.sh:6-13`, `scripts/lib/dev-cycle-read.sh:1065`

---

## Claim 10: "new seeds count toward the signal on which the cycle offers a brainstorm, and a brainstorm, which runs only when the owner asks, moves surviving ideas to the roadmap's Ideas"

**Location:** `guides/harness-feedback.md:143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers step 5's text; does not establish the digest's seed count itself, which this branch leaves unchanged.

"10+ ideas seeded since the last brainstorm" is a signal (`skills/dev-cycle/SKILL.md:754`), and "offers a brainstorm in one line" (`skills/dev-cycle/SKILL.md:761`).

**Evidence:** `skills/dev-cycle/SKILL.md:745-770`

---

## Claim 11: "the cycle's next iteration adds its In flight line to `docs/roadmap.md` and files an `approve-STEM` question for it, as it does for a brief it wrote itself; once you answer `[1] go` and a loop slot is free, it dispatches a build loop"

**Location:** `guides/parallel-sessions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers a hand-written brief with a readable `Branch:` line; does not establish the case where `--status` skips the brief.

"A brief already in the queue with DISPATCHED 0 and no such entry (written or started by hand, say) gets one here too, however full the queue" (`skills/dev-cycle/SKILL.md:1275-1277`). An absent brief reads DISPATCHED 0: `disp=0` is the default in `status_fields` (`scripts/build-loop.sh:1319`; excerpt is one line; the function continues to :1360 — read).

**Evidence:** `skills/dev-cycle/SKILL.md:1273-1283`, `scripts/build-loop.sh:1318-1360`

---

## Claim 12: "So is the owner's quota: no build loop starts without their go (step 8, **The owner's go**)"

**Location:** `skills/dev-cycle/SKILL.md:122`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that the named paragraph exists and that both start routes sit under the first-run rule; does not establish script enforcement.

The heading is at `skills/dev-cycle/SKILL.md:1273`. The first-run bullet precedes both `--start` and `--prompt`: "a brief's first run (DISPATCHED 0, absent or not) starts only when ..." (`skills/dev-cycle/SKILL.md:1588`), then "absent: `--start BRIEF`; any other: `--prompt BRIEF --steal`" (`skills/dev-cycle/SKILL.md:1592`).

**Evidence:** `skills/dev-cycle/SKILL.md:122`, `skills/dev-cycle/SKILL.md:1273`, `skills/dev-cycle/SKILL.md:1588-1592`

---

## Claim 13: "it runs only when the user asks, in session. These are signals ... (the digest's section 7 prints the counts and dates ...) ... Not asked: nothing runs; the `5.` line reads `not due`, naming each signal that holds"

**Location:** `skills/dev-cycle/SKILL.md:746-761`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the digest's Step 5 block and the record template's value; does not establish any parser of the `5.` line (none found).

The digest prints `echo "Step 5 (brainstorm triggers; the thresholds are the skill's; ..."` (`scripts/dev-cycle.sh:713`), and the template reads "5. brainstorm: <ran: trigger / not due>" (`skills/dev-cycle/SKILL.md:1474`).

**Evidence:** `scripts/dev-cycle.sh:713`, `skills/dev-cycle/SKILL.md:1474`

---

## Claim 14: "`STEM spent: TOKENS tokens, TOOLS tools, MINUTES min`, from the notification's usage figures (one it lacks reads `?`) ... The figure is the loop's own: it may leave out the agents the loop started"

**Location:** `skills/dev-cycle/SKILL.md:886-890`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that a missing figure has a defined value (`?`); does not establish which figures Claude Code's task notification carries, or whether nested agents are in them.

The notification is built by Claude Code, not this repo. The repo records only that token use was reported for some loops: "the four whose use was reported spent about 187,000, 288,000, 327,000 and 330,000 tokens, not counting the review agents they started" (`docs/working/questions-archive.md:16580`). The text is hedged on both open points, so nothing breaks if a figure is absent. To verify: read one build loop's notification.

**Evidence:** `docs/working/questions-archive.md:16580`

---

## Claim 15: "this is for blocked, stopped and capped entries only, never a merge or `approve-STEM` entry, each found by its heading"

**Location:** `skills/dev-cycle/SKILL.md:1119`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers how each step finds the entry; does not establish uniqueness of a slug across renamed briefs.

Step 8 looks the entry up by slug: "unless WT's questions files hold one with that slug, open or answered" (`skills/dev-cycle/SKILL.md:1275`), STEM being a brief file name used once ("a file name no brief has used before", step 8).

**Evidence:** `skills/dev-cycle/SKILL.md:1119`, `skills/dev-cycle/SKILL.md:1275`

---

## Claim 16: "An `approve-STEM` entry (step 8), read every iteration until the brief's first run starts, its ID on `Applied:` or not: `keep` is the go, item `Q-NNN=go` ... `drop` closes the brief as step 6's check does, replacing a `go` item"

**Location:** `skills/dev-cycle/SKILL.md:1173-1179`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a go from an answers file or in session, a [2] after it, the replaced item and the closed brief through `--cycle-diff`; does not establish the case where an answers file disagrees (Claim 18).

A file go read `keep Q-130 from docs/human-author/answers-2026-10-02.txt:1`; its close and `Applied: Q-130=go` passed `--cycle-diff --file-answered Q-130` (`ok`). A [2] on an entry already archived passed `--cycle-diff --answered Q-160` (`ok`) and read `drop Q-160`. `Applied: Q-130=go` changed to `Q-130=drop`, with the brief moved to `closed/`, passed (`ok`), and `--status` read `dropped`. Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.sh`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3` (the script makes and enters its own `mktemp -d` repo), exit 0, 2026-12-29T00:40:25Z.

**Evidence:** `skills/dev-cycle/SKILL.md:1173-1183`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.txt`

---

## Claim 17: "text after the option, and in an answers file the lines under it before the next `Q-` line, are a note that changes the brief ... A go given in session is applied as its answer is written, note and item together, so step 9 lands them and step 10 can start the brief in the same iteration"

**Location:** `skills/dev-cycle/SKILL.md:1174-1178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers that such an answer still reads as the go, and that entry, item and brief edit land together before `--start`; does not establish that a note is understood correctly.

With `Q-130: [1]` and "only the docs half" under it the reader printed `keep`, so the note must be read by the cycle, as the text says. The brief edit, item and closed entry landed in one `ok` diff. In case D a session go landed with its item, then `--start` printed `dispatched 1`. Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.sh`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3` (the script makes and enters its own `mktemp -d` repo), exit 0, 2026-12-29T00:40:25Z.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1575-1702`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.txt`

---

## Claim 18: "Given in session, that replaces any answer line the entry holds; an answers file's line that reads another option still makes `--check-answer` skip, so name its PATH:LINE and ask the owner to change that line too"

**Location:** `skills/dev-cycle/SKILL.md:1181-1183`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a file [1] against a session [2], the reverse order, a file line in prose, and the repair; does not establish who notices beyond the final message, which is the named observer.

`if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]; then echo "skip $a: its entry in $where reads $hit but $src reads $fr"; return; fi` (`scripts/lib/dev-cycle-read.sh:1695`; one line of the function — read to its end). The run: `skip Q-130: its entry in docs/working/questions.md reads drop but docs/human-author/answers-2026-10-02.txt:1 reads keep`; after the owner's line became [2], or prose, `drop Q-130`. A file line in prose does not block a session [1] (`keep Q-140`), which matches "another option". Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.sh`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3` (the script makes and enters its own `mktemp -d` repo), exit 0, 2026-12-29T00:40:25Z.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1575-1702`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.txt`

---

## Claim 19: "Any other answer, or a note you cannot apply, starts nothing and gets no `Applied:` item: the entry stays as it is ... An `approve-STEM` answer that starts nothing gets no item (above)"

**Location:** `skills/dev-cycle/SKILL.md:1179-1181`, `skills/dev-cycle/SKILL.md:1198`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers consistency of the two passages and that an unapplied answer is read again; does not establish handling of a brief `--status` skips.

`Q-140: go` in an answers file printed `unrecognized Q-140 from docs/human-author/answers-2026-10-03.txt:1` and the entry stayed open; a later session [1] landed over it (`ok`, then `keep Q-140`). The general rule at `skills/dev-cycle/SKILL.md:1196-1197` maps `unrecognized` to `noted`, and the next sentence makes the exception. Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.sh`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3` (the script makes and enters its own `mktemp -d` repo), exit 0, 2026-12-29T00:40:25Z.

**Evidence:** `skills/dev-cycle/SKILL.md:1173-1198`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.txt`

---

## Claim 20: "**absent**: not dispatched yet; step 10 takes it once it has the owner's go"

**Location:** `skills/dev-cycle/SKILL.md:912`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers agreement with step 10's first-run bullet; does not establish slot availability.

"starts only when, on the default branch, its `Applied:` line holds its `approve-STEM` entry's `Q-NNN=go`" (`skills/dev-cycle/SKILL.md:1588-1589`).

**Evidence:** `skills/dev-cycle/SKILL.md:912`, `skills/dev-cycle/SKILL.md:1588-1591`

---

## Claim 21: "quota the loop will spend (it is spent before the entry is filed, so no answer to the entry can stop it; the brief's `approve-STEM` entry asks about it before the loop starts)"

**Location:** `skills/dev-cycle/SKILL.md:1258-1259`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the order of the two entries; does not establish quota spent on later runs, which the one go covers.

The merge entry is filed at step 7 for a `ready` branch, after the loop; the approve entry is filed "in the iteration that writes it" (`skills/dev-cycle/SKILL.md:1274`), and step 10 waits on it (`skills/dev-cycle/SKILL.md:1588`).

**Evidence:** `skills/dev-cycle/SKILL.md:1255-1260`, `skills/dev-cycle/SKILL.md:1274`, `skills/dev-cycle/SKILL.md:1588`

---

## Claim 22: "A brief already in the queue with DISPATCHED 0 and no such entry (written or started by hand, say) gets one here too, however full the queue"

**Location:** `skills/dev-cycle/SKILL.md:1275-1277`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers absent, working and blocked hand-run briefs, and one sent back; does not establish a brief whose `Dispatched:` line was lost, which also reads 0 and keeps its earlier go.

A hand-made branch printed `... feat/z working ... 0`, then with a marker `... feat/z blocked ... 0`. A blocked, stopped or ready brief is outside the queue until step 7 sends it back, which step 8 counts ("plus those it sends back to a loop", `skills/dev-cycle/SKILL.md:1212`); it then gets the entry in that iteration, and the redispatch item at its tip keeps it for step 10 until the go. No state is left without a route. Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.sh`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3` (the script makes and enters its own `mktemp -d` repo), exit 0, 2026-12-29T00:40:25Z.

**Evidence:** `skills/dev-cycle/SKILL.md:1209-1215`, `skills/dev-cycle/SKILL.md:1273-1283`, `scripts/build-loop.sh:1318-1360`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.txt`

---

## Claim 23: "nothing starts and the brief keeps its slot, so with every slot held that way no other work is offered ... One go covers every run of the brief up to the cap"

**Location:** `skills/dev-cycle/SKILL.md:1278-1283`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers new work from Now and Next, and later runs; does not establish that a failed check's fix brief is held back (it is written however full the queue).

New items are taken only "while the queue is shorter than `--settings`' `slots` line" (`skills/dev-cycle/SKILL.md:1210`). Later runs have DISPATCHED 1 or more, outside the first-run bullet; `DISPATCH_CAP=4` (`scripts/build-loop.sh`, above `steal`).

**Evidence:** `skills/dev-cycle/SKILL.md:1209-1215`, `skills/dev-cycle/SKILL.md:1588`, `scripts/build-loop.sh:2207`

---

## Claim 24: "Step 10's entries land after this test and are not tested: ... or a fix brief's `approve-STEM` entry"

**Location:** `skills/dev-cycle/SKILL.md:1444-1445`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the order of steps 9 and 10; does not establish whether such an entry would count as high stakes.

The reader test runs before the record's last write in step 9; the fix brief is written in step 10, "with its `approve-STEM` entry" (`skills/dev-cycle/SKILL.md:1642`).

**Evidence:** `skills/dev-cycle/SKILL.md:1442-1445`, `skills/dev-cycle/SKILL.md:1639-1643`

---

## Claim 25: "A merge or `approve-STEM` entry's answer counts only when the user's own message names its ID and an option ... The batch answers only merge entries that block listed, never a later one or one a range reaches past it, nor answers a [4] or an `approve-STEM` entry, whose own ID each go names"

**Location:** `skills/dev-cycle/SKILL.md:1517-1523`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers agreement between step 9's session rule, the Final message's block and range rule, and the answers-file range reader; does not establish that a script stops a session from batching a go.

The Final message offers a range "only when it spans no other open entry" (`skills/dev-cycle/SKILL.md:1666`), so an offered range never reaches a go. The answers-file reader is separate and does span one: `Q-150..151: [1]` over an approve and a merge entry printed `keep Q-150 from ...:1` and `keep Q-151 from ...:1`. Step 9's rule is about session words, so the two do not contradict. Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.sh`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3` (the script makes and enters its own `mktemp -d` repo), exit 0, 2026-12-29T00:40:25Z.

**Evidence:** `skills/dev-cycle/SKILL.md:1517-1527`, `skills/dev-cycle/SKILL.md:1663-1667`, `scripts/lib/dev-cycle-read.sh:1575-1702`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.txt`

---

## Claim 26: "a brief's first run (DISPATCHED 0, absent or not) starts only when, on the default branch, its `Applied:` line holds its `approve-STEM` entry's `Q-NNN=go` and `--check-answer Q-NNN` prints `keep`"

**Location:** `skills/dev-cycle/SKILL.md:1588-1591`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what `--status`, `--start`, `--prompt` and `--check-answer` report in each state; does not establish enforcement by `--start` or `--prompt`, which started a brief with no go (a settled row).

Before a start `--status` printed `... absent - - 0`; `--start` on it printed `dispatched 1`. On a hand-made blocked branch `--start` refused ("its branch feat/z exists; --prompt re-dispatches it") and `--prompt --steal` printed `dispatched 1`, so "absent or not" is needed and right. A later disagreeing file line printed `skip`, not `keep`, so the brief would not start. Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.sh`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3` (the script makes and enters its own `mktemp -d` repo), exit 0, 2026-12-29T00:40:25Z.

**Evidence:** `skills/dev-cycle/SKILL.md:1588-1597`, `scripts/build-loop.sh:2256-2298`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.txt`

---

## Claim 27: "start one background subagent (Agent tool, no isolation, `model: opus` whatever this session runs on ...)"

**Location:** `skills/dev-cycle/SKILL.md:1599-1600`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that the Agent tool takes a `model` value `opus`; does not establish which model version it resolves to.

The Agent tool in this session lists `model` with the values sonnet, opus, haiku and fable (paraphrased — no quote available because the tool schema is not a repo file).

**Evidence:** `skills/dev-cycle/SKILL.md:1599-1600`

---

## Claim 28: "with its `approve-STEM` entry, whose question opens by saying that the health check failed; once the owner gives the go it takes the next free slot, ahead of all others"

**Location:** `skills/dev-cycle/SKILL.md:1642-1643`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers agreement with step 10's fill order, the first-run rule and the Wait paragraph; does not establish how soon the owner answers.

Fill order: "first the fix brief that the newest `10.` line ... names, while it is open and absent or sent back" (`skills/dev-cycle/SKILL.md:1584-1585`). Wait: "a slot is free for a failed check's fix brief that has its go and that step 10 can dispatch" (`skills/dev-cycle/SKILL.md:1676-1677`), so an unanswered fix brief does not restart the cycle at once.

**Evidence:** `skills/dev-cycle/SKILL.md:1583-1586`, `skills/dev-cycle/SKILL.md:1639-1643`, `skills/dev-cycle/SKILL.md:1675-1677`

---

## Claim 29: "an `approve-STEM` entry's [1] 'go, in session', saying whether step 10 started the loop or why not, and its [2] 'dropped next iteration' ... or an `approve-STEM` entry's [2] this iteration landed through `--answered` (step 7 acts on it next), one wakeup"

**Location:** `skills/dev-cycle/SKILL.md:1670`, `skills/dev-cycle/SKILL.md:1685`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers agreement of the Final message, the Wait paragraph and step 7; does not establish the wakeup tool's behaviour.

Only a go is "applied as its answer is written" (`skills/dev-cycle/SKILL.md:1177`); a [2] is read by `--check-answer` from the default branch, so it takes effect in the next iteration. A go that found no free slot has a running loop, whose end starts the next iteration ("with a loop running, the next iteration starts when one finishes", `skills/dev-cycle/SKILL.md:1677`).

**Evidence:** `skills/dev-cycle/SKILL.md:1176-1179`, `skills/dev-cycle/SKILL.md:1670`, `skills/dev-cycle/SKILL.md:1675-1688`

---

## Claim 30: "The new test's title: 'SKILL.md starts no build loop before the owner's go ... the gate reads the entry's two options as keep and drop and takes the edits'"

**Location:** `test/scripts/build-loop-orchestrator.bats:1902`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the 30 pinned phrases and two reader behaviours, each removed in turn; does not establish cover for new wording the test does not name, such as the step 5 offer or the final message's [2] label.

The test passes at HEAD. All 30 phrases, replaced one at a time in a copy of the skill, made it fail (`killed`, 30 of 30). So did a reader that maps `[2]` to `done`, and one without the conflict skip. Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/mut.sh`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3` (the script works on a `git archive HEAD` copy in its own `mktemp -d`), exit 0, 2026-12-29T00:39:12Z. The whole file, with the migrations suite, also passes: `timeout 580 bats -j 8 test/scripts/build-loop-orchestrator.bats test/scripts/convention-migrations.bats`, cwd `/workspace/.worktrees/wt-loop-spend-approval`, plan `1..95`, 95 ok, exit 0.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1902-1940`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/mut.txt`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/suite.txt`

---

## Claim 31: "the paragraph sits outside the block the brief convention is fingerprinted from"

**Location:** `test/scripts/build-loop-orchestrator.bats:1905`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the current fingerprint; does not establish the other conventions' future edits.

The brief source is the text from "For each, write `docs/working/briefs/" to the line ending "a loop's merge changes" (`scripts/lib/migrations.sh`, `conv_source`, `brief)` case), which ends before `skills/dev-cycle/SKILL.md:1273`. Executed: `bash scripts/lib/migrations.sh check`, cwd `/workspace/.worktrees/wt-loop-spend-approval`, exit 0, 2026-12-29T00:40Z, no output; `convention-migrations.bats` passes in the suite run.

**Evidence:** `scripts/lib/migrations.sh:75-110`, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/suite.txt`

---

## Claim 32: "The three edited phrases in older tests (review-by-choice reasons, the Wait paragraph, the fix brief)"

**Location:** `test/scripts/build-loop-orchestrator.bats:550`, `test/scripts/build-loop-orchestrator.bats:890`, `test/scripts/build-loop-orchestrator.bats:905`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers that they match the skill at HEAD; does not establish more than wording.

All three cases are in the passing suite run: plan `1..95`, 95 ok. Executed: `timeout 580 bats -j 8 test/scripts/build-loop-orchestrator.bats test/scripts/convention-migrations.bats`, cwd `/workspace/.worktrees/wt-loop-spend-approval`, exit 0, 2026-12-29.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/suite.txt`

---

## Claim 33: "Rebuilds 6d147331 ... Step 8 files one approve-STEM entry per brief; step 10 starts an absent brief only after its [1] go ... a batched answer covers approve entries ... A failed health check's fix brief, newer than the proposal, waits for the go too"

**Location:** commit 391df3ad (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the message against its own commit; does not establish HEAD, where 2f16eca3 openly reverses the batched answer.

At 391df3ad: "absent: `--start BRIEF`, only when, on the default branch, the brief's `Applied:` line holds ..." and "The batch answers only entries of those two kinds". The fix brief's text came with 88904037, and 6d147331's skill holds no "fix brief" (paraphrased — no quote available because the search returned nothing).

**Evidence:** commit 391df3ad, commit 88904037, commit 6d147331

---

## Claim 34: "Differs from the proposal in one place: no '[2] hold' option"

**Location:** commit 391df3ad (message)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count of differences; does not reopen the row, which is settled as Won't-Fix because the message cannot change.

The named difference is right, but it is not the only one: the next commit lists five more ("the text differs from the proposal in needing the go on the brief's Applied: line, in its rules for a note after [1], in filing hand-written briefs' entries at step 8, in holding fix briefs for the go, and in a wakeup after a [2]"). Precise version: one option is left out, and several rules are added.

**Evidence:** commit 391df3ad, commit 1a25e7b6, commit 6d147331

---

## Claim 35: "A note under an answers-file [1] is read ... The go is tied to a brief's first run ... Approve entries have their own batch block and session labels. A brainstorm is asked for in session only. Corrects 391df3ad ..."

**Location:** commit 1a25e7b6 (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the message against its own commit; does not establish HEAD, where the separate batch block is gone (2f16eca3).

At 1a25e7b6: "text after the option, and lines under it before the next `Q-` line, are a note", "a brief's first run (absent, or DISPATCHED 0)", "and several open `approve-STEM` entries as another", "only when the user asks, in session." The five listed differences each hold against 6d147331's text, which files a missing entry in step 10 and has none of the other four.

**Evidence:** commit 1a25e7b6, commit 6d147331

---

## Claim 36: "name the approve entry's exception in the Applied: rule"

**Location:** commit 2db38759 (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the commit's one-line change; does not establish its wording at HEAD, which 2f16eca3 widened.

The diff adds "An `approve-STEM` entry's `unrecognized` answer gets no item (above)."

**Evidence:** commit 2db38759

---

## Claim 37: "Found by the fix-drift check"

**Location:** commit 2db38759 (message)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers nothing about the change itself, which is correct; does not establish how the gap was found.

No committed record of that run was found (paraphrased — no quote available because the claim is about a session's history). To verify: the session's transcript.

**Evidence:** commit 2db38759

---

## Claim 38: "An approve entry is read until its brief's first run starts, so a [2] after the go still closes the brief. When an answers file holds a line with another option, the cycle asks the owner to change that line ... A go takes no batched answer, and an ID range is offered for merges only when it spans no other open entry. This reverses 391df3ad's 'a batched answer covers approve entries' ... a range line the owner writes in an answers file is still read for every entry it spans, as before this branch"

**Location:** commit 2f16eca3 (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers each bullet and the range note at HEAD; does not establish a range over an entry not yet on main when the line was written, which the reader has always left out (row 24).

A [2] after a go read `drop` (Claim 16); a disagreeing file line read `skip` (Claim 18); a range read `keep` for both entries it spans (Claim 25). `git diff main...HEAD --stat -- scripts hooks` is empty, so the reader is as it was. Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.sh`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3` (the script makes and enters its own `mktemp -d` repo), exit 0, 2026-12-29T00:40:25Z.

**Evidence:** commit 2f16eca3, `/tmp/claude-1000/s/733115392223/scratchpad/fc-r1p3/probe.txt`

---

## Claims Requiring Attention

### Incorrect

None.

### Stale

None.

### Mostly Accurate

- **Claim 34** (commit 391df3ad (message)): "in one place" undercounts; the next commit lists the rest. Settled as Won't-Fix (rubric A9).

### Unverifiable

- **Claim 14** (`skills/dev-cycle/SKILL.md:886-890`): needs one build loop's task notification to be read; the text already says what to write when a figure is missing.
- **Claim 37** (`commit 2db38759 (message)`): needs the session's transcript; nothing depends on it.

## Goal-Alignment Note

- **Answers the question:** yes. Every checkable claim in the diff has a verdict. The pass 2 fixes (R1, A12 to A14, C7 to C10) hold, and no new contradiction was found between step 7, step 8, step 9's batch rule, step 10, the Final message and the Wait paragraph.
- **Success criterion:** met. Report at the given path, in the code-fact-check format, with a verdict and a Legibility-target on each claim.
- **Out of scope, not done:** design quality, settled rubric rows, and live runs of the dev cycle; the skill is instruction text, so its behaviour was checked only where a script reads or refuses what it tells a session to write.
- **Open:** what a build loop's task notification reports (Claim 14).
