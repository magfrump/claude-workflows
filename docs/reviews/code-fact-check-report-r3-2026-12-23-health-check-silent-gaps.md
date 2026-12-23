Commit: ce1b38ca

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-silent-gaps (branch fix/health-check-silent-gaps)
**Scope:** main...HEAD: comments, headers, printed messages, research doc, guide, test comments, 4 commit messages; old code = b63f3ec1
**Checked:** 2026-12-23
**Total claims checked:** 31 (Claims 5 and 6 are split into a/b)
**Summary:** 22 verified, 7 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

**Execution provenance.** Claims cite these by ID. G = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-silent-gaps/g3`, W = the worktree. All times are 2026-12-23 UTC.

| ID | Command (cwd) | Start, exit | Output |
|---|---|---|---|
| P1 | `bash G/suites.sh G` (G): `bats -f` for the new cases, on HEAD (`newt`) and on HEAD's tests with b63f3ec1's two scripts (`oldt`) | 20:52:27; new 0/0, old 1/1 | `G/log/{hc,rt}-{newt,oldt}.txt`, `G/log/suites.txt` |
| P2 | `python3 G/sig.py W G/sig` (W). Copy of the script whose check 1 only parks; signals sent to the run, waiter, flock, group, or a child | time in log, 0 | `G/log/sig.txt` |
| P3 | `bash G/c148.sh W G/f148` (W): checks 1, 4, 7, 8, 8b, 9 on odd inputs | time in log, 0 | `G/log/c148.txt` |
| P4 | `bash G/c11.sh W/scripts/health-check.sh G/f11` (W): check 11 in a fixture git repo | time in log, 0 | `G/log/c11.txt` |
| P5 | `bash G/rt.sh W G/frt` (W), cut short after the listing cases by a bug in my signal probe. The signals were rerun with `G/rtsig.sh G/frt` | 20:54:59 and 20:58:05; rtsig 0 | `G/log/rt.txt`, `G/log/rtsig.txt` |
| P6 | `bash G/sc.sh W G/fsc` (W): stubbed shellcheck | time in log, 0 | `G/log/sc.txt` |
| P7 | `bash G/lintcmp.sh W G` (W): whole-repo lint from `/` and from W | 20:58:06, cmp 0 | `G/log/lintcmp.txt`, `lint-root.txt`, `lint-repo.txt` |
| P8 | `{bash,zsh} G/guide.sh W` | 20:52:29, 0/0 | `G/log/guide.txt` |
| P9 | shellcheck of one file from `/` and W; `scripts/hermeticity-lint --root .`; `scripts/confine-tests.sh --probe` (W) | 20:52:30; 0; 3 | `G/log/lintdir.txt` |
| P10 | `HEALTH_CHECK_LOCK_HELD=1 HEALTH_CHECK_SKIP_BATS=1 bash scripts/health-check.sh` (W) | time in log, 0 | `G/log/full.txt` |
| P11 | `bash G/prev.sh W G/prev` (W): 85bb55897 vs HEAD | 20:59:05, 0 | `G/log/prev.txt` |
| P12 | `bash G/race.sh W G/race` (W) | 20:59:05, 0 | `G/log/race.txt` |
| P13 | `bash G/c14b.sh W G/oldt/scripts/health-check.sh G/f4b` (W) | 21:05:51, 0 | `G/log/c14b.txt` |

No claim matches an entry in `docs/reviews/hallucination-patterns.md`. Neither Incorrect verdict is a fabricated symbol, so I propose no log entry. RD = `docs/working/research-2026-12-23-health-check-silent-gaps.md`.

---

## Claim 1: Table "Ended the run at a `grep` that found nothing. Fixed, each with a case"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:46-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four rows on old and new code; does not establish that no other input ends the run (Claim 4).
**Legibility-target:** for-orchestrator-synthesis

The old script stops in all four cases with no `FAIL=` line. The new one prints the stated warnings or failures and goes on. The old check 4 with an empty `fixtures/` exits 1 silently (P13).
**Evidence:** P1, P13; `scripts/health-check.sh:199`, `:324-325`, `:386-390`, `:876-883`

## Claim 2: Table "Skipped or passed, though not checked"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:55-58`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcome (warn or fail) of each listed input; does not establish the wording of check 8's warning (Claim 21) or other skipped inputs (Claims 7, 19).
**Legibility-target:** for-orchestrator-synthesis

