Commit: 69b09af0

# Tech debt triage: priority levels, pass 1 (advisory)

**Scope:** `git diff main...HEAD` on `feat/priority-levels`, and only debt the diff adds or worsens. I read the changed code, its callers, the skill sections that use the list, the research doc's first list and the git history. I ran one probe of the list reader on a throwaway file. I did not run the test suites.

**Verdict:** no debt here blocks the merge. T1 to T4 are each a few lines of text and are cheapest now, while the skill is open for the fact-check fixes. T5 to T7 can be carried.

---

## Tech Debt Triage: T1, the Riders step does not know about the list

**Severity:** Medium · **Confidence:** High on the mechanism (read, and the reader probed), Medium on how often it will happen · **Legibility-target:** for-author

**Location:** `skills/dev-cycle/SKILL.md:1382-1396` (Riders, unchanged by the diff), `skills/dev-cycle/SKILL.md:1366-1370` (what the cycle writes), `scripts/build-loop.sh:3069`, `scripts/lib/dev-cycle-read.sh:1167`
**Nature:** a new source of truth beside an old step that still edits only the old one
**Cost of Deferral:** `+1 orphaned list line per rider built`

**Evidence:**
```
(`riders: IDEA; IDEA`), and delete it from Ideas in the same edit.
```
```
  there, add ` Brief: PATH` at a line's end, and take out a line whose brief is done or dropped.
```
```
  if (b != "-") { if (b in at) bad("lists the brief " b " again (line " at[b] ")"); else at[b] = NR }
```
- A rider is an Idea folded into another item's brief. The step deletes it from the roadmap and says nothing about its line on the list.
- That line cannot take the host brief's path. My probe of two lines with one brief printed `bad	line 4 lists the brief 2026-10-01-x.md again (line 3)`, and a bad list starts nothing.
- The gate also refuses to remove a sorted line that names no brief (`is gone from ... and names no brief`), so the line has to pass through New first.
- The rider tests (a) to (d) do not ask for the Idea's level, so one the owner put under Dropped or 3 can still ride into a level 1 build.

### Carrying Cost: Medium
A leftover level 1 line has no brief, so "write the brief of an item that has none" points the cycle at work already built. A leftover line elsewhere is noise the owner reads.

### Fix Cost
- **Scope:** localized, two sentences in Riders
- **Effort:** under an hour
- **Risk:** low; text only
- **Incremental?** yes

### Urgency Triggers
- The first brief written after the list exists. At least one line of the first list ("Two sentences still say that memory lives in the project's volume") says it rides with another change.

### Recommendation

**Recommendation:** Fix now

Add to Riders: with a priority list, an Idea under Dropped or 3 does not ride, and a rider's line goes to New naming the brief it rides in, then comes out once that brief is done.

---

## Tech Debt Triage: T2, list and roadmap are joined by a title that nothing compares

**Severity:** Medium · **Confidence:** High that no check exists, Medium on the drift rate · **Legibility-target:** for-author

**Location:** `skills/dev-cycle/SKILL.md:862-864`; `scripts/build-loop.sh:2784-2799` (`ROADMAP_AWK`); `scripts/lib/dev-cycle-read.sh:1181` (`check_level`)
**Nature:** one item stored in two files, with a free-text key
**Cost of Deferral:** `+1 broken join per roadmap item retitled, merged or split`

**Evidence:**
```
reorder their stated priorities. With a priority list (step 8), no such entry is filed: the
list holds the order and the go, the roadmap the motive, signal, holds and history, joined by
the item's title. Each new Next item or Idea then gets its line under New, not sorted, and Next has no ranks.
```
- All 109 titles of the first list are found in `docs/roadmap.md` today, so the join starts clean.
- `ROADMAP_AWK` checks the preamble, the `## ` headings and brief names. It lets a title change pass. `check_level` reads only the list.
- No rule tells the cycle to keep a listed item's title. Step 6 rewrites Now, Next and Ideas every iteration.

### Carrying Cost: Medium
A broken join is silent. The owner's go stays on a line whose motive and holds can no longer be found, or the retitled item is filed under New a second time. Finding it takes a comparison of 109 lines with a 248 KB file.

### Fix Cost
- **Scope:** localized: one sentence now; a script comparison later, about 15 lines with a test
- **Effort:** minutes for the sentence, hours for the script
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The planned page with dragging, which would show an item's roadmap text beside its line.

### Recommendation

**Recommendation:** Fix opportunistically

Write the sentence now: a listed item keeps its roadmap title, and a retitle sends its line to New. File the script comparison as a roadmap item, and build it if a mismatch is seen.

---

## Tech Debt Triage: T3, the list's rules sit in eight places in a 1,791-line skill

**Severity:** Medium · **Confidence:** High · **Legibility-target:** for-author

**Location:** `skills/dev-cycle/SKILL.md:862`, `:935`, `:1267`, `:1361-1380`, `:1614`, `:1633`, `:1692`, `:1773`
**Nature:** duplicated rule text; two go regimes side by side
**Cost of Deferral:** `+1 more place to keep in step per change to the go rule`

