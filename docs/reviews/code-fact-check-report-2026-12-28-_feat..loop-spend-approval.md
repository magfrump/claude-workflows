# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-loop-spend-approval (claude-workflows)
**Scope:** `main...HEAD` on feat/loop-spend-approval, without the review reports (override-log rows included), plus the four commit messages
**Checked:** 2026-12-28
**Commit:** 2f16eca3
**Replication:** k=3
**Total claims checked:** 44
**Summary:** 39 verified, 3 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`. Executed output is in the session scratchpad, because this pass may edit only this file.

---

## Claim 1: "No build loop starts before the owner's go on its brief, one loop runs at a time, loops run on `opus`, each loop's spend is logged, and a brainstorm runs only when the owner asks ... One slot is this repo's setting; the rest applies in every repo"

**Location:** `docs/decisions/log.md:122`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the skill text and settings instruct; does not establish that a session follows it, or that `--start` enforces it (it does not: rubric C1, Won't-Fix).
**Legibility-target:** for-author

`docs/dev-cycle.md:9` reads `Build-loop slots: 1`. The other four are in the shared skill: `no build loop starts without their go` (`skills/dev-cycle/SKILL.md:122`), `model: opus` (`:1600`), `STEM spent: TOKENS tokens` (`:887`) and `it runs only when the user asks, in session.` (`:746`). No open brief is grandfathered: both files left in `docs/working/briefs/` read `Status: done`.

**Evidence:** `docs/dev-cycle.md:9`, `skills/dev-cycle/SKILL.md:122`, `skills/dev-cycle/SKILL.md:746`, `skills/dev-cycle/SKILL.md:886-890`, `skills/dev-cycle/SKILL.md:1588-1600`

---

## Claim 2: "The proposal's `[2] hold` is left out: ... `--check-answer` reads `[2]` as drop"

**Location:** `docs/decisions/log.md:122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the option mapping for an `approve-STEM` entry; does not cover free-text answers.
**Legibility-target:** for-author

6d147331's message lists `[1] go, [2] hold, [3] drop`. In the probe an entry answered `[2]` printed `drop Q-130`. Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`, `scripts/lib/dev-cycle-read.sh:1575-1677`

---

## Claim 3: "Owner, `docs/human-author/direction-12-28-26.txt`: 'brief approval (Q-493 [1])', replacing the `[3] for now` of 2026-12-22; S10 as reworded at 8551227f ...; The slot line landed by hand at 71d9cbf3"

**Location:** `docs/decisions/log.md:122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotes, dates and commits; does not judge the go-back condition.
**Legibility-target:** for-author

The direction file says `one unit only, brief approval (Q-493 [1])`; Q-493's answer line is `[3] for now; this week is double usage`; the 8551227f diff replaces S10 with `Spend the user's attention where it steers the most: approving and prioritizing which work gets built`; 71d9cbf3 changes `-Build-loop slots: 3` to `+Build-loop slots: 1`.

**Evidence:** `docs/human-author/direction-12-28-26.txt:1`, `docs/working/questions-archive.md:16574`, `docs/constraints.md:31`, `docs/dev-cycle.md:9`

---

## Claim 4: "No loop starts until you answer its brief's `approve-STEM` entry with `[1] go` ...; a brief waiting on that keeps its slot. The queue counts open briefs whose loop is absent (not yet dispatched) or working, plus those sent back"

**Location:** `docs/dev-cycle.md:41-45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with steps 8 and 10; does not cover the owner starting a loop by hand.
**Legibility-target:** for-author

Step 8 counts `open briefs whose loop step 7 read as absent (one waiting on its go included) or working, plus those it sends back` (`skills/dev-cycle/SKILL.md:1211-1213`), and step 10 gates `a brief's first run` (`:1588`).

**Evidence:** `skills/dev-cycle/SKILL.md:1207-1214`, `skills/dev-cycle/SKILL.md:1588-1591`

---

## Claim 5: "Step 5 reads these when it brainstorms, which it does only when you ask"

**Location:** `docs/dev-cycle.md:83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 5 as written; does not cover other skills that read these sources.
**Legibility-target:** for-author

Step 5: `Not asked: nothing runs` and `Asked: read this cycle's signals, the idea log and the idea sources` (`skills/dev-cycle/SKILL.md:760-762`).

