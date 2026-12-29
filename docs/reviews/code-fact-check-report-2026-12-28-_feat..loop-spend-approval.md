# Code Fact-Check Report

**Repository:** /workspace (claude-workflows), worktree `/workspace/.worktrees/wt-loop-spend-approval`
**Scope:** whole branch diff `main...HEAD` of feat/loop-spend-approval without review artifacts other than the override log, and its three commit messages
**Checked:** 2026-12-28
**Commit:** 2db38759
**Replication:** k=3
**Total claims checked:** 34
**Summary:** 30 verified, 3 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Sub-claims count as claims. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`, and the Incorrect one is not a fabricated symbol, so none is added. Captured outputs are in the session scratchpad because this run may write only this report; they do not outlive the session.

---

## Claim 1: "No build loop starts before the owner's go on its brief, one loop runs at a time, loops run on `opus`, each loop's spend is logged, and a brainstorm runs only when the owner asks"

**Location:** `docs/decisions/log.md:122`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the skill and settings text state each of the five rules; does not establish that a script enforces the go or that a session follows the text.
**Legibility-target:** for-orchestrator-synthesis

Each rule is in the text: "starts only when, on the default branch, its `Applied:` line holds" (`skills/dev-cycle/SKILL.md:1586-1587`), "Build-loop slots: 1" (`docs/dev-cycle.md:9`), "`model: opus` whatever this session runs on" (`skills/dev-cycle/SKILL.md:1598`), "`STEM spent: TOKENS tokens, TOOLS tools, MINUTES min`" (`skills/dev-cycle/SKILL.md:887`) and "it runs only when the user asks, in session" (`skills/dev-cycle/SKILL.md:746`).

**Evidence:** `skills/dev-cycle/SKILL.md:746`, `skills/dev-cycle/SKILL.md:887`, `skills/dev-cycle/SKILL.md:1586-1589`, `skills/dev-cycle/SKILL.md:1598`, `docs/dev-cycle.md:9`

---

## Claim 2: "The proposal's `[2] hold` is left out: an unanswered entry already is the hold, and `--check-answer` reads `[2]` as drop"

**Location:** `docs/decisions/log.md:122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an approve entry's OPEN and `[2]` readings; does not establish the reading when an answers file also names the entry (claim 14b).
**Legibility-target:** for-orchestrator-synthesis

The option rule is `if (substr(s, 1, 3) == "[2]") return "drop"` in `OPTION_AWK` (`scripts/lib/dev-cycle-read.sh`, function `option`). The proposal's options were "**[2] hold** (it stays open and waiting) and **[3] drop**" (`git show 6d147331`). Run: an open entry printed `open Q-130`; answered `[2]` it printed `drop Q-130`. Command `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/r3/probe.sh` (cwd /tmp/claude-1000/s/733115392223/scratchpad/r3; the script works only in its own `mktemp -d` repo), 2026-12-29T00:24:23Z, ran to its last line (its exit code was not captured).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1173`, /tmp/claude-1000/s/733115392223/scratchpad/r3/probe.log

---

## Claim 3: "Owner, `docs/human-author/direction-12-28-26.txt`: "brief approval (Q-493 [1])", replacing the `[3] for now` of 2026-12-22; S10 as reworded at 8551227f ...; The slot line landed by hand at 71d9cbf3"

**Location:** `docs/decisions/log.md:122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotes, dates and commits; does not establish the go-back condition, which is a judgment.
**Legibility-target:** for-orchestrator-synthesis

The file reads "one unit only, brief approval (Q-493 [1])" (`docs/human-author/direction-12-28-26.txt:1`). The archive holds "Q-493: [3] for now; this week is double usage" (`docs/working/questions-archive.md:16574`), first committed 2026-12-22 (ca257fe30). 8551227f rewrote S10 to "Spend the user's attention where it steers the most: approving and prioritizing which work gets built"; 71d9cbf3 changed "Build-loop slots: 3" to "1".

**Evidence:** `docs/human-author/direction-12-28-26.txt:1`, `docs/working/questions-archive.md:16572-16574`, `docs/constraints.md`, `git show 71d9cbf3 8551227f`

---

## Claim 4: "No loop starts until you answer its brief's `approve-STEM` entry with `[1] go` ...; a brief waiting on that keeps its slot"

**Location:** `docs/dev-cycle.md:41-43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the skill's steps 8 and 10; does not establish enforcement by `--start`, which checks no answer. A reader who opens Q-493 finds [3]; the [1] is in the direction file.
**Legibility-target:** for-orchestrator-synthesis

Step 10: "otherwise it is not started" (`skills/dev-cycle/SKILL.md:1588`). Step 8 counts "absent (one waiting on its go included) or working" (`skills/dev-cycle/SKILL.md:1210`).