Each row was reproduced: orphan verdicts fail; empty and dangling skill directories warn; partial or empty wiring warns; an unreadable `docs/` fails; an unreadable doc or a failing `git log` warns.
**Evidence:** P1, P3, P4

## Claim 3: "Judged safe" table

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:60-67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the no-match behaviour of the listed places; does not establish their behaviour on unreadable files.
**Legibility-target:** for-orchestrator-synthesis

I read each place. Examples: `bare_entries="$(… || true)"` (`scripts/health-check.sh:224-225`), `{ grep … || true; }` (`:262`), `wait -n || true` (`:595`).
**Evidence:** `scripts/health-check.sh:184`, `:223-226`, `:262`, `:457`, `:595-613`, `:1025-1052`, `:1098-1120`

## Claim 4: "Can still end the run, but not silently … a `hooks/wiring.json` that is not JSON or cannot be read …"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:69`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wiring, skill-file, instruction-file and repeated-field entries; does not establish the "about 12 KB" threshold or the failing `date`, `rm`, `cat` and `sort` entries by execution.
**Legibility-target:** for-author

"Not silently" holds in every case I ran. The list is one input short: **valid JSON of the wrong shape** also ends the run. `[]` and `{"permissions":{"deny":true}}` both exit 5 at `want_deny=$(jq -r '.permissions.deny // [] | length' "$wiring")` (`scripts/health-check.sh:758`). jq's error and the trap line are printed.
Precise version: "is not JSON, has another shape than expected, or cannot be read". The `head -1` race is real: 221 of 300 calls returned 141 on a 30 KB frontmatter.
**Evidence:** P3 (`8b array`, `8b deny-bool`, `8b notjson`, `8b unreadable wiring`, `1 unreadable skill`), P12, P13

## Claim 5a: "`main` sets an `EXIT` trap that prints `✗ The run stopped early, in "<check>"` unless the summary was reached, for an error or a signal"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:71`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an error, TERM, HUP, USR1, a killed child, and INT or TERM to the group; does not establish anything for errors before `main` sets the trap.
**Legibility-target:** for-orchestrator-synthesis

Each of these printed the line. INT or QUIT sent to the run process alone, while it waits for a child, does not end it: it carried on (cases b2, k).
**Evidence:** P1, P2; `scripts/health-check.sh:1199-1206`

## Claim 5b: "Two cases stay silent: a SIGKILL of a run that took no lock (`HEALTH_CHECK_LOCK_HELD=1`), and a signal to the waiting process alone"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:71`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of silent cases; does not dispute the two that are named, both of which reproduce.
**Legibility-target:** for-author

There is a third: **a SIGKILL that reaches the waiting process too**, such as one sent to the whole process group. The run had taken the lock, yet the output ends at the section header with neither line (case d). `take_lock` cannot report because it is dead as well.
The parenthesis is also too narrow. A run outside a git repository takes no lock either (`… --git-common-dir 2>/dev/null)" || return 0`, `scripts/health-check.sh:1175`), and its SIGKILL is silent (case f).
Fix: list three cases, and say "took no lock (`HEALTH_CHECK_LOCK_HELD=1`, or outside a git repository)".
**Evidence:** P2 cases d, e, f, h

## Claim 6a: "a symlinked shell file or directory is not seen by check 6 or `run-tests.sh`" (for a symlinked `.bats` file and `run-tests.sh`)

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:140`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a symlinked `.bats` file under `test/`; the rest of the bullet is Claim 6b.
**Legibility-target:** for-author

`run-tests.sh` does see it. Its listing has no `-type f`: `find "$TEST_DIR" -name '*.bats' -print0` (`scripts/run-tests.sh:269`). A symlinked suite ran (`ok 3 from symlink`). A dangling `.bats` symlink stops the run by name: "listed, but gone or out of reach: …/lnk.bats".
Fix: "a symlinked shell file is not seen by check 6, and a symlinked directory by neither".
**Evidence:** P5

## Claim 6b: The rest of the symlink bullet

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers dangling links in `skills/` and `fixtures/`, a symlinked `.sh` in check 6, a symlinked directory in `run-tests.sh`, and "no symlink today"; `workflows/`, `hooks/` and `docs/spikes/` were only read.
**Legibility-target:** for-orchestrator-synthesis

All were skipped without a word. Check 4 still printed `✓ quote: all fixtures have verdicts and vice versa` with a dangling fixture. `find . -type l` in the worktree lists nothing.
**Evidence:** P3, P5, P6

## Claim 7: "check 11 calls a doc fresh when a path it lists never existed, or has neither a `/` nor a `.` in it"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:141`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which "Relevant paths" and dates give a false "fresh"; does not claim that a doc in the repo is misreported today (all 7 read STALE).
**Legibility-target:** for-author