**Evidence:** `skills/dev-cycle/SKILL.md:743-771`

---

## Claim 6: "`questions.sh counts` puts each `approve-STEM` entry under 'real choice', so ... their waiting time cannot be read ... `ask_class` in `scripts/questions.sh` (the gate's own code)"

**Location:** `docs/roadmap.md:101`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers classification and gate-code membership; does not establish the size of the effect.
**Legibility-target:** for-author

`ask_class` tests `merge-*`, then `stopped-*` or `blocked-*`, `else printf 'real choice'` (`scripts/questions.sh:949-951`), and waits are pooled as `waits[$class]` (`:1035`). `GATE_CODE` holds `^scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh$` (`scripts/lib/dev-cycle-read.sh:1065`).

**Evidence:** `scripts/questions.sh:946-952`, `scripts/questions.sh:1034-1035`, `scripts/lib/dev-cycle-read.sh:1065`

---

## Claim 7: "2026-12-28: the owner chose [1] (...), so the unit on `feat/loop-spend-approval` replaces this Idea: a brainstorm only on request, and the owner's go before each loop"

**Location:** `docs/roadmap.md:137`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the owner's choice and the two behaviours; does not cover the Idea's own N-items setting, which was not built.
**Legibility-target:** for-author

The direction file names `Q-493 [1]`; the behaviours are at `skills/dev-cycle/SKILL.md:746` and `:1588`, both quoted above.

**Evidence:** `docs/human-author/direction-12-28-26.txt:1`, `skills/dev-cycle/SKILL.md:746`, `skills/dev-cycle/SKILL.md:1588`

---

## Claim 8: "Q-497: met — the owner answered before the cycle asked: ... (8551227f, 2026-12-28) says 'brief approval (Q-493 [1])', and 71d9cbf3 set one slot"

**Location:** `docs/working/watching.md:570`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the closing line, the index row and the entry's body being unchanged by the move; does not cover the promised cost figures, which the early answer made moot.
**Legibility-target:** for-author

The commit date of 8551227f is 2026-12-28 and both facts hold as quoted for row 99. A diff of removed against added lines differs only in the index row, `**Status:** OPEN` to `ANSWERED` and the new closing line (paraphrased — no quote available because the evidence is the absence of other diff lines). `timeout 60 bash scripts/questions.sh check`, cwd the worktree, exit 0, 2026-12-29T00:43Z, printed `✓ questions: structure valid, indexes current`; that one line is the whole output and was not saved to a file.

**Evidence:** `docs/working/watching.md:28`, `docs/working/watching.md:568-580`

---

## Claim 9: "new seeds count toward the signal on which the cycle offers a brainstorm, and a brainstorm, which runs only when the owner asks, moves surviving ideas to the roadmap's Ideas"

**Location:** `guides/harness-feedback.md:143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 5's signal and output; does not re-check the seeding path.
**Legibility-target:** for-author

`10+ ideas seeded since the last brainstorm` is a listed signal (`skills/dev-cycle/SKILL.md:754`), and `The surviving ideas go to the roadmap's Ideas` follows a run (`:766-767`).

**Evidence:** `skills/dev-cycle/SKILL.md:743-771`

---

## Claim 10: "the cycle's next iteration adds its In flight line ... and files an `approve-STEM` question for it, as it does for a brief it wrote itself; once you answer `[1] go` and a loop slot is free, it dispatches a build loop"

