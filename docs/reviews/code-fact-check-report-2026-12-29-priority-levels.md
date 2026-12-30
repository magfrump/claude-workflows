# Code Fact-Check Report

**Commit:** 1587a2d6
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-29-priority-levels
**Scope:** `main...HEAD` at 1587a2d6, docs/reviews/ left out (merged from the three replicate reports, most severe verdict wins)
**Checked:** 2026-12-29
**Total claims checked:** 38
**Summary:** 26 verified, 10 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable (the 15 submitted claims, 39 to 51, are apart: 13 verified, 2 mostly accurate)

---

## Claim 1: "Task status: in-progress (implementing)"

**Location:** `docs/working/plan-2026-12-29-priority-levels.md:5`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the plan's status line at 1587a2d6; does not establish what the plan should say after the merge.
**Legibility-target:** for-author

The branch's own research doc reads `in-progress (built, in review)` (`docs/working/research-2026-12-29-priority-levels.md:6`), and all five steps are committed. The plan still says implementing.

**Evidence:** `docs/working/plan-2026-12-29-priority-levels.md:5`, `docs/working/research-2026-12-29-priority-levels.md:6`

**Replicate verdicts:** r1=Stale · r2=— · r3=— · single-replicate detection

**Replicate annotations:** none

---

## Claim 2: "a typo in one line hides an item and the rest still starts | every unread line makes the file malformed"

**Location:** `docs/working/plan-2026-12-29-priority-levels.md:46`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines under a heading and lines above the first one; does not establish anything about lines inside a fence above the first heading beyond that they are skipped.
**Legibility-target:** for-author

True under a heading. Above the first heading a line that holds no dated brief name is passed over: `cur == "" || /^[ \t]*$/ { next }` (`scripts/lib/dev-cycle-read.sh:1160`). In the probe `- lost item: typed above`, placed above `## 1, build`, left `ok all 2` with no `skip`. The lib's comment (Claim 22) and the research doc's line 39 say "under a heading", which is right. Precise version: "every unread line under a heading, and one above them that names a dated brief".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1159-1161`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe3.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:55:06Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe3.log`

**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection

**Replicate annotations:** none

---

## Claim 3: "no path here matches the enforcement pattern in hooks/live-verify-gate.sh, and the unit is under 500 lines"

**Location:** `docs/working/plan-2026-12-29-priority-levels.md:52`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `enforcement` pattern and the code-line count; does not establish that a pre-mortem would find nothing.
**Legibility-target:** for-author

The pattern holds only `devcontainer-config/...` names and `^scripts/cc-mod-check\.sh$` (`hooks/live-verify-gate.sh:119`); the branch changes none of them. The count is 382.

**Evidence:** `hooks/live-verify-gate.sh:119`, E6 (pr-prep step 1a's count command with `main...HEAD`, cwd the worktree, exit 0, 2026-12-30T06:55Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/size.log`)

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers the pattern, the line count and the d6 list; does not establish whether another trigger for a pre-mortem applies." · r3: "Covers the changed-path list against the hook's stated set and the file lengths; does not establish the pre-mortem workflow's other triggers."

---

## Claim 4: "docs/roadmap.md is 1,372 lines and 248 KB; Next holds 3 items and Ideas 142 / No approve-STEM question is open today"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:15-16`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 69abd2ee and HEAD, whose roadmaps are the same; does not cover main's present copy (1,361 lines, 142 Ideas).
**Legibility-target:** for-author

The count gives 1372 lines, 247604 bytes, Next 3, Ideas 142. No open `approve-` heading is in the questions file at 69abd2ee, and the later-no brief there reads `Status: done` (paraphrased — no quote available because these are counts and an absence of matches).

**Evidence:** E5 (`python3 list.py` and `python3 left.py`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1`, exit 0, 2026-12-30T06:52Z to 06:55Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/counts.log`), `docs/roadmap.md`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers main's questions file and the briefs folder at the fork point 69abd2ee; does not establish later states of main." · r3: "Covers main at bab5f45d; does not establish the state at any later commit."

---

## Claim 5: "reads this text as 109 items; ... 145 in all. 108 are listed. 37 are left out ... 7 ... 11 ... 8 ... 3 ... 8"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:97-107`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, exact title matches and the sorting of the 37 into the five groups; does not establish each line's "what it changes" sentence, size or level, which the doc calls estimates.
**Legibility-target:** for-author

`--check-level all` on the proposed text prints `ok all 109`, every line `new`. Of the 109 titles, 105 match an Idea exactly, 3 a Next item and 1 a Now item. The 37 unmatched Ideas split 7, 11, 8, 3 and 8 as listed (paraphrased — no quote available because the split is read off a 37-line listing).

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`), E5 (`python3 list.py` and `python3 left.py`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1`, exit 0, 2026-12-30T06:52Z to 06:55Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/counts.log`)

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers every count, the source section of all 109 titles, and the sorting of the 37 omitted Ideas into the five groups; does not establish that the omitted "notes" hold nothing still open (the doc says that was not checked), nor the size and level estimates." · r3: "Covers the counts, the five groups' sizes and names, and the title match at 69abd2ee; does not establish each group's reason beyond a spot check (most "parked" ones carry the owner's answer), nor the sizes and suggested levels, which the doc calls estimates."

---

## Claim 6: "Without the file, a repo keeps its questions and every rule it has ... a build branch that would create the file is refused"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:20`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--check-level`, `--start` and `--check` with no list on main; does not establish the skill's behaviour when a session runs it.
**Legibility-target:** for-author

With no list, `--check-level` prints `none all`, `--start` prints `ok`, and a branch adding the file gets `deny ... A docs/working/priorities.md: one of the dev cycle's own files`. Dispatch has a branch for `skip`, `no` and `unlisted` only (`scripts/build-loop.sh:2284-2288`), so `none` passes on.

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`), E3 (`timeout 200 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/q.bats`, cwd the worktree, exit 0, 2026-12-30T06:53:40Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe2.log`), `scripts/build-loop.sh:2284-2288`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers the four consumers, creation of the file on a build branch, and dispatch with no list; does not establish that every other mode prints the same bytes as before in a repo with no list." · r3: "Covers dispatch without a list, the diff's other touched output, and the path rule that refuses a new file; does not establish how a model reads the skill without the file."

---

## Claim 7: "the gate refuses any change by the cycle to a level 1 line's text, even one the owner just moved in session ... `--sorted LEVEL:TITLE` ... so that "Zeta to 3" cannot land under 1"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:69-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines the base has; does not establish a text check for a line that is new to the list and named by `--sorted` (none exists; the skill has the final message quote it whole).
**Legibility-target:** for-author

The text rule comes before the `said` exemption: `$1 == "1" && was != "" && ox[$2] != $4 { no("changed its text under 1` (`scripts/build-loop.sh:3075`, one awk rule; whole program :3069-3082 read). Probe: `--sorted 1:Zeta` with changed text refused; the bats case refuses `--sorted 3:Zeta` for a line put under 1.

**Evidence:** `scripts/build-loop.sh:3069-3082`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2)

**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection

**Replicate annotations:** none

---

## Claim 8: "To hold an item, move its line: a note on it changes nothing."

**Location:** `docs/working/research-2026-12-29-priority-levels.md:122`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an owner's note typed at the end of a line that has a brief path; the sentence holds for a note before ` Brief:` or on a line with no brief.
**Legibility-target:** for-author

