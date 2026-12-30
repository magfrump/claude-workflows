# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-29-priority-levels`)
**Commit:** 1587a2d6
**Scope:** full branch, `git diff main...HEAD` on `feat/priority-levels` (`docs/reviews/` left out)
**Checked:** 2026-12-29
**Total claims checked:** 28
**Summary:** 19 verified, 7 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

Sub-claims are counted one by one. No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and none here qualifies for one. Execution logs are in the scratch directory, not under `docs/reviews/`, since the run may change no repo file but this one. E2's exit 1 is bats' own count warning (the probes print lines that start with "ok"); its six cases passed.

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

---

## Claim 2: "no path here matches the enforcement pattern in hooks/live-verify-gate.sh, and the unit is under 500 lines"

**Location:** `docs/working/plan-2026-12-29-priority-levels.md:52`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `enforcement` pattern and the code-line count; does not establish that a pre-mortem would find nothing.
**Legibility-target:** for-author

The pattern holds only `devcontainer-config/...` names and `^scripts/cc-mod-check\.sh$` (`hooks/live-verify-gate.sh:119`); the branch changes none of them. The count is 382.

**Evidence:** `hooks/live-verify-gate.sh:119`, E6 (pr-prep step 1a's count command with `main...HEAD`, cwd the worktree, exit 0, 2026-12-30T06:55Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/size.log`)

---

## Claim 3: "docs/roadmap.md is 1,372 lines and 248 KB; Next holds 3 items and Ideas 142 / No approve-STEM question is open today"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:15-16`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 69abd2ee and HEAD, whose roadmaps are the same; does not cover main's present copy (1,361 lines, 142 Ideas).
**Legibility-target:** for-author

The count gives 1372 lines, 247604 bytes, Next 3, Ideas 142. No open `approve-` heading is in the questions file at 69abd2ee, and the later-no brief there reads `Status: done` (paraphrased — no quote available because these are counts and an absence of matches).

**Evidence:** E5 (`python3 list.py` and `python3 left.py`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1`, exit 0, 2026-12-30T06:52Z to 06:55Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/counts.log`), `docs/roadmap.md`

---

## Claim 4: "reads this text as 109 items; ... 145 in all. 108 are listed. 37 are left out ... 7 ... 11 ... 8 ... 3 ... 8"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:97-107`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, exact title matches and the sorting of the 37 into the five groups; does not establish each line's "what it changes" sentence, size or level, which the doc calls estimates.
**Legibility-target:** for-author

`--check-level all` on the proposed text prints `ok all 109`, every line `new`. Of the 109 titles, 105 match an Idea exactly, 3 a Next item and 1 a Now item. The 37 unmatched Ideas split 7, 11, 8, 3 and 8 as listed (paraphrased — no quote available because the split is read off a 37-line listing).

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`), E5 (`python3 list.py` and `python3 left.py`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1`, exit 0, 2026-12-30T06:52Z to 06:55Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/counts.log`)

---

## Claim 5: "Without the file, a repo keeps its questions and every rule it has ... a build branch that would create the file is refused"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:20`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--check-level`, `--start` and `--check` with no list on main; does not establish the skill's behaviour when a session runs it.
**Legibility-target:** for-author

With no list, `--check-level` prints `none all`, `--start` prints `ok`, and a branch adding the file gets `deny ... A docs/working/priorities.md: one of the dev cycle's own files`. Dispatch has a branch for `skip`, `no` and `unlisted` only (`scripts/build-loop.sh:2284-2288`), so `none` passes on.

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`), E3 (`timeout 200 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/q.bats`, cwd the worktree, exit 0, 2026-12-30T06:53:40Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe2.log`), `scripts/build-loop.sh:2284-2288`

---

## Claim 6a: "To hold an item, move its line: a note on it changes nothing."

**Location:** `docs/working/research-2026-12-29-priority-levels.md:122`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an owner's note typed at the end of a line that has a brief path; the sentence holds for a note before ` Brief:` or on a line with no brief.
**Legibility-target:** for-author

