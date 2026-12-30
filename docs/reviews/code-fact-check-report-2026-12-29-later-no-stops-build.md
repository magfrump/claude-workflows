# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-later-no-stops-build (branch fix/later-no-stops-build)
**Commit:** bd967e03
**Replication:** k=1 (text-only scope, decision log 100)
**Scope:** `git diff main...HEAD` (4 files, 2 commits), with steps 7, 8, 9.3 and 10 of the skill, `check_answer`, the brief and the four-merge report as context
**Checked:** 2026-12-29
**Total claims checked:** 19
**Summary:** 13 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

**The one that matters (Claim 3):** an entry that already reads [2] prints a `skip` that does NOT name a `drop` when any answers file in its window is malformed. The go check then treats it as "any other `skip`", so "a merge goes ahead".

**Execution provenance.** Runs used copies made with `git archive HEAD`; nothing in the repo was edited. `FC` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-later-no-stops-build/fc`.

| Run | Command, working directory | Exit, time (UTC, 2026-12-30) | Raw output |
|---|---|---|---|
| R1 | `OUT=FC/ca.out bats test/scripts/zz-probe.bats`, in `FC/copy` (source `FC/probe.bats`) | 0, 04:41:54 | `FC/ca.out` |
| R1b | the same, `-f 'k prompt'`, `OUT=FC/ca2.out`, after correcting my fixture's constraints file (in R1 this case refused for that reason) | 0, about 04:46 | `FC/ca2.out` |
| R2 | `python3 mut.py FC/copy2 FC/old.md`, in `FC` | 0, 04:42:05 | `FC/mut.out` |
| R3 | `bats test/scripts/build-loop-orchestrator.bats`, then `scripts/hermeticity-lint --root .`, in `FC/copy3` | 0 and 0, 04:44:04 | `FC/orch.out` (82 ok, 0 not ok), `FC/lint.out` |
| R4 | `scripts/confine-tests.sh --probe`, in the worktree | 3, about 04:41 | not saved to a file; first line quoted in Claim 11 |

`docs/reviews/hallucination-patterns.md` was read (its first 6,000 bytes only). No claim matches a pattern in that part.

### `--check-answer` results (R1)

| State | Prints | Names a `drop`? |
|---|---|---|
| entry [1], file [2] | `skip ... reads keep but F:1 reads drop` | yes |
| entry [2], file [1] | `skip ... reads drop but F:1 reads keep` | yes |
| entry [1] recorded from the file, line now [2] | `skip ... reads keep but F:1 reads drop` | yes |
| the same, line now prose "no, stop this" | `skip ... records "Q-1: [1] (from F:1)", but no line of that answers file ... reads that option` | no; the file's own line catches it |
| the same, line deleted | the same `skip` | no, and there is no "no" to find |
| entry [1], range line [2] | `skip ... reads drop`, for each ID spanned | yes |
| entry [1], refused range "[2] except Q-2" | `skip ... has drop (a range line that ...)` | yes |
| entry [1], near-range `Q-1...2: [2]` | `keep` | no; "name or span" catches the line |
| entry [1], malformed file, with or without a [2] in it or in another file | `skip ... cannot be read` | no; the own-lines rule catches any [2] |
| **entry [2], malformed file** | `skip Q-1: an answers file on or after its Opened: date cannot be read: ...` | **no** |
| **entry [2] recorded from the file, line then deleted or made prose** | `skip ... records "Q-1: [2] (from F:1)", but no line ...` | **no: it says `[2]`, not `drop`** |
| **entry [2], unclosed fence in questions.md** | `skip ... so no entry in ... is read` | **no** |

---

## Claim 1: "**FP-228** ... cause:ordering fix:reorder ref:docs/working/research-2026-12-29-later-no-stops-build.md"

**Location:** `docs/failure-patterns.md:371`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers form, number, vocabulary, the ref and the symptom's description of the old text; does not establish that the number stays free until the merge.

The entry follows the schema at `docs/failure-patterns.md:19`: `- **FP-NNN** YYYY-MM-DD symptom:<keywords> cause:<category> fix:<category> ref:<diagnosis-doc-or-commit>`. The previous entry is FP-227, and no other local branch's library holds FP-228 (paraphrased — no quote available because it is an absence of grep results). Both categories are in the vocabulary tables: "`ordering` | a step ran before the state it depends on, or after the exit that skips it" and "`reorder` | move the step to where its precondition holds".

**Evidence:** `docs/failure-patterns.md:19`, `docs/failure-patterns.md:96`, `docs/failure-patterns.md:371`

---

## Claim 2: "When an entry and a file disagree it prints `skip ... reads X but ... reads Y`, so a `drop` on either side is named in the line." (and `:4`, "it prints `drop` or a `skip` that names both answers")

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers two readable, differing options on an entry and a file; does not establish it for unreadable files, closing lines whose file line changed, or a "no" in words.

It holds for every option-against-option pair I ran. The code is `echo "skip $a: its entry in $where reads $hit but $src reads $fr"` (`scripts/lib/dev-cycle-read.sh`, row 19). It does not hold for row 20, whose line prints the recorded text (`[2]`), or for rows 3-9 and 14-15, which print no option. Line 4 is also too wide, because prose beside a session go prints `keep`, as line 18 itself says. The precise version is: "when both read as an option, the `skip` names both".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1377-1445` (case table), `scripts/lib/dev-cycle-read.sh:1577-1705`, `FC/ca.out`