**Evidence:** `skills/dev-cycle/SKILL.md:1210`, `skills/dev-cycle/SKILL.md:1586-1589`

---

## Claim 5: "Step 5 reads these when it brainstorms, which it does only when you ask"

**Location:** `docs/dev-cycle.md:83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 5; does not establish that a request outside the session is read (the skill says in session only).
**Legibility-target:** for-orchestrator-synthesis

Step 5: "it runs only when the user asks, in session" (`skills/dev-cycle/SKILL.md:746`) and "Not asked: nothing runs" (`skills/dev-cycle/SKILL.md:760`).

**Evidence:** `skills/dev-cycle/SKILL.md:745-761`

---

## Claim 6: "`questions.sh counts` puts each `approve-STEM` entry ... under "real choice" ... an `approve` class in `ask_class` in `scripts/questions.sh` (the gate's own code)"

**Location:** `docs/roadmap.md:101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the class an `approve-` slug gets and the file's gate-code status; does not establish how many such entries there will be.
**Legibility-target:** for-orchestrator-synthesis

`ask_class` names only `merge-*`, `stopped-*` and `blocked-*`, then `else printf 'real choice'; fi` (`scripts/questions.sh:946-952`, whole function read). GATE_CODE, as copied in the skill, matches "scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh" (`skills/dev-cycle/SKILL.md`, step 7's review bullet).

**Evidence:** `scripts/questions.sh:945-952`, `scripts/questions.sh:1019-1035`

---

## Claim 7: "2026-12-28: the owner chose [1] (`docs/human-author/direction-12-28-26.txt`), so the unit on `feat/loop-spend-approval` replaces this Idea"

**Location:** `docs/roadmap.md:137`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reference and the two rules named; does not establish that the Idea's other proposal (a harness-research brief states its value) was built: it is replaced, not implemented.
**Legibility-target:** for-orchestrator-synthesis

The direction file holds "brief approval (Q-493 [1])" (`docs/human-author/direction-12-28-26.txt:1`); both rules are in the skill (`skills/dev-cycle/SKILL.md:746`, "it runs only when the user asks"; `skills/dev-cycle/SKILL.md:1586`, "a brief's first run (absent, or DISPATCHED 0) starts only when").

**Evidence:** `docs/human-author/direction-12-28-26.txt:1`, `skills/dev-cycle/SKILL.md:746`, `skills/dev-cycle/SKILL.md:1586`

---

## Claim 8: "Q-497: met — the owner answered before the cycle asked ... and 71d9cbf3 set one slot. Built on `feat/loop-spend-approval` (decision log row 99)"

**Location:** `docs/working/watching.md:568-577`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the citations, that no later question was filed, and the questions grammar; does not establish an observed cycle run, which the closing condition does not ask for.
**Legibility-target:** for-orchestrator-synthesis

The last commit to `docs/working/questions.md` is 6d570644 of 2026-12-25, before the 2026-12-27 condition date, and its only open entry is Q-548 (paraphrased — no quote available because this is an absence in `git log`). The entry moved unchanged but for its Status and the added line. Commands `scripts/questions.sh check`, `scripts/lib/migrations.sh check` and `bats --jobs 8 test/scripts/build-loop-orchestrator.bats` (cwd /workspace/.worktrees/wt-loop-spend-approval), ended 2026-12-29T00:24:51Z, exit 0 each (80 of 80 tests pass).

**Evidence:** `docs/working/watching.md:28`, `docs/working/watching.md:568-577`, /tmp/claude-1000/s/733115392223/scratchpad/r3/checks.log

---

## Claim 9: "Override-log rows of 2026-12-28 for `feat/loop-spend-approval` (seven rows)"

**Location:** `docs/reviews/override-log.md:1278-1284`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row's factual reason and its rubric ID; does not establish "The owner is told in the hand-off", a future act, or the merit of the dispositions.
**Legibility-target:** for-orchestrator-synthesis

A rewrite "never turn[s] `Policy: review` into `self-merge`" and the "final message name[s] any change" to paths or scope (`skills/dev-cycle/SKILL.md`, step 7, wrong brief). `DISPATCH_CAP=4` (`scripts/build-loop.sh:2207`). Step 10 reads the go from the `Applied:` line and from `--check-answer`, both on the default branch (`skills/dev-cycle/SKILL.md:1586-1588`). The record template is fingerprinted: `roadmap|record)` (`scripts/lib/migrations.sh`, `conv_source`). `workflows/codebase-onboarding.md` has no match for the go, and the diff touches no file under `workflows/` (paraphrased — no quote available because both are absences).

**Evidence:** `docs/reviews/override-log.md:1278-1284`, `skills/dev-cycle/SKILL.md:1586-1588`, `scripts/lib/migrations.sh:75-110`

---

## Claim 10: "new seeds count toward the signal on which the cycle offers a brainstorm, and a brainstorm, which runs only when the owner asks, moves surviving ideas to the roadmap's Ideas"

**Location:** `guides/harness-feedback.md:143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 5; does not establish that any one seed count triggers the offer (other signals exist).
**Legibility-target:** for-orchestrator-synthesis

Step 5 lists "10+ ideas seeded since the last brainstorm" as a signal (`skills/dev-cycle/SKILL.md:754`), then "final message then offers a brainstorm in one line" (`skills/dev-cycle/SKILL.md:761`) and "surviving ideas go to the roadmap's Ideas" (same paragraph).

**Evidence:** `skills/dev-cycle/SKILL.md:745-772`

---

## Claim 11: "the cycle's next iteration adds its In flight line ... and files an `approve-STEM` question for it, as it does for a brief it wrote itself; once you answer `[1] go` and a loop slot is free, it dispatches a build loop"

**Location:** `guides/parallel-sessions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a readable hand-written brief no loop has run; does not establish what happens to one `--status` skips (the guide says it is not dispatched).
**Legibility-target:** for-orchestrator-synthesis

Step 8: "An open brief that no loop has run yet (absent, or DISPATCHED 0 on a branch made by hand) and that has none gets one here too, however full the queue" (`skills/dev-cycle/SKILL.md:1273-1275`).

**Evidence:** `skills/dev-cycle/SKILL.md:1271-1281`, `skills/dev-cycle/SKILL.md:1586-1590`

---

## Claim 12: "So is the owner's quota: no build loop starts without their go (step 8, **The owner's go**)"

**Location:** `skills/dev-cycle/SKILL.md:122-123`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the named paragraph exists once and step 10 applies it to first runs; does not establish a separate go for later runs, which step 8 says one go covers.
**Legibility-target:** for-orchestrator-synthesis

`**The owner's go.** A brief is cheap to write` (`skills/dev-cycle/SKILL.md:1271`) and the first-run bullet (`skills/dev-cycle/SKILL.md:1586`).

**Evidence:** `skills/dev-cycle/SKILL.md:1271-1281`, `skills/dev-cycle/SKILL.md:1586-1589`

---

## Claim 13: "it runs only when the user asks, in session. These are signals ... (the digest's section 7 prints the counts and dates) ... Not asked: nothing runs; the `5.` line reads `not due`"

**Location:** `skills/dev-cycle/SKILL.md:746-761`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the digest's output and the template value `not due`; does not establish that the digest's own heading, still "brainstorm triggers", was updated (rubric C2, settled).
**Legibility-target:** for-orchestrator-synthesis

`scripts/dev-cycle.sh:757` prints "- Last brainstorm: $last_bs (... day(s) ago)" and `:772` "- Roadmap Now since the last brainstorm: $bs_now". The template reads "5. brainstorm: <ran: trigger / not due>" (`skills/dev-cycle/SKILL.md:1472`).

**Evidence:** `scripts/dev-cycle.sh:713-776`, `skills/dev-cycle/SKILL.md:1472`

---

## Claim 14a: "asks for a plain [1] or [2], which, given in session, replaces any answer line the entry holds"

**Location:** `skills/dev-cycle/SKILL.md:1180-1181`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the land through `--cycle-diff --answered`, a replaced prose line in the entry, a session [1] after a file's prose or [1]-with-note, and a session [2] after a file's prose; does not establish a session [2] after a file's [1], nor either option against a bare `Q-NNN:` line whose next line is the other option (14b).
**Legibility-target:** for-orchestrator-synthesis

An entry marked ANSWERED with `Q-130: maybe later`, replaced by `Q-130: [1]`, passed `--cycle-diff --answered Q-130` (`ok`) and then read `keep Q-130`. With `Q-130: hold it for now` in an answers file, session [1] read `keep` and session [2] `drop`. With `Q-130: [1] but only docs` (or the note on the next line), session [1] read `keep`. Command `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/r3/probe.sh` (cwd /tmp/claude-1000/s/733115392223/scratchpad/r3; the script works only in its own `mktemp -d` repo), 2026-12-29T00:24:23Z, ran to its last line (its exit code was not captured).

**Evidence:** `scripts/build-loop.sh:2752`, /tmp/claude-1000/s/733115392223/scratchpad/r3/probe.log

---

## Claim 14b: "a note you cannot apply ... the final message asks for a plain [1] or [2], which, given in session, replaces any answer line [the session [2] is then acted on: "`drop` closes the brief", "dropped next iteration", "step 7 acts on it next"]"

**Location:** `skills/dev-cycle/SKILL.md:1177-1181`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a session [2] when an owner's answers file on main still holds a `[1]` line (with a note the cycle could not apply) for the same entry, and the mirrored bare-line cases; does not touch a [2] with no conflicting answers-file line, which works.
**Legibility-target:** for-author

The answer lands but is never acted on. The session line replaces only the entry's own line; the answers file, which the cycle never writes, keeps its `[1]`. `check_answer` then compares the two and skips:

```bash
# scripts/lib/dev-cycle-read.sh:1695, check_answer (row 19 of its table)
if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]; then echo "skip $a: its entry in $where reads $hit but $src reads $fr"; return; fi
```
(excerpt is one statement; enclosing check_answer() is :1575-1702 — read)

Run, answers file `Q-130: [1] but only docs`, session `[2]`:

```
before: keep Q-130 from docs/human-author/answers-2026-10-02.txt:1
cycle-diff --answered: ok
after: skip Q-130: its entry in docs/working/questions.md reads drop but docs/human-author/answers-2026-10-02.txt:1 reads keep
```

The same skip came with the note on the line under `[1]`. Step 7 sends a skip to "the record and the final message" only, so the brief is not dropped, keeps its slot, and the skip repeats each iteration until the owner edits the answers file. This is the bullet's own case: an unusable note is one of the two states in which it asks for "a plain [1] or [2]". So `skills/dev-cycle/SKILL.md:1668` ("its [2] \"dropped next iteration\"") and `skills/dev-cycle/SKILL.md:1683` ("step 7 acts on it next") are false in this case too. A bare `Q-130:` line with `[2]` on its next line blocks a session [1] the same way (step 10's `--check-answer` does not print `keep`, so the brief stays `awaiting go`), and `[1]` there blocks a session [2]. The precise version: the session answer decides only when no answers-file line for the entry reads another option; otherwise the message must ask the owner to change that line. Command `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/r3/probe.sh` (cwd /tmp/claude-1000/s/733115392223/scratchpad/r3; the script works only in its own `mktemp -d` repo), 2026-12-29T00:24:23Z, ran to its last line (its exit code was not captured).

