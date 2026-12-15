Commit: 01a51fe6

# Architecture Review — feat/git-exec-state-accept-rule, final confirming pass

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` in `/workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule`, HEAD 01a51fe6 (c0072034, 3797b4fa, e898d91d). Read whole: `scripts/lib/git-exec-state.sh` `:109-245` (the accept rule through `ges_run`); in `scripts/lib/dev-cycle-read.sh` `ANSWER_AWK`'s heading and `quoted` rules (`:1186-1199`), the change-together list (`:1158-1166`), `check_answer`'s row table (`:1340-1371`) and its answers-file loop through its last line (`:1455-1500`); the `dev-cycle.sh` and `build-loop.sh` diffs; the `git-exec-state.bats` baseline-mode cases (`:124-226`).
**Date:** 2026-12-10
**Based on:** the shared brief's merged k=3 code fact-check at 01a51fe6 (`docs/reviews/code-fact-check-report-2026-12-10-git-exec-state-accept-rule-final-r{1,2,3}.md`) and pass 1's report `docs/reviews/architecture-review-2026-12-10-git-exec-state-accept-rule-p1.md` (Commit 3797b4fa). Trust boundaries: `docs/reviews/security-review-2026-12-10-git-exec-state-accept-rule-p1.md` (Commit: `3797b4fa`, the review base of e898d91d — that review predates e898d91d's fixes; boundary labels may be stale only where e898d91d changed `ges_filed`'s walk from `-S` to `-G`).

Scope check: in scope. The branch adds a module (`scripts/lib/git-exec-state.sh`), a CLI mode (`--git-exec-baseline`) and a persisted contract (the baseline file), and widens `GATE_CODE`, a cross-cutting gate list.

## Dependency Map

Unchanged from pass 1 in direction: `scripts/dev-cycle.sh` sources `dev-cycle-read.sh` and lazily loads `git-exec-state.sh` (`ges_ok`); the module depends on the reader lib (`check_answer`, `answers_index`, `isanswers`, `nul_list`, `main_file`, `main_entry`, `rawfile`, `MAIN_SHA`, `FENCE_AWK`) and on `devcontainer-config/cc-exit-scan.sh` / `cc-gitdir.sh`. Nothing depends back on the module; the reader lib names it only in comments, which e898d91d extended (the change-together list at `:1163-1164` and the row-table note at `:1370-1371`). No cycle. e898d91d adds no new import edge.

What e898d91d changed structurally:
- `ges_filed`'s candidate filter is now `git log -G"^### $GES_ID([[:blank:]]|\$)"`, which states the same heading grammar as the confirming reader (`h == id || id " " || id "\t"`), and its comment now says "the newest commit reachable from main" rather than "on the default branch".
- `GES_ENTRY_AWK` gains a `quoted` refusal; `ges_entry` refuses on it.
- `ges_files` returns a three-way result (`PATH:LINE`, `none`, fault) and `ges_baseline` treats anything but exit 0 with non-empty output as a refusal.

### Pass 1 findings: status at 01a51fe6

| Pass 1 # | Finding | Status | Evidence |
|---|---|---|---|
| 1 | `GES_ENTRY_AWK` restates `ANSWER_AWK`'s heading rule, unlisted, no `quoted` | **Fixed, with a residual** (finding 2 below) | `dev-cycle-read.sh:1163-1164` now reads "lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, entry end and the "quoted" refusal, and its GES_ADDED_AWK the Status field: change them with these."; `git-exec-state.sh:129` adds the refusal; `git-exec-state.bats` holds "filed with its heading quoted in a fence too: the filed copy is refused". `board-answer.sh`'s `EDIT_AWK` is still not on the list (pass 1 named it; it is outside this diff). |
| 2 | `ges_baseline` branches on the prose of `check_answer` rows 17-19 | **Documented and tested as recommended; the coupling itself remains, and has a consequence pass 1 did not see** (finding 1 below) | `dev-cycle-read.sh:1370-1371`: "lib/git-exec-state.sh's ges_baseline matches rows 17 to 19 by their wording (a reworded row refuses there; git-exec-state.bats holds rows 17 and 19)."; the row-17 case is at `git-exec-state.bats` (baseline-mode test, "two files read differently (check_answer's row 17) go on to the rule"). |
| 3 | `ges_filed`'s history model and filter grammar | **Fixed** (comment reworded; `-G` on the heading grammar) | `git-exec-state.sh:170-175`. Fact-check's remaining note (a hand-edited conflict resolution is a merge that adds a line) fails closed or counts from an older filing; not re-filed. |
| 4 | `ges_entry` copies `main_entry`/`main_file` for an arbitrary commit | Accepted for this unit (S8, size); unchanged | — |
| 5 | Status normalisation restated a third time | Listed (part of pass 1 finding 1's fix); end-anchored parse unchanged | `dev-cycle-read.sh:1164` |

## Findings

#### 1. The ANSWERED precondition is inferred from which `check_answer` row fired, and row 17 does not carry it

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:207-214`; `scripts/lib/dev-cycle-read.sh:1476-1477` (row 17), `:1362` (the row-17 table line)
**Move:** 7 (coupling surface: content coupling on output wording), 3 (module boundary: a precondition delegated across it)
**Confidence:** High on the mechanism (read from both units to their last lines; fact-check r1 executed it: entry OPEN, `Q-001: seen` added, two answers files reading `[1]` and `seen` → `baseline written:`). High that the cause is structural rather than a slip.
**Legibility-target:** for-author

