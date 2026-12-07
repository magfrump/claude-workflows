Commit: bb7bf9da

# API Consistency Review — fix/gate-pin-filter-drivers (pass 3, final confirming)

**Scope:** `git diff d76eb925..bb7bf9da` — scripts/build-loop.sh (usage header, fgit, checkout_gate, land, edits, wt_base, free_one), test/scripts/build-loop-{check,merge,free,dispatch}.bats, docs/working/research-2026-12-03-gate-pin-filter-drivers.md
**Date:** 2026-12-03
**Based on:** Stage 1 code-fact-check, pass 3 (docs/reviews/code-fact-check-report-2026-12-03-gate-pin-filter-pass3-r{1,2,3}.md, summary in the shared review block); prior reports api-consistency-review-2026-12-03-gate-pin-filter-pass1.md and -final.md; rubric code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md

## Baseline Conventions

- **Output lines.** Every mode prints line-oriented verdicts: `refuse BRIEF: WHY`, `refuse state WHAT: WHY`, `kept BRANCH DIR: WHY`, `hold ...`, `freed ...`. The orchestrator relays the WHY text as written. The usage header (`scripts/build-loop.sh:1-860`) lists every cause each mode can print, and the tests assert the full first line.
- **WHY globals.** A gate helper sets `<NAME>_WHY` (CHECKOUT_WHY, WT_BASE_WHY, MERGE_WHY, LIST_WHY, PATHS_WHY, STEAL_WHY...), resets it at entry, and returns 1. The caller copies it into its line. A `$(...)` caller loses the global, which is why checkout_gate sends output "To a file" (`:1722`).
- **Return codes of git wrappers.** `gate_git` (`:1454-1459`) returns git's status, or 3 when git wrote to stderr. `union_git` (`:1450`) is a thin `<scope>_git` wrapper.
- **Message fragments.** A fragment appended to a message starts with its own separator: `EXCLUSION_NOTE=" (...)"` (`scripts/self-improvement.sh:1511`), `R_NOTE` (`scripts/paper-queue.sh:119`).
- **Stray-variable refusals.** Two sites state one condition in one phrase: `caller_gate` `refuse state $v: set in the caller's environment, so git can read another repository, work tree, index or object store` (`:1032`) and `checkout_gate` `$v is set, so git can read another repository, work tree, index or object store` (`:1714`). The `--state` header (`:153-156`) and the `--free-worktrees`, `--worktree-base` and `--health-prep` headers ("a GIT_DIR-style variable set in the caller's environment") describe it the same way.
- **Paths in WHY.** Paths taken from the repository go through `showpath` (`:1634`: `?` unless every character is a NAMECHARS one). W is named by role (`$in` = "the worktree with the default branch checked out", `:2064`), and the checkout as "the checkout".

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `fgit DIR GITARG...` | function (internal git wrapper) | `gate_git`, `union_git`, `git_harden` | `scripts/build-loop.sh:1450-1459`, `scripts/lib/dev-cycle-read.sh` | Informational: siblings are `<scope>_git`, and `fgit` reverses that order. It is internal, so no consumer sees it (Finding 5). |
| `FGIT_WHY` | global (refusal reason) | `CHECKOUT_WHY`, `WT_BASE_WHY`, `MERGE_WHY` | `scripts/build-loop.sh:1709,2282,2008` | Consistent: `<FUNC>_WHY`, reset at entry. |
| `FGIT_NOTE` | global (message fragment) | `EXCLUSION_NOTE`, `R_NOTE` | `scripts/self-improvement.sh:1511`, `scripts/paper-queue.sh:119` | Consistent: a `_NOTE` fragment that carries its own leading separator ("; "). |
| return `125` (fgit refused, git not run) | return code | `gate_git`'s `3`; the `return 1` + `_WHY` helpers | `scripts/build-loop.sh:1457`, `:1710-1721` | Consistent enough: callers key on `FGIT_WHY`, never on 125. The comment documents it (`:1051`). |
| `kept B P: <FGIT_WHY>` (no "git refused (...)" wrapper) | output line variant | `kept B P: it could not be unlocked (...)`, `kept B P: its brief is not read (...)` | `scripts/build-loop.sh:2310-2343` | Consistent: the gate's own reasons print bare, and only git's stderr gets the "git refused (...)" wrapper. This closes final-pass finding 3. |
| `lfs_filter`, `FNOTE` | test helpers | `honest`, `cook`, `coref`; `ENVS`, `STAT` | `test/scripts/build-loop-check.bats:928,966-987` | Consistent: lower-case helper verbs, upper-case expected-text constants. |

