# Security Review — docs/answers-file-marks-answered, final pass (full branch, candidate C as written)

**Scope:** `git diff f359c453..584e9156` (research doc `docs/working/research-2026-12-09-answers-file-marks-answered.md`, brief Status line; `docs/reviews/` files read as context only), reviewed as a design against `scripts/build-loop.sh` and `scripts/lib/dev-cycle-read.sh` at f359c453, plus `scripts/lib/board-collect.sh` and `board-answer.sh`
**Date:** 2026-12-09
**Based on:** Stage 1 code-fact-check, k=3 this pass: 1 Incorrect (D2's `Host-tool-tested:` note; `hooks/live-verify-gate.sh:124` requires it only for `devcontainer-config/cc-*.sh`), several Mostly Accurate (loose line ranges; FP-200 is the page writer; the new row's reader list omits the board; F-006's own fix was candidate B's mechanism)

Commit: 584e9156

Threat model (`docs/constraints.md` on main, as pasted in the brief and re-read with `git show main:docs/constraints.md`): H1, H2, H4, S1 (honest same-uid slips in scope; a deliberately hostile author out of scope), S10. The branch does not change `docs/constraints.md`.

## Trust Boundary Map

```
B1: [docs/human-author/answers-* on main, any committer]      → [check_answer: answers_index + OPTION_AWK, 100644, Opened: window] → [step 7 action + proposed closing line]
B2: [cycle agent's chore branch: questions.md / archive]      → [--cycle-diff / --land-cycle QDIFF_AWK + proposed file-close rule]   → [main's questions record]
B3: [--file-answered / --answered Q-NNN argv, agent-chosen]   → [proposed gate: exact compare to check_answer at M, both-lists refusal] → [exception to "no answer line without --answered"]
B4: (new) [recorded ANSWERED entry + its cited file]          → [check_answer: proposed closing-shape row]                         → [approval(), rubric-check Q-ID closes, approval-reask-scan, step 7, board (live entries only)]
```

Input-source classification:

```
S1: answers-* file content on main          — runtime-mutable (any commit to main) — trusted as the owner's answer for acting on (Q-358 [1]);
                                               UNTRUSTED as proof of authorship (family 1 residual, stated)
S2: --file-answered / --answered IDs         — request-time (agent argv)           — UNTRUSTED: honest-slip-reachable; re-checked, never believed
S3: chore branch's questions files           — request-time (agent-written)        — UNTRUSTED for every answer/Status line (H1: input to the gate)
S4: main's questions entry at M              — runtime-mutable                     — trusted for the Opened: window and the "no earlier answer line" check
S5: recorded closing line's "(from P:L)"     — runtime-mutable (archive text)      — UNTRUSTED toward the new row's file lookup; compared, never parsed
S6: build-loop.sh / dev-cycle-read.sh logic  — deploy-time (image payload)         — trusted (H1), effective only after release
```

The diff is prose only; nothing crosses a boundary yet. The design moves an answer from S1 into the questions record (B2/B3) under a gate re-check at main's commit, and adds B4 so a later change to the cited file stays loud. The review asks whether the bypass families are complete and whether the brief omits a check the build needs.

## Findings

#### 1. The new `check_answer` row as written cannot both key on PATH and ID and detect a deleted or changed cited line

