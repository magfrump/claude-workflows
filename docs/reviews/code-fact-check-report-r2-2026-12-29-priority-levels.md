# Code Fact-Check Report

**Repository:** /workspace (worktree /workspace/.worktrees/wt-2026-12-29-priority-levels)
**Commit:** 1587a2d6
**Scope:** `git diff main...HEAD` on `feat/priority-levels`, `docs/reviews/` left out; commit messages included
**Checked:** 2026-12-29
**Total claims checked:** 22
**Summary:** 19 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log read: no claim here matches a logged pattern. Captured output stays in the scratch directory, since this run may write no repo file but this report.

---

## Claim 1: "Fact counts: roadmap "1,372 lines and 248 KB; Next holds 3 items and Ideas 142"; "145 in all. 108 are listed. 37 are left out" (7, 11, 8, 3, 8); "109 items"; "The 109th line is from Now""

**Location:** `docs/working/research-2026-12-29-priority-levels.md:15`, `docs/working/research-2026-12-29-priority-levels.md:97-107`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every count, the source section of all 109 titles, and the sorting of the 37 omitted Ideas into the five groups; does not establish that the omitted "notes" hold nothing still open (the doc says that was not checked), nor the size and level estimates.
**Legibility-target:** for-author

`wc` prints 1372 lines and 247604 bytes at 69abd2ee; the count script finds Now 2, Next 3, Ideas 142. All 109 list titles match a roadmap title (105 Ideas, 3 Next, 1 Now), none twice, so 108 of 145 are listed and 37 are not. Reading those 37 gives 7 titled "Dropped", 11 with a "parked" note, 8 done or closed, 3 repeats, 8 notes (paraphrased — no quote available because the claim spans 37 roadmap items). `--check-level all` on the text prints `ok all 109`, all 109 under `new`. Provenance: `timeout 60 python3 /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/titles.py /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2` and `wc -lc` on `git show 69abd2ee:docs/roadmap.md`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, about 2026-12-29T22:52-08:00; inputs `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/roadmap.md`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/list.md`, matched pairs `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/pairs.json`. Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`.

**Evidence:** `docs/working/research-2026-12-29-priority-levels.md:97-109`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`

---

## Claim 2: "No `approve-STEM` question is open today, and the only open brief is this one (the later-no build's reads `done`)"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's questions file and the briefs folder at the fork point 69abd2ee; does not establish later states of main.
**Legibility-target:** for-author

At 69abd2ee the two briefs outside `closed/` read `Status: done` (`docs/working/briefs/2026-12-29-later-no-stops-build.md`) and `Status: open` (`docs/working/briefs/2026-12-29-priority-levels.md:1`), and no heading in `docs/working/questions.md` is an `approve-` one (paraphrased — no quote available because the claim covers absence of matching grep results).

**Evidence:** `docs/working/briefs/2026-12-29-priority-levels.md:1`, `docs/working/questions.md`

---

## Claim 3: "`truthrule` answers `cycle` for them, and that one word drives four rules ... each new rule keys on the file ... a build branch that would create the file is refused"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:11-20`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four consumers, creation of the file on a build branch, and dispatch with no list; does not establish that every other mode prints the same bytes as before in a repo with no list.
**Legibility-target:** for-author

`scripts/lib/dev-cycle-read.sh:1015`: `elif writable "$1"; then TRUTH_WHY="cycle"`; `nrules` turns it into `cycle|settings) DENY="one of the dev cycle's own files"` (excerpt; the rest of `nrules()` — read). Executed: a branch adding the list gets `deny ... A docs/working/priorities.md: one of the dev cycle's own files`; `--check-fix` prints `skip`, `--check-write` prints `ok`; with no list, `--start` of a brief with no go prints `ok`. Provenance: `timeout 400 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe2.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:53:40-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe2.log`. Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:386-388`, `scripts/build-loop.sh:1649-1672`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe2.log`