## Findings

#### 1. The `--merge` header leaves out the stray-variable refusal that `--merge` and `--land-cycle` now print, and the `kept` header names it where it cannot print

**Severity:** Minor
**Location:** `scripts/build-loop.sh:614-618` (`--merge` W list), `:714-717` (`--free-worktrees` kept), `:1062` (the refusal), `:1131` (caller_gate)
**Move:** 3 (documentation drift), 7 (asymmetry)
**Confidence:** High

Evidence (header for `--merge` into W, `:614-618`):
```
#             rule, or git status fails or warns there (it runs with no
#             filter driver: a filtered file it must hash again reads as
#             modified unless its raw bytes match, and the line then says so)
#             or the filter drivers it pins off or the submodules it reads
#             them from are unreadable, has a file to
```
Evidence (kept header, `:714-717`):
```
#                 inside DIR, DIR missing or a symbolic link, the filter
#                 drivers it pins off or the submodules it reads them from
#                 unreadable (or a variable that points git elsewhere set),
#                 or git refused (a
```
Evidence (`:1062`, `:1131`):
```
  k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY="${k%%$'\n'*} is set in the caller's environment, so the filter drivers in $d could not be read"; return 125; }
if [[ "$MODE" == state || "$MODE" == free-worktrees || "$MODE" == worktree-base || "$MODE" == health-prep ]]; then caller_gate || exit 2; fi
```
bb7bf9da added the variable case to the one header that cannot print it. `--free-worktrees` exits through caller_gate at startup (`:1131`) before free_one runs, and that header already says so at `:722-727` ("a GIT_DIR-style variable set in the caller's environment"); fact-check r1-r3 agree it is unreachable. The `--merge` into W path can print it (bats "--merge into W refuses with GIT_DIR set"), and so can `--land-cycle`, which lands "as --merge does". Their header names only "unreadable", which reads like a git failure, not a variable the caller can unset. A consumer who uses the header to decide what to do next is told about a cause where it cannot happen and not told where it can.

**Recommendation:** Move the parenthetical from the kept list (`:716`) to the `--merge` W list (`:617-618`), for example "...are unreadable (or a GIT_DIR-style variable is set in the caller's environment)".

#### 2. fgit words the stray-variable refusal differently from its two siblings, and its "could not be read" is inaccurate

**Severity:** Minor
**Location:** `scripts/build-loop.sh:1062`; siblings `:1032`, `:1714`; test `test/scripts/build-loop-merge.bats:436-441`
**Move:** 4 (error consistency)
**Confidence:** High

Precedent: "`$v` is set ..., so git can read another repository, work tree, index or object store" used in `scripts/build-loop.sh:1032` (caller_gate) and `scripts/build-loop.sh:1714` (checkout_gate), and asserted as `ENVS` in `test/scripts/build-loop-check.bats:928`

Evidence:
```
    echo "refuse state $v: set in the caller's environment, so git can read another repository, work tree, index or object store"; bad=1   # :1032
  [[ -z "$v" ]] || { CHECKOUT_WHY="$v is set, so git can read another repository, work tree, index or object store"; return 1; }   # :1714
  k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY="${k%%$'\n'*} is set in the caller's environment, so the filter drivers in $d could not be read"; return 125; }   # :1062
```
All three sites test the same condition (`stray_vars`), but the third uses a new explanation. The explanation is also wrong as stated. The drivers can be read; fgit refuses because the read would follow the variable to another repository while a submodule's status would drop it (fgit's own comment, `:1049-1050`). A reader who sees "could not be read" looks for a permissions or corruption problem, not a variable to unset. The fgit text also echoes the "could not be read" wording of the genuine read failure on `:1066`, so the two causes look alike, though they are different conditions with different fixes.

**Recommendation:** Reuse the established clause, e.g. `"$v is set in the caller's environment, so git can read another repository, work tree, index or object store (the filter drivers in ... were not read)"`, or simply checkout_gate's exact text. Then update the glob in build-loop-merge.bats:439.