**Severity:** Medium
**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:240-249, 295-300, 347-350`
**Boundary:** B4
**Move:** 11 (bypass enumeration on the proposed row)
**Confidence:** High

Evidence (research doc 246-249): "It parses nothing: it builds `Q-NNN: [N] (from P:L)` from each of the ID's answers-file rows (`ANS_ROWS`) and compares that with the recorded line exactly, as the gate does. Then it checks that the matched P still holds a line reading N." Evidence (245-246): "It keys on PATH and ID, not on LINE, so reflowing or re-sorting an answers file does not turn closed entries into skips". These two sentences conflict. A candidate built from a current `ANS_ROWS` row carries the current L and the current reading N, so an exact match already implies "P still holds a line reading N", and the second check adds nothing. Each case the row exists for produces *no match*: a deleted line (the ID has no row in P), a line changed to prose or `[4]` (its N differs), a removed file, and a reflow (its L differs). The doc does not say what "no match" does. If a builder reads "the matched P" as "skip only when a match fails the N check", deletion and prose edits fall through to row 21 and stay silent. That is the family-5 regression the row was added to fix, and the brief's test "a deleted or prose-edited cited line is a skip" would then fail. If "no match" is a skip, a reflow becomes a skip, which contradicts line 245 and the test "a reflowed file is not". In both readings the honest owner edit the row should make loud reaches the wrong outcome.

**Recommendation:** Specify the match by path, not by row. For each ID row (P, L, N) in `ANS_ROWS`, compare the recorded line with the string `Q-NNN: [N] (from P:`, followed by one or more digits and `)`. That is an exact prefix compare plus a digits-only tail, not a second suffix parser. A line in the closing shape that matches no row of the ID is a `skip` naming the recorded line, and so is a deleted, prose or `[4]` line, or a removed file. Put this rule in brief criterion (2), and add a bats case for each of the three outcomes: match, reflow and deletion.

#### 2. Owner notes under a file line are acted around and then archived with no surfacing

**Severity:** Low
**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:216-217, 256-258, 341-343`
**Boundary:** B1, B2
**Move:** 2 (implicit assumption: the option token is the whole answer)
**Confidence:** Medium

Evidence: the closing line is "`Q-NNN: [N] (from PATH:LINE)` with N in 1-3", and step 9 "runs `questions.sh archive`". Real files carry notes on the following lines: `docs/human-author/answers-12-7-26.txt:3-4` reads `Q-424: [2]` and then `I may want to adjust the constraint to prioritize re-using code more often.`, and `answers-12-09-26.txt:5-12` puts pasted output under `Q-440: done`. `ANSWERS_FILE_AWK` reads only the `Q-NNN:` line, plus a HINT for a bare line. Today the entry stays OPEN, which keeps the note visible by accident. Under C the entry is closed and archived in the same land, its record holds only the token, and nothing in the gate or the brief surfaces the note. This is about the fidelity of the owner's record and their attention (S10, and the "answer files can ask back" habit), not an access gain, so it is rated Low.

**Recommendation:** Have step 7 list, in the final message, any closed file answer whose file line has text after the option token or non-`Q-` lines under it before the next `Q-` line. Alternatively, keep such entries OPEN. One sentence in brief criterion (3) is enough. No gate change is needed.

#### 3. Family 1 residual: a forged or injection-committed answers file now also clears the live entry

**Severity:** Informational
**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:279-288`
**Boundary:** B1, B2
**Move:** 1 (trust boundaries)
**Confidence:** High

Evidence: "C adds no new action, but the entry also leaves the live file. Residual: a forged answer is less visible." In the deliberately hostile variant, this is out of scope (constraints S1). The injection-chain variant is in scope and stays as stated: no new action (step 7 already merges on it through `approval()`, `build-loop.sh:1966-1983`), with less visibility. The doc states the relaxation and its residual, and brief criterion (5) records the residual in the decision log. S1 calls a relaxation that states its residual a valid design. No change is asked.

**Recommendation:** None beyond criterion (5). Optionally, the final message's file-close list could cite the answers file's adding commit, which is cheap provenance, though it does not prove who wrote the file.

#### 4. Doc accuracy: D2's `Host-tool-tested:` note is wrong, and the new row's reader list omits the board

**Severity:** Informational
**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:159, 253-254`
**Boundary:** B4
**Move:** 1
**Confidence:** High