**Location:** `guides/parallel-sessions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a hand-written open brief with DISPATCHED 0 that is in the queue; does not cover one whose hand-started loop already handed off, which gets its question when it is sent back.
**Legibility-target:** for-author

Step 8: `A brief already in the queue with DISPATCHED 0 and no such entry (written or started by hand, say) gets one here too` (`skills/dev-cycle/SKILL.md:1275-1276`).

**Evidence:** `skills/dev-cycle/SKILL.md:1273-1284`, `skills/dev-cycle/SKILL.md:1588-1591`

---

## Claim 11: "no build loop starts without their go (step 8, **The owner's go**)"

**Location:** `skills/dev-cycle/SKILL.md:122`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every dispatch route in step 10 for a brief's first run, later runs being covered by the same go; does not establish enforcement in code (C1).
**Legibility-target:** for-author

`One go covers every run of the brief up to the cap` (`:1282`), and step 10's first bullet precedes both `--start` and `--prompt`: `(DISPATCHED 0, absent or not) starts only when` (`:1588`).

**Evidence:** `skills/dev-cycle/SKILL.md:1273-1284`, `skills/dev-cycle/SKILL.md:1580-1600`

---

## Claim 12: "it runs only when the user asks, in session ... the `5.` line reads `not due`, naming each signal that holds"

**Location:** `skills/dev-cycle/SKILL.md:746-761`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the record template, the light-pass rule and the digest; does not cover the template naming the offer (C2, Won't-Fix).
**Legibility-target:** for-author

The template line is `5. brainstorm: <ran: trigger / not due>` (`:1474`). The digest prints `Step 5 (brainstorm triggers; the thresholds are the skill's` (`scripts/dev-cycle.sh:713`).

**Evidence:** `skills/dev-cycle/SKILL.md:743-771`, `skills/dev-cycle/SKILL.md:1474`, `scripts/dev-cycle.sh:713-776`

---

## Claim 13: "`STEM spent: TOKENS tokens, TOOLS tools, MINUTES min`, from the notification's usage figures ... `Spent today: N tokens` ... The figure is the loop's own: it may leave out the agents the loop started"

**Location:** `skills/dev-cycle/SKILL.md:886-890`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what this repo has recorded about the notification's token figure; does not establish the figure's meaning in the installed Claude Code version, which was not measured here.
**Legibility-target:** for-author

The figures exist: the A8 ledger has columns `tokens | tool_uses | duration` (`runs/review-arms/a8-2026-11-20/token-ledger.md:11`). But this repo's own research says of the same figure: `It counts the agent's final context, not every token processed` (`docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md:50`). So `spent` and `Spent today` understate use for a second reason the text does not give. Precise version: the figure is the loop's final context size, and may also leave out the agents it started.

**Evidence:** `skills/dev-cycle/SKILL.md:886-890`, `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md:50`, `runs/review-arms/a8-2026-11-20/token-ledger.md:11`

---

## Claim 14: "absent: not dispatched yet; step 10 takes it once it has the owner's go"

**Location:** `skills/dev-cycle/SKILL.md:912`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers LOOP absent; other states with DISPATCHED 0 are the step 10 claim's.
**Legibility-target:** for-author

Matches `otherwise it is not started` (`:1590`).

**Evidence:** `skills/dev-cycle/SKILL.md:912`, `skills/dev-cycle/SKILL.md:1588-1591`

---

## Claim 15: "never a merge or `approve-STEM` entry, each found by its heading ... less those on its `Applied:` line (but for the `approve-STEM` one, below)"

**Location:** `skills/dev-cycle/SKILL.md:1118-1123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `Asked:` rule and the exception; does not cover merge headings, unchanged here.
**Legibility-target:** for-author

The gate would refuse such an item: an `Asked:` ID's heading must match `WORDS-STEM-N` (`-"${f%.md}"-[0123456789]+$`, `scripts/build-loop.sh`, `cycle_rules`), and `approve-STEM` has no N. The exception agrees with `read every iteration until the brief's first run starts, its ID on Applied: or not` (`:1173-1174`).

**Evidence:** `skills/dev-cycle/SKILL.md:1118-1123`, `skills/dev-cycle/SKILL.md:1173-1174`, `scripts/build-loop.sh:2935-3039`

---

## Claim 16: "An `approve-STEM` entry, read every iteration until the brief's first run starts ...: `keep` is the go, item `Q-NNN=go` ... text after the option, and in an answers file the lines under it ..., are a note that changes the brief"

**Location:** `skills/dev-cycle/SKILL.md:1173-1176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reader's output and the gate taking the close, the go item and the edited brief in one land; does not establish that the reader prints the note (it prints only PATH:LINE, so the session must read the file).
**Legibility-target:** for-author

With `Q-130: [1] only docs` and a second line in an answers file, the reader printed `keep Q-130 from docs/human-author/answers-2026-10-02.txt:1`; the closed entry, an edited brief and `Applied: Q-130=go` passed `--cycle-diff --file-answered Q-130` with `ok`; the reader then printed `keep Q-130`. The same ID in both flags is refused, as step 9 says. Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`

---

## Claim 17: "A go given in session is applied as its answer is written ... so step 9 lands them and step 10 can start the brief in the same iteration"

**Location:** `skills/dev-cycle/SKILL.md:1176-1178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate, the reader and `--start` in sequence with `constraints ok` and no lock; does not cover a busy slot, which `can` allows for.
**Legibility-target:** for-author

`--cycle-diff --answered Q-130` printed `ok`, `--check-answer` printed `keep Q-130`, and `--start` printed `dispatched 1`. Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`

---

## Claim 18: "`drop` closes the brief as step 6's check does, replacing a `go` item"

**Location:** `skills/dev-cycle/SKILL.md:1178-1179`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a [2] after a go and the closing land; does not cover a [2] landing after the first run has started, which the text excludes.
**Legibility-target:** for-author

The brief moved to `closed/` with `Status: dropped` and `Applied: Q-130=drop` in place of `Q-130=go` passed `--cycle-diff` with `ok`; `--status` then read it as `dropped`. Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`

---

## Claim 19: "Any other answer, or a note you cannot apply, starts nothing and gets no `Applied:` item ... Given in session, that replaces any answer line the entry holds"

**Location:** `skills/dev-cycle/SKILL.md:1179-1182`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers replacing a committed [3] and a prose answer with --answered; does not cover how the session judges a note as not applicable.
**Legibility-target:** for-author

A committed `[3]` read `done Q-130`, prose read `unrecognized Q-130`, and an `--answered` land replacing the line with `[1]` passed and read `keep Q-130`. Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`

---

## Claim 20: "an answers file's line that reads another option still makes `--check-answer` skip, so name its PATH:LINE and ask the owner to change that line too"

**Location:** `skills/dev-cycle/SKILL.md:1182-1183`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a line of the entry's own in a file inside the entry's window; does not cover a prose line, which does not refuse, or a file older than the entry and unchanged since.
**Legibility-target:** for-author

After a go closed from a file, a session `[2]` printed `skip Q-130: its entry in docs/working/questions.md reads drop but docs/human-author/answers-2026-10-02.txt:1 reads keep`; once that line read `[2]`, `drop Q-130`. So the remedy works and row R1's fix holds. Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`, `scripts/lib/dev-cycle-read.sh:1695`

---

## Claim 21: "ACTION being `redispatch`, `merged`, `go`, `drop` or `noted` ... An `approve-STEM` answer that starts nothing gets no item (above)"

**Location:** `skills/dev-cycle/SKILL.md:1195-1199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the approve bullet; no script parses `Applied:` items, so nothing enforces the list.
**Legibility-target:** for-author

The bullet says `gets no Applied: item` (`:1180`), and `go` is its item (`:1174`).

**Evidence:** `skills/dev-cycle/SKILL.md:1173-1199`

---

## Claim 22: "read as absent (one waiting on its go included) or working, plus those it sends back to a loop"

**Location:** `skills/dev-cycle/SKILL.md:1211-1213`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `--status` prints for DISPATCHED 0 briefs; does not count slots by script, as none does.
**Legibility-target:** for-author

For one brief never dispatched, `--status` printed LOOP `working`, `blocked`, `stopped` and `ready` with DISPATCHED `0` as its hand-made branch's tip changed. Only the first is in the queue; the others join when sent back, and step 8 then files the entry in that iteration, before step 10. Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`, `scripts/build-loop.sh:1318-1360`

---

## Claim 23: "the entry can stop it; the brief's `approve-STEM` entry asks about it before the loop starts"

**Location:** `skills/dev-cycle/SKILL.md:1258-1259`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers order of the two entries; does not cover spend by a loop the owner starts by hand.
**Legibility-target:** for-author

Step 8 files the entry `in the iteration that writes it` (`:1274`) and step 10 waits for its go (`:1588-1590`).

**Evidence:** `skills/dev-cycle/SKILL.md:1256-1259`, `skills/dev-cycle/SKILL.md:1273-1275`

---

## Claim 24: "each brief gets one `you: judgment` entry ... A brief already in the queue with DISPATCHED 0 and no such entry ... gets one here too"

**Location:** `skills/dev-cycle/SKILL.md:1273-1277`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers reachability of the entry for absent, hand-started, blocked, stopped and ready briefs once queued; does not say what becomes of the entry when a hand-run brief merges first.
**Legibility-target:** for-author

The states come from the `--status` runs above. An open `approve-STEM` entry filed with its brief passes `--cycle-diff` (the new bats case, `cd_is ok`). Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`, `test/scripts/build-loop-orchestrator.bats:1927`

---

## Claim 25: "its `**If you say no:**` line says that nothing starts and the brief keeps its slot, so with every slot held that way no other work is offered"

**Location:** `skills/dev-cycle/SKILL.md:1278-1279`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both meanings the Rules give the line; does not establish how the owner will read it.
**Legibility-target:** for-author

The Rules define the line as `what happens if they decline or never answer` (`:129-130`). True for no answer. For a decline, `[2] drop`, `step 7 closes the brief` (`:1281`), and the queue counts only `open briefs` (`:1211`), so the slot is freed. Precise version: with no answer nothing starts and the brief keeps its slot; `[2] drop` closes it and frees the slot.

**Evidence:** `skills/dev-cycle/SKILL.md:128-130`, `skills/dev-cycle/SKILL.md:1211-1214`, `skills/dev-cycle/SKILL.md:1277-1282`

---

## Claim 26: "its options are **[1] go** (step 10 starts the loop) and **[2] drop** (step 7 closes the brief) ... the final message lists it until it is answered. One go covers every run of the brief up to the cap"

**Location:** `skills/dev-cycle/SKILL.md:1280-1284`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the option mapping, the listing of open entries and later runs needing no second go; does not cover a rewritten brief's changed scope (A3, Acknowledged).
**Legibility-target:** for-author

The reader gives `keep` and `drop`. Step 7: `open: wait; the final message lists it with its brief`. Step 10's gate names `a brief's first run (DISPATCHED 0` only. Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`, `skills/dev-cycle/SKILL.md:1166-1167`, `skills/dev-cycle/SKILL.md:1588`

---

## Claim 27: "Step 10's entries land after this test and are not tested: ... or a fix brief's `approve-STEM` entry"

**Location:** `skills/dev-cycle/SKILL.md:1442-1445`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of steps 9 and 10; does not cover ordinary approve entries, filed in step 8 before the test.
**Legibility-target:** for-author

Step 10 files the fix brief `with its approve-STEM entry` (`:1642`) after the check ends, and step 9's test runs `Before the record's last write` (`:1333`).

**Evidence:** `skills/dev-cycle/SKILL.md:1442-1445`, `skills/dev-cycle/SKILL.md:1639-1644`

---

## Claim 28: "A merge or `approve-STEM` entry's answer counts only when the user's own message names its ID and an option ... The batch answers only merge entries that block listed ... nor answers a [4] or an `approve-STEM` entry, whose own ID each go names"

**Location:** `skills/dev-cycle/SKILL.md:1517-1524`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers answers given in session and the final message's offer; does not cover a range the owner writes in an answers file, which the reader still takes for approve entries.
**Legibility-target:** for-author

The Final message offers `a range only when it spans no other open entry` (`:1666`), so an offered range, even pasted into an answers file, reaches no open approve entry. A hand-written `Q-129..131: [1]` in a file printed `keep Q-130 from ...:1`, as commit 2f16eca3's note says. The two texts and the reader do not conflict. Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`, `skills/dev-cycle/SKILL.md:1514-1530`, `skills/dev-cycle/SKILL.md:1665-1666`

---

## Claim 29: "a brief's first run (DISPATCHED 0, absent or not) starts only when ... its `Applied:` line holds ... `Q-NNN=go` and `--check-answer Q-NNN` prints `keep`; otherwise it is not started, and the `10.` line reads `awaiting go: STEM`"

**Location:** `skills/dev-cycle/SKILL.md:1588-1591`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers reachability for `--start` and `--prompt` and the reader's output after a go; does not establish enforcement: `--prompt` on a hand-made branch with no go ran (C1, Won't-Fix).
**Legibility-target:** for-author