A note after the path makes the whole list malformed, so every start stops, not nothing. With `Brief: docs/working/briefs/2026-10-01-x.md (hold until Friday)` on a level 1 line the reader printed `skip ... line 5 names a brief other than as "Brief: docs/working/briefs/YYYY-MM-DD-NAME.md" at its end, so nothing in it is a go`. The path must end the line: `match($0, / Brief: *`?docs\/working\/briefs\/(closed\/)?[0-9a-z-]+\.md`?\.?$/)` (`scripts/lib/dev-cycle-read.sh:1164`). The how-to gives the "before any `Brief:` part" advice for Dropped only (`docs/working/research-2026-12-29-priority-levels.md:119`). It fails closed, and the final message names the line. Precise version: a note goes before any `Brief:` part, and it holds nothing.

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) ("note after Brief on level 1", "note no brief"), `scripts/lib/dev-cycle-read.sh:1164-1167`

**Replicate verdicts:** r1=Incorrect · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers each instruction against the reader, the gate and dispatch; does not establish the merge half in code: "its unmerged work does not merge" rests on the skill's step 7 alone, as the research doc says at line 255." · r3: "Covers the list and how-to text run through the real reader and gate; does not establish the model-side promises (which line the final message names, merges asking as before), nor each item's plain-language claim."

---

## Claim 9: "To take a go back, move the line out: nothing new starts on it, and its unmerged work does not merge."

**Location:** `docs/working/research-2026-12-29-priority-levels.md:116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the skill does for each heading a line can be moved to; does not establish a script refusal of the merge, which the doc says is not built.
**Legibility-target:** for-author

True for 2, 3 and Dropped. For a line moved to New the skill makes an exception: "but for `new`: no run starts, and a finished branch gets a merge entry" (`skills/dev-cycle/SKILL.md:936-937`), so that work merges on the owner's [1]. Precise version: under New, finished work comes to you as a merge question.

**Evidence:** `skills/dev-cycle/SKILL.md:935-939`, `docs/working/research-2026-12-29-priority-levels.md:116`

**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers each instruction against the reader, the gate and dispatch; does not establish the merge half in code: "its unmerged work does not merge" rests on the skill's step 7 alone, as the research doc says at line 255." · r3: "Covers the list and how-to text run through the real reader and gate; does not establish the model-side promises (which line the final message names, merges asking as before), nor each item's plain-language claim."

---

## Claim 10: "Keep one line per item and the five headings ... type "- a few words" under any heading. If the file cannot be read, nothing starts ... only your commit can fix it"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:114-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rest of the how-to text against the reader and `--cycle-diff`; does not cover 6a and 6b.
**Legibility-target:** for-author

`- a few words` reads as `new 1 - - a few words`. A malformed list prints `skip`, and `--start` refuses. A cycle commit that repairs a malformed base is refused: `its base copy: line 8 is not an item`. The how-to text itself passes the reader.

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`), E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`)

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers each instruction against the reader, the gate and dispatch; does not establish the merge half in code: "its unmerged work does not merge" rests on the skill's step 7 alone, as the research doc says at line 255." · r3: "Covers the list and how-to text run through the real reader and gate; does not establish the model-side promises (which line the final message names, merges asking as before), nor each item's plain-language claim."

---

## Claim 11: "In its Slots bullet, replace the sentence that starts "No loop starts until you answer its brief's approve-STEM entry" (it ends "until you answer [1].")"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:247`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sentence's presence and both ends; does not establish that the later-no build's edits have or have not landed.
**Legibility-target:** for-author

The sentence runs from `No loop starts` to ``until you answer `[1]`.`` (`docs/dev-cycle.md:41-44`).

**Evidence:** `docs/dev-cycle.md:39-48`

**Replicate verdicts:** r1=Verified · r2=— · r3=Verified

**Replicate annotations:** r3: "Covers the present wording of `docs/dev-cycle.md` on this branch; does not establish the wording after the owner makes the later-no build's edits, which lengthen this sentence's end (the research doc's item 4 warns of the overlap)."

---

## Claim 12: "Only level 1 briefs fill the queue."

**Location:** `docs/working/research-2026-12-29-priority-levels.md:249`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the queue rule in step 8; does not establish how a session counts.
**Legibility-target:** for-author

The skill says "the queue counts only level 1 briefs and those from before the list" (`skills/dev-cycle/SKILL.md:1377`). The proposed text's next sentence keeps the older route but does not say those briefs count. Precise version: "Only level 1 briefs, and those with an earlier question, fill the queue."

**Evidence:** `skills/dev-cycle/SKILL.md:1375-1377`, `docs/dev-cycle.md:44-48`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate

**Replicate annotations:** r2: "Covers the proposed settings sentence against the skill's step 8 and the present `docs/dev-cycle.md`; does not establish the text once the later-no build's own edits (Q-572) are pasted into the same bullet." · r3: "Covers the settings text against the skill's queue rule; does not establish how the queue is counted in practice (no script counts it)."

---

## Claim 13: "--start and --prompt refuse a brief outside level 1 (an unlisted one too, unless its Applied: line holds a go) ... a level 1 brief whose own question is on hold starts, unless the skill's go check stops it"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:255`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--start` for each case and, by reading, `--prompt`, which shares the chain; the unlisted go must be the last go, hold or drop on the line, as the script header says.
**Legibility-target:** for-author

A brief under New with an old go is refused (`holds it under new, not under 1`); an unlisted one with `Q-7=go, Q-9=drop` is refused; a level 1 brief with `Applied: Q-7=hold` starts.

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test e), `scripts/build-loop.sh:2284-2288`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers the `(level 1)` and `taken back: STEM` marks, the dispatch refusals and the stated gap; does not establish that a future cycle writes the marks." · r3: "Covers the marks the measure counts, what the two modes refuse and what is left; does not establish that the measure will be computable from real records."

---

## Claim 14: "No approve- or reapprove- entry is filed, but for a brief that already has one"

**Location:** `guides/owner-questions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 8; does not establish that `questions.sh check` enforces it.
**Legibility-target:** for-author

Step 8 says the same: "no `approve-STEM` or `reapprove-` entry is filed (but see "From before the list")" (`skills/dev-cycle/SKILL.md:1364`), and that a brief with one "keeps the question route until it closes" (`skills/dev-cycle/SKILL.md:1381-1382`).

**Evidence:** `skills/dev-cycle/SKILL.md:1363-1384`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers agreement with the skill's steps 7, 8 and 10; does not establish that a cycle follows it." · r3: "Covers agreement with the skill; does not establish agent behaviour."

---

## Claim 15: "the cycle gives the brief a line under ## New, not sorted, and you move it under ## 1, build, which is the go"

**Location:** `guides/parallel-sessions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a brief written by hand with no go entry; does not cover a brief that has one, which keeps its question.
**Legibility-target:** for-author

"An open brief that is `unlisted` and has no go entry (written by hand, say) gets its own line under New, with its path" (`skills/dev-cycle/SKILL.md:1370-1371`).

**Evidence:** `skills/dev-cycle/SKILL.md:1368-1374`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers a brief written by hand after the list exists, landing of its New line, and its start once under 1; does not cover a hand-written brief whose title is already on the list: a second line with that title makes the list malformed, so its line needs another title." · r3: "Covers a hand-written brief with no go entry; does not establish the case of a hand-written brief for an item the list already holds under the same title."

---

