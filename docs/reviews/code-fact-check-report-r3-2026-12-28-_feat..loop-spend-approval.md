# Code Fact-Check Report

**Repository:** /workspace (worktree `/workspace/.worktrees/wt-loop-spend-approval`)
**Commit:** 2f16eca3
**Scope:** `main...feat/loop-spend-approval`, full branch without `docs/reviews/` (the override-log rows included), and its four commit messages
**Checked:** 2026-12-28
**Total claims checked:** 36
**Summary:** 34 verified, 1 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`. The raw outputs are in the session's scratch folder, because the brief allows no other new file in the repo.

---

## Claim 1: "Each brief gets an `approve-STEM` entry with `[1] go` and `[2] drop`; … `--check-answer` reads `[2]` as drop"

**Location:** `docs/decisions/log.md:122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row 99's description of the entry, its two options and the reader's mapping; does not establish that a session follows the instruction text.
**Legibility-target:** for-author

Step 8 says `its options are **[1] go** (step 10 starts` … `and **[2] drop** (step 7 closes the brief)` (`skills/dev-cycle/SKILL.md:1280-1281`). In a scratch repo an entry answered `[1]` read `keep` and one answered `[2]` read `drop`. Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.sh` (cwd: a `mktemp -d` clone at 2f16eca3; exit 0; 2026-12-29T00:39:49Z).

**Evidence:** `skills/dev-cycle/SKILL.md:1273-1283`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.log`

---

## Claim 2: "One slot is this repo's setting; the rest applies in every repo … replacing the `[3] for now` of 2026-12-22; S10 as reworded at 8551227f … The slot line landed by hand at 71d9cbf3"

**Location:** `docs/decisions/log.md:122`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the setting, the quoted owner words and the two commits; does not establish whether the go-back condition can be measured (A7 covers that).
**Legibility-target:** for-author

`--settings` prints `slots 1 set: line 9 of docs/dev-cycle.md on the default branch`. Commit 71d9cbf3 changes `-Build-loop slots: 3` to `+Build-loop slots: 1`. Commit 8551227f rewords S10 to `approving and prioritizing which work gets built`. The archive holds `Q-493: [3] for now; this week is double usage` (`docs/working/questions-archive.md:16574`), and the direction file says `brief approval (Q-493 [1])`. Executed: `timeout 900 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe.sh` (cwd: a `mktemp -d` clone at 2f16eca3; script exit 0; 2026-12-29T00:39:04Z; its own first probe case failed on a missing constraints file in the probe, fixed in the next run).

**Evidence:** `docs/human-author/direction-12-28-26.txt:1`, `docs/working/questions-archive.md:16574`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe.log`

---

## Claim 3: "No loop starts until you answer its brief's `approve-STEM` entry with `[1] go` …; a brief waiting on that keeps its slot"

**Location:** `docs/dev-cycle.md:41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with steps 8 and 10; does not establish a check in `build-loop.sh`, which has none (rubric C1, settled).
**Legibility-target:** for-author

Step 10: `a brief's first run (DISPATCHED 0, absent or not) starts only when, on the default branch, its` `Applied:` line holds the go (`skills/dev-cycle/SKILL.md:1588`). Step 8 counts `absent (one waiting on its go included)` (`:1212`).

**Evidence:** `skills/dev-cycle/SKILL.md:1210-1214`, `skills/dev-cycle/SKILL.md:1588-1591`

---

## Claim 4: "Step 5 reads these when it brainstorms, which it does only when you ask"

