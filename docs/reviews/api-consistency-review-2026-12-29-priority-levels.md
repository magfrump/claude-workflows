Commit: b83da449

# API Consistency Review: feat/priority-levels, pass 2

**Scope:** `git diff 69b09af0..HEAD` at b83da449: `--check-level`'s output words, `--sorted LEVEL:TITLE`, the refusal texts, and `skills/dev-cycle/SKILL.md` as the reader of those words
**Date:** 2026-12-29
**Based on:** `docs/reviews/code-fact-check-report-2026-12-29-priority-levels.md` (pass 2)

Results marked "probed" come from a throwaway repo running this branch's scripts.

## Baseline Conventions

- **`dev-cycle.sh --check-*` modes.** One line per argument, `WORD ARG [FIELDS]` or `skip ARG: WHY`, exit 0 for an answer. A printed path can be passed to the sibling modes.
- **`--cycle-diff` / `--land-cycle` options.** Repeatable, one value each, an unused one ignored. The usage error explains a value whose form is not plain from its name: "--main SHA (the default branch's full commit id)".
- **Refusals.** `refuse PATH: WHY`, exit 2, with the remedy after a semicolon.
- **The `10.` line of the cycle record.** `held: STEM (no)`, `held: STEM`, `awaiting go: STEM`, `answer not read: STEM (WHY)`.
- **The skill.** Each word a script prints has one stated result, and steps 7, 8, 10 and the final message give the same one.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `go BRIEF N`, `no BRIEF LEVEL` | output line | `ok <path> open <commit>`, `keep Q-NNN from PATH:LINE` | `scripts/dev-cycle.sh:33-102` | Consistent; pass 1's finding 6 is fixed |
| `LEVEL N BRIEF LINE` (`all`) | output line | none; no sibling lists a whole file | none — searched the `--check-*` paragraphs of `scripts/dev-cycle.sh` | New; the path is not always a real one (finding 6) |
| `--sorted LEVEL:TITLE` | option value | `--answered Q-NNN`, `--migrated ID`, `--main SHA` | `scripts/build-loop.sh:921-934` | Consistent name; its accepted words are not in the usage (finding 4) |
| `1`, `2`, `3`, `dropped`, `new` | level words | `keep`, `drop`, `done` | `scripts/lib/dev-cycle-read.sh` | Consistent across `--check-level`, `--sorted` and the refusals; `new` is rightly not a `--sorted` value |
| `held: STEM (LEVEL)` | record text | `held: STEM (no)`, `(level 1)` | `skills/dev-cycle/SKILL.md:1686-1695` | Small deviation (finding 7) |

## Findings

#### 1. A brief the owner sorted to 2 or 3 is treated as a go taken back, and the cycle asks the owner about it

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:935-944`, against `:1372-1374` and the final message (`:1775`)
**Move:** 3, consumer contract
**Confidence:** Medium (the text is plain; a careful reader may skip the check for a brief that never started)
**Legibility-target:** for-author

**Evidence:**
```
- With a priority list (step 8), run `--check-level BRIEF` too. A `no` from `--check-level BRIEF` is a no, given
  when the commit that moved the line landed (`dropped`: a `drop`), but for `new`: [...]
- On a no, no run starts and nothing merges. [...] The `7.` line and the final message quote any other no with its
  PATH:LINE, name the finished branch it holds and ask for the answer in session, and for any file line that
  says otherwise to be changed.
```
```
[step 8] With level 1 briefed, briefs for level 2 may be written ahead for the owner to read:
  they start nothing
```

Step 8 lets the cycle write briefs for level 2. Each then prints `no BRIEF 2`, and "any other no" makes every iteration's `7.` line and final message quote it and "ask for the answer in session". The owner has already answered by sorting it, so this brings back the question per brief that the list replaces. The rule fits only a brief whose loop has started. It also needs a PATH:LINE, which `no BRIEF LEVEL` does not give: `--check-level all` gives a place under the heading, not a line number.

**Recommendation:** In step 7, add: "`2` or `3` on a brief with no finished branch is only recorded on the `10.` line and nothing is asked; with one, the final message names the branch and the level". For a list no, quote the `--check-level` line in place of PATH:LINE.

#### 2. `taken back: STEM` counts the cycle's own send-backs as the owner's

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1695-1696`, against `:1375-1377`; consumer: `docs/working/research-2026-12-29-priority-levels.md:254`
**Move:** 3, consumer contract
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
[step 10] One that has left level 1 since it started is
  named once on the `7.` line as `taken back: STEM`, so the two can be counted.
[step 8]  any substantial surprise (above) sends the line back to New, saying what changed, until the
  owner moves it up again.
