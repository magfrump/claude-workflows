Commit: 35f2a398

# Architecture Review — feat/git-exec-state-accept-rule, second final confirming pass

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` in `/workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule`, HEAD 35f2a398 (c0072034, 3797b4fa, e898d91d, b1ac2e78). Read whole: `scripts/lib/git-exec-state.sh` (all 249 lines); in `scripts/lib/dev-cycle-read.sh` the change-together comment and `OPTION_AWK`/`ANSWER_AWK`/`ANSWERS_FILE_AWK` (`:1150-1255`) and `check_answer` to its last line (`:1419-1500`); the `dev-cycle.sh` diff; the `git-exec-state.bats` helpers (`:25-45`) and the baseline-mode case (`:180-195`); research 12-07 §8.
**Date:** 2026-12-10
**Based on:** the shared brief's merged k=3 code fact-check at 35f2a398 (`docs/reviews/code-fact-check-report-2026-12-10-git-exec-state-accept-rule-final2-r{1,2,3}.md`) and final pass 1's report `docs/reviews/architecture-review-2026-12-10-git-exec-state-accept-rule-final.md` (Commit 01a51fe6). Trust boundaries: `docs/reviews/security-review-2026-12-10-git-exec-state-accept-rule-final.md` (Commit: `01a51fe6` — security review predates b1ac2e78; boundary may be stale only where b1ac2e78 moved the Status test from B4 into `ges_baseline`).

Scope check: in scope. The branch adds a module (`scripts/lib/git-exec-state.sh`), a CLI mode (`--git-exec-baseline`), a persisted contract (the baseline file) and widens `GATE_CODE`, a cross-cutting gate list.

## Dependency Map

Unchanged in direction since final pass 1. `scripts/dev-cycle.sh` sources `dev-cycle-read.sh` and lazily sources `git-exec-state.sh` (`ges_ok`, checked before use); the module depends on the reader lib (`check_answer`, `answers_index`, `isanswers`, `nul_list`, `main_file`, `main_entry`, `rawfile`, `MAIN_SHA`, `FENCE_AWK`) and on `devcontainer-config/cc-exit-scan.sh` / `cc-gitdir.sh`. Nothing depends back on the module; the reader lib names it only in comments (`:1163-1165`, `:1371-1372`). No cycle. b1ac2e78 adds no import edge.

What b1ac2e78 changed structurally:
- `ges_baseline` now tests Status itself (`git-exec-state.sh:224-226`, a `grep` over the `L` records of the entry it already read) instead of inferring it only from `check_answer`'s row.
- `GES_ENTRY_AWK` emits the heading line as an `L` record (`:132`), and its `quoted` test is now `ANSWER_AWK`'s regex plus ID's bare heading (`:130`).
- The reader lib's change-together list now names `GES_ADDED_AWK` and `ges_baseline` as Status readers, described as "narrower" (`dev-cycle-read.sh:1164-1165`).

### Final pass 1 findings: status at 35f2a398

| Final-1 # | Finding | Status | Evidence |
|---|---|---|---|
| 1 | ANSWERED inferred from `check_answer`'s row; row 17 carries no Status | **Partly fixed** — the inference is gone, but it was replaced with a fourth, divergent restatement of `ANSWER_AWK`'s Status rule (finding 1 below) | `git-exec-state.sh:224-226`; fact-check Stage 1 Incorrect, executed by r1-r3 |
| 2 | `quoted` copy narrower than `ANSWER_AWK`'s | **Fixed** (now a superset: `ANSWER_AWK`'s `/^### Q-[0-9]+ /` plus ID's bare heading; refuses more, fails closed) | `git-exec-state.sh:130`; tested at a filing commit per b1ac2e78. The reader lib's comment still says "copies ... the quoted refusal", which is now slightly understated (Mostly accurate per fact-check) |

## Findings

