Commit: 393b4a95

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-silent-gaps
**Scope:** submitted claims 34 to 45, checked at 393b4a95
**Checked:** 2026-12-23
**Total claims checked:** 21 (12 submitted, some split)
**Summary:** 13 verified, 2 mostly accurate, 0 stale, 0 incorrect, 6 unverifiable

**Result.** I found no input where the fix lets a failed tool through at the five changed places. The new case passes at 393b4a95 and fails at both older commits. Two items need attention:
- **34b:** by reading only, `head -1` can now end the run on a very long `Last verified` line.
- **45b:** check 3's other `grep`, in `extract_workflows`, still accepts any failure.

**Not finished.** My edge-case probe never ran. It would have covered an unreadable verdicts file, killed tools, signals, `head -1`, and the symlink and tag counts. One attempt was refused by the write guard (a fixture had a protected file name), the next was stopped, and the last did not start before you asked for the report. Those parts are marked static or Unverifiable.

**Provenance of the executed claims.** All logs are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-silent-gaps/sub3/`, called `sub3/` below. They come from clones of the three commits. The two older clones got the bats files of 393b4a95. `HEALTH_CHECK_LOCK_HELD=1` was set throughout.

| Log | cwd | Command | Exit | Started |
|---|---|---|---|---|
| `sub3/suite-393b.log` | `sub3/393b4a95` | `timeout 900 bats --timing test/scripts/health-check.bats` | 0 (63 ok) | 13:19:33 |
| `sub3/suite-ce1b.log` | `sub3/ce1b38ca` | `timeout 900 bats --timing -f 'grep or sort that fails' test/scripts/health-check.bats` | 1 (0 of 1 ok) | 13:21:22 |
| `sub3/suite-b63f.log` | `sub3/b63f3ec1` | same as the first row | 1 (50 ok, 13 not ok) | 13:21:56 |
| `sub3/rt-393b.log` | `sub3/393b4a95` | `timeout 900 bats --timing test/scripts/run-tests.bats -f 'cannot read stops\|deleted while the listing\|sort that fails'` | 0 (3 ok) | 13:22:52 |
| `sub3/rt-b63f.log` | `sub3/b63f3ec1` | same as the row above | 1 (0 of 3 ok) | 13:22:59 |
| `sub3/p35.log` | `sub3` | `bash p35.sh <sub3>` | 0 for each check call | ended 13:19:44 |

---

## Submitted Claims

## Claim 34a: "At the five changed places grep's status 1 is still tolerated, and any other failure of grep, or of sort in check 4, can no longer lead to a pass"

**Submitted by:** orchestrator (fix 393b4a95)
**Location:** `scripts/health-check.sh:200`, `:325-326`, `:387-393`, `:879`, `:887`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High for checks 1, 4 and 11; Medium for check 3
**Verification mode:** executed
**Scope:** Covers no match in checks 1, 3, 4 and 11, a missing verdicts file, `grep` exiting 2 after one line in checks 1, 4 and 11, and `sort` exiting 2 after one line in check 4; does not establish by execution an unreadable verdicts file, a tool killed by a signal, or a failing `grep -v` in check 3, and does not cover the `grep` in `extract_workflows` (45b).
**Legibility-target:** the author of the branch

Check 4 reads the status of the whole pipeline:

```bash
# scripts/health-check.sh:387-392
if ! verdict_keys="$({ grep -oP '...' "$verdicts_file" || [[ $? -eq 1 ]]; } | sort -u)"; then
    fail "$skill_name: could not read every entry in expected-verdicts.bash, so not all were compared"
    all_ok=false
