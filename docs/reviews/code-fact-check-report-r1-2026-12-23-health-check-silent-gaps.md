# Code Fact-Check Report

Commit: ce1b38ca

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-silent-gaps (branch fix/health-check-silent-gaps)
**Scope:** main...HEAD: comments, headers, printed messages, the research doc, the guide, test comments and four commit messages. Old code: b63f3ec1.
**Checked:** 2026-12-23
**Total claims checked:** 31
**Summary:** 23 verified, 5 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

**Main results**
- All fifteen new cases fail on the old scripts and pass on the new ones. Both suites and the full run (bats gate skipped) are green.
- One unlisted input still skips work and prints "fresh". Check 11 drops a tracked path written as a single directory with a trailing slash, such as `workflows/` (Claims 11 and 26). That is the form `guides/doc-freshness.md:15` shows as its example.
- The dev-cycle note about symlinks is wrong for `run-tests.sh`, which does run a symlinked `.bats` file (Claim 25).

**Execution provenance**

`G1` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-silent-gaps/g1`. `G1/new` is a clone at ce1b38ca. `G1/old` is the same clone with b63f3ec1's `health-check.sh` and `run-tests.sh`. Times are UTC, 2026-12-23. "~" marks a log with no stamp of its own.

| ID | Command | cwd | Exit | Time | Output |
|---|---|---|---|---|---|
| E1 | `bats test/scripts/health-check.bats` | G1/new, G1/old | 0, 1 | 20:52:12 | G1/logs/hc-new.log, hc-old.log |
| E2 | `bats test/scripts/run-tests.bats` | G1/new, G1/old | 0, 1 | ~20:53 | G1/logs/rt-new.log, rt-old.log |
| E3 | `bash -c 'source "$1"; check_shellcheck; echo "FAIL=$FAIL"' _ <script>` | `/`, repo root, worktree, /workspace | 0 each | 20:55:11 | G1/logs/sc-*.log |
| E4 | `check_doc_freshness` on fixture repos (`run.sh`, `run2.sh`) | G1/p11.* | 0 | 20:57:52, 21:02:03 | G1/logs/p11.log, p11b.log, p11c.log |
| E5 | Real `main` and `take_lock`, stubbed checks, signals sent to the run, to flock and to the outer process | G1/psig.* | 0 (statuses in log) | ~20:58 | G1/logs/psig.log |
| E6 | `python3 grp.py` (signal to the whole process group) | G1/psig.* | 0 | 21:02:42 | G1/logs/pgrp.log |
| E7 | `bash o.sh` (checks 1, 4, 7, 8, 8b, 9 on odd input) | G1/po.* | 0 | 21:02:03 | G1/logs/pother.log |
| E8 | `scripts/run-tests.sh` with various arguments and directory states | G1/prt.*/rr | statuses in log | 21:01:27 | G1/logs/prt.log |
| E9 | `bash z.sh` (old check 11, the 85bb5589 version, git date parsing, the `head -1` race) | G1/pz.* | 0 | 21:02:38 | G1/logs/pz.log |
| E10 | `bash y.sh` (old checks 1 and 4 on unreadable directories, 12 KB race) | G1/py.* | 0 | 21:03:26 | G1/logs/py.log |
| E11 | `HEALTH_CHECK_SKIP_BATS=1 bash scripts/health-check.sh` | G1/new | 0 | ~21:03 | G1/logs/full-new.log |
| E12 | The guide's loop in bash and zsh; `hermeticity-lint --root .`; `confine-tests.sh --probe` | worktree | 0, 0, 0, 3 | ~20:52 | Tool transcript only, no file kept; quoted in Claims 1 and 23 |

**Limits**
- A repo hook blocked one early probe because it would have written a scratch `settings.json`. I dropped that part. The wiring probes in E7 only read the container's own settings.
- A damaged or unreadable live settings file was not executed.

---

## Claim 1: "prints only the workflows over a budget" / "Run here, it prints nine"

**Location:** `guides/subtraction-checklist.md:42-52`, `docs/working/research-2026-12-23-health-check-silent-gaps.md:80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash and zsh from the repo root today; does not establish behaviour outside the root or with BSD tools.
**Legibility-target:** for-orchestrator-synthesis