**Evidence:** `skills/dev-cycle/SKILL.md:1177-1181`, `skills/dev-cycle/SKILL.md:1668`, `skills/dev-cycle/SKILL.md:1683`, `scripts/lib/dev-cycle-read.sh:1433`, `scripts/lib/dev-cycle-read.sh:1575-1702`, /tmp/claude-1000/s/733115392223/scratchpad/r3/probe.log

---

## Claim 15a: "Read the whole answer first: text after the option, and lines under it ... are a note ... A go given in session is applied as its answer is written, note and item together, so step 9 lands them"

**Location:** `skills/dev-cycle/SKILL.md:1173-1177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the gate takes the brief edit, the `Applied:` item and the closed entry in one land, for a session go and an answers-file go; does not establish that the reader prints the note (it does not: the session reads the file line).
**Legibility-target:** for-orchestrator-synthesis

An answers-file `[1]` with a note under it printed `keep Q-130 from ...:1`; the land with a brief edit and `Applied: Q-130=go` printed `ok` under `--file-answered`, after which the entry read `keep Q-130` and `--start` printed `dispatched 1`. The session form passes in the new bats case (claim 27). Command `timeout 200 bash probe2.sh` (cwd /tmp/claude-1000/s/733115392223/scratchpad/r3), 2026-12-29T00:28:48Z, exit 0.

**Evidence:** `skills/dev-cycle/SKILL.md:1173-1177`, /tmp/claude-1000/s/733115392223/scratchpad/r3/probe2.log, /tmp/claude-1000/s/733115392223/scratchpad/r3/checks.log

---

## Claim 15b: "and step 10 starts the brief in the same iteration"

**Location:** `skills/dev-cycle/SKILL.md:1176-1177`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the start follows from the go alone; does not dispute that steps 7, 9 and 10 allow it when a slot is free.
**Legibility-target:** for-author

The order allows it, but step 10 starts it only while "`--settings` prints `constraints ok`" and only into "free slots (`--settings`' `slots` less the loops this session runs), first the fix brief ..., then briefs step 7 sends back, then absent ones" (`skills/dev-cycle/SKILL.md`, step 10, first paragraph). With one slot, a send-back in the same iteration, or a loop still running when a failed check's fix brief gets its go, leaves the brief unstarted. Precise version: "step 10 can start the brief in the same iteration, when a slot is free".

**Evidence:** `skills/dev-cycle/SKILL.md:1565-1589`, `skills/dev-cycle/SKILL.md:1640-1643`

---

## Claim 16: "Any other answer, or a note you cannot apply, starts nothing and gets no `Applied:` item, so it is read again each iteration ... An `approve-STEM` entry's `unrecognized` answer gets no item (above)"

**Location:** `skills/dev-cycle/SKILL.md:1177-1196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that no other rule in step 7 marks the answer read or closes the entry; does not establish what a later answer does (14a, 14b).
**Legibility-target:** for-orchestrator-synthesis

