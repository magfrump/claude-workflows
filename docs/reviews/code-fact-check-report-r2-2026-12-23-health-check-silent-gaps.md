Commit: ce1b38ca

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-silent-gaps (branch fix/health-check-silent-gaps)
**Scope:** main...HEAD: comments, script headers, printed messages, research doc, guide, test comments, 4 commit messages
**Checked:** 2026-12-23
**Total claims checked:** 30 (26 numbered, four of them split in two)
**Summary:** 24 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

The hallucination log was read, and no claim matches a logged pattern. The one Incorrect claim is a wrong scope statement, not a fabrication, so it needs no new log entry. The branch checkout was not changed.

## Inputs not listed in the research doc (brief item 1)

- **G1, a real silent skip.** A `.bats` file with a mistyped category (`# @category fsat`), or a trailing space (`fast `), is run by neither `--fast` nor `--slow`.
  - Check 5 uses exactly those two flags. Both exit 0 and nothing names the file (R3, Claim 22).
  - The behaviour is older than this branch. All 143 suites are tagged correctly today, so nothing is hidden now.
- **G2, tiny.** A `wiring.json` entry whose `command` is `""` is dropped by `[[ -n "$cmd" ]] || continue`. The check still passes: 10 entries, "9 wired hook command(s), all targets present" (R4).
- **G3, tiny.** A `docs/thoughts/` doc that writes its fields as list items (`- Last verified: …`), or has only `Relevant paths`, is left out without a word (R1). The code comment says these docs opt in. No current doc has this shape.
- **Not silent, but wrong.** A future `Last verified` or `persona-last-sampled` date reads as fresh ("fresh (-12793 days…)", R1).

I found no input that ends the health check silently, apart from the signal cases in Claims 5b and 14.

## Execution log

All logs are under `L=/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-silent-gaps/g2/logs/`. The scripts are one level up, in `g2/`. "W" is the repo under review. Times are -08:00 on 2026-12-23.

| ID | Command | cwd | Exit | Time | Output |
|---|---|---|---|---|---|
| R1 | `bash g2/p1.sh g2 W` (input probes, old and new) | own temp dir | 0 | 12:55 | `L/p1.txt` |
| R2 | `bash g2/p2.sh g2 W` (signals and errors through the real `main`, `take_lock` and flock, with stub checks) | own temp dir | 0 | 12:53 | `L/p2.txt` |
| R3 | `bash g2/p3.sh g2 W` (run-tests.sh, symlinks, `head -1` race) | own temp dir | 0 | 12:54 | `L/p3.txt` |
| R4 | `bash g2/p4.sh g2 W` (commit claims, group kill, 26 FILE/--resume/--failed cases) | own temp dir, W | 0 | 12:56 | `L/p4.txt` |
| R5 | `bash g2/suite.sh g2` (new tests on old scripts, then new) | `g2/old`, `g2/new` | old 1/1, new 0/0 | 12:52–12:54 | `L/hc-old.txt`, `L/rt-old.txt`, `L/hc-new.txt`, `L/rt-new.txt` |
| R6 | `bash g2/lint.sh g2 W` (check 6 on this repo) | W, `/`, `/workspace` | 0 | 12:54–12:56 | `L/lint.out`, `L/lint-*.txt` |
| R7 | `check_hook_wiring` on 85bb55897 and HEAD, wiring readable only partway | temp dir | 0 | 12:57 | `L/p5.txt` |
| R8 | `bats -f 'gate 6: a\|gate 6: no temp\|gate 6: a directory' test/scripts/health-check.bats` | W | 0 (9 ok) | 12:57 | `L/hc-gate6.txt` |
| R9 | Guide loop under `bash -c` and `zsh -c`; `scripts/hermeticity-lint --root .`; `scripts/confine-tests.sh --probe` | W | 0; 0; 3 | about 12:52 | not saved to a file, seen in the tool output only |

---

