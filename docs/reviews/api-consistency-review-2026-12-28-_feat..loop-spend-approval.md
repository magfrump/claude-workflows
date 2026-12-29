Commit: 2f16eca3

# API Consistency Review: feat/loop-spend-approval

**Scope:** last confirming pass, whole branch diff `main...HEAD`, read against the vocabulary that scripts, records and the owner share
**Date:** 2026-12-28
**Based on:** `docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-28-_feat..loop-spend-approval.md` (0 Incorrect)

Known and not filed again: watch Q-498's text about Q-497; what the spend figure counts; the "If you say no" line for a `[2]`.

Executed: the branch's new test (passes), and one probe in a scratch repo (`/tmp/claude-1000/s/733115392223/scratchpad/api3/p.bats`), whose results are quoted as "probe" below. The rest is static reading.

### Pass 2 fixes

| Row | Fix | Verdict |
|---|---|---|
| R1 | An answers file's disagreeing line is named, and the owner is asked to change it | Holds when the `[2]` came in session. Probe: with both changed, `drop Q-130`, also when the entry is already archived. When the owner changes only the file line, the advice does not fit (Finding 2) |
| A12 | The entry is read until the first run starts | Holds: `:1123` and `:1173-1174` agree, and `drop` replaces the `go` item. After the start, the final-message label is wrong (Finding 1) |
| A13 | A go takes no batch; a range is offered only when it spans no other open entry | Holds. Step 9 (`:1523`) and the Final message (`:1666`) agree. A range the owner writes in an answers file still reaches a go, as the commit's Notes say |
| A14 | No promise of a start in the same iteration | Holds: "step 10 can start" and "saying whether step 10 started the loop or why not" |
| C7 | The go is asked for briefs in the queue only | Holds. A hand-run brief that is ready, blocked or stopped gets none until it is sent back, which puts it in the queue, so step 8 files its entry in that iteration and step 10 waits for it |
| C8 | "Lines under it" is limited to answers files | Holds, and matches the Final message's rule |
| C9 | The `Applied:` exception covers every answer that starts nothing | Holds |
| C10 | The brainstorm offer needs no entry | Holds, and it is made only when a signal does |

### Baseline Conventions

- **Entry slugs** are `KIND-STEM-SUFFIX`; an entry asked once has a fixed slug and is never filed twice.
- **Options** are read by position: [1] keep, [2] drop, [3] done, else `unrecognized`.
- **`Applied:`** holds `Q-NNN=ACTION`, and an ID on it is not read again. The go is now the one stated exception.
- **An entry's answer lines** change only with `--answered` (the owner's words in session) or `--file-answered` (a first close from an answers file).
- **Final-message labels** say what the next iteration will do with a session answer.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `approve-STEM` | entry slug | `merge-STEM-SHA12`, `stopped-STEM-N`, `build-loop-policy-unset` | `skills/dev-cycle/SKILL.md` steps 7 and 10 | Consistent |
| `[1] go`, `[2] drop` | option | `[1] merge` / `[2] drop`, `[1] keep` / `[2] drop` | same | Consistent |
| `Q-NNN=go` | `Applied:` item | `redispatch`, `merged`, `drop`, `noted` | `skills/dev-cycle/SKILL.md:1196` | Consistent, with its re-read stated |
| `STEM spent: …`, `Spent today: N tokens` | record text | `Nk tokens, M min` | step 9, reader-test line | Consistent |
| `awaiting go: STEM` | record text | `STEM dispatched N, not started (REASON)` | step 9, record template | Consistent |
| `go, in session`, `dropped next iteration` | final-message label | `merge approved in session: merges next iteration` | `skills/dev-cycle/SKILL.md:1670` | Names consistent; the second can be untrue (Finding 1) |

### Findings

#### 1. A [2] given after the loop has started is reported as "dropped next iteration" but is never read

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1670`, with `:1173` and `:1685`
**Move:** 3 (consumer contract)
**Confidence:** High on the text, Medium on how often it happens
**Legibility-target:** for-author

Evidence (verbatim; parts of longer sentences, each read whole):
- Step 7: "read every iteration until the brief's first run starts"
- Final message: "and its [2] "dropped next iteration""
- Wait: "or an `approve-STEM` entry's [2] this iteration landed through `--answered` (step 7 acts on it next)"

A session go can start its loop in the same iteration. If the owner then writes `Q-130: [2]`, step 9 lands it, the final message says "dropped next iteration", and a wakeup may be set for it. Step 7 no longer reads the entry, because the first run has started, and step 10 checks the answer only for a first run. So nothing drops the brief: the loop runs on, later runs need no check, and under `Policy: self-merge` the work can land although the owner was told it was dropped. A session may well stop the loop on its own judgment, but no step says so.

**Recommendation:** State what a late `[2]` does. The smallest edit is in step 7's bullet: "a `[2]` given in session after that stops the loop's task and closes the brief the same way". If a late `[2]` should not do that, limit the label and the Wait clause to a brief whose first run has not started, and have the final message say that the loop is already running.

#### 2. A go taken from an answers file cannot be taken back by editing that file, and the advice given points the wrong way

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1181-1183`
**Move:** 7 (asymmetry)
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence (verbatim): "Given in session, that replaces any answer line the / entry holds; an answers file's line that reads another option still makes `--check-answer` skip, / so name its PATH:LINE and ask the owner to change that line too."

