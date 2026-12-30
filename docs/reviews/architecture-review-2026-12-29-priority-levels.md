Commit: 69b09af0

# Architecture Review — feat/priority-levels

**Scope:** `git diff main...HEAD` on `feat/priority-levels`
**Date:** 2026-12-29
**Based on:** `docs/reviews/code-fact-check-report-2026-12-29-priority-levels.md`
**Trigger categories:** data models (a new persisted format, `docs/working/priorities.md`) and public APIs (`--check-level`, `--sorted`). No security review of this diff was available, so no boundary labels are cited.

### Dependency Map

- `scripts/lib/dev-cycle-read.sh` owns the grammar: `LEVELS`, `LEVELKEY_AWK`, `LEVELS_AWK`, `check_level`.
- `scripts/dev-cycle.sh` (`--check-level`) and `scripts/build-loop.sh` (`dispatch`, `levels_kept`) depend on the lib. The lib depends on neither, so the direction is right.
- `skills/dev-cycle/SKILL.md` depends on the output words of both scripts and holds the rest of the policy.
- State: a brief's go comes from one of two places. For a brief with a go question it is the `approve-STEM` entry, copied to the brief's `Applied:` line. For any other it is the brief's line in the list, read live and stored nowhere else.

The probes below ran in throwaway repos made by the branch's own test fixture, with the branch's `scripts/build-loop.sh`.

### Findings

#### 1. The start gate knows only the "no", and the cycle can erase a "no" from the list

**Severity:** Coupling
**Location:** `scripts/build-loop.sh:2277-2278`, `scripts/build-loop.sh:3069`, `skills/dev-cycle/SKILL.md:1692-1693`
**Move:** #2 responsibility boundaries, #7 coupling surface
**Confidence:** High (probed)
**Legibility-target:** for-author

**Evidence:**

```
  elif lv="$(check_level "$a")"; [[ "$lv" == skip\ * ]]; then x="${lv#*: }"
  elif [[ "$lv" == no\ * ]]; then lv="${lv#no }"; x="the owner's priority list ($LEVELS) holds it under ${lv%% *}, not under 1"
```

```
END { for (k in ol) if (!(k in here) && !(k in said) && ol[k] != "new" && ob[k] == "-") print "\"" k "\" is gone from " ol[k] ", and names no brief" back }'
```

```
- With a priority list (step 8), a brief with no such entry starts only while `--check-level BRIEF`, run now,
  prints `go`, the lowest N first; its `10.` line adds `(level 1)`. One that has left level 1 since it started is
```

The rule is "starts only while it prints `go`", but `dispatch` refuses two words and lets every other one through, `unlisted` included. So the positive half of the go is held by prose alone (S4). `levels_kept` then lets the cycle turn a "no" into `unlisted`: it may remove any line that names a brief, whatever that brief's status, and under 2, 3 or Dropped it may also strip the ` Brief:` part.

Probe: a brief listed under `## Dropped` was refused by `--start`. After a cycle commit that only deleted the line (`--cycle-diff` printed `ok`), the same `--start` printed `ok` and made the branch. Stripping the path from the Dropped line also passed `--cycle-diff`. The skill's prose still stops both cases; the script does not.

**Recommendation:** With a list present, let `dispatch` pass only on `go` or `none`, and on `unlisted` only when a questions file holds an `approve-STEM` or `reapprove-N-STEM` entry for the brief. In `levels_kept`, let a sorted line go only when its brief does not read `open`, and refuse a removed or changed brief path under 2, 3 and Dropped as under 1.

#### 2. A brief from before the list has no route for a substantial surprise

**Severity:** Coupling
**Location:** `skills/dev-cycle/SKILL.md:1361-1362`, `:1375-1380`
**Move:** #2 responsibility boundaries
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**

```
**The priority list.** Once the default branch holds `docs/working/priorities.md`, the owner's sort there is the
go, and no `approve-STEM` or `reapprove-` entry is filed. It has one line per item under `## 1, build` (the go,
```

```
  further, and any substantial surprise (above) sends the line back to New, saying what changed, until the
  owner moves it up again.