elif [[ -z "$verdict_keys" ]]; then
```
(pattern shortened; excerpt ends :392; enclosing `check_fixture_verdicts` continues to :407, read)

- **`set -e` inside `if !`:** it does not matter here. The status comes from `pipefail` (`:73`), not from `set -e`.
- **After a failure:** the loop at `:394-400` still compares the entries that were read, and `all_ok=false` blocks the pass at `:402`.
- **Executed:** cases 54, 55, 56 and 59 (no match), 28 (missing file) and 60 (partial failures) pass.
- **Unreadable verdicts file, static:** `grep` exits 2, so the named failure is printed. If there are fixtures, `if ! grep -qF` at `:379` also reports each one as having no entry. That is misleading wording, but a failure.
- **Check 3, static:** `ref_list=` and `other_list=` are plain assignments, so a failure ends the run. `consistent=false` is already set at `:322`, so the pass at `:341` cannot follow.

Case 60 does not assert everything the claim says. For checks 1 and 11 it asserts only no `✓` and no `FAIL=0`. It does not assert the exit status or the trap's message.

**Evidence:** `scripts/health-check.sh:73`, `:200`, `:322-342`, `:379-404`, `:879`, `:887`; `test/scripts/health-check.bats:950-977`; `sub3/suite-393b.log`

---

## Claim 34b: "The fix gives no false failure on valid input (`head -1` closing the pipe)"

**Submitted by:** orchestrator (fix 393b4a95)
**Location:** `scripts/health-check.sh:879`
**Type:** Error-handling
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a reading of the one `head -1` in the changed lines; does not establish that the stop happens in practice or at what size.
**Legibility-target:** the author of the branch

```bash
last_verified="$({ grep -oE '...' <<< "$raw_verified" || [[ $? -eq 1 ]]; } | head -1)"
```
(`scripts/health-check.sh:879`, pattern shortened)

- **Normal docs:** the few dates on such a line should fit in one write, so `grep` should not hit a closed pipe.
- **Very long lines:** if the output needs more than one write (I expect about 4 KB, over 350 dates on one line), `head` can exit first. `grep` then ends with 141, `[[ 141 -eq 1 ]]` is false, and check 11 ends the run on a valid doc.
- **Effect:** non-zero, and named by the trap. ce1b38ca tolerated it with `|| true`. No doc here is near that size, judging by check 11's normal output on this repo.

**Needed to verify:** run check 11 on a doc with thousands of dates on its `Last verified` line.

**Evidence:** `scripts/health-check.sh:876-880`

---

## Claim 35: "The new case passes at 393b4a95 and fails with the scripts of b63f3ec1 and ce1b38ca; checks 1, 3, 4 and 11 print the same on this repo at ce1b38ca and 393b4a95"

**Submitted by:** orchestrator
**Location:** `test/scripts/health-check.bats:950`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the new case on the three commits and the four checks' output on this worktree; does not establish that the check 1 and check 11 parts of the case fail on the old scripts, because both old runs stop at the first check 4 assertion.
**Legibility-target:** the author of the branch

- **393b4a95:** `ok 60`.
- **ce1b38ca:** `not ok` at bats line 966. The output was `✓ foo: all fixtures have verdicts and vice versa`, `FAIL=0`.
- **b63f3ec1:** `not ok` at the same line. Only the section header was printed.
- **Output on this repo:** `cmp` found all four pairs identical (41, 4, 26 and 12 lines), each with `FAIL=0`.

**Evidence:** `sub3/suite-393b.log`, `sub3/suite-ce1b.log`, `sub3/suite-b63f.log`, `sub3/p35.log`, `sub3/own.*`

---

## Claim 36a: "An early end by an error is named and exits non-zero, because the EXIT trap prints unless `FINISHED` is set"

**Submitted by:** security-reviewer
**Location:** `scripts/health-check.sh:1203-1210`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the error in the repo's own case 63 and the trap mechanism; does not establish the critic's other error kinds one by one, a check that calls `exit 0`, or an error hidden by a remaining `|| true`.
**Legibility-target:** a maintainer adding a check

`[[ -n "$FINISHED" ]] || red "  ✗ The run stopped early, in \"$SECTION\": ..."` (`:1204`). `FINISHED=""` is set at `:1209` before the trap at `:1210`, and `FINISHED=1` only at `:1229`, after the last check. `_stopped_early` contains no `exit`, so the failing status is kept. Case 63 passes here and fails on b63f3ec1.

**Evidence:** `scripts/health-check.sh:1203-1236`; `sub3/suite-393b.log`, `sub3/suite-b63f.log`

---

## Claim 36b: "An early end by a catchable signal is named and exits non-zero"

**Submitted by:** security-reviewer
**Location:** `scripts/health-check.sh:1203-1210`
**Type:** Error-handling
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a reading that agrees with the claim; does not establish any single signal, or a signal sent while a child is in the foreground.
**Legibility-target:** a maintainer adding a check

There is one `trap _stopped_early EXIT` (`:1210`) and no signal trap of its own, so the claim rests on bash running the EXIT trap on a fatal signal. I sent no signals. The critic reports running seven. "Catchable" is also slightly too wide: the critic's own table says QUIT is ignored and the run goes on.

**Needed to verify:** send each signal to a run held in a stub check.

**Evidence:** `scripts/health-check.sh:1203-1210`

---

## Claim 37: "The runner's temp file is cleaned up on SIGTERM, and losing it stops the run before any test"

**Submitted by:** security-reviewer
**Location:** `scripts/run-tests.sh:264-283`
**Type:** Error-handling
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a reading that agrees with both halves; does not establish either by execution, nor SIGKILL or a full disk.
**Legibility-target:** a maintainer of the runner

- **SIGTERM:** `trap 'rm -f -- "$listing"' EXIT` (`:265`) is set right after `mktemp` (`:264`) and cleared only after the normal removal (`:277-278`).
- **Lost file:** `sort` fails and is recorded (`:270`). Then `mapfile -d '' -t candidates < "$listing"` (`:271`) cannot open the file, and `set -e` ends the run before bats starts (`:563`).
- **Ran:** only the ordinary failure path. The locked-directory case passes, and it asserts that no `tmp.*` file is left.

**Needed to verify:** a TERM during `find`, and a deletion of the file during `find`. The critic reports running both.

**Evidence:** `scripts/run-tests.sh:264-283`, `:563`; `test/scripts/run-tests.bats` locked-directory case; `sub3/rt-393b.log`

---

## Claim 38: "The lint subshell does not execute or split file names, and its output lands in the right place with a relative `TMPDIR`"

**Submitted by:** security-reviewer
**Location:** `scripts/health-check.sh:607-608`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers quoting, a leading dash and redirection order at this call; does not establish names with a newline or the effect of a `.shellcheckrc`, and I did not run an oddly named file.
**Legibility-target:** a security reader

```bash
(cd "$REPO_ROOT" || exit 125
 exec shellcheck -x -e SC1091 -s bash -S warning "${shell_files[i]}") >"$out/$i" 2>/dev/null || rc=$?