A hand-run ready brief sent back at DISPATCHED 0: `--start` refused (`its branch feat/x exists; --prompt re-dispatches it`) and `--prompt --steal` printed `dispatched 1`, so the `absent or not` wording is needed and covers it. Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`

---

## Claim 30: "start one background subagent (Agent tool, no isolation, `model: opus` whatever this session runs on, in every repo that uses this skill)"

**Location:** `skills/dev-cycle/SKILL.md:1599-1600`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `opus` being a value the Agent tool's `model` parameter takes; does not establish which model version it resolves to.
**Legibility-target:** for-author

The Agent tool's schema in this session lists `"enum": ["sonnet", "opus", "haiku", "fable"]` for `model` (paraphrased — no quote available because the schema is session state, not a repo file).

**Evidence:** `skills/dev-cycle/SKILL.md:1599-1600`

---

## Claim 31: "with its `approve-STEM` entry ...; once the owner gives the go it takes the next free slot, ahead of all others"

**Location:** `skills/dev-cycle/SKILL.md:1639-1644`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers dispatch order and the go; does not cover a slot already in use when the go lands.
**Legibility-target:** for-author

Dispatch order is `first the fix brief that the newest 10. line ... names, while it is open and absent or sent back` (`:1583-1585`), and the first-run bullet applies to it.

**Evidence:** `skills/dev-cycle/SKILL.md:1580-1591`, `skills/dev-cycle/SKILL.md:1639-1644`

---

## Claim 32: "several open ones also as one block ..., a range only when it spans no other open entry ... an `approve-STEM` entry's [1] 'go, in session', saying whether step 10 started the loop or why not, and its [2] 'dropped next iteration'"

**Location:** `skills/dev-cycle/SKILL.md:1664-1670`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with steps 7, 9 and 10 and the Wait paragraph; a session [2] that an answers file contradicts is skipped instead, as step 7 says.
**Legibility-target:** for-author

A session [2] is read once it is on main, and Wait gives it a wakeup: `an approve-STEM entry's [2] this iteration landed through --answered (step 7 acts on it next)` (`:1685`).