**Evidence:**
```
  entry, no run starts, but a merge goes ahead.
```
```
  open one is still asked. If the owner lists it anyway, a no in either place is a no, and with the entry
  open the list decides.
```
```
- With a priority list (step 8), a brief with no such entry starts only while `--check-level BRIEF`, run now,
```
- What a brief may do depends on two inputs: its `approve-STEM` state and its level. Steps 7, 8 and 10 each state part of the answer.
- They already disagree. Fact-check Claim 33 found that steps 7 and 10 contradict "with the entry open the list decides", and Claim 32 found the fix-brief case unstated in step 10.
- The plan names this risk ("a rule stated far from where it is used is missed") and answers it with pointers, but steps 7 and 10 restate the rule as well as pointing to it.
- The file changes often (111 commits since 2026-11-29), and this diff adds 3,431 bytes to it.

### Carrying Cost: Medium
It has produced one contradiction before merging. The question-per-brief regime cannot be retired, because repos with no list keep it.

### Fix Cost
- **Scope:** localized to the skill, plus the phrases pinned in `test/scripts/priority-levels.bats:103-111`
- **Effort:** one to two hours
- **Risk:** medium: a reworded go rule can start or hold the wrong build, and only text pins guard it
- **Incremental?** yes

### Urgency Triggers
- The Claim 32 and 33 fixes, which edit these sentences anyway.
- The planned split of this skill into smaller files.

### Recommendation

**Recommendation:** Fix now

Fix it as part of Claims 32 and 33. Put one small table in "The priority list" (entry state by level, giving "may start" and "may merge"), and let steps 7 and 10 name that table instead of restating cases.

---

## Tech Debt Triage: T4, the cycle's own files are listed by hand in many places

**Severity:** Medium · **Confidence:** High · **Legibility-target:** for-author

**Location:** source: `scripts/lib/dev-cycle-read.sh:257` (`writable`). Copies without the new file: `scripts/build-loop.sh:497-504`, `scripts/build-loop.sh:2512`, `scripts/dev-cycle.sh:28-33`, `skills/dev-cycle/SKILL.md:218-220`
**Nature:** duplication of an enumerated list (constraint S3, one source of truth per rule)
**Cost of Deferral:** `+4 stale lists per new cycle file`

**Evidence:**
```
  [[ "$1" =~ ^docs/roadmap\.md$|^docs/working/(questions|questions-archive|idea-log|watching|priorities|roadmap-from-questions)\.md$ ]] || isrecord "$1" || isweekly "$1" || anybrief "$1"
```
```
Never write the questions files, docs/working/watching.md, the roadmap, docs/dev-cycle.md or any other brief.
```
```
#             (roadmap, questions files, idea log, watching.md, the listing
```
- The duplication is older than this branch. The diff worsens it: it updates the source and leaves four copies stale (fact-check Claims 20, 22, 23 and 28).
- The skill's copy already lacked `watching.md`, so the last new file left the same gap.
- `build-loop.sh:2512` matters most, because it is the prompt each build loop gets. The gate still refuses the write, so the cost is a wasted round and not a wrong merge.

### Carrying Cost: Medium
Each new cycle file leaves false comments, and reviews then spend findings on them.

### Fix Cost
- **Scope:** three files, text only
- **Effort:** under an hour
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- None beyond the four fact-check fixes, which touch the same lines.

### Recommendation

**Recommendation:** Fix now

Add the file to the loop prompt at `:2512`. In the two script headers and the skill, replace the list with "the files the lib's `writable` names", so the next file needs no edit there.

---

## Tech Debt Triage: T5, the final message prints every unsorted line, and the list starts with 109

**Severity:** Low · **Confidence:** High on the size (counted), Medium on how long it lasts · **Legibility-target:** for-orchestrator-synthesis

**Location:** `skills/dev-cycle/SKILL.md:1773`; `docs/working/research-2026-12-29-priority-levels.md` ("The first list")
**Nature:** output with no upper bound
**Cost of Deferral:** `+109 lines (about 23 KB) per iteration until the owner sorts`; near zero afterwards

**Evidence:**
```
with a priority list (step 8) level 1 in order, each line saying running, waiting or finished, then the lines under New, not sorted, in full, and only a count of the rest
```
- All 109 lines of the first list are under New, and they come to 22,820 bytes.
- Brief criterion 7 asks for "only the items the owner has not sorted, not the whole list". On the first iterations those are the same thing.

### Carrying Cost: Low
It repeats a long block in each final message and hides the lines that need an answer. It ends once the owner sorts.

### Fix Cost
- **Scope:** one clause
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The first iteration after the list is created.

### Recommendation

**Recommendation:** Fix opportunistically

Print in full the lines added this iteration and those suggested 1 (5 in the first list), then a count and the file's path. This narrows criterion 7, so the orchestrator should decide it.

---

## Tech Debt Triage: T6, the how-to and first list live only in a research doc