---

## Claim 4: "The how-to text at the top of the proposed list (adding "- a few words", a reason before `Brief:`, an unreadable file starts nothing, "only your commit can fix it", taking a go back)"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:114-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each instruction against the reader, the gate and dispatch; does not establish the merge half in code: "its unmerged work does not merge" rests on the skill's step 7 alone, as the research doc says at line 255.
**Legibility-target:** for-author

A bare `- a few words` reads as `2 1 - - a few words`. A Dropped line with a reason before ` Brief:` reads `no BRIEF dropped`. When main's own copy is malformed, the cycle's repair is refused even with `--sorted`: `refuse docs/working/priorities.md: its base copy: line 9 is not an item`, so only an owner commit clears it. A missing heading names the heading, not a line (`it has no heading "## 3, later"`), which still says what to fix. Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`.

**Evidence:** `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`, `scripts/lib/dev-cycle-read.sh:1147-1181`

---

## Claim 5: "Only level 1 briefs fill the queue. A brief that had an `approve-STEM` question before then keeps it"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:249`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the proposed settings sentence against the skill's step 8 and the present `docs/dev-cycle.md`; does not establish the text once the later-no build's own edits (Q-572) are pasted into the same bullet.
**Legibility-target:** for-author

The replaced sentence is quoted correctly: it starts "No loop starts" and ends "until you answer `[1]`." at `docs/dev-cycle.md:41-44`. But the skill counts one more kind: `the queue counts only level 1 briefs and those from before the list` (`skills/dev-cycle/SKILL.md:1377`). The precise version: "Only level 1 briefs, and briefs that still have a question from before the list, fill the queue."

**Evidence:** `skills/dev-cycle/SKILL.md:1375-1377`, `docs/dev-cycle.md:39-48`

---

## Claim 6: "For the dev cycle, items 1 to 4: the marks to count, what is half built and what is left"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:253-256`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `(level 1)` and `taken back: STEM` marks, the dispatch refusals and the stated gap; does not establish that a future cycle writes the marks.
**Legibility-target:** for-author

The skill has `its `10.` line adds `(level 1)`` (skills/dev-cycle/SKILL.md:1697) and `taken back: STEM` "(not one the cycle sent to New)" (skills/dev-cycle/SKILL.md:1698-1699). `--start` and `--prompt` refused briefs under `new` and `dropped`, and an unlisted one with no go. `dispatch()` reads no questions file (paraphrased — no quote available because the claim covers absence of code). The cycle's creation of the file from this text passes: `--cycle-diff` prints `ok`. Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`. Provenance: `timeout 400 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe2.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:53:40-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe2.log`.

**Evidence:** `skills/dev-cycle/SKILL.md:1696-1700`, `scripts/build-loop.sh:2273-2319`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`

---

## Claim 7: "The plan: "no path here matches the enforcement pattern in `hooks/live-verify-gate.sh`"; "planned under the 400-line cap"; a new lib file "would need an entry in `scripts/d6.sh`'s list""

**Location:** `docs/working/plan-2026-12-29-priority-levels.md:23`, `docs/working/plan-2026-12-29-priority-levels.md:52`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pattern, the line count and the d6 list; does not establish whether another trigger for a pre-mortem applies.
**Legibility-target:** for-author

The pattern is `^devcontainer-config/(Dockerfile|...)|^scripts/cc-mod-check\.sh$` (`hooks/live-verify-gate.sh:119`, shortened here; read whole) and no changed path matches. The changed lines outside `docs/` are 349 added and 33 removed. `scripts/d6.sh:51` lists `build-loop.sh dev-cycle.sh questions.sh lib/dev-cycle-read.sh lib/rubric-check.sh`.

**Evidence:** `hooks/live-verify-gate.sh:119`, `scripts/d6.sh:47-51`

---

## Claim 8: "A go to build is not an entry where the repo has a priority list ... No `approve-` or `reapprove-` entry is filed, but for a brief that already has one"

**Location:** `guides/owner-questions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the skill's steps 7, 8 and 10; does not establish that a cycle follows it.
**Legibility-target:** for-author