**Evidence:** `skills/dev-cycle/SKILL.md:1173-1183`, `skills/dev-cycle/SKILL.md:1664-1670`, `skills/dev-cycle/SKILL.md:1683-1686`

---

## Claim 33: "a slot is free for a failed check's fix brief that has its go and that step 10 can dispatch ... or an `approve-STEM` entry's [2] this iteration landed"

**Location:** `skills/dev-cycle/SKILL.md:1676-1686`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every approve outcome reaching a next step: a session go starts now or waits on a running loop or a retry, a session [2] gets a wakeup, no answer ends the loop; does not cover wakeup delivery.
**Legibility-target:** for-author

`Otherwise every thread waits on the user: end the /loop` (`:1686-1687`) covers the unanswered case.

**Evidence:** `skills/dev-cycle/SKILL.md:1674-1688`

---

## Claim 34: "the paragraph sits outside the block the brief convention is fingerprinted from"

**Location:** `test/scripts/build-loop-orchestrator.bats:1905`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the brief, record and other registered conventions being unchanged; does not cover future edits.
**Legibility-target:** for-author

`conv_source` stops at `/line a loop.s merge changes\./` (`scripts/lib/migrations.sh:105`), which is before `**The owner's go.**`. `bash scripts/lib/migrations.sh check`, cwd the worktree, exit 0, 2026-12-29T00:42Z; it printed nothing, so no output file was saved.

