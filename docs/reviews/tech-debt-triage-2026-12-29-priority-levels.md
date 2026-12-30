Commit: 1587a2d6

# Tech debt triage: priority levels, pass 3, the full branch (advisory)

**Scope:** `git diff main...HEAD` on `feat/priority-levels`: only debt the diff adds or worsens, and whether the declined rows C5 to C10 and C15 still stand. This replaces pass 1's report. I read the changed code with its callers, the skill steps that use the list, the rubric and the override rows. I ran one throwaway-repo probe of `--start`, one check of the suggested fix, and a comparison of the list's titles with the roadmap on main. I did not run the test suites.

**Verdict:** one item is worth fixing before the merge. D1 is a second parser for briefs, and it starts a held brief when a code fence quotes an `Applied:` line. The fix is one line and a test. D2 to D5 do not block. All seven declined rows still stand.

---

## Tech Debt Triage: D1, dispatch reads a brief's `Applied:` line with its own parser, which ignores code fences

**Severity:** Medium · **Confidence:** High (run) on the behaviour, Low on how often it will happen · **Legibility-target:** for-author

**Location:** `scripts/build-loop.sh:2288` (`dispatch`); lesser case `scripts/build-loop.sh:3101` (`levels_kept`); the parser they bypass is `scripts/lib/dev-cycle-read.sh:429-466` (`brief_fields`)
**Nature:** duplicated parser that breaks a stated invariant
**Cost of Deferral:** `+0 — inert` for the code; the exposure lasts while briefs from before the list are open
**Failure Cost:** Low × Med: a build the owner put on hold could start and spend quota. The skill's go check runs first and should catch it, and merges still ask.

**Evidence:**

The new reader, on one line of `dispatch`:
```
git cat-file blob "$MAIN_SHA:$a" | awk '/^Applied:/ { w = ""; n = split($0, a, ",");
```
The library's contract, and the skill's:
```
# (never the working tree), so a brief has one parser: for each key, the first
# line outside a fence (FENCE_AWK) that starts "Status:", "Branch:", "Policy:",
```
```
The readers trust only column-0 key lines (`Status:` and the rest) outside column-0 fences,
```
Probe: a list on main that does not hold the brief, then `--start`:

| Brief's text | Result | Should be |
|---|---|---|
| only a fenced `Applied: Q-7=go` | `ok`, started | refused |
| `Applied: Q-7=go, Q-7=hold`, then a fenced `Applied: Q-7=go` | `ok`, started | refused |
| `Applied: Q-7=go`, then a fenced `Applied: Q-9=redispatch` | refused, "holds no go" | started |

- The reader resets at each `Applied:` line, so the last line wins. One closed brief, `docs/working/briefs/closed/2026-10-29-convention-migrations-first.md:61-62`, does have two such lines. A go on the first of two is lost, which fails closed.
- `levels_kept` has the same habit in a safer direction. Its `grep -q '^Status: *open'` reads fenced lines too, so a stray one refuses the removal of a done brief's line. No brief in the repo has one today.

### Carrying Cost: Medium
A later change to the brief grammar must now find a parser that does not say it is one. It already gives a wrong answer in the probe.

### Fix Cost
- **Scope:** localized: one line in `dispatch` and two test cases
- **Effort:** under an hour
- **Risk:** low: `status_fields` has already refused a brief with a broken fence by this point
- **Incremental?** yes; the `Status:` grep can wait

### Urgency Triggers
- The first open brief with a go or hold that also quotes an `Applied:` line, which is plausible for briefs about this harness.

### Recommendation

**Recommendation:** Fix now

Run the awk as `env LC_ALL=C awk "$FENCE_AWK"'fence($0) { next } /^Applied:/ { ... }'` and drop the `w = ""` reset. I ran that program on the three cases above, on a go followed by a second `Applied:` line, and on a plain go and hold: all six gave the right answer. Add the two "started" rows to the dispatch test.

---

## Tech Debt Triage: D2, the go rule is still stated in three steps of the skill

**Severity:** Medium · **Confidence:** High · **Legibility-target:** for-author