Evidence: line 159 reads "`board.sh` is a host tool: needs a `Host-tool-tested:` trailer". The fact-check found that `hooks/live-verify-gate.sh:124` requires this trailer only for `devcontainer-config/cc-*.sh`. This affects only the runner-up D2's notes, not the ranking. Lines 253-254 list the row's readers as "`approval()`, `rubric-check.sh`'s Q-ID closes, `approval-reask-scan.sh` and step 7". The board also calls `check_answer` (`scripts/lib/board-collect.sh:212`, `board-answer.sh:233, 281`). In the board a skip shows as `UNREADABLE ... (check_answer: ...)` for the entry alone (board-collect.sh:200-219, so FP-207's whole-project hiding is not reintroduced), and `board.sh answer` refuses on it. The board lists only live-file rows, so the new row reaches it only for an ANSWERED entry not yet archived. That case is rare, because C archives in the same land.

**Recommendation:** Correct line 159, and add the board to the reader list so the build's pre-mortem covers it.

## Untested bypass candidates

The gate code is unwritten, so each candidate below is either traced against today's code that the design extends or listed with the reason it cannot be tested yet.

| # | Candidate | Disposition |
|---|---|---|
| 1 | ID in both `--migrated` and `--file-answered` (family 9a) | **Traced.** `QDIFF_AWK`'s END loop at f359c453: `if (id in mk) {...} else if (cleared(id))`. If the new rule sits beside `cleared()` as another `else if`, an mk entry never reaches it. Closing changes the answer lines and Status, so `keysig(o) != keysig(nw)`, the entry prints `gone`, and the change refuses. It refuses (fail-closed) only if the new branch comes **after** the mk block. Placing it first would skip the file-3 keysig hold. The build's pre-mortem should pin this order. |
| 2 | `--cycle-diff` reads the current main while its base is the merge-base (family 9b) | **Traced.** `land_cycle` refuses unless `LAND_MAIN == MAIN_SHA` ("refuse HEAD: the default branch is at $MAIN_SHA, not --main's $LAND_MAIN"). It judges with `cycle_rules "$MAIN_SHA" merge` and moves main by compare-and-swap from that commit. `check_answer` reads `MAIN_SHA`, so the re-check, the diff base and the ref move are all at M, and `--land-cycle` is the authority. `--cycle-diff` alone can only refuse more or less than the land, never land anything. Settled, and nothing is needed beyond the doc's statement. |
| 3 | Closing line written under another entry, or with a `- ` prefix or trailing blank | **Traced.** `QKEYS_AWK` assigns an answer line to the entry whose heading it sits under. A `Q-424:` line under Q-422 is a change to Q-422, refused unless Q-422 is flagged and the exact string equals Q-422's built line. A `- ` prefix or trailing blank fails the exact compare and refuses (fail closed). The build should decide whether `- ` is allowed. If it is not, the refusal message should say so. |
| 4 | Answers file committed on the chore side only (family 3) | **Traced (header).** `--cycle-diff`'s header (build-loop.sh:284-288) refuses a truth path including `docs/human-author/`, and the re-check reads main. Not executed. |
| 5 | Main already holds a hand-recorded line after the chore branch's base (the race with a hand session) | **Traced (design + code).** `check_answer` at M prints `keep Q-NNN` with no `from`, because H is answered. No closing line can be built, so the close refuses, and family 8 also refuses. |
| 6 | Two answers files agreeing on the ID | **Traced.** `check_answer`'s SRC is the first in tree order (row 20), so the gate builds that line. The new row must accept a match against **any** of the ID's rows, which Finding 1's fix does, so deleting the second copy does not skip. **Not tested:** the case where the first copy is deleted and a second copy agrees. Under Finding 1's fix the recorded P still governs, so deleting the cited copy is a skip even though another file agrees. That is acceptable (loud), but the builder should state it. |
| 7 | A recorded session answer whose prose contains `(from docs/human-author/answers-` and ends `)` | **Listed.** The anchored trigger would apply the row to it. The brief's case covers only "prose holding `(from `". A hand-typed line that mimics the shape exactly (for example `Q-1: [1] (from docs/human-author/answers-x:3)` written by a hand session) is held to the file like a cycle close. This is reasonable, because the cited file then backs it, but nothing has tested it while the code is unwritten. |

## Endorsement Claims

- **Claim:** At f359c453, `--land-cycle` compares `--main` with the resolved default-branch commit and refuses on mismatch before any rule runs, so a check that reads `MAIN_SHA` reads the commit the land moves main from.
  **Location:** `scripts/build-loop.sh:3044-3070` (land_cycle)
  **Evidence:** read-static
  **Verified:** the `[[ "$LAND_MAIN" == "$MAIN_SHA" ]] || { echo "refuse HEAD: ..."; return 1; }` line and `cycle_rules "$MAIN_SHA" merge`; `check_answer` gates on `main_by_name` (`MAIN_SHA` set).
  **Not verified:** the compare-and-swap ref move later in `land_cycle` (lines after 3070) was not read in full this pass.
  **route: code-fact-check**
- **Claim:** At f359c453, `QDIFF_AWK` checks an `--migrated`-marked entry before `cleared()`, so a closing rule added as a sibling `else if` would refuse an ID flagged in both lists.
  **Location:** `scripts/build-loop.sh` QDIFF_AWK END block (about 2675-2690)
  **Evidence:** read-static
  **Verified:** the END loop `if ((id in ok) || o[id] == nw[id]) continue; if (id in mk) {...} else if (cleared(id)) {...}; print ... " gone"`.
  **Not verified:** the not-yet-written rule's placement (build-time).
- **Claim:** `check_answer` maps a file reading to an option word (keep/drop/done) by one fixed rule (`[1]`/`1`/keep, `[2]`/`2`/drop, `[3]`/`3`/done), so building `[N]` from the OPTION word inverts that rule one-to-one.
  **Location:** `scripts/lib/dev-cycle-read.sh` OPTION_AWK (about 1167-1182)
  **Evidence:** read-static
  **Verified:** the `option()` function body.
  **Not verified:** that a recorded `[N] (from …)` line, fed back through ANSWER_AWK, reads as the same word. This follows from the same function but was not executed.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff is prose only. The proposed design's one path-shaped input (S5, the cited PATH) is compared against paths from `answers_index`, never opened by name. Finding 1's fix keeps it that way.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | The new `check_answer` row cannot both key on PATH and ID and detect a deleted or edited cited line: an exact compare over `ANS_ROWS` gives "no match" for deletion, prose and reflow alike, and the doc leaves "no match" undefined | Medium | B4 | `research-…md:240-249, 347-350` | High |
| 2 | Owner notes under a file line (real: `answers-12-7-26.txt:4`) are archived with the entry and not surfaced | Low | B1, B2 | `research-…md:216-217, 256-258` | Medium |
| 3 | Family 1 residual (a forged or injected answers file also clears the live entry); stated, and accepted under S1 | Informational | B1, B2 | `research-…md:279-288` | High |
| 4 | Doc accuracy: D2's `Host-tool-tested:` note is wrong; the board is missing from the row's reader list | Informational | B4 | `research-…md:159, 253-254` | High |

## Overall Assessment

The design's posture is sound and proportionate. Candidate C adds no new action on an answers file. It re-checks at the same main commit the land moves from, which I traced in `land_cycle`, so the re-check and the land cannot drift apart. It refuses every other close shape and an ID given in both lists. Of the family-9 orders the doc left open, 9b is settled by `land_cycle`'s `LAND_MAIN == MAIN_SHA` refusal. 9a fails closed provided the new rule is placed after the `--migrated` block. Bypass families 1-9 are otherwise complete for the gate.

The one thing to fix before the brief is written is Finding 1. The new `check_answer` row's matching rule is self-contradictory as written. The most natural build reading would leave a deleted or prose-edited cited line silent, which is exactly the regression the row exists to prevent. Restating it as a per-path prefix compare, with "closing shape, no match" as a skip, fixes it in place. This is a doc-level fix, not an architectural problem. Finding 2 is a one-line addition to the brief. There are no findings within the code paths read, and the endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a markdown report saved to /workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered/docs/reviews/security-review-2026-12-09-answers-file-marks-answered.md (overwrite the earlier pass's report), structured per the security-reviewer skill, with `Commit: 584e9156` at the top; return its Summary Table, Endorsement Claims, Overall Assessment and Goal-Alignment Note in your final message."
- **Answered:** Are the bypass families complete and correct? Yes for the gate. Family 9's two orders are now traced: 9b is settled and 9a fails closed given the placement. Family 5's mechanism (the new row) is incorrect as specified (Finding 1). Does the brief omit a needed check? Yes: criterion (2) needs the per-path match and a defined "no match = skip" rule (Finding 1). Criterion (3) should surface notes under a file line (Finding 2).
- **Out of scope:** a deliberately hostile author or a forged answers file (constraints S1), reported once as Informational in Finding 3. Execution of the unwritten code.
- **Escalate:** nothing. No HALT pattern applies.
