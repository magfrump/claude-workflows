# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-loop-spend-approval (claude-workflows)
**Scope:** `main...HEAD` on `feat/loop-spend-approval` (8551227f..2db38759), without `docs/reviews/` but for the new override-log rows; the three commit messages; replicate r2, confirming pass
**Commit:** 2db38759
**Checked:** 2026-12-28
**Total claims checked:** 30
**Summary:** 24 verified, 4 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

`docs/reviews/hallucination-patterns.md` was read first; no claim matches a logged pattern. The execution logs are in the session scratchpad, not `docs/reviews/execution-logs/`, because the brief allows no other file to be written; copy them if they must outlive the session.

---

## Claim 1: "No build loop starts before the owner's go on its brief, one loop runs at a time, loops run on `opus`, each loop's spend is logged ... One slot is this repo's setting; the rest applies in every repo that uses the skill"

**Location:** `docs/decisions/log.md:122`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the skill text states each rule and that the slot line is per repo; does not establish that a session follows the text or that `build-loop.sh --start` checks the go (it does not; rubric C1, settled).
**Legibility-target:** for-author

Step 10 holds the rule: "a brief's first run (absent, or DISPATCHED 0) starts only when, on the default branch, its `Applied:` line holds its `approve-STEM` entry's `Q-NNN=go`" (`skills/dev-cycle/SKILL.md:1586-1587`, excerpt ends mid-bullet; the bullet continues to :1589, read). The setting is `Build-loop slots: 1` (`docs/dev-cycle.md:9`), and the model line reads "`model: opus` whatever this session runs on, in every repo that uses this skill" (`skills/dev-cycle/SKILL.md:1598`).

**Evidence:** skills/dev-cycle/SKILL.md:1586-1598, skills/dev-cycle/SKILL.md:886-891, skills/dev-cycle/SKILL.md:743-762, docs/dev-cycle.md:9

---

## Claim 2: "`--check-answer` reads `[2]` as drop; the proposal's `[2] hold` is left out"

**Location:** `docs/decisions/log.md:122`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an answered entry holding a plain `[2]` and the proposal's option list; does not establish how a `[2]` in an answers file meets another recorded answer (Claim 13b).
**Legibility-target:** for-author

The option rule holds `if (substr(s, 1, 3) == "[2]") return "drop"` (`scripts/lib/dev-cycle-read.sh:1173`; excerpt ends inside `option()`, which continues to :1183, read). Run: an entry whose line became `[2]` printed `drop Q-130`. The proposal's text is "**[2] hold** (it stays open and waiting) and **[3] drop**" (`git show 6d147331`, step 8 hunk). Command `bash /tmp/claude-1000/s/733115392223/scratchpad/r2probe2.sh`, cwd a fresh `mktemp -d` clone of HEAD, exit 0, 2026-12-29T00:26:26Z to 00:26:41Z, output `/tmp/claude-1000/s/733115392223/scratchpad/r2probe2-out.txt`: cases P2, P3 and P5.

**Evidence:** scripts/lib/dev-cycle-read.sh:1170-1183, /tmp/claude-1000/s/733115392223/scratchpad/r2probe2-out.txt

---

## Claim 3: "Owner, direction-12-28-26.txt: "brief approval (Q-493 [1])", replacing the `[3] for now` of 2026-12-22; S10 as reworded at 8551227f puts the owner's attention on approving which work gets built. The slot line landed by hand at 71d9cbf3"