## Claim 1: "Ended the run at a `grep` that found nothing. Fixed, each with a case" (four rows)

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:42-49`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four inputs on old and new code; does not establish that no other error can end a run.
**Legibility-target:** for-orchestrator-synthesis

On the old script each input stops before `FAIL=` is printed. On the new one the stated message appears and the run goes on. With an empty `fixtures/` the check now fails: `fail "$skill_name: no EXPECTED_VERDICT[\"<fixture>\"] entry found…` (`scripts/health-check.sh:388`).

**Evidence:** `scripts/health-check.sh:386-390`, R1, R5

---

## Claim 2: "Skipped or passed, though not checked … each has a case" (checks 4, 1, 8, 11)

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:51-58`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row, before and after; does not establish that the list is complete (see G1–G3).
**Legibility-target:** for-orchestrator-synthesis

Old: an unreadable thoughts doc gave a pass, an unreadable spike ended the run (rc 2), a failing `git log` read "fresh", and `{}` wiring gave "0 wired hook command(s), all targets present". New: the messages are as stated, and `docs/` in modes 000, 444 and 111 fails.

**Evidence:** `scripts/health-check.sh:143-147`, `:355`, `:729-732`, `:844-846`, `:869`, `:905`, R1, R4, R5

---

## Claim 3: "Judged safe" (table)

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:60-67`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each named place on no match; does not cover unreadable files, which the next paragraph of the doc handles.
**Legibility-target:** for-orchestrator-synthesis

Every named `grep` is in a condition or guarded, for example `{ grep -oE … "$file" || true; }` in `extract_workflows` and `| sort -u || true)"` in check 13. The rest is paraphrased — no quote available because it spans about 20 call sites, all read.

**Evidence:** `scripts/health-check.sh:137-420`, `:925-1125`

---

## Claim 4: "Can still end the run, but not silently … The one without its own message: a frontmatter field repeated so often that `head -1` stops reading … seen from about 12 KB"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:69`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unreadable skill, instruction and wiring files, non-JSON wiring, and the race; the `date`, `rm`, `cat` and `sort` failures were only read; 12 KB was not tested as a lower bound.
**Legibility-target:** for-orchestrator-synthesis

The race failed 58 of 200 runs at 12 KB, 182 at 60 KB and 200 at 200 KB, with empty stderr. The other executed cases each printed the tool's own error.

**Evidence:** `scripts/lib/md-utils.sh:27-35`, R1, R3

---

## Claim 5a: "`main` sets an `EXIT` trap that prints … for an error or a signal … `take_lock` … reports any exit status above 128"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:71`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers INT, TERM, HUP and KILL sent to the run, plus error exits; SIGQUIT, and a SIGINT that arrives while a child runs, do not end the run at all.
**Legibility-target:** for-orchestrator-synthesis

Through flock, the statuses 129, 130, 137, 141 and 143 were all reported.

**Evidence:** `scripts/health-check.sh:1193-1202`, R2

---

## Claim 5b: "Two cases stay silent: a SIGKILL of a run that took no lock …, and a signal to the waiting process alone"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:71`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Both named cases are real; the count of two is not exhaustive.
**Legibility-target:** for-author

There is a third case: a SIGKILL that reaches the run and the waiting process together, such as one sent to the process group. With the lock taken, the output stopped after the "BATS tests" header and nothing was said (rc -9). Precise version: add "a SIGKILL that also hits the waiting process".

**Evidence:** R2 (named cases), R4 (group kill)

---

## Claim 6: "The files linted, their order and the verdict lines stay the same when started in the repo root"; from `/` the old script fails one file and the new passes, "byte for byte"; from `/workspace` the old lint passes

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:18`, `:30`, `:114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers check 6 on this tree; does not cover the other checks from other directories.
**Legibility-target:** for-orchestrator-synthesis

Four of the five outputs have the same md5 (`cb25ce63…`): new from the root, new from `/`, old from the root and old from `/workspace`. Old from `/` differs by `✗ docs/reviews/execution-logs/sec-5bdee46-iter4-probes.sh`.

**Evidence:** `scripts/health-check.sh:602-606`, R6

---