**Location:** `docs/dev-cycle.md:83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 5's condition; does not establish behaviour of an image older than this text.
**Legibility-target:** for-author

`it runs only when the user asks, in session.` (`skills/dev-cycle/SKILL.md:746`)

**Evidence:** `skills/dev-cycle/SKILL.md:743-764`

---

## Claim 5: "The seven override rows for `feat/loop-spend-approval`"

**Location:** `docs/reviews/override-log.md:1278-1284`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row's stated reason against the text and code, and the security and API finding numbers against the pass 1 reports; does not establish that the owner was told in a hand-off (it has not happened yet), nor the pass 1 fact-check claim number 26.
**Legibility-target:** for-author

A rewrite never turns `Policy: review` into `self-merge` and keeps `Dispatched:` `so the cap still counts` (step 7). `ask_class` ends `else printf 'real choice'; fi` (`scripts/questions.sh:951`). The record template is a fingerprinted convention: `CONVENTIONS=(questions roadmap brief record library)` in `scripts/lib/migrations.sh`, a path gate code matches. The go is read twice in step 10: the `Applied:` item and `--check-answer`. The pass 1 finding numbers match (paraphrased — no quote available because it compares headings across two reports at 1a25e7b6).

**Evidence:** `scripts/questions.sh:946-952`, `scripts/lib/migrations.sh`, `skills/dev-cycle/SKILL.md:1588-1591`

---

## Claim 6: "`questions.sh counts` puts each `approve-STEM` entry … under "real choice""

**Location:** `docs/roadmap.md:101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the signal and that the file is gate code; does not establish that the listed edit is complete: `cmd_counts` also holds a literal class list (`scripts/questions.sh:1057`) a new class would need.
**Legibility-target:** for-author

Running the extracted `ask_class` with route `you: judgment` and slug `approve-x` printed `real choice`. Executed: `timeout 900 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe.sh` (cwd: a `mktemp -d` clone at 2f16eca3; script exit 0; 2026-12-29T00:39:04Z; its own first probe case failed on a missing constraints file in the probe, fixed in the next run).

**Evidence:** `scripts/questions.sh:946-952`, `scripts/questions.sh:1057`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe.log`

---

## Claim 7: "2026-12-28: the owner chose [1] …, so the unit on `feat/loop-spend-approval` replaces this Idea"

**Location:** `docs/roadmap.md:137`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the owner's choice and what the unit holds; does not establish that the Idea leaves the list, which later roadmap work does.
**Legibility-target:** for-author

The direction file reads `one unit only, brief approval (Q-493 [1])`. Both parts named, a brainstorm on request and the go, are in the diff (`skills/dev-cycle/SKILL.md:746`, `:1273`).

**Evidence:** `docs/human-author/direction-12-28-26.txt:1`, `skills/dev-cycle/SKILL.md:746`, `skills/dev-cycle/SKILL.md:1273`

---

## Claim 8: "Leave out of N only entries filed because the owner chose, after 2026-12-22, to be asked before each build loop starts (watch Q-497 asks them on 2026-12-27)"

**Location:** `docs/working/watching.md:417`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the parenthesis only; the exclusion rule itself still works and now applies to every `approve-STEM` entry.
**Legibility-target:** for-author

The parenthesis sits in open watch Q-498, a line this branch did not change. The branch closes Q-497 with `Q-497: met — the owner answered before the cycle asked` (`docs/working/watching.md:570`), so Q-497 will not ask. Precise version: the owner chose this on 2026-12-28 (Q-497, closed). No session gets stuck on it.

**Evidence:** `docs/working/watching.md:417`, `docs/working/watching.md:568-570`

---

## Claim 9: "Q-497: met — the owner answered before the cycle asked: … says "brief approval (Q-493 [1])", and 71d9cbf3 set one slot. Built on `feat/loop-spend-approval` (decision log row 99)"

**Location:** `docs/working/watching.md:570`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cited commits, the quote, the index row and the file's structure; does not establish the merge, which is still ahead.
**Legibility-target:** for-author

The cited file and commits hold the quoted words and `+Build-loop slots: 1`. `questions.sh check` printed `structure valid, indexes current`. No cycle record is dated after 2026-12-25 (paraphrased — no quote available because it is a directory listing). Executed: `timeout 900 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe.sh` (cwd: a `mktemp -d` clone at 2f16eca3; script exit 0; 2026-12-29T00:39:04Z; its own first probe case failed on a missing constraints file in the probe, fixed in the next run).

**Evidence:** `docs/working/watching.md:28`, `docs/working/watching.md:568-577`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe.log`

---

## Claim 10: "new seeds count toward the signal on which the cycle offers a brainstorm, and a brainstorm, which runs only when the owner asks, moves surviving ideas to the roadmap's Ideas"