Both shells print the same nine files, from `workflows/branch-strategy.md: 443 lines, 9 sections` to `workflows/user-testing-workflow.md: 490 lines, 22 sections`. The test is `[ "$lines" -gt 200 ] || [ "$sections" -gt 15 ]` (`guides/subtraction-checklist.md:48`).

**Evidence:** `guides/subtraction-checklist.md:45-51`, E12

---

## Claim 2: Header: a directory check 1, 4, 6 or 11 (or check 5's runner) cannot read fails the run; "only a directory it cannot read fails" (check 11)

**Location:** `scripts/health-check.sh:11-14`, `scripts/health-check.sh:68-69`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers modes 000 and 444, plus 111 for check 11 and one skill directory; does not cover checks 7, 8 and 9, which the header does not name (see Claim 12).
**Legibility-target:** for-orchestrator-synthesis

Check 11 prints `✗ cannot read the directory docs/thoughts, …` with FAIL=1 in all twelve mode and directory combinations. Checks 1, 4 and 6 are covered by their bats cases, and the runner exits 1.

**Evidence:** `scripts/health-check.sh:102-108`, `scripts/health-check.sh:844-846`, G1/logs/p11b.log, G1/logs/hc-new.log, G1/logs/prt.log

---

## Claim 3: "A run that an unexpected error or a signal ends partway exits non-zero and names the check it stopped in; after a SIGKILL it can only say that it was killed"

**Location:** `scripts/health-check.sh:14-16`, `scripts/health-check.sh:1198-1201`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a failing command, an unset variable, TERM, HUP, INT and KILL to the run, and INT or TERM to the group; does not cover SIGKILL without the lock, where nothing is said (the research doc states this).
**Legibility-target:** for-orchestrator-synthesis

- **Trap:** each case except KILL prints `✗ The run stopped early, in "First thing": …`. Command substitutions and subshells do not print it twice. Normal passes do not print it, and `FINISHED=1` (`:1225`) is set before either verdict line, so normal failures cannot.
- **SIGINT sent to the run alone** while a foreground command runs is ignored by bash. The run then finishes normally, so nothing is lost.

**Evidence:** `scripts/health-check.sh:1203-1233`, G1/logs/psig.log, G1/logs/pgrp.log, G1/logs/full-new.log

---

## Claim 4: `_readable_dir`: "a glob skips one without a word, or finds only part of it. One that is not there … is no error; nor is one below a directory that cannot be entered, so check the parent too"

