Commit: d59141d3

# API Consistency Review — fix/gate-pin-filter-drivers (final confirming pass)

**Scope:** `git diff d76eb925..d59141d3 -- scripts test docs/working/research-2026-12-03-gate-pin-filter-drivers.md` (scripts/build-loop.sh, four bats files, the research doc)
**Date:** 2026-12-03
**Based on:** Stage 1 merged code-fact-check summary (k=3, `docs/reviews/code-fact-check-report-r{1,2,3}.md`); pass-1 API review `docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-pass1.md` and its dispositions in `docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md` (A4, C8-C12)

## Baseline Conventions

Unchanged from pass 1, re-checked at d59141d3:

- **Line shapes.** `refuse BRIEF: WHY`, `kept BRANCH DIR: WHY`, `refuse state WHAT: WHY`, `refuse worktree-base: WHY`; WHY a lower-case clause, no trailing period. The usage header (lines 1-790) lists every cause each mode can refuse or keep for.
- **Result globals.** `X_WHY` declared `=""` beside its function, reset on entry, printed by the caller after a fixed prefix. `FGIT_NOTE` (new on this branch) is the one fragment-shaped global; its shape ("empty, or '; ' plus a clause") is now stated in fgit's comment (`scripts/build-loop.sh:1042-1043`).
- **Read-failure wording.** "X could not be read (git config exit N)" (`state_gate`, `:996`), "X could not be listed" (`:2059`, `:734`).
- **Gate-side failures in a kept line get their own clause**, with git's text in parentheses only when git refused: `kept $b $p: it could not be unlocked ($(head -n 1 ...))` (`:2324`), versus `kept $b $p: git refused ($why)` (`:2329`), whose existing tests all expect git's own `fatal: ...` inside the parentheses (`test/scripts/build-loop-free.bats:68,71,155,222`).
- **Way-forward suffixes** are "; <what to do>" (`:2288` WT_BASE_WHY, `:2328` lock clause).

## Pass-1 fixes checked

| Pass-1 item | Rubric status | Verdict at d59141d3 |
|---|---|---|
| API 1 / A4: header and checkout_gate comment name the new causes and the raw read | Fixed | **Partly.** `--check` (`:406-413`) and `kept` (`:708-709`) entries and checkout_gate's comment (`:1691-1693`) are updated. The `--merge` W list (`:602-616`), which pass 1's body named as the third consumer, is not, and the two updated entries name only one of fgit's two read failures (Finding 1). |
| API 3 / C9: note wording, racily clean | Fixed | Note text fixed ("or that was just written", `:1072`). The usage header's description of the same case still says only "its timestamps changed" (Finding 2). |
| API 4 / A2: overstated "content the owner's own git would" | Fixed | Fixed in the comment (`:982-986`, scoped to repo-local config, global residual named). |
| API 5 / C10: FGIT_NOTE shape undocumented | Fixed | Fixed (`:1042-1043`). |
| API 2 / C8, API 6 / C11, API 7 / C12 | Won't-Fix | Not re-raised as fix rounds. C12's consequence surfaces once more as a doc inaccuracy (Finding 4). |

## Name-Pattern Audit