## Claim 7: "FILE arguments and `--resume` … behave as before. `--failed` lists the files too, so it now also refuses when that fails. [tested]"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three with an unreadable directory present; no bats case covers `--failed` refusing, so "[tested]" can only mean a manual run.
**Legibility-target:** for-orchestrator-synthesis

With the directory locked (000, 444, 111), `--failed` exits 1 with the listing error. `--resume` and a named FILE work. The 26 related bats cases pass.

**Evidence:** `scripts/run-tests.sh:247-284`, R3, R4

---

## Claim 8a: "symlinks are still skipped without a word. A dangling one in `skills/`, `workflows/`, `hooks/`, `docs/spikes/` or a `fixtures/` directory is not seen … The repo has no symlink today"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Executed for `skills/`, `fixtures/` and `docs/thoughts/`; `workflows/`, `hooks/` and `docs/spikes/` were read only (same `-f` test). A dangling fixture that does have a verdict entry is reported ("fixture does not exist").
**Legibility-target:** for-orchestrator-synthesis

Without an entry, check 4 still says "all fixtures have verdicts and vice versa". No symlink was found in the tree or the git index.

**Evidence:** `scripts/health-check.sh:371-396`, R1

---

## Claim 8b: "a symlinked shell file or directory is not seen by check 6 or `run-tests.sh`"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:140`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Wrong for a symlinked `.bats` file in `run-tests.sh`; right for check 6 (file links executed, its `-type f` read) and for symlinked directories in `run-tests.sh`.
**Legibility-target:** for-author

The runner's listing has no `-type f`: `find "$TEST_DIR" -name '*.bats' -print0` (`scripts/run-tests.sh:269`). A live symlinked suite is listed and runs ("ok 2 linked ran"). A dangling one fails the whole run by name ("listed, but gone or out of reach: …/d.bats", exit 1). Fix: limit the `run-tests.sh` half to symlinked directories.

**Evidence:** `scripts/run-tests.sh:266-276`, R3

---

## Claim 9a: "check 11 calls a doc fresh when a path it lists never existed"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a path inside the repo; a path outside it makes `git log` fail and warns.
**Legibility-target:** for-orchestrator-synthesis

`Relevant paths: src/nope.sh` gave "✓ docs/spikes/nopath.md: fresh".

**Evidence:** `scripts/health-check.sh:898-918`, R1

---

## Claim 9b: "… or has neither a `/` nor a `.` in it"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:141`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** True only when the doc also lists a path that does contain a `/` or `.`.
**Legibility-target:** for-author

`Relevant paths: Makefile` alone gives "⚠ … missing freshness fields", not fresh. `Makefile, src/nope.sh` drops `Makefile` silently and reads fresh. Precise version: "ignores a path with neither, when another path is listed".

**Evidence:** `scripts/health-check.sh:880-887`, R1

---

## Claim 10: "All fifteen new cases fail on the old scripts (b63f3ec1) and pass on the new", with the "On the old code" column

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:97-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 15 (12 health-check, 3 run-tests) and each row's description; each old failure was seen at the case's first failing assertion only.
**Legibility-target:** for-orchestrator-synthesis

The old scripts gave 12 and 3 `not ok`, and the new scripts none. The deleted-file row matches too: `Error: Test file "…/gone.bats" does not exist`.

**Evidence:** `test/scripts/health-check.bats:634-995`, `test/scripts/run-tests.bats:226-281`, R5

---

## Claim 11: References and gate results (dc6a65aed, FP-129/147/174/182, H2, `guides/README.md` line 23, hermeticity-lint exit 0, confine-tests exit 3)

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:20`, `:34-38`, `:115-116`, `:139`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers existence, matching content and exit codes; does not re-check the FP entries' own refs.
**Legibility-target:** for-orchestrator-synthesis

dc6a65aed replaces `check_workflow_complexity`. README line 23 still says "complexity warnings". `confine-tests.sh --probe` prints the quoted refusal.

**Evidence:** `docs/failure-patterns.md:271`, `:289`, `:316`, `:324`, `docs/constraints.md:6`, `guides/README.md:23`, R9 (no saved output)

---

## Claim 12: "from the repo root; prints only the workflows over a budget"; "Run here, it prints nine"

**Location:** `guides/subtraction-checklist.md:42-52`; `docs/working/research-2026-12-23-health-check-silent-gaps.md:80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash and zsh on this tree; does not cover a repo with no `workflows/*.md`.
**Legibility-target:** for-orchestrator-synthesis

