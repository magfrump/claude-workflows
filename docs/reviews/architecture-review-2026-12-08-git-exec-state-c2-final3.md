Commit: 0db1227d

# Architecture Review — feat/git-exec-state-c2, final confirming pass 3

**Scope:** whole branch, `git diff main...HEAD` (merge base e9e38cce; review reports excluded), as saved at `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/final3.diff`, read whole. Code changes since the previous pass (014fab74..0db1227d): 721552cc (`realday` guard, skill fence rule, refusal of a third argument other than `tags`).
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final3-r{1,2,3}.md` (k=3: no defect that writes a wrong baseline; one Incorrect, the "looser" comparative; one Stale, the lib header's dependency list; outcome-word gaps). Trust boundaries: `docs/reviews/security-review-2026-12-08-git-exec-state-c2-final.md` (Commit: `014fab74`; it predates 721552cc, so a boundary may be stale).

Scope check: in scope on all four trigger categories (unchanged from the previous pass).
- **Module structure:** new `scripts/lib/git-exec-state.sh`; a new edge `scripts/` → `devcontainer-config/`, staged by `install.sh`.
- **Public API:** `git_exec_snapshot <ws> [<lws>] [tags [config|attributes <file>]...]`; `dev-cycle.sh --git-exec-baseline Q-NNN`.
- **Data model:** tag-mode records (a context field; a position on C records), the baseline file (`# git-exec-state baseline v1`).
- **Cross-cutting:** `GATE_CODE` widened to two host tools; the accept rule layered over `check_answer` / `answers_index`.

## Dependency Map

- `scripts/dev-cycle.sh` → `scripts/lib/dev-cycle-read.sh` (sourced first) → `scripts/lib/git-exec-state.sh` (sourced lazily by `ges_ok`: regular file, parses).
- `git-exec-state.sh` → `devcontainer-config/cc-exit-scan.sh` → `cc-gitdir.sh`, found by physical path `<lib>/../../devcontainer-config/`. Calls only `git_exec_snapshot` (tag mode plus extra files), `scan_diff`, `scan_vis`; names no `_snap_*` local.
- `git-exec-state.sh` → `dev-cycle-read.sh`: functions `check_answer`, `answers_index` (+ its `ANS_ROWS` row layout), `main_entry`, `rawfile`, `realday`; values `MAIN_SHA`, `FENCE_AWK`; awk program text `OPTION_AWK`, `ANSWER_AWK` (`GES_SEEN_OPT` / `GES_SEEN_AWK` are built from them, with a shape guard).
- `cc-isolated.sh` (host launcher) → `cc-exit-scan.sh` with two arguments: tag mode off; the fact-checks found the records byte-identical to main's.
- `install.sh` `install_devcontainer` extracts the two scan files from the staged commit into `claude-home/devcontainer-config/`; `COPY claude-home/` puts them at the repo-relative path the lib uses (boundary B5).
- `GATE_CODE` names both scan files; its four copies (SKILL.md PATHS line and merge-entry rule, `build-loop.sh` header, orchestrator test literal) are pinned by tests.

**Direction.** Correct. The volatile digest lib depends on the stable, read-only scan and on the reader lib; nothing depends back on `git-exec-state.sh`. The scan's header names its tag-mode user as documentation only. No cycle. The `scripts/` → `devcontainer-config/` edge points at a primitive, not at policy: hashing, data-only keys, the layout drop and entry order all stay in the consumer, and the host report keeps values.

