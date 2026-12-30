# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-later-no-stops-build (branch fix/later-no-stops-build)
**Commit:** 28a5b286
**Replication:** k=1 (text-only scope, decision log 100)
**Scope:** `git diff main...HEAD` (4 commits), read with steps 7, 8, 9.3 and 10 of the skill, `check_answer`, the brief and the four-merge report
**Checked:** 2026-12-29
**Total claims checked:** 23
**Summary:** 18 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

**No Incorrect claim.** The first pass's red (R1) is fixed in the text. Of the five loose claims, only Claim 5 leaves the cycle two different next actions. It needs a narrow sequence of events.

**Execution provenance.** All runs used `git archive HEAD` copies; nothing in the repo was edited. `FC2` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-later-no-stops-build/fc2`. Times are UTC, 2026-12-30.

| Run | Command, working directory | Exit, time | Raw output |
|---|---|---|---|
| R1 | `OUT=FC2/ca.out bats test/scripts/zz-probe.bats`, in `FC2/copy` (source `FC2/probe.bats`) | 0, 05:03:16 | `FC2/ca.out`, `FC2/probe.log` |
| R2 | `bats test/scripts/build-loop-orchestrator.bats`, in `FC2/copy` | 0, 05:04:57 | `FC2/orch.out` (82 ok, 0 not ok) |
| R3 | `scripts/hermeticity-lint --root .`, in `FC2/copy` | 0, 05:05:18 | `FC2/lint.out` |
| R4 | `scripts/confine-tests.sh --probe`, in `FC2/copy` | 3, 05:05:18 | `FC2/confine.out` |
| R5 | `python3 -I FC2/../mut2.py FC2/copy2 FC2/old.txt`, in `FC2` (the loop's own script, read first) | 0, 05:06:39 | `FC2/mut.out` |
| R6 | `python3 -I count.py`, in `FC2` (my own matcher) | 0, 05:06:52 | `FC2/count.out` |

I read the first 60 lines of `docs/reviews/hallucination-patterns.md`, each cut at 300 characters. No claim matches a pattern there.

## State walk for the go check (R1; script branches read in full)

| State | `--check-answer` prints | Go check, newest entry | Clear? |
|---|---|---|---|
| Entry [1], nothing against it | `keep` | Run and merge | Yes |
| Entry [1], words that stop under it or in a file | `keep` | No, from the lines read | Yes |
| Entry [1], file [2] | `skip ... reads keep but ... reads drop` | No | Yes |
| Entry [1], file [3] | `skip ... reads done` | No run; merge goes ahead | Yes |
| Entry [2] | `drop` | Closes the brief | Yes, but see Claim 5 |
| Entry [2], malformed file | `skip ... cannot be read` | No, from the entry's own line | Yes (was R1) |
| Entry [1], malformed file | the same `skip` | No run; merge goes ahead | Yes |
| Entry's own answer is words that stop | `unrecognized` | No | Yes |
| Entry open, file words that stop | `unrecognized Q-1 from PATH:LINE` | No | Yes |
| Entry open, no file | `open` | No run; merge goes ahead | Yes |
| Entry open, file [2] or [3] | `drop` / `done ... from PATH:LINE` | As the option | Yes |
| Older [2], newest [1] given later | `drop` / `keep` | The newest [1] stands | Yes |
| [2] or words in session, landed or not | n/a | No | Yes |
| Entry [1], [2] for the same ID in a file older than `Opened:` | `keep` | The text reads it as a no | See Claim 6 |

---

## Claim 1: "**FP-228** ... cause:ordering fix:reorder ref:docs/working/research-2026-12-29-later-no-stops-build.md"

**Location:** `docs/failure-patterns.md:371`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the number, the ref and the symptom against the old text; does not establish that the number stays free until the merge.

The line reads "`cause:ordering fix:reorder ref:docs/working/research-2026-12-29-later-no-stops-build.md`" (`docs/failure-patterns.md:371`). No other local branch's library holds FP-228 (paraphrased — no quote available because it is an absence of grep results).

**Evidence:** `docs/failure-patterns.md:371`

---

## Claim 2: "Words that say stop, in a file or in the entry under a [1], print a bare `keep`; as the entry's own answer they print `unrecognized`."

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what words print by where they stand; does not affect the go check, which reads the lines themselves.

It holds for words beside or under a recorded [1], and for words as the entry's own answer. "In a file" is too wide in two states:
- With the entry still open, the script printed `unrecognized Q-1 from docs/human-author/answers-10-12-26.txt:1` (R1).
- When the words replace the line a go was recorded from, it prints a `skip`: "`but no line of that answers file on the default branch reads that option for $a now`" (`scripts/lib/dev-cycle-read.sh`, the closing-line branch of `check_answer`).

Precise version: "in a file beside a [1] recorded in the entry". The rest of the line (two options name both; an unreadable file names none, even with [2] in the entry) held in R1.

**Evidence:** `FC2/ca.out`, `scripts/lib/dev-cycle-read.sh:1377-1445`

---

## Claim 3: the "What changed" table, ten rows, and the notes under it

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:22-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each row's "Done" cell against the skill, and the growth and not-enforced notes; does not judge the reasons given, and `--prompt` was run only in the first pass.

- **Row 1 (one paragraph, pointers):** the self-merge, review and merge-entry bullets and step 10 all point to it (`skills/dev-cycle/SKILL.md:957`, `:978`, `:1229`, `:1653`).
- **Wider no:** "`[2] or words that say to stop, not to start or not to merge, in any of those lines or in session, landed or not`" (`:930`).
- **Merge entry:** "`after it, or a [2] in session, no merge entry is filed either, and one filed after any other no names that no`" (`:931-932`).
- **Labels:** the order at `:1655-1656` gives one label per state. A `skip` naming a `drop` now fits only `held: STEM (no)`.
- **Slug:** "`N one more than the highest for that brief in either questions file; none for a surprise one of them already asks about`" (`:1340-1341`).
- **Not enforced:** with `drop Q-1` printed, `--merge` still printed `merged docs/working/briefs/2026-10-01-x.md` and exited 0 (R1).
- **Growth:** 149,426 to 151,942 bytes (R6), +2,516, 1.68%.

One imprecision with no effect: "A no in a file prints a `skip` too" (`:29`) is true of a [2], while words print `keep`.

**Evidence:** `skills/dev-cycle/SKILL.md:925-939`, `:956-958`, `:978`, `:1229`, `:1337-1346`, `:1651-1656`, `FC2/ca.out`, `FC2/count.out`

---

## Claim 4: the first case table, 13 rows, all marked "Agree"

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:47-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each row walked through steps 7, 8 and 10; does not establish what a live cycle would do.

The two rows the first pass found loose now follow from the text:
- **Words in a file:** "`A new number, or a no in words, in a file alone does not stop a running loop: the final message says that it runs on`" (`skills/dev-cycle/SKILL.md:1226-1227`).
- **[2] in session, file still [1]:** the message asks "`for any file line that says otherwise to be changed`" (`:933-934`).

The size and `spent:` rows cite faf93c5c, which is a merge of `fix/spend-figures-one-meaning` and an ancestor of main (paraphrased — no quote available because it is a git ancestry check).

**Evidence:** `skills/dev-cycle/SKILL.md:925-939`, `:1206-1228`, `:1331-1343`, `:1651-1656`

---

## Claim 5: approved merges: "Merges: the entry's [1] answers it", and "Held, with its ID left off `Applied:`, and looked at again next iteration"

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:73-74`; `skills/dev-cycle/SKILL.md:931`, `:937-939`, `:1214-1216`, `:1229-1232`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a plain `drop` beside an approved merge entry; does not affect a no in words or a `skip` that names a `drop`, where both rows hold.