What it says is true, but it leaves out silent false "fresh" results. In a fixture whose files all have a commit after the date, these printed `✓ … fresh (no changes to tracked paths since …)`:
- **`scripts/` beside another path.** A top-level directory with a trailing slash has a `/`, but the pattern `[A-Za-z0-9_.-]*[/.][A-Za-z0-9_./-]*[A-Za-z0-9_/]` (`scripts/health-check.sh:883`) needs a character after it, so the path is dropped. Alone, it gives "missing freshness fields".
- **`src/*.sh`**, which is cut to `.sh`, and a path with a space in it.
- **An impossible date** such as `2026-99-99`. The check tests only the format (`:892`).

`guides/doc-freshness.md:41` tells authors to use "file paths or directory globs", so these inputs are documented usage. All of this predates the branch.
**Evidence:** P4 docs 02, 03, 04, 05, 08

## Claim 8: "`FILE` arguments and `--resume` … behave as before. `--failed` lists the files too, so it now also refuses when that fails"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three modes with a locked directory under `test/`; `--resume` was run only on an already complete log.
**Legibility-target:** for-orchestrator-synthesis

With the locked directory, `--failed` exits 1 with the listing error, `--resume` reaches its own logic (exit 0), and a FILE runs.
**Evidence:** P5; `scripts/run-tests.sh:248-284`

## Claim 9: Lint choice: "changing directory for the whole script would break a relative `TMPDIR`"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a relative `TMPDIR` working with the subshell `cd`; the breakage of the rejected design was only reasoned from the code.
**Legibility-target:** for-orchestrator-synthesis

The redirect `>"$out/$i"` sits outside the subshell (`scripts/health-check.sh:604-605`), so a relative `$out` still resolves. A run with `TMPDIR=tmprel` linted correctly.
**Evidence:** P6

## Claim 10: "All fifteen new cases fail on the old scripts (b63f3ec1) and pass on the new"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:97`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 12 health-check and 3 run-tests cases; does not establish that every later assertion in each case also fails on old code, since bats stops at the first.
**Legibility-target:** for-orchestrator-synthesis

New: all 15 `ok`. Old: all 15 `not ok`. The 4 older cases caught by the same filter pass on both.
**Evidence:** P1

## Claim 11: The "On the old code" column

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:101-112`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row's first failing observation; does not cover later loop iterations within a case.
**Legibility-target:** for-author

Every row matches except part of line 107, "No message, or a pass". For "gate 4: no fixtures/" the old script printed `✗ No fixtures found under test/skills/, so none were checked` with `FAIL=1`, because the orphan is the only skill directory in that fixture. The new test still separates old from new by its message.
Precise version: "No message about it, or a pass".
**Evidence:** P1 (`G/log/hc-oldt.txt`, case 12)

## Claim 12: Lint from `/`, hermeticity-lint exit 0, confine-tests exit 3

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:114-116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the new lint over the whole repo from two directories; the old lint's failure was reproduced by running its shellcheck command on the named file, not the whole old check.
**Legibility-target:** for-orchestrator-synthesis

The two new outputs are identical (`cmp` exit 0, `FAIL=0`). From `/`, shellcheck reports SC2034 in `sec-5bdee46-iter4-probes.sh`; from the root it reports nothing. The other two results match, quoted text included.
**Evidence:** P7, P9

## Claim 13: References: FP-129/147/174/182, dc6a65aed, `guides/README.md` line 23, "not an enforcement file"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:14`, `:93`, `:139`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each reference exists and says what is claimed; does not assess whether the scripts should be enforcement files.
**Legibility-target:** for-orchestrator-synthesis

The FP entries match the shapes described. dc6a65aed removes `section "Workflow complexity"`. README line 23 still says "complexity warnings". `hooks/live-verify-gate.sh` names neither script (paraphrased — no quote available because the claim covers absence of a grep match).
**Evidence:** `docs/failure-patterns.md:271`, `:289`, `:316`, `:324`; `guides/README.md:23`

## Claim 14: The guide's loop "prints only the workflows over a budget"; research doc: "it prints nine"