Both shells print the same nine lines, from `branch-strategy.md: 443 lines, 9 sections` to `user-testing-workflow.md: 490 lines, 22 sections`.

**Evidence:** `guides/subtraction-checklist.md:45-51`, R9 (no saved output)

---

## Claim 13: "so does a directory that check 1, 4, 6 or 11 (or the test runner of check 5) cannot read"; check 11: "only a directory it cannot read fails"

**Location:** `scripts/health-check.sh:11-14`, `:66-67`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the directories each check lists; pruned trees in check 6 are exempt by design, and checks 7 and 9 only warn, without naming the cause.
**Legibility-target:** for-orchestrator-synthesis

Modes 000 and 444 fail by name in checks 1, 4 and 11, and mode 111 also in check 11. The runner exits 1, which `fail "Fast BATS suites failed…"` turns into a failed gate.

**Evidence:** `scripts/health-check.sh:102-108`, `:470-474`, R1, R3, R4, R5, R8

---

## Claim 14: "A run that an unexpected error or a signal ends partway exits non-zero and names the check it stopped in; after a SIGKILL it can only say that it was killed."

**Location:** `scripts/health-check.sh:14-16`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The first half holds for errors and for INT, TERM and HUP; the SIGKILL half holds only when a separate lock holder survives.
**Legibility-target:** for-author

With `HEALTH_CHECK_LOCK_HELD=1`, or when the SIGKILL also hits the waiting process, nothing is said. Precise version: "after a SIGKILL, only the process waiting on the lock, if there is one and it survives, can say so".

**Evidence:** `scripts/health-check.sh:1172-1202`, R2, R4

---

## Claim 15: `_readable_dir`: "fails the running check, names the directory and returns 1 when it exists but cannot be listed or entered: a glob skips one without a word, or finds only part of it. One that is not there … is no error; nor is one below a directory that cannot be entered"

**Location:** `scripts/health-check.sh:98-101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers modes 000, 444 and 111; does not cover ACLs or root.
**Legibility-target:** for-orchestrator-synthesis

In mode 444 the glob `*` finds the names while `*/` finds nothing. With `test/` at 000, `test/skills` raises no unreadable error, and check 4 fails with "No fixtures found" instead.

**Evidence:** `scripts/health-check.sh:102-108`, R1, R4

---

## Claim 16: The new messages of checks 1, 4 and 11, and check 11's summary counts

**Location:** `scripts/health-check.sh:146`, `:355`, `:388`, `:869`, `:905`, `:925`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each message's trigger, and that checked = fresh + stale; docs that could not be read or compared are in no summary count, only in their own warnings.
**Legibility-target:** for-orchestrator-synthesis

A mixed fixture of 8 docs gave "6 checked, 3 fresh, 3 stale, 1 missing fields" plus one "git log failed" warning. An unreadable verdicts file also triggers "no EXPECTED_VERDICT … entry found", next to grep's own "Permission denied".

**Evidence:** `scripts/health-check.sh:866-925`, R1

---

## Claim 17: "could not read every hook command in hooks/wiring.json, so not all were compared"

**Location:** `scripts/health-check.sh:731`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `{}`, an empty file, invalid JSON, an unreadable file and a partial read; does not cover an empty `command` string, which is dropped silently (G2).
**Legibility-target:** for-orchestrator-synthesis

No pass for the commands is printed in any of these cases. For non-JSON or unreadable files the warning comes first, and the later `want_deny=$(jq …)` then ends the run with jq's error, as the doc says.

**Evidence:** `scripts/health-check.sh:726-768`, R1, R7

---

## Claim 18: "Run from the repo root, because -x looks for sourced files in the directory shellcheck starts in"; "the codes shellcheck itself exits with"

**Location:** `scripts/health-check.sh:602-606`, `:617-619`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the starting directory and the killed (137), unstartable (126/127) and no-status results; the `exit 125` branch was only read.
**Legibility-target:** for-orchestrator-synthesis

`exec` in the subshell keeps the lint's own status, so a kill still shows as "(exit status: 137)". Only `[1-4]` counts as a lint finding.

**Evidence:** `scripts/health-check.sh:592-621`, R6, R8

---

## Claim 19: "-E 75 marks "held elsewhere" (a finished run exits 0 or 1, one that stops early with the failing command's status)"

**Location:** `scripts/health-check.sh:1167-1171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 0, 1, 7, 141 and 143 through flock; does not cover a command that itself fails with 75, which would be taken for a held lock.
**Legibility-target:** for-orchestrator-synthesis