Step 7 reads "`approve-STEM` entry, less those on its `Applied:` line" (`skills/dev-cycle/SKILL.md:1123`), so no item means it is read again. The file-close rule needs both an option and that "the ID goes on an `Applied:` line below" (step 7, answers files), so an unusable `[1]` note leaves the entry open. The `noted` action is excepted at `skills/dev-cycle/SKILL.md:1196`.

**Evidence:** `skills/dev-cycle/SKILL.md:1123`, `skills/dev-cycle/SKILL.md:1177-1181`, `skills/dev-cycle/SKILL.md:1192-1196`

---

## Claim 17: "never a merge or `approve-STEM` entry, each found by its heading ... of every brief's `Asked:` items, merge entries and `approve-STEM` entry, less those on its `Applied:` line"

**Location:** `skills/dev-cycle/SKILL.md:1119-1123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the heading form is readable in either questions file; does not establish a mechanical lookup by slug (none exists for either kind).
**Legibility-target:** for-orchestrator-synthesis

An entry headed `### Q-130 · approve-2026-10-01-x` read `keep Q-130` in `questions.md` and again after a move to `questions-archive.md`. Command `timeout 200 bash probe2.sh` (cwd /tmp/claude-1000/s/733115392223/scratchpad/r3), 2026-12-29T00:28:48Z, exit 0. (The later `skip ... both` line in that log is the probe's own leftover archive copy.)

