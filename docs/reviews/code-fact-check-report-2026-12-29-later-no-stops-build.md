# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-later-no-stops-build (branch fix/later-no-stops-build)
**Commit:** efb36bd4
**Replication:** k=1 (text-only scope, decision log 100)
**Scope:** `git diff main...HEAD` (6 commits), read with steps 7, 8, 9.3 and 10 of the skill, `check_answer`, the `--cycle-diff` questions rules, the brief and the four-merge report
**Checked:** 2026-12-29
**Total claims checked:** 22
**Summary:** 18 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

**No Incorrect claim.** The edit that 93f6ef30 relies on is accepted by the gate in every form I ran. Claims 11 and 14 are loose wording in the delivered skill text. Both fail closed, and each has a fix of a few words.

**Execution provenance.** `FC3` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-later-no-stops-build/fc3`. All runs used `git archive HEAD` copies, and the repo is unedited. Times are UTC, 2026-12-30.

| Run | Command, working directory | Exit, time | Raw output |
|---|---|---|---|
| R1 | `OUT=FC3/probe.out bats test/scripts/zz-probe.bats`, in `FC3/copy` (source `FC3/probe.bats`) | 0, 05:19:22 | `FC3/probe.out`, `FC3/probe.log` |
| R2 | `python3 -I count.py`, in `FC3` (my own matcher) | 0, 05:19:22 | `FC3/count.out` |
| R3 | `scripts/confine-tests.sh --probe`, in `FC3/copy` | 3, 05:19:22 | `FC3/confine.out` |
| R4 | `scripts/hermeticity-lint --root .`, in `FC3/copy` | 0, 05:19:45 | `FC3/lint.out` |
| R5 | `bats test/scripts/build-loop-orchestrator.bats`, in `FC3/copy` | 0, 05:20:41 | `FC3/orch.out` (82 ok, 0 not ok) |
| R6 | `python3 -I FC3/../mut3.py FC3/copy2 FC3/old.txt`, in `FC3` (the loop's own script, read first) | 0, 05:22:03 | `FC3/mut.out` |

I read the first 40 lines of `docs/reviews/hallucination-patterns.md`. No claim matches a pattern there.

---

## Claim 1: "**FP-228** ... cause:ordering fix:reorder ref:docs/working/research-2026-12-29-later-no-stops-build.md"

**Location:** `docs/failure-patterns.md:371`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the ref and the symptom against the old text; does not establish that the number stays free until the merge.

The symptom says the answer was read "`after-the-merge-and-before-the-first-run-only`" (`docs/failure-patterns.md:371`). The old skill read an answers file's own lines only "`Until the run a go allows starts`" (`main:skills/dev-cycle/SKILL.md`, `approve-STEM` bullet). The ref file exists (paraphrased — no quote available because this is about file presence).

**Evidence:** `docs/failure-patterns.md:371`

---

## Claim 2: "What exists" and the "What changed" table, except the row in Claim 3

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:12-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each row against the old and new skill text; does not judge the reasons given.

- The new row on session words says the old text "does not write such words down". The old text reads "`(one given in session is not written)`" (`main:skills/dev-cycle/SKILL.md`, `approve-STEM` bullet).
- The reworded `keep` sentence matches rows 21 and 22 of the script's table: "`R1 unrecognized against a recorded H | H ID`" (`scripts/lib/dev-cycle-read.sh`, `check_answer` comment).

**Evidence:** `docs/working/research-2026-12-29-later-no-stops-build.md:12-41`, `scripts/lib/dev-cycle-read.sh:1377-1445`

---

## Claim 3: "A file line last changed before the question was on main is passed over | It is about another question with the same number; the answer check passes over it too"

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:29`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers single `Q-NNN:` lines against an answered entry; does not establish that any live ID is affected (none is, Claim 22).

The script dates a single line by its file and by calendar day, not by the line:

```bash
# scripts/lib/dev-cycle-read.sh, check_answer
if [[ -n "$opened" && "$d" < "$opened" ]]; then
  ...
  [[ "$c" < "$opened" ]] && continue
```
(excerpt ends inside the row loop; enclosing `check_answer()` continues to its end — read)

