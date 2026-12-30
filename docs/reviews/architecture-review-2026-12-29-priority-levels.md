Commit: b83da449

# Architecture Review — feat/priority-levels, pass 2

**Scope:** `69b09af0..b83da449` (the fix batch for pass 1); the rest of the branch as context
**Date:** 2026-12-29
**Based on:** `docs/reviews/code-fact-check-report-2026-12-29-priority-levels.md` (pass 2 summary)
**Trigger categories:** public APIs (`--check-level` output, `--sorted LEVEL:TITLE`, what `--start` accepts) and data models (which lines `docs/working/priorities.md` may hold). Boundary labels are from `docs/reviews/security-review-2026-12-29-priority-levels.md` (Commit: 69b09af0, this range's base).

### Dependency Map

- `scripts/lib/dev-cycle-read.sh` still owns the list's grammar. `scripts/dev-cycle.sh` and `scripts/build-loop.sh` depend on it, and it depends on neither.
- New in this range: `dispatch` in `scripts/build-loop.sh` reads the brief's `Applied:` line. That line's item format is defined only in `skills/dev-cycle/SKILL.md` and written only by the cycle, so the gate now depends on a format that lives in prose.

**Who owns the go for a brief now**

| Brief | Skill text (steps 7, 8, 10) | `--start` / `--prompt` |
|---|---|---|
| no list in the repo | newest go question, copied to `Applied:` | not checked |
| has a go question, unlisted | the go question | any `Q-NNN=go` on `Applied:` |
| has a go question, in level 1 | waits for the question's go | starts on the list alone |
| has a go question, under 2, 3 or Dropped | no | refused |
| has no go question, listed | the list | the list |
| has no go question, unlisted | no run, and nothing gives it a line (finding 2) | refused |

The skill now decides every disagreement between the two sources. The script agrees in all rows but the second and third (finding 3).

Probes ran in a throwaway repo made by the branch's own test fixture, with the branch's scripts.

### Findings

#### 1. The cycle can still delete the owner's sort of an open brief

**Severity:** Coupling
**Location:** `scripts/build-loop.sh:3077` (the `END` rule of `LEVELS_DIFF_AWK`); `skills/dev-cycle/SKILL.md:1369`
**Move:** #2 responsibility boundaries, #7 coupling surface
**Confidence:** High (probed)
**Legibility-target:** for-author

**Evidence:**

```
END { for (k in ol) if (!(k in here) && ol[k] != "new" && ob[k] == "-") print "\"" k "\" is gone from " ol[k] ", and names no brief" back }'
```

```
there, add ` Brief: PATH` at a line's end, and take out a line whose brief is done or dropped. All other
```

The skill allows a line to go only when its brief is done or dropped. `--cycle-diff` lets it go whenever it names any brief, so the two state different rules. This is the half of pass 1's finding 1 that the rubric's R1 does not cover: R1 says "no sorted line loses its path", which is true, but the whole line can go.

Probe: an open brief with `Applied: Q-7=go` stood under `## 3, later`, and `--start` refused it. A cycle change that only deleted the line got `ok` from `--cycle-diff`. After it landed, `--start` printed `ok` and made the branch. For a brief with no recorded go, `--start` now refuses, but the owner's level is still lost, and its finished branch changes from "nothing merges" to "file a merge entry". The rule sits on `B1`, and its effect shows at `B3` (security review at 69b09af0).

**Recommendation:** In `levels_kept`, let a sorted line that names a brief go only when that brief does not read `open` in the change being judged. Otherwise print the same "move it to New, not sorted, instead". No trust boundary moves.

#### 2. A brief with neither a line nor a go question has no owner for its go

**Severity:** Coupling
**Location:** `skills/dev-cycle/SKILL.md:1334-1336`, `:1362-1363`, `:1693-1695`; `guides/parallel-sessions.md:49`
**Move:** #2 responsibility boundaries
**Confidence:** High for the text, Medium for how a session would act on it
**Legibility-target:** for-author

**Evidence:**

```
go, and no `approve-STEM` or `reapprove-` entry is filed (but see "From before the list"). It has one line per item under `## 1, build` (the go,
```

```
the item's title, which stays the roadmap's while it is listed. Each new Next item or Idea then gets its line under New, not sorted, and Next has no ranks.
```

```
  `awaiting go: STEM` when `unlisted`, `answer not read: STEM (WHY)` on a `skip`. One that has left level 1 since it started is
```

Without a list, step 8 files a question for a brief "written or started by hand". With a list that question is not filed, and no passage gives the brief a line in its place: only a new Next item or Idea gets one, and a hand-written brief goes straight to In flight. "From before the list" does not cover it either, since that asks for an existing entry. The same holds for a brief that was already running, with no entry, when the list was created. The new `unlisted` rules in step 10 and `dispatch` then hold it correctly, but as `awaiting go: STEM`, with nothing the owner was asked to answer. The guide tells the owner that a level 1 line is the go, not that they must add the line themselves.

**Recommendation:** In step 8's "What the cycle writes", add: an open brief that is `unlisted` and has no go entry gets a line under New, with its path. Say the same in the guide's parenthesis.

#### 3. The script and the skill choose between the two sources by different tests

**Severity:** Minor
**Location:** `scripts/build-loop.sh:2282-2285`; `skills/dev-cycle/SKILL.md:1378-1381`, `:1687-1692`
**Move:** #7 coupling surface
**Confidence:** High (probed)
**Legibility-target:** for-author

**Evidence:**

```
  # From before the list: its go is the answered question its Applied: line holds.
  elif [[ "$lv" == unlisted\ * ]] && ! git cat-file blob "$MAIN_SHA:$a" | awk '/^Applied:.* Q-[0-9]+=go(,|[ \t\r]*$)/ { ok = 1 } END { exit !ok }'; then
```

(the second line is cut after `then`; the rest sets the refusal text)

```
  owner lists it anyway, a no in either place is a no, and under 1 it still waits for its entry's go: the final
```

The skill asks whether the brief has a go question, and then whether the newest one reads `keep`. The script asks what the list says, and then whether `Applied:` holds a go. Two rows of the table differ:

- **Level 1 and a held question.** Probe: a brief in level 1 with `Applied: Q-7=hold` started.
- **Unlisted and an unanswered question.** Probe: a brief with `Applied: Q-7=go` started while `--check-answer Q-7` printed `open Q-7`. A newer `reapprove-` question that is still open leaves the older `go` on the line in the same way, so the surprise it asks about does not stop a start in code.

The comment calls the item "the answered question", but the script never reads the question. Neither case is a regression: before this branch no go was checked here at all, and the skill's go check still holds both. The research doc's follow-up 3 records "the older go questions" as left, but not that a level 1 line passes over a hold.

**Recommendation:** In this change, correct the comment and the `--start` header to say that only the cycle's note is read, and add the level 1 case to follow-up 3. In that follow-up, write one function for the brief's go: find its newest `approve-` or `reapprove-` entry, use the existing `check_answer` on it, and ask the list only when there is none. `--merge` can then call the same function.

#### 4. The rule is now consistent, but stated in several places, and two copies lag

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1687`, `:1693`; `guides/owner-questions.md:49`
**Move:** #7 coupling surface (S3: one source per rule)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**

```
- a brief's first run (DISPATCHED 0, absent or not), and every run of a brief with an `approve-STEM`
```

```
- With a priority list (step 8), a brief with no such entry, its first run too, needs no `Q-NNN=go`: it starts only while `--check-level BRIEF`, run now,
```

`guides/owner-questions.md:49`: "No `approve-` entry is filed; one filed earlier keeps its answer."

The choice between list and question is written out in step 7 (two bullets), step 8 (the opening and "From before the list"), step 10 (two bullets), and two guides. They agree on the outcome now. Two places still need the reader to combine them: step 10's first bullet claims every first run and its second takes some back, and the guide does not know that a brief from before the list can still get a `reapprove-` entry, which this range added. The next change to the rule has to find every copy.

**Recommendation:** Keep the full rule in step 8. Start step 10's first bullet with "with no priority list, or for a brief with a go entry" so that the two bullets do not overlap, and add "(and any `reapprove-` for it)" to the guide.

#### 5. A rider taken from level 1 or 2 loses the owner's sort when it is left out

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1389`, `:1393`, `:1396-1397`
**Move:** #7 coupling surface
**Confidence:** Medium (read, not run)
**Legibility-target:** for-author

**Evidence:**

```
(`riders: IDEA; IDEA`), and delete it from Ideas in the same edit (its line on the priority list goes to New, naming the brief it rides with, and is taken out in the next iteration). An Idea that passes (a) and fails another test stays, and the record's
```

The range rightly keeps ideas under 3 and Dropped from riding. An idea under 1 or 2 may still ride, and its line is moved to New and then deleted as soon as the brief is written, before anyone knows whether the loop will build it. If the loop leaves it out, step 6 returns it to Ideas, and it then gets a fresh line under New. The owner sorts the same item twice, and for level 1 a go they gave is gone, which works against the brief's own measure of owner messages per build. The two-step removal exists only because `--cycle-diff` refuses to delete a sorted line without a brief.

**Recommendation:** Let only ideas that are unlisted or under New ride. An item in level 1 has its own go and gets its own brief.

#### 6. Three structural items from pass 1 are still open by choice

**Severity:** Informational
**Location:** `docs/reviews/code-review-rubric-2026-12-29-priority-levels.md`, rows C5, C6 and C7
**Move:** #8 extension points
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**

```
| C5 | A go taken back stops a start in code, but a merge only in prose | architecture 5 | Minor | for-orchestrator-synthesis | 2026-12-29 `fix/later-no-stops-build` (inherited) | Deferred |
```

The merge half in prose (C5), the conflict when owner and cycle both edit the end of New (C6) and the second reading of the reader's failure words (C7) are unchanged by this range and no worse. C5 is easier now: `no BRIEF new` is no longer an owner's no, so a merge refusal can key on the level alone.

**Recommendation:** None for this change. Build C5 with the function of finding 3.

### What Looks Good

- `dispatch` now passes on a positive reason only (`go`, `none`, or a recorded go). An unlisted brief with no go is refused in code, not only in prose (H2, S4).
- "From before the list" keeps one source per brief until it closes, `reapprove-` included. This settles pass 1's findings 2 and 3 in the skill text.
- Treating `new` as "ask at the merge" removes the need to know who moved the line (pass 1's finding 4) without a new mark in the file.
- `--sorted LEVEL:TITLE` records what the owner said, not just which item they named, and no longer excuses a deletion.
- Outside New, a line's brief can no longer be changed or removed, one rule for all four headings.
- `--check-level` prints its argument right after the word, as `--check-answer` does.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The cycle can delete the owner's sort of an open brief | Coupling | `scripts/build-loop.sh:3077` | High |
| 2 | A brief with no line and no question has no owner for its go | Coupling | `skills/dev-cycle/SKILL.md:1362`, `:1693` | High / Medium |
| 3 | Script and skill choose between the sources by different tests | Minor | `scripts/build-loop.sh:2282-2285` | High |
| 4 | The rule is stated in several places, and two copies lag | Minor | `skills/dev-cycle/SKILL.md:1687`, `guides/owner-questions.md:49` | Medium |
| 5 | A rider from level 1 or 2 loses the owner's sort | Minor | `skills/dev-cycle/SKILL.md:1393` | Medium |
| 6 | Three deferred items, unchanged | Informational | rubric rows C5, C6, C7 | High |

### Overall Assessment

The range improves the structure. The skill now names one owner of the go per brief and a rule for each disagreement, and the start gate no longer treats "no information" as permission. Everything left can be fixed in place. The most important concern is finding 1: the gate meant to keep the owner's sort still lets the cycle delete a sorted line of an open brief, which with an old recorded go starts the build. Finding 2 is a missing sentence, but without it a hand-written brief waits for a go nobody asks for. Finding 3 is a known remainder and fits the planned follow-up.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/architecture-review-2026-12-29-priority-levels.md (overwriting pass 1's), structured per the architecture-review skill."
- **Answered:** who owns the go (the table; finding 2 is the one gap); whether two sources can disagree without a deciding rule (no in the skill text; the script decides two cases differently, finding 3); whether dispatch, the cycle-diff rule and the skill state one rule (nearly: findings 1, 3 and 4).
- **Out of scope:** awk correctness beyond the probes, flag naming, security, performance, the first list's content. The test suite was not run. `--prompt` was read, not probed; it shares `dispatch` with `--start`.
- **Escalate:** nothing needs the owner. For the security reviewer: finding 1's deletion route, beside the two-landing route the fact-check already passed on.