**Location:** `docs/decisions/log.md:122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotes, dates, commits and S10's new wording; does not establish who typed commit 71d9cbf3.
**Legibility-target:** for-author

The direction file reads "one unit only, brief approval (Q-493 [1])" (`docs/human-author/direction-12-28-26.txt:1`). Q-493's answer reads "[3] for now; this week is double usage with a free reset" (`docs/working/questions-archive.md:16574`) and landed in ca257fe30 on 2026-12-22. S10 now opens "Spend the user's attention where it steers the most: approving and prioritizing which work gets built." (`docs/constraints.md:31`), added by 8551227f. 71d9cbf3 changes `Build-loop slots: 3` to `1` and nothing else (paraphrased — no quote available because the claim is about a whole commit's diff).

**Evidence:** docs/human-author/direction-12-28-26.txt:1, docs/working/questions-archive.md:16574, docs/constraints.md:31

---

## Claim 4: "No loop starts until you answer its brief's `approve-STEM` entry with `[1] go` ...; a brief waiting on that keeps its slot. The queue counts open briefs whose loop is absent (not yet dispatched) or working"

**Location:** `docs/dev-cycle.md:41-45`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with steps 8 and 10 and what `--status` prints for a waiting brief; does not cover a re-dispatch, which needs no second go.
**Legibility-target:** for-author

Step 8 counts "open briefs whose loop step 7 read as absent (one waiting on its go included) or working" (`skills/dev-cycle/SKILL.md:1209-1210`). `--status` printed `open review feat/x absent - - 0` for an undispatched brief and `open review feat/x working SHA DATE 0` for one whose branch was made by hand, so both kinds of waiting brief are counted. Command `bash /tmp/claude-1000/s/733115392223/scratchpad/r2probe2.sh`, cwd a fresh `mktemp -d` clone of HEAD, exit 0, 2026-12-29T00:26:26Z to 00:26:41Z, output `/tmp/claude-1000/s/733115392223/scratchpad/r2probe2-out.txt`: case D.

**Evidence:** skills/dev-cycle/SKILL.md:1207-1213, docs/dev-cycle.md:39-46, /tmp/claude-1000/s/733115392223/scratchpad/r2probe2-out.txt

---

## Claim 5: "Step 5 reads these when it brainstorms, which it does only when you ask"

**Location:** `docs/dev-cycle.md:83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 5; does not cover the digest's heading "brainstorm triggers", which is settled (rubric C2).
**Legibility-target:** for-author

Step 5: "it runs only when the user asks, in session." (`skills/dev-cycle/SKILL.md:746`), and "Not asked: nothing runs" (`skills/dev-cycle/SKILL.md:760`).

**Evidence:** skills/dev-cycle/SKILL.md:743-775

---

## Claim 6: "`questions.sh counts` puts each `approve-STEM` entry under "real choice", so routine approvals swell that row and their waiting time cannot be read ... Would change: an `approve` class in `ask_class` in `scripts/questions.sh` (the gate's own code), its header and its test"

**Location:** `docs/roadmap.md:101`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the class an `approve-` slug gets, the pooled wait and the gate-code label; does not establish that `ask_class` is the only edit needed (`cmd_counts` also lists the classes it prints, at :1057).
**Legibility-target:** for-author

`ask_class` tests `merge-*`, then `stopped-*` and `blocked-*`, then `else printf 'real choice'; fi` (`scripts/questions.sh:949-951`). Waits are kept per class: `r="$(median_max "${waits[$class]:-}")"` (`scripts/questions.sh:1062`; excerpt ends inside `cmd_counts()`, whose loop to :1073 was read). `GATE_CODE` matches `questions` (`scripts/lib/dev-cycle-read.sh:1065`).

**Evidence:** scripts/questions.sh:945-952, scripts/questions.sh:1057-1073, scripts/lib/dev-cycle-read.sh:1065

---

## Claim 7: "2026-12-28: the owner chose [1] ..., so the unit on `feat/loop-spend-approval` replaces this Idea: a brainstorm only on request, and the owner's go before each loop"

**Location:** `docs/roadmap.md:137`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the owner's choice and what the branch builds; does not establish that the Idea's other half (a research brief stating what it changes for the owner) is met word for word.
**Legibility-target:** for-author

The direction file names "Q-493 [1]" (`docs/human-author/direction-12-28-26.txt:1`), and Q-493's [1] is "Adopt all of it" (`docs/working/questions-archive.md:16586`). Step 8 asks each entry to say "in plain words what the loop would change and for whom" (`skills/dev-cycle/SKILL.md:1275-1276`).

**Evidence:** docs/human-author/direction-12-28-26.txt:1, docs/working/questions-archive.md:16586, skills/dev-cycle/SKILL.md:1271-1281

---

## Claim 8: "Q-497: met — the owner answered before the cycle asked: direction-12-28-26.txt (8551227f, 2026-12-28) ..., and 71d9cbf3 set one slot. Built on `feat/loop-spend-approval` (decision log row 99)"

**Location:** `docs/working/watching.md:570`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commits, the date, the row and the file's structure after the move; does not establish that the watch's own remedy (a costed re-ask) was carried out, which the close says was overtaken.
**Legibility-target:** for-author