A note after the path makes the whole list malformed, so every start stops, not nothing. With `Brief: docs/working/briefs/2026-10-01-x.md (hold until Friday)` on a level 1 line the reader printed `skip ... line 5 names a brief other than as "Brief: docs/working/briefs/YYYY-MM-DD-NAME.md" at its end, so nothing in it is a go`. The path must end the line: `match($0, / Brief: *`?docs\/working\/briefs\/(closed\/)?[0-9a-z-]+\.md`?\.?$/)` (`scripts/lib/dev-cycle-read.sh:1164`). The how-to gives the "before any `Brief:` part" advice for Dropped only (`docs/working/research-2026-12-29-priority-levels.md:119`). It fails closed, and the final message names the line. Precise version: a note goes before any `Brief:` part, and it holds nothing.

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) ("note after Brief on level 1", "note no brief"), `scripts/lib/dev-cycle-read.sh:1164-1167`

---

## Claim 6b: "To take a go back, move the line out: nothing new starts on it, and its unmerged work does not merge."

**Location:** `docs/working/research-2026-12-29-priority-levels.md:116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the skill does for each heading a line can be moved to; does not establish a script refusal of the merge, which the doc says is not built.
**Legibility-target:** for-author

True for 2, 3 and Dropped. For a line moved to New the skill makes an exception: "but for `new`: no run starts, and a finished branch gets a merge entry" (`skills/dev-cycle/SKILL.md:936-937`), so that work merges on the owner's [1]. Precise version: under New, finished work comes to you as a merge question.

**Evidence:** `skills/dev-cycle/SKILL.md:935-939`, `docs/working/research-2026-12-29-priority-levels.md:116`

---

## Claim 7: "Keep one line per item and the five headings ... type "- a few words" under any heading. If the file cannot be read, nothing starts ... only your commit can fix it"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:114-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rest of the how-to text against the reader and `--cycle-diff`; does not cover 6a and 6b.
**Legibility-target:** for-author

`- a few words` reads as `new 1 - - a few words`. A malformed list prints `skip`, and `--start` refuses. A cycle commit that repairs a malformed base is refused: `its base copy: line 8 is not an item`. The how-to text itself passes the reader.

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`), E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`)

---

## Claim 8a: "In its Slots bullet, replace the sentence that starts "No loop starts until you answer its brief's approve-STEM entry" (it ends "until you answer [1].")"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:247`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sentence's presence and both ends; does not establish that the later-no build's edits have or have not landed.
**Legibility-target:** for-author

The sentence runs from `No loop starts` to ``until you answer `[1]`.`` (`docs/dev-cycle.md:41-44`).

**Evidence:** `docs/dev-cycle.md:39-48`

---

## Claim 8b: "Only level 1 briefs fill the queue."

**Location:** `docs/working/research-2026-12-29-priority-levels.md:249`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the queue rule in step 8; does not establish how a session counts.
**Legibility-target:** for-author

The skill says "the queue counts only level 1 briefs and those from before the list" (`skills/dev-cycle/SKILL.md:1377`). The proposed text's next sentence keeps the older route but does not say those briefs count. Precise version: "Only level 1 briefs, and those with an earlier question, fill the queue."

**Evidence:** `skills/dev-cycle/SKILL.md:1375-1377`, `docs/dev-cycle.md:44-48`

---

## Claim 9: "--start and --prompt refuse a brief outside level 1 (an unlisted one too, unless its Applied: line holds a go) ... a level 1 brief whose own question is on hold starts, unless the skill's go check stops it"

**Location:** `docs/working/research-2026-12-29-priority-levels.md:255`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--start` for each case and, by reading, `--prompt`, which shares the chain; the unlisted go must be the last go, hold or drop on the line, as the script header says.
**Legibility-target:** for-author

A brief under New with an old go is refused (`holds it under new, not under 1`); an unlisted one with `Q-7=go, Q-9=drop` is refused; a level 1 brief with `Applied: Q-7=hold` starts.

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test e), `scripts/build-loop.sh:2284-2288`

---

## Claim 10: "No approve- or reapprove- entry is filed, but for a brief that already has one"

**Location:** `guides/owner-questions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 8; does not establish that `questions.sh check` enforces it.
**Legibility-target:** for-author

Step 8 says the same: "no `approve-STEM` or `reapprove-` entry is filed (but see "From before the list")" (`skills/dev-cycle/SKILL.md:1364`), and that a brief with one "keeps the question route until it closes" (`skills/dev-cycle/SKILL.md:1381-1382`).

**Evidence:** `skills/dev-cycle/SKILL.md:1363-1384`

---