**Location:** `guides/harness-feedback.md:143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 5; does not establish the `ingest` path that writes the seeds.
**Legibility-target:** for-author

Step 5 lists `10+ ideas seeded since the last brainstorm` as a signal, and says `surviving ideas go to the roadmap's Ideas` (`skills/dev-cycle/SKILL.md:754`, `:767`; short excerpts, whole section read).

**Evidence:** `skills/dev-cycle/SKILL.md:743-771`

---

## Claim 11: "the cycle's next iteration adds its In flight line … and files an `approve-STEM` question for it …; once you answer `[1] go` and a loop slot is free, it dispatches a build loop"

**Location:** `guides/parallel-sessions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a hand-written brief on main with a valid `Branch:` line; does not establish timing when the queue is full.
**Legibility-target:** for-author

`A brief already in the queue with DISPATCHED 0 and no such entry (written or started by hand, say) gets one here too, however full the queue` (`skills/dev-cycle/SKILL.md:1275-1277`).

**Evidence:** `skills/dev-cycle/SKILL.md:1273-1283`, `skills/dev-cycle/SKILL.md:1588-1592`

---

## Claim 12: "no build loop starts without their go (step 8, **The owner's go**)"

**Location:** `skills/dev-cycle/SKILL.md:122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every start the skill's text prescribes; does not establish enforcement by script (rubric C1, settled).
**Legibility-target:** for-author

The only starts are step 10's `--start` and `--prompt`, under the bullet `a brief's first run (DISPATCHED 0, absent or not) starts only when` (`:1588`). Later runs rest on `One go covers every run of the brief up to the cap` (`:1282-1283`).

**Evidence:** `skills/dev-cycle/SKILL.md:1566-1600`

---

## Claim 13: "it runs only when the user asks, in session … the `5.` line reads `not due`, naming each signal that holds, and the final message … offers a brainstorm in one line, which needs no entry"

**Location:** `skills/dev-cycle/SKILL.md:746`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the record template and the rule on owner calls; the template's `ran: trigger` form is settled (rubric C2).
**Legibility-target:** for-author

The template line is `5. brainstorm: <ran: trigger / not due>` (`:1474`), which `not due` fits.

**Evidence:** `skills/dev-cycle/SKILL.md:743-771`, `skills/dev-cycle/SKILL.md:1474`

---

## Claim 14: "the `7.` line adds `STEM spent: …` and ends with `Spent today: N tokens`, the sum over the `7.` lines in this record …; it may leave out the agents the loop started"

**Location:** `skills/dev-cycle/SKILL.md:886`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that one record holds a day's `7.` lines and that the total is repeated; does not establish which usage figures a notification carries, which was not observed here (`?` covers a missing one).
**Legibility-target:** for-author

The record is `one file per day` (step 9), so the sum is a day's. The final message lists `` `Spent today` (step 7) `` (`:1670`). Q-493's entry reported loop figures `not counting the review agents they started`, in line with `may leave out`.

**Evidence:** `skills/dev-cycle/SKILL.md:886-890`, `skills/dev-cycle/SKILL.md:1670`, `docs/working/questions-archive.md:16580`

---

## Claim 15: "**absent**: not dispatched yet; step 10 takes it once it has the owner's go"

**Location:** `skills/dev-cycle/SKILL.md:912`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 10; does not cover a branch that exists, which step 10's own bullet handles.
**Legibility-target:** for-author

Step 10 reads `otherwise it is not started, and the` `10.` line reads `awaiting go: STEM` (`:1590-1591`).

**Evidence:** `skills/dev-cycle/SKILL.md:1588-1591`

---

## Claim 16: "never a merge or `approve-STEM` entry, each found by its heading … less those on its `Applied:` line (but for the `approve-STEM` one, below)"

**Location:** `skills/dev-cycle/SKILL.md:1119-1123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement among the two lines and the approve bullet; does not cover other entry kinds, which keep the old rule.
**Legibility-target:** for-author

The bullet it points to says `read every iteration until the brief's first run starts, its ID on` `Applied:` `or not` (`:1173-1174`).

**Evidence:** `skills/dev-cycle/SKILL.md:1119-1123`, `skills/dev-cycle/SKILL.md:1173-1174`

---

