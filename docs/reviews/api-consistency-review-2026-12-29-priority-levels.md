Commit: 69b09af0

# API Consistency Review: feat/priority-levels

**Scope:** `git diff main...HEAD` at 69b09af0: `--check-level`, `--sorted`, the line format of `docs/working/priorities.md`, and `skills/dev-cycle/SKILL.md` as the reader of the printed words
**Date:** 2026-12-29
**Based on:** `docs/reviews/code-fact-check-report-2026-12-29-priority-levels.md`

Results marked "probed" come from throwaway repos running this branch's scripts.

## Baseline Conventions

- **`dev-cycle.sh --check-*` modes.** One line per argument, exit 0 for every answer (`skip` included), exit 1 for bad usage. The line is `WORD ARG [FIELDS]`: `ok <path> new`, `ok <name> <commit> <n> <date>`, `absent <name>`, `keep Q-NNN from PATH:LINE`, `skip <arg>: <reason>`. The script's header states every line a mode can print.
- **`--cycle-diff` / `--land-cycle` options.** Repeatable, one value each, an unused one ignored, and the same set for both modes. Each header paragraph says what the option frees.
- **Text files edited by hand.** A line that nearly fits the grammar is named, not passed over: `check_answer` says "looks like a range line but is not one the reader takes", and `SETTINGS_AWK` finds keys with case and punctuation dropped. The new reader claims the same: "is bad, never passed over (FP-197)".
- **Refusals.** `refuse PATH: WHY`, exit 2.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--check-level` | mode | `--check-brief`, `--check-branch`, `--check-answer` | `scripts/dev-cycle.sh:12-15` | Consistent |
| `all` | argument value | none; the siblings take only items or globs | none — searched the usage lines of `scripts/dev-cycle.sh` and `scripts/build-loop.sh` | New; cannot collide with a brief path |
| `go`, `no`, `unlisted`, `none` | output words | `keep`, `drop`, `done`, `open`; `absent`; `ok` | `scripts/dev-cycle.sh:33-102` | Words are clear; field order differs (finding 6) |
| `skip BRIEF: WHY` | output word | `skip` in all siblings | `scripts/lib/dev-cycle-read.sh:475-545` | Consistent |
| `--sorted TITLE` | option | `--answered`, `--file-answered`, `--migrated` | `scripts/build-loop.sh:921-929` | Consistent: a past participle, repeatable |
| `check_level`, `levels_kept` | function | `check_brief`, `check_answer`; `image_cleared` | `scripts/lib/dev-cycle-read.sh`, `scripts/build-loop.sh` | Consistent |
| `LEVELS_AWK`, `LEVELKEY_AWK`, `LEVELS_DIFF_AWK` | shell variable | `FENCE_AWK`, `ANSWER_AWK`, `SETTINGS_AWK` | `scripts/lib/dev-cycle-read.sh` | Consistent |
| `Brief: PATH` | line field | `Branch:`, `Paths:`, `Asked:` | `docs/working/briefs/*.md` | Consistent name; near misses are silent (finding 2) |
| `docs/working/priorities.md` | file | `questions.md`, `watching.md`, `idea-log.md` | `docs/working/` | Consistent |
| `taken back: STEM` | record text | `held: STEM`, `awaiting go: STEM` | `skills/dev-cycle/SKILL.md:1689-1691` | Consistent |

No naming finding.

## Findings

#### 1. Step 10's two start rules contradict each other for a listed brief's first run

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1686-1694`; also `:944` in step 7's go check ("On anything else but a `keep`")
**Move:** 3, consumer contract
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
- a brief's first run (DISPATCHED 0, absent or not), and every run of a brief with an `approve-STEM`
  or `reapprove-` entry, starts only when, on the default branch, its `Applied:` line holds its
  newest such entry's `Q-NNN=go`, `--check-answer Q-NNN` prints `keep` [...]
- With a priority list (step 8), a brief with no such entry starts only while `--check-level BRIEF`, run now,
  prints `go`, the lowest N first; its `10.` line adds `(level 1)`.
```

The first bullet covers every first run. A level 1 brief has no entry, because none is filed once there is a list, so it can never meet that bullet. Read as written, no listed brief starts and its `10.` line reads `awaiting go: STEM`. Step 7 has the same gap: "On anything else but a `keep` ... no run starts" does not say that `go` counts as a `keep`. The second bullet also gives no `10.` text for a brief it does not start.

**Recommendation:** Open the first bullet with "with no priority list, a brief's first run, and in any repo every run of a brief with an `approve-STEM` or `reapprove-` entry". Say in step 7 that `go` counts as a `keep`. Give the `10.` text for `no`, `unlisted` and `skip`.

#### 2. A mistyped brief path is read as plain text, and `--start` then starts a brief the owner put under 3

**Severity:** Inconsistent
**Location:** `scripts/lib/dev-cycle-read.sh:1159-1162`; `scripts/build-loop.sh:2277-2278`
**Move:** 7, asymmetry; 4, error consistency
**Confidence:** High (probed)
**Legibility-target:** for-author

**Evidence:**
```
  if (match($0, / Brief: *`?docs\/working\/briefs\/(closed\/)?[0-9a-z-]+\.md`?\.?$/)) {
  ...
  if ($0 ~ / Brief: /) bad("names a brief other than as \"Brief: docs/working/briefs/YYYY-MM-DD-NAME.md\" at its end")
```
Probed with a brief on the default branch:

| Line ends with | `--check-level BRIEF` prints |
|---|---|
| `Brief: x.md` | `skip`, naming the line |
| `Brief:docs/working/briefs/2026-10-01-x.md` (no blank) | `go 1` (accepted) |
| `Brief:x.md` | `unlisted` |
| `brief: docs/working/briefs/2026-10-01-x.md` | `unlisted` |
| `Brief docs/...`, `(Brief: docs/...)`, `**Brief:** docs/...`, or the bare path | `unlisted` |

With `- **Y**: y. brief: docs/working/briefs/2026-10-01-y.md` under `## 3, later`, `--start` on that brief printed `ok ... feat/y` and `dispatched 1`. The correctly spelled neighbour was refused: "holds it under 3, not under 1". The code stop covers `skip` and `no` but not `unlisted`, so a typo turns it off. The skill's text still says no run starts on `unlisted` with no entry, so prose is the only guard left. Under level 1 the same typo makes the cycle see an item with no brief and write a second one. The fact-check's example with no blank is a fault only when the path is also wrong.

**Recommendation:** After the good form is taken off, call the line bad when the rest holds `docs/working/briefs/` or, ignoring case, the word `brief` followed by optional `*` and a colon. Add the rows above to the malformation cases.

#### 3. A line with an empty title passes the owner-only rule and prints shifted columns

**Severity:** Inconsistent
**Location:** `scripts/lib/dev-cycle-read.sh:1163-1169`, `:1190-1195`; `scripts/build-loop.sh:3060`, `:3084`
**Move:** 8, nullability
**Confidence:** High (probed)
**Legibility-target:** for-author

**Evidence:**
```
  k = levelkey(t)
  if (k in at) bad(...); else at[k] = NR
...
  while IFS=$'\t' read -r l k b x; do
...
FILENAME == ARGV[1] { said[levelkey($0)] = 1; next }
```
The reader accepts `- : text`, whose title is empty. Two things follow:

- **The refusal is lifted.** With no `--sorted`, `printf '%s\n' "${SORTED[@]}"` writes one blank line, so `said[""]` is set. A cycle change adding `- : sneaks in` under `## 1, build` passed `--cycle-diff` with `ok`, exit 0.
- **The brief is lost.** A tab in `IFS` is whitespace to `read`, so the empty title column collapses. `- : a. Brief: docs/working/briefs/2026-10-01-x.md` under 1 printed `unlisted` for its brief, and `all` printed `1 1 - : a. `.

**Recommendation:** Make an empty `levelkey` title bad in `LEVELS_AWK` ("has no title"). In `levels_kept`, write the `--sorted` file only when `SORTED` is not empty.

#### 4. Briefs from before the list have contradictory or missing rules

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1361-1362`, `:1371-1380`, against `:1686-1691`
**Move:** 3, consumer contract
**Confidence:** High for the open entry (fact-check Claim 33), Medium for the other two
**Legibility-target:** for-author

**Evidence:**
```
go, and no `approve-STEM` or `reapprove-` entry is filed.
...
  they start nothing, and the queue counts only level 1 briefs.
...
- **From before the list.** A brief with an `approve-STEM` entry gets no line, and its answer keeps its meaning; an
  open one is still asked. If the owner lists it anyway, a no in either place is a no, and with the entry
  open the list decides.
```

- **Open entry.** "The list decides", but step 10 starts a brief with an entry only on `Q-NNN=go`, and step 7 starts nothing on an answer other than `keep`.
- **Substantial surprise.** The remedy is to send "the line back to New". This brief has no line, and no `reapprove-` entry may be filed, so nothing says how the owner is asked again.
- **Queue count.** A running brief that has only an entry is not a level 1 brief, so it fills a loop slot but is not counted.

**Recommendation:** Except these briefs from the "no `reapprove-` entry" rule, count them in the queue, and either drop "with the entry open the list decides" or add that case to steps 7 and 10.

#### 5. A failed health check's fix brief has two routes

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1373-1374` against `:1682-1684` and `:1742-1746`
**Move:** 3, consumer contract
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
[step 8]  A failed health
  check's fix brief goes under New, suggested 1, and first in the final message.
[step 10] fix in place gets a fix brief now [...] with its `approve-STEM` entry, whose question opens by saying that the health
check failed; once the owner gives the go it takes the next free slot, ahead of all others.
```

Step 10 still files the entry that step 8 forbids once there is a list. The order conflicts too: step 10 puts the fix brief ahead of all others, while the list rule is "the lowest N first". Fact-check Claim 32 found the same gap from the other side.

**Recommendation:** In step 10, add "with a priority list, a line under New instead of the entry (step 8)", and say whether a fix brief the owner moved to level 1 still goes before a lower N.

#### 6. `--check-level` puts its fields before the argument, and `all` prints a name no mode accepts

**Severity:** Inconsistent
**Location:** `scripts/lib/dev-cycle-read.sh:1176-1198`
**Move:** 1 and 7, response shape
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
# "go N BRIEF" (the Nth line under 1), "no LEVEL BRIEF" (under another
...
    if [[ "$a" == all ]]; then echo "$l ${n[$l]} $b $x"
```

Every sibling prints `WORD ARG FIELDS`, such as `ok <path> open <commit>`. Here the argument is second in `unlisted BRIEF`, `none BRIEF` and `skip BRIEF:` but third in `go N BRIEF` and `no LEVEL BRIEF`, so one mode has two layouts. `all` prints only the file name (`2026-10-01-x.md`), while `--check-level`, `--check-brief` and `--start` all need the full path. A reader must rebuild it and guess whether `closed/` belongs in it. The only code consumer is `dispatch`, so a change is cheap before this lands.

**Recommendation:** Print `go BRIEF N` and `no BRIEF LEVEL`, and give the full path as written in the list in the `all` rows.

#### 7. The loop prompt does not name the new file among those a loop must never write

**Severity:** Inconsistent
**Location:** `scripts/build-loop.sh:2512`; lists in `scripts/build-loop.sh:497-504`, `scripts/dev-cycle.sh:28-33`, `skills/dev-cycle/SKILL.md:218-220`
**Move:** 3, documentation drift
**Confidence:** High (fact-check Claims 20, 22, 23, 27)
**Legibility-target:** for-author

**Evidence:**
```
Never write the questions files, docs/working/watching.md, the roadmap, docs/dev-cycle.md or any other brief.
```

`--check` denies a branch that changes `docs/working/priorities.md`, but the loop is not told so. A loop that adds a follow-up item there learns of it only from a refused gate, after its work is done. The three other lists name the cycle's own files and lack this one, although `writable` now accepts it.

**Recommendation:** Add `docs/working/priorities.md` to the prompt line and to the three lists.

#### 8. The `--sorted` contract is incomplete in two headers

**Severity:** Minor
**Location:** `scripts/build-loop.sh:285-292`, `:342-344`
**Move:** 3, documentation drift
**Confidence:** High (probed; fact-check Claims 18 and 19)
**Legibility-target:** for-author

**Evidence:**
```
#                 stay too (a brief may be added, and --sorted frees only the
#                 order); one gone from those headings must have named a brief;
...
#             --cycle-diff's rules with these --answered, --file-answered
#             and --migrated IDs (what lands: a
```

Removing a level 1 line with no brief refused without the option and passed with `--sorted a`. So the option also lifts the "gone" rule. That is sensible when the owner says to delete an item, but it is not stated. The `--land-cycle` paragraph omits `--sorted`, though its usage line and parser take it. The header also does not say that titles match without regard to case, repeated blanks or a trailing `.` or `:`, whereas `--answered` states "exact IDs".

**Recommendation:** Write "under 1, `--sorted` frees the order but not the text or brief; one gone must have named a brief or be named by `--sorted`". Add "and `--sorted` titles" to `--land-cycle`, and state the matching rule once.

#### 9. The two script headers leave out what the new surface prints and refuses

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:103-105`; the `--start` paragraph of `scripts/build-loop.sh`
**Move:** 3, documentation drift
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
#   --check-level  where the owner's priority list, docs/working/priorities.md
#             on the default branch's commit, holds a brief, or the whole list
#             (all); the lib's check_level comment gives each line it prints.
```

Each sibling's header paragraph lists its output lines. `--check-answer` points to the lib for its case table, but still lists its words. Here a caller reading the header sees no output word at all. The `--start` paragraph lists the conditions for a start and does not mention the priority list, though `--start` and `--prompt` now refuse on it.

**Recommendation:** Put the five words and the `all` row format in the `--check-level` paragraph. Add "and the priority list, if there is one, not malformed and not holding it outside level 1" to `--start`.

#### 10. An item typed above the first heading is ignored without a word

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh:1155`
**Move:** 4, error consistency
**Confidence:** High (probed)
**Legibility-target:** for-author

**Evidence:** with `- **Early**: typed above the heading. Brief: docs/working/briefs/2026-10-01-x.md` above `## 1, build`, `--check-level` printed `unlisted` for the brief and `ok all 2` for the list, with no mention of the line.

The comment promises this only for lines "under a heading", so the code matches its text. The owner's how-to in the research doc also has bullets there (`- **1, build** is your go. ...`), so refusing every bullet would break the planned file. The case that matters is a line that carries a brief path.

**Recommendation:** Call a line above the first heading bad when it names a path under `docs/working/briefs/`. The check in finding 2 can run before this skip.

#### 11. Small wording and scope differences from the siblings

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1184`; `scripts/build-loop.sh:924`
**Move:** 4, error consistency
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
skip README.md: not a build brief
skip README.md: not a build brief (docs/working/briefs/[closed/]YYYY-MM-DD-<slug>.md)
```

The first line is from `--check-level`, the second from `--check-brief` for the same input; only the second shows the form wanted. Separately, `--sorted TITLE` frees a title for any level, so it cannot catch the cycle writing level 1 when the owner said 2. `--answered` has the same limit, so this is consistent.

**Recommendation:** Reuse the longer `skip` text. No change is needed for `--sorted`.

## What Looks Good

- `--check-level` keeps the family's rules: several arguments, exit 0 for an answer, exit 1 with "needs at least one argument", and the default branch's copy rather than the working tree's.
- "No list" (`none`) and "not on the list" (`unlisted`) are separate words, so a repo without the file keeps today's behaviour. The addition is backward compatible.
- `--sorted` is accepted by both `--cycle-diff` and `--land-cycle`, and both usage errors name it. An empty title is a usage error.
- Refusals name the item and the remedy. The lower-cased title they print works when passed back to `--sorted`.
- Wrong bullets, headings, duplicates and fences are each named by line.
- The skill's step 8 names all five words, and step 7 says what follows from `no`, `skip` and `unlisted`.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Step 10's two start rules contradict for a listed brief | Inconsistent | `skills/dev-cycle/SKILL.md:1686-1694` | High |
| 2 | Mistyped brief path is silent, and `--start` then starts it | Inconsistent | `scripts/lib/dev-cycle-read.sh:1159-1162` | High |
| 3 | Empty title passes the owner-only rule and shifts columns | Inconsistent | `scripts/lib/dev-cycle-read.sh:1163-1169` | High |
| 4 | Briefs from before the list: contradictory or missing rules | Inconsistent | `skills/dev-cycle/SKILL.md:1361-1380` | High / Medium |
| 5 | Fix brief has two routes | Inconsistent | `skills/dev-cycle/SKILL.md:1373-1374`, `:1742-1746` | High |
| 6 | Output field order; `all` prints no usable path | Inconsistent | `scripts/lib/dev-cycle-read.sh:1176-1198` | High |
| 7 | Loop prompt and three lists lack the new file | Inconsistent | `scripts/build-loop.sh:2512` | High |
| 8 | `--sorted` contract incomplete in two headers | Minor | `scripts/build-loop.sh:285-292`, `:342-344` | High |
| 9 | Headers omit output words and the `--start` refusal | Minor | `scripts/dev-cycle.sh:103-105` | High |
| 10 | Item above the first heading ignored silently | Minor | `scripts/lib/dev-cycle-read.sh:1155` | High |
| 11 | Shorter `skip` text; `--sorted` frees any level | Informational | `scripts/lib/dev-cycle-read.sh:1184` | High |

## Overall Assessment

The new mode and option fit their families in name, arguments and exit codes, and nothing breaks an existing caller. Findings 2 and 3 matter most in code: each lets a hand-typed slip or an odd line get past a stop the branch exists to provide. Findings 1, 4 and 5 matter most in the skill, where the old go rules were kept beside the new ones without saying which applies. All can be fixed in place with small edits. Finding 6 is cheapest to fix now, before anything else reads the output.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/api-consistency-review-2026-12-29-priority-levels.md, structured per the api-consistency-reviewer skill."
- **Answered:** the four named surfaces and both escalated points. Every printed word is handled somewhere in the skill, but its steps do not agree with each other (findings 1, 4, 5). `--sorted` is missing from the `--land-cycle` header and also lifts the "gone" rule (finding 8). The mistyped path is confirmed, and it also turns off the `--start` refusal (finding 2).
- **Out of scope:** whether a priority list is the right design, performance, security, the 109 proposed list lines, and a full test run.
- **Escalate:** finding 3's first part is a hole in the owner-only rule, so the orchestrator should treat it as a correctness fault, not only a consistency one. Findings 2 and 3 need new test cases.