After a file go, the entry is closed with `Q-130: [1] (from PATH:LINE)`. If the owner then changes that file line to `[2]`, the probe prints "skip Q-130: its entry in docs/working/questions-archive.md reads keep but docs/human-author/answers-2026-10-02.txt:1 reads drop". Nothing starts, which is safe, but the brief is not closed either. The cycle may not rewrite the entry itself: `--file-answered` takes only an entry with no answer line. The text then asks the owner to change the line they have just changed. The state is recoverable: one session `Q-130: [2]` makes both read `drop` (probe), and the bullet's request for a plain [1] or [2] leads there.

**Recommendation:** Add: "when the file's line is the newer one, ask for the same option in session instead".

#### 3. An approve entry stays open for good when its brief closes another way

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1281-1282`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (verbatim): "It offers no hold: an unanswered entry is / the hold, and the final message lists it until it is answered."

A brief can close with its go unanswered: the owner sets `Status: dropped` (step 6 names that route), or a brief run by hand gets its entry while `working` and is then finished and merged. The cycle cannot close the entry. The probe shows `--cycle-diff` refusing an answer line without `--answered`, and step 9's stale-entry rule says "only the owner's answer closes it". So each final message goes on asking whether to start a loop for a closed brief. A `[1]` would do nothing, and nothing tells the owner that.

**Recommendation:** Add to step 8's paragraph: "once its brief is closed, the final message says the entry is moot and asks for a [2] to close it".

### What Looks Good

- Each branch of the go was followed from step 7 to the Wait paragraph: go, go with a note, unusable note, drop, `[3]` or prose, no answer, a changed answer, go with a busy slot, go with a refused `--start`, a fix brief, and a hand-run brief sent back. Each either acts or names the next owner step, but for the late `[2]` in Finding 1.
- A brief waiting on its go does not stop another that has one: step 10 counts only running loops against the slots, while step 8 counts the waiting brief in the queue.
- A lost `Dispatched:` line does not strand a brief. It reads as a first run again, and its go still holds.
- `Q-NNN=go` beside an older `Q-NNN=redispatch` does not hide the send-back, because step 7's rule looks for an item asked at TIP.
- `docs/dev-cycle.md`, both guides, decision row 99, the closed watch Q-497 and the roadmap edits describe the rule as the skill does.
- The stated reasons of the Acknowledged, Deferred and Won't-Fix rows that this review covers hold.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | A [2] after the loop has started is announced as a drop and never read | Inconsistent | `skills/dev-cycle/SKILL.md:1670` | High / Medium |
| 2 | A file go changed to [2] in the file: skip, with advice that does not fit | Minor | `skills/dev-cycle/SKILL.md:1181` | High |
| 3 | An approve entry outlives its closed brief | Minor | `skills/dev-cycle/SKILL.md:1281` | Medium |

### Overall Assessment

The new vocabulary is consistent with the existing one, no script or existing record breaks, and all eight pass 2 fixes hold without a new contradiction between steps 7, 8, 9, 10 and the Final message. No branch leaves the cycle stuck before the first run. What remains is at the edges of the entry's life: after the loop has started (Finding 1), after a file go is edited (Finding 2) and after the brief closes (Finding 3). Finding 1 is worth a sentence before the merge, because the owner would be told something untrue. Findings 2 and 3 cost at most one extra owner line each and can wait. All are fixable in place, in `skills/dev-cycle/SKILL.md`.

## Goal-Alignment Note

**Success criterion (verbatim):** "the report saved at that path, structured per the skill."

**Answered:** a verdict on each pass 2 fix; whether a cold orchestrator can follow each branch of the go; whether the fixes brought contradictions in slugs, option numbers, `Applied:` items, record lines, batch and range rules, and DISPATCHED.

**Out of scope:** whether to ask before each loop; whether `--start` should enforce the go (Won't-Fix); whether the new test fails when its wording is removed (not run here).

**Escalate:** nothing needs the owner.