- **From before the list.** A brief with an `approve-STEM` entry gets no line, and its answer keeps its meaning; an
```

For a brief that was approved by question, a surprise used to be a new `reapprove-` entry. With the list present that entry is forbidden, and the replacement (send the line back to New) needs a line the brief is not allowed to have. Its old `[1]` therefore keeps covering work that grew, or the cycle improvises. No open brief hits this today except this one, but any repo that adopts the list with builds in flight does.

**Recommendation:** Say that a brief with an `approve-STEM` entry keeps the whole question route, `reapprove-` included, until it closes. That also keeps one owner of the go per brief.

#### 3. When the list and a go question disagree, three passages decide it differently

**Severity:** Coupling
**Location:** `skills/dev-cycle/SKILL.md:1379-1380`, `:1686-1693`, and step 7's go check (`:927-949`)
**Move:** #7 coupling surface (one fact, two sources)
**Confidence:** High for the text, Medium for how a session would read it
**Legibility-target:** for-author

**Evidence:**

```
  open one is still asked. If the owner lists it anyway, a no in either place is a no, and with the entry
  open the list decides.
```

```
- a brief's first run (DISPATCHED 0, absent or not), and every run of a brief with an `approve-STEM`
  or `reapprove-` entry, starts only when, on the default branch, its `Applied:` line holds its
  newest such entry's `Q-NNN=go`, `--check-answer Q-NNN` prints `keep` and the rest of the go check
```

- **Open entry, line in level 1:** step 8 says the list decides; steps 7 and 10 hold the brief (the fact-check's Claim 33).
- **Entry answered `[3] hold`, line in level 1:** a hold is not a "no" in step 7's words, so step 8 does not name the case, and step 10 holds it. The owner's newer, explicit go does nothing. This one is not in the fact-check.
- **No entry, first run, line in level 1:** step 10's first bullet covers every first run and asks for a `Q-NNN=go` that cannot exist. The list bullet follows as an addition and does not say it replaces the first. Read literally, no listed brief ever starts, and it is reported as `awaiting go: STEM`.

**Recommendation:** Pick one owner per brief and state it once, in step 8: a brief with a go question is decided by it, any other by the list. Then limit step 10's first bullet to briefs that have such an entry (or to a repo with no list), and point to step 8 from steps 7 and 10. If the list should win over an open or held entry, that one sentence is the place to say so.

#### 4. "New, not sorted" stores two different facts

**Severity:** Coupling
**Location:** `skills/dev-cycle/SKILL.md:935-938`, `scripts/lib/dev-cycle-read.sh:1181-1197`
**Move:** #3 module boundary (the format's meaning leaks out of the reader)
**Confidence:** High for the ambiguity, Medium for its frequency
**Legibility-target:** for-author

**Evidence:**

```
- With a priority list (step 8), run `--check-level BRIEF` too. A `no` from `--check-level BRIEF` is a no, given
  when the commit that moved the line landed (`no dropped` counts as a `drop`; after the cycle's own move to New,
  a finished branch gets a merge entry, as for any surprise). On its `skip`, or `unlisted` with no `approve-STEM`
```

`no new` means either "the owner took the go back" (nothing merges) or "the cycle sent it back to be asked again" (file a merge entry). The outcomes differ, and neither the file nor `--check-level` says which it is. A session has to find the commit that moved the line and decide whose it was. The `--sorted` route makes that harder, because the owner's spoken move to New is also written in the cycle's own commit.

**Recommendation:** Make the difference readable from the file. The smallest form is a fixed mark the cycle must put on a line it sends back (for example ` Sent back: WHY` before the brief's path), required by `levels_kept` and printed by `check_level` as its own word. Failing that, treat every `no new` alike and always file the merge entry, which asks the owner either way.

#### 5. The taken-back go stops a start in code but a merge only in prose

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:935-938`; `scripts/build-loop.sh:2277-2278` is the only caller in the gate
**Move:** #8 extension points
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `docs/working/research-2026-12-29-priority-levels.md:73`: "**The merge half of the later no** stays with the skill's go check. A script refusal of the merge is the later-no build's own follow-up and should cover both the question and the list."

The deferral is recorded and has a line in the first list (suggested level 2), so it is not an oversight. It matters because the owner's how-to text promises the result without a qualifier: "its unmerged work does not merge". `check_level` is already in scope where `--merge` runs, so the list half is cheap once finding 4 is settled.

**Recommendation:** Keep the deferral, and do the follow-up after finding 4, so that `--merge` can refuse on an owner's "no" without refusing the cycle's own send-backs.