#### 3. In `--start` and `--prompt`, fgit's refusals are replaced by wt_base's generic "git status or check-ignore failed"

**Severity:** Minor
**Location:** `scripts/build-loop.sh:2299-2301` (wt_base, read whole `:2280-2305`); research doc `:49`
**Move:** 4 (error consistency), 3 (documentation drift)
**Confidence:** Medium (reachability is taken from Stage 1 r2/r3; I did not re-probe it)

Evidence:
```
    out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
    [[ "$rc" -ne 0 ]] || GIT_LITERAL_PATHSPECS=0 git -C "$MAINWT" check-ignore -q -- "$WT_BASE_NAME/wt-x" 2>/dev/null || rc=$?
    if [[ "$rc" -gt 1 ]]; then WT_BASE_WHY="git could not say whether it ignores $b (git status or check-ignore failed)"
```
Research doc `:49`: "`--merge`, `--land-cycle`, `--start` and `--prompt` did not refuse these before."

fgit runs inside `$(...)`, so its `FGIT_WHY` and `FGIT_NOTE` are lost in the subshell. Every fgit refusal therefore reaches the `--start` and `--prompt` consumer as "git status or check-ignore failed": a caller's GIT_DIR (new in bb7bf9da), an unreadable driver list, or an unlistable submodule. The other three fgit call sites carry `FGIT_WHY` to the line. The rubric already kept the lost FGIT_NOTE (C12) as a residual. The stray-variable case is new in bb7bf9da, though, and the research doc presents it as a new refusal for `--start`/`--prompt` without saying it is unnamed there. The codebase already has the pattern that would keep the reason: checkout_gate writes to a file "To a file: bash would warn on stderr about the NULs a $(...) drops" (`:1717-1718`).

**Recommendation:** Have wt_base call fgit with output to `$GATE_TMP/...` (as checkout_gate does), then use `${FGIT_WHY:-git could not say whether it ignores $b (git status or check-ignore failed)}`. That also closes C12. Otherwise, add one line to the research doc's `:49` and residuals saying the `--start`/`--prompt` refusal uses the generic text.

#### 4. FGIT_WHY names its directory by raw path; sibling WHYs name it by role or through showpath

**Severity:** Informational
**Location:** `scripts/build-loop.sh:1062,1066,1071,1073`; consumers `:1719` (checkout_gate), `:2115` (land), `:2340-2343` (free_one)
**Move:** 4 (error consistency)
**Confidence:** Medium

Evidence:
```
    [[ "$rc" -le 1 ]] || { FGIT_WHY="the filter drivers configured in $d could not be read (git config exit $rc)"; return 125; }
    git -C "$d" ls-files -z --stage > "$GATE_TMP/fs" 2>/dev/null || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
      [[ "$k" != 160000\ * || ! ( -e "$d/$p/.git" || -L "$d/$p/.git" ) ]] || todo+=("$d/$p")
```
The text a consumer sees depends on the caller: `the filter drivers configured in . could not be read` for `--check` (the test asserts this, build-loop-check.bats:354), an absolute W path for `--merge`, and `./sub/inner` for a nested submodule. Siblings say "in the checkout" (`:1719`) or `$in` (`:2115`), and they pass repository-supplied paths through `showpath` (`:2022,2119`). The submodule part `$p` comes from `ls-files` unfiltered, so a submodule path holding a newline would split a `refuse` line in two. Under S1 that is an unlikely honest slip, so this is informational.

**Recommendation:** Optional. Name the top directory by the caller's role and pass the submodule suffix through `showpath`, or leave as is and note it as accepted.

#### 5. `fgit` reverses the `<scope>_git` order of its sibling wrappers

**Severity:** Informational
**Location:** `scripts/build-loop.sh:1057`
**Move:** 2 (naming)
**Confidence:** High

Precedent: `<scope>_git` used in `scripts/build-loop.sh:1450` (`union_git`), `:1454` (`gate_git`), `scripts/lib/landings.sh:22` (`gate_git`)

This is internal and consumers never see it. A reader looking for the filter-pinned wrapper next to `gate_git` would try `filter_git` or `wt_git`. Renaming it this late costs churn in eight call sites and comments for no consumer gain.

**Recommendation:** Leave it. If the code is touched again, consider renaming it to `pinned_git` or a similar `<scope>_git` name.