**Evidence:** `scripts/lib/migrations.sh:75-110`, `skills/dev-cycle/SKILL.md:1273`

---

## Claim 35: "SKILL.md starts no build loop before the owner's go ..., logs ..., runs loops on opus and brainstorms only when asked; the gate reads the entry's two options as keep and drop and takes the edits"

**Location:** `test/scripts/build-loop-orchestrator.bats:1902`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five behaviours the name lists, each failing when its wording goes; does not pin five other phrases: the Rules sentence, `N+?`, the `Asked:` exception, `go` in the ACTION list, and step 9's `"go" on an approve-STEM entry`.
**Legibility-target:** for-author

Of 26 single edits, 20 failed the new test, 1 (`that has its go` in Wait) failed an older one, and those 5 failed none; the unmutated copy passed. Executed: `timeout 570 python3 m.py` (one edit per copy of HEAD, then `bats -f SKILL.md test/scripts/build-loop-orchestrator.bats`), cwd a `mktemp -d` copy since removed, exit 0, 2026-12-29T00:40:08Z. The whole file: `timeout 580 bats --jobs 8 test/scripts/build-loop-orchestrator.bats`, cwd the worktree, exit 0, 80 of 80 ok, 2026-12-29T00:39Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-mut.txt`, `/tmp/claude-1000/s/733115392223/scratchpad/r2-suite.txt`

---

## Claim 36: "A [2] after the go lands and reads as drop, unless an answers file holds the [1]: then the reader skips, naming it"

**Location:** `test/scripts/build-loop-orchestrator.bats:1934`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two cases the comment names; does not cover a file line that reads no option.
**Legibility-target:** for-author

The bats case and the separate probe agree; see the answers-file claim above. Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`, `/tmp/claude-1000/s/733115392223/scratchpad/r2-suite.txt`