#### 6. Owner and cycle write the same region of one file, and a conflict stops the cycle

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1366-1368`, `:1660-1662`
**Move:** #7 coupling surface
**Confidence:** Medium (the conflict is probed, its frequency is not known)
**Legibility-target:** for-author

**Evidence:** `:1662`: "`-X`). A conflict: `git -C WT merge --abort`, then a stop."

The cycle adds items under New, and the owner sorts by cutting lines from New. Probe: the cycle appended a line at the end while the owner moved the last New line to level 1 on main; `git merge` ended in `CONFLICT (content)`. The iteration then stops, with its unrelated work unlanded. It needs an owner commit during an iteration, and is most likely in the first weeks, while 109 lines wait in New. The other shared files have the same exposure, but the owner does not routinely cut lines from them.

**Recommendation:** Say in step 9 that a conflict only in the priority list is resolved by taking main's copy whole and making the cycle's own additions again. `--land-cycle` already judges the result, so this is safe to allow.

#### 7. `levels_kept` re-implements the reader's failure protocol

**Severity:** Minor
**Location:** `scripts/build-loop.sh:3075-3082`
**Move:** #7 coupling surface
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**

```
      bad$'\t'*) echo "refuse $LEVELS: its $s copy: ${w#*$'\t'}"; return 1 ;;
      odd\ *|unbalanced\ *) echo "refuse $LEVELS: its $s copy has a code fence, comment or character the reader refuses ($w)"; return 1 ;;
```

The grammar has one owner, but its row format and three failure words are read in two places: here, and in `check_level` through `main_file`. `dispatch` adds a third by cutting the reason out of a printed sentence (`${lv#*: }`). A new failure word would be taken as an item row here. The same shape is used for other files in this script, so it follows local practice.

**Recommendation:** Optional: have the reader mark item rows (a leading `item` field), so that anything else is refused by default.

#### 8. Nothing checks the title join between the list and the roadmap

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:861-864`, `docs/working/research-2026-12-29-priority-levels.md:77`
**Move:** #7 coupling surface
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `docs/working/research-2026-12-29-priority-levels.md:77`: "The title joins them."

The split of facts is sound (order and go in the list; motive, signal and history on the roadmap), and all 109 titles of the first list are found as bold titles on the roadmap today. A later rename on the roadmap breaks the join with nothing printed, and a line the owner types by hand has no roadmap item at first.

**Recommendation:** None needed now. If a mismatch is seen, a digest line naming list titles the roadmap lacks would be enough.

### What Looks Good

- One grammar in the shared lib, with both scripts as callers, and a malformed file that is never partly read (H2, S3).
- For a listed brief the go is read live and copied nowhere, so there is no cached approval to go stale.
- `none` and `unlisted` are separate words, so a repo with no list keeps its old behaviour, and one revert undoes the change.
- `--land-cycle` judges the merge result against main, so a stale cycle branch cannot put back a go the owner removed.
- Extending `writable` gives the build-branch refusal, the self-merge floor and `--check-fix` for free.
- Keeping the reader in the existing lib is the right trade under S3, although the lib is already 1,770 lines.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The start gate knows only the "no", and the cycle can erase one | Coupling | `scripts/build-loop.sh:2277`, `:3069` | High |
| 2 | No surprise route for a brief from before the list | Coupling | `skills/dev-cycle/SKILL.md:1361`, `:1375` | High |
| 3 | List against go question: three passages disagree | Coupling | `skills/dev-cycle/SKILL.md:1379`, `:1686` | High / Medium |
| 4 | "New" stores two facts | Coupling | `skills/dev-cycle/SKILL.md:935` | High / Medium |
| 5 | A taken-back go stops a merge only in prose | Minor | `skills/dev-cycle/SKILL.md:935` | High |
| 6 | Two writers in one region; a conflict stops the cycle | Minor | `skills/dev-cycle/SKILL.md:1660` | Medium |
| 7 | The reader's failure protocol is read twice | Minor | `scripts/build-loop.sh:3075` | Medium |
| 8 | The title join is unchecked | Informational | `docs/working/research-2026-12-29-priority-levels.md:77` | High |

### Overall Assessment

The structure is sound: one parser, the right dependency direction, and no second stored copy of a listed brief's go. Nothing here needs restructuring, and all findings can be fixed in place. The weak point is ownership of the go while two sources exist. The skill does not name one owner per brief, and the start gate treats "no information" as permission. The most important fix is finding 1, since it moves the rule the owner cares about most, that only level 1 starts, from prose into the script. Finding 3 comes next, because step 10 read literally never starts a listed brief.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/architecture-review-2026-12-29-priority-levels.md, structured per the architecture-review skill."
- **Answered:** who owns the go for a brief (findings 2 and 3), whether two sources can disagree and what decides (findings 3 and 4), and whether the skill's check belongs in a script (finding 1 now, finding 5 as the recorded follow-up).
- **Out of scope:** correctness of the awk beyond the probes, flag naming, security, performance, and the wording of the first list. The full test suite was not run.
- **Escalate:** the author has to choose whether the list or an open or held go question wins (finding 3); criterion 6 of the brief says only that recorded goes, holds and drops "keep their meaning".