[brief, criterion 11] how many level 1 items the owner takes back after they started
```

A line leaves level 1 in three ways: the owner moves it, the cycle sends it to New after a surprise, or the cycle takes it out when its brief is done. The mark covers all three as written. The measure calls the list a failure "at 3 or more taken back", so three surprises, or three finished builds, would fail it with no owner action. The fact-check escalated the send-back case. The rest of this range already separates the cases: step 7 excepts `new` from a no.

**Recommendation:** Write "One the owner has moved out of level 1 since it started (not one the cycle sent to New or took out as done)".

#### 3. With a list, a brief written by hand waits for a go that nothing asks for

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1334-1336`, `:1362-1371`, `:1695`; `guides/parallel-sessions.md:49`
**Move:** 3, consumer contract
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
[step 8] with DISPATCHED 0 and no such entry (written or started by hand, say) gets one here too, however
full the queue.
[list]   go, and no `approve-STEM` or `reapprove-` entry is filed (but see "From before the list").
[step 10] `awaiting go: STEM` when `unlisted`
[guide]  (Where the repo has a priority list, `docs/working/priorities.md`, there is no question: a line under
`## 1, build` that ends with ` Brief: ` and the brief's path is the go.)
```

Without a list, the cycle files the question for a hand-written brief. With one, it files none, and no sentence tells it to add a line under New instead: step 6 gives lines to "each new Next item or Idea", and a hand-written brief goes straight to In flight. Such a brief stays `unlisted`, is refused by `--start`, and reads `awaiting go: STEM`, while the final message only names its path. The guide's new sentence says which line is the go but not who writes it. The failed health check's fix brief did get its replacement ("its line under New, suggested 1"); this case did not.

**Recommendation:** In "What the cycle writes", add: "an open brief with no line and no go entry (written by hand, say) gets a line under New, with its path". In the guide, say that the cycle adds the line and the owner moves it to 1.

#### 4. `--sorted`'s accepted levels are in no usage text, and the skill says to pass "the one they said"

**Severity:** Minor
**Location:** `scripts/build-loop.sh:929-933`; `skills/dev-cycle/SKILL.md:1615`
**Move:** 4, error consistency
**Confidence:** High (probed)
**Legibility-target:** for-author

**Evidence:**
```
elif [[ "$1" == --sorted && $# -ge 2 && "$2" =~ ^(1|2|3|dropped):[^[:space:]] ]]; then SORTED+=("$2")
...
usage "--cycle-diff takes only --answered Q-NNN, --file-answered Q-NNN, --migrated ID and --sorted LEVEL:TITLE, one each"
```
```
so too `--sorted LEVEL:TITLE` for each item the owner placed in session on the priority list, LEVEL the one they said, step 8;
```

Probed: `--sorted dropped:Zeta` passed; `--sorted Dropped:Zeta`, which is the heading's own spelling, and `--sorted later:Zeta` gave the usage error above. That error repeats `LEVEL:TITLE` and does not say what was wrong. Only the header names the four words. It fails safe, so the cost is a retry.

**Recommendation:** Write "--sorted LEVEL:TITLE (LEVEL 1, 2, 3 or dropped)" in both usage errors, and "LEVEL `1`, `2`, `3` or `dropped`, as they said" in step 9.

#### 5. Two texts the skill tells the cycle to add are refused in their natural form

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1393` and `:1376`
**Move:** 7, asymmetry
**Confidence:** High (probed; fact-check Claims 6 and 14)
**Legibility-target:** for-author

**Evidence:**
```
(its line on the priority list goes to New, naming the brief it rides with, and is taken out in the next iteration)
...
further, and any substantial surprise (above) sends the line back to New, saying what changed, until the
```

| Line under New | `--cycle-diff` |
|---|---|
| `... Rides with docs/working/briefs/2026-10-01-x.md.` | refuse: "names a brief other than as ..." |
| `... Brief: docs/working/briefs/2026-10-01-x.md`, already on another line | refuse: "lists the brief 2026-10-01-x.md again" |
| `... Rides with 2026-10-01-x.` | ok |
| `... Brief: PATH Changed: larger.` | refuse: "names a brief other than as ..." |
| `... Changed: larger. Brief: PATH` | ok |

Everywhere else the skill names a brief by its path, so the refused forms are the ones a reader would write first. The gate stops them before they land.

**Recommendation:** Write "naming the STEM of the brief it rides with, not its path" and "saying what changed before its ` Brief:` part".

#### 6. `--check-level all` prints a path with no file for a brief listed under `closed/`

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh:1198` (the `all` row), comment at `:1184-1185`
**Move:** 7, asymmetry
**Confidence:** High (probed)
**Legibility-target:** for-author

**Evidence:**
```
if [[ "$a" == all ]]; then [[ "$b" == - ]] || b="docs/working/briefs/$b"; echo "$l ${n[$l]} $b $x"
```

Probed with a line ending `Brief: docs/working/briefs/closed/2026-10-01-z.md`: `all` printed `2 1 docs/working/briefs/2026-10-01-z.md ...`. Passing that path to `--check-brief` printed `ok ... new`, which means "no file there", where the real path printed `ok ... open COMMIT`. `--check-level` itself is not affected, since it matches by file name. The comment ("BRIEF its path in docs/working/briefs/") is right only for open briefs. Such lines are short-lived, because the cycle takes out a line whose brief is done.

**Recommendation:** Keep the path as the list has it, or say in the comment that `closed/` is dropped.

#### 7. `held: STEM (LEVEL)` puts a bare level where its neighbours put a word

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1694`
**Move:** 2, naming
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

Precedent: `held: STEM (no)` and `(level 1)` used in `skills/dev-cycle/SKILL.md:1686-1694`

**Evidence:**
```
  prints `go`, the lowest N first; its `10.` line adds `(level 1)`, or reads `held: STEM (LEVEL)` on a `no`,
```

The same sentence writes a level as `(level 1)` and as `(LEVEL)`, so a record will read `held: STEM (2)`. Beside a line such as `STEM dispatched 2`, a bare number is easy to misread. These records are read later by people and by the measure's count.

**Recommendation:** Write `held: STEM (level LEVEL)`.

#### 8. Two things are "first" in the final message

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1748`, against the **Final message** paragraph (`:1769` on)
**Move:** 3, consumer contract
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
check failed (with a priority list: its line under New, suggested 1, saying so, named first in the final message)
...
Below it, list migrations first (step 1b: what ran, then what is pending), then the new `you: judgment` entries
```

The final message paragraph fixes its own order and does not mention the fix brief's line. Its list part would print that line among those under New.

**Recommendation:** Write "named first among the lines under New", or add it to the final message's order.

## What Looks Good

- **Pass 1's findings hold as fixed**, apart from what is above. Step 10 now has one rule for a brief with a go entry and one for a brief without, and step 7 says that `go` is the `keep` of the second kind.
- **All five words have a result in both step 7 and step 10.** `skip` starts nothing and lets a merge go ahead in both, and `--start` refuses it in code.
- **`WORD ARG FIELDS` is now kept** by every `--check-level BRIEF` line, and its "not a build brief" text equals `--check-brief`'s. `dispatch`, the only code consumer, reads the new order correctly.
- **`--sorted` matches at one level only**, never excuses a deletion or a text change, and is the same in `--cycle-diff`, `--land-cycle`, both usage errors and the header.
- **Refusals share one form** (item, what is wrong, remedy) and use the words `--sorted` takes, so "moved from new to 1" gives the value to pass.
- **The change of `--sorted`'s value and of the output order breaks nobody.** Neither form has been on main.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | A brief under 2 or 3 is a "no" the owner is asked about | Inconsistent | `skills/dev-cycle/SKILL.md:935-944` | Medium |
| 2 | `taken back: STEM` counts the cycle's own moves | Inconsistent | `skills/dev-cycle/SKILL.md:1695-1696` | High |
| 3 | A hand-written brief gets no question and no line | Inconsistent | `skills/dev-cycle/SKILL.md:1334-1336`, `:1362-1371` | Medium |
| 4 | `--sorted`'s levels are not in the usage error or the skill | Minor | `scripts/build-loop.sh:929-933` | High |
| 5 | Rider and surprise texts are refused in their natural form | Minor | `skills/dev-cycle/SKILL.md:1376`, `:1393` | High |
| 6 | `all` drops `closed/` from a path | Minor | `scripts/lib/dev-cycle-read.sh:1198` | High |
| 7 | `held: STEM (LEVEL)` prints a bare level | Minor | `skills/dev-cycle/SKILL.md:1694` | Medium |
| 8 | Two things are "first" in the final message | Informational | `skills/dev-cycle/SKILL.md:1748` | Medium |

## Overall Assessment

The script surface is now consistent with its family: output order, option values, refusals and headers agree, and no existing caller breaks. What remains is mostly in the skill. Finding 1 matters most, because it can bring back a question per brief, and finding 2 because it can fail the owner's measure for the wrong reason. Finding 3 leaves one kind of brief with no way to the owner. All three are one-sentence edits, and the others are wording or a one-line change.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/api-consistency-review-2026-12-29-priority-levels.md (overwriting pass 1's), structured per the api-consistency-reviewer skill."
- **Answered:** the four named surfaces and both escalated points (`all` on a closed brief: finding 6; `taken back: STEM`: finding 2). The scripts agree with each other. Steps 7 to 10 agree on when a run starts; they do not agree on what the owner is then asked or shown (findings 1, 3, 8).
- **Out of scope:** the design, performance, security (including the brief spellings that still read `unlisted`), the proposed list lines, and a full test run.
- **Escalate:** nothing to another critic. For the orchestrator: findings 1 to 3 edit the skill's step 7, 8 and 10 text, so check the text pins in `test/scripts/priority-levels.bats` and `build-loop-orchestrator.bats` after the fix.