The rows are right for every no except a plain `drop`. The text closes a brief on `drop` with no exception: "`drop` closes the brief as step 6's check does ... no later run starts and its branch does not merge" (`:1214-1216`).

- **A no given after the merge entry was filed (row 74):** a plain `drop` closes the brief. It is not "held and looked at again". The steps give one action; the row, and "A no ... is retried next iteration" at `:1230-1231`, leave that case out.
- **A no older than the merge entry (row 73):** two sentences conflict. The route:
  1. The go entry reads [2] beside a malformed answers file, so the check prints a `skip`.
  2. The merge entry is filed and names that no.
  3. The owner answers it [1] and repairs the file.
  4. The check now prints `drop` (R1: "entry [2], malformed file" printed the `skip`, "the same, file repaired" printed `drop Q-1`).

  "An approved merge is held only by a no given after its merge entry was filed" (`:937-938`) says merge. "A `drop` closes the brief" (`:931`) says close.

Precise version: a `drop` closes the brief unless a merge entry filed after that no was answered [1]; row 74 should say that a `drop` closes the brief instead.

**Evidence:** `FC2/ca.out`, `skills/dev-cycle/SKILL.md:925-939`, `:1206-1238`

---

## Claim 6: "read on main each entry's own answer lines and the answers files' lines that name or span its ID ... in a file the script cannot read too"