## Claim 17: "`keep` is the go, item `Q-NNN=go` … in an answers file the lines under it before the next `Q-` line, are a note … A go given in session is applied as its answer is written, … so … step 10 can start the brief in the same iteration"

**Location:** `skills/dev-cycle/SKILL.md:1173-1178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a go from an answers file and in session, with the brief edited in the same land; does not establish how well a session applies a note.
**Legibility-target:** for-author

`--check-answer` printed `keep` for `[1] docs only` and for `[1]` with a note on the next line, so the reader alone does not show the note and the instruction to read it is needed. `--cycle-diff --file-answered` printed `ok` with the closed entry, the `Applied:` item and a brief edit together. The branch's own test lands the session form with `--answered`. After the land `--start` printed `ok … dispatched 1`. Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.sh` (cwd: a `mktemp -d` clone at 2f16eca3; exit 0; 2026-12-29T00:39:49Z).

**Evidence:** `skills/dev-cycle/SKILL.md:1173-1178`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.log`

---

## Claim 18: "`drop` closes the brief as step 6's check does, replacing a `go` item. Any other answer, or a note you cannot apply, starts nothing and gets no `Applied:` item"

**Location:** `skills/dev-cycle/SKILL.md:1178-1181`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a [2] after a landed go and the gate's reading of other answers; does not establish the case where the first run has already started, when the entry is no longer read.
**Legibility-target:** for-author

With `Q-130=go` on main, a session `[2]` replaced the line that cited the answers file, the item became `drop`, the brief moved to `closed/`, and `--cycle-diff --answered` printed `ok`. A file line `Q-132: go` printed `unrecognized`, which this rule turns into a request for a plain [1] or [2]. Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.sh` (cwd: a `mktemp -d` clone at 2f16eca3; exit 0; 2026-12-29T00:39:49Z).

**Evidence:** `skills/dev-cycle/SKILL.md:1178-1184`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.log`

---

## Claim 19: "an answers file's line that reads another option still makes `--check-answer` skip, so name its PATH:LINE and ask the owner to change that line too"

**Location:** `skills/dev-cycle/SKILL.md:1181-1184`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a session [2] against a file [1] and the cure; does not establish an edit that deletes the line rather than changing it.
**Legibility-target:** for-author

The reader printed `skip Q-130: its entry in docs/working/questions.md reads drop but docs/human-author/answers-2026-10-02.txt:1 reads keep`, and `drop Q-130` once that line read `[2]`. The code is the `hit != fr` comparison near the end of `check_answer` (paraphrased — no quote available because the line depends on state set over the whole function, read to its end). Rubric R1 holds. Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.sh` (cwd: a `mktemp -d` clone at 2f16eca3; exit 0; 2026-12-29T00:39:49Z).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1575-1700`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.log`

---

## Claim 20: "An `approve-STEM` answer that starts nothing gets no item (above)"

**Location:** `skills/dev-cycle/SKILL.md:1198`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the approve bullet and the ACTION list, which now holds `go`; does not cover other entries' `noted`.
**Legibility-target:** for-author

The list reads `ACTION being` `redispatch`, `merged`, `go`, `drop` or `noted` (`:1195-1196`), and the bullet says `gets no` `Applied:` `item` (`:1180`).

**Evidence:** `skills/dev-cycle/SKILL.md:1180`, `skills/dev-cycle/SKILL.md:1194-1199`

---

## Claim 21: "A brief already in the queue with DISPATCHED 0 and no such entry (written or started by hand, say) gets one here too … absent (one waiting on its go included)"

**Location:** `skills/dev-cycle/SKILL.md:1212, 1275`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an absent brief and a hand-run branch that is sent back; a finished hand-run branch is outside the queue and can merge with no go, as rubric C7 intends.
**Legibility-target:** for-author

The queue is briefs read `as absent (one waiting on its go included) or working, plus those it sends back to a loop` (`:1212`), so a blocked, stopped or ready hand-run brief enters it when sent back. `--status` read such a brief as `blocked … 0`. Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.sh` (cwd: a `mktemp -d` clone at 2f16eca3; exit 0; 2026-12-29T00:39:49Z).

**Evidence:** `skills/dev-cycle/SKILL.md:1207-1216`, `skills/dev-cycle/SKILL.md:1273-1277`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.log`