The skill says `no `approve-STEM` or `reapprove-` entry is filed (but see "From before the list")` (skills/dev-cycle/SKILL.md:1364) and that such a brief `keeps the question route until it closes, `reapprove-` entries included` (skills/dev-cycle/SKILL.md:1381-1382).

**Evidence:** `skills/dev-cycle/SKILL.md:1363-1384`

---

## Claim 9: "Where the repo has a priority list ... there is no question: the cycle gives the brief a line under `## New, not sorted`, and you move it under `## 1, build`, which is the go"

**Location:** `guides/parallel-sessions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a brief written by hand after the list exists, landing of its New line, and its start once under 1; does not cover a hand-written brief whose title is already on the list: a second line with that title makes the list malformed, so its line needs another title.
**Legibility-target:** for-author

The skill gives an unlisted brief with no go entry `its own line under New, with its path` (skills/dev-cycle/SKILL.md:1370-1371). That edit passes `--cycle-diff` (`ok`), an unlisted brief with no go is refused by `--start`, and one under 1 starts. Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`.

**Evidence:** `skills/dev-cycle/SKILL.md:1368-1374`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`

---

## Claim 10a: "--cycle-diff header on `docs/working/priorities.md`: every clause but the one in 10b (where a line may stand; `--sorted`; text and order under 1; a brief never changed or taken off outside New; deletion of a line; deleting the file; a malformed copy)"

**Location:** `scripts/build-loop.sh:285-297`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each clause for both the base and the index copy, with an unused `--sorted` ignored; does not establish anything about lines under New, which may be deleted even when they hold an open brief (the header limits its deletion rule to "Outside New"), and the "Status: open" test is a line match that also counts such a line inside a fence.
**Legibility-target:** for-author

The rules are LEVELS_DIFF_AWK's, e.g. `$1 == "1" && was != "" && ox[$2] != $4 { no("changed its text under 1 ...` (scripts/build-loop.sh:3075, shortened; the program continues to :3082 — read). Executed: reorder refused, and passed with `--sorted 1:Alpha`; a new line under 1 passed with `--sorted 1:Eta --sorted 3:Unused`; the line of an open brief could not be removed; those of a done brief and of one set to dropped, each moved to `closed/` in the same change, could. The branch's own seven cases pass and cover the rest. Provenance: `timeout 580 bats test/scripts/priority-levels.bats`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0 (7 of 7), 2026-12-29T22:52:08-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/bats.log`. Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`.

**Evidence:** `scripts/build-loop.sh:3063-3105`, `scripts/build-loop.sh:2897-2903`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/bats.log`

---

## Claim 10b: "a brief is added to a line BASE has only if BASE does not have that brief's file"

**Location:** `scripts/build-loop.sh:291-293`; the same wording at `scripts/build-loop.sh:3065-3066`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a path added to a level 1 line; does not establish harm: a brief stored under `closed/` is a finished one, and no text asks the cycle to write such a path.
**Legibility-target:** for-author

The check looks in one folder only: `gate_git cat-file -e "$3:docs/working/briefs/$b"` (scripts/build-loop.sh:3100; the loop and `levels_kept()` continue to :3105 — read). LEVELS_AWK also accepts `Brief: docs/working/briefs/closed/NAME.md`. With that file on BASE, adding `Brief: docs/working/briefs/closed/2026-10-01-q.md` to a level 1 line printed `ok`; the same with a file directly in `briefs/` was refused. The precise version: "... only if BASE has no file of that name in docs/working/briefs/ itself (`closed/` is not looked at)". Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`.

**Evidence:** `scripts/build-loop.sh:3099-3103`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`

---

## Claim 11: "--land-cycle header: the merge "is judged against main by --cycle-diff's rules with these --answered, --file-answered, --migrated and --sorted values""

**Location:** `scripts/build-loop.sh:345-349`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shared rule function and a list the owner changed on main meanwhile; does not establish a conflicting merge of the list, which refuses as any conflict does.
**Legibility-target:** for-author

`cycle_rules` serves both modes and calls `"$LEVELS") levels_kept "$i" "$side" "$base" || bad=1` (scripts/build-loop.sh:3000; function continues to :3062 — read). The fifth bats case lands a cycle branch after the owner moved an item out of 1 on main, and the item stays out. Provenance: `timeout 580 bats test/scripts/priority-levels.bats`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0 (7 of 7), 2026-12-29T22:52:08-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/bats.log`.

**Evidence:** `scripts/build-loop.sh:2956-3062`, `test/scripts/priority-levels.bats:92-103`

---

## Claim 12: "--start header: "the brief under its level 1, or unlisted with a Q-NNN=go on its Applied: line and no hold or drop after it (both checked for --prompt too; the questions themselves are the caller's to check)"; and in dispatch, "its go is the last answer its Applied: line records""

**Location:** `scripts/build-loop.sh:669-672`, `scripts/build-loop.sh:2287`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers go, hold, drop and merged items in either order, for `--start`, and list refusals for `--prompt`; does not establish a brief with two `Applied:` lines (the last one is read) or one inside a fence (it is read too).
**Legibility-target:** for-author

Executed: `Q-1=go, Q-2=merged` starts; `Q-1=hold, Q-1=go` starts; `Q-1=go, Q-2=drop` is refused; no item is refused; `--prompt` refuses briefs under `new` and `dropped`. The code keeps the last item matching `=(go|hold|drop)` in `w` and exits on `w !~ /=go/` (`scripts/build-loop.sh:2288`, one line, read whole). Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`.

**Evidence:** `scripts/build-loop.sh:2273-2319`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`

---

## Claim 13: "levels_kept comment: "prints one refusal per line; one that ends in <TAB>old|open<TAB>BRIEF counts only if BASE has that brief's file, or if the file is open after the change. A list the base lacks is judged as if every line were new""

**Location:** `scripts/build-loop.sh:3063-3067`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two suffixes, side_blob's reading and a missing base list; the word "file" for `old` has the limit given in Claim 10b.
**Legibility-target:** for-author

An unreadable brief refuses, because `! side_blob ... || LC_ALL=C grep -q '^Status: *open' "$t.b" || continue` skips the refusal only when the read worked and found no open line (scripts/build-loop.sh:3101; loop read to :3103). The bats case for a first list counts five "is new under" refusals, and the proposed first list, all under New, prints `ok`. Provenance: `timeout 580 bats test/scripts/priority-levels.bats`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0 (7 of 7), 2026-12-29T22:52:08-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/bats.log`. Provenance: `timeout 400 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe2.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:53:40-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe2.log`.

**Evidence:** `scripts/build-loop.sh:3083-3105`, `scripts/build-loop.sh:2894-2903`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe2.log`

---

## Claim 14: "--check-level header, and "--check-level ... need a default branch found by name""

**Location:** `scripts/dev-cycle.sh:103-112`, `scripts/dev-cycle.sh:132`, `scripts/dev-cycle.sh:246`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five printed words, `all`, and the exit without a named default branch; does not establish speed.
**Legibility-target:** for-author

Printed: `go BRIEF 1`, `no BRIEF dropped`, `unlisted BRIEF`, `none BRIEF`, `skip BRIEF: WHY`; with no main or master: `--check-level needs a default branch (origin/HEAD, main or master); found none`, exit 1. Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`. Provenance: `timeout 580 bats test/scripts/priority-levels.bats`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0 (7 of 7), 2026-12-29T22:52:08-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/bats.log`.

**Evidence:** `scripts/dev-cycle.sh:246-272`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`

---

## Claim 15: "LEVELS_AWK comment: item form, title rule, printed fields, and what is bad ("Any line under a heading that is neither blank nor an item is bad ... or one above the first heading with a dated name")"

**Location:** `scripts/lib/dev-cycle-read.sh:1131-1141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines under headings, all named bad forms, and unfenced lines above the first heading; does not cover a dated name inside a closed fence above the first heading, which is passed over (the list then reads normally), nor FENCE_AWK's own `odd` and `unbalanced` lines, which the program can also print.
**Legibility-target:** for-author

A sub-heading and an HTML comment under `## 1, build` each gave `line 6 is not an item`. Above the first heading the rule is `cur == "" && dated($0) { bad("names a brief above the first heading") }` (scripts/lib/dev-cycle-read.sh:1159; program read to :1181), and only a dated name counts there, as the comment says. The 16 malformed cases in the bats file pass. Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`. Provenance: `timeout 580 bats test/scripts/priority-levels.bats`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0 (7 of 7), 2026-12-29T22:52:08-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/bats.log`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1131-1181`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`

---

## Claim 16: "check_level comment: the words for a brief, and for all: "ok all COUNT", then "LEVEL N BRIEF LINE" per item, in the file's order"

**Location:** `scripts/lib/dev-cycle-read.sh:1182-1187`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one brief, `all`, a closed path and an absent list; does not mention, and so does not claim, the `skip` for an argument that is not a brief path.
**Legibility-target:** for-author

`all` printed `ok all 8` and lines such as `1 1 docs/working/briefs/2026-10-01-x.md - **Beta**: b. Size: small.` and `2 1 - - a few words`, numbered per level in file order. Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1188-1205`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`

---

## Claim 17: "Steps 6 to 10, Riders and the final message on what each printed word does (go, no LEVEL, unlisted, none, skip)"

**Location:** `skills/dev-cycle/SKILL.md:862-864`, `skills/dev-cycle/SKILL.md:935-940`, `skills/dev-cycle/SKILL.md:1269`, `skills/dev-cycle/SKILL.md:1363-1400`, `skills/dev-cycle/SKILL.md:1696-1700`, `skills/dev-cycle/SKILL.md:1751`, `skills/dev-cycle/SKILL.md:1778`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers six cases traced through every step (listed, from before the list, written by hand, a failed check's fix brief, a rider, an item sent back to New) and each against the scripts; does not establish that a model running the skill follows it, nor how a level 1 item finished without any brief leaves the list (no step says).
**Legibility-target:** for-author

No two steps contradict. Listed: `go` starts it, a `no` is `held: STEM (level LEVEL)`, as `dispatch` refuses. From before the list: the question decides, "a no in either place is a no", and unlisted plus `Q-NNN=go` starts. By hand and fix brief: a New line, then `held: STEM (level new)` until moved. Sent back to New: step 7 exempts `new` from the merge stop and files a merge entry, and step 10 leaves it out of `taken back`. `skip`: no start, in the text and in code, while a merge goes ahead. One place is stricter in text than in code, as the header states: a brief listed under 1 with an unanswered or held old question starts by script, and only step 7 stops it. (Paraphrased — no quote available because the behavior spans seven passages.) The skill's pinned sentences pass. Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`. Provenance: `timeout 590 bats --jobs 8 test/scripts/build-loop-orchestrator.bats`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0 (82 of 82), 2026-12-29T22:54:07-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/orch.log`.

**Evidence:** `skills/dev-cycle/SKILL.md:916-957`, `skills/dev-cycle/SKILL.md:1363-1400`, `skills/dev-cycle/SKILL.md:1690-1700`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/orch.log`

---

## Claim 18: "What the cycle writes: every edit the skill asks for is one `--cycle-diff` lets land"

**Location:** `skills/dev-cycle/SKILL.md:1368-1374`, `skills/dev-cycle/SKILL.md:1378-1380`, `skills/dev-cycle/SKILL.md:1396`, `skills/dev-cycle/SKILL.md:1618`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ten edits run one at a time; does not cover removing the line of a brief that merged in this same iteration before main is merged into the worktree (BASE still reads it open, so that refuses; step 6 already leaves such a brief to the next iteration).
**Legibility-target:** for-author

All printed `ok`: a new brief's path added under 1 as the brief is written; a path under 2; a line taken out with its brief done, or set to dropped, and moved to `closed/`; a level 1 line sent back to New with changed text and its brief kept; a hand-written brief's New line; a fix brief's New line; a rider's New line removed; a session move with `--sorted`, alone and with a new brief; a line new to the list placed under 1 in session. Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`.

**Evidence:** `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`, `scripts/build-loop.sh:3069-3105`

---

## Claim 19: "Commit 1587a2d6: "Size: 381 code lines against main""

**Location:** commit 1587a2d6
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this commit's figure; does not establish the counting rule the author used, though the same count gives the two earlier commits' figures exactly.
**Legibility-target:** for-author

`git diff --numstat 69abd2ee 1587a2d6 -- scripts skills guides test hooks` adds up to 349 added and 33 removed, 382. The same count gives 358 at b83da449 and 379 at 69220125, as their messages say. The precise figure is 382 (paraphrased — no quote available because the figure is a sum over seven files).

**Evidence:** commits 1587a2d6, 69220125, b83da449

---

## Claim 20: "Commit caabb3e9: "All but the third fail on this commit""

**Location:** commit caabb3e9
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven cases at that commit; does not establish why each fails.
**Legibility-target:** for-author

At caabb3e9 cases 1, 2, 4, 5, 6 and 7 print `not ok` and case 3 prints `ok`. Provenance: `timeout 400 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe2.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:53:40-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe2.log`.

**Evidence:** `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe2.log`

---

## Claim 21: "Commit 69220125: the four changes its body lists (dated name malformed; no deletion of an open brief's line, no existing brief added under 1; last answer on Applied: counts; a line under New for a hand-written brief)"

**Location:** commit 69220125
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the final code and text for each; "existing brief" has the `closed/` limit in Claim 10b. b83da449's wider wording is a declined row (C15) and is not raised again.
**Legibility-target:** for-author

Each behaviour was run: see Claims 10a, 12, 15 and 18. Provenance: `timeout 300 bash /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.sh /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2 /workspace/.worktrees/wt-2026-12-29-priority-levels`, cwd /workspace/.worktrees/wt-2026-12-29-priority-levels, exit 0, 2026-12-29T22:52:48-08:00; output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`.

**Evidence:** `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r2/probe.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-29-priority-levels.md:249`): the settings text says only level 1 briefs fill the queue; the skill also counts briefs from before the list. Add them.
- **Claim 10b** (`scripts/build-loop.sh:291-293`, `:3065-3066`): "BASE does not have that brief's file" looks only in `docs/working/briefs/`, not `closed/`; a `closed/` path added under level 1 lands. Say so, or check both.
- **Claim 19** (commit 1587a2d6): 382 lines by the count the earlier commits used, not 381. The branch may only add commits, so nothing to fix.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** "a report saved to the output path below per the skill's format, and its verdict summary returned in your final message."
- **Answered:** all five groups of claims: the script headers and comments, the lib's comments, the skill's steps against each other and the scripts, the research doc and plan, the two guides and the commit messages.
- **Out of scope:** code quality and design; `docs/reviews/`; the declined rows C5 to C10 and C15; the wording and estimates of the 109 list lines beyond a look at those that hold a figure (none contradicted its roadmap item).
- **Escalate:** none needed. Claim 10b is a gap between text and code with no route the skill uses; security-reviewer may weigh it if it reads that rule anyway.