## Claim 16: "a line stands under a heading other than New ... Under 1 its text stays too, its order unless --sorted names it ... a line is deleted only if ... Deleting the file refuses, as does a copy the lib's LEVELS_AWK calls bad."

**Location:** `scripts/build-loop.sh:285-298`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every clause but the added-brief one (12b); "a line is deleted" is read under its sentence's "Outside New". A code fence, an unread copy or a mode other than 100644 also refuses, which the paragraph does not list.
**Legibility-target:** for-author

Each clause was run: moves, new lines, order, changed text, a brief changed or taken off, a deleted line with an open, done, dropped or moved brief, `--sorted` at the right and wrong level, and an unused one. Text under 2 may change, as the paragraph implies. The unreadable-brief case is read only: a failed `side_blob` falls through to the refusal (`scripts/build-loop.sh:3101`).

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`), E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test c), `scripts/build-loop.sh:3069-3105`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers each clause for both the base and the index copy, with an unused `--sorted` ignored; does not establish anything about lines under New, which may be deleted even when they hold an open brief (the header limits its deletion rule to "Outside New"), and the "Status: open" test is a line match that also counts such a line inside a fence." · r3: "Covers every clause, each by a passing test or probe; does not establish limits on a line under New (its text, brief and removal are free, as the header's "Outside New" implies), nor on text under 2, 3 or Dropped."

---

## Claim 17: "a brief is added to a line BASE has only if BASE does not have that brief's file"

**Location:** `scripts/build-loop.sh:291-293`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers level 1 lines and both places a brief can sit; does not establish harm: a closed brief that is not open is not dispatched.
**Legibility-target:** for-author

The check looks in one place: `gate_git cat-file -e "$3:docs/working/briefs/$b"` (`scripts/build-loop.sh:3100`). A brief BASE holds under `briefs/closed/` was added to a level 1 line and `--cycle-diff` printed `ok`. The comment on `levels_kept` ("counts only if BASE has that brief's file", `scripts/build-loop.sh:3065-3066`) has the same gap. Precise version: "that brief's file in docs/working/briefs/ itself (closed/ is not looked at)".

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test d), `scripts/build-loop.sh:3077`, `scripts/build-loop.sh:3100`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified

**Replicate annotations:** r2: "Covers a path added to a level 1 line; does not establish harm: a brief stored under `closed/` is a finished one, and no text asks the cycle to write such a path." · r3: "Covers every clause, each by a passing test or probe; does not establish limits on a line under New (its text, brief and removal are free, as the header's "Outside New" implies), nor on text under 2, 3 or Dropped."

---

## Claim 18: "judged against main by --cycle-diff's rules with these --answered, --file-answered, --migrated and --sorted values"

**Location:** `scripts/build-loop.sh:346-350`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the priority list's rule in the merge; does not re-check the header's other, unchanged clauses.
**Legibility-target:** for-author

Both modes call `cycle_rules`, which calls `levels_kept "$i" "$side" "$base"`. The branch's land case, where the owner moves an item on main meanwhile, lands with the owner's place kept.

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`) (case 5), `scripts/build-loop.sh:3000`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers the shared rule function and a list the owner changed on main meanwhile; does not establish a conflicting merge of the list, which refuses as any conflict does." · r3: "Covers the merge being judged against main, with an owner's move made meanwhile kept; does not establish a `--sorted` value given to `--land-cycle` itself by a run (the option loop and `SORTED` are shared, read only)."

---

## Claim 19: "the brief under its level 1, or unlisted with a Q-NNN=go on its Applied: line and no hold or drop after it (both checked for --prompt too ...) / its go is the last answer its Applied: line records"

**Location:** `scripts/build-loop.sh:669-672`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--start` by execution and `--prompt` by reading; "last answer" means the last go, hold or drop, since redispatch and merged items are passed over.
**Legibility-target:** for-author

`go, redispatch` starts, `hold, go` starts, `go, drop` and `go, hold` refuse, `redispatch` alone refuses. The chain has no MODE test on these lines (`scripts/build-loop.sh:2284-2288`).

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`) (case 6), E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test e), `scripts/build-loop.sh:2284-2288`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers go, hold, drop and merged items in either order, for `--start`, and list refusals for `--prompt`; does not establish a brief with two `Applied:` lines (the last one is read) or one inside a fence (it is read too)." · r3: "Covers levels 1, 3, New, unlisted, malformed and no list; does not establish a race between the check and a later push to main."

---

## Claim 20: "# From before the list: its go is the last answer its Applied: line records."

**Location:** `scripts/build-loop.sh:2287`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers go, hold and drop items in either order; does not establish that the recorded answer still matches the question, which this mode does not read.
**Legibility-target:** for-author

`for (i = 1; i <= n; i++) if (a[i] ~ / Q-[0-9]+=(go|hold|drop)[ \t\r]*$/) w = a[i]` keeps the last such item, and `exit w !~ /=go/` decides (`:2288`). Go then hold refuses; hold, go, redispatch starts.

**Evidence:** `scripts/build-loop.sh:2286-2288`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2)

**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection

**Replicate annotations:** none

---

## Claim 21: "LEVELS_DIFF_AWK prints one refusal per line; one that ends in "<TAB>old|open<TAB>BRIEF" counts only if ... A list the base lacks is judged as if every line were new."

**Location:** `scripts/build-loop.sh:3063-3067`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output form, the open filter and an absent base; the old filter's closed/ gap is 12b.
**Legibility-target:** for-author

`[[ "$c" != open ]] || ! side_blob ... || LC_ALL=C grep -q '^Status: *open' "$t.b" || continue` (`scripts/build-loop.sh:3101`) keeps the refusal only for an open or unread brief. With no base list, five sorted lines gave five `is new under` refusals, and an all-New list printed `ok`.

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`) (cases 3, 4), E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test b), `scripts/build-loop.sh:3083-3105`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers the two suffixes, side_blob's reading and a missing base list; the word "file" for `old` has the limit given in Claim 10b." · r3: "Covers both marks, the missing base and the return; does not establish a match with the brief reader's own `Status:` reading for fenced or odd briefs."

---

## Claim 22: "idea log, docs/working/watching.md, priorities.md and ... [and the loop prompt:] Never write ... docs/working/priorities.md"

**Location:** `scripts/build-loop.sh:503,2522`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a build branch that changes the file; does not establish a branch that creates or deletes it by a run (same path test, read only).
**Legibility-target:** for-author

The bats case gets `deny $BX M $L: one of the dev cycle's own files`; the rule is `cycle|settings) DENY="one of the dev cycle's own files" ;;` in `nrules` (excerpt; function read whole).

**Evidence:** `scripts/build-loop.sh:1650-1676`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`

**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection

**Replicate annotations:** none

---

## Claim 23: ""go BRIEF N" (level 1, in the owner's order), "no BRIEF LEVEL", "unlisted BRIEF", "none BRIEF" (no list) or "skip BRIEF: WHY""

**Location:** `scripts/dev-cycle.sh:103-107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each printed form, the default-branch read and the exits; does not cover the digest.
**Legibility-target:** for-author

All five forms were printed as written; the working tree's copy is not read; with no default branch by name it prints `--check-level needs a default branch (origin/HEAD, main or master); found none`, exit 1.

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`) (cases 1, 2), E3 (`timeout 200 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/q.bats`, cwd the worktree, exit 0, 2026-12-30T06:53:40Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe2.log`)

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers the five printed words, `all`, and the exit without a named default branch; does not establish speed." · r3: "Covers the printed words and the default-branch reading; does not establish `all`'s `none all` and `skip all: WHY`, which neither comment spells out."

