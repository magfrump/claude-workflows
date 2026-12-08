Commit: 80cadb08

# API Consistency Review — fix/gate-pin-filter-drivers (pass 1)

**Scope:** `git diff d76eb925..80cadb08` in `/workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers` (scripts/build-loop.sh, four bats files, the research doc)
**Date:** 2026-12-03
**Based on:** code-fact-check summary `review1/fc-summary.md` (Claims 1, 9b, 10, 11, 16, 18, 23b)

## Baseline Conventions

The consumer-facing surface is the lines `scripts/build-loop.sh` prints and its exit codes. The orchestrator and the bats suites read them as exact strings.

- **Line shapes.** `refuse BRIEF: WHY`, `kept BRANCH DIR: WHY`, `refuse state WHAT: WHY`, `refuse worktree-base: WHY`. WHY is a lower-case clause with no trailing period. The usage header (lines 1-790) lists every cause each mode can refuse for, in prose. Examples: `--check`'s self-merge checkout refusal at lines 397-408, `--merge`'s W refusals at lines 597-612, `--free-worktrees`' kept causes at lines 697-707.
- **Result globals.** Each check function sets `X_WHY` (CHECKOUT_WHY, MERGE_WHY, WT_BASE_WHY, LIST_WHY, PATHS_WHY, STEAL_WHY). It is declared `X_WHY=""` just above the function and reset on entry, and the caller prints it after a fixed prefix. Before this branch there was no `*_NOTE` global in `scripts/build-loop.sh` or `scripts/lib/*.sh`.
- **How a refusal names a place.** It names the place by its role: "in the checkout" (checkout_gate), `$in` = "the worktree with the default branch checked out" (land), `$b` (wt_base). Paths taken from a tree go through `showpath`.
- **Read-failure wording.** "X could not be read/listed", with an optional "(git config exit $rc)". The precedent is `state_gate` at line 987: `refuse state $f: it could not be read (git config exit $rc)`.
- **Way-forward suffixes.** The WHY ends with "; <what to do>". Examples: WT_BASE_WHY "...; make it ignore the directory's contents, as a .gitignore of * does" (line 2272), and dispatch's "its branch feat/x exists; --prompt re-dispatches it". free_one already appends gate text inside git's parenthesised error ("; its lock could not be put back", line 2310).
- **Git wrappers.** `gate_git ARGS...` and `union_git ARGS...` (lines 1421-1431) take git arguments only and return 3 for their own failure. `sgit` (`scripts/approval-reask-scan.sh:181`) is a letter-prefixed wrapper in another script.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `fgit DIR GITARG...` | internal helper | `gate_git ARGS...`, `union_git ARGS...`, `sgit` | `scripts/build-loop.sh:1421-1431`, `scripts/approval-reask-scan.sh:181` | Mixed. The letter prefix matches `sgit`; the `<role>_git` family in this file uses a suffix. The leading DIR argument is new to the family (Finding 6). |
| `FGIT_WHY` | result global | `CHECKOUT_WHY`, `MERGE_WHY`, `WT_BASE_WHY` | `scripts/build-loop.sh:1679,1978,2252` | Consistent: `<FUNC>_WHY`, declared before the function and reset on entry |
| `FGIT_NOTE` | result global | none of its kind: every result global is `*_WHY`, `*_BAD` or data | none — searched `scripts/build-loop.sh`, `scripts/lib/*.sh` for `[A-Z_]+_(NOTE\|MSG\|HINT)` | New category (Finding 5) |
| "the filter drivers configured in DIR could not be read (git config exit N)" | refusal text | `it could not be read (git config exit $rc)`, "the worktrees could not be listed" | `scripts/build-loop.sh:987,2041` | The wording is consistent. The place it names is not (Finding 2). |
| "the submodules in DIR could not be listed" | refusal text | "the worktrees could not be listed" | `scripts/build-loop.sh:2041` | The wording is consistent. The place it names is not (Finding 2). |
| FGIT_NOTE text "; the gate reads tracked files without ... refreshes the index" | refusal suffix | "; make it ignore the directory's contents ...", "; its lock could not be put back" | `scripts/build-loop.sh:2272,2310` | The "; " suffix shape is consistent. Its content and where it fires are covered in Finding 3. |
| `lfs_filter`, `FNOTE` (tests) | test helper / constant | `honest`, `cook`, `refused`, `shim` | `test/scripts/build-loop-check.bats`, `test/scripts/build-loop-merge.bats` | Consistent (FNOTE is defined in two files; see What Looks Good) |