## Claim 11: "the cycle gives the brief a line under ## New, not sorted, and you move it under ## 1, build, which is the go"

**Location:** `guides/parallel-sessions.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a brief written by hand with no go entry; does not cover a brief that has one, which keeps its question.
**Legibility-target:** for-author

"An open brief that is `unlisted` and has no go entry (written by hand, say) gets its own line under New, with its path" (`skills/dev-cycle/SKILL.md:1370-1371`).

**Evidence:** `skills/dev-cycle/SKILL.md:1368-1374`

---

## Claim 12a: "a line stands under a heading other than New ... Under 1 its text stays too, its order unless --sorted names it ... a line is deleted only if ... Deleting the file refuses, as does a copy the lib's LEVELS_AWK calls bad."

**Location:** `scripts/build-loop.sh:285-298`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every clause but the added-brief one (12b); "a line is deleted" is read under its sentence's "Outside New". A code fence, an unread copy or a mode other than 100644 also refuses, which the paragraph does not list.
**Legibility-target:** for-author

Each clause was run: moves, new lines, order, changed text, a brief changed or taken off, a deleted line with an open, done, dropped or moved brief, `--sorted` at the right and wrong level, and an unused one. Text under 2 may change, as the paragraph implies. The unreadable-brief case is read only: a failed `side_blob` falls through to the refusal (`scripts/build-loop.sh:3101`).

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`), E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test c), `scripts/build-loop.sh:3069-3105`

---

## Claim 12b: "a brief is added to a line BASE has only if BASE does not have that brief's file"

**Location:** `scripts/build-loop.sh:291-293`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers level 1 lines and both places a brief can sit; does not establish harm: a closed brief that is not open is not dispatched.
**Legibility-target:** for-author

The check looks in one place: `gate_git cat-file -e "$3:docs/working/briefs/$b"` (`scripts/build-loop.sh:3100`). A brief BASE holds under `briefs/closed/` was added to a level 1 line and `--cycle-diff` printed `ok`. The comment on `levels_kept` ("counts only if BASE has that brief's file", `scripts/build-loop.sh:3065-3066`) has the same gap. Precise version: "that brief's file in docs/working/briefs/ itself (closed/ is not looked at)".

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test d), `scripts/build-loop.sh:3077`, `scripts/build-loop.sh:3100`

---

## Claim 13: "judged against main by --cycle-diff's rules with these --answered, --file-answered, --migrated and --sorted values"

**Location:** `scripts/build-loop.sh:346-350`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the priority list's rule in the merge; does not re-check the header's other, unchanged clauses.
**Legibility-target:** for-author

Both modes call `cycle_rules`, which calls `levels_kept "$i" "$side" "$base"`. The branch's land case, where the owner moves an item on main meanwhile, lands with the owner's place kept.

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`) (case 5), `scripts/build-loop.sh:3000`

---

## Claim 14: "the brief under its level 1, or unlisted with a Q-NNN=go on its Applied: line and no hold or drop after it (both checked for --prompt too ...) / its go is the last answer its Applied: line records"

**Location:** `scripts/build-loop.sh:669-672`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--start` by execution and `--prompt` by reading; "last answer" means the last go, hold or drop, since redispatch and merged items are passed over.
**Legibility-target:** for-author

`go, redispatch` starts, `hold, go` starts, `go, drop` and `go, hold` refuse, `redispatch` alone refuses. The chain has no MODE test on these lines (`scripts/build-loop.sh:2284-2288`).

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`) (case 6), E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test e), `scripts/build-loop.sh:2284-2288`

---

## Claim 15: "LEVELS_DIFF_AWK prints one refusal per line; one that ends in "<TAB>old|open<TAB>BRIEF" counts only if ... A list the base lacks is judged as if every line were new."

**Location:** `scripts/build-loop.sh:3063-3067`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output form, the open filter and an absent base; the old filter's closed/ gap is 12b.
**Legibility-target:** for-author

`[[ "$c" != open ]] || ! side_blob ... || LC_ALL=C grep -q '^Status: *open' "$t.b" || continue` (`scripts/build-loop.sh:3101`) keeps the refusal only for an open or unread brief. With no base list, five sorted lines gave five `is new under` refusals, and an all-New list printed `ok`.

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`) (cases 3, 4), E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test b), `scripts/build-loop.sh:3083-3105`

---