**Location:** `skills/dev-cycle/SKILL.md:927-929`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which files the go check reads against which ones the answer rule reads; does not establish that any live ID is affected today.

The go check sets no date window. The answer rule has one: files "`added on or after the entry's Opened: date; any other file there is not read`" (`skills/dev-cycle/SKILL.md:1167-1168`). The script gives the reason: "`an old file's Q-NNN may name another question (the ID-collision history)`" (`scripts/lib/dev-cycle-read.sh`, the `check_answer` comment).

With an entry reading [1] and `Q-1: [2]` in a file dated before `Opened:`, the script printed `keep Q-1` (R1), while the go check's words make that line a no. It fails closed, for one brief, and only when an ID was reused. Precise version: "the answers files' lines ... in a file dated on or after its `Opened:`".

**Evidence:** `FC2/ca.out`, `skills/dev-cycle/SKILL.md:1166-1168`, `scripts/lib/dev-cycle-read.sh:1377-1445`

---

## Claim 7: the second case table: "One malformed answers file, every go recorded | Each go question reads `skip` with no "no"", and the other rows

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:65-76`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers all rows but 73 and 74 (Claim 5); the "each" in row 67 carries the verdict.

"Each" is too wide. Only entries opened on or before the file's date read `skip`: "`[[ -n "$d" && "$d" < "$opened" ]] && continue`" (`scripts/lib/dev-cycle-read.sh`, the `ANS_BAD` loop in `check_answer`). An entry reading [1] beside a malformed file dated before its `Opened:` printed `keep Q-1` (R1). The action in the row is right for the entries that do skip.

The other rows follow from the text: 68 and 69 (own lines read), 70 ("one given in session is not written", `skills/dev-cycle/SKILL.md:1222-1223`), 71, 72, 75 and 76.

**Evidence:** `FC2/ca.out`, `skills/dev-cycle/SKILL.md:925-939`

---

## Claim 8: "19 of the new test's 20 assertions and all four reworded quotes fail ... 24 pinned phrases were taken out one at a time ... Each removal failed the tests."

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:80-82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts and the removals; does not establish that wording around each phrase is pinned.

- **On the old skill (R5):** 20 `missing:` lines, 19 from the new test and one from the older test, which stops at its first miss.
- **By text match (R6):** the only new assertion present on main is "no later run starts and its branch does not merge". All four reworded quotes are absent on main and present at HEAD.
- **Removals (R5):** baseline exit 0, 24 phrases removed, none reported `MISSED`.

**Evidence:** `FC2/mut.out`, `FC2/count.out`, `test/scripts/build-loop-orchestrator.bats:1929-1954`

---

## Claim 9: "`scripts/confine-tests.sh --probe` exits 3 ...", and the Invariants section

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:83-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the probe, the lint and the orchestrator suite; does not establish a full `scripts/run-tests.sh` run, which I did not make.

The probe's first line was `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` (R4). The lint said "151 test file(s) checked, no unstubbed network spawns." (R3). The suite holding the test that lands hold, go and drop edits passed, 82 of 82 (R2).

**Evidence:** `FC2/confine.out`, `FC2/lint.out`, `FC2/orch.out`

---

## Claim 10: Prior art and Gotchas (FP-207, FP-216, the `blocked-STEM-N` rule)

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:91-100`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two entries and the quoted slug rule; does not re-check those older fixes.

