Commit: 4ad9bf7c

# Security Review: feat/test-run-resume (confirming pass after the third fix round)

**Scope:** branch diff `git diff main...HEAD` at 4ad9bf7c (scripts/run-tests.sh, scripts/lib/run-log.sh, scripts/test-run-report.sh, test/scripts/run-tests.bats, test/skills/eval-helpers-gating.bats, guides/test-hermeticity.md, docs/working/questions.md, docs/working/questions-archive.md). docs/reviews/ is context only. Focus: what fe6e2ec7 added (`run_log_verdict`, `run_log_field`, `run_log_files`).
**Date:** 2026-12-08
**Based on:** prior pass `docs/reviews/security-review-2026-12-08-test-run-resume-final.md` (d6fb1187) and rubric `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md` (context only); threat model `main:docs/constraints.md` S1/H1 as pasted in the review brief.

**User goal:** Get a comprehensive code review of branch feat/test-run-resume before merging it to main.

> ⚠️ **No code fact-check report provided.** Claims about security properties in comments and
> documentation have not been independently verified. For full verification, run the
> `code-fact-check` skill first or use the code-review orchestrator.

## Trust Boundary Map

```
B1: [.bats/last-run file list]                      → [--resume: -e, then test_file_path (realpath -e, under test/), run-tests.sh:344-358] → [bats exec, run-tests.sh:546]
B2: [newest run log + prev-log named in last-run]   → [lock held; run_log_folded → mktemp in .bats/ → chmod --reference → mv, run-tests.sh:311-318] → [log bats' --filter-status reads]
B3: [.bats/last-run expected= + results count]      → [run_log_verdict (run-log.sh:71-77): ^[0-9]+$ then -ne, grep unresolved] → [--failed / --resume gate decision, report "Next:" line] (moved: one shared rule since fe6e2ec7)
B4: [.bats/last-run text]                           → [run_log_field: key interpolated into a sed script, run-log.sh:64] → [expected / prev_log values] (new)
B5: [.bats/last-run + run logs, read unlocked]      → [test-run-report.sh: run_log_results, counts, assoc arrays] → [operator terminal]
B6: [argv: --resume/--failed/category/FILE]         → [mutual-exclusion checks, run-tests.sh:192-207] → [mode selection]
```

Input sources:

```
S1: argv to run-tests.sh / test-run-report.sh    — request-time    — trusted (same-uid operator/loop); validated for shape
S2: .bats/last-run (expected=, prev-log=, files)  — runtime-mutable — UNTRUSTED toward exec (bats file args), arithmetic
                                                    ([[ -ne ]], $(( ))) and gate decisions; display-only in the report.
                                                    Written only by the runner; honest-slip reach: a copied checkout, a hand edit
S3: run-log contents (bats-written lines)         — runtime-mutable — UNTRUSTED toward the fold output and the verdict
S4: run-log file names                            — runtime-mutable — path construction under RUN_LOG_DIR only
S5: test-file contents under test/                — code in checkout — same trust as the branch (H1 interim exception)
S6: REPO_ROOT / TEST_DIR (pwd -P of script dir)   — deploy-time     — trusted
S7: run_log_field's key argument ($2)             — code-constant   — trusted: only the literals `expected` and `prev-log` are passed (4 call sites)
```

What enters: fe6e2ec7 moved the completeness decision into one function, `run_log_verdict`, which both the runner's gates and the report call. It also put the `last-run` parsing into two helpers. The boundary did not widen. `run_log_field` interpolates its key into sed program text (B4), but every caller passes a code constant (S7). `expected` (S2) still reaches bash arithmetic only behind `^[0-9]+$`. That guard blocks injection but not octal parsing or overflow (Finding 1).

## Findings

#### F1: `run_log_verdict`'s digits-only guard admits a leading-zero or 20-digit `expected=`, and the verdict then fails open to "complete"

**Severity:** Informational
**Location:** `scripts/lib/run-log.sh:71-77`; `scripts/test-run-report.sh:85`; callers `scripts/run-tests.sh:322-340`
**Boundary:** B3
**Move:** #3 (error path), #11 (bypass of the numeric guard)
**Confidence:** High (executed)