R1 case I had an entry at [1] and an untouched `Q-130: [2]` in a file older than the entry:
- Whole file older: `keep Q-130`, so the script passes over it.
- Another line of that file edited later: `skip Q-130: ... reads keep but ... reads drop`.

Case J, a file committed on the `Opened:` day but before the entry, prints the same skip. That skip "names a `drop`", so the skill's own definition makes it a no, although the parenthesis at `:928-929` passes the line over. It fails closed, for one brief with a reused ID.

Precise version: "the answer check passes over it too when the whole file is older". The skill text needs no change.

**Evidence:** `FC3/probe.out` (cases I, J), `scripts/lib/dev-cycle-read.sh:1575-1690`

---

## Claim 4: the first case table, 13 rows, all marked "Agree"

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:49-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 13 rows against steps 7, 8 and 10; does not cover words in session followed by a [3], which no row has (Claim 14).

The report's table has the same 13 cases (`docs/working/research-2026-12-29-post-hoc-review-four-merges.md:157-169`). The row most exposed to 93f6ef30, "[2] in session after the build started", agrees with "`stop the loop's task, if this session runs it, as soon as you read the [2]`" (`skills/dev-cycle/SKILL.md:1217`) and "`or last said in session, landed or not`" (`:931`).

**Evidence:** `docs/working/research-2026-12-29-later-no-stops-build.md:49-63`, `skills/dev-cycle/SKILL.md:925-941`, `:1208-1241`, `:1654-1659`

---

## Claim 5: the second case table, 10 rows

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:67-78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the ten rows against the skill; does not establish that a cycle follows the text.

The four rows 93f6ef30 changed all have their sentence in the skill:
- Malformed file: "Each go question the file could answer" matches the script's date window for unreadable files.
- Words in session: "`or words in session that say to stop it`" (`skills/dev-cycle/SKILL.md:1217`) and the quoting clause (`:1225`).
- Approved merge with an older no: "`unless an approved merge answers it (last bullet)`" (`:932-933`).
- Approved merge with a later no: "`a `drop` included`" (`:939`).

**Evidence:** `docs/working/research-2026-12-29-later-no-stops-build.md:67-78`, `skills/dev-cycle/SKILL.md:925-941`

---

## Claim 6: "149,426 to 152,437 bytes, 2.0% more"; "27 of the new test's 28 assertions and all four reworded quotes fail"; "33 pinned phrases were taken out one at a time ... Each removal failed the tests"

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:43,82-84`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts; does not establish that every sentence of the new text is pinned.

- My matcher (R2) printed `bytes 149426 152437 2.02` and `reworded 4 [(False, True), ...]`. It found 28 phrases plus three section names, with 27 of the 28 absent on main.
- The one phrase present on main is "no later run starts and its branch does not merge".
- The loop's script (R6) printed `base 0`, `33`, `all assertions: 28` and `old text missing: 27`, with no `MISSED` line.

**Evidence:** `FC3/count.out`, `FC3/mut.out`

---

## Claim 7: "`scripts/confine-tests.sh --probe` exits 3", and the three Invariants

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:85-91`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the probe, the lint and the edit test; does not cover the literal reading in Claim 11.

- R3 exited 3 and printed "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
- R4 printed "151 test file(s) checked, no unstubbed network spawns".
- R5 passed the test that lands the hold, go and drop edits.
- The rule that a malformed file stops no merge stands at "`one malformed file must not stop every merge`" (`skills/dev-cycle/SKILL.md:937`).

**Evidence:** `FC3/confine.out`, `FC3/lint.out`, `FC3/orch.out`

---

## Claim 8: "For the dev cycle", items 1 to 3

**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md:104-122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text to be replaced and its line break; does not establish that the edits will be made.

The target text is there, broken after "work": "`and `[3] hold` sets it aside for the next work`" / "`until you answer `[1]`.`" (`docs/dev-cycle.md:43-44`). The replacement says the same as "`To change a recorded answer, the owner gives the new one in session`" (`skills/dev-cycle/SKILL.md:1226-1227`).

**Evidence:** `docs/dev-cycle.md:41-47`, `skills/dev-cycle/SKILL.md:1226-1231`

---

## Claim 9: the rubric's new rows A8-A13 and C5-C9, its header and its Confirmed Good rows

**Location:** `docs/reviews/code-review-rubric-2026-12-29-later-no-stops-build.md:1-12,36-41,54-58`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers sources, severities and that each named fix is in 93f6ef30; does not cover the "303 of 1222 rows" scan count, and A11 and A8 keep the residues in Claims 3 and 14.

Each source number matches its pass 2 report (paraphrased — no quote available because it is a match of 11 rows against three reports). All five gaps in C7 are now pinned, for example "`${q}held: STEM$q on a hold, else ${q}awaiting go: STEM$q`" and "`one read from an older entry keeps that entry's ID`" (`test/scripts/build-loop-orchestrator.bats`, the new test).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-29-later-no-stops-build.md:1-101`, `test/scripts/build-loop-orchestrator.bats:1929-1957`