FP-207's symptom ends "`hiding-every-other-open-question-there-behind-one-alarm-line`" (`docs/failure-patterns.md:350`). FP-216's reads "`so-an-approved-merge-could-land-after-the-owner-took-it-back`" (`:359`). The slug rule is "`N: one more than the highest for that brief in either questions file`" (`skills/dev-cycle/SKILL.md:1142`).

**Evidence:** `docs/failure-patterns.md:350`, `docs/failure-patterns.md:359`, `skills/dev-cycle/SKILL.md:1141-1143`

---

## Claim 11: "For the dev cycle", items 1 to 3

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:102-120`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the text to replace exists, where it breaks, and item 3's premise for `--merge`; does not cover the effect of edits not yet made.

`docs/dev-cycle.md` reads "and `[3] hold` sets it aside for the next work" / "until you answer `[1]`.", broken after "work" as stated. Item 1's new text matches the skill's rule at `:1223-1228`. Item 3's premise held for `--merge` (R1). The first pass ran `--prompt`, and the branch changes no script.

**Evidence:** `docs/dev-cycle.md:40-47`, `FC2/ca.out`

---

## Claim 12: the pointers to the go check, and nothing elsewhere contradicting them

**Location:** `skills/dev-cycle/SKILL.md:926-932`, `:957-958`, `:978`, `:1207`, `:1229`, `:1653-1654`, `:1733`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the direction and target of each pointer and the review bullet's order; excludes the `drop` conflict (Claim 5) and the date window (Claim 6).

- The review bullet now opens "`the go check (above), then --check BRIEF --expect TIP`" (`:978`).
- The merge entry filed for an unmet criterion (`:1052`) has no pointer of its own, but "`before each merge or merge entry`" (`:926-927`) covers it.
- "`only the newest ... gives the go; the go check reads the older ones too`" (`:1206-1207`) settles the first pass's A7.
- Step 8's owner's-go paragraph agrees: "`a later [1], given in session, starts it`" (`:1333`).

**Evidence:** `skills/dev-cycle/SKILL.md:925-1056`, `:1206-1238`, `:1318-1346`, `:1651-1656`, `:1729-1738`

---

## Claim 13: "since `--check-answer` skips until they agree"

**Location:** `skills/dev-cycle/SKILL.md:1223-1226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers an old answer that is an option; for an old no in words the script prints `keep`, and it is the go check, not a `skip`, that holds the brief until the line changes.

Entry [1] with file [2] or [3], and [3] recorded from a file whose line now reads [1], each printed a `skip` naming both (R1).

**Evidence:** `FC2/ca.out`

---

## Claim 14: the rubric for pass 1

**Location:** `docs/reviews/code-review-rubric-2026-12-29-later-no-stops-build.md:1-86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stamp, the fixed rows against HEAD, and the "seven positive claims" count; does not establish the override scan's "303 of 1222 rows" or the fix-commit drift check, which I did not re-run.

- R1, A1, A3 to A7 and C1 to C3 are each present in the text at HEAD (Claims 3, 4 and 12).
- The commits after bd967e03 are 79393d39 and 28a5b286. The second touches only `docs/reviews/` and the research doc, so "one commit" of fixes is right.
- The critics' reports route three and four claims, seven in all.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-29-later-no-stops-build.md:1-59`, `docs/reviews/api-consistency-review-2026-12-29-later-no-stops-build.md:158-161`

---

## Claim 15: override-log row for A2: "filed as a follow-up"

**Location:** `docs/reviews/override-log.md:1302`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the follow-up is on the roadmap at HEAD; does not dispute the deferral.

Nothing is filed yet. The research doc says "`A follow-up to file on the roadmap`" (`docs/working/research-2026-12-29-later-no-stops-build.md:120`), and the rubric says "`Follow-up for the cycle to file`". The roadmap has no such item (paraphrased — no quote available because it is an absence of grep results). Precise version: "written up for the cycle to file".

**Evidence:** `docs/reviews/override-log.md:1302`, `docs/working/research-2026-12-29-later-no-stops-build.md:120`

---