**Severity:** Low · **Confidence:** Medium · **Legibility-target:** for-orchestrator-synthesis

**Location:** `docs/working/research-2026-12-29-priority-levels.md` ("The first list", "For the dev cycle"); `skills/dev-cycle/SKILL.md:1361`
**Nature:** missing bootstrap step
**Cost of Deferral:** `+1 hand-built list per repo that adopts it`; the snapshot also ages with each roadmap change before the list is created

**Evidence:**
```
1. Create `docs/working/priorities.md` from "The first list", in the first iteration that runs a gate holding this change.
```
```
**The priority list.** Once the default branch holds `docs/working/priorities.md`, the owner's sort there is the
```
- The skill says what happens once the file exists, not who creates it or what its opening text says. For this repo the research doc covers that.
- For any other repo nothing does. The brief puts other repos out of scope beyond keeping today's behaviour.

### Carrying Cost: Low
No other repo uses a list yet, and one without a list works as before.

### Fix Cost
- **Scope:** localized: a short template and one sentence in the skill
- **Effort:** under an hour
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- A second repo wants a priority list.
- The research doc is archived before the list is created.

### Recommendation

**Recommendation:** Carry intentionally

Make sure the merge entry or final message names the "For the dev cycle" section, so the creation step is not lost. Add the template when a second repo wants it.

---

## Tech Debt Triage: T7, 121 net lines on three long scripts, and one more handler for unreadable files

**Severity:** Low · **Confidence:** High · **Legibility-target:** for-orchestrator-synthesis

**Location:** `scripts/build-loop.sh` (3,315 lines), `scripts/lib/dev-cycle-read.sh` (1,770), `scripts/dev-cycle.sh` (839); `scripts/build-loop.sh:3081`
**Nature:** file size, minor duplication
**Cost of Deferral:** `+0 — inert` for this diff

**Evidence:**
```
      odd\ *|unbalanced\ *) echo "refuse $LEVELS: its $s copy has a code fence, comment or character the reader refuses ($w)"; return 1 ;;
```
- `levels_kept` prints the reader's raw code in brackets. The other handlers turn it into words with `oddwhy`, as `main_file` does.
- The plan gives its reason for not adding a file: a new lib file needs its own entry in `scripts/d6.sh` or a check before use. The new code sits in named functions with one caller each per script.

### Carrying Cost: Low
The new functions are self-contained. The message names the file and the problem, only less plainly.

### Fix Cost
- **Scope:** localized for the message; cross-cutting for a split of the scripts
- **Effort:** minutes for the message, days for a split
- **Risk:** low for the message, high for a split of gate code
- **Incremental?** yes

### Urgency Triggers
- None identified.

### Recommendation

**Recommendation:** Carry intentionally

A split of gate code costs more than these lines do. Reuse `oddwhy` if the function is edited for another reason.

---

## Triage Summary

| # | Debt item | Severity | Carrying Cost | Cost of Deferral | Fix Cost | Urgency | Recommendation |
|---|---|:---:|:---:|---|:---:|---|---|
| T1 | Riders step ignores the list | Medium | Medium | +1 orphaned line per rider built | Under an hour | First brief after the list exists | Fix now |
| T2 | Title join is unchecked | Medium | Medium | +1 broken join per retitle | Minutes, then hours | Page with dragging | Fix opportunistically |
| T3 | List rules in eight places | Medium | Medium | +1 place per go-rule change | 1-2 hours | Claims 32 and 33 | Fix now |
| T4 | Cycle's own files listed by hand | Medium | Medium | +4 stale lists per new file | Under an hour | Claims 20, 22, 23, 28 | Fix now |
| T5 | Final message has no bound on New | Low | Low | +109 lines per iteration until sorted | Minutes | First iteration with the list | Fix opportunistically |
| T6 | How-to only in the research doc | Low | Low | +1 hand-built list per repo | Under an hour | A second repo | Carry intentionally |
| T7 | Growth of long scripts; raw reader code in one message | Low | Low | +0 (inert) | Minutes, or days for a split | None | Carry intentionally |

Failure cost is left out: the gate refuses the harmful cases, and I have no evidence for an incident rate.

### Recommended Order
1. T3 and T4, in the same edit as the fact-check fixes, since they touch the same lines.
2. T1 and the one sentence of T2, both in the skill.
3. T5, once the orchestrator has decided whether criterion 7 allows it.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/tech-debt-triage-2026-12-29-priority-levels.md, structured per the tech-debt-triage skill."
- **Answered:** seven debt items that the diff adds or worsens, each with carrying cost, fix cost, triggers and a recommendation, and a ranking.
- **Out of scope:** debt that was there before and is not worsened; correctness, security and performance; whether a priority list is the right design; the test suites, which I did not run.
- **Escalate:** T1 has a behaviour side as well as a debt side: an Idea the owner dropped can still ride into a level 1 build. The orchestrator should weigh that against brief criteria 2 and 3. T5 needs a decision on criterion 7.