---

## Claim 10: "wherever it is written on main or said in session. Make this check with each iteration's answers (below), before each merge or merge entry, and again before each run (step 10)"

**Location:** `skills/dev-cycle/SKILL.md:925-927`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the pointers from the four places that merge, file or run; does not establish enforcement (no script checks it, rubric A2).

- Self-merge: "`make the go check first (above), which a no fails, then `--merge BRIEF --expect TIP``" (`:959-960`).
- Review: "`the go check (above), then `--check BRIEF --expect TIP``" (`:980`).
- Approved merge: "``keep` makes the go check (above)`" (`:1232`).
- Dispatch: "`the rest of the go check (step 7), made again now`" (`:1656-1657`).

A self-merge branch that falls through to a merge entry has already passed the check in its own bullet.

**Evidence:** `skills/dev-cycle/SKILL.md:925-960`, `:980`, `:1232`, `:1654-1659`

---

## Claim 11: "each with the lines under it before the next `Q-` line ... A **no** is ... a [2] or words that say to stop ... in any of those lines"

**Location:** `skills/dev-cycle/SKILL.md:928-931`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what "the lines under it" takes in for an entry, as against an answers file; does not establish that a cycle would read it literally.

In an answers file, the lines under an answer are the owner's. In an entry, the answer line sits right under `**Needs:**`, so "the lines under it" are the whole entry body. That body is the cycle's own text and names [2]:

```
### Q-554 · approve-2026-12-29-later-no-stops-build
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** ANSWERED
Q-554: [1]
...
**If you say no:** nothing starts. A [2] or a [3] frees the one build slot for other work.
```
(`main:docs/working/questions-archive.md:19897-19903`; the entry continues — not read further)

All 11 answered go entries on main have such a line under their [1] (paraphrased — no quote available because it is a scan over 11 entries). Taken word for word, every go reads as a no, and no self-merge passes, which S1 forbids. The intent is clear, and the `approve-STEM` bullet limits the phrase: "`in an answers file the lines under it before the next `Q-` line`" (`:1210`).

The wording dates from 79393d39. It matters more since 93f6ef30, because the quoted `> ` line now relies on it. Precise version: "each with **the owner's words** under it before the next `Q-` line".

**Evidence:** `skills/dev-cycle/SKILL.md:925-931`, `:1208-1214`

---

## Claim 12: the approved-merge rule: "A `drop` closes the brief (below), unless an approved merge answers it"; "stopped only by a no given after its merge entry was filed, a `drop` included"; the order rule

**Location:** `skills/dev-cycle/SKILL.md:932-941`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers one next action for a no before or after the merge entry, and for an unknown order; does not establish which [1] clears words said about the merge entry itself (escalated below).

- **No older than the merge entry:** it merges. The exception at `:932-933` settles pass 2's conflict.
- **No given later:** nothing merges. A `drop` closes the brief. Any other no is retried.
- **Order unknown:** "`if none does, the no stands and the final message asks`" (`:941`).

One small residue: the merge bullet says "`A no, MAIN_WT's state, no identity or a moved main is retried next iteration`" (`:1233-1234`), and "a no" includes a `drop`. A later `drop` closes the brief, so nothing is left to retry and the outcome is the same. The research doc's row states it exactly.