No new public name was added after pass 1 (270999db changed wording and internals only). The pass-1 table stands; rows re-verified:

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `fgit DIR GITARG...` | internal helper | `gate_git`, `union_git`, `sgit` | `scripts/build-loop.sh:1421-1431` (now shifted), `scripts/approval-reask-scan.sh:181` | Mixed, as pass 1 (C11 Won't-Fix) |
| `FGIT_WHY` | result global | `CHECKOUT_WHY`, `MERGE_WHY`, `WT_BASE_WHY` | `scripts/build-loop.sh:1703,1996,2270` | Consistent |
| `FGIT_NOTE` | result global (fragment) | none of its kind | none — searched `scripts/build-loop.sh`, `scripts/lib/*.sh` for `[A-Z_]+_(NOTE\|MSG\|HINT)` | New category, now documented (C10 fixed) |
| "the filter drivers configured in DIR could not be read (git config exit N)" | refusal text | `it could not be read (git config exit $rc)` | `scripts/build-loop.sh:996` | Consistent wording (place-by-path: C8 Won't-Fix) |
| "the submodules in DIR could not be listed" | refusal text | "the worktrees could not be listed" | `scripts/build-loop.sh:2059` | Consistent wording |
| `lfs_filter`, `FNOTE` (tests) | test helper / constant | `honest`, `cook`, `refused`, `shim` | `test/scripts/build-loop-{check,merge}.bats` | Consistent |

## Findings

#### 1. The usage header still omits fgit's refusal causes from `--merge`'s W list, and names only one of its two read failures in `--check` and `kept`

**Severity:** Minor
**Location:** `scripts/build-loop.sh:602-616` (`--merge` W list), `:406-407` (`--check`), `:708-709` (`kept`)
**Move:** 3 (consumer contract, documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence (`--merge` W list; excerpt ends inside the list, which continues to `:621` with no filter mention):
```
#             cannot be updated. With the branch checked out in W, also when
...
#             copy whose source the merge changes (WHY names each such PATH,
#             a rename by its destination), or a questions.md not holding
#             HEAD's bytes (moved or renamed away included) the land would
#             carry while restoring questions-archive.md by the archive
#             rule, or git status fails or warns there, has a file to
```
Evidence (the code that reaches that list):
```
    fgit "$w" -C "$w" status --porcelain=v1 -z --untracked-files=no > "$GATE_TMP/wstatus" 2>"$GATE_TMP/err" && [[ ! -s "$GATE_TMP/err" ]] \
      || { MERGE_WHY="${FGIT_WHY:-git status failed or warned in $in}"; return 1; }
```
```
  [[ -z "$bad" ]] || { MERGE_WHY="$in has tracked edits the land can neither carry nor restore:$bad$FGIT_NOTE"; return 1; }
```
Evidence (`--check` and `kept` entries):
```
#                 status failing or warning, or the filter drivers it pins
#                 off unreadable (brief 2026-12-03-gate-pin-filter-drivers).
```
```
#                 inside DIR, DIR missing or a symbolic link, the filter
#                 drivers it pins off unreadable, or git refused (a
```

Pass 1's Finding 1 said the new causes reach three header entries (`--check`, `--merge`'s W refusal, `kept`); rubric A4 is marked Fixed, but `grep -n 'pins off\|filter driver' scripts/build-loop.sh` finds only `:406` and `:708-709` in the header. `--merge`'s list, which the file otherwise keeps exhaustive (it already names "git status fails or warns there"), names neither fgit read failure, nor that W's tracked files are read raw so a stale filtered file counts as a "tracked edit", nor that the PATH list can be followed by the "; the gate reads ..." suffix. Separately, both updated entries say "the filter drivers it pins off unreadable" while fgit has a second cause, "the submodules in DIR could not be listed" (`:1059`, `:1061`; tested at `test/scripts/build-loop-check.bats` "--check refuses, naming the gap..."). Fact-check r1 11/12 and r2 17b flagged the same. Every refusal text is self-explanatory, so no consumer misparses; the gap is the header-as-contract.

**Recommendation:** In `--merge`'s W list add "or the filter drivers or submodules git status reads cannot be listed; W's tracked files are read with no filter driver (a stale filtered file counts as an edit, and the line then ends with the way forward)". Change "the filter drivers it pins off unreadable" to "the filter drivers or submodules it pins off could not be listed" in `--check` and `kept`.

#### 2. The `--check` header describes the raw-read false refusal as "its timestamps changed" only; the note it promises now also names the racily-clean case

**Severity:** Minor
**Location:** `scripts/build-loop.sh:410-413` vs `:1072` and `:1040-1042`
**Move:** 7 (asymmetry between header, fgit comment and emitted text); fact-check r1 11/12, r3 16
**Confidence:** High
**Legibility-target:** for-author

Evidence:
```
#                 nested repositories are allowed; git status runs with no
#                 filter driver, so a filtered file it must hash again (its
#                 timestamps changed) reads as modified unless its raw bytes
#                 match, and the line then says so. The merge's own refusals above (a
```
```
  [[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE="; the gate reads tracked files without the repository's filter drivers, so a filtered file whose timestamps changed, or that was just written, can read as modified until git status there refreshes the index"
```

The C9 fix widened the note and fgit's comment ("or that is racily clean") but not the header sentence describing the same behaviour. An owner whose refusal arrives right after a checkout (no timestamp change) reads the header and finds no matching cause; the line itself is right. Three phrasings now describe one case ("its timestamps changed", "racily clean", "just written").

**Recommendation:** Header: "(its timestamps changed, or it was written in the same second as the index)".

#### 3. A gate-side fgit failure in `--free-worktrees` prints as "git refused (...)"

**Severity:** Minor
**Location:** `scripts/build-loop.sh:2326-2329` (free_one, read whole `:2298-2330`)
**Move:** 4 (error consistency)
**Confidence:** High (read; the flow is direct)
**Legibility-target:** for-author

Evidence:
```
  if fgit "$p" -c status.showUntrackedFiles=normal worktree remove -- "$p" 2>"$GATE_TMP/err"; then echo "freed $b $p"; return 0; fi
  why="${FGIT_WHY:-$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE}"
  git worktree lock --reason "${lk#locked }" "$p" 2>/dev/null || why+="; its lock could not be put back"
  echo "kept $b $p: git refused ($why)"
```
Precedent (gate-side failure in its own clause):
```
  git worktree unlock "$p" 2>"$GATE_TMP/err" || { echo "kept $b $p: it could not be unlocked ($(head -n 1 "$GATE_TMP/err"))"; return 0; }
```

When fgit's read fails it returns 125 without running git, yet the line reads `kept B P: git refused (the filter drivers configured in P could not be read (git config exit N))`, with nested parentheses. Every other kept cause the gate detects itself has its own clause (`:2302-2324`), and the existing tests treat "git refused (" as followed by git's own `fatal:` text (`build-loop-free.bats:68,222`). The header (`:708-709`) lists "the filter drivers it pins off unreadable" as a cause separate from "git refused", so the emitted line contradicts its own contract (fact-check r2 17b noted this). Cosmetic for a person reader, and `kept` is "for a person to read"; no exit-code or prefix change.

**Recommendation:** `[[ -z "$FGIT_WHY" ]] || { echo "kept $b $p: $FGIT_WHY"; ...relock...; }` before the "git refused" branch, or relock first and print `kept $b $p: $FGIT_WHY` when set.

#### 4. The research doc says the false-refusal case "now ends with the way forward"; for `--start`/`--prompt`'s wt_base it does not

**Severity:** Informational
**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:51` (also `:35`, "a status refusal names the way forward"); code `scripts/build-loop.sh:2286-2289`
**Move:** 3 (documentation drift); fact-check r2 14; pass-1 API 7 (C12 Won't-Fix)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence:
```
- False refusal: ... The gate then refuses (fail closed), and the refusal now ends with the way forward: the owner's own `git status` there refreshes the index. Revisit if this fires in real use more than rarely.
```
```
    out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
...
    elif [[ "$rc" -eq 1 || -n "$out" ]]; then WT_BASE_WHY="git does not ignore everything in $b in the main worktree (its .gitignore, or a negation in another one); make it ignore the directory's contents, as a .gitignore of * does"
```

C12's code disposition stands (fails closed). The doc sentence, though, is the record a later "revisit if this fires" reader will use, and it is false for the one site where the advice given is the wrong cure. Not re-raised as a code fix.

**Recommendation:** Add to `:51`: "except in wt_base (--start, --prompt), where FGIT_NOTE is lost in `$(...)` and the refusal names the .gitignore (rubric C12)".

## What Looks Good

- **A2 fix is correct and complete in the code comment**: `:982-986` scopes the write-side claim to repo-local config and names the global-config pointer case as pre-existing; 270999db's body corrects 80cadb08's (commit bodies cannot be edited).
- **C10**: FGIT_NOTE's fragment contract is now written down where a second `*_NOTE` author would look.
- **C9 wording** in the emitted note is accurate and the `FNOTE` constants in both bats files (`check.bats`, `merge.bats:33`) were updated in step with it, so the asserted consumer string matches the code.
- **No line shape, prefix or exit code changed** across the branch; `${FGIT_WHY:-<old text>}` keeps both pre-existing status-failure texts byte-for-byte when fgit's read succeeds.
- **The GIT_CONFIG fix (A1) changes no surface**: `env -u GIT_CONFIG` is internal to the name read, and the new test asserts behaviour (no marker), not text.
- **Test titles** follow the suites' convention of naming the brief and the constraint (`(brief ..., H2)`, `(..., security pass 1 F1)`).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Header: `--merge`'s W list names none of fgit's causes or the raw read; `--check`/`kept` omit "submodules could not be listed" (A4 only partly fixed) | Minor | `scripts/build-loop.sh:602-616,406-407,708-709` | High |
| 2 | `--check` header names only "timestamps changed"; the note and comment now also name racily clean | Minor | `scripts/build-loop.sh:410-413` | High |
| 3 | fgit's own read failure in free_one prints inside "git refused (...)", contrary to the header and sibling kept clauses | Minor | `scripts/build-loop.sh:2326-2329` | High |
| 4 | Research doc claims the false refusal "now ends with the way forward"; not in wt_base | Informational | `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:51` | High |

## Overall Assessment

The branch is consistent with build-loop.sh's consumer contract where machines read it: no prefix, line shape or exit code changes, the old texts survive as fallbacks, and the new texts reuse existing wording. Pass-1 fixes A2, C9 and C10 are correct; A4 is incomplete (the `--merge` header list was missed, and both updated entries name one of two causes). The remaining items are three Minor doc/wording gaps in the person-read surface and one Informational doc inaccuracy, all fixable in place in a few lines with no design change; none blocks landing on its own, but Finding 1 is the unclosed remainder of an amber item marked Fixed.

## Goal-Alignment Note

- **Success criterion (verbatim):** an API-consistency review saved at /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers/docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-final.md, structured per the api-consistency-reviewer skill, first line `Commit: d59141d3`.
- **Answered:** Full-branch API surface (refusal/kept/verdict lines, usage header, WHY/NOTE globals, return codes) re-checked at d59141d3; pass-1 fixes A2, A4, C9, C10 verified for correctness and completeness. Four findings: three Minor, one Informational; no Breaking or Inconsistent.
- **Out of scope:** Option B vs A design; security of the unpinned write calls (C5-C7); performance (C1-C4); pass-1 Won't-Fix items C8, C11, C12 as code changes; running the bats suites (no probe was run; all findings are from reading complete functions); docs/reviews/* artifacts.
- **Escalate:** None. A4 is marked Fixed in the rubric but Finding 1 shows it partly open: the orchestrator should reopen A4 (or record its remainder) rather than carry it as Fixed.
