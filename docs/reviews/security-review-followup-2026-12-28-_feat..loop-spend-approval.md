Commit: 5ab545de

# Security Review — feat/loop-spend-approval, hold and re-ask follow-up

**Scope:** `git diff c4baf0bd..HEAD` (three commits)
**Date:** 2026-12-28
**Based on:** `docs/reviews/code-fact-check-report-followup-2026-12-28-_feat..loop-spend-approval.md` (0 Incorrect)
**Threat model:** main's `docs/constraints.md`, S1 (honest slips by a same-uid loop; a hostile loop is out of scope) and H1

## Trust Boundary Map

```
B1 (new): [owner's hold, in session]          → [step 7: only `Q-NNN=hold`, entry left OPEN]           → [brief starts nothing]
B2:       [owner's answers file, own or range] → [--check-answer: keep / drop / done / skip]            → [`Q-NNN=go` or `=hold`]
B3 (new): [loop report or false brief fact]   → [cycle judges "substantial surprise"]                  → [`reapprove-N-STEM` entry]
B4:       [owner's words, in session]         → [step 9: which messages count as an answer]            → [recorded go]
B5:       [go item and `keep` on main]        → [step 10's start condition]                            → [loop spends quota]
B6:       [finished branch at TIP]            → [step 7 `ready`: --merge, or a merge entry]            → [default branch]
```

```
S1: owner's message in session    — request-time    — trusted for go, hold and merge; its mapping to an entry is the session's
S2: answers file / entry answer   — runtime-mutable — trusted for go and hold; the option is parsed, the prose under it is judged
S3: brief's Applied: line         — runtime-mutable — cycle-written; NOT proof of a go on its own
S4: loop report, marker, research — runtime-mutable — UNTRUSTED for the go; input to the surprise judgment
```

The owner's words enter by session or file, and both pass through instruction text that a session follows. The start condition (B5) checks two things on main, the item and the answer. The findings are places where the text feeding that condition, or the merge beside it, does not carry the new states.

## Findings

#### 1. A hold given in session leaves no answer for the reader, so an answers-file [1] already on main turns it back into a go

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1186-1196`
**Boundary:** B1, B2
**Move:** 4 (check to use), 11
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** "An `OPEN` entry stays so, a hold given in session being written only as the item", beside "an answers file's line that reads another option still makes `--check-answer` skip". The second sentence needs a recorded answer to disagree with. Probe (`/tmp/claude-1000/s/733115392223/scratchpad/secf/probe.sh`, exit 0), brief holding `Applied: Q-130=hold`:

```
hold item, OPEN, file [1]                        => keep Q-130 from docs/human-author/answers-2026-12-28.txt:1
entry [3], file [1]                              => skip Q-130: its entry in docs/working/questions.md reads done but docs/human-author/answers-2026-12-28.txt:1 reads keep
hold item, OPEN, file range [1]                  => keep Q-130 from docs/human-author/answers-2026-12-28.txt:1
```

The owner commits an answers file with [1] after this iteration's step 7 has read the answers, then says "Q-130: [3]" in session. The entry is still OPEN, so step 9 lands only the item. The next iteration reads `keep`, step 7 writes `Q-130=go` over the hold, and step 10 starts the loop against the owner's latest word. A file range [1] written for other entries does the same to a held entry it spans. A [1] or [2] given in session is recorded, so the same conflict fails closed as a `skip`; hold alone does not.

**Recommendation:** Keep the entry OPEN, so that a later file [1] still works, but say that while a `hold` item stands a file's `keep` is a go only from the entry's own line (no range), committed after the hold landed. Otherwise nothing starts and the final message asks.

#### 2. A substantial surprise stops the next run but not the merge

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1299-1305`, with the self-merge `ready` bullet at `skills/dev-cycle/SKILL.md:929`
**Boundary:** B3, B6
**Move:** 5 (what the check does not cover)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** "unless a rewrite, or what a loop reports, is a substantial surprise: it changes what the owner would get or for whom" and "no further run starts before its own go." The `ready` bullet reads "**ready**, POLICY `self-merge`: `--merge BRIEF --expect TIP`" and has no exception for an open `reapprove-` entry.

A self-merge loop finishes and its marker or research doc reports that it built something different for the owner. The cycle files `reapprove-1-STEM`, and step 7 merges the branch in the same or the next iteration, because no text holds it. The entry then asks about work already on main, and its [2] ("its branch does not merge") is empty. The path floor and `Paths:` still bound which files land, and a review brief is not affected, since its merge entry is the owner's.

The same gap leaves a held brief's merge unstated: "A hold after a run started lets that run finish" does not say whether the finished self-merge lands. That is probably intended, as the tokens are spent, but it should be said.

**Recommendation:** In the step 8 paragraph and the `ready` bullet, say that a self-merge brief whose newest `reapprove-` entry has no go is not merged. Either wait for that entry, or file the ordinary merge entry in its place when the work is finished. Add a clause saying that a held brief's finished run still lands. This stops only the surprised brief, so S1's "no restriction may stop all self-merges" holds.

#### 3. After a first run, text that withholds a re-asked go is no longer re-read

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1179-1182`
**Boundary:** B2, B5
**Move:** 4
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** "Until the first run starts, read an answers file's own lines for the ID each time too, since `--check-answer` prints a bare `keep` whatever they add". A `reapprove-` entry normally exists only after a first run, so this re-read never covers it. The same holds for a hold lifted by [1] after a run. Probe: an entry closed from a file [1], with "wait until Friday" added under that line later, still prints `keep Q-130`.

With one slot, an approved run can wait for hours. The owner answers the re-ask with [1] in a file, then adds a line under it to wait. The re-read rule has expired, the reader prints `keep`, and step 10 starts the run. This is the defect fixed in the earlier pass for the first go, open again for the second.

**Recommendation:** Replace "Until the first run starts" with "Until the run that the newest go allows starts".

#### 4. The strict rule for a go given in session names only `approve-STEM`

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1539-1545`
**Boundary:** B4
**Move:** 5, 12
**Confidence:** Low
**Legibility-target:** for-author