#### 1. The module re-derives `ANSWER_AWK`'s entry fields by partial copies, and the Status copy is wider than the rule it restates

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:122-137` (`GES_ENTRY_AWK`), `:144` (`GES_ADDED_AWK`'s rewrite), `:224-226` (`ges_baseline`'s Status test); `scripts/lib/dev-cycle-read.sh:1163-1165` (the change-together comment), `:1200-1210` (`ANSWER_AWK`'s Needs parse)
**Move:** 7 (coupling surface: a restated grammar), 3 (module boundary), 2 (responsibility: the module now owns a second reading of the entry's header)
**Confidence:** High on the mechanism for the fenced case (fact-check r1-r3 executed it: header OPEN, a fenced Needs line ending ANSWERED, `Q-001: seen` added, two answers files disagreeing (row 17) → `baseline written:`). Medium-High for the second-unfenced-Needs-line variant (read from both units, not executed). High that the cause is structural.
**Legibility-target:** for-author

**Evidence.** The authoritative rule reads the first unfenced Needs line only, and the Status as a ` · `-separated field:
```
fence($0) { next }
...
!header && /^\*\*Needs:\*\*/ {
  header = 1; v = ""; opened = ""; n = split($0, fld, " · ")
  for (i = 1; i <= n; i++) {
    f = fld[i]; sub(/^[ \t]+/, "", f)
    if (substr(f, 1, 12) == "**Status:** ") v = substr(f, 13)
```
The module's test (`git-exec-state.sh:224-226`) greps every `L` record, and `GES_ENTRY_AWK` emits fenced lines and every Needs line as `L` records ("the heading and fenced ones too", `:123`):
```
  # check_answer's conflict rows skip before its open test, so the Status is read here too (end of the Needs line).
  grep -qE $'^L\t[0-9]+\t\\*\\*Needs:\\*\\* .*\\*\\*Status:\\*\\* ANSWERED[ \t]*$' <<<"$a" \
```
`GES_ADDED_AWK`'s normalisation has the same breadth (`:144`):
```
{ t = $0; sub(/^[^\t]*\t[^\t]*\t/, "", t); k = t; if (k ~ /^\*\*Needs:\*\* .*\*\*Status:\*\* ANSWERED[ \t]*$/) sub(/ANSWERED[ \t]*$/, "OPEN", k) }
```
and the reader lib describes both as narrower:
```
# "quoted" refusal; its GES_ADDED_AWK and ges_baseline read the Status only at the
# Needs line's end (narrower, so they refuse or decline more): change them with these.
```

**Why it matters.**
- The two breadth errors compose. The fenced Needs line, filed as `OPEN` and later edited to `ANSWERED`, is erased from the added-lines diff by `GES_ADDED_AWK`'s rewrite (so it is not an added line that would decline), and is then accepted as the entry's Status by `ges_baseline`'s grep. Neither copy alone is enough; together they reopen final-1 finding 1's path. This is why fixing the Status test locally (b1ac2e78) did not close it: the fix was one more restatement of a rule that already had two.
- The copy is narrower on one axis (end-anchored: `· **Status:** ANSWERED · x` reads ANSWERED to `ANSWER_AWK`, not here) and wider on two (fenced lines; any Needs line, not the first). The change-together comment states only the first, so the next editor of either side is told the divergence is fail-closed when it is not. That is the S3 drift ("one source of truth per rule or grammar, never restated", `docs/constraints.md`) with a misleading pointer — the same shape final-1 finding 2 had, now on Status.
- Count of restatements of `ANSWER_AWK`'s entry grammar in this module: heading rule, entry end, `quoted` refusal, Status (twice: `GES_ADDED_AWK` and `ges_baseline`). Each pass so far has found one of them off by a breadth; the research doc's own dispatch-1 note (`research-2026-12-07...md:160`) records the same pattern for `GES_PERL` ("every round found a new edge ... because the wrapper re-derives ... what the scan knew"). The structural answer there was to have the owner of the knowledge emit it; the same applies here.
- The exposure stays as final-1 described it: every added line must still read ok and both answers files must hold ok lines, so it is an early baseline on an entry the owner assented to but did not close, not an objection read as assent. Severity of that effect belongs to the fact-check and security lenses; the structural point is that the module holds a second, unsynchronised reading of the entry header.

**Recommendation:** Stop restating Status. Smallest step that removes the copy: in `ges_baseline`, take Status from `ANSWER_AWK` itself on the blob it already reads (`git cat-file blob "$MAIN_SHA:$af" | awk -v id="$1" "$FENCE_AWK$ANSWER_AWK"`, refuse when the first line is `open`), and restrict `GES_ADDED_AWK`'s rewrite to the line `ANSWER_AWK` reads (have `GES_ENTRY_AWK` mark the first unfenced Needs line with its own record type, e.g. `N`, using `ANSWER_AWK`'s `!header && !f && /^\*\*Needs:\*\*/` test), so a fenced or second Needs line edited to ANSWERED is an added line and declines. Add the fact-check's fenced-Needs case to the baseline-mode test, and correct `dev-cycle-read.sh:1164-1165` (Status is then not copied; the remaining copies are the heading rule, entry end and a superset `quoted`). The fuller fix — extracting the heading and Needs rules into shared awk fragments, as `OPTION_AWK` already is for options ("one rule for what an answer's text means (S3)", `:1170`) — touches `ANSWER_AWK`, a gated reader, and is better carried as a forward note given S8.

**Security implication:** none for boundary placement. The recommendation keeps the Status decision on B1 (entry text → accept decision) and removes the B4 dependency b1ac2e78 already weakened; it moves no crossing (`security-review-2026-12-10-git-exec-state-accept-rule-final.md`, Commit `01a51fe6` — predates b1ac2e78; boundary may be stale).

## What Looks Good

- **The row-inference coupling is gone in intent.** `ges_baseline` no longer treats `check_answer`'s first word as the Status; the case arm is now about well-formedness, and the OPEN-plus-row-17 case is tested (`git-exec-state.bats:189-191`). Only the substitute reader is off.
- **`quoted` is now fail-closed against `ANSWER_AWK`.** The copy is a strict superset, so the filed-entry extent can no longer be wider than the gate's.
- **The heading line is an `L` record**, so a rewritten heading is an added line; the allowlist grammar (`reads_ok`) is unchanged and closed.
- **Direction and boundaries hold:** no new import edge, the reader lib gains only comments in b1ac2e78, every new path ends in refuse or decline, and `reads_ok` no longer collides in name with `dev-cycle.sh`'s `ges_ok` loader.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Status restated twice more (`ges_baseline`, `GES_ADDED_AWK`), wider than `ANSWER_AWK` on fenced and later Needs lines; the two copies compose into an accept on an OPEN entry; the reader lib's comment calls them narrower | Coupling | `scripts/lib/git-exec-state.sh:144, :224-226`; `dev-cycle-read.sh:1164-1165` | High (fenced, executed) / Medium-High (second Needs line, read) |

## Overall Assessment

b1ac2e78 closed final-1 finding 2 and removed the reliance on `check_answer`'s row wording, but it fixed final-1 finding 1 by adding a restatement rather than by reusing the owner of the rule, and the restatement is wider than the rule on exactly the axes (fenced lines, which Needs line) where `GES_ADDED_AWK`'s rewrite also hides the edit. Nothing here is Structural: direction, layering and the module boundary are sound. The single most important concern is that the module now carries five partial copies of `ANSWER_AWK`'s entry grammar, and the review loop is finding them one breadth error at a time. The local fix (ask `ANSWER_AWK` for Status; scope the rewrite to the line it reads) removes the copy that failed and is a few lines; extracting shared heading/Needs fragments is the durable fix and fits a follow-up. No disagreement with the security review's boundary placement.

## Goal-Alignment Note

**Success criterion (verbatim):** "report saved at docs/reviews/architecture-review-2026-12-10-git-exec-state-accept-rule-final2.md in that worktree (first line "Commit: 35f2a398"), structured per the skill, ending with the Goal-Alignment Note; nothing committed."

**Answered:** b1ac2e78's fixes were checked against final pass 1 (table above): finding 2 fixed (now a superset); finding 1 partly fixed, with the residual traced to the structural question the Stage 1 result raises — the lib re-derives entry fields from `ANSWER_AWK` by partial copies, and the two Status copies compose into the fact-check's executed accept.

**Merge readiness from this lens:** no Structural blocker. Finding 1 is Coupling whose behavioural effect the fact-check already rates Incorrect; it should be fixed (the local recommendation) or carried as an explicit residual with the comment at `dev-cycle-read.sh:1164-1165` corrected before merge. Shared-fragment extraction is a forward note.

**Not assessed:** correctness beyond the structural shape, security and performance (other critics), `cc-exit-scan.sh` and `install.sh` (unchanged since c0072034). No probe was run; the fenced case rests on fact-check r1-r3's execution, the second-Needs-line variant on reading both units.