---

## Claim 22: "no answer to the entry can stop it; the brief's `approve-STEM` entry asks about it before the loop starts"

**Location:** `skills/dev-cycle/SKILL.md:1259`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the paragraph below it; does not cover briefs dispatched before this rule.
**Legibility-target:** for-author

`slug` `approve-STEM`, `in the iteration that writes it` (`:1274`), and step 10 holds the first run for it (`:1588`).

**Evidence:** `skills/dev-cycle/SKILL.md:1259`, `skills/dev-cycle/SKILL.md:1273-1276`

---

## Claim 23: "It offers no hold: an unanswered entry is the hold, and the final message lists it until it is answered. One go covers every run of the brief up to the cap"

**Location:** `skills/dev-cycle/SKILL.md:1281-1283`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the open answer's route to the final message and the cap; does not establish that a fix brief or a hand-written one waits its turn, since both get entries however full the queue.
**Legibility-target:** for-author

Step 7: `open`: `wait; the final message lists it with its brief`. An unanswered entry printed `open` in the branch's own test, which passed. `dispatch()` refuses when `${STATUS[dispatched]}` is at `$DISPATCH_CAP` (`scripts/build-loop.sh:2265`). Executed: `timeout 900 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe.sh` (cwd: a `mktemp -d` clone at 2f16eca3; script exit 0; 2026-12-29T00:39:04Z; its own first probe case failed on a missing constraints file in the probe, fixed in the next run).

**Evidence:** `skills/dev-cycle/SKILL.md:1166-1167`, `scripts/build-loop.sh:2265`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe.log`

---

## Claim 24: "Step 10's entries land after this test and are not tested: … or a fix brief's `approve-STEM` entry"

**Location:** `skills/dev-cycle/SKILL.md:1443-1445`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of steps; does not cover entries step 8 files, which are weighed for the test.
**Legibility-target:** for-author

A fix brief is written after the health check's result, in step 10: `gets a fix brief now` … `with its` `approve-STEM` `entry` (`:1640-1642`; excerpt inside **The check's result**, read whole).

**Evidence:** `skills/dev-cycle/SKILL.md:1443-1445`, `skills/dev-cycle/SKILL.md:1624-1664`

---

## Claim 25: "The batch answers only merge entries that block listed, never a later one or one a range reaches past it, nor answers a [4] or an `approve-STEM` entry, whose own ID each go names"

**Location:** `skills/dev-cycle/SKILL.md:1522-1523, 1666`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers answers given in session and the offer in the final message; a range line the owner writes in an answers file is still a go for an approve entry it spans, which commit 2f16eca3 states.
**Legibility-target:** for-author

The final message offers `a range only when it spans no other open entry` (`:1666`), so the offered range cannot reach an approve entry. In an answers file `Q-131..132: [1]` over a merge and an approve entry printed `keep` for both. The two rules and the reader do not contradict each other. Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.sh` (cwd: a `mktemp -d` clone at 2f16eca3; exit 0; 2026-12-29T00:39:49Z).

**Evidence:** `skills/dev-cycle/SKILL.md:1515-1524`, `skills/dev-cycle/SKILL.md:1664-1667`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.log`

---

## Claim 26: "a brief's first run (DISPATCHED 0, absent or not) starts only when … its `Applied:` line holds … `Q-NNN=go` and `--check-answer Q-NNN` prints `keep`"

**Location:** `skills/dev-cycle/SKILL.md:1588-1591`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both start modes and what DISPATCHED 0 means; does not establish that the script checks the go (rubric C1).
**Legibility-target:** for-author

DISPATCHED is `the brief's "Dispatched: N" (0-99), or 0 without one` (`scripts/build-loop.sh:111-112`). For a hand-made branch `--start` refused with `its branch feat/x exists; --prompt re-dispatches it`, and `--prompt --steal` printed `dispatched 1`; `absent or not` covers both. Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.sh` (cwd: a `mktemp -d` clone at 2f16eca3; exit 0; 2026-12-29T00:39:49Z).