A command that failed with 7 gave rc 7 both with and without the lock.

**Evidence:** `scripts/health-check.sh:1172-1196`, R2

---

## Claim 20a: "A status above 128 means a signal; after a SIGKILL nothing else says so."

**Location:** `scripts/health-check.sh:1193`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers signals to the run or to a command in it, through flock; the line after a wait for the lock is the same code and was not run separately.
**Legibility-target:** for-orchestrator-synthesis

SIGKILL gives only this line. TERM, HUP and INT give the trap's line first, then this one. A Ctrl-C style SIGINT to the group gives only the trap's line, because the waiting process dies too.

**Evidence:** `scripts/health-check.sh:1186-1195`, R2

---

## Claim 20b: "The health check, or a command in it, was killed (exit status $rc): not every check ran"

**Location:** `scripts/health-check.sh:1194`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Right when the run or one of its commands is killed; wrong when only the `flock` process between them is killed.
**Legibility-target:** for-author

With `kill -KILL` on flock alone, the line was printed and rc was 137. The run itself went on, and about 4 s later "All checks passed." followed in the same output. This is rare. Precise version: "… or the flock that holds its lock, was killed: not every check may have run".

**Evidence:** `scripts/health-check.sh:1186-1195`, R2 (last block)

---

## Claim 21: "names the check in which an error or a signal ended it", and the trap's message

**Location:** `scripts/health-check.sh:1198-1206`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers errors, unset variables, signals, normal pass and fail, and subshells; it does not say that a child the run had started is still running.
**Legibility-target:** for-orchestrator-synthesis

A normal pass and a normal fail print no trap line. Failing subshells and background jobs do not trigger it.

**Evidence:** `scripts/health-check.sh:1199-1236`, R2

---

## Claim 22: "Each .bats file must contain a "# @category fast|slow" tag comment."

**Location:** `scripts/run-tests.sh:3` (and the comment above `untagged+=`, about `:391`)
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** A missing tag fails the run; a wrong value is not checked.
**Legibility-target:** for-author

Only an empty tag is refused. Any other value is just compared: `if [[ "$wanted" == "all" || "$tag" == "$wanted" ]]` (`scripts/run-tests.sh:398`). A suite tagged `fsat` with a failing test left `--fast` and `--slow` both at exit 0, unnamed. The line is unchanged by this branch, but it is the one silent skip that matters for the branch's goal (G1).

**Evidence:** `scripts/run-tests.sh:380-409`, R3

---

## Claim 23: "Without FILE or --resume, the runner lists the .bats files under test/. When it cannot read a directory there it names it, runs no test and exits 1."

