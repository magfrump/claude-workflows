Commit: 3fa1b1bf

# Security Review — fix/health-check-missing-tools (final confirming pass)

**Scope:** full diff `main...HEAD` (HEAD 3fa1b1bf), docs/reviews/ excluded; `scripts/health-check.sh` checks 1–6 and 8a, `take_lock` and `main` read whole
**Date:** 2026-12-23
**Based on:** Stage 1 merged fact-check summary (k=3) in shared2.md

**Result:** no regression and no new false pass found. There is one Medium, which is on main too and which the branch does not worsen, and two Informational.

### Trust Boundary Map

```
B1: [tool presence on PATH]            → [command -v bats / shellcheck]              → [FAIL / "All checks passed."]
B2: [working tree, changed by others]  → [find status + -e test, 3 tries] (moved)    → [list of files to lint]
B3: [fixtures, hooks, instruction .md] → [zero-count tests in checks 2, 4, 8] (new)  → [FAIL]
B4: [listed file]                      → [shellcheck exit status in a file]          → [per-file verdict]
```

| Source | Mutability | Trust per sink class |
|---|---|---|
| S1: PATH tools | deploy-time | Trusted for exec; NOT trusted for availability (a tool may be missing; H2 applies) |
| S2: file names and directory modes in the tree | runtime-mutable (concurrent sessions) | Untrusted for list completeness; as shell or argv text they pass as single quoted elements |
| S3: `HEALTH_CHECK_*` environment | run-time, operator-set | Trusted (documented seams, unchanged) |

The gate now trusts a listing only when both `find` calls exit 0 and every listed path still exists. It no longer assumes that silence means the walk was complete. It still assumes that a file does not change its name between being missed by one `find` and being looked for by the next (Finding 1).

### Findings

#### 1. A file renamed during the walk can be missing from the list, and check 6 still passes