**One code path per job (S3).** The walk has one path (`_snap_add`, `_snap_once`; launcher mode unchanged). The answer reading has one option rule (`OPTION_AWK`, extended by text rather than copied). The two places S3 is not met are the ones already on the rubric: the standard-layout test exists twice (C5, deferred) and the answers-file window and line parse are restated in `ges_seen_files` (A9's fuller fix, deferred). Finding 1 assesses the second; finding 2 concerns the comment that cross-references the first.

## Findings

#### 1. After 721552cc, `ges_seen_files` still restates `check_answer`'s answers-file window and `ANSWERS_FILE_AWK`'s line parse; the copy now agrees on every case, so the residual is Minor, not amber

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:123-133` (`ges_seen_files`), `:155-156` (`ges_baseline`'s `realday` and call); `scripts/lib/dev-cycle-read.sh:1437`, `:1453-1461` (`check_answer`), `:1243-1250` (`ANSWERS_FILE_AWK`)
**Move:** 2 (responsibility), 7 (coupling); constraints S3
**Confidence:** High (the window and parse compared clause by clause below; the `realday` case executed by the fact-checks' mutation run)
**Legibility-target:** for-author

**Evidence:**

`check_answer` (window; the loop runs to `:1468`, read):
```
  realday "$opened" || opened=""  # the lib's one date rule: 2026-00-12 is no date
...
    if [[ -n "$opened" && "$d" < "$opened" ]]; then
      ...
      [[ "$c" < "$opened" ]] && continue
```
`ges_baseline` / `ges_seen_files` (the function ends at `:133`, read):
```
  realday "$o" || o=""  # check_answer's date rule: a date that is not a real day windows nothing out
```
```
    [[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue
    x="$(git cat-file blob "$MAIN_SHA:$p" | env LC_ALL=C awk -v id="$1" -v n="$l" "$GES_SEEN_OPT"'NR == n { sub(/\r$/, ""); s = $0; sub(/^- /, "", s); print option(substr(s, length(id) + 2)) }')" || return 1
```
`ANSWERS_FILE_AWK`'s line rule:
```
  t = $0; sub(/^- /, "", t)
  if (match(t, /^Q-[0123456789]+:/)) {
    r = substr(t, RLENGTH + 1); rows[++nrows] = substr(t, 1, RLENGTH - 1) "\t" NR "\t" option(r); hint[nrows] = ""
```

**Does the fix leave amber-level coupling?** No, on today's code. Compared clause by clause:
- *Date:* both blank an `Opened:` that `realday` rejects. The `Opened:` text itself comes from the same awk (`GES_SEEN_AWK` is `ANSWER_AWK`'s suffix on the seen-aware option), line 3 in both.
- *Window:* `check_answer` skips a row exactly when `opened` is set, `d < opened` and `c < opened`; `ges_seen_files` skips on the same conjunction.
- *Rows check_answer refuses on:* unreadable answers files (`ANS_BAD`) and option conflicts end in `check_answer`'s skip before `ges_seen_files` runs (as `refuse baseline:`).
- *Line parse:* `- ` stripped, then the text after `ID:`. That is the same span `ANSWERS_FILE_AWK` passes to `option()`.
- *HINT (a bare `Q-NNN:` line):* `ges_seen_files` reads it as an empty option and declines. That errs toward not accepting.

So the copy that drifted at 014fab74 is now in step, and a test pins the drifted case. Both files are under `scripts/lib/`, which `GATE_CODE` routes to a `merge-gate-` entry. A change to `check_answer` therefore gets an owner review, though nothing points that reviewer at this copy.

**What remains (why it is not Informational).** This is still the S3 pattern: four facts restated, one function each side. The drift direction is fail-open. If `check_answer`'s window or `ANSWERS_FILE_AWK`'s accepted line shapes widen and the copy does not follow, an objection the owner wrote goes unread and the baseline is written. An example: `ANSWERS_FILE_AWK` starts stripping `* ` as well as `- `. Then `* Q-001: no` gets indexed, and `substr(s, length(id) + 2)` on the unstripped line yields `1: no`, which `option()` reads as `keep`. Nothing pins the equivalence beyond the `realday` case. The rubric's A9 note defers the fuller fix, so this is not re-filed as amber. It is recorded so the deferral carries a concrete trigger.

**Recommendation:** When this code is next touched, take the line parse by text the way `GES_SEEN_AWK` already takes `ANSWER_AWK`. Run `"$FENCE_AWK$GES_SEEN_OPT${ANSWERS_FILE_AWK}"` over the blob and read row `l`'s result. Then add the same shape guard. Or have `check_answer` export the rows it compared (`ANSWER_ROWS`), as the previous pass suggested. Either removes the restated parse. Revisit trigger: the next change to `check_answer`'s window or to `ANSWERS_FILE_AWK`.

#### 2. The cross-reference comment for the twin layout rule says the inverse of the truth ("looser")

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:27`; `devcontainer-config/cc-exit-scan.sh` `scan_std_worktrees` (about `:1186-1330`)
**Move:** 3 (module boundary), 7 (coupling)
**Confidence:** High (fact-check r1 and r2 rate it Incorrect, r1 by execution: an outside linked worktree is a finding for `scan_std_worktrees` and is dropped by `GES_PERL`)
**Legibility-target:** for-author

**Evidence:**
```
# The scan's scan_std_worktrees has its own, looser layout test (the exit warning's); the two are not shared.
```
`scan_std_worktrees` also checks things on disk that `GES_PERL` does not. It wants the `.git` file to hold exactly `gitdir: P`. It wants a back-pointer `P/gitdir` inside the checkout, and no link anywhere in P. `GES_PERL` accepts zero or one `dotgit` record of any content. The exit test is looser only on path bytes (fact-check r1 claim 24, r2 claim 24).

**Why it is architectural.** Rubric C5 deferred unifying the two rules, with the revisit trigger "the next change to either". This comment is the only thing in code that links them, and the scan has no comment pointing back. A maintainer who acts on C5 will start from this line. Told that `GES_PERL`'s test is the stricter one, they may tighten the wrong rule, or assume the digest drops less than the exit warning does. It drops more: outside worktrees, and contexts with no `.git` record. The B2 boundary (security review, Commit `014fab74`, which predates 721552cc) rests on the assumption that the drop removes only a loop worktree's own files. So the comment misstates the very predicate that boundary rests on. Fixing the comment moves no boundary.

**Recommendation:** Replace "looser" with how the two rules actually differ. For example: "stricter: it checks the `.git` bytes, the back-pointer and links on disk; looser only on path bytes; this one drops a worktree outside the checkout too." Add a one-line pointer back to `GES_PERL` at `scan_std_worktrees`.

#### 3. One return code in `ges_seen_files` for "an objection" and "a read fault"

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:128`, `:130-131`, `:156`
**Move:** 7 (control coupling between the reader and the outcome vocabulary)
**Confidence:** High (the code path); Low on frequency
**Legibility-target:** for-author

**Evidence:**
```
  local row id p l d c x; answers_index || return 1
```
```
    x="$(git cat-file blob ... )" || return 1
    [[ "$x" == keep ]] || return 1
```
```
  [[ "$w" == keep ]] && ges_seen_files "$1" "$o" || { echo "declined: $1's answer does not start seen, [1] or keep, so the state is not accepted; revert or explain the change"; return; }
```

**Why it matters.** The mode's contract has four outcome words, and the skill routes `declined:` and `refuse baseline:` differently. A `declined:` means the owner objected, so the next step is to revert or explain. A `refuse baseline:` means a fault or an entry that is not ready. A failed `answers_index` or blob read in `ges_seen_files` comes out as `declined:`, which reads as an owner objection. Both fail safe: no baseline is written. But the caller cannot tell a broken read from a "no" (fact-check outcome-word gap). Option conflicts in answers files reach `refuse baseline:` through `check_answer`'s skip, the other direction of the same gap. The doc comment at `:139` ("refuse (a fault or an entry not ready)") leaves that case out.

**Recommendation:** Give `ges_seen_files` a third status (say 2 for a fault) and map it to `ges_refuse`. Or note in the comment and the research doc that a read fault there declines. This is low priority, because every path fails closed.

#### 4. The lib header's declared dependency list omits `realday`

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:8-9`
**Move:** 1 (dependency map)
**Confidence:** High (fact-check r1 claim 22, Stale)
**Legibility-target:** for-author

**Evidence:**
```
# Residuals: the research doc's. Caller: dev-cycle.sh after git_harden; uses check_answer, OPTION_AWK, ANSWER_AWK,
# answers_index, main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh).
```
721552cc added a call to `realday` (`:155`). This list is the lib's only declared surface on `dev-cycle-read.sh`. A rename of `realday` would surface only as a death in `ges_run`, which prints NOT checked or refuse, so it fails closed.

**Recommendation:** Add `realday` to the list.

#### 5. Carried, already on the rubric (not re-filed)

**Severity:** Informational
**Location:** rubric `docs/reviews/code-review-rubric-2026-12-08-feat-git-exec-state-c2.md` rows A8, C5, C14; previous pass findings 2 and 6
**Move:** 1, 7
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** These rows are open in the rubric:
- A8 (Acknowledged): no decision-log row yet for the scan's dual role as host tool and image gate code.
- C5 (Deferred): the twin layout rule.
- C14 (Deferred): the scan file set is listed by hand in `install.sh`, `ges_load` and `GATE_CODE`.

The previous pass's finding 2 (the `seen` alias patches `OPTION_AWK` text, now guarded) stands unchanged in code. Its finding 6 (extra files not tied to `tags`) is closed by 721552cc:
```
  [ "$#" -le 2 ] || [ -n "$_snap_tagon" ] || { _snap_fail 'unknown snapshot mode %s' "$3"; return 1; }
```
That refusal is tested ("a misspelt mode is refused, never read as launcher mode"). The code does not contradict any of these rubric notes.

**Recommendation:** None for this pass. A8's decision row lands with the merge, as its revisit trigger says.

## What Looks Good

- **721552cc fixes the divergence at its source line.** It does not add a third copy. `realday` is called, not re-implemented. The mutation run (fact-check r2 E4) shows the test fails without the fix.
- **The scan's public API is now closed.** Any third argument other than `tags` is refused, so extra files cannot ride into launcher mode. The two options of the previous finding 6 no longer share one loose positional list.
- **Dependency direction and layering hold.** The lib uses only the scan's public functions and record format. `GES_PERL` dies on any unknown record shape, and `ges_run` turns any upstream death into NOT checked or refuse. The image copy has one lookup path, by physical path, staged from the commit, with no vendored copy and no `COPY` of a host tool.
- **Knowledge is produced where it is known.** The scan tags each record with the context it walked. The consumer only drops, hashes and orders, and none of dispatch 1's re-derivation is left.
- **The answer extension builds on `OPTION_AWK`/`ANSWER_AWK` text with a shape guard and a back-reference comment.** It does not fork the option rule.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `ges_seen_files` restates `check_answer`'s window and `ANSWERS_FILE_AWK`'s line parse. In step after 721552cc; a future change would drift fail-open | Minor | `git-exec-state.sh:123-133, 155-156` | High |
| 2 | The twin-rule comment calls `scan_std_worktrees` "looser"; it is stricter except on path bytes | Minor | `git-exec-state.sh:27` | High |
| 3 | `ges_seen_files`' one failure code maps a read fault to `declined:` | Minor | `git-exec-state.sh:128-131, 156` | High |
| 4 | The header's dependency list omits `realday` | Informational | `git-exec-state.sh:8-9` | High |
| 5 | A8, C5, C14 and the `OPTION_AWK` text patch carried unchanged; the previous finding 6 closed | Informational | rubric | High |

Rubric mapping: nothing 🔴, nothing 🟡. Findings 1-5 are 🟢 Consider.

## Overall Assessment

The branch keeps its structure sound, and the last fix commit made it slightly better: it closed the scan's open positional API, and it brought the restated answer window back in step with `check_answer` by calling the shared date rule rather than copying it. Dependency direction is correct, with no cycle. The one new cross-module edge, `scripts/` → `devcontainer-config/`, points at a read-only primitive and is staged with a single lookup path. On the question asked, the `realday` fix does not leave amber-level coupling. The window, date rule and line parse now agree with `check_answer` clause by clause, and the remaining S3 restatement is already tracked under A9's deferred fuller fix. Its only risk is a future, fail-open drift, which finding 1 gives a concrete revisit trigger. The most worthwhile small fix in this pass is finding 2. The comment is the only code-level link between the two layout rules, and it states their relation backwards.

## Goal-Alignment Note

The goal is a final confirming pass before merge. Architecturally, nothing blocks the merge: there are no Structural or Coupling findings. The previous pass's Coupling finding has come down to Minor, because 721552cc applied the minimal fix and a mutation test pins it. Findings 2 and 4 are one-line comment fixes that match fact-check verdicts (Incorrect and Stale). If the loop wants a clean pass with no follow-up, they can go in with the merge. Finding 3 restates the fact-check's outcome-word gap as a contract question, and every path in it fails closed. Finding 1's fuller fix and the carried rubric rows are follow-ups, each with a revisit trigger.