`[[ ! "$2" =~ ^[0-9]+$ || "$n" -ne "$2" ]]` reads `08` or `09` as an invalid octal number. The `[[` errors with "value too great for base" and returns false, so the `if` falls through and the verdict is `complete` for any result count. A 20-digit value wraps (`18446744073709551618` equals 2). Executed in a scratch checkout: a run log with 2 of 3 results and `expected=08` made the report print "(ended)" and "Next: scripts/run-tests.sh --failed", and made `--resume` exit 0 with "recorded all 08 tests; nothing to resume". `--failed` also went ahead instead of refusing the partial log. In the same probe, `$((expected - recorded))` at `test-run-report.sh:85` printed a bash error and dropped the "without a result" clause. The `--failed` half is inherited from main (`main:scripts/run-tests.sh:267`, same guard). The `--resume` half is new in fe6e2ec7. Before it, `--resume` tested `=~ && -eq`, so the error made it go ahead and run the rest, which failed safe. Now it shares the fail-open branch. Reach: only the runner writes `expected=`, from `bats --count`, which never prints a leading zero. So this needs a hand edit of `.bats/last-run`, and no honest slip writes one. A wrong `expected=` value in general already misleads the gate (prior pass F3, out of scope under S1). The guard just fails to catch this one malformed shape, so it does not rise to Medium.

**Recommendation:** Tighten the guard to `^(0|[1-9][0-9]{0,17})$` in `run_log_verdict` and at `test-run-report.sh:85`. As an alternative, compare `$((10#$2))` after the regex. That makes the error path refuse (partial) instead of approve.

#### F2: `run_log_field` interpolates its key into a sed script (a latent GNU sed `e`-flag reach)

**Severity:** Informational
**Location:** `scripts/lib/run-log.sh:64`
**Boundary:** B4
**Move:** #2 (implicit sanitization assumption), #12 (primitive sweep)
**Confidence:** High (read-static plus executed probe)

`sed -n "s/^$2=//p" "$1"` builds program text from its argument. All four call sites pass the literal `expected` or `prev-log` (`run-tests.sh:300-301`, `test-run-report.sh:43-44`), and in BRE `-` outside brackets is literal, so today's behaviour is exact. Two probes ran against a test key. A `.` in the key matched any character (`a.b` also returned `axb`'s value). A `/` made sed reject the script. A key holding `/` could add GNU sed flags, and the `e` flag executes the pattern space, which here is S2 file text. Nothing passes such a key, and a future caller passing a variable is a code change reviewers would see. This is hardening, not a reachable flaw. The CLAUDE.md rule against interpolating values into a re-parsed string targets untrusted or operator-shaped text. A code constant is neither, so the rule is not breached.

**Recommendation:** Optional. Note "key: a literal" in the comment, or read the field with `awk -F= -v k="$2" '$1 == k { sub(/^[^=]*=/, ""); print }'`, which makes the key data.

#### F3: A hand-written `.bats/last-run` or planted run log still steers the fold and the verdict (out of scope)

**Severity:** Informational, out of scope (constraints S1)
**Location:** `scripts/run-tests.sh:300-340`, `scripts/lib/run-log.sh:24-77`
**Boundary:** B1, B2, B3
**Move:** #1 (runtime-mutable ⇒ compromise-reachable)
**Confidence:** High

This is the prior pass's F3, unchanged. Same-uid code that deliberately writes `prev-log=../..`, plants `passed` lines or sets a low `expected=` can make `--failed` or `--resume` accept a log they should refuse. That needs a deliberately hostile loop or planted files, so it is out of scope (constraints S1) and is not counted toward any HALT.

## Untested bypass candidates

Guardrails in scope that changed in fe6e2ec7: `run_log_verdict`'s numeric guard and unresolved rule (B3), and `run_log_field`'s match (B4). B1 and B2 did not change in code since d6fb1187 (only comments did), and their earlier dispositions were re-confirmed through the branch's tests. Every candidate was tested:

- `expected=` empty, `?`, ` 2`, two lines (`2\n2`), or `a[$(echo PWNED>&2)]`: **executed** under bash 5.2.15. Each returned `partial` and nothing ran. The bash `=~` anchors to the whole string, and `||` short-circuits before `-ne`.
- `expected=08` / `09`, and a 20-digit value: **executed**. The verdict was `complete` (fail-open), see F1. `02` parses as 2, the same as any wrong count.
- `status-filtered failed` lines unresolved at a full count: **executed**. The verdict was `complete`. That is right: bats writes `status-filtered failed` only for a test that did not fail before, so it hides no failure. Only `missed` can, and only `missed` is refused.
- An unresolved `missed` line at a full count, for `--failed`, `--resume` and the report: **executed** through the branch's test "--failed, --resume and the report all refuse a resumed log whose earlier results are gone" (9/9 new tests ok at 4ad9bf7c, `TMPDIR` under the probe dir). R4 (rubric row: the runner and the report each decided "finished" on their own) holds as fixed.
- A `last-run` file line that looks like a field (`expected=9` on line 3+): **executed**. `run_log_field` returns both values (`5\n9`), which then fails `^[0-9]+$` and gives `partial` (fail-closed). The runner writes only absolute paths, which start with `/`, so its own record cannot collide.
- A `run_log_field` key with a regex metacharacter or `/`: **executed**, see F2. No caller passes one.
- `last-run` entry outside `test/`, or a symlink out of it: **executed** via the branch's test "--resume refuses a .bats/last-run that names a file outside test/". Prior F1 (A1) still holds.

## Endorsement Claims

- **Claim:** `--failed` and `--resume` both exit 1 for a log whose result count equals a canonical `expected=` and which holds an unresolved `status-filtered missed` line, and the report then advises a full run, not `--failed` or "Every test passed.".
  **Location:** `scripts/lib/run-log.sh:71-77`, `scripts/run-tests.sh:322-329`, `scripts/test-run-report.sh:75, 139-149`
  **Evidence:** executed
  **Verified:** read the three units in full; ran the 9 new tests in the worktree (all ok), including the test that asserts all three refusals.
  **Not verified:** a non-canonical `expected=` (leading zero, more than 19 digits), which takes the F1 path instead.
  **route: code-fact-check**

- **Claim:** `--resume` passes to bats only paths that `test_file_path` resolved with `realpath -e` to under `$(realpath -e "$TEST_DIR")/`, and it now reads them through `run_log_files`, which drops the same two header lines the old inline `sed '1,2d'` did.
  **Location:** `scripts/run-tests.sh:344-358`, `scripts/lib/run-log.sh:65`
  **Evidence:** executed
  **Verified:** the outside-`test/` refusal test passed. A probe of `run_log_files` on a three-line record printed only line 3.
  **Not verified:** a `last-run` written by an older runner with a different header layout (no such version exists on main).

- **Claim:** In fe6e2ec7's new code, S2/S3 values reach subprocesses as file operands, stdin or awk data, not as program text. The one interpolated program text is `run_log_field`'s key, and it is a code constant at every call site.
  **Location:** `scripts/lib/run-log.sh:56-77`, call sites `scripts/run-tests.sh:300-301`, `scripts/test-run-report.sh:43-44`
  **Evidence:** read-static
  **Verified:** `rg` over `scripts/` for `run_log_field|run_log_files|run_log_verdict|eval |sh -c` found 4 field call sites, all with literal keys, and no `eval` or `sh -c` in the diff's files.
  **Not verified:** callers outside `scripts/` that might source `lib/run-log.sh` later (none exist today).

## Primitive sweep