## Claim 16: ""go BRIEF N" (level 1, in the owner's order), "no BRIEF LEVEL", "unlisted BRIEF", "none BRIEF" (no list) or "skip BRIEF: WHY""

**Location:** `scripts/dev-cycle.sh:103-107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each printed form, the default-branch read and the exits; does not cover the digest.
**Legibility-target:** for-author

All five forms were printed as written; the working tree's copy is not read; with no default branch by name it prints `--check-level needs a default branch (origin/HEAD, main or master); found none`, exit 1.

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`) (cases 1, 2), E3 (`timeout 200 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/q.bats`, cwd the worktree, exit 0, 2026-12-30T06:53:40Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe2.log`)

---

## Claim 17: "Any line under a heading that is neither blank nor an item is bad ... and so is a line there with "brief:", docs/working/briefs/ or a dated name ... in any other form, or one above the first heading with a dated name"

**Location:** `scripts/lib/dev-cycle-read.sh:1131-1141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unfenced lines; does not hold for a dated name inside a code fence above the first heading, which is passed over, and a dated name means a year from 2000 to 2099.
**Legibility-target:** for-author

Under a heading each form was refused. Above the first heading the fence rule runs first and skips: `fence($0) { if (cur != "") bad("is in a code fence"); next }` (`scripts/lib/dev-cycle-read.sh:1152`), so a fenced dated name there still printed `go`. A line with no `: ` takes its whole text as its title, which the comment does not say.

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`) (case 2), E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test a), `scripts/lib/dev-cycle-read.sh:1144-1180`

---

## Claim 18: "For all: "ok all COUNT", then "LEVEL N BRIEF LINE" per item"

**Location:** `scripts/lib/dev-cycle-read.sh:1182-1187`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `all` prints; does not concern the per-brief words, which match.
**Legibility-target:** for-author

For `all` it also prints `none all` with no list and `skip all: WHY` for a malformed one (`scripts/lib/dev-cycle-read.sh:1192-1195`); the comment gives those two words for a brief only. Precise version: "For all: none all, skip all: WHY, or ok all COUNT, then ...".

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test a), `scripts/lib/dev-cycle-read.sh:1188-1204`

---

## Claim 19: "--check-level BRIEF prints go BRIEF N, no BRIEF LEVEL, unlisted, none ... or skip"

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

---

## Claim 20: "The cycle may send any line back there, add Brief: PATH at a line's end as it writes that brief, and take out a line whose brief is done or dropped"

**Location:** `skills/dev-cycle/SKILL.md:1369-1370`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every list edit steps 6 to 10 ask for; does not cover the record edit in claim 21.
**Legibility-target:** for-author

`--cycle-diff` printed `ok` for: the first list, a new line and a brief path under New, a rider's New line taken out, a new brief's path on a level 1 line, a line sent back with changed text and its brief kept, a line whose brief is dropped or moved to closed/, and a sort in session with `--sorted`, a new line included.

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`) (cases 3, 5), E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (tests b, c)

---

## Claim 21: "One the owner has moved out of level 1 since it started ... is named once on the 7. line as taken back: STEM"

**Location:** `skills/dev-cycle/SKILL.md:1698-1699`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when that line can land; does not establish that a session would write it late.
**Legibility-target:** for-author

The rule stands in step 10, which runs after step 9 has landed the record. From then on the `7.` line is fixed: `return l !~ /^(9\. land|10\. dispatch):/` (`scripts/build-loop.sh:2821`). Adding `taken back: STEM` to a landed `7.` line printed `refuse ... the base's last block ... changed other than its 9. land: and 10. dispatch: lines`, while the same edit to `10.` printed `ok`. It lands when step 7 writes it. Step 7's go check does not mention it. Precise version: "step 7 names it once on the `7.` line; one first seen in step 10 waits for the next iteration's".

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test f), `scripts/build-loop.sh:2810-2836`, `skills/dev-cycle/SKILL.md:1690-1699`

---

## Claim 22: "The cycle can no longer delete the line of an open brief"

**Location:** `commit 69220125`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message's sentence on deletion; its other sentences match the code, with 12b's gap on "an existing brief".
**Legibility-target:** for-author

It still can under New: the rule skips those lines (`ol[k] != "new"`, `scripts/build-loop.sh:3082`), and deleting the New line of an open brief printed `ok`. The header says "Outside New". The next iteration would give such a brief a New line again. A commit message cannot be changed on this branch.