**Evidence:** `scripts/build-loop.sh:111-112`, `scripts/build-loop.sh:2256-2298`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.log`

---

## Claim 27: "`model: opus` whatever this session runs on, in every repo that uses this skill"

**Location:** `skills/dev-cycle/SKILL.md:1600`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the Agent tool takes `opus` as a model value; does not establish which version the alias picks.
**Legibility-target:** for-author

The Agent tool's `model` field lists sonnet, opus, haiku and fable (paraphrased — no quote available because the schema is in the session, not a repo file).

**Evidence:** `skills/dev-cycle/SKILL.md:1598-1601`

---

## Claim 28: "with its `approve-STEM` entry, whose question opens by saying that the health check failed; once the owner gives the go it takes the next free slot, ahead of all others"

**Location:** `skills/dev-cycle/SKILL.md:1642-1644`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 10's fill order and the Wait paragraph; does not establish how soon the owner answers.
**Legibility-target:** for-author

Step 10 fills `first the fix brief that the newest` `10.` line names, `while it is open and absent or sent back`. A brief waiting for its go does not use a dispatch slot, which counts only `the loops this session runs`.

**Evidence:** `skills/dev-cycle/SKILL.md:1583-1586`, `skills/dev-cycle/SKILL.md:1638-1644`

---

## Claim 29: "an `approve-STEM` entry's [1] "go, in session", saying whether step 10 started the loop or why not, and its [2] "dropped next iteration""

**Location:** `skills/dev-cycle/SKILL.md:1670`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the labels against steps 7 and 10; a [2] that a file line contradicts is not dropped next iteration, and step 7 says what to do then.
**Legibility-target:** for-author

A session go is applied at once (`:1176-1178`). Any other session answer `is read here once step 9 has landed it` … `so it is acted on in the next iteration` (step 7's merge bullet; excerpt, whole bullet read).

**Evidence:** `skills/dev-cycle/SKILL.md:1173-1192`, `skills/dev-cycle/SKILL.md:1670`

---

## Claim 30: "a slot is free for a failed check's fix brief that has its go … or an `approve-STEM` entry's [2] this iteration landed through `--answered` (step 7 acts on it next), one wakeup"

**Location:** `skills/dev-cycle/SKILL.md:1675-1688`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each state a go can leave the loop in; does not cover a second session's loops, which the slot count leaves out as before.
**Legibility-target:** for-author

A session [1] starts its loop, waits on a running loop whose end wakes the cycle, or is a refusal `tried again next iteration`; a [2] gets the wakeup; otherwise `every thread waits on the user` and the message says how to restart (paraphrased in part — no single quote available because the cases span step 10 and this paragraph). No case found that leaves a session stuck.

**Evidence:** `skills/dev-cycle/SKILL.md:1583-1623`, `skills/dev-cycle/SKILL.md:1675-1688`

---

## Claim 31: "SKILL.md starts no build loop before the owner's go on its brief, logs what each loop spent, runs loops on opus and brainstorms only when asked; the gate reads the entry's two options as keep and drop and takes the edits"

**Location:** `test/scripts/build-loop-orchestrator.bats:1902`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the phrases the test's name lists; it does not pin `so edit the brief to it in WT`, `so with every slot held that way`, `one given in session is not written` or `within step 8's rules`, whose removal it passes.
**Legibility-target:** for-author