Primitive: sed program text built from a variable
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/run-log.sh:64` `sed -n "s/^$2=//p"` | S7 | callers pass literals | F2 (Informational, latent) |
| `scripts/run-tests.sh:300-301` → `run_log_field … expected` / `prev-log` | S7 | literal | cleared |
| `scripts/test-run-report.sh:43-44` → same | S7 | literal | cleared |
| `scripts/lib/run-log.sh:55, 65`; `run-tests.sh:312` grep | static programs | n/a | cleared |

Primitive: arithmetic evaluation of read values (`[[ -ne/-eq/-gt/-ge ]]`, `$(( ))`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/run-log.sh:74` `"$n" -ne "$2"` | S2 expected | `^[0-9]+$` | F1 (octal/overflow fail-open; no injection) |
| `scripts/test-run-report.sh:85` `$((expected - recorded))` | S2 expected | `^[0-9]+$` | F1 (error message, clause dropped) |
| `scripts/test-run-report.sh:84, 103-105`, counts from `wc`/awk | S3-derived counts | numeric by construction | cleared |
| `scripts/run-tests.sh:325` `grep -c` | S3 | numeric output | cleared |

Primitive: process exec with file-path arguments
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/run-tests.sh:546` `exec bats … "${files[@]}"` (resume path) | S2 | `-e` + `test_file_path` + category filter | cleared (executed) |
| `scripts/run-tests.sh:546` (FILE / full-run path) | S1, S5 | `test_file_path` / `find "$TEST_DIR"` | cleared |
| `scripts/run-tests.sh:535` `bats --count "${files[@]}"` | S2, S5 | same file set | cleared |

Primitive: file write / rename
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/run-tests.sh:313-318` mktemp, chmod --reference, mv over the log | S3, S4 | lock held; tmp outside log dir; EXIT trap | cleared (unchanged since d6fb1187, which executed it) |
| `scripts/run-tests.sh:536-541` write `last-run` | S5 | lock held | cleared: unchanged |

Primitive: shell re-parse (`eval`, `sh -c`): none in the diff's code.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `expected=08` / 20-digit value passes the digits-only guard; verdict fails open to "complete" (new for `--resume`) | Informational | B3 | `scripts/lib/run-log.sh:74`, `scripts/test-run-report.sh:85` | High (executed) |
| 2 | `run_log_field` interpolates its key into sed program text (literal keys only today) | Informational | B4 | `scripts/lib/run-log.sh:64` | High |
| 3 | Hand-written last-run or planted log steers fold and verdict | Informational, out of scope (constraints S1) | B1, B2, B3 | `scripts/run-tests.sh:300-340` | High |

## Overall Assessment

The third fix round holds and introduced no security surface above Informational. R4 is fixed. `run_log_verdict` is now the one rule, and `--failed`, `--resume` and the report all refuse an unresolved log, as the branch's test shows (executed, 9/9). Prior F1 (the under-`test/` check on `--resume`) and F2 (the fold's temp file and mode) are untouched and still pass. `run_log_field`'s sed interpolation is safe while its keys stay literals, which they are at all four call sites (F2, optional hardening). The one new behaviour fe6e2ec7 brought is F1. Before, a malformed `expected=` with a leading zero made `--resume` go ahead and run the rest. Now it shares `--failed`'s fail-open "complete" path, which main already had. Only a hand edit reaches it, so it is Informational. Still, it is a one-regex fix that makes the shared gate fail closed. No HALT pattern matched. There are no findings at Medium or above within the code paths read. Endorsements 1 and 2 are executed. Endorsement 3 is read-static, with its next hop named.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report at /workspace/.worktrees/wt-test-run-resume/docs/reviews/security-review-2026-12-08-test-run-resume-4ad9bf7c.md, structured per the security-reviewer skill, first line `Commit: 4ad9bf7c`.
- Answered: yes. The fixes hold (R4 executed, prior F1/F2 still pass). fe6e2ec7's new helpers were probed. One new Informational item (F1, octal/overflow fail-open) and one latent one (F2).
- Out of scope: hostile-author steering of `.bats/` (F3, constraints S1). Won't-Fix rows C8, C11, C12, C17-C19 were not re-raised, because the code under them is unchanged.
- Escalate: nothing (no HALT).
- Decisions I made: rated F1 Informational, not Medium, because only a hand edit of a runner-written record reaches it (no honest slip writes a leading zero). I did not merge it into F3, because it is a guard defect, not a hostile-input one.