**Location:** `skills/dev-cycle/SKILL.md:935-941` (step 7), `:1363-1384` (step 8), `:1690-1700` (step 10)
**Nature:** duplicated rule text; two go routes side by side
**Cost of Deferral:** `+1 place to keep in step per change to the go rule`

**Evidence:**
```
  branch gets a merge entry whose `**Open points:**` line says why the line is there. So too when it is `unlisted`
  with no go entry. On its `skip`, no run starts, but a merge goes ahead. A `go` is the `keep` of a brief with no
```
```
- a brief's first run (DISPATCHED 0, absent or not), and every run of a brief with an `approve-STEM`
```
```
- With a priority list (step 8), a brief with no such entry, its first run too, needs no `Q-NNN=go`: it starts only while `--check-level BRIEF`, run now,
```
- This is what is left of pass 1's T3. The contradiction it named is fixed (R2), but the structure is the same. T3 has no row of its own in the rubric or the override log.
- Pass 2 then found three more faults in this rule's text: A12, A13 and A14. This pass's known points add two: the queue sentence, and `taken back: STEM` in the wrong step.
- Step 10's first bullet still says every first run needs an `Applied:` go, and the second bullet takes that back.
- The skill grew from 152,648 to 157,414 bytes on this branch.

### Carrying Cost: Medium
Each review pass has found a fault in this rule. The older route must stay, because repos without a list use it.

### Fix Cost
- **Scope:** localized to the skill and the phrases pinned in `test/scripts/priority-levels.bats`
- **Effort:** one to two hours
- **Risk:** medium: only text pins guard it, and this is the last review pass, so a rewrite now would land unreviewed
- **Incremental?** yes

### Urgency Triggers
- The next change to the go rule, such as the roadmap item that adds the merge half (C5).
- The planned split of the skill.

### Recommendation

**Recommendation:** Fix opportunistically

Do not restructure it on this branch. File a roadmap item to ride with C5's: one table in step 8 (go entry by level, giving "may start" and "may merge"), which steps 7 and 10 name instead of restating.

---

## Tech Debt Triage: D3, a rider that returns to Ideas may not return to the list

**Severity:** Low · **Confidence:** Medium (read, not observed) · **Legibility-target:** for-author

**Location:** `skills/dev-cycle/SKILL.md:1396-1400` (Riders), `:864` (step 6)
**Nature:** an undo step that covers one of two files
**Cost of Deferral:** `+1 item missing from the list per rider returned`

**Evidence:**
```
(`riders: IDEA; IDEA`), and delete it from Ideas in the same edit (and its line under New).
```
```
Next items). Step 6 returns a rider to Ideas when its brief is dropped, or closes done
with the rider left out.
```
- The branch added the deletion of the list line. The return names only Ideas.
- Step 6 gives a line to "each new Next item or Idea", and it is unclear whether a returned one is new.

### Carrying Cost: Low
The item stays on the roadmap, but the owner no longer sees it where they sort.

### Fix Cost
- **Scope:** localized, one clause
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The first rider left out of a build after the list exists.

### Recommendation

**Recommendation:** Fix opportunistically

Add "and to New, where there is a priority list" to the return sentence, with the other text fixes that follow this pass.

---

## Tech Debt Triage: D4, the cycle's own files are still listed by hand

**Severity:** Low · **Confidence:** High · **Legibility-target:** for-orchestrator-synthesis

**Location:** source `scripts/lib/dev-cycle-read.sh:256-258` (`writable`); copies `scripts/build-loop.sh:503`, `scripts/build-loop.sh:2522`, `scripts/dev-cycle.sh:29`, `skills/dev-cycle/SKILL.md:218-219`
**Nature:** duplicated list, older than this branch
**Cost of Deferral:** `+4 lists to edit per new cycle file`

**Evidence:**
```
Never write the questions files, docs/working/watching.md, docs/working/priorities.md, the roadmap, docs/dev-cycle.md or any other brief.
```
```
#             (roadmap, questions files, idea log, watching.md, priorities.md, the listing
```
- Pass 1's T4 named four stale copies. All four now name the new file (A7), so nothing is wrong today.
- The fix added a name to each copy and kept the copies.

### Carrying Cost: Low
New cycle files are rare, and the gate refuses a wrong write whatever the text says.

