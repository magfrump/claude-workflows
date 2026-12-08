Commit: ce44ea99

# API Consistency Review — fix/gate-pin-filter-drivers (pass 4, final confirming)

**Scope:** `git diff refs/heads/main...HEAD` (HEAD ce44ea99): scripts/build-loop.sh's usage header and refusal/kept/verdict line texts; with focus on dad5f52e's unreviewed fixes (fgit's stray-variable wording, the `--merge`/`--free-worktrees` header lines, wt_base writing fgit's output to a file)
**Date:** 2026-12-06
**Based on:** Stage 1 merged code-fact-check summary (k=3, `docs/reviews/code-fact-check-report-2026-12-06-gate-pin-filter-final-r{1,2,3}.md`, via the shared review block); prior API reports `docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-{pass1,final,pass3}.md`; rubric `docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md`. Two probes run against the worktree's script in scratch repos (below).

## Baseline Conventions

- **Line grammar.** Each mode prints line-oriented verdicts (`refuse BRIEF: WHY`, `refuse worktree-base: WHY`, `refuse state WHAT: WHY`, `kept BRANCH DIR: WHY`, `freed ...`), exit 2 on refusal. The usage header (`scripts/build-loop.sh:1-800`) enumerates every cause per mode; the orchestrator and a person act on the WHY as written.
- **WHY globals.** `<FUNC>_WHY` reset at entry, set before `return 1`, copied by the caller (`CHECKOUT_WHY`, `WT_BASE_WHY`, `MERGE_WHY`). A caller that needs a global from a helper avoids `$(...)` and writes to a file (checkout_gate, `:1717` "To a file").
- **Stray-variable refusal phrase.** "`$v` ... set in the caller's environment, so git can read another repository, work tree, index or object store" (caller_gate `:1033`; checkout_gate `:1715` drops "in the caller's environment"). Headers of the caller_gate modes say "a GIT_DIR-style variable set in the caller's environment" (`:727-728`, `:748-750`, `:776-778`); the `--check` header lists the five names (`:403-405`).
- **Fragments.** `FGIT_NOTE` is "; " plus a clause, appended at the end of a refusal (documented at fgit's comment, `:1054-1056`); a gate-side clause inside `git refused (...)` already has precedent (`; its lock could not be put back`, `build-loop-free.bats:222`).
- **Suffix advice.** `--start`/`--prompt` append "; give --dir" to every wt_base refusal (`:2258`, `:2260`).

## Name-Pattern Audit

dad5f52e introduces no new public name: no flag, mode, line prefix, exit code or global. Its only new identifier is an internal scratch file. Branch-level names were audited in pass 3 and are unchanged; their rows are carried here so the audit stands alone.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `$GATE_TMP/wb` (dad5f52e) | internal scratch file | `$GATE_TMP/status`, `$GATE_TMP/wstatus`, `$GATE_TMP/fk` | `scripts/build-loop.sh:1062,1717,2114` | Consistent: short `$GATE_TMP/<tag>` name, written by redirect as checkout_gate's is |
| `fgit DIR GITARG...` | internal git wrapper | `gate_git`, `union_git` | `scripts/build-loop.sh:1450-1459` | Informational, unchanged from pass 3 F5 (reversed `<scope>_git` order; not consumer-visible) |
| `FGIT_WHY` | result global | `CHECKOUT_WHY`, `WT_BASE_WHY`, `MERGE_WHY` | `scripts/build-loop.sh:1715,2283,2032` | Consistent |
| `FGIT_NOTE` | result fragment | `EXCLUSION_NOTE`, `R_NOTE` (pass 3's precedents) | pass-3 report row | Consistent; shape documented at `:1054-1056` |
| stray-variable WHY from fgit | refusal text | caller_gate / checkout_gate phrase | `scripts/build-loop.sh:1033,1715` | Consistent now (pass-3 F2 closed): identical clause to caller_gate's |

## Findings

#### 1. The `--merge` header hangs the raw-read note on the questions.md refusal, which never carries it

**Severity:** Minor
**Location:** `scripts/build-loop.sh:611-616` (header); `:2032-2033` (the two refusals)
**Move:** 3 (documentation drift)
**Confidence:** High (k=3 unanimous in Stage 1; re-read here)
**Legibility-target:** a person or orchestrator author reading the `--merge` header to learn which refusal line ends with the way-forward note

Evidence (header):
```
#             a rename by its destination), or a questions.md not holding
#             HEAD's bytes (moved or renamed away included) the land would
#             carry while restoring questions-archive.md by the archive
#             rule (git status reads W with no filter driver: a filtered
#             file it must hash again reads as such an edit unless its raw
#             bytes match, and the line then says so), or git status fails
```
Evidence (code):
```
  [[ -z "$bad" ]] || { MERGE_WHY="$in has tracked edits the land can neither carry nor restore:$bad$FGIT_NOTE"; return 1; }
  [[ -z "$lose" ]] || { MERGE_WHY="$in has an edited questions file the land would carry while restoring docs/working/questions-archive.md, losing the entries moved out of it:$lose"; return 1; }
```
dad5f52e's message says it "hangs the raw-read note on the tracked-edits refusal that carries it", but the parenthetical sits after the questions.md clause, so "such an edit ... and the line then says so" reads as describing the questions.md refusal. That refusal comes from `hash-object --no-filters` (`:2030`), not git status, and never appends `FGIT_NOTE`. The tracked-edits refusal (`... has any other tracked edit at a path the merge changes`, `:608-609`) is the one that does. A consumer told "the line then says so" for the questions refusal will look for a note that is not there. The `--check` header (`:410-414`) gets this right by attaching the note to the "git status shows" clause.

**Recommendation:** Move the parenthetical to follow "has any other tracked edit at a path the merge changes" (`:608-609`), or reword it to "(... reads as a tracked edit ..., and that line then says so)".

#### 2. `--worktree-base` and `--start`/`--prompt` headers do not list fgit's refusals, which wt_base now prints verbatim

**Severity:** Minor
**Location:** `scripts/build-loop.sh:742-750` (`--worktree-base` list), `:647-652` (`--start` refuse list), `:2303` (wt_base), `:2260` (`--start` suffix)
**Move:** 3 (documentation drift), 4 (error consistency)
**Confidence:** High (probed)
**Legibility-target:** a person or orchestrator reading the header to decide what a `refuse worktree-base:` or `refuse BRIEF:` line means and what to do next

Evidence (header):
```
#             - a mkdir or write failed, or git status or check-ignore failed;
#             - git sees anything in WTB, or does not ignore a new wt- name there;
#             - or, as for --state, a refuse state line comes from the state
#               gate, default_gate or a GIT_DIR-style variable set in the
#               caller's environment.
```
Evidence (code, `:2303`): `if [[ "$rc" -gt 1 && -n "$FGIT_WHY" ]]; then WT_BASE_WHY="$FGIT_WHY"`

Evidence (probe, scratch repo, git shimmed to fail only `config --get-regexp ^filter\.` with exit 3):
```
refuse worktree-base: the filter drivers configured in /tmp/claude-1000/s/476936678491/scratchpad/2026-12-03-gate-pin-filter-drivers/api/probe.BYGq/r could not be read (git config exit 3)
exit 2
```
This is the intended effect of dad5f52e (closes rubric C12/A10): the specific reason now reaches the line. But the `--worktree-base` header still describes the only git-read failure as "git status or check-ignore failed", which is now printed only when fgit's own reads succeeded. The `--check`, `--merge` and `--free-worktrees` headers each gained "the filter drivers it pins off or the submodules it reads them from unreadable"; `--worktree-base` is the one mode left out (fact-check r3 noted `:746`). For `--start`/`--prompt`, the header covers wt_base only by "or --worktree-base refuses it", yet the stray-variable refusal they now print (`refuse B: GIT_DIR is set in the caller's environment, so git can read ...; give --dir`, asserted in `build-loop-dispatch.bats`) is one `--worktree-base` itself never prints that way (caller_gate refuses first with a `refuse state` line, `:1131`). So the cross-reference points at a list that does not contain the line.

**Recommendation:** Add "or the filter drivers it pins off or the submodules it reads them from are unreadable" to `:746`, matching the other three modes, and to `--start`'s refuse list add "a GIT_DIR-style variable set in the caller's environment (on the default base)".

#### 3. wt_base appends the raw-read note to a "not ignored" refusal caused only by untracked files, in any repository with a filter key

**Severity:** Minor
**Location:** `scripts/build-loop.sh:2305` (wt_base), `:1085` (FGIT_NOTE set whenever any `filter.*` name is configured)
**Move:** 4 (error consistency)
**Confidence:** High (probed)
**Legibility-target:** the person reading a `refuse worktree-base:` (or `--start` / `--prompt`) line who must decide whether to fix `.gitignore` or refresh the index

Evidence (code):
```
    elif [[ "$rc" -eq 1 || -n "$out" ]]; then WT_BASE_WHY="git does not ignore everything in $b in the main worktree (its .gitignore, or a negation in another one); make it ignore the directory's contents, as a .gitignore of * does${out:+$FGIT_NOTE}"
```
Evidence (probe: `filter.lfs.{clean,smudge}=cat`, `required=true`, no `.gitattributes` at all, `.worktrees/.gitignore` = `nothing`, one untracked file `.worktrees/untracked`; then the same with the filter section removed):
```
refuse worktree-base: git does not ignore everything in .../r/.worktrees in the main worktree (its .gitignore, or a negation in another one); make it ignore the directory's contents, as a .gitignore of * does; the gate reads tracked files without the repository's filter drivers, so a filtered file whose timestamps changed, or that was just written, can read as modified until git status there refreshes the index
exit 2
---- no filter config
refuse worktree-base: git does not ignore everything in .../r/.worktrees in the main worktree (its .gitignore, or a negation in another one); make it ignore the directory's contents, as a .gitignore of * does
```
`out` holds untracked (`??`) lines as well as tracked ones (`--untracked-files=normal`), and the pin can only change a tracked entry's verdict. Here nothing is tracked, no attribute selects the filter, and the note still claims a raw read "can read as modified" and points at refreshing the index: the wrong cure, offered next to the right one. In checkout_gate and edits the note follows verdicts that are tracked-file-only (`--untracked-files=no`), so there it is at worst a "can"; wt_base is the one call site whose output mixes in untracked entries. (Rubric C9 kept the broad append on purpose; this is the case where the broad append contradicts the line it ends.)

**Recommendation:** Append the note only when `out` has a non-`??` line, e.g. `[[ "$out" == *$'\n'[!?]* || "$out" == [!?]* ]]`, or accept it and add wt_base's untracked case to C9's disposition.

#### 4. `--start`'s stray-variable refusal advises "give --dir", where its siblings' remedy is to unset the variable

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2260`, `:1063`; test `test/scripts/build-loop-dispatch.bats` ("--start refuses with GIT_DIR set ...")
**Move:** 4 (error consistency)
**Confidence:** Medium
**Legibility-target:** the orchestrator or person acting on the refusal's way forward

Evidence:
```
    elif [[ "$DIR" == "$MAINWT/$WT_BASE_NAME/wt-$stem" ]] && ! wt_base; then x="$WT_BASE_WHY; give --dir"
```
```
    [ "$status" -eq 2 ] && [ "$output" = "refuse $B: GIT_DIR is set in the caller's environment, so git can read another repository, work tree, index or object store; give --dir" ] || { show; return 1; }
```
Every other place this refusal appears ends at "object store", leaving unsetting the variable as the implied fix. Here the generic wt_base suffix steers the caller to `--dir`, which the research doc (`:66`) confirms skips the check rather than removes the cause, so the same `--start` then runs its other git calls with GIT_DIR still set. The suffix is pre-existing and correct for the .gitignore causes; it is only a poor fit for this one. Informational: the orchestrator never sets these variables (pass-3 Stage 1), and the line is accurate.

**Recommendation:** Optional: skip "; give --dir" when `FGIT_WHY` supplied the reason, or accept as is.

## What Looks Good

- **Pass-3 F2 closed.** fgit's stray-variable WHY (`:1063`) now uses caller_gate's clause word for word ("set in the caller's environment, so git can read another repository, work tree, index or object store"), and the merge bats glob matches it. No more "could not be read" overlap with the genuine read failure on `:1066`.
- **Pass-3 F1 closed.** The stray-variable cause moved from the `--free-worktrees` kept list (where caller_gate makes it unreachable) to the `--merge` into W list (`:618-620`), naming the five variables as the `--check` header does (`:403-405`).
- **Pass-3 F3 / rubric C12 closed.** wt_base writes fgit's output to `$GATE_TMP/wb` (the checkout_gate pattern), so FGIT_WHY reaches `--worktree-base`, `--start` and `--prompt` (probe above), and the generic "git status or check-ignore failed" text is kept as the fallback for a real git failure, so existing consumers of that text see no change. FGIT_WHY cannot be stale there: fgit resets it on entry and the branch requires `rc > 1`.
- **No breaking change.** No flag, mode, prefix or exit code changed across the branch; every new cause uses the existing `refuse`/`kept` grammar with exit 2 and is asserted by its full first line.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `--merge` header attaches the raw-read note to the questions.md refusal, which never prints it | Minor | `scripts/build-loop.sh:611-616`, `:2032-2033` | High |
| 2 | `--worktree-base`/`--start` headers omit fgit's refusals that wt_base now prints | Minor | `scripts/build-loop.sh:742-750`, `:647-652`, `:2303` | High |
| 3 | wt_base appends the raw-read note when only untracked files (and any filter key) are present | Minor | `scripts/build-loop.sh:2305` | High |
| 4 | `--start`'s stray-variable refusal ends "give --dir" rather than implying unset | Informational | `scripts/build-loop.sh:2260` | Medium |

## Overall Assessment

dad5f52e fixes all three pass-3 API findings as intended and introduces no new public name, flag, prefix or exit code; the CLI contract is backward-compatible. What remains is header and message-text drift, each a one- or two-line fix: the raw-read parenthetical is attached to the wrong `--merge` clause (F1), `--worktree-base`'s header did not gain the fgit-unreadable cause the other three modes gained (F2), and wt_base's note can follow a refusal it cannot explain (F3). None changes a verdict, misleads the orchestrator's parsing, or lets anything through; all affect what a person reading a refusal does next. The branch is consistent with the script's conventions and mergeable with these as Minor, fix-or-accept items.

## Goal-Alignment Note

**Success criterion (verbatim):** "a markdown report saved to docs/reviews/api-consistency-review-2026-12-06-gate-pin-filter-final.md in that worktree, first line `Commit: ce44ea99`, structured per the api-consistency-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with a Goal-Alignment Note."

**Answered:** The full-branch CLI surface was re-checked, with dad5f52e's unreviewed fixes read in their enclosing functions (fgit, wt_base, edits, free_one) and two behaviours probed in scratch repos. Pass-3 F1, F2, F3 are closed. Four findings: three Minor, one Informational; none Breaking or Inconsistent. The pass is not fully clean.

**Out of scope:** pass-3 F4 (raw paths in FGIT_WHY) and F5 (`fgit` name), both accepted, not re-raised; FGIT_NOTE inside free_one's `git refused (...)` (pre-existing precedent, C9); the fgit header's "without running git" wording, research-doc cost/racy notes and commit-message accuracy (Stage 1 items); security of unpinned write calls; A7 (immutable 80cadb08 body).

**Escalate:** None. All findings are author-fixable in place or acceptable as residuals.

**Decisions for the author:** F1 and F2 are header-only edits; F3 is a one-condition code change (plus a bats case) or an extension of C9's accepted disposition; F4 optional.