**Evidence:** "A merge or `approve-STEM` entry's answer counts only when the user's own message names its ID and an option" and "never inferred from "yes" or from which entry is open". The new slug is `reapprove-N-STEM`. Step 7 says a brief's `approve-STEM` entries include a `reapprove-` one, but step 9 does not, and its rule sits about 350 lines later.

A session that reads step 9 by slug takes "yes, go on" as the answer to the only open re-ask and starts another run on it. Confidence is low because step 7's wording supports the wider reading. The batch route is closed either way ("The batch answers only merge entries"). The wakeup rule at `skills/dev-cycle/SKILL.md:1708` has the same narrow name, where the cost is only a delayed [2].

**Recommendation:** Define the term once in step 8: "`approve-STEM` entry" means either slug in every rule of this skill.

#### 5. A [2] or [3] that names the brief's older entry is recorded and then ignored

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1176-1177`
**Boundary:** B1, B2
**Move:** 5
**Confidence:** Low
**Legibility-target:** for-author

**Evidence:** "of a brief's several, only the newest, a `reapprove-` one included), read every iteration until its brief closes".

After a re-ask got its go, the owner writes "Q-130: [3]" or "[2]" with the first entry's ID, which is the one they know the brief by. Step 9 records it, step 7 reads only the newest entry, and step 10 finds that entry's go intact. Runs continue, while the final message lists the answer as "held" or "dropped next iteration". Reading only the newest is right for a go and unsafe for a stop.

**Recommendation:** Keep "only the newest" for [1]. Apply a [2] or [3] given on an older entry after the newest go to the brief, or at least have the final message say that it was not applied and name the current ID.

## Guardrail candidates tried

Traced through the skill's text or run:

| Candidate | Outcome |
|---|---|
| Held brief sent back by an `auto@TIP12=redispatch` item | Not started: step 10 covers "any run of a brief with ... a `hold` item" |
| Older `go` left on `Applied:` when a re-ask is open | Not started: step 10 asks for the newest entry's go |
| Recorded [1], then hold in session | Entry line becomes [3]; reads `done` |
| Entry reading [3], file [1] or file range [1] | `skip`; not started (run) |
| OPEN entry with a hold item, file [1] or range [1] | `keep`: finding 1 (run) |
| Finished self-merge branch with an open re-ask | Merges: finding 2 |

## Untested bypass candidates

- Two sessions each filing a `reapprove-` entry for one brief at the same DISPATCHED: which is "newest" when their IDs are renumbered in a merge was not tried.

## Endorsement Claims

- **Claim:** An entry whose recorded answer is [3] does not read `keep` when an answers file, by its own line or a range, reads [1].
  **Location:** `skills/dev-cycle/SKILL.md:1186-1196`
  **Evidence:** executed
  **Verified:** `--check-answer` printed `skip` in both cases, in a temporary repo with this branch's scripts.
  **Not verified:** the same two cases with the entry in `docs/working/questions-archive.md`.
  **route: code-fact-check**
- **Claim:** Step 10's start condition, as written, names later runs of a held or re-asked brief as well as the first.
  **Location:** `skills/dev-cycle/SKILL.md:1610-1614`
  **Evidence:** read-static
  **Verified:** the bullet's text, and the send-back paths of step 7 that lead to it.
  **Not verified:** `scripts/build-loop.sh --prompt`, which does not read the item, so a session that skips the bullet meets no code check.

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff is instruction text, docs and tests; the one `sed -i` in `test/scripts/build-loop-orchestrator.bats` edits a test repo's own file.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | File [1] undoes a hold given in session | Medium | B1, B2 | `skills/dev-cycle/SKILL.md:1186-1196` | Medium |
| 2 | A surprise stops the next run, not the merge | Medium | B3, B6 | `skills/dev-cycle/SKILL.md:1299-1305` | Medium |
| 3 | Withholding text not re-read after a first run | Medium | B2, B5 | `skills/dev-cycle/SKILL.md:1179-1182` | Medium |
| 4 | Strict in-session rule names only `approve-STEM` | Medium | B4 | `skills/dev-cycle/SKILL.md:1539-1545` | Low |
| 5 | A stop on the older entry is ignored | Medium | B1, B2 | `skills/dev-cycle/SKILL.md:1176-1177` | Low |

## Overall Assessment

Step 10's start condition is sound as written and covers every later run of a held or re-asked brief. The gaps are in the text around it, and each is fixable in place with a clause or a sentence; none needs a new mechanism. Findings 1 and 2 matter most: the first starts a loop against the owner's latest word, and the second lets surprising work land before the owner answers. No finding is High and none needs a halt. Endorsement claims are pending execution verification where they are marked read-static.

## Goal-Alignment Note

- **Success criterion:** the report, structured per the skill, at this path with `Commit: 5ab545de` first.
- **Answered:** yes. The focus question was whether a held or re-asked brief can start, merge or spend without a fresh go by an honest slip. It can start in findings 1, 3, 4 and 5, and merge in finding 2.
- **Out of scope:** commits before c4baf0bd, a hostile loop or branch (S1), and the two known items the brief lists (a file [3] that must change before a later [1] counts; the queue text of `docs/dev-cycle.md`).
- **Escalate:** nothing.
- **Decisions I made:** a named mechanism is rated Medium under the skill's floor rule, with its unlikelihood in Confidence. "In doubt, it is not one" is treated as the design's stated choice and not filed.