---

## Claim 3: "A recorded [2] reads as `drop`, or as a `skip` that names a `drop` when a file disagrees"

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:25`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what a recorded [2] prints, and what the go check's text does with it; does not establish how often a brief is still open in this state.

This is the stated reason for dropping the report's words "a [2] given in session **or recorded in an entry**". The three bold rows in the table above contradict it: each is a recorded [2] that prints a `skip` with no `drop` in it.

The effect on the skill: `skills/dev-cycle/SKILL.md:929-930` lists a no as "a `drop`, a `skip` that names a `drop`, a [2] given in session, landed or not, or a line that reads [2]". The lines to be read are "the answers files' own lines", never the entry's own answer line. `:934` then says "On a `done` ... or any other `skip`, no run starts, but a merge goes ahead".

- A cycle that knows the [2] came from the session is covered by "landed or not".
- A later session that sees only the `skip`, or a [2] the owner committed straight into the questions file, is not covered.
- The likeliest path: a [2] lands in iteration N and is acted on in N+1, with a malformed answers file on main by then.

Restoring "or recorded in an entry" (read the entry's own answer line on main too) would close it. That still meets S1, since such a `skip` with no recorded [2] would still let the merge go.

**Evidence:** `FC/ca.out`, `skills/dev-cycle/SKILL.md:925-938`, `scripts/lib/dev-cycle-read.sh:1618-1625`, `docs/working/research-2026-12-29-post-hoc-review-four-merges.md` (F1)

---

## Claim 4: the four "What exists" statements about the old steps 7, 8 and 10

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:14-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the old skill text, which has the same byte count at c0fcfd8e and main; does not establish what past cycles did.

Main's step 10 read "a brief's first run (DISPATCHED 0, absent or not), and any run of a brief with a `reapprove-` entry or a `hold` item, starts only when". Main's go bullet read "Until the run a go allows starts, read an answers file's own lines for the ID each time too". The old self-merge bullet went straight to `--merge BRIEF --expect TIP`, with "Then answers" further down. The old slug rule was "(N the brief's DISPATCHED)".

**Evidence:** `git show main:skills/dev-cycle/SKILL.md` lines 1190-1206 and 1632-1636; the diff's removed lines

---

## Claim 5: "On a `drop` or a [2] in session, no merge entry is filed either"

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:26`; `skills/dev-cycle/SKILL.md:931-932`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the text's order lets the rule act in time; does not establish what a cycle that read the whole step first would do.

The rule is stated, but the check's timing list leaves this moment out: "Make this check with each iteration's answers (below), before each merge, and again before each run". The "ready, review" bullet files the merge entry, stands before "Then answers", and has no pointer to the go check. Read in order, a review brief's entry is filed before its `drop` is seen, which is the ordering fault this branch fixes for merges. The precise version adds "before each merge **or merge entry**".

**Evidence:** `skills/dev-cycle/SKILL.md:925-932`, `skills/dev-cycle/SKILL.md:978-994`, `skills/dev-cycle/SKILL.md:1153`

---