## Claim 16: the messages of 79393d39 and 28a5b286

**Location:** commits `79393d39`, `28a5b286`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts and stated changes; does not cover the confidence lines.

- **"Size: 105 code lines against main":** numstat at 79393d39 gives 46+26 for the skill and 30+3 for the test file, 105.
- **"one red and six ambers fixed, one amber deferred":** the rubric marks R1 and A1, A3, A4, A5, A6 and A7 Fixed, and A2 Acknowledged.
- **"A2 and C4 are in the override log":** both rows are there (`docs/reviews/override-log.md:1302-1303`).
- **"The go check read only the answers files' lines":** this matches the first pass's finding on bd967e03.

**Evidence:** `git diff --numstat main...79393d39`, `docs/reviews/override-log.md:1302-1303`

---

## The brief's 11 acceptance criteria

| # | Met? | Note |
|---|---|---|
| 1 | Yes | Older entries and own lines read; the held branch is named and the answer quoted |
| 2 | Yes | "any other `skip` ... a merge goes ahead" |
| 3 | Yes | Except the `drop` conflict in Claim 5 |
| 4 | Yes | Every run; `answer not read: STEM (WHY)` |
| 5 | Yes | Said for a number and for words |
| 6 | Yes | "A go or a hold given in session is applied as its answer is written" |
| 7 | Yes | Older `drop` or `done` acted on; slug number is its own |
| 8 | Yes, with a stated exception | One required sentence already stood in the old text; its removal fails the test |
| 9 | Yes | All 13 rows agree (Claim 4) |
| 10 | Largely | One paragraph with pointers, +1.7%; whether it could be shorter is a judgment |
| 11 | Half | The two edits are given; the brief still reads `Status: open` at HEAD |

## Submitted Claims

## Claim 17: "step 7's self-merge bullet places the go check before the `--merge` command"

**Submitted by:** security-reviewer
**Location:** `skills/dev-cycle/SKILL.md:956-958`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order in the text; does not establish that `--merge` enforces it (it does not, Claim 3) or that a live cycle follows it.

"`make the go check first (above), which a no fails, then --merge BRIEF --expect TIP`" (`:957-958`).

**Evidence:** `skills/dev-cycle/SKILL.md:956-958`

---

## Claim 18: "step 10's condition applies the go check to every run of a brief that has an `approve-STEM` or `reapprove-` entry, not just the first"

**Submitted by:** security-reviewer
**Location:** `skills/dev-cycle/SKILL.md:1651-1656`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the condition's text; does not establish anything about `--prompt`, or about later runs of a brief with no go entry.

"`and every run of a brief with an approve-STEM or reapprove- entry, starts only when`" ... "`the rest of the go check (step 7), made again now, finds no reason against it`" (`:1651-1654`).

**Evidence:** `skills/dev-cycle/SKILL.md:1651-1656`

---

## Claim 19: "one malformed answers file, with no readable "no", holds no merge under the go check's text"

**Submitted by:** security-reviewer
**Location:** `skills/dev-cycle/SKILL.md:935-936`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text's rule applied to the `skip` I ran, with no no in the entry or in session either; does not cover a real `--merge` with such a file present, or the runs it stops.

An entry [1] beside a malformed file printed `skip Q-1: an answers file on or after its Opened: date cannot be read` (R1), which names no `drop`. The text then says "`no run starts, but a merge goes ahead: one malformed file must not stop every merge`".

**Evidence:** `FC2/ca.out`, `skills/dev-cycle/SKILL.md:929-936`

---

## Claim 20: "the `reapprove-` number now follows the `blocked-STEM-N` / `stopped-STEM-N` rule"

**Submitted by:** api-consistency-reviewer
**Location:** `skills/dev-cycle/SKILL.md:1340-1341`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the numbering rule; the slug's shape still differs (`reapprove-N-STEM`, number before STEM).

"`N one more than the highest for that brief in either questions file`" (`:1340-1341`) against "`N: one more than the highest for that brief in either questions file`" (`:1142`).

**Evidence:** `skills/dev-cycle/SKILL.md:1141-1143`, `:1340-1341`

---