```
(`:607-608`; enclosing `check_shellcheck` continues to :625, read)

- **Names:** the name is one quoted argument. It starts with the absolute `$REPO_ROOT` (`find "$REPO_ROOT"`, `:518-519`), so it cannot begin with a dash.
- **Relative `TMPDIR`:** the redirection is on the subshell, so `$out/$i` is opened before the `cd`.

**Evidence:** `scripts/health-check.sh:516-521`, `:596-625`

---

## Claim 39: "The subshell and `cd` per linted file add no large cost over 419 files"

**Submitted by:** performance-reviewer
**Location:** `scripts/health-check.sh:607-608`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the work added per file; does not establish the critic's millisecond figures, real `shellcheck` time, or the cost of following more sourced files.
**Legibility-target:** the author of the branch

The new form is `(cd ...; exec shellcheck ...)` (`:607-608`). `exec` makes the subshell become `shellcheck`, so it replaces the process bash would otherwise start for the command. The addition is about one `cd` per file. I repeated no timing.

**Evidence:** `scripts/health-check.sh:597-611`; b63f3ec1 `scripts/health-check.sh:572`

---

## Claim 40: "A successful listing takes tens of milliseconds for 143 files"

**Submitted by:** performance-reviewer
**Location:** `scripts/run-tests.sh:264-277`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the shape of the work on a good first try; does not establish any duration.
**Legibility-target:** the author of the branch

A good first try is one `find` (`:269`), one `sort` (`:270`) and one `[[ -e ]]` per file (`:272-274`), with no sleep. That fits the claim, but I timed nothing on the real `test/` tree. The critic timed a copy of the commands.

**Needed to verify:** time the listing block on this checkout.

**Evidence:** `scripts/run-tests.sh:264-277`

---

## Claim 41: "A failed listing adds at most two 1 s sleeps and two more walks"

**Submitted by:** performance-reviewer
**Location:** `scripts/run-tests.sh:266-276`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bound on tries and sleeps; does not establish anything about a `find` or `sort` that hangs.
**Legibility-target:** the author of the branch

`for try in 1 2 3; do (( try == 1 )) || sleep 1` (`:266-267`) and `[[ "$listed" == false ]] || break` (`:275`). The three cases that use all three tries took 2183, 2348 and 2057 ms. The deletion case also asserts exactly three `find` results, `1 0 0`.

**Evidence:** `scripts/run-tests.sh:266-276`; `sub3/rt-393b.log`

---

## Claim 42: "`_readable_dir` starts no process for a readable directory"

**Submitted by:** performance-reviewer
**Location:** `scripts/health-check.sh:102-108` (the critic's `:257-263` is wrong; that is `extract_workflows`)
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the readable branch; does not cover the unreadable branch or the `basename` calls of its callers.
**Legibility-target:** the author of the branch

The function is one builtin test, `if [[ ( ! -r "$1" || ! -x "$1" ) && -d "$1" ]]; then` (`:103`). Everything else is inside that branch.

**Evidence:** `scripts/health-check.sh:102-108`

---

## Claim 43: "Check 8 runs its first `jq` and `sed` once, as before"

**Submitted by:** performance-reviewer
**Location:** `scripts/health-check.sh:730-731`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the call that lists the commands; does not cover the `jq` per command at `:739` or the two at `:761-763`.
**Legibility-target:** the author of the branch

`commands="$(jq -r '.hooks[][].hooks[].command' "$wiring" | sed "...")" || unread=1` (`:730-731`) sits outside the loop, which reads the stored text (`done <<< "$commands"`, `:752`). The old script fed the same `jq` to the loop once, through `done < <(jq -r ...` (b63f3ec1 `:710`).

**Evidence:** `scripts/health-check.sh:729-752`; b63f3ec1 `scripts/health-check.sh:710`

---

## Claim 44a: "All cases of `health-check.bats` pass (exit 0)"

**Submitted by:** performance-reviewer
**Location:** `test/scripts/health-check.bats`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one serial run of all 63 cases at 393b4a95; does not establish a run under `--jobs 8`, or the rest of `run-tests.bats`.
**Legibility-target:** the author of the branch

63 ok, 0 not ok, exit 0. The critic's 62 are now 63 with the new case.

**Evidence:** `sub3/suite-393b.log`

---

## Claim 44b: "The twelve new cases took about 4.5 s together"

**Submitted by:** performance-reviewer
**Location:** `test/scripts/health-check.bats` (cases 40, 41, 46, 54 to 59, 61 to 63 in the present numbering)
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one more timing on the same machine; does not establish the load during either run, or time under `--jobs 8`.
**Legibility-target:** the author of the branch

In my run they add up to 1.7 s, plus 0.14 s for the new thirteenth case. The conclusion that they are cheap holds. The precise version is "about 2 to 5 s, depending on load".

**Evidence:** `sub3/suite-393b.log`

---

## Claim 45a: "All sixteen new cases fail on the old scripts (b63f3ec1) and pass on the new" (and the changed "On the old code" cells)

**Submitted by:** orchestrator
**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md`, "Tests"
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count, both results and the outputs named below; does not establish the old output of every sub-case in the reworded cells.
**Legibility-target:** a reader of the research doc

The diff adds 13 `@test` lines to `health-check.bats` and 3 to `run-tests.bats`. On b63f3ec1 exactly those 13 and 3 fail; at 393b4a95 all pass. The old outputs I read fit the cells:
- **Partial `grep` or `sort`:** stops silently; ce1b38ca passes.
- **Unreadable directory:** `✓`, `FAIL=0`, directory not named.
- **Failing `git log`:** `✓ ... fresh`.

**Evidence:** `sub3/suite-393b.log`, `sub3/suite-b63f.log`, `sub3/suite-ce1b.log`, `sub3/rt-393b.log`, `sub3/rt-b63f.log`

---

## Claim 45b: "These places let only `grep`'s status 1 (no match) through. A `grep` or `sort` that fails partway still counts: check 4 fails and says so, the others end the run and the trap names them" (with the idea "the older `|| true` after a whole pipeline in checks 1 and 13 also hides a tool that fails partway")

**Submitted by:** orchestrator
**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:51` and the last-but-one idea
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five changed places (true, see 34a) and the list of remaining `|| true`; does not establish by execution a run in which check 3 passes because of it.
**Legibility-target:** the author of the branch

Both sentences are true of the lines they mean. What is missing is that checks 2 and 3 build their lists with another `grep` that still accepts every status:

```bash
# scripts/health-check.sh:263-265
{ grep -oE '...' "$file" || true; } \
    | sed 's/\*\*//g; s/`//g; s|@\./workflows/||' \
    | sort -u
```
(pattern shortened)

A `grep` that fails partway there does not end the run. Check 2 then checks only the references it got, and check 3 compares short lists. Check 3 passes if those happen to match. The idea names only checks 1 and 13 (`:225-227`, `:1029-1030`).

**Precise version:** add "and the `grep` in `extract_workflows` (checks 2 and 3)" to the idea.

**Evidence:** `scripts/health-check.sh:225-227`, `:257-266`, `:275`, `:310`, `:1029-1030`

---

## Claim 45c: "a `hooks/wiring.json` that ... has another shape" can end the run; and "Three cases stay silent: a SIGKILL of a run that took no lock (..., or outside a git repository), a SIGKILL that also reaches the waiting process, and a signal to the waiting process alone"

**Submitted by:** orchestrator
**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:71-73`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the added words by reading; does not establish them by execution, or that no fourth silent case exists.
**Legibility-target:** a reader of the research doc

- **Another shape:** `want_deny=$(jq -r '.permissions.deny // [] | length' "$wiring")` (`:761`) is unguarded. A top-level array makes `jq` fail with its own error, and the assignment ends the run.
- **Outside a repository:** `--git-common-dir 2>/dev/null)" || return 0` (`:1179`) means no process waits, so nothing can report a SIGKILL.
- **Waiting process killed or signalled:** the report is printed only by that process (`:1198`), and `main` sets the trap only after `take_lock` (`:1208-1210`).

**Evidence:** `scripts/health-check.sh:761`, `:1176-1210`

---

## Claim 45d: "a race, seen at 12 KB on a busy machine, not in 300 tries on a quieter one"

**Submitted by:** orchestrator
**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:71`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the mechanism exists in the code; does not establish the size or the number of tries.
**Legibility-target:** a reader of the research doc

`get_frontmatter_field` pipes `sed -n "s/^${field}:[[:space:]]*//p"` into `head -1`, so the race can exist. The figures report past observations that I did not repeat.

**Needed to verify:** the log of those tries, or a rerun.

**Evidence:** `scripts/lib/md-utils.sh`, `get_frontmatter_field`

---

## Claim 45e: The mechanisms in the new "For the dev cycle" ideas, and "No doc here is misreported today"

**Submitted by:** orchestrator
**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md`, "For the dev cycle"
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers each mechanism by reading, and "no doc misreported" in the sense of none wrongly called fresh; does not cover the statements in 45f.
**Legibility-target:** the dev cycle

- **Symlinks:** check 6 lists with `-type f` (`:518-519`), which leaves out symlinked files. The runner's `find` has no `-type` (`run-tests.sh:269`), so it misses only what is behind a symlinked directory. Dangling links fail the `-f` tests.
- **Check 11 paths:** the pattern at `:887` needs a character after the `/` or `.`, so `dir/` and `foo` are dropped. `_freshness_field` stops at the field's first line (`exit`, `:831`). For a glob, "dropped" is loose: `src/*.sh` leaves `.sh`, a path that never existed. The effect is the same.
- **Mistyped category:** `"$wanted" == "all" || "$tag" == "$wanted"` (`run-tests.sh:398`) matches neither `--fast` nor `--slow`, and only an empty tag is an error.
- **Check 4:** `grep -qF "\"$fixture_name\""` (`:379`) also matches a comment. The reverse pattern needs `["` (`:387`), so `['x']` and `[x]` are missed.
- **Check 8:** `[[ -n "$cmd" ]] || continue` (`:737`) drops an empty command.
- **Exit 75:** `:1190-1194` starts the run again on any 75.
- **No doc misreported:** check 11 on this worktree calls all 7 docs stale and none fresh.

**Evidence:** `scripts/health-check.sh:379`, `:387`, `:518-519`, `:737`, `:821-835`, `:887`, `:1190-1194`; `scripts/run-tests.sh:269`, `:393-400`; `sub3/own.check_doc_freshness.393b4a95`

---

## Claim 45f: "The repo has no symlink today"; "All suites are tagged correctly today"; "An impossible date (`2026-99-99`) also reads as fresh"; "`guides/doc-freshness.md` recommends `dir/` and globs"; "No command in the script is known to exit 75"

**Submitted by:** orchestrator
**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md`, "For the dev cycle"
**Type:** Behavioral / Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing beyond a reading of the date test; does not establish any of the five statements.
**Legibility-target:** the dev cycle

The date pattern at `:896` checks digits only, so `2026-99-99` gets through to `git log --since`; what git makes of it I did not run. I contradicted none of the others, but checked none.

**Needed to verify:** `git ls-files -s | grep ^120000`, a count of the `# @category` tags, one check 11 run with that date, and a look at the guide.

**Evidence:** `scripts/health-check.sh:896`, `:908`

---

## Claim 45g: The two reworded messages and the comments in `scripts/health-check.sh`

**Submitted by:** orchestrator
**Location:** `scripts/health-check.sh:16`, `:199`, `:734`, `:882-884`, `:1198`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both messages appear in their cases and that the comments match the code; does not establish that every `grep` below `:199` follows the rule.
**Legibility-target:** a maintainer of the script

- **`:734`** "found no hook command in hooks/wiring.json, or could not read them all": printed when `-n "$unread" || -z "$commands"` (`:732`), so both halves are right. Case 46 asserts it.
- **`:1198`** "some checks may not have run": right, because any status above 128 reaches it. Case 62 asserts it.
- **`:16`** "After a SIGKILL only the process that waits for it (take_lock) can say so": matches `:1190-1198`.
- **`:882-884`** "`dir/` alone is dropped": matches the pattern at `:887`. A nested path such as `a/b/` is kept.
- **`:199`** "here and in the like below": right for the five changed places. The greps at `:225-227`, `:263` and in check 13 still use `|| true`.

**Evidence:** `scripts/health-check.sh:16`, `:199-200`, `:729-735`, `:882-887`, `:1190-1198`; `sub3/suite-393b.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 45b** (`docs/working/research-2026-12-23-health-check-silent-gaps.md`, dev-cycle ideas): add the `|| true` in `extract_workflows` (`scripts/health-check.sh:263`), which can hide a failed `grep` in checks 2 and 3.
- **Claim 44b** (`test/scripts/health-check.bats`): 1.7 s in my run, against the critic's 4.5 s. No action.

### Unverifiable
- **Claim 34b** (`scripts/health-check.sh:879`): run check 11 on a doc with thousands of dates on one line. If it stops, allow 141 there, as the security critic suggested.
- **Claim 36b** (`scripts/health-check.sh:1210`): send the signals. Only the critic ran them.
- **Claim 37** (`scripts/run-tests.sh:264-283`): TERM and deletion during `find`. Only the critic ran them.
- **Claim 40** (`scripts/run-tests.sh:264-277`): time the listing on the real tree.
- **Claim 45d** (research doc, line 71): the log of the race tries.
- **Claim 45f** (research doc, dev-cycle ideas): symlink count, tag count, the impossible date, the guide's text, exit 75.

## Goal-Alignment Note

- **Answered:** the fix does what it says where it was tested, and the new case tells all three commits apart. By reading, nothing blocks the merge. 34b fails closed and needs an unrealistic doc; 45b is a one-line addition to the doc.
- **Weakest part:** the unreadable verdicts file, killed tools and check 3's `grep -v` rest on reading.
- **Not done:** I added nothing to the hallucination log, because there was no Incorrect verdict.
- **State left behind:** I changed nothing in the worktree. The four untracked `docs/reviews/code-fact-check-report*` files were there before I started. No process of mine showed up at the end. The clones and logs are in `sub3/`; there is no `p34.sh` or `p34.log`.