### Fix Cost
- **Scope:** three files, text only
- **Effort:** under an hour
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next new cycle file.

### Recommendation

**Recommendation:** Carry intentionally

When the next file is added, have the two headers and the skill refer to `writable`. The loop prompt must keep its names, since a loop reads only the prompt.

---

## Tech Debt Triage: D5, more dense code in three long scripts

**Severity:** Low · **Confidence:** High · **Legibility-target:** for-orchestrator-synthesis

**Location:** `scripts/build-loop.sh` (3,332 lines), `scripts/lib/dev-cycle-read.sh` (1,777), `scripts/dev-cycle.sh` (841)
**Nature:** file size and line density
**Cost of Deferral:** `+0 — inert` for this diff

**Evidence:**
```
The three scripts and the skill are already over 500 lines; a new lib file would need an entry in `scripts/d6.sh`'s list, or its own check before use, so the additions stay where the reader is.
```
- The diff adds 168 lines to the scripts and removes 21.
- D1's parser sits inside an `elif` condition, which is part of why it is easy to miss.

### Carrying Cost: Low
Apart from D1, the new code is in named functions with a comment on each.

### Fix Cost
- **Scope:** cross-cutting for a split
- **Effort:** days
- **Risk:** high: this is gate code
- **Incremental?** yes

### Urgency Triggers
- None identified.

### Recommendation

**Recommendation:** Carry intentionally

A split costs more than these lines do.

---

## Triage Summary

| # | Debt item | Severity | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|---|:---:|:---:|---|---|:---:|---|---|
| D1 | A second brief parser ignores code fences | Medium | Medium | +0 (inert) | Low × Med: a held build starts | Under an hour | A brief that quotes `Applied:` | Fix now |
| D2 | The go rule is stated in three steps | Medium | Medium | +1 place per rule change |  | 1-2 hours | The next go-rule change | Fix opportunistically |
| D3 | A returned rider may miss the list | Low | Low | +1 missing item per return |  | Minutes | First rider left out | Fix opportunistically |
| D4 | The cycle's files are listed by hand | Low | Low | +4 lists per new file |  | Under an hour | Next new cycle file | Carry intentionally |
| D5 | Growth of three long scripts | Low | Low | +0 (inert) |  | Days | None | Carry intentionally |

### Recommended Order
1. D1, with its two test cases, before the merge.
2. D3, in the same edit as the known text fixes.
3. D2, as a roadmap item beside C5's merge half.

## Declined rows

| Row | What was declined | Still stands? | Checked now |
|---|---|---|---|
| C5 | A go taken back stops a merge only in the skill's text | Yes | The merge half is named in the research doc, "For the dev cycle", item 3. |
| C6 | Owner and cycle both edit the end of New | Yes | The list is not on main yet, so its trigger cannot have fired. |
| C7 | `levels_kept` prints the reader's raw failure code | Yes | Pass 2 added reasons after `bad`, but no new failure word, so the trigger has not fired. |
| C8 | No script compares list titles with the roadmap | Yes | All 109 titles are found in `docs/roadmap.md` on the branch and on main. |
| C9 | The how-to lives only in the research doc | Yes | Nothing in the diff adds a second user. The dev cycle must still create the list from that doc. |
| C10 | `--check-level` parses the list once per brief | Yes | The call pattern is the same. I did not time it again. |
| C15 | b83da449's message is wider than its code | Yes | The branch may only add commits. |

Pass 1's T1 (riders) is fixed but for D3, and T5 (the final message's length) is fixed.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/tech-debt-triage-2026-12-29-priority-levels.md (overwriting pass 1's), structured per the tech-debt-triage skill."
- **Answered:** five debt items the diff adds, worsens or leaves behind, each with costs, triggers and a recommendation; a ranking; a verdict on each of the seven declined rows.
- **Out of scope:** debt the diff does not touch, the known points listed for this pass, general correctness, security and performance, and the test suites, which I did not run.
- **Escalate:** D1 is a behaviour fault as well as debt: `--start` starts a held brief in the probe. The orchestrator should weigh it with the security reviewer's findings. It is not a repeat of C11, which covered a later hold on the same line and not a fenced one.
