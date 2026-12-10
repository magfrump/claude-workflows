# Security Review — docs/answers-file-marks-answered (candidate C design)

**Scope:** `git diff f359c453..HEAD` (one new file: `docs/working/research-2026-12-09-answers-file-marks-answered.md`), reviewed as a design against `scripts/build-loop.sh` and `scripts/lib/dev-cycle-read.sh` at the worktree's HEAD
**Date:** 2026-12-09
**Based on:** Stage 1 code-fact-check (k=1): 0 Incorrect, 0 Stale, 3 Mostly Accurate (claims 1, 7, 9)

Commit: bd7871e6

## Trust Boundary Map

```
B1: [docs/human-author/answers-* on main, any committer]  → [check_answer: answers_index + OPTION_AWK, 100644, Opened: window] → [step 7 action (today) + proposed closing line]
B2: [cycle agent's chore branch: questions.md / archive]   → [--cycle-diff / --land-cycle QDIFF_AWK + proposed file-close rule] → [main's questions record]
B3: (new) [--file-answered Q-NNN argv, agent-chosen]        → [gate re-check: check_answer at MAIN_SHA == --main]          → [exception to "no answer line without --answered"]
B4: [recorded ANSWERED entry + its cited file line]         → [later check_answer reads (rows 19/21)]                      → [future merges, re-dispatches, brief closes]
```

Input-source classification:

```
S1: answers-* file content on main      — runtime-mutable (any commit to main) — trusted as the owner's answer for acting on (Q-358 [1]);
                                           UNTRUSTED as proof of owner authorship (--main-log's answers class "trusts content, from anyone")
S2: --file-answered / --answered IDs     — request-time (agent argv)         — UNTRUSTED: honest-slip-reachable; must be re-checked, never believed
S3: chore branch's questions files       — request-time (agent-written)      — UNTRUSTED for every answer/Status line (H1: input to the gate)
S4: main's questions entry (Opened:, existing answer-labelled lines) — runtime-mutable — trusted for the window rule; its pre-existing lines are
                                           not controlled by the cycle and can change what ANSWER_AWK reads first
S5: build-loop.sh / dev-cycle-read.sh logic — deploy-time (image payload)    — trusted (H1), effective only after release (D6)
```

The diff is prose only; nothing crosses a boundary yet. The design it recommends moves B2's boundary: an agent-supplied ID (S2) plus an agent-written line (S3) would be accepted when a re-read of S1 on main agrees. The questions below are whether that re-read covers what the closed record will actually say (B4), and whether S2 can bypass it.

## Findings

#### 1. The proposed re-check verifies the added line, not the answer the closed entry will read

**Severity:** Medium
**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:127-131, 279-283`; `scripts/lib/dev-cycle-read.sh:1206-1208`
**Boundary:** B2, B4
**Move:** 11 (bypass enumeration), 4 (check vs use)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
  and `--land-cycle`. The gate accepts exactly Status OPEN to ANSWERED plus one added line
  `Q-NNN: [N] (from PATH:LINE)`, and only after re-running `check_answer` on main. That
```
```
!done {
  line = $0; sub(/^- /, "", line)
  if (index(line, id ":") == 1) { result = option(substr(line, length(id) + 2)); done = 1; next }
```

ANSWER_AWK reads the *first* answer-labelled line in an entry (a `Q-NNN:` line or `**Answer…` label), whether or not the entry is ANSWERED. An OPEN entry on main can already hold such a line (a note, a draft "**Answer (pending):**", a gloss line that slipped the "no line opens with `Q-NNN:`" rule). The proposed rule, modelled on `cleared()` (build-loop.sh 2652-2674, which accepts the fixed line anywhere because it is never read as an option), checks "old lines + exactly one added line" and that the added line agrees with main's file. After the land, `check_answer` reads the pre-existing line as H, not the closing line. If it reads another option, the next read is a row-19 skip (loud, but post-land, with the entry already ANSWERED and archived). If it reads unrecognized while the file reads an option, it is a skip too. So the gate passes a record whose effective answer it never checked. That is an H2 gap: the failure is loud, but only after the gate has let the change through. None of the seven bypass families or the six proposed bats cases covers it.