**Location:** `scripts/run-tests.sh:60-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers modes 000, 444 and 111; in mode 444 it names the unreachable file in the directory, not the directory itself. An unreadable `test/` stops earlier, at sourcing `test/lib/hermetic-env.bash`.
**Legibility-target:** for-orchestrator-synthesis

Every mode exits 1 with "no test was run".

**Evidence:** `scripts/run-tests.sh:258-284`, R3

---

## Claim 24: Listing comment (three tries, as in check 6), temp file cleanup, status of `sort`

**Location:** `scripts/run-tests.sh:259-284`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers success, failure, a deletion, a failing sort, SIGTERM and a missing TMPDIR; the "file moved during the walk is missed" note was only read.
**Legibility-target:** for-orchestrator-synthesis

No temp file was left in any case, including SIGTERM during `find` (rc 143). A failing `sort` ends with "sort failed" and exit 1.

**Evidence:** `scripts/run-tests.sh:264-284`, R3, R5

---

## Claim 25: Test comments (starting directories, mode 444, jq stopping partway, `find` and `sort` stubs, "Not covered here: gate 9")

**Location:** `test/scripts/health-check.bats:408-409`, `:638-640`, `:652`, `:745`, `:877`, `:894`; `test/scripts/run-tests.bats:225`, `:247-248`, `:269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour each comment describes; does not judge coverage quality.
**Legibility-target:** for-orchestrator-synthesis

jq prints `bash /dev/null` and then fails with rc 5. The `find` log assertion "1 0 0" holds, so the directory failed try 1 and the deleted file failed try 2.

**Evidence:** `test/scripts/run-tests.bats:261-263`, R4, R5

---

## Claim 26: The four commit messages

**Location:** commits 21530923a, c1e83b4e6, 85bb55897, ce1b38cae
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated faults and fixes; "the second review pass found" is not checkable from the code.
**Legibility-target:** for-orchestrator-synthesis

On 85bb55897 all three faults that ce1b38ca names reproduce: `⚠ *: no SKILL.md`, a pass with `docs/` at 000, and "9 wired hook command(s), all targets present" after a jq error. HEAD fixes each. The changed `sort` stub does show the old fault: a partial run that passes.

**Evidence:** R4, R5, R7

---

## Claims Requiring Attention

### Incorrect
- **Claim 8b** (`docs/working/research-2026-12-23-health-check-silent-gaps.md:140`): `run-tests.sh` does see a symlinked `.bats` file. A live one runs, and a dangling one fails the run by name. Only symlinked directories are unseen.

### Stale
- None.

### Mostly Accurate
- **Claim 5b** (`docs/working/research-2026-12-23-health-check-silent-gaps.md:71`): add the third silent case, a SIGKILL that also hits the waiting process.
- **Claim 9b** (`docs/working/research-2026-12-23-health-check-silent-gaps.md:141`): a path with no `/` or `.` is ignored silently only when another path is listed; alone, it warns.
- **Claim 14** (`scripts/health-check.sh:14-16`): after a SIGKILL, something is said only if a lock-holding process exists and survives.
- **Claim 20b** (`scripts/health-check.sh:1194`): false when only `flock` is killed, because the run goes on and can pass.
- **Claim 22** (`scripts/run-tests.sh:3`): a mistyped category value is not refused; the suite is skipped by `--fast` and `--slow`.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion restated:** a report in the skill's format with `Commit: ce1b38ca` at the top, every claim carrying Verdict, Confidence, Verification mode, Scope and Legibility-target, covering the brief's six points.
- **Answered:** all six points.
  1. Table rows hold; three unlisted silent skips (G1–G3) and one wrong symlink statement.
  2. The trap and the kill line work through flock for INT, TERM, HUP and KILL, with the limits in 5b, 14 and 20b.
  3. The new messages and check 11's counts are right.
  4. The runner's cleanup, `sort` status, FILE, `--failed` and `--resume` behave as stated.
  5. The lint gives the same result from the root and `/`, and killed or unstartable lints are reported.
  6. The guide works in bash and zsh; nine workflows and fifteen cases are right.
- **Out of scope:** code quality, `scripts/lib/`, a full health check with check 5's real suites (not run, per the shared rules), and hostile inputs.
- **Escalate:** G1 (Claim 22) is the one to decide on: fix it here or list it under "For the dev cycle". It predates the branch and no file triggers it today. The rest are wording fixes.