## Claim 6: "A hold is only ever recorded for a brief that has such an entry"

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:28`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every place the skill writes a `hold` item; does not cover one typed by hand.

The only writer is the `approve-STEM` bullet: "`done` is **[3] hold**, item `Q-NNN=hold`". A merge entry's `done` re-dispatches instead. Dropping the `hold` item from step 10's condition therefore loses nothing.

**Evidence:** `skills/dev-cycle/SKILL.md:1215`, `skills/dev-cycle/SKILL.md:1228-1232`

---

## Claim 7: "`--merge` and `--prompt` still accept a brief whose go was taken back, as long as it reads `Status: open`."

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers one self-merge brief with `Applied: Q-1=go` and its go entry reading [2]; does not establish `--start`, or `--merge --approved`.

With `--check-answer` printing `drop Q-1`, `--merge` printed `merged docs/working/briefs/2026-10-01-x.md ...` and exited 0. In a second fixture with the same answer, `--prompt --steal` printed `ok ...` and `dispatched 2`.

**Evidence:** `FC/ca.out` (last block), `FC/ca2.out`

---

## Claim 8: "The skill goes from 149,426 to 151,581 bytes, 1.4% more."

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:39`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the byte counts; does not judge whether that is as little as the points allow.

`wc -c` gives 149426 for main and c0fcfd8e, and 151581 for HEAD: +2,155 bytes, 1.44% (paraphrased — no quote available because the claim is about file size).

**Evidence:** `skills/dev-cycle/SKILL.md`

---

## Claim 9: the case table and the extra cases ("Next action now", "Agree")

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:45-70`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers all 13 rows and 6 extra rows walked through the text; does not establish what a live cycle would do.

Seventeen of the 19 rows follow from the text. Two are looser than the table says:

- **"Go, then a 'no' in words in a file"** (`:51`) ends "A running loop goes on, and the final message says so". The skill says that only for a number: "A new number in a file alone does not stop a running loop: the final message says that it runs on" (`skills/dev-cycle/SKILL.md:1224-1226`). For words, the go check says only that no run starts and nothing merges, and that the line is quoted.
- **"[2] in session ... If a file still says [1] ... it stays held until that line changes"** (`:53`). The next iteration's `skip` names a `drop`, so the go check has the final message "ask for the answer in session" (`:933`), which the owner already gave. The later rule asks for "the same option in both places" (`:1224`). The needed action is only the file line, and the text gives two different asks.

Consistent with the brief, but worth knowing: if the owner says no after the merge entry is filed and then answers it [1], the text still holds the merge. "Held only by a no given after its merge entry was filed" compares the no with the filing, not with the [1]. Criterion 3 is worded the same way.

**Evidence:** `skills/dev-cycle/SKILL.md:925-938`, `skills/dev-cycle/SKILL.md:1205-1235`, `skills/dev-cycle/SKILL.md:1650-1655`

---

## Claim 10: "16 of the new test's 17 assertions and both reworded quotes fail [on the old text] ... 19 pinned phrases were taken out one at a time ... Each removal failed the tests."

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:75-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 17 assertions and the 2 reworded quotes; does not establish that the wording around each phrase is pinned (only the quoted text is).

I matched each phrase against main's skill text: 16 of 17 and both quotes are missing, and "no later run starts and its branch does not merge" is present. That part is a text match, not a bats run on the old skill. I then removed each of the 19 from a copy and ran the two tests: all 19 failed, and the baseline passed. The whole file passes at HEAD (82 ok).

**Evidence:** `FC/mut.out`, `FC/orch.out`, `test/scripts/build-loop-orchestrator.bats:1929-1952`

---

## Claim 11: "`scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.""

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the exit code, the first line and a clean lint; does not establish a full `scripts/run-tests.sh` run, which I did not make.

The probe exited 3 and its first line was `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` The lint exited 0: "151 test file(s) checked, no unstubbed network spawns."

**Evidence:** R4 above, `FC/lint.out`

---