**Evidence:** `scripts/lib/dev-cycle-read.sh:1575-1702`, /tmp/claude-1000/s/733115392223/scratchpad/r3/probe2.log

---

## Claim 18: "**Spend.** For each build loop whose task notification this session read ... from the notification's usage figures (one it lacks reads `?`) ... The figure is the loop's own: it may leave out the agents the loop started. The final message repeats the total"

**Location:** `skills/dev-cycle/SKILL.md:886-890`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that past notifications gave token figures and that the final message carries the total; does not establish the notification's exact fields or whether nested agents are counted (the text says "may").
**Legibility-target:** for-orchestrator-synthesis

An earlier cycle recorded such figures: "the four whose use was reported spent about 187,000, 288,000, 327,000 and 330,000 tokens, not counting the review agents they started" (`docs/working/questions-archive.md`, Q-493's body). The Final message lists "`Spent today` (step 7)" (`skills/dev-cycle/SKILL.md:1668`).

**Evidence:** `docs/working/questions-archive.md:16572-16584`, `skills/dev-cycle/SKILL.md:1668`

---

## Claim 19: "loop step 7 read as absent (one waiting on its go included) or working, plus those it sends back to a loop"

**Location:** `skills/dev-cycle/SKILL.md:1210`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a waiting brief reads `absent` and so is counted; does not establish a count in code (the session counts).
**Legibility-target:** for-orchestrator-synthesis

`--status` on an undispatched brief printed `open review feat/x absent - - 0`; an answer on an entry changes no field of that line. Command `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/r3/probe.sh` (cwd /tmp/claude-1000/s/733115392223/scratchpad/r3; the script works only in its own `mktemp -d` repo), 2026-12-29T00:24:23Z, ran to its last line (its exit code was not captured).

**Evidence:** `scripts/build-loop.sh:1318-1360`, /tmp/claude-1000/s/733115392223/scratchpad/r3/probe.log

---

## Claim 20: "quota the loop will spend (it is spent before the entry is filed, so no answer to the entry can stop it; the brief's `approve-STEM` entry asks about it before the loop starts)"

**Location:** `skills/dev-cycle/SKILL.md:1256-1257`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of the two entries; does not establish anything about the other listed non-reasons, which this diff leaves alone.
**Legibility-target:** for-orchestrator-synthesis

The merge entry is filed on a `ready` tip (step 7), after the loop ran; the approve entry is filed "in the iteration that writes" the brief (`skills/dev-cycle/SKILL.md:1272`).

**Evidence:** `skills/dev-cycle/SKILL.md:1249-1262`, `skills/dev-cycle/SKILL.md:1271-1273`

---

## Claim 21: "**The owner's go.** ... each brief gets one `you: judgment` entry, slug `approve-STEM` ... An open brief that no loop has run yet (absent, or DISPATCHED 0 on a branch made by hand) ... One go covers every run of the brief up to the cap"

**Location:** `skills/dev-cycle/SKILL.md:1271-1281`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the reader prints for the two unrun cases, the cap and the options' readings; does not establish that a rewritten brief is asked about again (it is not: rubric A3, settled).
**Legibility-target:** for-orchestrator-synthesis

A hand-made branch printed `working ... 0`, an absent one `absent - - 0`. The cap is `DISPATCH_CAP=4` (`scripts/build-loop.sh:2207`), and step 10's bullet is limited to "a brief's first run", so later runs need no new go. Command `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/r3/probe.sh` (cwd /tmp/claude-1000/s/733115392223/scratchpad/r3; the script works only in its own `mktemp -d` repo), 2026-12-29T00:24:23Z, ran to its last line (its exit code was not captured).

**Evidence:** `skills/dev-cycle/SKILL.md:1586`, `scripts/build-loop.sh:1318-1360`, /tmp/claude-1000/s/733115392223/scratchpad/r3/probe.log

---

## Claim 22: "Step 10's entries land after this test and are not tested: ... or a fix brief's `approve-STEM` entry"

**Location:** `skills/dev-cycle/SKILL.md:1441-1443`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the entry is written; does not establish the other listed entries' order, unchanged here.
**Legibility-target:** for-orchestrator-synthesis

The fix brief is written in step 10's "The check's result", "with its `approve-STEM` entry" (`skills/dev-cycle/SKILL.md:1640`), after step 9's land.

**Evidence:** `skills/dev-cycle/SKILL.md:1625-1660`

---

## Claim 23: "The batch answers only entries of the kind that block listed ... "go" on an `approve-STEM` entry ... and several open `approve-STEM` entries as another [block]"

**Location:** `skills/dev-cycle/SKILL.md:1515-1520`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement between step 9's rule and the Final message; does not establish a script check of either (none exists).
**Legibility-target:** for-orchestrator-synthesis

The Final message offers merge entries "as one block, and several open `approve-STEM` entries as another, offered as `Q-235..237: [1]`" (`skills/dev-cycle/SKILL.md:1663`), so each block holds one kind, which is what step 9 lets a batch answer (`skills/dev-cycle/SKILL.md:1520`).

**Evidence:** `skills/dev-cycle/SKILL.md:1515-1522`, `skills/dev-cycle/SKILL.md:1663-1664`

---

## Claim 24: "a brief's first run (absent, or DISPATCHED 0) starts only when ... `Applied:` line holds its `approve-STEM` entry's `Q-NNN=go` and `--check-answer Q-NNN` prints `keep`"

**Location:** `skills/dev-cycle/SKILL.md:1586-1589`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that DISPATCHED is 0 before any recorded dispatch, that `--start` serves the absent case and `--prompt` the hand-made branch; does not establish a refusal by either mode without a go (neither checks).
**Legibility-target:** for-orchestrator-synthesis

`--start` on a brief whose branch exists printed `refuse ...: its branch feat/x exists; --prompt re-dispatches it`; `--prompt --steal` on it printed `ok`, `lock UTC ...` and `dispatched 1`; `--start` on an absent one printed the same three lines. `disp=0` stands without a `Dispatched:` line (`scripts/build-loop.sh:1319`, whole function read). A count lost with a dead session also reads 0, but that brief's go is already on main. Command `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/r3/probe.sh` (cwd /tmp/claude-1000/s/733115392223/scratchpad/r3; the script works only in its own `mktemp -d` repo), 2026-12-29T00:24:23Z, ran to its last line (its exit code was not captured).

**Evidence:** `scripts/build-loop.sh:1318-1360`, `scripts/build-loop.sh:2256-2305`, /tmp/claude-1000/s/733115392223/scratchpad/r3/probe.log

---

## Claim 25: "isolation, `model: opus` whatever this session runs on, in every repo that uses this skill"

**Location:** `skills/dev-cycle/SKILL.md:1598`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the Agent tool takes `opus` as a model value and that the text is the shared skill's; does not establish which Opus version it resolves to.
**Legibility-target:** for-orchestrator-synthesis

The Agent tool's `model` parameter in this session lists `sonnet`, `opus`, `haiku`, `fable` (paraphrased — no quote available because the schema is the harness's, not a repo file). No settings line overrides it: `docs/dev-cycle.md` names no model (paraphrased — absence).