**Evidence:** `skills/dev-cycle/SKILL.md:932-941`, `:1216-1218`, `:1232-1241`

---

## Claim 13: "words that say to stop are quoted on a `> ` line under the entry's answer line" (does the gate take the edit, and does the answer still read the same?)

**Location:** `skills/dev-cycle/SKILL.md:1224-1226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers adding and removing the quote through `--cycle-diff` and `--check-answer`; does not cover a quote holding an HTML comment opener, and `--land-cycle` was not shown by a run.

| Entry on main (R1) | Quote added: no flag / `--answered` / `--file-answered` | `--check-answer` after | Later [1] in session, quote gone |
|---|---|---|---|
| `questions.md`, `Q-130: [1]` | ok / ok / ok | `keep` | ok with and without `--answered`; `keep` |
| `questions.md`, `[1] (from PATH:1)` | ok / ok / ok | `keep` | needs `--answered` (else refused); `keep` |
| Archive, `Q-130: [1]` | ok / ok / ok | `keep` | ok with and without `--answered`; `keep` |
| Archive, `[1] (from PATH:1)` | ok / ok / ok | `keep` | needs `--answered` (else refused); `keep` |
| Open, closed from a file and quoted in one iteration | refused / refused / ok | `keep` | not run |

- **The refusals agree with step 9.3.** It passes `--answered` for each answer given in session, and `--file-answered` for a close from a file.
- **Why it passes.** The gate compares only headings, `**Needs:**` lines and answer lines: "`if (t ~ /^Q-[0123456789]+:/ || tolower(t) ~ /^\*\*answer(:|ed| \()/)`" (`scripts/build-loop.sh`, `QKEYS_AWK`). A `> ` line is none of these.
- **Awkward quotes.** `> [2] please`, `> Q-130: [2]` and `> Q-130: stop` all still read `keep`.
- **`--land-cycle`.** My fixture had no cycle record, so it refused for that reason. Its header says it applies "`--cycle-diff's rules with these --answered, --file-answered`" (`scripts/build-loop.sh:335`).

The archive rows are the common case: 10 of the 12 go entries on main are in the archive.

**Evidence:** `FC3/probe.out` (cases A-F, H, K), `scripts/build-loop.sh:2628-2760`

---

## Claim 14: "until a later [1] in session takes them out), and the final message asks for a plain [1], [2] or [3]"

**Location:** `skills/dev-cycle/SKILL.md:1225-1226`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what each of the three answers does to quoted words; does not establish how often a [3] follows such words.

A later [1] clears the words, and a [2] closes the brief. A [3] does neither. It replaces the answer line, but the quote stays, because only a [1] takes it out. R1 case G shows the state: `--cycle-diff --answered` prints ok and `--check-answer` prints `done`, with the quote still under it.

- By `:930-931`, the quote is still a no, so a finished branch stays held.
- A [3] normally lets that branch merge: "`On anything else but a `keep` (a `done`, a [3] in session, any other `skip`), no run starts, but a merge goes ahead`" (`:936-937`).
- The final message then asks again for an answer the owner has already given.

It fails closed, and a [1] or [2] clears it. Precise version: "until a later **[1] or [3]** in session takes them out". If holding the merge after a [3] is intended, the text should say so.

A smaller gap: an open entry has no answer line to put the quote under. The gate takes a quote there too (case F, `open`), and no run starts on an open question.

**Evidence:** `FC3/probe.out` (cases F, G), `skills/dev-cycle/SKILL.md:930-937`, `:1218-1226`

---

## Claim 15: "`keep` makes the go check (above), this entry's own lines read for a no too, then runs `--merge BRIEF --expect TIP --approved Q-NNN`"

**Location:** `skills/dev-cycle/SKILL.md:1232`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that a "wait" beside a merge entry's [1] now holds the merge; does not cover the literal reading of "own lines", which has the same looseness as Claim 11.

The script alone would not see such words. Its known limits say a "`same-line prose refusal ("Q-NNN: no, hold it") reads as prose, so a recorded option stands`" (`scripts/lib/dev-cycle-read.sh`, `check_answer` comment). The added clause covers that. The held merge has a next action: "`retried next iteration and named in the final message`" (`skills/dev-cycle/SKILL.md:1234`). If Claim 11 is fixed with "the owner's words", this clause reads correctly beside it.

**Evidence:** `skills/dev-cycle/SKILL.md:1232-1235`, `scripts/lib/dev-cycle-read.sh:1477-1484`

---

## Claim 16: the `10.` labels, step 8's wording and the final message agree with the go check

**Location:** `skills/dev-cycle/SKILL.md:1336-1349,1654-1659,1732-1743`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers one label per state and one message clause per held brief; does not establish that any script reads the labels.

- **Labels are ordered:** "``held: STEM (no)` on a no, `answer not read: STEM (WHY)` on any other `skip`, ... `held: STEM` on a hold, else `awaiting go: STEM``" (`:1658-1659`).
- **The final message has separate clauses:** "`each brief the go check held (step 7), its finished branch named and the answers quoted`" and "`the briefs on hold (a `hold` item)`" (final message).
- **After a loop is stopped by words in session:** the brief reads as working with no live subagent, so it goes to step 10, which prints `held: STEM (no)` until a [1].

**Evidence:** `skills/dev-cycle/SKILL.md:1336-1349`, `:1654-1659`, `:1732-1743`

---

## Claim 17: the new test's title and body, and the older test's four quotes

**Location:** `test/scripts/build-loop-orchestrator.bats:1929-1958`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the file passes at HEAD and that the phrases are in the sections named; does not establish that the cycle behaves as the text says.

R5 ran 82 tests, all ok. R2 found no phrase missing at HEAD.

**Evidence:** `FC3/orch.out`, `FC3/count.out`

---

## Claim 18: message of 93f6ef30: "review pass 2 (A8-A12, C5-C9)"; "Size: 113 code lines against main"; "five of these findings are in the delivered text"

**Location:** commit 93f6ef30
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the message's list and counts; the four behaviours it names are in the diff.

- 113 is right: 50+27 in the skill and 33+3 in the test (paraphrased — no quote available because the figures come from `git diff --numstat`).
- "Five of these findings" holds for the ambers A8-A12, as the rubric says: "`Five of its ambers are in the delivered text`". The message lists ten findings, and C5, C6, C8 and C9 changed the skill too.
- The commit also fixes A13, which the message leaves out and the rubric credits to it.

The rubric carries the exact version, so I suggest no history rewrite.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-29-later-no-stops-build.md:8,41`

---

## Claim 19: message of efb36bd4: "no red, six ambers fixed; a third pass is due"; "the reports of pass 1 are at 28a5b286"

**Location:** commit efb36bd4
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts and where the pass 1 reports are; does not mention its two small research-doc edits, which are accurate.

The six ambers are A8 to A13. At 28a5b286 the rubric and the security report both open with "`Commit: bd967e03`", the commit pass 1 read. The earlier four messages were checked in passes 1 and 2.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-29-later-no-stops-build.md:36-41`

---

## Claim 20: the brief's 11 acceptance criteria are met

**Location:** `docs/working/briefs/2026-12-29-later-no-stops-build.md:23-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers criteria 1-10 and the edit texts of 11; does not cover the brief's status line, which still reads `Status: open` at HEAD and is due only in the change that merges.

| # | Met by |
|---|---|
| 1 | `:930-935`, `:959-960`; the final message's "each brief the go check held" |
| 2 | `:936-937`: any other `skip` lets the merge go ahead and is quoted |
| 3 | `:938-941`, `:1232` |
| 4 | `:1654-1659`, with the label `answer not read` |
| 5 | `:1226-1231` |
| 6 | `:1214-1216`: "A go or a hold given in session is applied as its answer is written" |
| 7 | `:938` for older entries; `:1343-1345` for the number and the unanswered surprise |
| 8 | Claims 6 and 17. The existing sentence cannot fail on the old text; the doc says so and shows it by removal |
| 9 | Claims 4 and 5 |
| 10 | One paragraph and four pointers; 2.0% growth. Whether that is little enough is a judgment |
| 11 | Edit texts: Claim 8. `docs/dev-cycle.md` and the gate scripts are unchanged on the branch |

Line numbers are in `skills/dev-cycle/SKILL.md` (paraphrased — no quote available because the quotes are in the claims above).

**Evidence:** `FC3/count.out`, `FC3/mut.out`, `FC3/orch.out`, `docs/working/briefs/2026-12-29-later-no-stops-build.md:1`

---

## Submitted Claims

## Claim 21: "a quoted line under a go entry's `Q-NNN: [1]` passes `--cycle-diff` without `--answered` and leaves `--check-answer` at `keep` (scripts/build-loop.sh)"

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:2628`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers answered entries in both questions files, recorded in session or from a file; does not cover a close and a quote made in one iteration, which needs `--file-answered`.

R1 cases A to D all printed `ok` with no flag, then `keep Q-130`. The reason is quoted under Claim 13.

**Evidence:** `FC3/probe.out` (cases A-D)

---

## Claim 22: "no answers-file line on main (docs/human-author/answers-*) names or spans the ID of a current go question"

**Submitted by:** security-reviewer
**Location:** `docs/human-author/`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers main at 548ff87b, including loose range shapes; does not cover files added later or uncommitted ones.

R2 found 12 go questions on main (Q-553 to Q-560, Q-563, Q-567, Q-569, Q-570). It printed `highest Q number in any answers file 527 hits []`. True as of 05:19:22 UTC.

**Evidence:** `FC3/count.out`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 11** (`skills/dev-cycle/SKILL.md:928-931`): in an entry, "the lines under it" take in the cycle's own body text, which names [2] in every answered go entry. Say "the owner's words under it".
- **Claim 14** (`skills/dev-cycle/SKILL.md:1225-1226`): a [3] given after quoted words leaves the quote in place, so the merge stays held and the owner is asked again. Say "a later [1] or [3]", or state that the hold is meant.
- **Claim 3** (`docs/working/research-2026-12-29-later-no-stops-build.md:29`): the answer check passes over such a line only when the whole file is older.
- **Claim 18** (commit 93f6ef30): "five of these findings" means the five ambers, and A13 is left out. The rubric has it right, so no rewrite is suggested.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check skill's format, returned as your final message, whose header has `**Commit:** <HEAD short SHA>` and `**Replication:** k=1 (text-only scope, decision log 100)`.
- **Answered:**
  1. What 93f6ef30 added: Claims 3 and 10-15. The gate takes the quote with and without `--answered`, for a go taken from a file and for an archived entry, and the answer still reads `keep`.
  2. Conflicts between steps: no two sentences leave a state with no next action. Claim 14 is the one state where the action repeats a question already answered. Claim 12 names a harmless overlap for a late `drop`.
  3. Tables, counts, rubric rows and both messages: Claims 2-9, 18 and 19.
  4. The 11 criteria: Claim 20.
  5. Both submitted claims: Claims 21 and 22, Verified.
- **Out of scope:** whether the rule should be enforced by a script (rubric A2), whether 2.0% growth is acceptable, the rubric's override-scan count, and the messages of the four earlier commits.
- **Escalate:**
  - To security-reviewer: Claim 14. After "don't merge", should a [3] release the finished branch or keep it held?
  - To api-consistency-reviewer: Claim 11's phrase against `:1210`, which limits it to answers files. Also: words said in session about a merge entry are quoted under the go entry, so does a new [1] on the merge entry take them out?
  - To the orchestrator: the brief still reads `Status: open`; it must read done in the change that merges. Claims 11 and 14 are a few words each in the delivered text. This is the last pass, so decide whether to fix them now or record them.
- **Decisions I made:**
  - Claim 11 is Mostly accurate, not Incorrect, because the intent is plain from the sentence and from `:1210`.
  - I ran the loop's own removal script after reading it, and counted the phrases again with my own matcher.
  - I did not update `docs/reviews/hallucination-patterns.md`: the repo is read-only for me, and there is no Incorrect claim.

---

## Stage 2.5: three claims from this pass's security review

**Repository:** /workspace/.worktrees/wt-2026-12-29-later-no-stops-build, tested as a `git archive efb36bd4` copy
**Scope:** three submitted claims about the scripts at commit efb36bd4, nothing else
**Checked:** 2026-12-30 (UTC)
**Total claims checked:** 3 (claim 1 split into 1a and 1b, so 4 verdicts)
**Summary:** 3 verified, 0 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

The behavior in all three claims is real. The one error is the script name in claim 1: `--check-answer` belongs to `scripts/dev-cycle.sh`, not `scripts/build-loop.sh`.

**Provenance for every verdict below**
- **Command:** `OUT=<S>/probe.out timeout 200 bats test/scripts/zz-probe.bats > <S>/probe.log 2>&1`
- **Working directory:** `<S>/copy`, where `<S>` is `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-later-no-stops-build/fc3b`
- **Exit code and time:** 0, 4 of 4 probes ran, 2026-12-30T05:28:36Z
- **Fixture:** a throwaway repo with Q-130 (a go entry, opened 2026-10-01) and Q-131 (a merge entry, opened 2026-10-02). Both are ANSWERED and recorded `[1]`.
- The probes record output and do not assert, so the evidence is `probe.out`, not the pass count. `docs/reviews/hallucination-patterns.md` had no match for these claims in a keyword search.

---

This check numbered its claims 1a, 1b, 2 and 3; they are 23a, 23b, 24 and 25 here. The wrong script name in 23a came from the wording the claim was sent with, not from the branch.

## Claim 23a: "`scripts/build-loop.sh --check-answer`" (the script named)

**Submitted by:** a critic (not named in the brief)
**Location:** `scripts/build-loop.sh:969`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers only which script accepts the flag; does not bear on the behavior, which is claim 1b.
**Legibility-target:** for-author

`build-loop.sh` has no such mode. It falls to `*) usage "Unknown option: $1" ;;` (`scripts/build-loop.sh:969`). The mode is in the other script: `--check-answer) check_answer "$a" ;;` (`scripts/dev-cycle.sh:261`).

```
$ build-loop.sh --check-answer Q-130
Unknown option: --check-answer (usage: build-loop.sh --settings | ...
rc=1
```

**Evidence:** `scripts/build-loop.sh:969`, `scripts/dev-cycle.sh:261`, `<S>/probe.out`

---

## Claim 23b: "One answers file holding a NUL byte makes `--check-answer` print a `skip` that names no `drop`, for a go entry and for a merge entry each recorded [1]"

**Submitted by:** a critic (not named in the brief)
**Location:** `scripts/lib/dev-cycle-read.sh:1615-1620`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `scripts/dev-cycle.sh --check-answer` when the NUL file was added on or after the entry's Opened: date; does not hold for a file added before that date (both entries then print `keep`), and does not establish what the dev cycle does with the skip.
**Legibility-target:** for-orchestrator-synthesis

The reader refuses the file: `if (index(l, "\0")) { refuse("nul"); return 1 }` (`scripts/lib/dev-cycle-read.sh:307`). `check_answer` then returns before it compares any answer line:

```bash
# scripts/lib/dev-cycle-read.sh:1615-1620
  for row in "${ANS_BAD[@]}"; do
    d="${row%%$'\t'*}"; why="${row#*$'\t'}"  # (trailing comment omitted)
    [[ -n "$opened" ]] || { echo "skip $a: an answers file cannot be read: $why"; return; }
    [[ -n "$d" && "$d" < "$opened" ]] && continue
    echo "skip $a: an answers file on or after its Opened: date cannot be read: $why"; return
  done
```
(excerpt ends :1620; enclosing check_answer() continues — read, except its closing lines)

The word `drop` is missing even when the same file holds a real `[2]` for both entries:

```
== file holds [2] for both, no NUL
skip Q-130: its entry in docs/working/questions.md reads keep but docs/human-author/answers-10-12-26.txt:1 reads drop
skip Q-131: its entry in docs/working/questions.md reads keep but docs/human-author/answers-10-12-26.txt:2 reads drop
== same file plus a NUL byte
skip Q-130: an answers file on or after its Opened: date cannot be read: line 3 of docs/human-author/answers-10-12-26.txt holds a NUL byte, so the file is not read
skip Q-131: an answers file on or after its Opened: date cannot be read: line 3 of docs/human-author/answers-10-12-26.txt holds a NUL byte, so the file is not read
== NUL file added before Opened
keep Q-130
keep Q-131
```

**Evidence:** `scripts/lib/dev-cycle-read.sh:307`, `scripts/lib/dev-cycle-read.sh:1615-1620`, `<S>/probe.out`

---

## Claim 24: "`--cycle-diff` refuses a questions file in which a quoted line under an entry opens an HTML comment and does not close it"

**Submitted by:** a critic (not named in the brief)
**Location:** `scripts/build-loop.sh:3101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an unfenced `> ` line staged in `docs/working/questions.md` whose comment is not closed on that same line (closing it on the next line still refuses); does not establish the result inside a code fence, where the comment check is not reached, or for `--land-cycle`.
**Legibility-target:** for-orchestrator-synthesis

The shared reader refuses the line: `if (opencomment(l)) { refuse("comment"); return 1 }` (`scripts/lib/dev-cycle-read.sh:316`). `--cycle-diff` turns that into a whole-file refusal: `[[ -z "$md" ]] || { echo "refuse $f: --check-answer refuses its $k copy whole ($md)"; return 2; }` (`scripts/build-loop.sh:3101`).

```
== "> stop <!-- note --> do not merge"             ok       rc=0
== "> stop <!-- do not merge"
refuse docs/working/questions.md: --check-answer refuses its index copy whole (odd 8 comment)
rc=2
== same, with "> end -->" on the next line         same refusal, rc=2
```
(the two one-line rows are condensed; full output is in `probe.out`)

**Evidence:** `scripts/lib/dev-cycle-read.sh:316`, `scripts/build-loop.sh:3101`, `<S>/probe.out`

---

## Claim 25: "`--cycle-diff` accepts a `> ` line added under an answered merge entry in docs/working/questions.md, and `--check-answer` still prints `keep` for it"

**Submitted by:** a critic (not named in the brief)
**Location:** `scripts/build-loop.sh:2751`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one plain-prose `> ` line, with no `--answered` flag, checked by `--check-answer` after the branch was fast-forwarded onto main; does not establish the archive file, a quote that opens a comment (claim 2), or what `--merge` does with the entry.
**Legibility-target:** for-orchestrator-synthesis

`--cycle-diff` compares only an entry's heading, Needs and answer lines, and passes an entry where they match: `if (o[id] == nw[id]) continue` (`scripts/build-loop.sh:2751`). `--check-answer` takes its result from an `ID:` line or an answer label: `if (index(line, id ":") == 1) { result = option(substr(line, length(id) + 2)); rec = line; done = 1; next }` (`scripts/lib/dev-cycle-read.sh:1210`). A line starting `> ` is neither.

```
== quote under merge entry: --cycle-diff
ok
rc=0
== quote now on main (1 matching line in main's copy): --check-answer Q-130 Q-131
keep Q-130
keep Q-131
rc=0
```

**Evidence:** `scripts/build-loop.sh:2751`, `scripts/lib/dev-cycle-read.sh:1210`, `<S>/probe.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1a** (`scripts/build-loop.sh:969`): `--check-answer` is a mode of `scripts/dev-cycle.sh`; correct the script name in the finding. The behavior it describes stands (claim 1b).

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
None.

## Goal-Alignment Note
- **Success criterion:** one `## Claim N` section per claim in the skill's format, with a verdict, the verification mode, a Scope line and the command and output that show it, returned as your final message. Keep it short.
- **Answered:** all three claims, each by execution with a control case. Claim 1 is split because its script name is wrong and its behavior is right.
- **Out of scope:** the skill text, the tests, the archive file, `--land-cycle` and `--merge`; none were checked. Nothing in the repo was changed.
- **Escalate:** nothing blocking. If the critic's finding is quoted in the rubric, use `scripts/dev-cycle.sh --check-answer` and add "added on or after the entry's Opened: date".