## Claim 21: "the `reapprove-` slug still matches its one script reader, `ask_class` in scripts/questions.sh, whatever N is"

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/questions.sh:965`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `scripts/`, `hooks/` and `devcontainer-config/`; does not cover readers in other repos.

"`elif [[ "$2" == approve-* || "$2" == reapprove-* ]]; then printf 'build go'`" (`scripts/questions.sh:965`). The only other hit is a usage comment at `:56` (paraphrased — no quote available because it is an absence of further grep results).

**Evidence:** `scripts/questions.sh:56`, `scripts/questions.sh:960-967`

---

## Claim 22: "no script parses the `Applied:` vocabulary (`go`, `hold`, `drop`) or the `10.` line's labels, so the label change breaks no script consumer"

**Submitted by:** api-consistency-reviewer
**Location:** `skills/dev-cycle/SKILL.md:1654-1656`, `:1240-1242`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `scripts/`, `hooks/` and `devcontainer-config/`; tests do pin the labels' text, and the health-check wording on the same line was not examined.

A search for `Applied:`, `redispatch`, `awaiting go` and `answer not read` finds no parser. The one hit is an unrelated comment at `scripts/build-loop.sh:611` (paraphrased — no quote available because it is an absence of matching grep results). `--cycle-diff` matches only the line's prefix: "`return l !~ /^(9\. land|10\. dispatch):/`" (`scripts/build-loop.sh:2800`).

**Evidence:** `scripts/build-loop.sh:2792-2800`, `scripts/build-loop.sh:611`

---

## Claim 23: "an approved merge held by a no reuses the existing route: retried next iteration, named in the final message, its ID left off `Applied:`"

**Submitted by:** api-consistency-reviewer
**Location:** `skills/dev-cycle/SKILL.md:1229-1232`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a merge that is held; a plain `drop` closes the brief instead of holding it (Claim 5).

"`A no, MAIN_WT's state, no identity or a moved main is retried next iteration and named in the final message, the ID left off Applied:`" (`:1230-1232`). On main the same sentence lacks only "A no,".

**Evidence:** `skills/dev-cycle/SKILL.md:1229-1232`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 5** (`skills/dev-cycle/SKILL.md:931`, `:937-939`; research doc `:73-74`): a plain `drop` older than an answered merge entry gets two actions, close and merge. Row 74 says "held" where a plain `drop` closes the brief.
- **Claim 6** (`skills/dev-cycle/SKILL.md:927-929`): the go check has no `Opened:` date window, so an old file's line for a reused ID would count as a no.
- **Claim 7** (research doc `:67`): "each go question" should be those opened on or before the malformed file's date.
- **Claim 2** (research doc `:18`): words in a file print `keep` only beside a [1] recorded in the entry.
- **Claim 15** (`docs/reviews/override-log.md:1302`): "filed as a follow-up" should be "written up for the cycle to file".

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check skill's format, returned as your final message, whose header has `**Commit:** <HEAD short SHA>` and `**Replication:** k=1 (text-only scope, decision log 100)`.
- **Answered:** all five listed items and the seven submitted claims, all seven Verified. The state walk found one pair of conflicting actions (Claim 5) and no state without an action.
- **Out of scope:** a full `scripts/run-tests.sh` run; `--prompt` (not re-run, no script changed); how a live cycle behaves; whether the paragraph could be shorter.
- **Escalate:**
  - To security-reviewer: Claim 5, whether an older `drop` or the merge entry's [1] should win. Claim 6, whether the missing date window matters, since it fails closed for one brief.
  - To api-consistency-reviewer: Claim 6, as two rules in step 7 for which answers files are read.
  - To the orchestrator: the brief's status line still reads `open` (criterion 11), and the research doc's "Task status" still says "review next".
- **Decisions I made:**
  - I rated Claim 5 Mostly accurate, not Incorrect: both rows hold for every no but a plain `drop`, and the conflict needs a malformed file repaired between two answers.
  - I reused the loop's `mut2.py` in my own copy after reading it, and cross-checked its counts with my own matcher.
  - Raw outputs stay in my scratch directory, because the shared rules forbid writing in the repo.
  - I propose nothing for the hallucination log: no claim names something that does not exist.