## Claim 12: the two edits to `docs/dev-cycle.md`, and "the text of edit 1 is broken over two lines, after "work""

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:98-112`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the quoted text exists once and where it breaks; does not cover the edits' effect, since they are not made.

`docs/dev-cycle.md:43-44` reads "and `[3] hold` sets it aside for the next work" / "until you answer `[1]`. The queue counts open briefs ...". Edit 2 fits right after it. The file is unchanged on this branch, as the brief requires.

**Evidence:** `docs/dev-cycle.md:40-47`

---

## Claim 13: "**below**", "**above**" and "(step 7)" pointers, and "A `drop` closes the brief (below)"

**Location:** `skills/dev-cycle/SKILL.md:926`, `:931`, `:957`, `:1228`, `:1653`, `:1732`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each new pointer resolves in the right direction; does not establish that every place needing a pointer has one (Claim 5).

"(below)" at `:926` reaches "Then answers", and at `:931` it reaches "`drop` closes the brief as step 6's check does" in the `approve-STEM` bullet. "(above)" at `:957` and `:1228` reaches **The go check**, and "(step 7)" in step 10 and the final message does too.

**Evidence:** `skills/dev-cycle/SKILL.md:925-938`, `skills/dev-cycle/SKILL.md:1212-1214`

---

## Claim 14: "of a brief's several, only the newest, a `reapprove-` one included"

**Location:** `skills/dev-cycle/SKILL.md:1205`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers this older sentence against the new rule; does not claim it leads to a wrong action when both are read.

The sentence was left as it was, while the go check says to run `--check-answer` "on every such entry of the brief, older ones too" and that an older no counts as the newest's. "Then answers" also names one `approve-STEM` entry per brief. A reader of the bullet alone would skip the older entries. The precise version is: "only the newest gives the go; the older ones are read by the go check". In the same bullet, "A later [1] is the go." (`:1217-1218`) lacks the "in session" that step 8 now has, though the lines after it supply it.

**Evidence:** `skills/dev-cycle/SKILL.md:927`, `skills/dev-cycle/SKILL.md:1155`, `skills/dev-cycle/SKILL.md:1205-1227`

---

## Claim 15: "since `--check-answer` prints a bare `keep` whatever they add"

**Location:** `skills/dev-cycle/SKILL.md:1209-1210`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers text after or under a [1] line, and prose beside a go given in session; does not cover prose that replaces the line a go was recorded from (a `skip`), or an option on the next line after a bare `Q-NNN:` (a `skip`).

`Q-1: [1]` with "do not start it" under it, `Q-1: [1] but do not start it`, and `Q-1: no, stop` beside a session go each printed `keep Q-1`.

**Evidence:** `FC/ca.out`

---

## Claim 16: "on any answers-file line that still says the old one, since `--check-answer` skips until they agree"

**Location:** `skills/dev-cycle/SKILL.md:1221-1224`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers [1], [2] and [3] in an entry against another option in a file; does not cover an old answer written as prose, which does not skip.

All five entry/file pairs I ran (1/2, 2/1, 1/3, 3/1 and 3/2) printed a `skip` naming both.

**Evidence:** `FC/ca.out`

---

## Claim 17: "the `10.` line reads `awaiting go: STEM`, `held: STEM` (a hold or a no) or, on a `skip`, `answer not read: STEM (WHY)`"

**Location:** `skills/dev-cycle/SKILL.md:1653-1655`; `docs/working/research-2026-12-29-later-no-stops-build.md:29`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether each state gets one label; does not affect whether a run starts (none does in any of these states).

A `skip` that names a `drop` is a no by the go check's definition, so it fits both `held:` and `answer not read:`. It is the commonest state here (a [2] written in a file after a go). The precise version would be "on any other `skip`". No script reads these labels (paraphrased — no quote available because it is an absence of matching grep results).

**Evidence:** `skills/dev-cycle/SKILL.md:929-930`, `skills/dev-cycle/SKILL.md:1650-1655`

---

## Claim 18: commit 028970ee's message ("Each new assertion but one failed on the old text ... no script enforces it")

**Location:** commit `028970ee`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the assertions at HEAD, and the one worded differently in that commit; does not cover its confidence line.

R2 covers the assertions as they stand at HEAD. The one that differed, "An older entry's answer counts as the newest's, unless the owner gave the newest a [1] after it", is absent from main's text too. "No script enforces it" is Claim 7.

**Evidence:** `FC/mut.out`; `git show 028970ee:test/scripts/build-loop-orchestrator.bats`

---

## Claim 19: commit bd967e03's message ("As first written, "an older entry's answer counts as the newest's" let an old go stand in for the unanswered second ask.")

**Location:** commit `bd967e03`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted wording and the fix; does not cover other readings of the older-entry rule.

028970ee's skill read "- An older entry's answer counts as the newest's, unless the owner gave the newest a [1] after it." HEAD reads "An older entry's no, `done` or `skip` (never its go) counts as the newest's".

**Evidence:** `git show 028970ee:skills/dev-cycle/SKILL.md` line 936; `skills/dev-cycle/SKILL.md:936`

---

## The brief's 11 acceptance criteria

| # | Met by the text? | Note |
|---|---|---|
| 1 | Yes, as worded | The goal behind it has the gap in Claim 3: a recorded [2] behind a `skip` that names no `drop` |
| 2 | Yes | "any other `skip` ... a merge goes ahead" |
| 3 | Yes | |
| 4 | Yes | The label overlaps for one state (Claim 17) |
| 5 | Yes | "It runs on" is said for a number, not for a no in words (Claim 9) |
| 6 | Yes | "A go or a hold given in session is applied as its answer is written" |
| 7 | Yes | An older sentence still says "only the newest" (Claim 14) |
| 8 | Yes, with a stated exception | One required sentence already stood in the old text, so it cannot fail there; the research doc says so and shows its removal fails |
| 9 | Yes, two rows loose | Claim 9 |
| 10 | Largely | One paragraph with pointers; +1.4%. Whether it could be shorter is a judgment |
| 11 | Half | The two edits are given. The brief still reads `Status: open` at HEAD, and must be changed to done in the change that merges |

## Claims Requiring Attention

### Incorrect
- **Claim 3** (`docs/working/research-2026-12-29-later-no-stops-build.md:25`; effect at `skills/dev-cycle/SKILL.md:929-934`): a recorded [2] can print a `skip` with no `drop` in it, and the go check then lets the merge go ahead. Correct the row, and add "or recorded in an entry" to the definition of a no.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-29-later-no-stops-build.md:18`, `:4`): true only when both sides read as an option.
- **Claim 5** (`skills/dev-cycle/SKILL.md:926`): the check's timing leaves out "before filing a merge entry", which the review bullet does before answers are read.
- **Claim 9** (`docs/working/research-2026-12-29-later-no-stops-build.md:51`, `:53`): two rows say more than the skill does.
- **Claim 14** (`skills/dev-cycle/SKILL.md:1205`): "only the newest" stands beside a rule that reads the older ones.
- **Claim 17** (`skills/dev-cycle/SKILL.md:1654`): a `skip` that names a `drop` fits two labels.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check skill's format, returned as your final message, whose header has `**Commit:** <HEAD short SHA>` and `**Replication:** k=1 (text-only scope, decision log 100)`.
- **Answered:** all six listed items. (1) `check_answer` cases run in scratch repos: a `skip` does not always name a `drop` when a side reads [2]. (2) Both case tables walked. (3) All 11 criteria. (4) The quoted sentences and pointers. (5) The research doc's counts, bytes, old-text statements, edits and script claims. (6) FP-228 and both commit messages.
- **Out of scope:** the gate scripts' own behavior beyond Claim 7; a full `scripts/run-tests.sh` run; how a live cycle would act on the text; whether the paragraph is well placed or could be shorter.
- **Escalate:**
  - To security-reviewer: Claim 3, whether a recorded [2] hidden by an unreadable answers file is worth closing here, given S1.
  - To api-consistency-reviewer: Claim 17 (overlapping `10.` labels) and Claim 14 ("only the newest" against "older ones too").
  - To the orchestrator: Claim 5 (order of filing a merge entry), and criterion 11's status line, still `open` at HEAD.
- **Decisions I made:**
  - I rated Claim 3 Incorrect, not Mostly accurate, because it is the stated reason for leaving out words that would have covered the gap.
  - Claims 5, 14 and 17 are readings of instructions, not of code, so they carry Medium or static-only support.
  - Raw outputs are in my scratch directory, not `docs/reviews/execution-logs/`, because the shared rules forbid writing in the repo.
  - I added nothing to the hallucination log: no claim names something that does not exist.