**Location:** `guides/subtraction-checklist.md:189-201`; `docs/working/research-2026-12-23-health-check-silent-gaps.md:80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash and zsh from the repo root; does not cover a shell under `set -e`.
**Legibility-target:** for-orchestrator-synthesis

Both shells print the same nine workflows, each over 200 lines or 15 headers, and exit 0.
**Evidence:** P8

## Claim 15: Header: "so does a directory that check 1, 4, 6 or 11 (or the test runner of check 5) cannot read"; check 11 "only a directory it cannot read fails"

**Location:** `scripts/health-check.sh:11-14`, `:68-69`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the directories those checks read; check 6 was only read, and directories inside a tree-mode fixture are not covered.
**Legibility-target:** for-orchestrator-synthesis

Modes 000 and 444 fail checks 1 and 4 by name, and mode 000 fails check 11. Every other odd input in check 11 left `FAIL=0`.
**Evidence:** P1, P4, P5, P11; `scripts/health-check.sh:564-577`

## Claim 16: Header: a run ended by "an unexpected error or a signal … names the check it stopped in; after a SIGKILL it can only say that it was killed"

**Location:** `scripts/health-check.sh:14-16`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers errors and catchable signals (right) and SIGKILL (too strong).
**Legibility-target:** for-author

After a SIGKILL the "killed" line appears only when the waiting `take_lock` process survives. With no lock taken, or when the whole group is killed, nothing is said (P2 cases d, e, f).
Precise version: "after a SIGKILL at most the process that waits for it can say that it was killed".
**Evidence:** P2; `scripts/health-check.sh:1174-1175`, `:1194`

## Claim 17: `_readable_dir`'s comment

**Location:** `scripts/health-check.sh:98-101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the return value, the message, and the missing and below-a-locked-parent cases; does not establish that every caller checks the parent.
**Legibility-target:** for-orchestrator-synthesis

The test is `( ! -r "$1" || ! -x "$1" ) && -d "$1"` (`:103`), and `-d` is false for a missing directory or one below a locked parent. At 85bb55897 check 11 passed with `docs/` locked for exactly that reason; HEAD checks `docs` too.
Checks 1 and 11 test their parents. Check 4 does not test `test/`, but then finds nothing and fails with "No fixtures found" (read, not run).
**Evidence:** P1, P11

## Claim 18: Check 1's warning "no SKILL.md in this directory, so no skill was checked there"

**Location:** `scripts/health-check.sh:146`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers empty, nested, dangling, `odd.md/` and flat-only layouts; dangling directory links and dot-directories are not seen.
**Legibility-target:** for-orchestrator-synthesis

It named only directories without a usable `SKILL.md`. The false `*` warning of 85bb55897 is gone.
**Evidence:** P1, P3, P11

## Claim 19: Check 4's "all fixtures have verdicts and vice versa"

**Location:** `scripts/health-check.sh:400`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers verdict files in other spellings; the new messages at `:355` and `:388` are accurate. The line and both causes predate the branch.
**Legibility-target:** for-author

Two inputs still pass without a word, and neither is in the research doc:
- **A fixture named only in a comment.** The forward check is `grep -qF "\"$fixture_name\""` (`:378`), so `# "b.md" has none yet` counts as a verdict.
- **An orphan key in another spelling.** `EXPECTED_VERDICT['gone.md']` and `EXPECTED_VERDICT[gone2.md]` are not seen by the reverse grep (`:386`) when another entry matches.

A file that uses only the array form `( ["a.md"]=x )` now fails with "no EXPECTED_VERDICT["<fixture>"] entry found", which describes it correctly.
**Evidence:** P3, section `4` (`comment`, `quote`, `assoc`)

## Claim 20: "Run from the repo root, because -x looks for sourced files in the directory shellcheck starts in", and "could not start or did not finish (exit status: …)"

**Location:** `scripts/health-check.sh:602-605`, `:618`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers SIGKILL, SIGTERM and an unstartable binary; the `exit 125` branch (failed `cd`) was only read.
**Legibility-target:** for-orchestrator-synthesis

Stubs gave 137, 143 and 127, each reported as a failure per file. The result is the same from four starting directories, one with its own `lib/v.sh`.
**Evidence:** P1, P6, P7

## Claim 21: "could not read every hook command in hooks/wiring.json, so not all were compared"

**Location:** `scripts/health-check.sh:731`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message on partial, invalid and empty wiring; that it warns instead of passing is right.
**Legibility-target:** for-author