---

## Claim 24: "TITLE is the bold text the line opens with, else what stands before its first ": " ... prints per item ... or one line "bad<TAB>WHY". Any line under a heading that is neither blank nor an item is bad, never passed over"

**Location:** `scripts/lib/dev-cycle-read.sh:1131-1141`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the title rule, the outputs and the malformed cases; does not establish that a brief path without a date is caught (`Brief: docs/working/briefs/foo.md` is accepted, and names no brief).
**Legibility-target:** for-author

Every "bad" case holds (the bats file runs 16 of them). Two outcomes are left out: a line with no `: ` has its whole text as title, since `else if (i = index(t, ": ")) t = substr(t, 1, i - 1)` (`:1169`) then changes nothing, which is the form the how-to tells the owner to type; and the program can also print `print "odd " odd " " oddwhy` or `print "unbalanced " fline` (`:1177-1178`), which both callers handle. Precise version: "else what stands before its first ": ", or the whole line", and "or one line bad, odd or unbalanced".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1142-1181`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, both cases ok, exit 1, 2026-12-30T06:53:25Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.log` (exit 1 comes with bats' "Executed 3 instead of expected 2 tests" warning, not from a failed case)

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate

**Replicate annotations:** r1: "Covers unfenced lines; does not hold for a dated name inside a code fence above the first heading, which is passed over, and a dated name means a year from 2000 to 2099." · r2: "Covers lines under headings, all named bad forms, and unfenced lines above the first heading; does not cover a dated name inside a closed fence above the first heading, which is passed over (the list then reads normally), nor FENCE_AWK's own `odd` and `unbalanced` lines, which the program can also print."

---

## Claim 25: "For all: "ok all COUNT", then "LEVEL N BRIEF LINE" per item"

**Location:** `scripts/lib/dev-cycle-read.sh:1182-1187`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `all` prints; does not concern the per-brief words, which match.
**Legibility-target:** for-author

For `all` it also prints `none all` with no list and `skip all: WHY` for a malformed one (`scripts/lib/dev-cycle-read.sh:1192-1195`); the comment gives those two words for a brief only. Precise version: "For all: none all, skip all: WHY, or ok all COUNT, then ...".

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test a), `scripts/lib/dev-cycle-read.sh:1188-1204`

**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers one brief, `all`, a closed path and an absent list; does not mention, and so does not claim, the `skip` for an argument that is not a brief path." · r3: "Covers each printed form; does not establish, because the comment does not say, that `all` prints `none all` or `skip all: WHY`, and that an argument that is no brief also gets a `skip`."

---

## Claim 26: "writable: ... priorities.md the owner's priority list (check_level)"

**Location:** `scripts/lib/dev-cycle-read.sh:252-257`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex and `--check-write`'s answer (also its header list, `scripts/dev-cycle.sh:28-31`); does not establish that every other prose list of the cycle's files names it.
**Legibility-target:** for-author

The pattern holds `(questions|questions-archive|idea-log|watching|priorities|roadmap-from-questions)` (`:257`); the probe's `--check-write` printed `ok docs/working/priorities.md`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:252-258`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2)

**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection

**Replicate annotations:** none

---

## Claim 27: "--check-level BRIEF prints go BRIEF N, no BRIEF LEVEL, unlisted, none ... or skip"

**Location:** `skills/dev-cycle/SKILL.md:1366-1367`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement of steps 6 to 10, riders and the final message with each other and the scripts for the seven kinds of brief asked about; does not establish how a session follows them.
**Legibility-target:** for-author

- Listed: step 7 calls its `go` the `keep`, step 10 starts it on `go`, the script on level 1.
- From before the list: step 10's first rule keeps `Q-NNN=go`; the script accepts it `unlisted`.
- By hand, or a health check's fix brief: a line under New (`skills/dev-cycle/SKILL.md:1370-1371`, `:1751`), so `no BRIEF new`.
- Sent back to New: no run, a finished branch gets a merge entry (`:936-937`), the `10.` line `held: STEM (level new)`.
- Rider: its line under New goes with the Idea; one that comes back gets a New line by step 6.
- `none` leaves the older rules; `skip` starts nothing in steps 7, 8, 10 and the script.

These are paraphrased — no quote available because each spans several steps.

**Evidence:** `skills/dev-cycle/SKILL.md:859-864`, `:935-940`, `:1363-1400`, `:1690-1699`, `:1749-1752`, `:1778`, `scripts/build-loop.sh:2284-2288`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers six cases traced through every step (listed, from before the list, written by hand, a failed check's fix brief, a rider, an item sent back to New) and each against the scripts; does not establish that a model running the skill follows it, nor how a level 1 item finished without any brief leaves the list (no step says)." · r3: "Covers the words and the malformed forms the tests name; does not establish that `unlisted` and `none` are printed bare (each is followed by the brief's path)."

---

## Claim 28: "[Steps 6 and 7] no such entry is filed ... Each new Next item or Idea then gets its line under New ... A `no` from `--check-level BRIEF` is a no ... but for `new` ... So too when it is `unlisted` with no go entry. On its `skip`, no run starts, but a merge goes ahead. A `go` is the `keep` of a brief with no go entry"

**Location:** `skills/dev-cycle/SKILL.md:862-864,935-940`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement of steps 6 and 7 with steps 8 and 10, the final message and the printed words, for a listed brief, one from before the list, one by hand, a fix brief and one sent back to New; does not establish how a session applies them, nor any script refusal of the merge half (none exists; the research doc says so).
**Legibility-target:** for-author

Each word lands the same way in the script: `no`, `skip` and `unlisted` without a recorded go all refuse a start (Claims 18, 17). Step 10 repeats it: `it starts only while `--check-level BRIEF`, run now,` / `prints `go`` (`skills/dev-cycle/SKILL.md:1696-1697`). Sent back to New reads `no BRIEF new`, so no run starts, its finished branch gets a merge entry, and it is not counted as taken back.

**Evidence:** `skills/dev-cycle/SKILL.md:927-956,1363-1384,1688-1699`