## What Looks Good

- **Pass-2 findings closed.** Final-pass finding 1 (the --merge W header missing the fgit causes; submodule listing unnamed) is fixed at `:614-618` and `:714-716`. Finding 2 (the racily-clean case) is fixed: the header says "it must hash again (its timestamps changed, or it was just written)" (`:412-414`), and the FNOTE text matches word for word in both bats files. Finding 3 is fixed (`:2338-2343`: the `pre`/`post` wrapper is dropped when `FGIT_WHY` is set, so a gate-side reason no longer prints as "git refused (...)").
- **Refusal lines keep their shape.** checkout_gate and land keep their established fallback texts through `${FGIT_WHY:-...}`, so existing tests and consumers that match "git status failed or warned in ..." see no change when fgit's own reads succeed.
- **The note is appended consistently.** `$FGIT_NOTE` is appended only to the "differs" and "tracked edits" verdicts, the two that a raw read can cause, and it is reset on every fgit call. The one reader outside fgit (`edits`, `:2031`) runs only after land's successful fgit (`:2114-2116`), so the note cannot be stale.
- **No breaking change to the surface.** No flag, mode, line prefix or exit code changed. The new refusals use the existing `refuse B: WHY` / `kept B P: WHY` grammar and exit 2, and every new cause is tested by its full first line.
- **Tests.** The renamed honest-setup test keeps its brief-citation suffix convention "(briefs ..., ...)", and the new tests follow the file's `sm`/`cook`/`coref`/`mrg` helpers.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `--merge` header omits the stray-variable refusal it prints; the kept header names it where it is unreachable | Minor | `scripts/build-loop.sh:614-618,714-717` | High |
| 2 | fgit's stray-variable WHY departs from the established phrase and says "could not be read" | Minor | `scripts/build-loop.sh:1062` | High |
| 3 | `--start`/`--prompt` replace every fgit refusal with wt_base's generic text; research doc :49 implies a named refusal | Minor | `scripts/build-loop.sh:2299-2301`; research `:49` | Medium |
| 4 | FGIT_WHY names its directory by raw path (".", absolute W, unfiltered submodule path) | Informational | `scripts/build-loop.sh:1062-1073` | Medium |
| 5 | `fgit` reverses the `<scope>_git` wrapper naming | Informational | `scripts/build-loop.sh:1057` | High |

## Overall Assessment

The branch follows the script's conventions. fgit's globals, its fragment note, the kept-line variant and the test helpers all match existing patterns. No flag, line prefix or exit code changed, and the pass-2 API findings are fixed. All that remains is text drift around the one new cause bb7bf9da added, the stray-variable refusal: it is documented in the wrong mode (F1), worded differently from its two siblings (F2), and replaced by generic text in `--start`/`--prompt` (F3). Each can be fixed in place with one or two lines, and none changes what a correct caller sees. The orchestrator never sets these variables (Stage 1: GIT_DIR is set only inside GATE_ENV and never exported), so consumers are barely affected. F1 and F2 are cheap enough to fix before landing. F3 can be accepted as a residual next to C12 if the research doc says so.

## Goal-Alignment Note

**Success criterion (verbatim):** "an API-consistency review saved at /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers/docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-pass3.md, structured per the api-consistency-reviewer skill, first line `Commit: bb7bf9da`."

**Answered:** The full-branch public surface (usage header, refusal/kept/verdict lines, WHY globals, return codes) was reviewed against the established conventions. The pass-2 API findings were checked as fixed. Five new findings: three Minor, two Informational, none Breaking or Inconsistent. The pass is not fully clean, because three Minor text-drift items remain.

**Out of scope:** The research doc's stale "6 of 7" count (`:11`; 8 of 9 at bb7bf9da) and the stray_vars comment naming only two callers (`:1020-1023`) are Stage 1 fact-check items and not repeated here. Filter-execution safety and hostile filters belong to the security review and the S1 out-of-scope rule. A7 (commit 80cadb08's body) is immutable history.

**Escalate:** None. Every finding is author-fixable in place, or can be accepted as a residual.

**Decisions for the author:** Fix F1 and F2 before landing (one header line, one message string and one test glob), or accept them as Minor. For F3, either switch wt_base to the "to a file" pattern (which also closes C12) or add one line to the research doc.