## Findings

#### 1. The usage header and checkout_gate's comment do not list the new refusal causes, and still say filters are "allowed" without the stat caveat

**Severity:** Minor
**Location:** `scripts/build-loop.sh:403-408`, `scripts/build-loop.sh:697-704`, `scripts/build-loop.sh:1672-1676`
**Move:** 3 (consumer contract, documentation drift)
**Confidence:** High
**Legibility-target:** orchestrator and owner, who read the header as the contract

Evidence (header, `--check` self-merge refusal; excerpt ends inside the header block):
```
#                 GIT_COMMON_DIR set; a change git status shows (an
#                 unmerged path among them; untracked files aside), or git
#                 status failing or warning. Untracked and ignored files, a
#                 sparse or case-insensitive checkout, line-ending and other
```
Evidence (checkout_gate comment; excerpt ends inside the comment):
```
# shows (an unmerged path among them). Untracked and ignored files, a sparse
# or case-insensitive checkout, checkout conversions (autocrlf, filters) and
# nested repositories are allowed: the walk reads main's blob for every path
```
Evidence (header, kept causes; excerpt ends inside the header block):
```
#                 inside DIR, DIR missing or a symbolic link, or git refused (a
#                 change or an untracked file, say). A lock it took
```

The header enumerates every refusal cause for each mode. That is the file's strongest convention: `--merge`'s list at lines 597-612 even names "or git status fails or warns there". This branch adds two causes, an unreadable filter config and an unlistable submodule set. They now reach `--check`'s self-merge refusal, `--merge`'s W refusal and `--free-worktrees`' kept line, and none of the three header entries names them. The branch also changes what "a change git status shows" means. The gate's status now runs with filters pinned off. In an lfs or nbstripout repository, a filtered file whose stat changed (or that is racily clean) is reported as modified, even though the owner's own `git status` reports it clean. Before this branch the same setup passed: the old test asserted that the clean filter ran and that `honest` passed. The header and line 1675 still say filters "are allowed" with no qualifier. Each new message names its own cause, and the change fails closed, so a consumer cannot misparse anything. But a reader checking a refusal against the header will not find it there.

**Recommendation:** Add the two read failures to the three header lists. Qualify "checkout conversions (filters) are allowed" with "read raw: a filtered file whose index entry is stale reads as modified (the refusal says so)". The same sentence belongs in checkout_gate's comment.

#### 2. FGIT_WHY names the place by path where its sibling refusals name it by role

**Severity:** Minor
**Location:** `scripts/build-loop.sh:1040`, `scripts/build-loop.sh:1044`, consumed at `:1689` and `:2085`
**Move:** 4 (error consistency)
**Confidence:** High
**Legibility-target:** owner reading a refusal line

Precedent: refusals name the place by role, "in the checkout" (`scripts/build-loop.sh:1689`) and `$in` = "the worktree with the default branch checked out" (`scripts/build-loop.sh:2034,2085`)

Evidence:
```
    [[ "$rc" -le 1 ]] || { FGIT_WHY="the filter drivers configured in $d could not be read (git config exit $rc)"; return 125; }
```
```
    git -C "$d" ls-files -z --stage > "$GATE_TMP/fs" 2>/dev/null || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
```
```
    || { CHECKOUT_WHY="${FGIT_WHY:-git status failed or warned in the checkout}"; return 1; }
```