**Evidence.** The module's contract, in its own header comment:
```
# ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit (check_answer refuses a malformed
# or duplicated entry, or an unreadable answers file in its window), ...
```
The only Status test in `ges_baseline` is the case arm on `check_answer`'s output:
```
    "keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;;
    "open $1"|*" $1 from "*) ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return ;;
    "skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;
    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;
```
Row 17 fires inside the answers-file loop, before any test of `hit` (the entry's Status reading):
```
    if [[ -z "$src" ]]; then fr="$res"; src="$p:$l"
    elif [[ "$res" != "$fr" ]]; then echo "skip $a: $src reads $fr but $p:$l reads $res"; return; fi
```
and its table line names no H condition, unlike rows 18 and 19:
```
# 17 | a file line (D and C before O: passed over, never read) whose R is not R1 | skip ID: SRC reads R1 but P:L reads R | t5 t8
# 18 | H keep, drop or done, a file line with R unrecognized ...
# 19 | H answered, R1 keep, drop or done and not H | ...
```
The row-17 test added for pass 1 finding 2 uses an ANSWERED entry only: `entry ANSWERED "Git exec state hash: $h"  # two files read differently (check_answer's row 17) go on to the rule`.

**Why it matters.**
- `ges_baseline` treats `check_answer`'s first word as two facts at once: "the entry is well-formed" and "the entry is ANSWERED". The non-skip results encode both. The skip rows were written to say why an answer cannot be read, not what the Status is, so the second fact is not in them. Rows 18 and 19 happen to imply H answered; row 17 does not. The module's case arm reads all three the same way.
- This is pass 1 finding 2's coupling producing a wrong result rather than only a refusal. Pass 1 rated the risk as "a rewording fails closed"; the actual gap is that the rows' *meaning* differs from what the consumer assumes, which no rewording test catches.
- Consequence: the module's header contract, `dev-cycle.sh:91` ("once Q-NNN is ANSWERED") and research §8 rule 1 do not hold for an OPEN entry whose answers files disagree. Every added line must still read ok, so the exposure is an early baseline on an entry the owner has assented to in lines but not closed, not an objection read as assent. The fact-check and security lenses own the severity of that; the structural point is where the precondition lives.
- `ges_baseline` already holds its own reading of the entry (`a`, from `ges_entry` at `MAIN_SHA`), including the Needs line, and `GES_ADDED_AWK` already parses that line's Status. The precondition can be stated where it is used without a new dependency.

**Recommendation:** Check Status ANSWERED in `ges_baseline` from its own entry read (one awk test over the `L` record of the Needs line, or have `GES_ENTRY_AWK` print an `S` record), so the module no longer infers it from `check_answer`'s row; keep the case arm for well-formedness only. Add the OPEN-plus-row-17 case to the baseline-mode test. Narrowing the row-17 arm to an H-bearing pattern is not available, because row 17's text carries no H.

#### 2. The `quoted` copy is not `ANSWER_AWK`'s refusal, though the change-together list says it is

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:122` and `:129`; `scripts/lib/dev-cycle-read.sh:1163-1164` and `:1194`
**Move:** 7 (coupling surface: a restated rule), 3
**Confidence:** High on the divergence (both rules read); Medium on impact (only reachable at a historical commit; fact-check r3 E3 describes a real filing commit of that shape).
**Legibility-target:** for-author

**Evidence.** The copy refuses only this ID's heading inside a fence:
```
f && substr($0, 1, 4) == "### " && ((h = substr($0, 5)) == id || index(h, id " ") == 1 || index(h, id "\t") == 1) { quoted = 1 }
```
`ANSWER_AWK` refuses any question heading inside a fence, and ends the entry there:
```
infence && /^### Q-[0123456789]+ / { if (!qline) qline = NR; inside = 0 }
```
Both comments call it a copy: "the heading rule and entry end copied from ANSWER_AWK, its "quoted" refusal too" (`git-exec-state.sh:122`); "GES_ENTRY_AWK copies the heading rule, entry end and the "quoted" refusal" (`dev-cycle-read.sh:1163-1164`).

**Why it matters.**
- At a historical commit (`ges_filed`, `ges_at`), a fenced `### Q-002 …` heading inside entry ID is kept as part of ID's body by the copy, while `ANSWER_AWK` (and `questions.sh archive`, which splits there) would end the entry and refuse the file. The two readers disagree on the filed entry's extent, which is the input to the added-lines diff. On main the divergence is masked because `check_answer` runs first and refuses the shape.
- The list entry pass 1 asked for now exists, but it describes the copy as faithful. The next editor of `ANSWER_AWK`'s quoted rule will believe the copy already matches. That is the S3 drift pass 1 finding 1 was about, now with a misleading pointer instead of a missing one.

**Recommendation:** Either match `ANSWER_AWK` (refuse on any `^### Q-[0-9]+ ` line inside a fence), or reword both comments to say the copy refuses only ID's own heading and why that suffices. Matching is one line and fails closed.

## What Looks Good

- **Pass 1's fixes landed where they were asked for.** The change-together list names both awk copies, the row table names its outside consumer, and row 17 has a module test. The `-G` filter now speaks the confirming reader's heading grammar, removing pass 1 finding 3's filter/reader mismatch, and the comment states the real history model ("reachable from main") instead of implying first-parent.
- **`ges_files` has a closed result set.** `PATH:LINE`, `none`, or a fault, with the caller refusing on everything but exit 0 plus non-empty output. That turns the pass-1 security finding (a dead subshell read as "no objection") into a property of the interface rather than a special case at the call site.
- **The file-answer close suffix is accepted in `GES_OK_AWK` by shape, and the cited file line is still read by `GES_FILE_AWK`.** Acceptance stays a closed grammar; the suffix does not become a trust path of its own.
- **Direction and boundaries are unchanged by e898d91d:** no new import edge, the reader lib still gains only `GATE_CODE` and comments, and every new failure path ends in refuse or decline.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | ANSWERED precondition inferred from `check_answer`'s row; row 17 carries no Status, so an OPEN entry with disagreeing answers files passes | Coupling | `scripts/lib/git-exec-state.sh:207-214`; `dev-cycle-read.sh:1476-1477` | High |
| 2 | `quoted` copy refuses only ID's heading; `ANSWER_AWK` refuses any; both comments call it a copy | Minor | `scripts/lib/git-exec-state.sh:122, :129`; `dev-cycle-read.sh:1163-1164, :1194` | High (divergence) / Medium (impact) |

## Overall Assessment

e898d91d closed pass 1's findings 1-3 as recommended and left 4-5 as accepted debt; the module's direction and boundaries remain sound, and nothing here is Structural. The single most important concern is finding 1: the module delegates its own precondition (Status ANSWERED) to the wording of another module's diagnostic rows, and one of those rows does not carry it. Pass 1 flagged this coupling as fail-closed-on-rewording; the fact-check shows it is also fail-open on meaning for row 17. The fix is local (read Status from the entry the module already parses) and removes the dependency rather than documenting it. Finding 2 is a one-line alignment or a comment correction. No disagreement with the security review's boundary placement: finding 1 sits on its B1/B3 (entry text and answers files reaching the accept decision, `security-review-2026-12-10-git-exec-state-accept-rule-p1.md`, Commit `3797b4fa`, which predates e898d91d), and the recommendation does not move either boundary.

## Goal-Alignment Note

**Success criterion (verbatim):** "A markdown report saved to docs/reviews/architecture-review-2026-12-10-git-exec-state-accept-rule-final.md in that worktree (first line "Commit: 01a51fe6"), structured per the architecture-review skill (Structural / Coupling / Minor), every finding with Location, verbatim Evidence, Confidence and Legibility-target, ending with the Goal-Alignment Note."

**Answered:** pass 1 findings 1 and 2's fixes in e898d91d were checked (table above): finding 1 fixed with a residual (finding 2 here), finding 2 documented and tested as recommended, with a newly surfaced consequence (finding 1 here, corroborating fact-check r1's executed Incorrect). Pass 1 finding 3 is also resolved.

**Merge readiness from this lens:** no Structural blocker. Finding 1 is a Coupling finding whose behavioural effect the fact-check already rates Incorrect; it should be fixed or carried as an explicit residual before merge. Finding 2 is Minor.

**Not assessed:** correctness of the accept rule beyond its structural shape, security and performance (other critics), `cc-exit-scan.sh` and `install.sh` (unchanged since c0072034, reviewed in the predecessor's passes). No probe was run; finding 1's behaviour rests on fact-check r1's execution plus this pass's reading of both units.