**Evidence:** `skills/dev-cycle/SKILL.md:1597-1599`, `docs/dev-cycle.md`

---

## Claim 26a: "with its `approve-STEM` entry, whose question opens by saying that the health check failed; once the owner gives the go it takes the next free slot ... or a slot is free for a failed check's fix brief that has its go and that step 10 can dispatch"

**Location:** `skills/dev-cycle/SKILL.md:1640-1684`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement of the fix-brief text, the slot order and the Wait paragraph, and the wakeup after a landed [2]; does not establish the [2] being acted on when an answers file disagrees (14b).
**Legibility-target:** for-orchestrator-synthesis

Step 10 fills slots with "first the fix brief that the newest `10.` line ... names" (`skills/dev-cycle/SKILL.md`, step 10, first paragraph), under the first-run bullet. Wait requires the go (`skills/dev-cycle/SKILL.md:1675`), so an unanswered fix brief does not restart the cycle at once. A session [2] is read by `--check-answer` only once on main, so a wakeup is needed (`skills/dev-cycle/SKILL.md:1683`); a [1] is applied in the same iteration and needs none.

**Evidence:** `skills/dev-cycle/SKILL.md:1565-1589`, `skills/dev-cycle/SKILL.md:1640-1643`, `skills/dev-cycle/SKILL.md:1673-1687`