All 29 `SKILL.md` cases pass at HEAD. Of 35 single removals, 31 made this test or one of the two edited beside it fail (30 in the first run; `once it has the owner's go` was not matched there and failed when rerun), and the four above passed. The comment that the paragraph sits outside the fingerprinted block holds: `migrations.sh check` exited 0. Executed: `timeout 900 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe.sh` (cwd: a `mktemp -d` clone at 2f16eca3; script exit 0; 2026-12-29T00:39:04Z; its own first probe case failed on a missing constraints file in the probe, fixed in the next run). Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.sh` (cwd: a `mktemp -d` clone at 2f16eca3; exit 0; 2026-12-29T00:39:49Z). Executed: `timeout 240 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-mut.sh` (cwd: a `mktemp -d` clone at 2f16eca3; exit 0; 2026-12-29T00:42:28Z).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1902-1941`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe.log`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.log`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-mut.log`

---

## Claim 32: "Commit 391df3ad: one-slot setting already landed at 71d9cbf3; steps 5, 7, 8 and 10 as listed; a batched answer covers approve entries; the fix brief is newer than the proposal"

**Location:** commit 391df3ad
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against that commit's own text; the batched-answer point was later reversed, as commit 2f16eca3 says.
**Legibility-target:** for-author

At that commit the batch rule read `answers only entries of those two kinds that block listed`. The proposal's SKILL.md has no `fix brief` (paraphrased — no quote available because it is an empty search result).

**Evidence:** commit 391df3ad, commit 6d147331

---

## Claim 33: "Commit 391df3ad: "Differs from the proposal in one place: no '[2] hold' option""

**Location:** commit 391df3ad
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of differences only; settled as rubric A9, and its stated reason is true.
**Legibility-target:** for-author

The missing hold is a real difference, but not the only one: the commit also needs the go on the brief's `Applied:` line and files hand-written briefs' entries at step 8. Commit 1a25e7b6 lists them. Precise version: `differs from the proposal in several places`. The message cannot be changed without rewriting history, and the correction is on the branch.

**Evidence:** commit 391df3ad, commit 1a25e7b6, commit 6d147331

---

## Claim 34: "Commit 1a25e7b6: the four bullets, and the corrected list of differences from the proposal"

**Location:** commit 1a25e7b6
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against that commit's text; its batch-block bullet was superseded by 2f16eca3. The list omits that a brainstorm request in an answers file is no longer offered, which its own fourth bullet states.
**Legibility-target:** for-author

That commit's final message read `and several open` `approve-STEM` `entries as another`, and its labels held `go, in session: started`. The proposal's step 10 filed the missing entry (`gets one now (as step 8 files it)`), where this branch does it at step 8.

**Evidence:** commit 1a25e7b6, commit 6d147331

---

## Claim 35: "Commit 2db38759: name the approve entry's exception in the `Applied:` rule"

**Location:** commit 2db38759
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the exception is in the rule; does not establish which check found it.
**Legibility-target:** for-author

The rule holds `An` `approve-STEM` `answer that starts nothing gets no item (above).` (`skills/dev-cycle/SKILL.md:1198`).

**Evidence:** `skills/dev-cycle/SKILL.md:1194-1199`

---

## Claim 36: "Commit 2f16eca3: read until the first run starts; the changed answers-file line; no batched go; the go asked for briefs in the queue only; "a range line the owner writes in an answers file is still read for every entry it spans, as before this branch""

**Location:** commit 2f16eca3
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four bullets and the note; the no-batch bullet holds for answers in session, and the note names the exception.
**Legibility-target:** for-author

The branch changes no file under `scripts/` or `hooks/`, so the reader is main's (paraphrased — no quote available because it is an empty diff listing). The probe's range line printed `keep` for both entries, and the [2] after a go landed and read `drop`. Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.sh` (cwd: a `mktemp -d` clone at 2f16eca3; exit 0; 2026-12-29T00:39:49Z).

**Evidence:** `skills/dev-cycle/SKILL.md:1173-1184`, `skills/dev-cycle/SKILL.md:1275-1277`, `skills/dev-cycle/SKILL.md:1522-1523`, `/tmp/claude-1000/s/733115392223/scratchpad/r3-probe2.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 8** (`docs/working/watching.md:417`): open watch Q-498 still says that watch Q-497 "asks them on 2026-12-27"; this branch closed Q-497 unasked. Say that the owner chose it on 2026-12-28.

### Mostly Accurate
- **Claim 33** (commit 391df3ad): "in one place" should be "in several places"; settled as rubric A9 and corrected in 1a25e7b6.

### Unverifiable
None.

## Goal-Alignment Note

- **Goal served:** a verdict on each checkable claim in the last pass. Every Fixed row of passes 1 and 2 that rests on the text holds (R1 and A12 by running the gate; A13, A14 and C7 to C10 by reading, with A13's range case also run), and none brought a contradiction or a state that leaves a session stuck.
- **Not covered:** whether sessions follow the text; the usage figures a real task notification carries; the full test suite, of which only the 29 `SKILL.md` cases ran.
- **Tension:** the skill asks for execution logs in the repo and the brief allows only this file, so the logs stay in the scratch folder and will not outlive it.