---

## Claim 37: "(override-log rows for A3, A7, C1 to C4 and A9)"

**Location:** `docs/reviews/override-log.md:1278-1284`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated reasons against the code; does not cover the promise that the owner is told in the hand-off, which is still to happen.
**Legibility-target:** for-author

A3: `never turn Policy: review into self-merge` (step 7) and `DISPATCH_CAP=4` (`scripts/build-loop.sh:2207`). C1: step 10 names both reads from the default branch. C2: the record template is fingerprinted, so an edit needs a `mig` line in `scripts/lib/migrations.sh`, which `GATE_CODE` matches. C4: the diff touches no file under `workflows/` (paraphrased — no quote available because the claim covers absence from the diff).

**Evidence:** `skills/dev-cycle/SKILL.md:1588-1590`, `scripts/build-loop.sh:2207`, `scripts/lib/migrations.sh:93-101`, `scripts/lib/dev-cycle-read.sh:1065`

---

## Claim 38: "Differs from the proposal in one place: no '[2] hold' option"

**Location:** `commit 391df3ad (message body)`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of differences; the reason given for that one is right.
**Legibility-target:** for-author

The next commit's body lists five more: `needing the go on the brief's Applied: line, in its rules for a note after [1], in filing hand-written briefs' entries at step 8, in holding fix briefs for the go, and in a wakeup after a [2]`. Settled: rubric A9, Won't-Fix, since a commit message is fixed. Its reason still holds.

**Evidence:** `commit 391df3ad`, `commit 1a25e7b6`, `commit 6d147331`

---

## Claim 39: "(the rest of 391df3ad: what each step does; a [2] drop closes the brief through step 7; a batched answer covers approve entries)"

**Location:** `commit 391df3ad (message body)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text at that commit; the batched-answer part no longer holds at HEAD, and 2f16eca3 says so.
**Legibility-target:** for-author

6d147331's message left both points open: `Untraced: whether step 7's close handles an approve entry's [3] drop ..., and whether a batched answer covers approve entries`.

**Evidence:** `commit 391df3ad`, `commit 6d147331`

---

## Claim 40: "(1a25e7b6's four bullets and its list of differences from the proposal)"

**Location:** `commit 1a25e7b6 (message body)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text at that commit; the separate batch block was removed later by 2f16eca3.
**Legibility-target:** for-author

That commit adds `several open approve-STEM entries as another` block and `starts only when, on the default branch, its Applied: line holds`; 6d147331 has no `Applied:` condition and files a hand-written brief's entry in step 10 (`gets one now (as step 8 files it)`).

**Evidence:** `commit 1a25e7b6`, `commit 6d147331`

---

## Claim 41: "Found by the fix-drift check"

**Location:** `commit 2db38759 (message body)`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers only how the gap was found; the change itself is checked above.
**Legibility-target:** for-author

No committed artifact names that run (paraphrased — no quote available because the claim covers absence of a record). The session's log would be needed. Nothing depends on it.

**Evidence:** `commit 2db38759`

---

## Claim 42: "(2f16eca3's four bullets: read until the first run starts; ask the owner to change a disagreeing line; a go takes no batched answer, reversing 391df3ad; the go is asked for briefs in the queue only)"