---

## Claim 26b: "an `approve-STEM` entry's [1] "go, in session: started""

**Location:** `skills/dev-cycle/SKILL.md:1668`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the fixed label for a session go; the [2] label is covered by 14b.
**Legibility-target:** for-author

The label says "started" unconditionally, but step 10 may leave the brief unstarted for want of a free slot, for constraints that do not read `ok`, or on a `--start` refusal (claim 15b). Precise version: "started" only when the `10.` line says `STEM dispatched N`, else "go recorded, starts when a slot is free".

**Evidence:** `skills/dev-cycle/SKILL.md:1565-1610`, `skills/dev-cycle/SKILL.md:1668`

---

## Claim 27: "SKILL.md starts no build loop before the owner's go on its brief, logs what each loop spent, runs loops on opus and brainstorms only when asked; the gate reads the entry's two options as keep and drop and takes the edits (Q-493 [1])"

**Location:** `test/scripts/build-loop-orchestrator.bats:1902`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the test fails when what its title names is removed, and the changed older cases; does not establish coverage of lines it does not pin, listed below.
**Legibility-target:** for-orchestrator-synthesis

It passes at HEAD. Commands `scripts/questions.sh check`, `scripts/lib/migrations.sh check` and `bats --jobs 8 test/scripts/build-loop-orchestrator.bats` (cwd /workspace/.worktrees/wt-loop-spend-approval), ended 2026-12-29T00:24:51Z, exit 0 each (80 of 80 tests pass). Deleting each of the 59 added lines of the skill in turn, and running the file's skill-text cases: the lines for the go, its first-run bullet, the no-item rule, the slot count, `opus`, the spend format and the brainstorm gate each made a case fail. Making the reader map `[2]` to `done` failed the new test (`done Q-130`). Added lines whose removal no test notices: 1180-1181 (what the final message asks for, and the replacement rule of claim 14b), 1194 and 1196 (the `go` action and the `Applied:` exception), 1275-1277 (the entry's question and `If you say no`), 1443, 1119, 889-890 and 1683 (the wakeup after a [2]). The comment that the paragraph "sits outside the block the brief convention is fingerprinted from" holds: `migrations.sh check` exits 0. Command `timeout 580 bash /tmp/claude-1000/s/733115392223/scratchpad/r3/mut.sh` (a `git archive` of 2db38759 in its own `mktemp -d`), 2026-12-29T00:25:27Z to 00:30:02Z, exit 0.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1902-1935`, `scripts/lib/migrations.sh:104-107`, /tmp/claude-1000/s/733115392223/scratchpad/r3/mut.log, /tmp/claude-1000/s/733115392223/scratchpad/r3/checks.log

---

## Claim 28a: "Differs from the proposal in one place: no "[2] hold" option"

**Location:** `commit 391df3ad (message body)`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of differences only; settled as Won't-Fix (rubric A9), and that reason, that the next commit lists them, is true.
**Legibility-target:** for-author

The `[2] hold` difference is real, but there are others: the proposal started a brief on an in-session ID ("or in session: an `--answered` ID", `git show 6d147331`), without an `Applied:` item. Commit 1a25e7b6 says "Corrects 391df3ad: besides leaving out [2] hold, the text differs".

**Evidence:** `git show 6d147331`, `git show 391df3ad`, commit 1a25e7b6

---

## Claim 28b: "Step 8 files one approve-STEM entry per brief ... The one-slot setting already landed by hand at 71d9cbf3 ... a [2] drop closes the brief through step 7, and a batched answer covers approve entries ... Q-497 is closed here"

**Location:** `commit 391df3ad (message body)`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message's other statements against that commit; does not establish the present text, which the next commit changed.
**Legibility-target:** for-orchestrator-synthesis

At 391df3ad the skill holds the approve entry, the go bullet, "An `approve-STEM` entry (step 8): `keep` is the go" and "it runs only when the user asks, in session or in an answers file" (`git show 391df3ad:skills/dev-cycle/SKILL.md:746`, `:1173`, `:1270`). 71d9cbf3 is on main and changes the slots line.

**Evidence:** `git show 391df3ad`, `git show 71d9cbf3`

---

## Claim 29: "A note under an answers-file [1] is read; a note that cannot be applied, or any answer but [1] or [2], leaves the entry to be read again ... Corrects 391df3ad: ... the text differs from the proposal in needing the go on the brief's Applied: line ..."

**Location:** `commit 1a25e7b6 (message body)`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed change and difference; does not establish that the list is exhaustive (narrower wording, such as the proposal's note that the owner may edit the model line, is not listed).
**Legibility-target:** for-orchestrator-synthesis

Each item is in the text: `skills/dev-cycle/SKILL.md:1174` ("lines under it before the next"), `:1178-1179` ("gets no `Applied:` item"), `:1586` ("a brief's first run"), `:1663` (the second block), `:746` ("in session"). The proposal has none of the five listed differences: its bullet reads "only once its `approve-STEM` entry is answered **[1] go** (on the default branch, in an answers file step 7 applied, or in session: an `--answered` ID)".

**Evidence:** `git show 1a25e7b6`, `git show 6d147331`, `skills/dev-cycle/SKILL.md:1173-1181`

---

## Claim 30: "name the approve entry's exception in the Applied: rule"

**Location:** `commit 2db38759 (subject)`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's one-line change; does not establish "Found by the fix-drift check", which leaves no record on the branch.
**Legibility-target:** for-orchestrator-synthesis

The commit adds one sentence: "An `approve-STEM` entry's `unrecognized` answer gets no item (above)." (`skills/dev-cycle/SKILL.md:1196`).

**Evidence:** `git show 2db38759`, `skills/dev-cycle/SKILL.md:1196`

---

## Claims Requiring Attention

### Incorrect
- **Claim 14b** (`skills/dev-cycle/SKILL.md:1177-1181`; also `:1668`, `:1683`): after an answers-file `[1]` whose note could not be applied, a session [2] lands but `--check-answer` then prints a skip, so the brief is never dropped and keeps its slot. Say that the answers-file line must be changed too, or give the drop another route.

### Stale
- None.

### Mostly Accurate
- **Claim 15b** (`skills/dev-cycle/SKILL.md:1176-1177`): "step 10 starts the brief in the same iteration" holds only when a slot is free and constraints read `ok`.
- **Claim 26b** (`skills/dev-cycle/SKILL.md:1668`): the label "go, in session: started" is printed even when step 10 did not start it.
- **Claim 28a** (commit 391df3ad): "in one place" undercounts; settled as Won't-Fix, corrected by 1a25e7b6.

### Unverifiable
- None.

## Goal-Alignment Note

**Success criterion (verbatim):** a report in the code-fact-check format at the path below with a verdict on every checkable claim.

**Answered:** every item in the brief's list: the approve bullet and its answers-file cases (14a to 16), step 10's first run (24), the order of steps 7, 9 and 10 and the [2] close (15a, 15b, 14b), the batch rule and blocks (23), slots, fix brief, Wait and reasons (19, 20, 22, 26a), the docs, log row, Q-497 close, roadmap and override rows (1 to 11), the commit messages (28a to 30) and the test (27).

**Out of scope:** whether the design is right, and whether a session follows instruction text. The unpinned lines in claim 27 are for the critics to weigh.

**Escalate:** claim 14b, before the merge: pass 1's fix for rubric A4 ("a session answer replaces the line") does not hold for a session [2] over an answers-file `[1]`.

**Decisions I made:** split 14b from 14a because the replacement works and its promised effect does not; kept captured outputs in the scratchpad; did not re-verdict rows the brief calls settled beyond checking their stated reasons.

## Merge note

This merged report carries replicate 3's claims, because it holds the most severe verdict on every cluster the replicates disputed. Clusters where another replicate said something different or more:

- **Claim 14b (session answer against an answers-file line):** r1=Mostly accurate (its 19b) · r2=Mostly accurate (its 13b) · r3=Incorrect. r1 adds that a file `[3]` blocks both a session [1] and [2], and that a skipped [1] shows only as `awaiting go`.
- **Claims 15b and 26b (same iteration; the "started" label):** all three Mostly accurate.
- **Claim 28a (commit 391df3ad, "in one place"):** all three Mostly accurate.
- **What the task notification counts (`Spend` paragraph):** r1=Verified as hedged text · r2=Unverifiable, because it comes from Claude Code · r3=Verified.
- **"Found by the fix-drift check" (commit 2db38759):** r1 and r2=Unverifiable, no committed record of the run · r3=Verified or not raised.

## Escalations

- None unrouted: both critics ran after these reports and were given the disputed claims.

## Verdict stability

Clusters disputed: 3 (claim 14b, the spend figure, the drift-check line). Every other cluster more than one replicate raised had the same verdict.