It is true when jq fails. It is also printed when jq succeeds and there are no commands: `[[ -n "$unread" || -z "$commands" ]]` (`:729`). For `{"hooks":{}}` everything was read, and nothing was there to compare.
Precise version: "found no hook command in hooks/wiring.json, or could not read them all".
**Evidence:** P3 (`empty-hooks-read-fully`, `empty-file`)

## Claim 22: Check 11's new warnings: "cannot be read …", "git log failed for its tracked paths …", and the comment "One that cannot be read is, below"

**Location:** `scripts/health-check.sh:853-855`, `:869`, `:905`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unreadable spike and thoughts docs, a stubbed failing git and a path outside the repo; git's own reason is not shown.
**Legibility-target:** for-orchestrator-synthesis

Each printed the stated warning, was not counted as fresh, and the run went on.
**Evidence:** P1, P4

## Claim 23: Summary: "Freshness: N checked, N fresh, N stale, N missing fields"

**Location:** `scripts/health-check.sh:923`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts' arithmetic; false "fresh" verdicts are Claim 7.
**Legibility-target:** for-author

`checked` = fresh + stale is right, and moving the increment below `git log` keeps failures out of it. Two gaps:
- **Unreadable docs and `git log` failures are in no count.** P4 had 11 candidate docs, and the summary adds up to 9 (8 checked + 1 missing). Their warnings are the only trace.
- **A malformed date counts as "missing fields"** (`:893-894`). This predates the branch, and the new test pins it.

**Evidence:** P1, P4

## Claim 24: `take_lock` comment: "a finished run exits 0 or 1, one that stops early with the failing command's status"; what takes a lock