**Location:** `commit 2f16eca3 (message body)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet against HEAD's text and the reader; does not establish that a session obeys them.
**Legibility-target:** for-author

Each is at `skills/dev-cycle/SKILL.md:1173`, `:1183`, `:1524` and `:1275`, and the first two were run (claims above). Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`, `skills/dev-cycle/SKILL.md:1173-1183`, `skills/dev-cycle/SKILL.md:1275`, `skills/dev-cycle/SKILL.md:1522-1524`

---

## Claim 43: "a range line the owner writes in an answers file is still read for every entry it spans, as before this branch"

**Location:** `commit 2f16eca3 (message body)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a plain range over an approve entry already on main; does not cover the reader's limits (20 entries, no note, an entry filed after the line is skipped), which are also unchanged.
**Legibility-target:** for-author

`Q-129..131: [1]` printed `keep Q-130 from ...`. No file under `scripts/` differs from main (paraphrased — no quote available because the claim covers absence from the diff). Executed: `timeout 200 bats --show-output-of-passing-tests probe.bats`, cwd `/tmp/claude-1000/s/733115392223/scratchpad/r2p` (each case in its own throwaway repo), exit 0, 2026-12-29T00:40Z.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/r2-probe.txt`, `scripts/lib/dev-cycle-read.sh:1621-1646`

---

## Claim 44: "Leave out of N only entries filed because the owner chose, after 2026-12-22, to be asked before each build loop starts (watch Q-497 asks them on 2026-12-27)"

**Location:** `docs/working/watching.md:417`
**Type:** Staleness
**Verdict:** Stale
**Replicate verdicts:** r1=— · r2=— · r3=Stale · single-replicate detection
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the parenthesis only; the exclusion rule itself still works and now applies to every `approve-STEM` entry.
**Legibility-target:** for-author

The parenthesis sits in open watch Q-498, a line this branch did not change. The branch closes Q-497 with `Q-497: met — the owner answered before the cycle asked` (`docs/working/watching.md:570`), so Q-497 will not ask. Precise version: the owner chose this on 2026-12-28 (Q-497, closed). No session gets stuck on it.

**Evidence:** `docs/working/watching.md:417`, `docs/working/watching.md:568-570`

---


## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 13** (`skills/dev-cycle/SKILL.md:886-890`): the token figure is the loop's final context, by this repo's own research, so `spent` understates use for a reason the text does not give; say so.
- **Claim 25** (`skills/dev-cycle/SKILL.md:1278-1279`): "keeps its slot" is true when the owner never answers; a [2] drop frees the slot. Say both.
- **Claim 38** (commit 391df3ad): "in one place"; there are at least six. Settled (rubric A9), corrected by 1a25e7b6.

### Unverifiable
- **Claim 41** (commit 2db38759): needs the session's log; nothing depends on it.

## Goal-Alignment Note

- **Answers the request:** yes. Every checkable claim in the diff and the four commit messages has a verdict.
- **Fixed rows:** the ones for pass 2 (R1, A12 to A14, C7 to C10) hold at 2f16eca3, and no new contradiction was found among steps 7 to 10, the Final message and Wait.
- **Not covered:** whether a session follows the text, and the wording of the review reports themselves.
- **Worth a decision:** the two open Mostly accurate claims are wording fixes; neither leaves a brief stuck.

## Merge note

This merged report carries replicate 2's claims, because it holds the most severe verdict on two of the three clusters the replicates disputed, plus replicate 3's Stale claim as Claim 44. Per-replicate verdicts on the disputed clusters:

- **Claim 13 (what the spend figure counts):** r1=Unverifiable · r2=Mostly accurate · r3=Verified. Measured afterwards on replicate 2 itself: its notification read 221,912 tokens, equal to the token total of its last call; its 14 calls add up to 2,221,041, cache reads included.
- **Claim 25 ("If you say no"):** r1=Verified · r2=Mostly accurate · r3=Verified or not raised.
- **Claim 44 (watch Q-498's reference to Q-497):** r3 only.
- **Claims 38 and 41 (two commit messages):** 38 Mostly accurate in all three; 41 Unverifiable in r1 and r2.

## Escalations

- None unrouted: both critics ran after these reports.

## Verdict stability

Clusters disputed: 3 of 44. Every other cluster more than one replicate raised had the same verdict.
