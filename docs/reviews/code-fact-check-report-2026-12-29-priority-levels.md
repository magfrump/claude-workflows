# Code Fact-Check Report

**Commit:** b83da449
**Replication:** k=1 (loop pass, decision 031)
**Repository:** /workspace/.worktrees/wt-2026-12-29-priority-levels
**Scope:** `69b09af0..b83da449` on feat/priority-levels, docs/reviews/ left out but for the rubric's Fixed cells and the six new override-log rows
**Checked:** 2026-12-29
**Total claims checked:** 19
**Summary:** 11 verified, 6 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Two split claims (3a/3b, 5a/5b) count as two each. Runs, all in a clone of b83da449 at `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/c1` (that is the cwd), awk being mawk. The logs stay in the session scratchpad, since this pass may write no other repo file.

- **E1:** `timeout 300 bats --tap test/scripts/zz-probe.bats` (this pass's own probe), 2026-12-30T06:36:11Z, exit 0: `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe.txt`. Its "dispatch" case lost its loop counter to a fixture after two runs; E2 repeats it properly, and only its `--prompt` and fenced lines are used here.
- **E2:** `timeout 300 bats --tap test/scripts/zz-probe2.bats`, 2026-12-30T06:37:07Z, exit 0: `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe2.txt`.
- **E3:** `timeout 580 bats --jobs 8 test/scripts/priority-levels.bats test/scripts/build-loop-orchestrator.bats test/scripts/dev-cycle.bats`, 2026-12-30T06:37:11Z to 06:37:53Z, exit 0, 206 of 206: `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/suite.txt`.
- **E4:** `timeout 60 bats --tap test/scripts/zz-probe3.bats`, ended 2026-12-30T06:38:21Z, exit 0: `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe3.txt`.

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and neither Incorrect verdict is a fabricated symbol, so that log needs no new line.

---

## Claim 1: Rubric Fixed cells: R1 "any other brief spelling is malformed"; C2 struck or commented-out lines; C3 "Fixed where it names a brief"

**Location:** `docs/reviews/code-review-rubric-2026-12-29-priority-levels.md:16`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three cells that describe what LEVELS_AWK refuses; does not reopen R1 itself, whose dispatch half holds (Claim 9).
**Legibility-target:** for-author

Same fault as Claim 11, which quotes the code. `(briefs/2026-10-01-y.md)` and `Brief 2026-10-01-y.md` under `## 3, later` print `unlisted`, not `skip` (E1, case "forms"). For C2, a title that opens with `~~` or `<!--` is refused, but `- <del>Delta</del>: d.` and `- **Delta**: ~~d.~~` are ordinary items. For C3, `* **D**: d. Brief: PATH` above the first heading is still passed over. The effect is bounded: `--start` refuses every `unlisted` brief whose `Applied:` line holds no go.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1162-1177`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe.txt`

---

## Claim 2: Rubric Fixed cells: R1 (dispatch, path kept), R2, R3, A1-A9, C1, C4

**Location:** `docs/reviews/code-review-rubric-2026-12-29-priority-levels.md:16-45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each cell says was done; does not establish that A1 holds over two landings (Claim 16) or that C1's rider edit lands as spelled (Claim 14).
**Legibility-target:** for-author

R1: `[[ "$lv" == unlisted\ * ]] && ! git cat-file blob "$MAIN_SHA:$a" | awk ...` (`scripts/build-loop.sh:2285`) refuses, run in E2. R3: `if (k == "" || t ~ /^(~~|<!--)/) bad(...)` (`scripts/lib/dev-cycle-read.sh`, LEVELS_AWK). A1: refused with and without `--sorted 1:Alpha` (E1, "header"). A2: the END rule no longer reads `said`, and `--sorted Zeta`, `4:Zeta`, `new:Zeta` exit 1 (E3). A6: `go BRIEF N`, `no BRIEF LEVEL` and full paths printed (E1). A7: `priorities.md` is in the `--check` header, the loop prompt, the `--check-write` header and the skill's own-files list; `--land-cycle`'s header names --sorted. R2, A3, A4, A5, A8, C1 are skill text, present as the cells say (paraphrased — no quote available because the text spans steps 7, 8, 10 and the final message; Claim 13 quotes the parts that matter).

**Evidence:** `scripts/build-loop.sh:2281-2285`, `scripts/build-loop.sh:3064-3077`, `skills/dev-cycle/SKILL.md:935-940`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe.txt`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe2.txt`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/suite.txt`

---

## Claim 3a: The six new rows (C5 to C10 of the rubric)

**Location:** `docs/reviews/override-log.md:1307-1312`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers sources, locations and stated facts of the rows except C10's figure (Claim 3b); does not judge the deferrals.
**Legibility-target:** for-author

Each row's source number matches its critic report's heading (architecture 5 to 8, tech debt 2, 6 and 7, performance 2). C5: the roadmap item is at `docs/roadmap.md:42` and the research doc names it for the cycle (`:255`). C6: "A conflict: `git -C WT merge --abort`, then a stop." (skill, step 9). C7: `case "$w" in bad... odd\ *|unbalanced\ *)` (`scripts/build-loop.sh:3087-3090`) takes every failure word the two awk programs print, and a raw code does show: `(odd 9 comment)` (E2). C8: all 109 listed titles occur in the roadmap (E2, case "firstlist"), and the skill says the title "stays the roadmap's while it is listed" (`skills/dev-cycle/SKILL.md:864`).

**Evidence:** `docs/roadmap.md:42`, `scripts/build-loop.sh:3083-3091`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe2.txt`

---

## Claim 3b: "About 29 ms per brief, and a call names one to a few."

**Location:** `docs/reviews/override-log.md:1312`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the order of magnitude on the 109-item list; timing depends on machine load.
**Legibility-target:** for-author

One brief took 37 ms and 21 briefs took 280 ms, so about 12 ms for each further brief here (E4). The row repeats the performance report's own measurement ("Each extra brief costs about 29 ms", `docs/reviews/performance-review-2026-12-29-priority-levels.md:68`). The conclusion holds either way.

**Evidence:** `docs/reviews/performance-review-2026-12-29-priority-levels.md:68`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe3.txt`

---

## Claim 4: The three changed lines: d6.sh's list, the printed words, `--sorted LEVEL:TITLE`

**Location:** `docs/working/plan-2026-12-29-priority-levels.md:23-37`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three changed lines; does not cover the unchanged rows.
**Legibility-target:** for-author

`for f in build-loop.sh dev-cycle.sh questions.sh lib/dev-cycle-read.sh lib/rubric-check.sh; do` is the one list, and "lib/migrations.sh is left out: both scripts check it themselves before use" is the other route (both `scripts/d6.sh:46-51`). The words and the level rule are exercised by the suite: `--sorted 3:Zeta` does not clear a move to 1 (E3).

**Evidence:** `scripts/d6.sh:46-51`, `test/scripts/priority-levels.bats:86-93`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/suite.txt`

---

## Claim 5a: Lines on open briefs, the new-lib choice, the three inferences, the session route, the start refusal and the half-built roadmap item

**Location:** `docs/working/research-2026-12-29-priority-levels.md:16`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed lines 16, 34, 71, 72, 103 and 255; whether the three inferred items are really finished was not checked again beyond pass 1's finding.
**Legibility-target:** for-author

On main and on the merge base only this brief reads `Status: open`, no `approve-` heading stands in questions.md, and the later-no brief reads `Status: done` (paraphrased — no quote available because the claim is about absence, from `git grep` on both commits). `--start` and `--prompt` refuse a brief under 3 and an unlisted one with no go, and `--start` refuses under a malformed list (E1, E3).

**Evidence:** `scripts/build-loop.sh:2281-2285`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe.txt`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/suite.txt`

---

## Claim 5b: "each new rule keys on the file. Only the usage lines change, and a build branch that would create the file is refused. [observed]"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:20`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what changes in a repo with no list; the rules on questions and starts do stay as they were.
**Legibility-target:** for-author

The refusal is right (`deny ... A docs/working/priorities.md: one of the dev cycle's own files`, E2). But "only the usage lines" is short by one since this commit: in a repo with no list, `--start` prints a loop prompt that now says "Never write the questions files, docs/working/watching.md, docs/working/priorities.md, the roadmap" (`scripts/build-loop.sh:2519`; printed in E1, case "nolist prompt"). `--check-write` and `--check-fix` also answer for the new path without the file. Precise version: "Only the usage lines, the loop prompt's list of files and the answers about that path change".

**Evidence:** `scripts/build-loop.sh:2519`, `scripts/lib/dev-cycle-read.sh:256-258`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe.txt`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe2.txt`

---

## Claim 6: "**Dropped** is a no. Add the reason at the end of the line if you like."

**Location:** `docs/working/research-2026-12-29-priority-levels.md:119`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the how-to text the owner will read in the list; the line is older than this range and is checked because the range tightened the reader it describes.
**Legibility-target:** for-author

True for a line with no brief. For one with a brief, a reason after the path makes the whole list malformed and stops every start: `line 12 names a brief other than as "Brief: docs/working/briefs/YYYY-MM-DD-NAME.md" at its end, so nothing in it is a go` (E2, case "reason after brief"). Add "before its `Brief:` part".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1162-1165`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe2.txt`

---

## Claim 7: "(Where the repo has a priority list ... there is no question: a line under `## 1, build` that ends with ` Brief: ` and the brief's path is the go.)"

**Location:** `guides/parallel-sessions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a hand-written brief with no question of its own; does not cover one that already had a question, which still waits for that answer.
**Legibility-target:** for-author

The reader takes `/ Brief: *`?docs\/working\/briefs\/(closed\/)?[0-9a-z-]+\.md`?\.?$/` (`scripts/lib/dev-cycle-read.sh`, LEVELS_AWK), and `--start` starts a listed brief with no `Applied:` line (last two lines of the start test, E3).

**Evidence:** `test/scripts/priority-levels.bats:111-112`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/suite.txt`

---

## Claim 8: The --cycle-diff header's paragraph on docs/working/priorities.md, every clause

**Location:** `scripts/build-loop.sh:285-295`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one diff between BASE and the index. Does not establish a hold over two landings: a level 3 line with a brief may be deleted in one and its brief put on a level 1 line in the next (E1). Also not stated there: a text change under 2, 3 or Dropped is free, and `1: Beta` (a blank after the colon) is a usage error, not a match.
**Legibility-target:** for-author

Clause by clause against LEVELS_DIFF_AWK (`scripts/build-loop.sh:3064-3077`) and E1 or E3:

- only where BASE has it, unless --sorted names it there: `($1, $2) in said || $1 == "new" { next }`, then the "is new under" and "moved from" rules.
- TITLE as levelkey, repeatable, unused ignored: `--sorted "1:BETA. "` works; a repeat and `3:nope` change nothing.
- under 1 the text stays: `$1 == "1" && was != "" && ox[$2] != $4`, tested before `said`, so --sorted does not lift it.
- the order, unless --sorted names it: swapping two lines passes with either one named.
- a brief added only if BASE has it on no other line: `$1 == "1" && ($3 in on) && on[$3] != $2`, also before `said`.
- outside New no brief changed or taken off: `$1 != "new" && was != "" && ob[$2] != "-" && ob[$2] != $3`; no briefless line deleted: `!(k in here) && ol[k] != "new" && ob[k] == "-"`.
- deleting the file, or a bad copy, refuses: `levels_kept`'s first test and its `bad` case (excerpt ends :3090; levels_kept continues to :3096 — read).

**Evidence:** `scripts/build-loop.sh:3064-3096`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe.txt`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/suite.txt`

---

## Claim 9: --start header: "the brief under its level 1, or unlisted with a Q-NNN=go on its Applied: line (both checked for --prompt too)"; comment: "From before the list: its go is the answered question its Applied: line holds."

**Location:** `scripts/build-loop.sh:667-669`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the presence of a go item on an `Applied:` line. Does not establish that it is the latest word: `Q-7=go, Q-8=hold` and `Q-7=go, Q-8=drop` also pass, and so does an `Applied:` line inside a code fence; the skill's step 10 judges those.
**Legibility-target:** for-author

The test is `/^Applied:.* Q-[0-9]+=go(,|[ \t\r]*$)/` (`scripts/build-loop.sh:2285`). Of the 165 `Applied:` lines in docs/working/briefs/, 12 hold `=go` and all 12 match. In E2, `Q-7=go` and `Q-7=redispatch, Q-9=go, auto@...=redispatch` start; `Q-7=hold`, `Q-7=gone`, `Q-7=merged` and a lone `auto@...=redispatch` refuse. `--prompt` refuses both an unlisted brief and one under 3 (E1). The other header edits in this file (usage lines, `--land-cycle`, the `--check` file list) match the option parser and `writable` (paraphrased — no quote available because they are four short edits in separate places).

**Evidence:** `scripts/build-loop.sh:2281-2285`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe.txt`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe2.txt`

---

## Claim 10: --check-level and --check-write headers

**Location:** `scripts/dev-cycle.sh:103-107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed forms and the added file name; the `skip` text is the lib's.
**Legibility-target:** for-author

All five forms printed as stated: `go BRIEF N`, `no BRIEF LEVEL`, `unlisted BRIEF`, `none BRIEF`, `skip BRIEF: WHY` (E1, E3). `--check-write docs/working/priorities.md` prints `ok docs/working/priorities.md` (E2).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1186-1202`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe.txt`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe2.txt`

---

## Claim 11: "and so is a line that names a brief in any other form or place: a brief misread as unlisted would lose the owner's no."

**Location:** `scripts/lib/dev-cycle-read.sh:1138-1141`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "any other form or place" sentence. The rest of the LEVELS_AWK comment (fields printed, "bad" line, no line passed over under a heading) holds.
**Legibility-target:** for-author

The code refuses two shapes only: `tolower($0) ~ /(^|[^a-z])brief:|docs\/working\/briefs\//` under a heading, and `cur == "" && /^- .*briefs\/[0-9]/` above the first. Under `## 3, later`, E1 printed `unlisted` for each of:

- `- **Delta**: d. Brief 2026-10-01-y.md`
- `- **Delta**: d. (briefs/2026-10-01-y.md)`
- `- **Delta**: d. Its brief is 2026-10-01-y`

and, on line 2, for `* **D**: d. Brief: PATH`, the same indented by two spaces, `- D: Brief: 2026-10-01-y.md` and `D Brief: PATH`. The consequence the comment names is then real only for a brief whose `Applied:` line holds a go; `--start` refuses any other unlisted one. Say what is caught: "a line with `Brief:` or `docs/working/briefs/` in any other form, or a `- ` line above the first heading with `briefs/` and a digit".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1157-1166`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe.txt`

---

## Claim 12: check_level comment: the printed forms, "(it is malformed or unread, so nothing in it is a go)", "BRIEF its path in docs/working/briefs/, or "-""

**Location:** `scripts/lib/dev-cycle-read.sh:1180-1185`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every line the function prints; both gaps are small.
**Legibility-target:** for-author

The forms and the order are right. Two qualifiers are missing. `skip` has a third reason, printed first: `not a build brief (docs/working/briefs/[closed/]YYYY-MM-DD-<slug>.md)`. And for a line that names `docs/working/briefs/closed/2026-10-01-y.md`, `all` prints `docs/working/briefs/2026-10-01-y.md`, a path with no file (E1, "closed"), since it rebuilds the path from the file name: `b="docs/working/briefs/$b"`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1186-1202`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe.txt`

---

## Claim 13: Steps 7, 8, 9, 10 and the final message agree on go, no LEVEL, unlisted, none and skip

**Location:** `skills/dev-cycle/SKILL.md:935-940`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers starts and merges for a listed brief, one from before the list, a health check's fix brief and an item sent back to New, against the text and the scripts. Does not establish how a session reads it, nor whether `taken back: STEM` should count the cycle's own send-backs: step 10's "One that has left level 1 since it started" includes them, while the research doc's measure counts the marks as goes the owner took back.
**Legibility-target:** for-author

| `--check-level` | Step 7 | Step 10 and the scripts |
|---|---|---|
| `go`, no go entry | "the `keep` of a brief with no go entry" (`:939`) | "needs no `Q-NNN=go`" (`:1693`); the script starts it |
| `go`, with a go entry | the entry decides | "every run of a brief with an `approve-STEM` or `reapprove-` entry" needs its go; step 8: "under 1 it still waits for its entry's go". The script would pass it, so the skill is the stricter |
| `no` 2, 3, dropped | a no; dropped is a `drop` | `held: STEM (LEVEL)`; the script refuses |
| `no new` | "no run starts, and a finished branch gets a merge entry" | `held: STEM (new)`; the script refuses |
| `unlisted`, no go entry | "So too" | `awaiting go: STEM`; the script refuses |
| `unlisted`, with one | the entry decides | the script reads its `Applied:` line |
| `skip` | "no run starts, but a merge goes ahead" | `answer not read: STEM (WHY)`; the script refuses all |
| `none` | not reached | "no list: the rules above hold"; the script goes on |

The fix brief: under New, suggested 1 (`:1748`), so nothing starts until the owner moves it, then it goes first (step 10's fill order). Step 9 names `--sorted LEVEL:TITLE` in both calls, as the parser takes it.

**Evidence:** `skills/dev-cycle/SKILL.md:935-940`, `skills/dev-cycle/SKILL.md:1362-1385`, `skills/dev-cycle/SKILL.md:1687-1697`, `skills/dev-cycle/SKILL.md:1748`, `scripts/build-loop.sh:2281-2285`

---

## Claim 14: Rider: "its line on the priority list goes to New, naming the brief it rides with, and is taken out in the next iteration"

**Location:** `skills/dev-cycle/SKILL.md:1393`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether `--cycle-diff` lets the edit land; it fails closed, so nothing wrong lands.
**Legibility-target:** for-author

It lands only when the brief is named by its STEM. Step 8's own way to name a brief on a line, ` Brief: PATH`, refuses once the unit's own item carries that path: `its index copy: line 15 lists the brief 2026-10-01-x.md again (line 6)`. The path inside the sentence refuses too: `line 15 names a brief other than as ...`. With `Rides with 2026-10-01-x.` it lands, and so does taking the line out next time (E1, case "rider"). Say "naming the brief's STEM, not its path".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1162-1170`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe.txt`

---

## Claim 15: Every other edit the text asks the cycle to make on the list lands

**Location:** `skills/dev-cycle/SKILL.md:1367-1372`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers adding under New, sending a line back with a changed text, adding a brief's path, taking out a line that names a brief, a fix brief's line, and a `--sorted` move with its text unchanged; the rider edit is Claim 14.
**Legibility-target:** for-author

The text: "The cycle may send any line back there, add ` Brief: PATH` at a line's end, and take out a line whose brief is done or dropped." Each printed `ok` (E3, the third test of priority-levels.bats; E2, `sendback+fix brief: ok`). The script does not check that a removed line's brief is done; it checks only that the line named one.

**Evidence:** `test/scripts/priority-levels.bats:59-65`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe2.txt`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/suite.txt`

---

## Claim 16: Commit message: "A line that names a brief in another form ... makes the list malformed. The cycle can no longer move a brief's path onto a level 1 line"

**Location:** commit b83da449
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these two sentences. The first is true of a line with `Brief:` or the directory path and not of the forms in Claim 11; the second is true of one landing, not of two.
**Legibility-target:** for-author

Two landings pass: with `delta` (level 3, with a brief) deleted and landed, the next diff puts that brief on `alpha` under 1 and prints `ok` (E1, last case of "header"). The rule reads only BASE: `FILENAME == ARGV[2] { if ($3 != "-") on[$3] = $2; ...` (`scripts/build-loop.sh:3068`). The skill allows that deletion only for a brief that is done or dropped.

**Evidence:** `scripts/build-loop.sh:3064-3077`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc2/probe.txt`

---

## Claim 17: Commit message: the rest (start refusal, the level in --sorted, "358 code lines", six Consider findings declined with a row each, New printed in part past 20 lines)

**Location:** commit b83da449
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the remaining sentences; "never starts" in the subject is true of --start and --prompt, not of a loop started by hand.
**Legibility-target:** for-author

`git diff --numstat main...HEAD -- scripts skills guides test` sums to 326 added and 32 removed, 358, which leaves out docs/ as pr-prep's size count does. C5 to C10 are six rows. The final message: "past 20, those new this iteration and those suggested 1, then a count and the file's path" (`skills/dev-cycle/SKILL.md:1775`).

**Evidence:** `workflows/pr-prep.md:86-91`, `skills/dev-cycle/SKILL.md:1775`, `docs/reviews/override-log.md:1307-1312`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`docs/reviews/code-review-rubric-2026-12-29-priority-levels.md:16`): reword R1's cell ("any other brief spelling is malformed") to the two shapes caught, or widen the reader; C2 and C3 are partial in the same way.
- **Claim 11** (`scripts/lib/dev-cycle-read.sh:1138-1141`): "in any other form or place" is false: a brief named without `Brief:` or its directory path, or on a line above the first heading that does not start with `- `, reads as `unlisted`. State what is caught, or widen the pattern.

### Stale
- None.

### Mostly Accurate
- **Claim 3b** (`docs/reviews/override-log.md:1312`): about 12 ms measured here; harmless.
- **Claim 5b** (`docs/working/research-2026-12-29-priority-levels.md:20`): the loop prompt also changes in a repo with no list.
- **Claim 6** (`docs/working/research-2026-12-29-priority-levels.md:119`): say "before its `Brief:` part": a reason after the path makes the whole list malformed.
- **Claim 12** (`scripts/lib/dev-cycle-read.sh:1180-1185`): add the "not a build brief" skip, and that a closed brief prints without `closed/`.
- **Claim 14** (`skills/dev-cycle/SKILL.md:1393`): say "naming the brief's STEM, not its path": both path forms are refused by --cycle-diff.
- **Claim 16** (commit b83da449): true for one landing and for the two shapes caught; the message cannot change, so nothing to do beyond the comment.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a report saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/code-fact-check-report-2026-12-29-priority-levels.md per the skill's format (overwriting pass 1's), and its verdict summary returned in your final message."
- **Answered:** all five named checks and the rubric's Fixed cells. The --cycle-diff and --start headers hold clause by clause; the skill's steps agree with each other and the scripts; pass 1's Incorrect and Stale claims are fixed. What is left is one overclaim about what the reader refuses (in the lib's comment and in the rubric) and one rider edit that lands only in one spelling.
- **Out of scope:** the design; gawk (not installed); docs/reviews/ beyond the rubric's cells and the new log rows; the full health check.
- **Escalate:** security-reviewer: the brief spellings that still read `unlisted`, for a brief whose `Applied:` line holds an old go, and the two-landing route for a brief's path onto a level 1 line. api-consistency-reviewer: `--check-level all` prints a path with no file for a closed brief; `taken back: STEM` counts the cycle's own send-backs as well as the owner's. Nothing for performance-reviewer or architecture-review.