When the read fails, FGIT_WHY replaces the role-named fallback with a path-named one. Under `--check`, `$d` is `.`, so the full line becomes "refuse B: a self-merge brief needs --check run from a clean checkout of the default branch's commit; the filter drivers configured in . could not be read (git config exit 3)". The test at `test/scripts/build-loop-check.bats:1030` asserts exactly that. Under `--merge`, `$d` is W's absolute path, whereas every other W refusal says "$in". For a submodule, `$d` is "./sub/...", which is informative. Only the top level is affected. The `(git config exit N)` part matches `state_gate`'s line 987.

**Recommendation:** Let the caller supply the top-level place name, for example `fgit` printing "the checkout" or `$in` for its first directory and `$d` only for submodules. Alternatively, have callers prefix the text, as in "git status could not run in the checkout: $FGIT_WHY". Then update the check test's two expected strings.

#### 3. FGIT_NOTE covers only "timestamps changed" and is attached whenever any driver exists, not only when a filtered path caused the refusal

**Severity:** Minor
**Location:** `scripts/build-loop.sh:1055`, consumed at `:1690`, `:2001`, `:2309`
**Move:** 4 (error consistency); fact-check Claim 16
**Confidence:** Medium
**Legibility-target:** owner acting on the way forward

Evidence:
```
  [[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE="; the gate reads tracked files without the repository's filter drivers, so a filtered file whose timestamps changed can read as modified until git status there refreshes the index"
```
```
  why="${FGIT_WHY:-$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE}"
```

The fact-check (Claim 16) found that a racily clean file is also read raw and shows as modified with unchanged timestamps, and the research doc says so too (line 47). The note covers only "whose timestamps changed", so an owner who sees no timestamp change may discount it. The note is set whenever any driver is configured. It therefore also lands on refusals no filter caused: free_one's "contains modified or untracked files" for an untracked file, and edits' list of unfiltered paths. Existing way-forward suffixes such as WT_BASE_WHY's "; make it ignore ..." are attached only to the cause they cure. The note's "can" keeps it from being false, so this is wording and scope, not a contract break.

**Recommendation:** Say "a filtered file whose index entry is stale (timestamps changed, or written in the same second as the index)". Optionally attach the note only when a refused path matches a filter attribute (`git check-attr filter`). At minimum, keep it off free_one's untracked-file case.

#### 4. The header comment overstates "the content the owner's own git would" and "git lfs install"

**Severity:** Minor
**Location:** `scripts/build-loop.sh:976-978`, `scripts/build-loop.sh:1019`
**Move:** 3 (documentation drift); fact-check Claims 9b, 11, 23b
**Confidence:** High (relies on the fact-check)
**Legibility-target:** maintainer

Evidence:
```
# --start's worktree add. Each writes the content the owner's own git would
# (an empty smudge would leave git-lfs pointer files where the owner expects
# content), and the ff rewrites every path the restore wrote, so a pin there
```
```
# .git/config, or that git lfs install or nbstripout --install wrote there,
```

The fact-check found that when `filter.lfs.*` sits in global config (plain `git lfs install`), git_harden's `GIT_CONFIG_GLOBAL=/dev/null` hides it from the gate. The gate's fast-forward and worktree add then write pointer files where the owner's git would write content. So "each writes the content the owner's own git would" holds only for repository-local filter config. The same overstatement appears in commit 80cadb08's message (Claim 23b). Line 1019 should say `git lfs install --local`, which is what writes `.git/config`. This changes no behaviour, but the comment states the contract that the branch's design rests on.

**Recommendation:** Scope both sentences to repository-local filter config. Name the global-config case as a residual in the comment and in the research doc.

#### 5. FGIT_NOTE introduces a new kind of result global, a "; "-prefixed suffix

**Severity:** Informational (downgraded from Minor: no precedent)
**Location:** `scripts/build-loop.sh:1031`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** maintainer

No existing precedent in `scripts/build-loop.sh` and `scripts/lib/*.sh` (grep for `[A-Z_]+_(NOTE|MSG|HINT)` globals)