**Location:** `scripts/health-check.sh:98-101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers absent, 000, 444 and 111 directories and an unreadable parent; does not establish that every caller checks every ancestor (`test/` and the repo root are not checked).
**Legibility-target:** for-orchestrator-synthesis

The condition is `( ! -r "$1" || ! -x "$1" ) && -d "$1"` (`:103`). With `docs` at 000, only `docs` is named, not its children. A mode 111 skill directory is failed although its skill was also checked, which fits the message's "may not have been checked".

**Evidence:** `scripts/health-check.sh:102-108`, G1/logs/p11b.log, G1/logs/pother.log

---

## Claim 5: Check 1 warning "no SKILL.md in this directory, so no skill was checked there"

**Location:** `scripts/health-check.sh:146`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers empty directories, a dangling SKILL.md, the flat layout and no directories at all; does not cover dot-directories, which the glob skips silently (none exist in `skills/`).
**Legibility-target:** for-orchestrator-synthesis

The guard `! -d "$dir" || -f "$dir/SKILL.md"` stops the unmatched-glob `*` case. The new bats case passes and fails on the old code.

**Evidence:** `scripts/health-check.sh:144-147`, G1/logs/hc-new.log, G1/logs/pother.log

---

## Claim 6: Check 4 messages: "has expected-verdicts.bash but no fixtures/" and "no EXPECTED_VERDICT["<fixture>"] entry found in expected-verdicts.bash"

**Location:** `scripts/health-check.sh:355`, `scripts/health-check.sh:388`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a missing fixtures directory, an empty verdicts file and an unreadable one; does not establish that a matched entry is live code (a commented-out entry still passes).
**Legibility-target:** for-orchestrator-synthesis

Both messages appear with FAIL=1. For an unreadable verdicts file the second message is literally true, and `grep` prints `Permission denied` beside it.

**Evidence:** `scripts/health-check.sh:349-403`, G1/logs/hc-new.log, G1/logs/pother.log

---

## Claim 7: "Run from the repo root, because -x looks for sourced files in the directory shellcheck starts in" and the start-failure statuses

**Location:** `scripts/health-check.sh:602-605`, `scripts/health-check.sh:618`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers four starting directories, a killed shellcheck and one that cannot start; the `exit 125` branch for a failing `cd` was read, not run.
**Legibility-target:** for-orchestrator-synthesis

Killed and unstartable shellchecks reach the `*)` branch, "could not start or did not finish (exit status: …)". Status 125 is outside `[1-4]`, so it does too.

**Evidence:** `scripts/health-check.sh:594-620`, G1/logs/hc-new.log (gate 6 cases), G1/logs/sc-new-slash.log

---

## Claim 8: Check 8 warning "could not read every hook command in hooks/wiring.json, so not all were compared"

**Location:** `scripts/health-check.sh:729-732`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `{}`, an empty `hooks`, malformed JSON, trailing text and an unreadable file; does not establish that an entry with an empty `command` is reported.
**Legibility-target:** for-author

- **Right** when `jq` fails.
- **Imprecise** when the file is valid but lists no command. `{"hooks":{}}` gives the same text because of `|| -z "$commands"`, although `jq` read it all. Precise version: "no hook command found, or not every one could be read".
- **Still silent:** an entry with `"command":""` beside a good one gives `✓ 1 wired hook command(s), all targets present`.

**Evidence:** `scripts/health-check.sh:726-753`, G1/logs/pother.log

---

## Claim 9: Check 11 warnings "cannot be read, so its freshness was not checked" and "git log failed for its tracked paths, so its freshness was not checked"

**Location:** `scripts/health-check.sh:869`, `scripts/health-check.sh:905`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unreadable spike and thoughts docs, a failing `git`, and a listed path outside the repo; does not cover paths dropped before `git` runs (Claim 11).
**Legibility-target:** for-orchestrator-synthesis

Both messages appear and the doc is not counted as checked. `Relevant paths: src/a.sh (see /etc/x)` also reaches the git warning.

**Evidence:** `scripts/health-check.sh:866-919`, G1/logs/hc-new.log, G1/logs/p11.log

---

## Claim 10: Check 11 summary "N checked, N fresh, N stale, N missing fields"

**Location:** `scripts/health-check.sh:923`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic (checked = fresh + stale in every run); does not establish that the four counts add up to the docs found.
**Legibility-target:** for-author

- Docs that could not be read, or whose `git log` failed, are in no count. They have only their own warning line.
- A doc whose date is present but malformed counts as "missing fields" (`missing_fields=$((missing_fields + 1))`, `:894`).
- `2021-99-99` passes the format test at `:892`, and git reads it as 2021-12-23. It is counted as checked with no warning, although `:893` has a "not a valid date" message.

**Evidence:** `scripts/health-check.sh:885-923`, G1/logs/p11.log, G1/logs/p11c.log, G1/logs/pz.log

---

## Claim 11: "Path-like tokens only (contain / or a file extension)"

**Location:** `scripts/health-check.sh:879-883`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tokens of the form `name/`; multi-segment paths with a trailing slash still match without the slash.
**Legibility-target:** for-author

`workflows/` contains a `/` but is dropped. The pattern `[A-Za-z0-9_.-]*[/.][A-Za-z0-9_./-]*[A-Za-z0-9_/]` (`:883`) needs one more character after the slash.
- `Relevant paths: workflows/, nope/x.sh`, with a commit to `workflows/` since the date, prints `✓ … fresh (no changes to tracked paths …)`.
- `Relevant paths: workflows/` alone prints "missing freshness fields", although the field is there.
- `src/*.sh` is also reported fresh after a change to `src/a.sh`.

The comment and pattern predate this branch, which edited line 883 only to add `|| true`. `guides/doc-freshness.md:15` gives `src/, lib/auth.ts, configs/` as the example. No doc in `docs/spikes` or `docs/thoughts` has such a path in the field the check reads today.

**Evidence:** `scripts/health-check.sh:879-889`, `guides/doc-freshness.md:15`, G1/logs/p11.log, G1/logs/p11c.log

---

## Claim 12: Checks 7, 8 and 9 on an unreadable directory: not silent

**Location:** `scripts/health-check.sh:655`, `scripts/health-check.sh:685`, `scripts/health-check.sh:808`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers only that something is printed; does not establish that the cause is named (it is not).
**Legibility-target:** for-orchestrator-synthesis

- Unreadable `hooks/`: `✗ No hook scripts found in hooks/`, FAIL=1.
- Unreadable `workflows/`: `⚠ No workflow files found in workflows/`, FAIL=0.
- Unreadable `fixtures/`: check 9 lists the skill as lacking fixtures, while check 4 names the directory.

**Evidence:** `scripts/health-check.sh:626-689`, `scripts/health-check.sh:770-811`, G1/logs/pother.log

---

## Claim 13: `take_lock` comment: "a finished run exits 0 or 1, one that stops early with the failing command's status"; the child takes no lock

**Location:** `scripts/health-check.sh:1164-1171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers statuses 0, 1 and 255 and signals through flock; does not cover a command that itself exits 75, which would read as "held elsewhere".
**Legibility-target:** for-orchestrator-synthesis

`exit "$FAIL"` (`:1232`) gives 0 or 1. A command that exits 255 comes back as 255 through flock.

**Evidence:** `scripts/health-check.sh:1172-1196`, G1/logs/psig.log

---

## Claim 14: "A status above 128 means a signal" / "The health check, or a command in it, was killed (exit status N): not every check ran"

**Location:** `scripts/health-check.sh:1193-1194`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers TERM, INT, HUP and KILL sent to the run, to flock and to the outer process; does not establish that any command in the script exits above 128 by itself.
**Legibility-target:** for-author

- **Right** for a signal to the run: 143, 130, 129 and 137 all print the line.
- **Wrong** when only `flock` is signalled. The line says "not every check ran", but the run goes on and ends with `All checks passed.`
- **Wrong** for a plain `exit 255`, reported as "was killed". I found no command in the script that does this.

Precise version: "usually means a signal", and "may not have run every check".

**Evidence:** `scripts/health-check.sh:1185-1196`, G1/logs/psig.log (`kill=flock`, `x255`)

---

## Claim 15: Runner header: without FILE or --resume it lists the files; "When it cannot read a directory there it names it, runs no test and exits 1"

**Location:** `scripts/run-tests.sh:59-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers no argument, `--fast`, `--failed`, `--resume` (a finished run only) and FILE with a locked directory; does not cover resuming a partial run there.
**Legibility-target:** for-orchestrator-synthesis

The first three exit 1 and name the directory. FILE runs its test and exits 0. `--resume` skips the listing.

**Evidence:** `scripts/run-tests.sh:247-284`, G1/logs/prt.log

---

## Claim 16: Runner comment: a listing counts only when `find` reported no error and every file is still there; an unreadable directory fails all three tries; a failed `sort` is read

**Location:** `scripts/run-tests.sh:259-283`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a deleted directory, a deleted file, a locked directory, a failing `sort` and a dangling link; the "file moved during the walk is missed" limit was reasoned from the code, not run.
**Legibility-target:** for-orchestrator-synthesis

`sort -z -o … || { errors+=…"sort failed"; listed=false; }` (`:270`) stops the run. The deletion case recovers on the third try with `find` statuses `1 0 0`.

**Evidence:** `scripts/run-tests.sh:264-283`, G1/logs/rt-new.log, G1/logs/prt.log

---

## Claim 17: The listing's temp file is removed

**Location:** `scripts/run-tests.sh:264-278`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers success, a failed listing and SIGTERM during the listing; a SIGKILL would leave it.
**Legibility-target:** for-orchestrator-synthesis

After a SIGTERM (status 143) the temp directory is empty. With no usable TMPDIR, `mktemp` prints its own error and the runner exits 1.

**Evidence:** `scripts/run-tests.sh:264-278`, G1/logs/prt.log

---

## Claim 18: Test comments and the bats header ("Not covered here: gate 9"; mode 444 lists names only; the locked directory needs no unlock; "FAIL= is printed after the check")

**Location:** `test/scripts/health-check.bats:408-409`, `test/scripts/health-check.bats:652`, `test/scripts/run-tests.bats:225`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the new comments and that each gate except 9 (and the retired 10) has a test; does not establish that those tests are complete.
**Legibility-target:** for-orchestrator-synthesis

The suites pass, 62 and 44 cases, and the listed test names cover gates 1 to 8 and 11 to 14 (paraphrased — no quote available because the claim spans 62 test names).

**Evidence:** G1/logs/hc-new.log, G1/logs/rt-new.log

---

## Claim 19: The table of silent stops (checks 11, 1, 3, 4), fixed

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:42-49`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four listed inputs, old and new; other inputs are in Claims 20 to 26.
**Legibility-target:** for-orchestrator-synthesis

On the old code each stops with no `FAIL=` line. On the new code each prints the stated warning or failure and goes on.

**Evidence:** G1/logs/hc-old.log (cases 54, 55, 56, 59), G1/logs/hc-new.log

---

## Claim 20: The table "Skipped or passed, though not checked", "same on main"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:51-58`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row on both versions; does not establish that the table is complete (Claims 11 and 26).
**Legibility-target:** for-orchestrator-synthesis

- Old check 8 on `{}`: `✓ 0 wired hook command(s), all targets present`.
- Old check 11: an unreadable thoughts doc was skipped with a pass, an unreadable spike ended the run with exit 2, and a failing git read as "fresh". `awk` did print its own error in the first two.

**Evidence:** G1/logs/hc-old.log (cases 46, 57, 58, 60), G1/logs/pz.log

---

## Claim 21: "Judged safe" table

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:60-67`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the named places under `set -e` and `pipefail`; does not cover failures of the tools themselves.
**Legibility-target:** for-orchestrator-synthesis

I read all fourteen checks. Every `grep` in check 13 is in an `if` or ends in `|| true` (`scripts/health-check.sh:1025-1052`, `:1098-1120`). `nproc` is guarded (`:457`), and so is `wait -n` (`:595`).

**Evidence:** `scripts/health-check.sh:139-1162`

---

## Claim 22a: "Can still end the run, but not silently, because the trap names the check, and in all but one case the tool prints its own error"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:69`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers an unreadable skill file, malformed or unreadable wiring, and the `head -1` race; the remaining items were read, and the doc itself says the list was made by reading.
**Legibility-target:** for-orchestrator-synthesis

`awk` and `jq` print their errors before the stop. The race is real: a 99 KB frontmatter failed 195 of 200 tries. By reading, one more input ends the run with `jq`'s message and the trap: a wiring file that is valid JSON but whose top level or `permissions` is not an object (`scripts/health-check.sh:758`).

**Evidence:** `scripts/health-check.sh:758`, `scripts/lib/md-utils.sh:27-35`, G1/logs/pother.log, G1/logs/pz.log

---

## Claim 22b: the race was "seen from about 12 KB on a busy machine"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:69`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Scope:** Covers only the 12 KB figure; the race itself is confirmed in Claim 22a.
**Legibility-target:** for-orchestrator-synthesis

An 11,888-byte file failed 0 of 300 tries here. The claim depends on load, which I did not create. Verifying it needs a loaded machine or the author's log.

**Evidence:** G1/logs/py.log

---

## Claim 23: Lint and tool results: same output from `/` and the root; the old script fails `sec-5bdee46-iter4-probes.sh` from `/` but passes from `/workspace`; hermeticity-lint exit 0; confine-tests exit 3

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:48`, `docs/working/research-2026-12-23-health-check-silent-gaps.md:60`, `docs/working/research-2026-12-23-health-check-silent-gaps.md:114-116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this commit's files in this container; does not establish results elsewhere.
**Legibility-target:** for-orchestrator-synthesis

`cmp` finds no difference between new-from-`/`, new-from-root and old-from-root. The old script from `/` prints `✗ docs/reviews/execution-logs/sec-5bdee46-iter4-probes.sh`. The probe prints "NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."

**Evidence:** G1/logs/sc-new-slash.log, G1/logs/sc-new-root.log, G1/logs/sc-old-slash.log, G1/logs/sc-old-ws.log, E12

---

## Claim 24a: "All fifteen new cases fail on the old scripts (b63f3ec1) and pass on the new"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and both outcomes; the detail of each row is in Claim 24b.
**Legibility-target:** for-orchestrator-synthesis

Old: 12 failures in `health-check.bats` and 3 in `run-tests.bats`, exactly the new cases. New: none.

**Evidence:** G1/logs/hc-old.log, G1/logs/rt-old.log, G1/logs/hc-new.log, G1/logs/rt-new.log

---

## Claim 24b: the "On the old code" column

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:99-112`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row; only the "gates 1 and 4" row (`:108`) needs a qualifier.
**Legibility-target:** for-author

"Passes, directory not named" holds for one locked skill or test directory. When `skills/` or `test/skills/` itself was unreadable, the old code already failed, with a misleading reason (`✗ No skill files found in skills/`). An unreadable `fixtures/` with a listed verdict also failed ("fixture does not exist"). Precise version: "passes for a single directory; otherwise fails without naming it".

**Evidence:** G1/logs/py.log, G1/logs/hc-old.log, G1/logs/rt-old.log

---

## Claim 25: "a symlinked shell file or directory is not seen by check 6 or `run-tests.sh`"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:140`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `run-tests.sh` file half; the rest of the bullet holds: symlinked directories, check 6 (`-type f`), dangling links in `skills/` and `fixtures/`, and no symlink in the repo today.
**Legibility-target:** for-author

The runner's `find "$TEST_DIR" -name '*.bats' -print0` (`scripts/run-tests.sh:269`) has no `-type f`. A symlinked `link.bats` was listed and run. A dangling one stopped the run with `listed, but gone or out of reach: …/dang.bats`. The fix is to limit the `run-tests.sh` half to symlinked directories.

The list of places for a dangling link also leaves out `docs/thoughts/` and `docs/working/onboarding-*.md`, which use the same `-f` test (`scripts/health-check.sh:851`, `:857`).

**Evidence:** `scripts/run-tests.sh:269`, `scripts/health-check.sh:515-516`, G1/logs/prt.log, G1/logs/pother.log

---

## Claim 26: "check 11 calls a doc fresh when a path it lists never existed, or has neither a `/` nor a `.` in it"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:141`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both named inputs, which behave as stated; does not cover the unlisted ones below.
**Legibility-target:** for-author

Inputs that skip work without a word and are listed nowhere:
- **A single directory with a trailing slash** (`workflows/`): dropped, then "fresh" (Claim 11). This is the one worth adding or fixing.
- **A path list that wraps onto a second line:** only the first line is read, then "fresh".
- **A thoughts doc with `Relevant paths` but an empty or missing `Last verified`** (or `Last Verified`): skipped, because `:858` tests only the date field. The comment above it covers notes without the fields, not half-filled ones.
- **An impossible date such as `2021-99-99`:** git guesses a date (Claim 10).
- **A hidden fixture file, an empty `command` in the wiring file, a dangling `expected-verdicts.bash` with no `fixtures/`** (silent when another skill has fixtures): small and unlikely.

**Evidence:** `scripts/health-check.sh:853-883`, G1/logs/p11.log, G1/logs/p11c.log, G1/logs/pother.log, G1/logs/pz.log

---

## Claim 27: "Two cases stay silent: a SIGKILL of a run that took no lock (`HEALTH_CHECK_LOCK_HELD=1`), and a signal to the waiting process alone, which leaves the run itself going"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:71`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both cases as stated; a run outside a git repository also takes no lock (`:1175`), and a signal to flock alone gives a wrong line rather than silence (Claim 14).
**Legibility-target:** for-orchestrator-synthesis

SIGKILL with the lock variable set exits 137 with no message. SIGTERM to the outer process exits 143 while the run goes on to `All checks passed.`

**Evidence:** `scripts/health-check.sh:1172-1196`, G1/logs/psig.log

---

## Claim 28: References and history: dc6a65aed removed the complexity check; FP-129, 147, 174 and 182 say what is stated; the scripts are not enforcement files; `guides/README.md` line 23 still says "complexity warnings"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:14`, `docs/working/research-2026-12-23-health-check-silent-gaps.md:36-38`, `docs/working/research-2026-12-23-health-check-silent-gaps.md:93`, `docs/working/research-2026-12-23-health-check-silent-gaps.md:139`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the references exist and match; does not judge the choice to skip a pre-mortem.
**Legibility-target:** for-orchestrator-synthesis

dc6a65aed's diff replaces `section "Workflow complexity"`. The gate's pattern starts `^devcontainer-config/` (`hooks/live-verify-gate.sh:116`), so neither script matches.

**Evidence:** `hooks/live-verify-gate.sh:116-124`, `docs/failure-patterns.md:271`, `docs/failure-patterns.md:289`, `docs/failure-patterns.md:316`, `docs/failure-patterns.md:324`, `guides/README.md:23`

---

## Claim 29: The four commit messages

**Location:** commits 21530923, c1e83b4e, 85bb5589, ce1b38ca
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers their statements about behaviour; "An EXIT trap … any other error" is bounded by Claim 27.
**Legibility-target:** for-orchestrator-synthesis

At 85bb5589, a flat `skills/` prints `⚠ *: no SKILL.md in this directory`, and an unreadable `docs/` prints "nothing to check", as ce1b38ca says. The `sort` case fails on the old runner because only the kept file ran.

**Evidence:** G1/logs/pz.log, G1/logs/rt-old.log

---

## Claims Requiring Attention

### Incorrect
- **Claim 11** (`scripts/health-check.sh:879-883`): a path like `workflows/` contains a `/` but is dropped, so a stale doc can read as fresh. Predates the branch. Fix the pattern, or correct the comment and list the gap.
- **Claim 25** (`docs/working/research-2026-12-23-health-check-silent-gaps.md:140`): `run-tests.sh` does run a symlinked `.bats` file and stops on a dangling one. Only symlinked directories are missed.

### Stale
- None.

### Mostly Accurate
- **Claim 8** (`scripts/health-check.sh:731`): "could not read" is also printed for a valid file with no commands.
- **Claim 10** (`scripts/health-check.sh:923`): unreadable docs and git failures are in no count, and malformed dates count as "missing fields".
- **Claim 14** (`scripts/health-check.sh:1193-1194`): "not every check ran" is false when only `flock` is signalled.
- **Claim 24b** (`docs/working/research-2026-12-23-health-check-silent-gaps.md:108`): the old code already failed, without naming the cause, for `skills/`, `test/skills/` and a `fixtures/` with a listed verdict.
- **Claim 26** (`docs/working/research-2026-12-23-health-check-silent-gaps.md:141`): add the trailing-slash directory, and optionally the other unlisted check 11 inputs.

### Unverifiable
- **Claim 22b** (`docs/working/research-2026-12-23-health-check-silent-gaps.md:69`): the 12 KB threshold needs a loaded machine or the author's log.

No Incorrect verdict is an invented symbol or option, so nothing qualifies for `docs/reviews/hallucination-patterns.md`. No claim matched a logged pattern.

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format, with the commit at the top and every claim carrying Verdict, Confidence, Verification mode, Scope and Legibility-target, covering the six points of the brief.
- **Answered:** all six.
  1. Audit section: Claims 19 to 22b and 25 to 27.
  2. Header, trap and lock: Claims 2 to 4, 13, 14 and 27.
  3. New messages and counts: Claims 5, 6 and 8 to 11.
  4. `run-tests.sh`: Claims 15 to 17.
  5. Lint directory and statuses: Claims 7 and 23.
  6. Guide and numbers: Claims 1, 24a and 24b.
- **Out of scope:** code quality, `scripts/lib/`, a time limit and other tests. The full suite was not run, per the brief.
- **Escalate:** whether to fix the trailing-slash gap (Claim 11) in this branch or list it for the dev cycle. It predates the branch, but it is a silent skip of the kind the branch sets out to end.
- **State left behind:** the worktree is unchanged and none of my processes are running. The probe directories and logs remain under G1.