**Recommendation:** Add a post-condition to acceptance criterion (1): run ANSWER_AWK (id Q-NNN) on the side's/merge's copy of the questions files and require it to print OPTION (the same reading `check_answer` printed on main). Or, more simply, refuse a file close when the base entry already holds any answer-labelled line. Add the bats case "an OPEN entry with an earlier answer-labelled line refuses".

#### 2. Closing makes a file answer sticky against the owner's retraction; bypass family 5 overstates

**Severity:** Medium
**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:66-69, 251`; `scripts/lib/dev-cycle-read.sh:1363, 1406`
**Boundary:** B4, B1
**Move:** 5 (invert the access model)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
5. The file changed after the close: the next read is a row-19 `skip`, loud.
```
```
# 21 | otherwise: H with every file line agreeing, or R1 unrecognized against a recorded H | H ID | t1 t2 t3 t4 t7
```
```
  if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]; then echo "skip $a: its entry in $where reads $hit but $src reads $fr"; return; fi
```

This confirms fact-check claim 7 and adds what it means for security. Today the entry stays OPEN, so the file line is the *only* source. If the owner deletes it or rewrites it to prose ("Q-422: wait, not yet") or `[4]`, the next read is `open Q-422` or `unrecognized`, and the cycle stops acting on it. That is a working, if informal, retraction channel for an honest slip (a wrong ID, a wrong option). After candidate C closes the entry, a deleted line or one changed to prose or `[4]` reads silently as the recorded H (row 21). Only a change to another keep/drop/done option is loud. Most of what C adds beyond Q-358 is here: Q-358 let a file answer drive action while it stays on the owner's own page. C turns it into a record that no longer tracks that page. The doc's "does C widen authority" analysis (families 1 and 5) misses this. Action authority is unchanged, but revocation is narrower, and the change applies to every later reader of the entry (`--merge --approved`, re-dispatch, brief closes), not only the iteration that acted.

**Recommendation:** Correct family 5 to say that only a change to a different option (keep/drop/done) is loud, and that deleting the line or changing it to prose or `[4]` is silent. Then either state the narrowed retraction as an accepted residual in the decision-log row, or (better, and cheap because the closing line carries its provenance) add a check_answer row: a recorded `Q-NNN: [N] (from PATH:LINE)` whose cited PATH:LINE on main no longer reads option N is a skip naming both.

#### 3. `--answered` short-circuits every check, so an ID passed there (or in both flags) skips the re-check