Evidence:
```
FGIT_WHY=""; FGIT_NOTE=""
```

Every other result global is a complete clause the caller prints (`*_WHY`) or data (`*_BAD`, `LIST`, `PATHS`). FGIT_NOTE is a fragment that must be concatenated, and its value already includes the leading "; ". Callers splice it into three different strings at three positions: after "(git status)", after a path list, and inside git's parenthesised error. It works, and it is reset on every fgit entry. This review records the new convention so that a second `*_NOTE` follows the same shape on purpose: it always starts with "; " and is empty when it does not apply.

**Recommendation:** Keep it, and state the shape ("empty, or '; ' plus a clause") in the fgit comment so a future `X_NOTE` copies it.

#### 6. fgit's signature repeats the directory, and its failure code differs from the wrapper family's

**Severity:** Informational
**Location:** `scripts/build-loop.sh:1017`, call sites `:1688`, `:2084`, `:2269`, `:2308`
**Move:** 2 (naming and signature against the nearest wrappers)
**Confidence:** Medium
**Legibility-target:** maintainer

Precedent: `gate_git ARGS...` / `union_git ARGS...` take git arguments only and return 3 for their own failure, in `scripts/build-loop.sh:1421-1431`

Evidence:
```
    fgit "$w" -C "$w" status --porcelain=v1 -z --untracked-files=no > "$GATE_TMP/wstatus" 2>"$GATE_TMP/err" && [[ ! -s "$GATE_TMP/err" ]] \
```
```
  if fgit "$p" -c status.showUntrackedFiles=normal worktree remove -- "$p" 2>"$GATE_TMP/err"; then echo "freed $b $p"; return 0; fi
```

DIR decides whose filter names are pinned. The git call's own `-C` or path decides which repository runs. Each call site passes both, and nothing checks that they agree. A future caller that passes `fgit . -C "$x" status` would pin the wrong repository's names and would let x's filters run. Its own failure returns 125 where gate_git uses 3. No caller tests the value today; wt_base maps any non-zero exit to 128. The letter prefix has a sibling in `sgit` (`scripts/approval-reask-scan.sh:181`), so the name itself is defensible.

**Recommendation:** Optional. Say in fgit's comment that DIR must be the work tree the git call reads, or derive `-C DIR` inside fgit for the status calls. If a code is kept, make it 3 or document 125.

#### 7. wt_base gets the pin but not the refusal texts: FGIT_WHY and FGIT_NOTE are lost in `$(...)`

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2269-2272`
**Move:** 7 (asymmetry across the four call sites)
**Confidence:** Medium
**Legibility-target:** owner reading a `refuse worktree-base` or `--start` refusal

Evidence:
```
    out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
    [[ "$rc" -ne 0 ]] || GIT_LITERAL_PATHSPECS=0 git -C "$MAINWT" check-ignore -q -- "$WT_BASE_NAME/wt-x" 2>/dev/null || rc=$?
    if [[ "$rc" -gt 1 ]]; then WT_BASE_WHY="git could not say whether it ignores $b (git status or check-ignore failed)"
    elif [[ "$rc" -eq 1 || -n "$out" ]]; then WT_BASE_WHY="git does not ignore everything in $b in the main worktree (its .gitignore, or a negation in another one); make it ignore the directory's contents, as a .gitignore of * does"