**Evidence:** E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`) (test c), `scripts/build-loop.sh:3082`

---

## Claim 23: "Size: 381 code lines against main"

**Location:** `commit 1587a2d6`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at 1587a2d6; the messages of 69220125 (379) and b83da449 (358) match.
**Legibility-target:** for-author

pr-prep step 1a's command prints 382, one more. Both are under the 400-line cap.

**Evidence:** E6 (pr-prep step 1a's count command with `main...HEAD`, cwd the worktree, exit 0, 2026-12-30T06:55Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/size.log`), `workflows/pr-prep.md:86-93`

---

## Claim 24: "All but the third fail on this commit: nothing reads the list yet, so its allowed edits pass."

**Location:** `commit caabb3e9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven cases at that commit; does not establish that each fails for the intended reason.
**Legibility-target:** for-author

On an export of caabb3e9 cases 1, 2, 4, 5, 6 and 7 are `not ok` and case 3 is `ok`.

**Evidence:** E4 (`timeout 300 bats test/scripts/priority-levels.bats`, cwd `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/old`, an export of caabb3e9, exit not kept: piped, six cases `not ok`, 2026-12-30T06:53:38Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/caabb3e9-bats.log`)

---

## Claim 25: "build branches and in-cycle fixes may not touch it / --start still does not read the question itself for a level 1 brief"

**Location:** `commits 3986319a, 56a2cd27, 2a2d4326, 69b09af0, 1587a2d6, ef340c43 and the notes of 69220125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the remaining behaviour the messages state; b83da449's wide wording is the declined row C15 and is not raised again.
**Legibility-target:** for-author

`--check` denies the file on a build branch, `--check-fix` prints `skip ... one of the cycle's own files`, and a level 1 brief with a hold on its `Applied:` line starts.

**Evidence:** E1 (`timeout 550 bats test/scripts/priority-levels.bats`, cwd the worktree, exit 0, 2026-12-30T06:52:06Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/branch-bats.log`), E2 (`timeout 550 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/p.bats`, cwd the worktree, exit 1, 2026-12-30T06:52:58Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe.log`), E3 (`timeout 200 bats /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/t/q.bats`, cwd the worktree, exit 0, 2026-12-30T06:53:40Z, `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-priority-levels/fc3r1/probe2.log`)

---

## Claims Requiring Attention

### Incorrect
- **Claim 6a** (`docs/working/research-2026-12-29-priority-levels.md:122`): a note after a ` Brief: PATH` makes the whole list malformed and stops every start. Say that a note goes before any `Brief:` part.

### Stale
- **Claim 1** (`docs/working/plan-2026-12-29-priority-levels.md:5`): the plan still says "implementing"; the work is built and in review.

### Mostly Accurate
- **Claim 6b** (`docs/working/research-2026-12-29-priority-levels.md:116`): a finished branch whose line is moved to New gets a merge question; it is not simply left unmerged.
- **Claim 8b** (`docs/working/research-2026-12-29-priority-levels.md:249`): briefs from before the list also count in the queue.
- **Claim 12b** (`scripts/build-loop.sh:291-293`): a brief BASE holds only under `briefs/closed/` is not seen, here and in the `levels_kept` comment.
- **Claim 18** (`scripts/lib/dev-cycle-read.sh:1182-1187`): `all` also prints `none all` and `skip all: WHY`.
- **Claim 21** (`skills/dev-cycle/SKILL.md:1698-1699`): the `7.` line cannot change once step 9 has landed it, and the rule stands in step 10; say that step 7 writes it.
- **Claim 22** (`commit 69220125`): the cycle can still delete an open brief's line under New (commit message; cannot be edited here).
- **Claim 23** (`commit 1587a2d6`): the count is 382, not 381 (commit message; cannot be edited here).

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** "a report saved to the output path below per the skill's format, and its verdict summary returned in your final message."
- **Answered:** all five groups of claims in the brief, each against the code that uses it, run where it could be.
- **Out of scope:** the seven declined override-log rows; the benefit sentence, size and level of each of the 109 listed items (the doc calls them estimates); how a live session follows the skill's text.
- **Escalate:** none needs security-reviewer, performance-reviewer or architecture-review. api-consistency-reviewer may want claim 21 (a rule in step 10 for a line only step 7 can write) and claim 18.