The newest cycle record is `cycle-2026-12-25.md`, so no iteration reached the watch's date of 2026-12-27 (paraphrased — no quote available because the claim covers the absence of a later record). The entry's body is unchanged under `## Closed`. `questions.sh check` printed `questions: structure valid, indexes current`, exit 0. Command `bash /tmp/claude-1000/s/733115392223/scratchpad/r2probe.sh`, cwd a fresh `mktemp -d` clone of HEAD, script exit 0, 2026-12-29T00:24:54Z to 00:26:07Z, output `/tmp/claude-1000/s/733115392223/scratchpad/r2probe-out.txt` (five of its extra cases failed on setup errors in the probe and were rerun in r2probe2).

**Evidence:** docs/working/watching.md:568-577, docs/working/watching.md:28, /tmp/claude-1000/s/733115392223/scratchpad/r2probe-out.txt

---

## Claim 9: "new seeds count toward the signal on which the cycle offers a brainstorm, and a brainstorm, which runs only when the owner asks, moves surviving ideas to the roadmap's Ideas"

**Location:** `guides/harness-feedback.md:143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 5; does not establish that ingested entries always take the seed shape.
**Legibility-target:** for-author

Step 5 lists "10+ ideas seeded since the last brainstorm" among its signals (`skills/dev-cycle/SKILL.md:754`), then "the final message then offers a brainstorm in one line" (`skills/dev-cycle/SKILL.md:760-761`), and "surviving ideas go to the roadmap's Ideas" (`skills/dev-cycle/SKILL.md:767`).

**Evidence:** skills/dev-cycle/SKILL.md:743-775

---

## Claim 10: "the cycle's next iteration adds its In flight line to `docs/roadmap.md` and files an `approve-STEM` question for it ...; once you answer `[1] go` and a loop slot is free, it dispatches a build loop"

**Location:** `guides/parallel-sessions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a hand-written brief that `--check-brief` can read; a skipped brief gets neither, as the paragraph's last sentence partly says.
**Legibility-target:** for-author

The Rules: a brief "whose path no In flight line names (compared as text) gets one, whatever its state" (`skills/dev-cycle/SKILL.md:247-248`). Step 8: "An open brief that no loop has run yet (absent, or DISPATCHED 0 on a branch made by hand) and that has none gets one here too" (`skills/dev-cycle/SKILL.md:1273-1274`).

**Evidence:** skills/dev-cycle/SKILL.md:246-249, skills/dev-cycle/SKILL.md:1271-1281, skills/dev-cycle/SKILL.md:1580-1589

---

## Claim 11: "For each build loop whose task notification this session read ..., the `7.` line adds `STEM spent: ...`, from the notification's usage figures ... The figure is the loop's own: it may leave out the agents the loop started"

**Location:** `skills/dev-cycle/SKILL.md:886-891`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the text is hedged and that the final message repeats the total; does not establish what a background task's notification reports or whether it counts nested agents.
**Legibility-target:** for-author

