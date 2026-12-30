# Code Fact-Check Report

**Commit:** 69b09af0
**Replication:** k=1 (loop pass, decision 031)
**Repository:** /workspace/.worktrees/wt-2026-12-29-priority-levels
**Scope:** `git diff main...HEAD` at 69b09af0 (scripts, skill, guide, tests, research doc and plan), the six commit messages, and statements elsewhere in the repo that the change made stale
**Checked:** 2026-12-29
**Total claims checked:** 37
**Summary:** 23 verified, 7 mostly accurate, 6 stale, 1 incorrect, 0 unverifiable

Runs cited below, all in a clone of the branch at `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/c1` (`F/` is `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/`), awk being mawk (no gawk installed). The logs are in the session scratchpad, not the repo, since this pass may write no other repo file.

- **E1:** `timeout 500 bats test/scripts/priority-levels.bats`, cwd `F/c1`, from 2026-12-30T06:16:00Z. At caabb3e9: exit 1 (`F/caabb.txt`). At 69b09af0: exit 0, 7 of 7 (`F/head.txt`).
- **E2:** `timeout 200 bats --tap test/scripts/zz-probe.bats` (this pass's own probe, source `F/p/zz-probe.bats`), cwd `F/c1`, ended 2026-12-30T06:17:23Z. Exit 1 only because bats counts the probe's extra output lines as tests; all three cases read `ok` (`F/probe2.out`).
- **E3:** `timeout 60 python3 F/list.py`, cwd the worktree, 2026-12-30T06:16Z, exit 0. It printed: Now 2, In flight 2, Next 3, Ideas 142; items 109; covered next 3, idea 105, now 1; then the 37 uncovered Ideas. Rerun with its output saved: `F/list.txt`.
- **E4:** `timeout 580 bats --jobs 8 test/scripts/build-loop-orchestrator.bats test/scripts/dev-cycle.bats`, cwd `F/c1`, 2026-12-30T06:17:23Z to 06:18:18Z, exit 0, 199 of 199 (`F/suite.txt`).

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and no Incorrect verdict here is a fabricated symbol, so that log needs no new line.

---

## Claim 1: "The three scripts and the skill are already over 500 lines; a new lib file would need a second list in `scripts/d6.sh`"

**Location:** `docs/working/plan-2026-12-29-priority-levels.md:30`
**Type:** Configuration / Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line counts and what d6.sh lists; does not judge the choice to extend the existing lib.
**Legibility-target:** for-author

On main the files hold 3267, 834, 1702 and 1760 lines. d6.sh has one list: `for f in build-loop.sh dev-cycle.sh questions.sh lib/dev-cycle-read.sh lib/rubric-check.sh; do` (`scripts/d6.sh:51`). A new file would be one more entry in it, not a second list, and even that is not forced: "lib/migrations.sh is left out: both scripts check it themselves before use" (`scripts/d6.sh:49`). See also Claim on the research doc's line 34.

**Evidence:** `scripts/d6.sh:46-55`

---

## Claim 2: "no path here matches the enforcement pattern in `hooks/live-verify-gate.sh`, and the unit is under 500 lines [and under the 400-line cap]"

**Location:** `docs/working/plan-2026-12-29-priority-levels.md:59`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pattern against the eight changed paths and the added-line count outside docs/working; does not establish how pr-prep counts the cap.
**Legibility-target:** for-author

The pattern is `^devcontainer-config/(...)|^scripts/cc-mod-check\.sh$` (`hooks/live-verify-gate.sh:119`, shortened here); no changed path starts with either. `git diff --numstat` gives 1+55+11+70+36+112 = 285 added lines outside docs/working.

**Evidence:** `hooks/live-verify-gate.sh:119`

---

## Claim 3: "`truthrule` answers `cycle` for them, and that one word drives four rules: `nrules` refuses such a path on any build branch, the self-merge floor refuses it, `--check-fix` refuses it, and `--cycle-diff` lets the cycle change it"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:11`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers docs/working/priorities.md for all four; does not establish that every prose list names the file (Claims on the header lists).
**Legibility-target:** for-orchestrator-synthesis

`elif writable "$1"; then TRUTH_WHY="cycle"` (`scripts/lib/dev-cycle-read.sh:1015`), `cycle|settings) DENY="one of the dev cycle's own files"` (`scripts/build-loop.sh:1657`), `if truthrule "$lp"; then FLOOR_WHY="$TRUTH_WHY"` (`scripts/lib/dev-cycle-read.sh:1097`). Run: `--check` prints `deny ... M docs/working/priorities.md` (E1 case 6), `--check-fix` prints `skip docs/working/priorities.md: one of the cycle's own files` (E2).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1010-1019`, `scripts/build-loop.sh:1645-1665`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/head.txt, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/probe2.out

---

## Claim 4: "`docs/roadmap.md` is 1,372 lines and 248 KB; Next holds 3 items and Ideas 142"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:15`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD and 69abd2ee, which hold the same file; main has since moved to 1,361 lines.
**Legibility-target:** for-orchestrator-synthesis

E3 prints `## Next 3`, `## Ideas 142`; `wc` gives 1372 lines and 247604 bytes.

**Evidence:** `docs/roadmap.md`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/list.txt (E3)

---

## Claim 5: "No `approve-STEM` question is open today, and the only two open briefs are this one and the merged later-no build"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:16`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Status lines at HEAD and at 69abd2ee; the first half (no go question open) holds.
**Legibility-target:** for-author

Only one brief is open. `docs/working/briefs/2026-12-29-later-no-stops-build.md:1` reads `Status: done`, at HEAD and at 69abd2ee. The file merely has not moved to `closed/` yet. The questions file has no entry with an `approve-` heading (paraphrased — no quote available because it is an absence of grep results).

**Evidence:** `docs/working/briefs/2026-12-29-later-no-stops-build.md:1`

---

## Claim 6: "Without the file, every rule and output stays as it is: a repo that has no list keeps its questions"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:20`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers dispatch, --check-level and the two suites named; does not establish that no consumer parses the usage text.
**Legibility-target:** for-orchestrator-synthesis

With no list `--check-level` prints `none`, which `dispatch` lets pass: it stops only on `skip` and `no` (`scripts/build-loop.sh:2277-2278`). The orchestrator and dev-cycle suites pass, 199 of 199 (E4). Two outputs do change without the file: the usage and bad-argument lines name `--sorted` (`scripts/build-loop.sh:898`, `:927-928`), and a build branch that adds `docs/working/priorities.md` is now denied.

**Evidence:** `scripts/build-loop.sh:2277-2278`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/suite.txt

---

## Claim 7: "A new lib file would have to be added to `scripts/d6.sh`'s list and the tests' copies of the gate; extending `dev-cycle-read.sh` needs neither"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:34`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers d6.sh's list and that tests copy the lib by name; does not judge the design choice.
**Legibility-target:** for-author

Extending needs neither: true, `lib/dev-cycle-read.sh` is already in the list (`scripts/d6.sh:51`). "Would have to" is too strong: d6.sh leaves out two libs on purpose, "lib/migrations.sh is left out: both scripts check it themselves before use. / So is lib/git-exec-state.sh" (`scripts/d6.sh:49-50`). Tests do copy by name, e.g. `test/scripts/build-loop-check.bats:1468`.

**Evidence:** `scripts/d6.sh:46-55`

---

## Claim 8: "[the comparison table: "about 5 minutes", "about 350 lines", "About 20 minutes" ...]"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:52-57`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that each cost figure carries "about" or "or more"; the values are guesses, not measured, and the table does not say so in a word such as "estimate".
**Legibility-target:** for-author

Every minute and line figure in rows 1 to 4 opens with "about"/"About" or ends "or more" (`docs/working/research-2026-12-29-priority-levels.md:54-57`). Only the list's sizes and levels are called estimates outright (`:109`).

**Evidence:** `docs/working/research-2026-12-29-priority-levels.md:52-57`, `:109`

---

## Claim 9: "`--check-level all` reads this text as 109 items; nothing is in level 1"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fenced block of the doc at HEAD, committed to a throwaway repo's main; does not establish it after the cycle refreshes it.
**Legibility-target:** for-orchestrator-synthesis

E2 prints `ok all 109` and 109 lines, all under `new`.

**Evidence:** `docs/working/research-2026-12-29-priority-levels.md:111-243`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/probe2.out

---

## Claim 10: "3 items under Next and 142 Ideas, 145 in all. 108 are listed. 37 are left out [7 + 11 + 8 + 3 + 8]; the 109th line is from Now"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:99-107`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and that each listed title occurs verbatim, in bold, in the roadmap at 69abd2ee; the reason given for each omission is the next claim.
**Legibility-target:** for-orchestrator-synthesis

E3 matches 3 Next, 105 Ideas and 1 Now line, and lists 37 Ideas with no line: 7 open "Dropped", and the other 30 match the four named groups. No title failed the exact match.

**Evidence:** `docs/roadmap.md`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/list.txt

---

## Claim 11: "**8 are done or closed**: ... fact-check report files; the commit helper; review artifacts that collide. The last one is an inference: no line closes it"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:103`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the eight roadmap items' own text and Done lines; does not re-judge whether they should be listed.
**Legibility-target:** for-author

More than the last one rests on inference. The commit-helper Idea has no closing line; its text ends "the fix ... is a unit of its own" (`docs/roadmap.md:542`), and what makes it moot is the removal of `scripts/self-improvement.sh` (`docs/roadmap.md:695`). The fact-check Idea says "fact-check report files stay unbuilt" (`docs/roadmap.md:214`), which is not done. The runtime-log and reader-test Ideas still say "Ready to brief" but do have merges (bf101977, 00d11a29, under Next 2).

**Evidence:** `docs/roadmap.md:214`, `:340-341`, `:518-523`, `:542`, `:695`

---

## Claim 12: "[the proposed file's how-to] move a line ... and commit; to add an item, type "- a few words" under any heading; if the file cannot be read, nothing starts, and the cycle tells you which line to fix"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:114-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers parsing, the start refusal and the named line; does not cover the merge half, which only the skill's text enforces (stated at `:73`), nor a level 1 line that is deleted rather than moved: that reads `unlisted`, and the skill then lets a merge go ahead (`skills/dev-cycle/SKILL.md:937-938`).
**Legibility-target:** for-orchestrator-synthesis

`- plain no colon` reads as an item; sub-headings, `*` or `1.` bullets and comments give `skip ... line 7 is not an item` (E2); `--start` refuses under a malformed list (E1 case 6).

**Evidence:** /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/probe2.out, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/head.txt

---

## Claim 13: "[the 109 lines' figures: 6%, 33 old decisions, 8 of 10 requests, about 7,000 characters, 14 of 146 passes, about 3 million over seven builds, 643 repeats, 1.3 million tokens]"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:134-242`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers these eight figures against the roadmap; does not check the other prose of the 109 lines or the sizes and levels, which the doc calls estimates.
**Legibility-target:** for-orchestrator-synthesis

Roadmap at 69abd2ee: "saves about 6% of an iteration's cost" (`:125`), "3M weighted tokens saved over the seven builds" (`:134`), "8 of the first 10 merge entries" (`:138`), "643 lines this time" (`:139`), "14 of 146 passes" (`:174`), "each wrote 33 verdicts" (`:568`), "7,229 characters of the dev-cycle skill" (`:561`), "1.3 million tokens plus review" (`:329-330`). "Recent requests" is the first ten with an Open points line.

**Evidence:** `docs/roadmap.md:125-174`, `:329-330`, `:561-568`

---

## Claim 14: "In its **Slots** bullet, replace the sentence that starts "No loop starts until you answer its brief's `approve-STEM` entry" (it ends "until you answer `[1]`.")"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:247`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the quoted start and end are one sentence in the Slots bullet today; does not establish that the end still matches once the open Q-572 edit adds "in session" there, which item 4 of the same doc (`:256`) warns about.
**Legibility-target:** for-author

`docs/dev-cycle.md:41-45` reads "No loop starts\n  until you answer its brief's `approve-STEM` entry with `[1] go` ... and `[3] hold` sets it aside for the next work\n  until you answer `[1]`." (excerpt; the bullet continues with "The queue counts open briefs ..." — read). The later-no build does propose two edits to this bullet (`docs/working/research-2026-12-29-later-no-stops-build.md:109-121`).

**Evidence:** `docs/dev-cycle.md:39-48`

---

## Claim 15: "**A go to build is not an entry where the repo has a priority list.** ... a line under `## 1, build` is the go. No `approve-` entry is filed; one filed earlier keeps its answer."

**Location:** `guides/owner-questions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the skill's priority-list paragraph and `--check-level`; does not cover the brief that has both an open entry and a line (Claim on "the list decides").
**Legibility-target:** for-orchestrator-synthesis

The skill says "no `approve-STEM` or `reapprove-` entry is filed" (`skills/dev-cycle/SKILL.md:1362`) and "its answer keeps its meaning" (`:1378`). `check_level` prints `go N` only for level 1: `[[ "$l" != 1 ]] || r="go ${n[$l]}"` (`scripts/lib/dev-cycle-read.sh`, in check_level; the function was read whole).

**Evidence:** `skills/dev-cycle/SKILL.md:1361-1380`, `scripts/lib/dev-cycle-read.sh:1181-1197`

---

## Claim 16: "... the cycle's next iteration adds its In flight line to `docs/roadmap.md` and files an `approve-STEM` question for it, as it does for a brief it wrote itself; once you answer `[1] go` and a loop slot is free, it dispatches"

**Location:** `guides/parallel-sessions.md:49`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers repos that hold a priority list; without one the sentence is still right.
**Legibility-target:** for-author

With a list no such question is filed (`skills/dev-cycle/SKILL.md:1362`), and a brief the owner writes by hand starts only once a level 1 line names it: "a brief with no such entry starts only while `--check-level BRIEF`, run now, prints `go`" (`:1692-1693`). The branch does not touch this guide.

**Evidence:** `skills/dev-cycle/SKILL.md:1362`, `:1692-1693`

---

## Claim 17: "[--cycle-diff] docs/working/priorities.md: a line stands under a heading other than New, not sorted, only where BASE has it, unless --sorted names its title (repeatable; an unused one is ignored); under 1 its order, text and brief stay too (a brief may be added ...); a copy the lib's LEVELS_AWK calls bad refuses"

**Location:** `scripts/build-loop.sh:285-292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers moves, new lines, order, text, an added or changed brief, malformed index and base copies; does not establish any rule for text, brief or order under 2, 3 or Dropped, which are free, and the header does not claim one.
**Legibility-target:** for-orchestrator-synthesis

All refusals in E1 cases 4 and 5 fire as worded. E2: level 2 text, brief and order changes print `ok`; an unused `--sorted ZZ` is ignored; new text under 1 refuses even with `--sorted F`; a malformed base copy refuses (`its base copy: line 12 ...`), so a cycle cannot repair a list the owner broke on main.

**Evidence:** `scripts/build-loop.sh:3053-3090`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/head.txt, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/probe2.out

---

## Claim 18: "--sorted frees only the order [under 1] ... one gone from those headings must have named a brief"

**Location:** `scripts/build-loop.sh:290-291`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what --sorted exempts in LEVELS_DIFF_AWK and the deletion rule; does not judge whether the exemption is wanted.
**Legibility-target:** for-api-consistency-reviewer

`--sorted` also lifts the last rule: the END block prints "is gone" only for `!(k in said)` (`scripts/build-loop.sh`, last line of LEVELS_DIFF_AWK). E2: a level 1 line with no brief removed under `--sorted B` prints `ok`. The header also leaves out that deleting the file refuses (`refuse $LEVELS: it is deleted`, levels_kept). Taking a brief's path off a level 1 line refuses with "names another brief", though it names none.

**Evidence:** `scripts/build-loop.sh:3057-3090`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/probe2.out

---

## Claim 19: "is judged against main by --cycle-diff's rules with these --answered, --file-answered and --migrated IDs"

**Location:** `scripts/build-loop.sh:342-344`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the --land-cycle paragraph only; the usage lines (`:12-13`, `:898`) do name --sorted, and the option works there.
**Legibility-target:** for-api-consistency-reviewer

The parser takes `--sorted` in both modes (`elif [[ "$1" == --sorted && $# -ge 2 && -n "$2" ]]; then SORTED+=("$2")`, in the shared cycle-diff/land-cycle loop), and `levels_kept` reads SORTED in both. This sentence still lists three options.

**Evidence:** `scripts/build-loop.sh:12-13`, `:342-344`, `:918-930`

---

## Claim 20: "the dev cycle's own files (the roadmap, the questions files, the idea log, docs/working/watching.md and roadmap-from-questions.md, a dated digest under docs/working/weekly/, docs/dev-cycle.md, anything under docs/working/briefs/ or docs/working/cycles/ ...)"

**Location:** `scripts/build-loop.sh:497-504`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the N rules' header list; the behaviour itself is right.
**Legibility-target:** for-api-consistency-reviewer

The list reads as complete and lacks `docs/working/priorities.md`, which the N rules now deny (E1 case 6: `deny ... docs/working/priorities.md: one of the dev cycle's own files`).

**Evidence:** `scripts/build-loop.sh:497-504`, `scripts/lib/dev-cycle-read.sh:257`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/head.txt

---

## Claim 21: "dispatch ... refuses a brief the list holds outside level 1, and every brief while the list is malformed"

**Location:** `scripts/build-loop.sh:2277-2278 (docs/working/research-2026-12-29-priority-levels.md:72)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers --start on level 3, New and a malformed list; --prompt shares the same branch by reading. An `unlisted` or `none` brief is not refused by the script; only the skill holds an unlisted one.
**Legibility-target:** for-orchestrator-synthesis

`[[ "$lv" == skip\ * ]]; then x="${lv#*: }"` and `[[ "$lv" == no\ * ]]` (excerpt; dispatch() continues to `:2322` — read). E2: a brief under New refuses with "holds it under new, not under 1", and an unlisted brief prints `ok`.

**Evidence:** `scripts/build-loop.sh:2265-2322`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/probe2.out

---

## Claim 22: "Never write the questions files, docs/working/watching.md, the roadmap, docs/dev-cycle.md or any other brief."

**Location:** `scripts/build-loop.sh:2512`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the loop prompt's list; does not establish that a loop would touch the list, and the gate would refuse it anyway.
**Legibility-target:** for-author

This is what every build loop is told it may not write. It names the other cycle files a branch is refused for, not the priority list, so a loop learns of it only from a `deny` line.

**Evidence:** `scripts/build-loop.sh:2512`, `:1657`

---

## Claim 23: "--check-write the same for one of the cycle's own bookkeeping files (roadmap, questions files, idea log, watching.md, the listing `questions.sh migrate` leaves ..., cycle records, weekly digests, open briefs and briefs/closed/)"

**Location:** `scripts/dev-cycle.sh:28-33`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the header list; the mode itself accepts the file.
**Legibility-target:** for-api-consistency-reviewer

E2: `--check-write docs/working/priorities.md` prints `ok`. The list does not name it.

**Evidence:** `scripts/dev-cycle.sh:28-33`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/probe2.out

---

## Claim 24: "--check-level where the owner's priority list ... holds a brief, or the whole list (all); [it and the listed modes] need a default branch found by name"

**Location:** `scripts/dev-cycle.sh:103-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the read from the default branch's commit and the by-name condition; does not cover a repo with an origin/HEAD.
**Legibility-target:** for-orchestrator-synthesis

E1 case 1: a list only in the working tree still prints `none`. The guard names the mode: `|| "$CHECK" == --check-level ||` (`scripts/dev-cycle.sh:267`).

**Evidence:** `scripts/dev-cycle.sh:240-280`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/head.txt

---

## Claim 25: "watching.md holds the cycle's watches, priorities.md the owner's priority list (check_level) ..."

**Location:** `scripts/lib/dev-cycle-read.sh:252-255`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comment against writable(); not the other lists of these files.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/(questions|questions-archive|idea-log|watching|priorities|roadmap-from-questions)\.md` (`scripts/lib/dev-cycle-read.sh:257`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:252-258`

---

## Claim 26: "LEVELS_AWK prints per item, tab-separated: the level, levelkey's title, the brief's file name or "-", and the line without its brief; or one line "bad<TAB>WHY". TITLE is the bold text the line opens with, else what stands before its first ": ". Any line under a heading that is neither blank nor an item is bad, never passed over"

**Location:** `scripts/lib/dev-cycle-read.sh:1131-1138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers mawk, the only awk installed (no gawk here), under LC_ALL=C; a line with no ": " takes its whole text as title, which the comment does not say; does not establish that every mistyped brief path is caught.
**Legibility-target:** for-orchestrator-synthesis

Sub-headings, `# top`, `- `, `*` and `1.` bullets, a one-line comment and a fence all make the file malformed (E1 case 2, E2). `odd` and `unbalanced` lines are FENCE_AWK's own forms and come first, as in the END block. Limit seen: `Brief:x.md` (no blank after the colon) or `brief: docs/...` (a small b) stays plain text, so that brief reads `unlisted`; the check is `if ($0 ~ / Brief: /)`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1131-1175`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/probe2.out, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/head.txt

---

## Claim 27: "check_level: "go N BRIEF" ..., "no LEVEL BRIEF", "unlisted BRIEF", "none BRIEF" or "skip BRIEF: WHY". For all: "ok all COUNT", then "LEVEL N BRIEF LINE" per item, in the file's order"

**Location:** `scripts/lib/dev-cycle-read.sh:1176-1180`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every form for a brief and for all; with no list or a malformed one, `all` prints `none all` or `skip all: WHY`, which the comment gives only for a brief.
**Legibility-target:** for-api-consistency-reviewer

E1 case 1 compares the output whole; E2 shows `none all` and `skip all: ...`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1181-1197`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/head.txt, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/probe2.out

---

## Claim 28: "its own files (the record, a brief, the idea log, the roadmap, the questions files, the weekly digest)"

**Location:** `skills/dev-cycle/SKILL.md:218-220`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers this list in the Rules; it already left out watching.md before the branch, so it may be meant as examples.
**Legibility-target:** for-author

The sentence says which files the cycle writes "with no pre-write check". The cycle now also writes the priority list (`skills/dev-cycle/SKILL.md:1366-1370`), under the same rule.

**Evidence:** `skills/dev-cycle/SKILL.md:217-221`

---

## Claim 29: "With a priority list, no such [re-ranking] entry is filed ... Each new Next item or Idea then gets its line under New, not sorted, and Next has no ranks"

**Location:** `skills/dev-cycle/SKILL.md:862-864`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with step 8; the bullet at `:816` still says "at most five items, ranked", which this later sentence overrides for a repo with a list.
**Legibility-target:** for-orchestrator-synthesis

Step 8 says the same: "An item goes under New" (`skills/dev-cycle/SKILL.md:1366`) and "In place of Now and Next items, take level 1 from the top" (`:1371`).

**Evidence:** `skills/dev-cycle/SKILL.md:816`, `:861-864`, `:1367-1371`

---

## Claim 30: "A `no` from `--check-level BRIEF` is a no ... On its `skip`, or `unlisted` with no `approve-STEM` entry, no run starts, but a merge goes ahead"

**Location:** `skills/dev-cycle/SKILL.md:935-938`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the words against what the scripts print and the start half; the merge half and the `unlisted` start are skill text only, which the research doc says for the merge (`:73`).
**Legibility-target:** for-orchestrator-synthesis

`--check-level` prints each of these words (E1 case 1). `--start` refuses on `no` and `skip` but accepts `unlisted` (E2).

**Evidence:** `skills/dev-cycle/SKILL.md:927-949`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/probe2.out

---

## Claim 31: "It has one line per item under ... `--check-level all` prints it, and `--check-level BRIEF` prints `go N`, `no LEVEL`, `unlisted`, `none` or `skip`; the cycle may send any line back there, add ` Brief: PATH`, and take out a line whose brief is done or dropped"

**Location:** `skills/dev-cycle/SKILL.md:1361-1370`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output words and that --cycle-diff passes each named edit; does not establish that the script checks the brief is done: it accepts the removal of any line that names one.
**Legibility-target:** for-orchestrator-synthesis

E1 case 3 passes all four edits; E2: a level 1 line sent to New with new text prints `ok`, and so does removing a level 1 line whose brief was never closed.

**Evidence:** `skills/dev-cycle/SKILL.md:1361-1373`, `scripts/build-loop.sh:3057-3069`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/head.txt, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/probe2.out

---

## Claim 32: "A failed health check's fix brief goes under New, suggested 1, and first in the final message"

**Location:** `skills/dev-cycle/SKILL.md:1373-1374`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with step 10's text on the fix brief; which text wins is a reader's inference from "no `approve-STEM` ... entry is filed".
**Legibility-target:** for-author

Step 10 still says, with no exception for a list, that this brief is filed "with its `approve-STEM` entry" and "takes the next free slot, ahead of all others" (`skills/dev-cycle/SKILL.md:1745-1746`), and that slots fill "first the fix brief" (`:1682`). The new bullet there says "the lowest N first" (`:1693`). Neither place points at the other.

**Evidence:** `skills/dev-cycle/SKILL.md:1373-1374`, `:1682-1693`, `:1740-1746`

---

## Claim 33: "If the owner lists it anyway, a no in either place is a no, and with the entry open the list decides"

**Location:** `skills/dev-cycle/SKILL.md:1379-1380`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a brief with an open go question and a level 1 line; the "no in either place" half agrees with step 7. No such question is open today, so nothing hits it now.
**Legibility-target:** for-author

Steps 7 and 10 say the opposite for that brief. Step 10: "every run of a brief with an `approve-STEM` or `reapprove-` entry, starts only when ... its `Applied:` line holds its newest such entry's `Q-NNN=go`, `--check-answer Q-NNN` prints `keep`" (`skills/dev-cycle/SKILL.md:1686-1688`), and the list bullet covers only "a brief with no such entry" (`:1692`). An open entry reads `open`, so step 7's "On anything else but a `keep` ... no run starts" (`:944`) holds it too. The owner's level 1 line would not start it.

**Evidence:** `skills/dev-cycle/SKILL.md:927-949`, `:1378-1380`, `:1686-1694`

---

## Claim 34: "[steps 9, 10 and the final message] `--sorted TITLE` for each item the owner placed in session; a priority list sorted by the cycle, or malformed, refuses; `--land-cycle` with the same options and `--sorted`; `(level 1)` and `taken back: STEM`; level 1 in order, then New in full, and a count of the rest"

**Location:** `skills/dev-cycle/SKILL.md:1614-1777`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the options and refusals in both modes, and that the steps name the same fields as the research doc's measure; the record marks and the message are instructions no script checks.
**Legibility-target:** for-orchestrator-synthesis

E1 cases 4 and 5 run `--cycle-diff --sorted` and `--land-cycle`. The marks `(level 1)` (`10.` line) and `taken back: STEM` (`7.` line) match `docs/working/research-2026-12-29-priority-levels.md:254`.

**Evidence:** `skills/dev-cycle/SKILL.md:1614`, `:1632`, `:1650`, `:1692-1694`, `:1773-1777`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/head.txt

---

## Claim 35: "a build branch that changes the list is refused as for the questions files"

**Location:** `test/scripts/priority-levels.bats:91-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers --check under a review brief and, by the shared `cycle` word, --merge and self-merge; does not establish the prose lists (Claims above).
**Legibility-target:** for-orchestrator-synthesis

The denial comes from the same case arm as the questions files, `cycle|settings) DENY="one of the dev cycle's own files"` (`scripts/build-loop.sh:1657`); E1 case 6 passes.

**Evidence:** `scripts/build-loop.sh:1645-1665`, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/head.txt

---

## Claim 36: "All but the third fail on this commit: nothing reads the list yet, so its allowed edits pass."

**Location:** `commit caabb3e9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suite at caabb3e9; does not establish the reason each case fails.
**Legibility-target:** for-orchestrator-synthesis

E1 at caabb3e9: `ok 3`, the other six `not ok`. At HEAD all seven pass.

**Evidence:** /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/caabb.txt, /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc1/head.txt

---

## Claim 37: "[the other five commit messages] one reader for both scripts; build branches and in-cycle fixes may not touch the list; one expected line corrected to the gate's format; Steps 6 to 10 read the list; the list goes in the research doc"

**Location:** `commits ef340c43, 3986319a, 56a2cd27, 2a2d4326, 69b09af0`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each stated change against its diff; 69b09af0 is titled "docs: the first priority list ..." and also rewords one line of the skill (`--land-cycle` in step 9), which its message does not mention.
**Legibility-target:** for-orchestrator-synthesis

Both scripts call the lib's LEVELS_AWK (`scripts/build-loop.sh:3077`, and check_level). The corrected test line is `"deny $L: ..."` to `"deny $BX M $L: ..."` (`test/scripts/priority-levels.bats:95`).

**Evidence:** `git log main..HEAD`, `test/scripts/priority-levels.bats:95`

---

## Claims Requiring Attention

### Incorrect
- **Claim 33** (`skills/dev-cycle/SKILL.md:1379-1380`): add the open-entry case to steps 7 and 10 ("no such entry, or only an open one"), or drop "with the entry open the list decides".

### Stale
- **Claim 16** (`guides/parallel-sessions.md:49`): add the priority-list case: with a list, put a line with the brief's path under `## 1, build`.
- **Claim 19** (`scripts/build-loop.sh:342-344`): add "and --sorted titles".
- **Claim 20** (`scripts/build-loop.sh:497-504`): add docs/working/priorities.md.
- **Claim 22** (`scripts/build-loop.sh:2512`): add docs/working/priorities.md.
- **Claim 23** (`scripts/dev-cycle.sh:28-33`): add priorities.md.
- **Claim 28** (`skills/dev-cycle/SKILL.md:218-220`): add the priority list (and the watches).

### Mostly Accurate
- **Claim 1** (`docs/working/plan-2026-12-29-priority-levels.md:30`): say "an entry in d6.sh's list, or its own check before use", not "a second list".
- **Claim 5** (`docs/working/research-2026-12-29-priority-levels.md:16`): one brief is open (this one); the later-no brief reads `done` and only waits to move to `closed/`.
- **Claim 6** (`docs/working/research-2026-12-29-priority-levels.md:20`): the usage lines, and the refusal of a build branch that creates the file, do not wait for the file.
- **Claim 7** (`docs/working/research-2026-12-29-priority-levels.md:34`): "or be checked by both scripts before use, as lib/migrations.sh is".
- **Claim 11** (`docs/working/research-2026-12-29-priority-levels.md:103`): two more of the eight (commit helper, fact-check report files) also have no line that closes them.
- **Claim 18** (`scripts/build-loop.sh:290-291`): "one gone from those headings must have named a brief or be named by --sorted; deleting the file refuses".
- **Claim 32** (`skills/dev-cycle/SKILL.md:1373-1374`): say in step 10 what holds for a fix brief with a list: no entry, and whether it still goes before a lower N.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a report saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/code-fact-check-report-2026-12-29-priority-levels.md per the skill's format, and its verdict summary returned in your final message."
- **Answered:** all seven named checks and the search for statements made stale. The reader, the refusals and the dispatch stop do what their comments say. The faults are in prose: one rule in the skill that steps 7 and 10 contradict, a few loose sentences, and lists of the cycle's own files that lack the new one.
- **Out of scope:** whether the design is right; gawk behaviour (not installed); the prose of the 109 list lines beyond the figures checked; `docs/dev-cycle.md:31-32`, whose list of the cycle's files also lacks the new file (it already lacked others, and only the owner edits it); the full health check.
- **Escalate:** api-consistency-reviewer: `--sorted` is missing from the `--land-cycle` header and also lifts the "must have named a brief" rule, and a mistyped brief path right after `Brief:` with no blank (`Brief:x.md`), or `brief:`, is read as plain text with nothing printed. Nothing for security-reviewer, performance-reviewer or architecture-review.