**Severity:** Medium (set by the skill's floor rule: a named mechanism, and concurrency between sessions is in scope; the unlikelihood is in Confidence). I would not block the merge on it.
**Location:** `scripts/health-check.sh:483-488`, `529-542`
**Boundary:** B2
**Move:** 4 (time of check to time of use), 11
**Confidence:** High that the mechanism exists (reproduced); Low that it happens in practice
**Same on main:** Yes, identical result
**Legibility-target:** the author, and a later reader who relies on the comment at 529-532

**Evidence (verbatim):**
```
    find "$REPO_ROOT" "$@" -type f \( -name '*.sh' -o -name '*.bash' \) -print0 || rc=1
    find "$REPO_ROOT" "$@" -type f -name '*.bats' -print0 || rc=1
```
```
    # is gone. So a listing counts only when find reported no error and every
    # listed file is still there; otherwise wait a moment and list again.
```

I used a `find` wrapper that renames `sub/b.bats` to `sub/b.sh` just before the second call. Both main and the branch print only `✓ a.sh` and `FAIL=0`; `sub/b.sh` is never named. Both `find` calls exit 0 and every listed path exists, so the new acceptance rule has nothing to detect. The fact-check also reports a second form, a move into a directory already read; I did not re-run it. The trigger needs another session to rename a shell file in the same checkout, outside the pruned directories, during the walk. The result is one file unlinted in that run.

**Recommendation:** For this merge, one comment line stating the limit is enough, for example "a file renamed during the walk may be missed". If you want to narrow it, one `find` over all three suffixes, split into `.sh`/`.bash` and then `.bats` in bash, keeps the set and order and removes the window between the two calls. The move into an already-read directory would remain.

#### 2. Checks 1 and 4 skip an unreadable directory without a word; check 6 is the backstop in a full run

**Severity:** Informational. No full run was found to pass because of it.
**Location:** `scripts/health-check.sh:331-332`, `346-347`, `373` (check 1: `107-109`)
**Boundary:** B3
**Move:** 3, 11
**Confidence:** High for check 4 (executed); Medium for check 1 (read only)
**Same on main:** Yes for the skip. On main check 6 did not fail either, so this branch adds the backstop.
**Legibility-target:** the author

**Evidence (verbatim):**
```
    [[ $count -gt 0 ]] || fail "No fixtures found under test/skills/, so none were checked"
```

The zero-count test covers "none at all", not "some skipped". With one readable skill and one mode-000 sibling, check 4 printed `✓ s: all fixtures have verdicts and vice versa` and `FAIL=0`. A `fixtures/` directory of mode 300 holding an unlisted extra fixture also passed. In a full run, check 6 walks the same tree and fails on a directory it cannot read (shown with a mode-100 directory). The research doc already lists the gap.

**Recommendation:** None for this branch.

#### 3. The failure text misdescribes a `find` that is broken or fails silently

**Severity:** Informational. The gate closes correctly; only the advice is off.
**Location:** `scripts/health-check.sh:543-546`
**Boundary:** B2
**Move:** 3
**Confidence:** High
**Same on main:** No. On main a silent failure of the second `find` passed (`FAIL=0`), so the branch is strictly better.
**Legibility-target:** whoever reads the failed run

**Evidence (verbatim):**
```
        fail "could not list every shell file in three tries, so some were not linted — make the paths below readable or remove them (if they are gone by now, just rerun):"
        sort -u "$out/errors"
```

With a `find` that exits 1 and prints nothing, the message promises "the paths below" and nothing follows. This matches the fact-check's third item.

**Recommendation:** Optional: when `$out/errors` is empty, print "find failed without a message".

### Bypass candidates tried

| Candidate | main | branch |
|---|---|---|
| Neither bats nor shellcheck on PATH, through `main()` with the other checks stubbed | not run | exit 1, "Some checks failed.", both named |
| Directory of mode 100 (search only) | `FAIL=0` | `FAIL=1`, named |
| Directory of mode 400 holding a file | `FAIL=1` | `FAIL=1`, named |
| Directory of mode 400 holding a file and a subdirectory | `FAIL=1` | `FAIL=1`, both paths named |
| Unreadable file | `FAIL=1` | `FAIL=1` |
| Only the second `find` fails, silently | `FAIL=0` | `FAIL=1` |
| Both `find` calls exit 1; are killed; or write to a full disk | `FAIL=1` | `FAIL=1` |
| Repo root reached through a symlink | `FAIL=1` | `FAIL=1` (nothing listed) |
| Unreadable AGENTS.md, check 2 | not run | `FAIL=1` |
| Empty `fixtures/` and empty verdicts file, check 4 | not run | aborts with exit 1 and no message (closed) |
| Rename between the two `find` calls | `FAIL=0` | `FAIL=0` (Finding 1) |

**False failures tried:**
- Both real trees pass check 6 with a stub linter (/workspace and this worktree).
- A dangling `x.sh` symlink and a newline in a file name both pass.
- A locked directory under `.worktrees/`, and a directory deleted during the walk, do not fail the check (the branch's own cases).
- One false failure exists but is exotic. If the repo's own path contains `[…]`, `-path` reads it as a pattern, the prunes stop matching, and a locked directory under `.worktrees/` then fails the gate. Main has the same pattern mismatch (it enters those directories and lints them) but did not fail. It closes loudly and names the path, so no action.

## Untested bypass candidates

- `SHELLCHECK_OPTS` exported in the caller's environment could silence findings. This is the lint step, which the diff leaves unchanged, so I did not run it.
- A move into a directory already read: taken from the fact-check, not re-run.
- Sustained churn, where something vanishes on all three tries: by reading, this fails closed. I did not measure how often it would happen.

### Endorsement Claims

- **Claim:** With neither tool on PATH and `HEALTH_CHECK_SKIP_BATS` unset, the script's `main` exits 1 and names both the unrun suites and the unlinted files.
  **Location:** `scripts/health-check.sh:418-421`, `493-496`
  **Evidence:** executed
  **Verified:** ran `main` with a PATH holding only `dirname`, the other twelve checks stubbed and the lock marked held; exit 1.
  **Not verified:** the same run through `take_lock`'s `flock` child.
  **route: code-fact-check**

- **Claim:** When either `find` call exits non-zero on all three tries, check 6 sets `FAIL=1`, including when `find` prints nothing and the other call succeeds.
  **Location:** `scripts/health-check.sh:483-488`, `533-546`
  **Evidence:** executed
  **Verified:** the mode-100 directory and the four failing `find` stubs in the table above.
  **Not verified:** a `find` that skips an entry and still exits 0.
  **route: code-fact-check**

- **Claim:** On the current trees, check 6 passes the same files in the same order as main's version.
  **Location:** `scripts/health-check.sh:518-542`
  **Evidence:** executed
  **Verified:** both versions with a stub linter; the pass lines have equal md5 sums, 438 lines in /workspace and 402 in the worktree.
  **Not verified:** a repo path containing pattern characters combined with files in the pruned directories.
  **route: code-fact-check**

- **Claim:** The stricter checks 2, 4 and 8 pass on this repo as it stands.
  **Location:** `scripts/health-check.sh:256-259`, `373`, `650-654`
  **Evidence:** executed
  **Verified:** each called alone against the worktree; `FAIL=0` for all three.
  **Not verified:** a full health-check run (not allowed in this pass).
  **route: code-fact-check**

- **Claim:** The branch's five new test cases pass, and both changed shell files lint clean with the real shellcheck under the gate's own flags.
  **Location:** `test/scripts/health-check.bats`
  **Evidence:** executed
  **Verified:** ran a copy without `setup_file` and `setup`. Every fixture-based case passed (9–45, all five new ones included). The cases that read the cached full run failed because I had removed that cache; this says nothing about the branch.
  **Not verified:** those cached-output cases, which need the full run.
  **route: code-fact-check**

### Primitive sweep

Primitive: process execution over tree-derived names

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `health-check.sh:485`, `486` (`find`) | S2 root path | quoted argv, absolute path | cleared; pattern-character note above |
| `health-check.sh:571` (`shellcheck`) | S2 file names | quoted array element, starts with `$REPO_ROOT` | cleared; unchanged by the diff |
| `health-check.sh:340`, `352`, `552`, `587` (`rm -rf "$out"` at the last two; `grep` on fixture names at 352) | `mktemp -d` result / S2 | `$out` set only after `mktemp` succeeds; `grep -qF` with a quoted pattern | cleared |

The diff adds no `eval`, `sh -c` or `shell: true` to the script. The new tests pass values as `"$1"` and `"$2"` to a static body.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | File renamed during the walk goes unlisted and the check passes (same on main) | Medium | B2 | `health-check.sh:483-488`, `529-542` | mechanism High, occurrence Low |
| 2 | Checks 1 and 4 skip unreadable directories silently; check 6 backstops | Informational | B3 | `health-check.sh:331-373` | High / Medium |
| 3 | Failure text does not fit a broken or silent `find` | Informational | B2 | `health-check.sh:543-546` | High |

### Overall Assessment

The change does what it claims for missing tools and failed listings, and each failure path I ran closes and says so. It turns three silent passes on main into failures: a missing tool, an unreadable directory, and a second `find` that fails. I found no input that passed on main without a problem and now fails, apart from the bracketed-path case. The one remaining way to pass with a file unlinted is the rename race, which main also has; documenting it is proportionate under S1. No findings block the merge within the code paths read; the routed claims await execution verdicts from the fact-check.

### Goal-Alignment Note

- **Success criterion:** a critique in the security-reviewer skill's structure, returned in the final message.
- **Answered:** yes. *Can it still pass without checking what it says?* Only through the rename race (Finding 1, also on main), plus the documented `HEALTH_CHECK_SKIP_BATS=1`, which warns. *Can it now fail when nothing is wrong?* Not on either real tree; only with a bracketed repo path plus a locked skipped directory, or churn on all three tries.
- **Out of scope:** `flock` missing and the unbounded lock wait (deferred earlier), check 11's silent stop, `run-tests.sh` ignoring its `find` status, docs/reviews/.
- **Escalate:** one choice, not blocking: document the rename window in the comment, or narrow it with a single `find`. I recommend documenting it.

Probe files are removed, no process is left running, and the worktree's `git status` is clean.