**Severity:** Medium
**Location:** `scripts/build-loop.sh:2684`; `docs/working/research-2026-12-09-answers-file-marks-answered.md:254, 279-283`
**Boundary:** B3, B2
**Move:** 5, 11
**Confidence:** Medium (depends on where the new branch is placed in QDIFF_AWK's END loop)
**Legibility-target:** for-author

**Evidence:**
```
    if ((id in ok) || o[id] == nw[id]) continue
```
```
7. Unchanged: `--answered` itself stays an honour-system flag for session answers.
```

In QDIFF_AWK, `ok[]` (the `--answered` IDs) skips the whole comparison before any `cleared()`-style rule runs. If step 9 passes a file-acted ID as `--answered` by slip (the habit candidate B describes, and the route iteration 2026-12-09-2122 actually took), or passes it in both lists, the gate accepts any change to that entry, and the "re-checked by the gate" property is lost without a word. Family 7 states that `--answered` is unchanged but not how it interacts with the new flag. The brief's acceptance criteria and its six bats cases do not pin it.

**Recommendation:** Acceptance criterion (1) should refuse an ID given to both `--answered` and `--file-answered`. Step 9's prose should say that an ID step 7 read `from PATH:LINE` goes only to `--file-answered`. Better still, the gate refuses `--answered Q-NNN` when `check_answer` on main prints `… Q-NNN from …` for it (a file answer exists, so use the checked route). Add a bats case for the overlap.

#### 4. Parsing PATH:LINE out of the closing line inside QDIFF_AWK risks a second suffix parser

**Severity:** Low
**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:221-225`; `scripts/lib/dev-cycle-read.sh:1398-1401`
**Boundary:** B3
**Move:** 2 (implicit sanitization)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
  only that shape for a flagged ID and printing `ID F file N PATH:LINE` (~25). Add a
  bash check beside `image_cleared` that runs `check_answer ID`, applies the lib's
  `answer_word`, and compares option, path and line (~20). Extend the header comments
```
```
answer_word() {
  case "$1" in "keep $2 from "*|"drop $2 from "*|"done $2 from "*|"unrecognized $2 from "*) printf '%s\n' "${1%% from *}" ;; *) printf '%s\n' "$1" ;; esac
}
```

The plan has awk split `(from PATH:LINE)` into its parts and print them for a later bash compare. `isanswers` allows any character in NAME except a slash, so a path may contain `)`, `:`, ` · ` or ` from `. An awk split that guesses wrong mostly fails closed (a correct close refused). But a loose split (for example taking the text up to the first `)`) could accept a line whose tail differs from what check_answer printed. FP-208 is about exactly this kind of drift between two parsers of the suffix.

**Recommendation:** Have awk print the whole added line. Bash builds the expected line from check_answer's output (`answer_word` for the option, `${raw#"$r from "}` for the source, as `approval()` already does at build-loop.sh ~1975) and compares the two strings for exact equality. Add a bats case with a `)` in the answers file's name.

#### 5. The forged-answer residual leans on detectors that do not identify authorship

**Severity:** Informational
**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:240-244`; `scripts/build-loop.sh:2478-2481`
**Boundary:** B1
**Move:** 1 (trust per consequence)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
   only that the entry also leaves the live file. Residual: a forged answer is less
   visible. It is still named in the final message (with PATH:LINE), in `--main-log`'s
   `answers` line and in the archive's cited line.
```
```
# counts, in any entry and from anyone (a revert restoring an old answer, a
# loop answering an agent entry): the class trusts content (i2 security F1,
# F19). The labels are --check-answer's (the lib's ANSWER_AWK, which points
```

Family 1's description is accurate, but the detectors it lists are an LLM-written final message (a detector, not a gate: H4) and a `--main-log` class that by design does not check authorship. For `you: judgment` entries that are not merges, the OPEN entry in the live file is the owner's most natural signal that "I never answered this". C removes that signal. A deliberately forged file is out of scope (constraints S1). An injection chain from outside text that makes a hand session write an answers file stays in scope, and C makes it quieter, not more powerful. This is consistent with S1's "a relaxation that states its residual risk is a valid design".

**Recommendation:** Put this residual verbatim in the decision-log row the brief requires (criterion 4), so it is a stated relaxation and not an implicit one.

## Untested bypass candidates

The guardrail is proposed, not written, so "tested" below means traced against the code it would reuse.

- Traced: bare `Q-NNN:` line with the answer on the next line (HINT). R is `unrecognized`, so check_answer prints no `from` line and the close refuses. Covered.
- Traced: entry already ANSWERED on main. check_answer prints `H Q-NNN` with no ` from `, so the close refuses. Covered.
- Traced: the archive move in the same land. QDIFF_AWK keys entries without the file name (2619-2620), so the move is neutral. Covered.
- Traced: main moves between `--cycle-diff` and `--land-cycle`. Line 3049 requires `LAND_MAIN == MAIN_SHA`, and check_answer reads MAIN_SHA. Covered.
- Traced: pre-existing answer line in the OPEN entry. This is Finding 1.
- Traced: overlap with `--answered`. This is Finding 3.
- Untested: an ID given to both `--migrated` (its ERE matches the entry) and `--file-answered`. The `mk` branch runs before the clear branch in the END loop, and which rule wins depends on implementation order. Not traced because the code is unwritten.
- Untested: `--cycle-diff` alone. Its base is `merge-base(HEAD, main)`, while check_answer reads the current MAIN_SHA, so the two can differ inside `--cycle-diff`. `--land-cycle` is authoritative and pinned, so this only affects whether the pre-check and the land agree. Not traced.
- Untested: an answers-file name containing `)` or ` from ` (Finding 4). Depends on the parser not yet written.

## Endorsement Claims

- **Claim:** `--land-cycle` judges against the exact commit it will compare-and-swap from, so a file-close re-check that runs check_answer there reads the answers file state the land is based on.
  **Location:** `scripts/build-loop.sh:3049, 3069`
  **Evidence:** read-static
  **Verified:** line 3049 refuses unless `LAND_MAIN == MAIN_SHA`; 3069 runs `cycle_rules "$MAIN_SHA" merge`; check_answer reads `$MAIN_SHA:` blobs (dev-cycle-read.sh ~1412).
  **Not verified:** the CAS step that moves main after the rules pass (land_cycle after 3069).
- **Claim:** Reusing check_answer and `answer_word`, as the doc proposes, inherits the 100644 mode rule, the main-only rule and the Opened: window instead of copying them (families 4 and 6).
  **Location:** `scripts/lib/dev-cycle-read.sh:1280-1320, 1405-1470`
  **Evidence:** read-static
  **Verified:** answers_index's mode/isanswers checks and check_answer's window loop.
  **Not verified:** the "wrong but real Opened: day" known limit (lib comment), which C inherits unchanged.
- **Claim:** Family 3 (the cycle cannot write the file it closes from) depends on `--cycle-diff` refusing `docs/human-author/` paths.
  **Location:** research doc 247-248, 213-215
  **Evidence:** read-static (doc only)
  **Verified:** the doc's statement.
  **Not verified:** the truth-path rule in cycle_rules (build-loop.sh ~2864-2930) that would enforce it. Not read in this review.
  **route: code-fact-check**

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff is one markdown file. The proposed code would run git reads via argv (no shell re-parse), the same as the existing `image_cleared` and `approval`.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Re-check verifies the added line, not the answer the entry will read | Medium | B2, B4 | research doc 127-131, 279-283; lib 1206-1208 | Medium |
| 2 | Closing makes a file answer sticky against retraction; family 5 overstates | Medium | B4, B1 | research doc 251; lib 1363, 1406 | High |
| 3 | `--answered` short-circuits the re-check (slip or overlap) | Medium | B3, B2 | build-loop.sh 2684; research doc 254 | Medium |
| 4 | Second parser of the `(from PATH:LINE)` suffix | Low | B3 | research doc 221-225 | Medium |
| 5 | Forged-answer residual relies on non-authorship detectors | Informational | B1 | research doc 240-244 | High |

## Overall Assessment

The design is sound in direction. Candidate C adds no *action* authority beyond Q-358 [1], because the same file already drives merges and re-dispatches. Pinning the re-check to `--main` (line 3049) closes the main-moved-mid-iteration gap. Two points in the doc's security reasoning are incomplete. First, the record C writes is not the record later readers use: the first answer line wins (Finding 1). Second, C narrows the owner's ability to retract a file answer by editing their own file, which the doc mis-describes as always loud (Finding 2, matching fact-check claim 7). The proposed build brief also omits the `--answered` overlap check (Finding 3). All three can be fixed in place inside the ~190-line unit: one post-condition read, one overlap refusal, and either a new check_answer row or a stated residual. None is architectural. The most important fix is Finding 1's post-condition, because without it the gate certifies a close it did not verify. Within the code paths read there are no blocking findings for merging this research doc itself. The endorsement claims still await execution verification, and Findings 1-3 should go into the build brief before it is dispatched.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a markdown report saved to /workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered/docs/reviews/security-review-2026-12-09-answers-file-marks-answered.md, structured per the security-reviewer skill, with a `Commit: <HEAD short sha>` line at the top; also return the full report in your final message."
- Answered: Are the bypass families complete and correct? No. Family 5 overstates (Finding 2), and there are two missing families: a pre-existing answer line (Finding 1) and the `--answered` overlap (Finding 3). Does C widen authority beyond Q-358? Not for actions. It does narrow the owner's informal retraction and remove the live-queue signal (Findings 2, 5). Does the brief omit a check? Yes: the post-condition read (F1), the overlap refusal (F3) and the exact-string compare (F4).
- Out of scope: a deliberately forged answers file or hostile branch (constraints S1). The fact-check's line-range drift (claims 1 and 9) is not a security issue.
- Escalate: none (no HALT pattern). Finding 2's choice (state the narrowed retraction as a residual, or add a check_answer row) is a design call for the build brief's author or the owner's merge review.