**Location:** `scripts/health-check.sh:1164-1171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exit statuses and the no-lock conditions; a command that itself fails with 75 would be read as "held elsewhere", and waiting on a held lock was not tested.
**Legibility-target:** for-orchestrator-synthesis

Early stops left with the failing tool's status (2, 4, 5). Outside git no lock is taken.
**Evidence:** P2, P3; `scripts/health-check.sh:1174-1195`, `:1232`

## Claim 25: "A status above 128 means a signal; after a SIGKILL nothing else says so", and the line it prints

**Location:** `scripts/health-check.sh:1193-1194`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers KILL, TERM, HUP and USR1 to the run, and a killed child, all through flock; does not cover signals that also hit the waiting process, or only flock.
**Legibility-target:** for-orchestrator-synthesis

Statuses 137, 143, 129 and 138 pass through flock, and the line is printed. On SIGINT or SIGTERM to the whole group (Ctrl-C) the waiter dies too, so only the trap line appears.
Residue: if flock alone is SIGKILLed, the line says "was killed … not every check ran" while the run carries on (case g).
**Evidence:** P2

## Claim 26: `_stopped_early`: "names the check in which an error or a signal ended it"

**Location:** `scripts/health-check.sh:1198-1201`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers early stops, a normal pass, and subshells and background lint jobs in a full run; a normal run with failures was only read.
**Legibility-target:** for-orchestrator-synthesis

The full run (exit 0, hundreds of lint subshells) never prints the line. On a failing run `FINISHED=1` is set before `exit "$FAIL"` (`:1225-1232`), so it cannot print there either.
**Evidence:** P1, P2, P10

## Claim 27: Header: "When it cannot read a directory there it names it, runs no test and exits 1"

**Location:** `scripts/run-tests.sh:60-61`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers mode 000, and mode 444 with a suite inside, for a plain run, `--fast` and `--failed`; a mode-444 directory holding only a non-`.bats` file does not stop the run (no suite is missed).
**Legibility-target:** for-orchestrator-synthesis

Mode 000 is named through find's "Permission denied". Mode 444 is named through the path of the suite that cannot be reached. Both exit 1 with no test run.
**Evidence:** P1, P5

## Claim 28: Listing comment, the temp file's cleanup, and the status of `sort`

**Location:** `scripts/run-tests.sh:259-282`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the retries, deletions during the walk, a failing `sort`, and cleanup after success, failure, TERM, INT and HUP; the "moved file is missed" limit was only read.
**Legibility-target:** for-orchestrator-synthesis

No temp file was left in any case. A failing `sort` stops the run. In that case the text "Make each path below … readable" is followed by the line `sort failed`, which is not a path.
**Evidence:** P1, P5

## Claim 29: New test comments in `health-check.bats`

**Location:** `test/scripts/health-check.bats:557-1000`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comments on mode 444, `lib/v.sh`, "FAIL= is printed after the check", "jq stops at the entry without hooks" and "each once ended the whole run"; does not assess coverage.
**Legibility-target:** for-orchestrator-synthesis

The old and new outputs behave as each comment says.
**Evidence:** P1

## Claim 30: New test comments in `run-tests.bats`

**Location:** `test/scripts/run-tests.bats:225-283`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of the find failures (`1 0 0`) and the sort stub under both call forms.
**Legibility-target:** for-orchestrator-synthesis

The case passes on the assertion `1 0 0`. On the old code the stub leaves one file, which runs and passes.
**Evidence:** P1

## Claim 31: The four commit messages

**Location:** `21530923a`, `c1e83b4e6`, `85bb55897`, `ce1b38cae`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behavioural statements; does not cover "Confidence" lines or design reasons.
**Legibility-target:** for-orchestrator-synthesis

Two of ce1b38cae's three faults were reproduced at 85bb55897: the `*` warning, and the pass with `docs/` locked. The third (check 8 passing on a partly read file) was not rerun at that commit. "The test stub for sort now fails the old call too" holds.
**Evidence:** P1, P11

---

## Claims Requiring Attention

### Incorrect
- **Claim 5b** (`docs/working/research-2026-12-23-health-check-silent-gaps.md:71`): a third case is silent, a SIGKILL that also reaches the waiting process (the whole group). "Took no lock" also includes runs outside a git repository.
- **Claim 6a** (`docs/working/research-2026-12-23-health-check-silent-gaps.md:140`): `run-tests.sh` does run a symlinked `.bats` file, and fails by name on a dangling one. Only symlinked directories are skipped.

### Stale
- None.

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-23-health-check-silent-gaps.md:69`): add valid JSON of the wrong shape in `hooks/wiring.json`.
- **Claim 7** (`docs/working/research-2026-12-23-health-check-silent-gaps.md:141`): add a top-level `dir/`, globs, paths with a space, and impossible dates. All read as fresh.
- **Claim 11** (`docs/working/research-2026-12-23-health-check-silent-gaps.md:107`): the old check 4 did print a failure in that case, for another reason.
- **Claim 16** (`scripts/health-check.sh:14-16`): after a SIGKILL the run may say nothing at all.
- **Claim 19** (`scripts/health-check.sh:400`): passes for a fixture named only in a comment, and for orphan keys spelled `['x']` or `[x]`. Older than the branch; not listed anywhere.
- **Claim 21** (`scripts/health-check.sh:731`): wrong reason when the file was read and holds no command.
- **Claim 23** (`scripts/health-check.sh:923`): unreadable docs and `git log` failures are in no count.

### Unverifiable
- None. Within Claim 4, the "about 12 KB" threshold was not tested; the race was seen at 30 KB.

## Goal-Alignment Note

- **Success criterion restated:** a report in the skill's format, `Commit: ce1b38ca` at the top, every claim with Verdict, Confidence, Verification mode, Scope and Legibility-target, ending with this note.
- **Answered:** all six points of the brief.
  1. The section's rows hold. Not listed there: wrong-shape wiring JSON (ends the run, not silently), and the silent skips in Claims 7 and 19.
  2. The trap and the `take_lock` line work for errors and catchable signals, also through flock. The SIGKILL wording is too strong in two places (Claims 5b, 16).
  3. The new messages are right except check 8's on an empty file. Check 11's counts leave out what it could not compare.
  4. `run-tests.sh` does what its header and comment say.
  5. The lint's starting directory and the killed or unstartable statuses are right.
  6. The guide works in bash and zsh, and nine and fifteen are right. One cell of the old-code column is loose.
- **Out of scope:** code quality, `scripts/lib/`, the full test suite, a full run of check 5, and waiting on a held lock.
- **Not run:** a hook refused my first check 8 probe because it wrote a fixture `settings.json`. I dropped that part and used the live config read-only, so an invalid or unreadable `settings.json` was not tested.
- **Escalate:** nothing blocks on correctness. For the author: fix the text in Claims 5b and 6a, and decide whether Claims 7 and 19 go into "For the dev cycle". Both predate the branch, but both are silent skips, which is this branch's subject.
- **State left behind:** the worktree is unchanged and no probe process is running. Fixtures and logs are in G.