**Replicate verdicts:** r1=— · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers six cases traced through every step (listed, from before the list, written by hand, a failed check's fix brief, a rider, an item sent back to New) and each against the scripts; does not establish that a model running the skill follows it, nor how a level 1 item finished without any brief leaves the list (no step says)."

---

## Claim 29: "[The cycle may] take out a line whose brief is done or dropped"

**Location:** `skills/dev-cycle/SKILL.md:1370`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a brief that is done on main but not yet in the cycle's worktree; does not establish how often an iteration tries it.
**Legibility-target:** for-author

It lands when the cycle's own tree reads the brief as closed. For a self-merge or approved merge made in the same iteration it does not: the skill itself notes that such a brief `reads `done` only on main, WT's copy still reads` / ``Status: open`` (`skills/dev-cycle/SKILL.md:811-812`), so `--cycle-diff` printed `refuse ...: "beta" is gone from 1, and names no closed brief`; after main was merged into the worktree the same edit printed `ok`. The remedy step 9 gives (fix the change, or merge main in) recovers it. Precise version: "take out a line whose brief is done or dropped (one merged this iteration: the next iteration takes it out, as with its move to `closed/`)".

**Evidence:** `skills/dev-cycle/SKILL.md:810-815`, `scripts/build-loop.sh:3100-3102`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, both cases ok, exit 1, 2026-12-30T06:53:25Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.log` (exit 1 comes with bats' "Executed 3 instead of expected 2 tests" warning, not from a failed case)

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate

**Replicate annotations:** r1: "Covers every list edit steps 6 to 10 ask for; does not cover the record edit in claim 21." · r2: "Covers ten edits run one at a time; does not cover removing the line of a brief that merged in this same iteration before main is merged into the worktree (BASE still reads it open, so that refuses; step 6 already leaves such a brief to the next iteration)."

---

## Claim 30: "The cycle may send any line back there, add ` Brief: PATH` at a line's end as it writes that brief ... gets its own line under New, with its path ... [an owner's words] the cycle writes at once, the line's text unchanged"

**Location:** `skills/dev-cycle/SKILL.md:1368-1374`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether `--cycle-diff` lets each of these edits land, at levels 1 and 2 and under New, a rider's line taken from New and a dropped brief's line included; does not establish adding a path in a later change than the brief itself, which level 1 refuses.
**Legibility-target:** for-author

Probes, all `ok`: Beta sent back with new text and its brief; a new brief and its path in one change on a level 1 and a level 2 line; a new brief's path on a line moved with `--sorted 1:Zeta`; a line new to the list with `--sorted`; a reorder with `--sorted`; a New line deleted; a line deleted as its brief is set to dropped and moved to `closed/` (paraphrased — no quote available because these are fourteen probe lines, kept in the logs).

**Evidence:** `scripts/build-loop.sh:3069-3105`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2); `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, both cases ok, exit 1, 2026-12-30T06:53:25Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe2.log` (exit 1 comes with bats' "Executed 3 instead of expected 2 tests" warning, not from a failed case); `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe3.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:55:06Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe3.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r1: "Covers every list edit steps 6 to 10 ask for; does not cover the record edit in claim 21." · r2: "Covers ten edits run one at a time; does not cover removing the line of a brief that merged in this same iteration before main is merged into the worktree (BASE still reads it open, so that refuses; step 6 already leaves such a brief to the next iteration)."

---

## Claim 31: "In place of Now and Next items, take level 1 from the top ... sends the line back to New ... A brief with an `approve-STEM` entry gets no line and keeps the question route until it closes ... under 1 it still waits for its entry's go"

**Location:** `skills/dev-cycle/SKILL.md:1375-1384`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers agreement with step 10 and what the scripts allow; does not establish that a script holds a level 1 brief for its older question's go (`--start` starts it, as the header and research doc say).
**Legibility-target:** for-author

Step 10's first bullet keeps `every run of a brief with an `approve-STEM`` / `or `reapprove-` entry` on its `Q-NNN=go` (`skills/dev-cycle/SKILL.md:1690-1692`), and the list bullet is limited to `a brief with no such entry` (`:1696`). An unlisted brief with a recorded go starts (`[w unlisted go] rc=0 ok`).

**Evidence:** `skills/dev-cycle/SKILL.md:1339-1384,1688-1699`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2)

**Replicate verdicts:** r1=— · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers six cases traced through every step (listed, from before the list, written by hand, a failed check's fix brief, a rider, an item sent back to New) and each against the scripts; does not establish that a model running the skill follows it, nor how a level 1 item finished without any brief leaves the list (no step says)."

---

## Claim 32: "[Riders] nor stands on the priority list anywhere but under New ... delete it from Ideas in the same edit (and its line under New)"

**Location:** `skills/dev-cycle/SKILL.md:1392-1396`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the edit lands; does not establish title matching between the two files (no script compares them; declined as C8).
**Legibility-target:** for-author

The deletion rule skips New: `if (!(k in here) && ol[k] != "new")` (`scripts/build-loop.sh:3082`); the probe's `[delete New line] rc=0 ok`.

**Evidence:** `scripts/build-loop.sh:3082`; `timeout 300 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels` (each case in its own throwaway repo), exit 1, 2026-12-30T06:52:43Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/probe.log` (exit 1 is a `cp` into a folder the probe itself had emptied, after the lines used here; the rest was re-run as probe2)

**Replicate verdicts:** r1=— · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers ten edits run one at a time; does not cover removing the line of a brief that merged in this same iteration before main is merged into the worktree (BASE still reads it open, so that refuses; step 6 already leaves such a brief to the next iteration)."

---

## Claim 33: "[Step 9] `--sorted LEVEL:TITLE` for each item the owner placed in session ... LEVEL (1, 2, 3 or dropped) ... [refuses] a priority list sorted by the cycle, or malformed ... `--land-cycle --main M`, with the same ... and `--sorted`"

**Location:** `skills/dev-cycle/SKILL.md:1618,1637,1654`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the option's values and the refusals; does not establish that the list is complete (it leaves out a deleted list, which the header has).
**Legibility-target:** for-author

The option takes `^(1|2|3|dropped):[^[:space:]]` and the bats case shows exit 1 for an empty value, `Zeta`, `4:Zeta`, `new:Zeta` and `1:`.

**Evidence:** `scripts/build-loop.sh:925-940,3069-3105`; `timeout 550 bats test/scripts/priority-levels.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-priority-levels`, exit 0, 2026-12-30T06:51:52Z, output `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r3/bats.log`

**Replicate verdicts:** r1=— · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers ten edits run one at a time; does not cover removing the line of a brief that merged in this same iteration before main is merged into the worktree (BASE still reads it open, so that refuses; step 6 already leaves such a brief to the next iteration)."

---

## Claim 34: "One the owner has moved out of level 1 since it started ... is named once on the 7. line as taken back: STEM"

**Location:** `skills/dev-cycle/SKILL.md:1698-1699`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when that line can land; does not establish that a session would write it late.
**Legibility-target:** for-author

The rule stands in step 10, which runs after step 9 has landed the record. From then on the `7.` line is fixed: `return l !~ /^(9\. land|10\. dispatch):/` (`scripts/build-loop.sh:2821`). Adding `taken back: STEM` to a landed `7.` line printed `refuse ... the base's last block ... changed other than its 9. land: and 10. dispatch: lines`, while the same edit to `10.` printed `ok`. It lands when step 7 writes it. Step 7's go check does not mention it. Precise version: "step 7 names it once on the `7.` line; one first seen in step 10 waits for the next iteration's".

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test f), `scripts/build-loop.sh:2810-2836`, `skills/dev-cycle/SKILL.md:1690-1699`

**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers six cases traced through every step (listed, from before the list, written by hand, a failed check's fix brief, a rider, an item sent back to New) and each against the scripts; does not establish that a model running the skill follows it, nor how a level 1 item finished without any brief leaves the list (no step says)." · r3: "Covers one outcome for each printed word but `none`, for which the bullet does not apply, and the fix brief's route; does not establish order between a fix brief under 1 and a lower N beyond the text's own "first the fix brief"."

---

## Claim 35: "The cycle can no longer delete the line of an open brief"

**Location:** `commit 69220125`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message's sentence on deletion; its other sentences match the code, with 12b's gap on "an existing brief".
**Legibility-target:** for-author

It still can under New: the rule skips those lines (`ol[k] != "new"`, `scripts/build-loop.sh:3082`), and deleting the New line of an open brief printed `ok`. The header says "Outside New". The next iteration would give such a brief a New line again. A commit message cannot be changed on this branch.

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test c), `scripts/build-loop.sh:3082`

**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate

**Replicate annotations:** r2: "Covers the final code and text for each; "existing brief" has the `closed/` limit in Claim 10b. b83da449's wider wording is a declined row (C15) and is not raised again." · r3: "Covers this message's sentences on deletion, added briefs and dispatch; does not establish its closing notes on the skill's go check beyond Claim 24."

---

## Claim 36: "Size: 381 code lines against main"

**Location:** `commit 1587a2d6`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at 1587a2d6; the messages of 69220125 (379) and b83da449 (358) match.
**Legibility-target:** for-author

pr-prep step 1a's command prints 382, one more. Both are under the 400-line cap.

**Evidence:** E6 (pr-prep step 1a's count command with `main...HEAD`, cwd the worktree, exit 0, 2026-12-30T06:55Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/size.log`), `workflows/pr-prep.md:86-93`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate

**Replicate annotations:** r2: "Covers this commit's figure; does not establish the counting rule the author used, though the same count gives the two earlier commits' figures exactly." · r3: "Covers the three size lines on this branch; does not establish the review cost they stand for."

---

## Claim 37: "All but the third fail on this commit: nothing reads the list yet, so its allowed edits pass."

**Location:** `commit caabb3e9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven cases at that commit; does not establish that each fails for the intended reason.
**Legibility-target:** for-author

On an export of caabb3e9 cases 1, 2, 4, 5, 6 and 7 are `not ok` and case 3 is `ok`.

**Evidence:** E4 (`timeout 300 bats test/scripts/priority-levels.bats`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/old`, an export of caabb3e9, exit not kept: piped, six cases `not ok`, 2026-12-30T06:53:38Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/caabb3e9-bats.log`)

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified

**Replicate annotations:** r2: "Covers the seven cases at that commit; does not establish why each fails." · r3: "Covers the red run at caabb3e9, and the other messages by reading the diff; does not establish the full suite, which was not run. b83da449's two wide phrases are declined as C15 and are not raised again."

---

## Claim 38: "build branches and in-cycle fixes may not touch it / --start still does not read the question itself for a level 1 brief"

**Location:** `commits 3986319a, 56a2cd27, 2a2d4326, 69b09af0, 1587a2d6, ef340c43 and the notes of 69220125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the remaining behaviour the messages state; b83da449's wide wording is the declined row C15 and is not raised again.
**Legibility-target:** for-author

`--check` denies the file on a build branch, `--check-fix` prints `skip ... one of the cycle's own files`, and a level 1 brief with a hold on its `Applied:` line starts.

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`), E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`), E3 (`timeout 200 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/q.bats`, cwd the worktree, exit 0, 2026-12-30T06:53:40Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe2.log`)

**Replicate verdicts:** r1=Verified · r2=— · r3=Verified

**Replicate annotations:** r3: "Covers the red run at caabb3e9, and the other messages by reading the diff; does not establish the full suite, which was not run. b83da449's two wide phrases are declined as C15 and are not raised again."

---

## Submitted Claims

## Claim 39: "--start and --prompt refuse a brief whose well-formed line, with its right path, stands under 3."

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:2285-2286`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a well-formed line under 3 for both modes (and 2, dropped and New for --start); does not establish that the questions route's answers are checked, nor that a list moved after the read stops a run already started.

The refusing branch does not test MODE:

```bash
# scripts/build-loop.sh:2286
elif [[ "$lv" == no\ * ]]; then x="the owner's priority list ($LEVELS) holds it under ${lv##* }, not under 1"
```
(excerpt ends :2286; enclosing dispatch() continues to :2319 — read)

Both runs printed "holds it under 3, not under 1" with exit 2, and no worktree was made. Control: with the line moved under 1, --prompt printed `ok`, exit 0.

Run: `timeout 300 bash disp.sh > logs/dispatch.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:04:36Z.

**Evidence:** `scripts/build-loop.sh:2273-2319`, `scripts/lib/dev-cycle-read.sh:1188-1204`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/dispatch.log`

---

## Claim 40: "--start refuses an unlisted brief that has no Applied: line."

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:2288`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a brief with no Applied: line while a well-formed list exists; does not establish that a go on an Applied: line is the owner's or the newest one (see 49b).

With no Applied: line the awk's `w` stays empty, so `END { exit w !~ /=go/ }` (scripts/build-loop.sh:2288) exits 1 and the refusal is set. The run refused with "does not hold it, and its Applied: line holds no go", exit 2, and no branch was left.

Run: `timeout 300 bash disp.sh > logs/dispatch.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:04:36Z.

**Evidence:** `scripts/build-loop.sh:2287-2288`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/dispatch.log`

---

## Claim 41: "--land-cycle refuses when the owner puts an item under 3 on main while the cycle has it under 1 with --sorted 1:TITLE."

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:3092-3093`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a cycle branch that moved an item from New to 1 while main moved the same title to 3, with and without --sorted; does not establish a refusal once main is merged into HEAD keeping the cycle's place and --sorted is passed again (that lands), or when the owner also retitles the line (not run).

The merge holds the title twice, and the reader's `bad` line is refused:

```bash
# scripts/build-loop.sh:3093
bad$'\t'*) echo "refuse $LEVELS: its $s copy: ${w#*$'\t'}"; return 1 ;;
```
(excerpt ends :3093; enclosing levels_kept() continues to :3105 — read)

The run printed `its merge copy: line 12 lists "Zeta" again (line 4)`, exit 2. Two neighbouring cases, for the residue: an item already under 1 on the base and left there by the cycle lands under the owner's 3 (no refusal, the owner's move wins); after main is merged into HEAD with the item kept under 1, the land refuses without --sorted ("moved from 3 to 1") and lands with --sorted 1:Zeta.

Run: `timeout 300 bash cyc.sh > logs/cycle.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:30Z.

**Evidence:** `scripts/build-loop.sh:3083-3105`, `scripts/build-loop.sh:3225-3232`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle.log`

---

## Claim 42: "--sorted 1:TITLE does not excuse a changed text on a line already under 1."

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:3075`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers changes of wording, size, title case and appended text on a line that is under 1 on both sides, in --cycle-diff, and one in --land-cycle; does not establish anything for text changed under 2, 3 or dropped, or for the brief itself growing.

The text rule ends with `next` before the `said` rule is reached:

```awk
# scripts/build-loop.sh:3075
$1 == "1" && was != "" && ox[$2] != $4 { no("changed its text under 1, which the owner read as a go" back); next }
# scripts/build-loop.sh:3078
($1, $2) in said || $1 == "new" { next }
```

Five edits, plus one that also moved the line up, were each refused with exit 2 under --sorted for that title; the last was refused by --land-cycle too.

Run: `timeout 300 bash cyc.sh > logs/cycle.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:30Z.

**Evidence:** `scripts/build-loop.sh:3069-3082`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle.log`

---

## Claim 43: "a list that is a symlink reads as skip on main, and --cycle-diff refuses it in the index."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/dev-cycle-read.sh:1192-1193`, `scripts/build-loop.sh:3086-3087`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a mode 120000 entry on main and in the index (with a regular, absent or symlinked main copy); does not establish the executable or gitlink modes by a run, or a symlinked parent directory.

`main_file` fails on any entry that is not a blob and check_level prints `echo "skip $a: $FILE_WHY"` (scripts/lib/dev-cycle-read.sh:1193). The other side is `cyc_blob`: `[[ "$1" == 100644 ]] && gate_git cat-file blob "$2" > "$3"` (scripts/build-loop.sh:2862).

--check-level printed `skip ... docs/working/priorities.md is not a regular file on the default branch` for a brief and for `all`; --start refused with the same words, exit 2. --cycle-diff printed "a side is not a regular file (mode 100644), or could not be read", exit 2, in all three index cases.

Run: `timeout 300 bash cyc.sh > logs/cycle.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:30Z.

**Evidence:** `scripts/lib/dev-cycle-read.sh:603-618`, `scripts/lib/dev-cycle-read.sh:1188-1204`, `scripts/build-loop.sh:2860-2863`, `scripts/build-loop.sh:3083-3087`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle.log`

---

## Claim 44: "the brief lookups in levels_kept run only for lines the comparison printed, so an unchanged or merely extended list costs no lookup per item."

**Submitted by:** performance-reviewer
**Location:** `scripts/build-loop.sh:3083-3105`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git process counts for lists of 5 and 400 briefed lines, unchanged and with one line added under New; does not establish awk time over the list, and a line under 1 that gains a new brief's path is a printed line, so it does cost one lookup.

The lookups stand only in the loop over the comparison's output:

```bash
# scripts/build-loop.sh:3099-3103
while IFS=$'\t' read -r w c b; do
  [[ "$c" != old ]] || gate_git cat-file -e "$3:docs/working/briefs/$b" 2>/dev/null || continue
  [[ "$c" != open ]] || ! side_blob "$3" "docs/working/briefs/$b" "$t.b" || LC_ALL=C grep -q '^Status: *open' "$t.b" || continue
  echo "refuse $LEVELS: $w"; bad=1
done < "$t.w"
```

Through a PATH shim, 5 and 400 lines gave the same counts: 20 git calls unchanged and 21 extended, none naming a brief. Three lines gaining a brief path made 3 lookups.

Run: `timeout 400 bash cyc2.sh > logs/cycle2.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:44Z.

**Evidence:** `scripts/build-loop.sh:3083-3105`, `scripts/build-loop.sh:2897-2903`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle2.log`

---

## Claim 45: "dispatch reads the list after the cheaper state, cap and branch checks."

**Submitted by:** performance-reviewer
**Location:** `scripts/build-loop.sh:2279-2288`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of the checks and that a refusal by state never reads the list; does not establish that the whole refused run is cheap (status_fields has already run: 31 git calls for a done brief, 35 for one that reaches the list).

The state, cap and branch tests compare strings already in STATUS, in earlier arms of the same if chain: `elif [[ "${STATUS[state]}" != open ]]` (scripts/build-loop.sh:2281) comes before `elif lv="$(check_level "$a")"; [[ "$lv" == skip\ * ]]` (scripts/build-loop.sh:2285).

With a malformed list on main, a done brief, one at the cap, --start with the branch present and --prompt with it absent each gave its own reason, not the list's. A PATH shim counted 0 git calls naming the list for the done brief and 2 for the open one.

Run: `timeout 300 bash disp.sh > logs/dispatch.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:04:36Z.

**Evidence:** `scripts/build-loop.sh:2273-2288`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/dispatch.log`

---

## Claim 46: "both scripts read the list only through LEVELS_AWK, and levelkey is the only title normaliser (reader, comparison and --sorted)."

**Submitted by:** architecture-review
**Location:** `scripts/lib/dev-cycle-read.sh:1144-1179`, `scripts/build-loop.sh:3069-3098`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every use of the list's path and of levelkey in scripts/ and hooks/; does not establish that --sorted accepts every spelling of a title (the reader takes the bold marks off before levelkey, --sorted does not), or how the skill's reader, an agent, reads the file.

There are two parses of the content: `main_file "$LEVELS" "$LEVELS_AWK"` (scripts/lib/dev-cycle-read.sh:1192) and `awk "$FENCE_AWK$LEVELS_AWK" "$t.$s"` (scripts/build-loop.sh:3090). levelkey is defined once (scripts/lib/dev-cycle-read.sh:1144) and called at `k = levelkey(t)` (scripts/lib/dev-cycle-read.sh:1170) and `said[substr($0, 1, i - 1), levelkey(substr($0, i + 1))] = 1` (scripts/build-loop.sh:3072); the comparison uses the reader's own second field, `$2`. No other script or hook names the file (paraphrased — no quote available because the claim is about absence; the grep is in grep.log).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1142-1204`, `scripts/build-loop.sh:3069-3098`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/grep.log`

---

## Claim 47: "adding priorities there [writable()] is what makes a build branch that touches the file refused; no second protected-path list was needed."

**Submitted by:** architecture-review
**Location:** `scripts/lib/dev-cycle-read.sh:256-258`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers --check on a Policy: review branch that modifies the file, against the same script with the word taken out; does not establish a self-merge brief, a deletion or another-case spelling by a run (all go through the same nrules).

`elif writable "$1"; then TRUTH_WHY="cycle"` (scripts/lib/dev-cycle-read.sh:1015) feeds `cycle|settings) DENY="one of the dev cycle's own files" ;;` (scripts/build-loop.sh:1665) in nrules.

At 1587a2d6 --check printed `deny ... M docs/working/priorities.md: one of the dev cycle's own files`, exit 2. A copy that differs only by `priorities|` removed from writable() printed `ok`, exit 0, so that word alone makes the refusal.

Run: `timeout 400 bash cyc2.sh > logs/cycle2.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:44Z.

**Evidence:** `scripts/lib/dev-cycle-read.sh:256-258`, `scripts/lib/dev-cycle-read.sh:1008-1020`, `scripts/build-loop.sh:1649-1675`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle2.log`

---

## Claim 48: "--cycle-diff and --land-cycle apply the same levels_kept rule."

**Submitted by:** architecture-review
**Location:** `scripts/build-loop.sh:2887`, `scripts/build-loop.sh:3232`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shared call and equal verdicts on ten edits with main unmoved; does not establish equal results when main has moved, since the bases differ (merge base and index against main and the merge), as claim 41 shows.

Both call one function: `cycle_rules "$base" index` (scripts/build-loop.sh:2887) and `cycle_rules "$MAIN_SHA" merge || return 1` (scripts/build-loop.sh:3232), whose one list arm is `"$LEVELS") levels_kept "$i" "$side" "$base" || bad=1; continue ;;` (scripts/build-loop.sh:3000).

Ten edits (seven refused, three passed) gave the same result in both modes, the refusals word for word but for "index copy" against "merge copy".

Run: `timeout 400 bash cyc2.sh > logs/cycle2.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:44Z.

**Evidence:** `scripts/build-loop.sh:2865-2888`, `scripts/build-loop.sh:2956-3062`, `scripts/build-loop.sh:3205-3245`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle2.log`

---

## Claim 49a: "--start agrees with step 10 of skills/dev-cycle/SKILL.md for ... no ... and skip, and a repo with no list (none) dispatches as before."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/build-loop.sh:2285-2288`, `skills/dev-cycle/SKILL.md:1690-1699`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers no (new), skip (with a recorded go too) and none, compared for none with the script at 69abd2ee; does not establish the 10. line's wording, which the cycle writes, or that step 10's own no-list rules are enforced by the script (they are not, before or after).

Step 10 starts a listed brief "only while `--check-level BRIEF`, run now, prints `go`" (skills/dev-cycle/SKILL.md:1696-1697), and --start refused `no ... new` and `skip` with exit 2. With no list, --start printed `ok`, exit 0, at 1587a2d6 and at the merge base 69abd2ee alike, for a brief with no recorded go.

Run: `timeout 300 bash disp.sh > logs/dispatch.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:04:36Z.

**Evidence:** `scripts/build-loop.sh:2285-2288`, `skills/dev-cycle/SKILL.md:1690-1699`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/dispatch.log`

---

## Claim 49b: "--start agrees with step 10 of skills/dev-cycle/SKILL.md for go ... unlisted ..."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/build-loop.sh:2285-2288`, `skills/dev-cycle/SKILL.md:1690-1699`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers go and unlisted for briefs with and without an approve-STEM or reapprove- entry; does not establish that a cycle following the skill would ever make the looser call.

They agree for a brief with no such entry: `go` starts, `unlisted` is refused. They differ for a brief that has one. Step 10 says "every run of a brief with an `approve-STEM` or `reapprove-` entry, starts only when ... its `Applied:` line holds its newest such entry's `Q-NNN=go`" (skills/dev-cycle/SKILL.md:1690-1692). On `go`, no arm of the chain reads the Applied: line (scripts/build-loop.sh:2285-2288), so --start printed `ok`, exit 0, for a level 1 brief with `Applied: Q-7=hold` and for one with Q-7 asked and unanswered. On `unlisted`, it printed `ok` with `Applied: Q-7=go` while a newer Q-9 was asked and unanswered, since the script cannot tell which ID is the newest go entry.

The script's header gives this to the caller: "the questions themselves are the caller's to check" (scripts/build-loop.sh:672). Precise version: --start never starts what step 10's list rule refuses; for a brief that has a go entry, step 10 is stricter and the caller applies it.

Run: `timeout 300 bash disp.sh > logs/dispatch.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:04:36Z.

**Evidence:** `scripts/build-loop.sh:666-673`, `scripts/build-loop.sh:2285-2288`, `skills/dev-cycle/SKILL.md:1690-1699`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/dispatch.log`

---

## Claim 50a: "--cycle-diff accepts: a move into level 1 with its new brief's path added in the same change; ... a drop said in session; a brief closed as dropped, moved to closed/, and its line removed in one change."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/build-loop.sh:3069-3105`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three cases, the first with --sorted 1:TITLE and the second with --sorted dropped:TITLE; does not establish acceptance without those options (both refuse), or of a line whose text changes in the same move.

The added path is excused by `[[ "$c" != old ]] || gate_git cat-file -e "$3:docs/working/briefs/$b" 2>/dev/null || continue` (scripts/build-loop.sh:3100), as the base lacks the new brief. The removed line is excused at scripts/build-loop.sh:3101, where `side_blob` gives an empty file for the path moved away, so `grep -q '^Status: *open'` finds nothing.

All three printed `ok`, exit 0 (the closed case with one line under 1 and one under 3). Controls: the first two without --sorted, and a line removed with its brief left open, were refused with exit 2.

Run: `timeout 400 bash cyc2.sh > logs/cycle2.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:44Z.

**Evidence:** `scripts/build-loop.sh:3069-3105`, `scripts/build-loop.sh:2897-2903`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle2.log`

---

## Claim 50b: "--cycle-diff accepts ... a reorder of two level 1 lines, whichever --sorted names."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/build-loop.sh:3081`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a swap of two neighbouring lines and of the first and third of three; does not establish longer lists or several moves at once.

True for neighbours: naming either line printed `ok`. Not true when a line stands between the two. The order rule skips only a named line and compares every other with the last unnamed one:

```awk
# scripts/build-loop.sh:3081
$1 == "1" { if (oi[$2] < last) no("is out of the owner" q "s order under 1"); else last = oi[$2] }
```

Swapping the first and third of three lines was refused, exit 2, with only the first named ("alpha" is out of order) and with only the third named ("beta" is); naming both passed. Precise version: a swap of two neighbouring lines passes whichever is named; otherwise name each line that moved.

Run: `timeout 400 bash cyc2.sh > logs/cycle2.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:44Z.

**Evidence:** `scripts/build-loop.sh:3069-3082`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle2.log`

---

## Claim 51: "check_level comment: "less any closed/" matches what --check-level all prints."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/lib/dev-cycle-read.sh:1186-1187`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the BRIEF field of all for a line that names a closed/ path; does not establish the single-brief form, which echoes the argument as given, closed/ included.

The comment reads "(BRIEF its path in docs/working/briefs/, less any closed/, or "-")" (scripts/lib/dev-cycle-read.sh:1186-1187). The reader keeps only the file name, `sub(/.*\//, "", b)` (scripts/lib/dev-cycle-read.sh:1165), and check_level puts back `b="docs/working/briefs/$b"` (scripts/lib/dev-cycle-read.sh:1200).

For a line ending `Brief: docs/working/briefs/closed/2026-10-01-x.md`, all printed `1 1 docs/working/briefs/2026-10-01-x.md - **Beta**: ...`; a line with no brief printed `-`.

Run: `timeout 400 bash cyc2.sh > logs/cycle2.log 2>&1`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s`, exit 0, 2026-12-30T07:05:44Z.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1147-1204`, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3s/logs/cycle2.log`

---

## Claims Requiring Attention

### Incorrect
- **Claim 8**: "To hold an item, move its line: a note on it changes nothing."

### Stale
- **Claim 1**: "Task status: in-progress (implementing)"

### Mostly Accurate
- **Claim 2**: "a typo in one line hides an item and the rest still starts | every unread line makes the file malformed"
- **Claim 9**: "To take a go back, move the line out: nothing new starts on it, and its unmerged work does not merge."
- **Claim 12**: "Only level 1 briefs fill the queue."
- **Claim 17**: "a brief is added to a line BASE has only if BASE does not have that brief's file"
- **Claim 24**: "TITLE is the bold text the line opens with, else what stands before its first ": " ... prints per item ... or one line "bad<TAB>WHY". Any line under a heading 
- **Claim 25**: "For all: "ok all COUNT", then "LEVEL N BRIEF LINE" per item"
- **Claim 29**: "[The cycle may] take out a line whose brief is done or dropped"
- **Claim 34**: "One the owner has moved out of level 1 since it started ... is named once on the 7. line as taken back: STEM"
- **Claim 35**: "The cycle can no longer delete the line of an open brief"
- **Claim 36**: "Size: 381 code lines against main"

### Unverifiable
- None.

## Escalations

- `skills/dev-cycle/SKILL.md:1698` and `scripts/lib/dev-cycle-read.sh:1182` (r1, to api-consistency-reviewer): the `taken back: STEM` mark's step, and the outputs of `all`.
- `scripts/build-loop.sh:291-293` (r2, to security-reviewer): a brief under `closed/` can be added to a level 1 line.

## Verdict stability

32 clusters had more than one replicate; 24 agreed and 8 did not, an agreement rate of 75%. The disagreements:

- Claim 8: r1=Incorrect, r2=Verified, r3=Verified
- Claim 9: r1=Mostly accurate, r2=Verified, r3=Verified
- Claim 17: r1=Mostly accurate, r2=Mostly accurate, r3=Verified
- Claim 24: r1=Verified, r2=Verified, r3=Mostly accurate
- Claim 25: r1=Mostly accurate, r2=Verified, r3=Verified
- Claim 29: r1=Verified, r2=Verified, r3=Mostly accurate
- Claim 34: r1=Mostly accurate, r2=Verified, r3=Verified
- Claim 35: r1=Mostly accurate, r2=Verified, r3=Mostly accurate