The notification comes from Claude Code, not from this repo, so no code here can be read for it (paraphrased — no quote available because the claim is about an external program's output). Q-493's text agrees with the hedge: "not counting the review agents they started" (`docs/working/questions-archive.md:16580`). To verify: compare one loop's notification with its transcript and its subagents' usage.

**Evidence:** skills/dev-cycle/SKILL.md:886-891, docs/working/questions-archive.md:16580

---

## Claim 12: "An `approve-STEM` entry: `keep` is the go, item `Q-NNN=go`, ... note and item together, so step 9 lands them and step 10 starts the brief in the same iteration"

**Location:** `skills/dev-cycle/SKILL.md:1173-1177`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of steps 7, 9 and 10 and that the gate takes the go, a brief edit and the item together; the start itself is not guaranteed by the go.
**Legibility-target:** for-author

The order holds: step 10 runs "Only after step 9's land is verified" and reads the go from the default branch, where step 9 has just put it; `--cycle-diff --answered Q-130` printed `ok` for an answer, a brief edit and `Applied: Q-130=go` in one change (cases P1, P4 and P6 in the probe output). But the start is conditional: "Fill free slots (`--settings`' `slots` less the loops this session runs)" (`skills/dev-cycle/SKILL.md:1581-1582`). With one slot and a loop running, or constraints not `ok`, a go given in session lands and nothing starts. Precise version: "step 10 can start the brief in the same iteration, once a slot is free".

**Evidence:** skills/dev-cycle/SKILL.md:1173-1177, skills/dev-cycle/SKILL.md:1566, skills/dev-cycle/SKILL.md:1580-1589, /tmp/claude-1000/s/733115392223/scratchpad/r2probe2-out.txt

---

## Claim 13a: "Any other answer, or a note you cannot apply, starts nothing and gets no `Applied:` item, so it is read again each iteration; [a plain [1] or [2] given in session] replaces any answer line the entry holds"

**Location:** `skills/dev-cycle/SKILL.md:1178-1181`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an answer line written in the entry itself (prose or `[1]` with a note, in the live file or the archive) and a prose line in an answers file; does not cover an answers-file line that reads as an option (Claim 13b).
**Legibility-target:** for-author

Step 7 reads the entry's ID "less those on its `Applied:` line" (`skills/dev-cycle/SKILL.md:1123`), so an entry with no item is read again. Run: entry prose then session [1] gave `keep`, then [2] gave `drop`; entry `[1] but use rust` then [2] gave `drop`; an archived prose entry then [1] gave `keep`; answers-file prose then [1] or [2] gave `keep` or `drop`. `--cycle-diff --answered Q-130` printed `ok` each time. Command `bash /tmp/claude-1000/s/733115392223/scratchpad/r2probe2.sh`, cwd a fresh `mktemp -d` clone of HEAD, exit 0, 2026-12-29T00:26:26Z to 00:26:41Z, output `/tmp/claude-1000/s/733115392223/scratchpad/r2probe2-out.txt`: cases P1 to P6 and P12.

**Evidence:** skills/dev-cycle/SKILL.md:1123, skills/dev-cycle/SKILL.md:1173-1181, scripts/build-loop.sh:228-230, /tmp/claude-1000/s/733115392223/scratchpad/r2probe2-out.txt

---

## Claim 13b: "the final message asks for a plain [1] or [2], which, given in session, replaces any answer line the entry holds [as the way out when the unusable answer is a line in an answers file]"

**Location:** `skills/dev-cycle/SKILL.md:1178-1181`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an answers-file line that reads as an option other than the session's; the failure is a loud `skip`, not a wrong start or a silent loss, and it does not affect answers written in the entry.
**Legibility-target:** for-author

The entry's own line is replaced as said, but a line in an answers file stays, and `check_answer` compares the two: `if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]; then echo "skip $a: its entry in $where reads $hit but $src reads $fr"; return; fi` (`scripts/lib/dev-cycle-read.sh:1695`; excerpt ends inside `check_answer()`, which continues to :1702, read). Results after the session's answer landed:

| Answers file line | Session answer | `--check-answer` then prints |
|---|---|---|
| `[1] but use rust` (a note that cannot be applied) | [2] | `skip`: reads drop but the file reads keep |
| `[3]` | [1] | `skip`: reads keep but the file reads done |
| `[3]` | [2] | `skip`: reads drop but the file reads done |
| bare `Q-130:` with `[2]` on the next line | [1] | `skip`: has drop on its next line |

`--cycle-diff` printed `ok` in all four, so the answer lands and only then stops counting. For a [1], step 10 needs `--check-answer` to print `keep`, so it reads `awaiting go: STEM`; for a [2], step 7 never reads `drop`, so the brief stays open and keeps the slot. Both last until the owner edits the answers file. `[3]` is not offered by the entry, but it is exactly the "any other answer" this sentence is about. Precise version: add that an answers-file line reading another option must be changed or removed too. Command `bash /tmp/claude-1000/s/733115392223/scratchpad/r2probe2.sh`, cwd a fresh `mktemp -d` clone of HEAD, exit 0, 2026-12-29T00:26:26Z to 00:26:41Z, output `/tmp/claude-1000/s/733115392223/scratchpad/r2probe2-out.txt`: cases P7, P8, P9 and P11.

**Evidence:** skills/dev-cycle/SKILL.md:1178-1181, scripts/lib/dev-cycle-read.sh:1684-1695, skills/dev-cycle/SKILL.md:1586-1589, /tmp/claude-1000/s/733115392223/scratchpad/r2probe2-out.txt

---

## Claim 14: "An `approve-STEM` entry's `unrecognized` answer gets no item (above)"

**Location:** `skills/dev-cycle/SKILL.md:1196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the approve bullet; the sentence names only `unrecognized`, while the bullet also denies an item to a `done` reading and to a note that cannot be applied.
**Legibility-target:** for-author

The bullet reads "Any other answer, or a note you cannot apply, starts nothing and gets no `Applied:` item" (`skills/dev-cycle/SKILL.md:1178-1179`), which includes `unrecognized`. The general rule before it gives `noted` to `unrecognized` (`skills/dev-cycle/SKILL.md:1195`), so the exception is needed and matches.

**Evidence:** skills/dev-cycle/SKILL.md:1173-1196

---

## Claim 15: "never a merge or `approve-STEM` entry, each found by its heading ... unless WT's questions files hold one with that slug, open or answered"

**Location:** `skills/dev-cycle/SKILL.md:1119, 1272-1273`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the gate takes a new entry headed `Q-130 · approve-2026-10-01-x` with its brief, and that the archive counts as a questions file; does not establish uniqueness beyond the brief-name rule.
**Legibility-target:** for-author

The branch's own test lands such an entry with its brief through `cd_is ok` (`test/scripts/build-loop-orchestrator.bats:1926`), and passed. A brief's file name is one "no brief has used before" (`skills/dev-cycle/SKILL.md:1228`), so the slug names one brief. Command `bash /tmp/claude-1000/s/733115392223/scratchpad/r2probe.sh`, cwd a fresh `mktemp -d` clone of HEAD, script exit 0, 2026-12-29T00:24:54Z to 00:26:07Z, output `/tmp/claude-1000/s/733115392223/scratchpad/r2probe-out.txt` (five of its extra cases failed on setup errors in the probe and were rerun in r2probe2).

**Evidence:** skills/dev-cycle/SKILL.md:1117-1119, skills/dev-cycle/SKILL.md:1271-1273, test/scripts/build-loop-orchestrator.bats:1902-1935, /tmp/claude-1000/s/733115392223/scratchpad/r2probe-out.txt

---

## Claim 16: "quota the loop will spend (it is spent before the entry is filed, so no answer to the entry can stop it; the brief's `approve-STEM` entry asks about it before the loop starts)"

**Location:** `skills/dev-cycle/SKILL.md:1256-1257`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of the two entries; "the entry" here is the merge entry, as the paragraph's opening sets.
**Legibility-target:** for-author

The paragraph is about "the owner's answer to the merge entry" (`skills/dev-cycle/SKILL.md:1251`). The approve entry is filed "in the iteration that writes" the brief (`skills/dev-cycle/SKILL.md:1272`), and step 10 waits for its answer (`skills/dev-cycle/SKILL.md:1586-1589`).

**Evidence:** skills/dev-cycle/SKILL.md:1247-1262, skills/dev-cycle/SKILL.md:1271-1281, skills/dev-cycle/SKILL.md:1586-1589

---

## Claim 17: "with every slot held that way no other work is offered; ... One go covers every run of the brief up to the cap (a send-back, an answered block, a wrong brief rewritten in place)"

**Location:** `skills/dev-cycle/SKILL.md:1277-1281`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 8's queue rule and step 10's re-dispatch rule; two kinds of brief are still offered with a full queue: a failed check's fix brief and a brief written by hand.
**Legibility-target:** for-author

Step 8 takes items only "while the queue is shorter than `--settings`' `slots` line" (`skills/dev-cycle/SKILL.md:1208`), and a waiting brief is counted. Step 10 asks for the go only for "a brief's first run (absent, or DISPATCHED 0)" (`skills/dev-cycle/SKILL.md:1586`), so later runs need none. The cap is `DISPATCH_CAP=4` (`scripts/build-loop.sh:2207`).

**Evidence:** skills/dev-cycle/SKILL.md:1206-1213, skills/dev-cycle/SKILL.md:1271-1281, skills/dev-cycle/SKILL.md:1586-1589, scripts/build-loop.sh:2207

---

## Claim 18: "A merge or `approve-STEM` entry's answer counts only when ... The batch answers only entries of the kind that block listed"

**Location:** `skills/dev-cycle/SKILL.md:1515-1522`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement between step 9's rule and the Final message's blocks; does not establish that a session applies it.
**Legibility-target:** for-author

The Final message offers "several open ones also as one block, and several open `approve-STEM` entries as another" (`skills/dev-cycle/SKILL.md:1663`), so each block holds one kind, which is what the batch rule reads. The label "go" maps to [1] in step 9 (`skills/dev-cycle/SKILL.md:1517`) and is the label step 8 gives the option (`skills/dev-cycle/SKILL.md:1278`).

**Evidence:** skills/dev-cycle/SKILL.md:1512-1527, skills/dev-cycle/SKILL.md:1663-1664, skills/dev-cycle/SKILL.md:1278

---

## Claim 19: "a brief's first run (absent, or DISPATCHED 0) ... absent: `--start BRIEF`; any other: `--prompt BRIEF --steal`"

**Location:** `skills/dev-cycle/SKILL.md:1586-1590`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `--status`, `--start` and `--prompt` do for an absent and a hand-made branch; DISPATCHED is the brief's own `Dispatched:` line, so it also reads 0 after a run whose line was lost or for a loop started by hand.
**Legibility-target:** for-author

`--status`'s header: "DISPATCHED: the brief's \"Dispatched: N\" (0-99), or 0 without one" (`scripts/build-loop.sh:111-112`). Run: absent brief, `--start` printed `ok`, `lock UTC`, `dispatched 1`; `--prompt` refused, "its branch feat/x does not exist; --start creates it". Hand-made branch: `working ... 0`, `--start` refused, "its branch feat/x exists; --prompt re-dispatches it", and `--prompt --steal` printed `ok` and `dispatched 1`. After `--start` with no line written, `--status` still read 0; that brief already holds its go, so the rule is not weakened. Command `bash /tmp/claude-1000/s/733115392223/scratchpad/r2probe2.sh`, cwd a fresh `mktemp -d` clone of HEAD, exit 0, 2026-12-29T00:26:26Z to 00:26:41Z, output `/tmp/claude-1000/s/733115392223/scratchpad/r2probe2-out.txt`: cases D and D2.

**Evidence:** scripts/build-loop.sh:95-112, scripts/build-loop.sh:2255-2298, /tmp/claude-1000/s/733115392223/scratchpad/r2probe2-out.txt

---

## Claim 20: "isolation, `model: opus` whatever this session runs on"

**Location:** `skills/dev-cycle/SKILL.md:1598`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the Agent tool in this session has a `model` parameter that takes `opus`; does not establish which model version that names, or that every Claude Code version has it.
**Legibility-target:** for-author

The Agent tool's schema in this session lists `model` with the values sonnet, opus, haiku and fable (paraphrased — no quote available because the schema belongs to the session, not to a file).

**Evidence:** skills/dev-cycle/SKILL.md:1597-1598

---

## Claim 21: "gets a fix brief now ..., with its `approve-STEM` entry ...; once the owner gives the go it takes the next free slot, ahead of all others"

**Location:** `skills/dev-cycle/SKILL.md:1637-1642`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 10's order, step 9's untested-entries list and the Wait paragraph.
**Legibility-target:** for-author

Step 10 fills slots "first the fix brief that the newest `10.` line ... reading `health check failed at` names" (`skills/dev-cycle/SKILL.md:1582-1583`). Step 9's list ends "or a fix brief's `approve-STEM` entry" (`skills/dev-cycle/SKILL.md:1443`). The Wait paragraph starts the next iteration at once only for a fix brief "that has its go and that step 10 can dispatch" (`skills/dev-cycle/SKILL.md:1675`), so a brief still waiting does not make it spin.

**Evidence:** skills/dev-cycle/SKILL.md:1441-1443, skills/dev-cycle/SKILL.md:1580-1589, skills/dev-cycle/SKILL.md:1637-1642, skills/dev-cycle/SKILL.md:1673-1676

---

## Claim 22: "an `approve-STEM` entry's [1] "go, in session: started" and its [2] "dropped next iteration""

**Location:** `skills/dev-cycle/SKILL.md:1668`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both labels against steps 7, 9 and 10 and the Wait paragraph; the [2] label is right for an entry with no conflicting answers-file line.
**Legibility-target:** for-author

The [2] label holds: step 9 lands it, and step 7 reads it next iteration, which the Wait paragraph schedules ("an `approve-STEM` entry's [2] this iteration landed through `--answered` (step 7 acts on it next)", `skills/dev-cycle/SKILL.md:1683`). The [1] label is fixed text, but a go does not always start a loop: slots may be full (`skills/dev-cycle/SKILL.md:1581-1582`), `--start` may refuse, or `--check-answer` may print `skip` (Claim 13b). In those cases the owner is told "started" when nothing started. With one slot this is ordinary: a go given while another loop runs. Precise version: "started", or "starts when a slot is free", as the `10.` line shows.

**Evidence:** skills/dev-cycle/SKILL.md:1668, skills/dev-cycle/SKILL.md:1580-1589, skills/dev-cycle/SKILL.md:1680-1685

---

## Claim 23: "The Wait paragraph: a dispatch left to retry, or a merge entry's answer or an `approve-STEM` entry's [2] this iteration landed ..., one wakeup in 1200-1800 s; otherwise every thread waits on the user"

**Location:** `skills/dev-cycle/SKILL.md:1681-1686`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a go, a drop and an unanswered entry with no loop running; does not cover answers committed by the owner while the `/loop` is ended, which wait for a restart as before.
**Legibility-target:** for-author

A [1] is acted on in the same iteration, so it needs no wakeup; a [2] is acted on next, and is listed; an unanswered entry falls to "Otherwise every thread waits on the user: end the `/loop`" (`skills/dev-cycle/SKILL.md:1684`). A go held back by a full slot has a loop running, whose end starts the next iteration (`skills/dev-cycle/SKILL.md:1675-1676`).

**Evidence:** skills/dev-cycle/SKILL.md:1673-1686

---

## Claim 24: "the test's title and comments: starts no build loop before the go ...; "the paragraph sits outside the block the brief convention is fingerprinted from""

**Location:** `test/scripts/build-loop-orchestrator.bats:1902-1906`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers eleven of the sixteen single edits tried, both option mappings and the fingerprint; five new phrases are not pinned: the Rules' "no build loop starts without their go", "replaces any answer line the entry holds", the final message's approve block, the [2] wakeup clause and the unrecognized-answer exception.
**Legibility-target:** for-author

The test passes at HEAD, and the whole file passes (80 ok, none failing). Removing each of these made it fail: one entry per brief, the hold sentence, the first-run condition, `model: opus`, both spend phrases, the in-session brainstorm rule, the no-item rule, the slot count, and the reader's `[1]` or `[2]` mapping. Removing any of the five phrases in Scope left it passing; the title names none of them. `migrations.sh fingerprint` gives the same five values at HEAD and on main (`brief e46e5dd05e85ad95`). Command `bash /tmp/claude-1000/s/733115392223/scratchpad/r2probe.sh`, cwd a fresh `mktemp -d` clone of HEAD, script exit 0, 2026-12-29T00:24:54Z to 00:26:07Z, output `/tmp/claude-1000/s/733115392223/scratchpad/r2probe-out.txt` (five of its extra cases failed on setup errors in the probe and were rerun in r2probe2). Fingerprints: Command `bash /tmp/claude-1000/s/733115392223/scratchpad/r2probe2.sh`, cwd a fresh `mktemp -d` clone of HEAD, exit 0, 2026-12-29T00:26:26Z to 00:26:41Z, output `/tmp/claude-1000/s/733115392223/scratchpad/r2probe2-out.txt`.

**Evidence:** test/scripts/build-loop-orchestrator.bats:1902-1935, scripts/lib/migrations.sh:104-107, /tmp/claude-1000/s/733115392223/scratchpad/r2probe-out.txt, /tmp/claude-1000/s/733115392223/scratchpad/r2probe2-out.txt

---

## Claim 25: "Override rows: step 10 reads the go from main twice; a rewrite cannot turn review into self-merge, stays under the cap of 4, and the final message names it; `ask_class` counts `approve-` as real choice; a template edit needs a migration registry line in gate code; commit 391df3ad differs in several places"

**Location:** `docs/reviews/override-log.md:1278-1284`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated reasons of the seven new rows; does not re-open the dispositions.
**Legibility-target:** for-author

"Twice" is the `Applied:` item and `--check-answer` (`skills/dev-cycle/SKILL.md:1586-1588`). A rewrite may "never turn `Policy: review` into `self-merge`" and the "final message name[s] any change to those two", `Paths:` and scope (step 7's rewrite bullet, `skills/dev-cycle/SKILL.md`). The record template is fingerprinted: `roadmap|record)` (`scripts/lib/migrations.sh:95`; excerpt ends inside `conv_source()`, which continues to :110, read), and `scripts/lib/` is gate code.

**Evidence:** skills/dev-cycle/SKILL.md:1586-1588, scripts/lib/migrations.sh:77-110, scripts/questions.sh:946-952

---

## Claim 26: "Differs from the proposal in one place: no "[2] hold" option"

**Location:** commit 391df3ad (message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of differences; already settled as rubric A9 (Won't-Fix), whose stated reason, that the fix commit lists them, is true.
**Legibility-target:** for-author

The option change is real, but the commit also added the `Applied:` condition, the note rule and the wakeup after a [2] (paraphrased — no quote available because the comparison spans the whole diff of two commits). Commit 1a25e7b6 lists them: "in needing the go on the brief's Applied: line, in its rules for a note after [1], in filing hand-written briefs' entries at step 8, in holding fix briefs for the go, and in a wakeup after a [2]".

**Evidence:** commit 391df3ad, commit 1a25e7b6, commit 6d147331

---

## Claim 27: "391df3ad's other claims: the slot setting landed at 71d9cbf3; a [2] drop closes the brief through step 7; a batched answer covers approve entries; the fix brief is newer than the proposal; Q-497 is closed here"

**Location:** commit 391df3ad (message body)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these five statements as of that commit; the batch statement was true of step 9 but not of the final message until 1a25e7b6.
**Legibility-target:** for-author

The proposal is dated 2026-12-16, and "gets a fix brief now" entered the skill in 88904037b on 2026-12-23 (paraphrased — no quote available because the evidence is `git log -S` output). The rest is quoted in Claims 2, 3, 8 and 18.

**Evidence:** skills/dev-cycle/SKILL.md:1177-1178, skills/dev-cycle/SKILL.md:1515-1522, docs/working/watching.md:568-570

---

## Claim 28: "1a25e7b6's claims: an answers-file note is read; an unusable note or other answer leaves the entry to be read again; the go is tied to the first run, so a hand-made branch needs one; own batch block and session labels; a brainstorm in session only"

**Location:** commit 1a25e7b6 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the text makes each change named; does not establish that an entry left to be read again can always be settled in session (Claim 13b).
**Legibility-target:** for-author

The bullet says "text after the option, and lines under it before the next `Q-` line, are a note that changes the brief" (`skills/dev-cycle/SKILL.md:1174-1175`). The other changes are quoted in Claims 5, 13a, 18, 19 and 22.

**Evidence:** skills/dev-cycle/SKILL.md:1173-1181, skills/dev-cycle/SKILL.md:1586-1589, skills/dev-cycle/SKILL.md:1663-1668

---

## Claim 29: "name the approve entry's exception in the Applied: rule. Found by the fix-drift check"

**Location:** commit 2db38759 (message)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The first half is confirmed by the diff; the origin of the finding is what cannot be checked.
**Legibility-target:** for-author

The commit adds one sentence, "An `approve-STEM` entry's `unrecognized` answer gets no item (above)." (`skills/dev-cycle/SKILL.md:1196`). No committed record names the fix-drift run (paraphrased — no quote available because the claim covers absence of a record). To verify: that run's output.

**Evidence:** skills/dev-cycle/SKILL.md:1196

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 13b** (`skills/dev-cycle/SKILL.md:1178-1181`): a session [1] or [2] does not settle an entry whose answers-file line reads another option; `--check-answer` then prints `skip`, and the brief keeps its slot. Say that the file line must be changed or removed too.
- **Claim 22** (`skills/dev-cycle/SKILL.md:1668`): the label "go, in session: started" is also given when no slot was free or the start was refused. Tie it to the `10.` line.
- **Claim 12** (`skills/dev-cycle/SKILL.md:1173-1177`): "step 10 starts the brief in the same iteration" needs "once a slot is free".
- **Claim 26** (commit 391df3ad): "in one place"; settled as rubric A9, and its stated reason holds.

### Unverifiable
- **Claim 11** (`skills/dev-cycle/SKILL.md:886-891`): what a loop's notification counts needs a live notification compared with its transcript.
- **Claim 29** (commit 2db38759): "Found by the fix-drift check" needs that run's output.

## Goal-Alignment Note

The branch does what the owner asked for: the text holds each brief's first loop until a [1] go, logs spend, runs loops on opus and brainstorms only on request, and the gate takes the go, the drop and the entries as the text assumes. The pass 1 fixes hold for answers written in the entry and for prose in an answers file. The fix for rubric A4 ("a session answer replaces the line") does not reach an answers-file line that reads as another option: the entry then stays a named `skip`. That fails safe, since no loop starts without a go, but it can hold the only slot until the owner edits the file. Nothing found contradicts S1 or H1. Not checked: whether a live session follows the text.