```

The research doc (line 42) states that a failed read here surfaces as the existing "git status or check-ignore failed" text, so that half is deliberate and documented. The undocumented half is a tracked, filtered file under `.worktrees` whose stat is stale. The pinned status lists it, and the refusal says ".gitignore ... make it ignore the directory's contents", which is wrong advice for that cause, and the note never appears. This is rare: a tracked lfs file inside the worktree base.

**Recommendation:** None required. If it is touched, note the case in the residuals.

## What Looks Good

- **Backward-compatible fallbacks.** `${FGIT_WHY:-<old text>}` keeps "git status failed or warned in the checkout" and "git status failed or warned in $in" exactly as before whenever fgit's own read succeeds. Existing consumers of those strings see no change.
- **FGIT_WHY follows the `X_WHY` pattern**: declared beside the function, reset on entry, and read by the caller right after the call. No stale value can leak between calls in the same shell.
- **"(git config exit N)"** reuses state_gate's wording (line 987) verbatim.
- **The note is unambiguous to parse.** In edits it follows a `showpath` list, and `showpath` passes only NAMECHARS, so "; " cannot occur inside a path and a consumer can still split the path list. In free_one it follows the existing "; its lock could not be put back" pattern, and the order (note, then lock clause) keeps the test at `build-loop-free.bats:222` valid.
- **No line shape, prefix or exit code changes.** Every new text rides inside an existing `refuse ...: WHY` or `kept ...: WHY`.
- **Tests assert the full consumer strings.** That covers the merge refusal with FNOTE, both fgit read-failure texts (via a shim that fails exactly one read), and freed/ok lines under lfs-shaped config. FNOTE is defined twice (check.bats:977, merge.bats:33). If the text changes, both must change, but the duplication follows the suites' existing per-file constants.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The header and checkout_gate's comment omit the new refusal causes and the filtered-file stat caveat | Minor | `scripts/build-loop.sh:403-408,697-704,1672-1676` | High |
| 2 | FGIT_WHY names the place by path ("." / W's absolute path) where its siblings name it by role | Minor | `scripts/build-loop.sh:1040,1044` | High |
| 3 | FGIT_NOTE omits the racily-clean case and is attached to refusals no filter caused | Minor | `scripts/build-loop.sh:1055,2309` | Medium |
| 4 | The comment overstates "the content the owner's own git would" (global lfs config) and "git lfs install" | Minor | `scripts/build-loop.sh:976-978,1019` | High |
| 5 | FGIT_NOTE is a new result-global kind (a "; " suffix) | Informational | `scripts/build-loop.sh:1031` | Medium |
| 6 | fgit's DIR is repeated in the git args with no check that they agree; the 125 return code differs from gate_git's 3 | Informational | `scripts/build-loop.sh:1017,2084,2308` | Medium |
| 7 | wt_base loses FGIT_WHY and FGIT_NOTE inside `$(...)`; a stale filtered file there gets the .gitignore advice | Informational | `scripts/build-loop.sh:2269-2272` | Medium |

## Overall Assessment

The change is consistent with the script's refusal conventions where it counts for consumers. The line shapes, prefixes and exit codes are unchanged, the old status-failure texts survive through the `${FGIT_WHY:-...}` fallback, FGIT_WHY follows the `X_WHY` pattern, and the new texts reuse existing wording. Nothing breaks the orchestrator or the existing tests. The gaps are documentation and wording, all fixable in place.

- The usage header is the file's own contract. It does not list the two new refusal causes, and it no longer fully describes how a filtered file is judged (Finding 1).
- The top-level read-failure text says "in ." where its siblings say "in the checkout" (Finding 2).
- The way-forward note is narrower in cause and broader in where it fires than its wording suggests (Finding 3).
- Two comments overstate the write-side guarantee (Finding 4).

None of these needs a redesign.

## Goal-Alignment Note
- Success criterion (restated verbatim): an API-consistency review saved at /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers/docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-pass1.md, structured per the api-consistency-reviewer skill, first line `Commit: 80cadb08`.
- Answered: The changed refusal texts (CHECKOUT_WHY, land's two MERGE_WHYs, free_one's kept line, the two new fgit texts) were checked against the script's refusal wording, its X_WHY globals, its git-wrapper naming and the usage header's documented outputs. Seven findings: four Minor, three Informational, none Breaking or Inconsistent.
- Out of scope: Whether pinning only the read calls is the right design (option B vs A); security exploitability of the residual write-side filters; performance of fgit's per-call config and ls-files reads; re-running the bats suites. The fact-check's test-count error (Claim 1) is in the research doc, not the API surface.
- Escalate: None. All findings are fixable on the branch without an owner decision.
