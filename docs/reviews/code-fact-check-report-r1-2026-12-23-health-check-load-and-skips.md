Commit: fd37b562

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-load-and-skips
**Scope:** `git diff main...HEAD` (525aa083..fd37b562), without the review files in docs/reviews/, plus the three commit messages
**Checked:** 2026-12-23
**Total claims checked:** 28
**Summary:** 22 verified, 3 mostly accurate, 0 stale, 0 incorrect, 3 unverifiable

**Executed runs.** P1 to P5 below are `bash pN.sh`, run in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr1/` (the script changes into it) on archives of fd37b562 (`new`) and 525aa083 (`old`); script `pN.sh` and raw output `pN.out` are in that directory. The exit code of each checked command is in the output. Ended (UTC): P1 22:35:14, P2 22:35:38, P3 22:36:17, P4 22:44:45, P5 22:40:17. The machine was under heavy load, as other sessions were running. No claim matches an entry of `docs/reviews/hallucination-patterns.md`, and none is added.

---

## Claim 1: "hypothesis logs, a count of workflow size, and usage reports"
**Location:** guides/README.md:23
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named sources; does not establish that the checklist's commands still work.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `guides/subtraction-checklist.md` has `### 1. Hypothesis log`, `### 2. Workflow size`, `### 3. Skill usage report`; the old wording "complexity warnings" matches none of them
## Claim 2: "In a glob, `*` also matches across `/` ... It reads the `Relevant paths:` line only, takes the words ... (list `Makefile` as `./Makefile`)"
**Location:** guides/doc-freshness.md:41, guides/doc-freshness.md:62
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers word selection, `./Makefile`, and globs in git; does not establish "never tracked" (Claim 3) or `[ab]` globs (Claim 24).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P2: `**/a.sh` and `src/*.sh` match, the latter also `src/sub/b.sh`; `./Makefile` is checked, `Makefile` reads as missing; `scripts/health-check.sh:928` `grep -oE '[A-Za-z0-9_./*?-]+'`
## Claim 3: "a listed path or glob that git never tracked / matches nothing git tracks or ever tracked"
**Location:** scripts/health-check.sh:70-71, scripts/health-check.sh:1015, guides/doc-freshness.md:62
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the lookup consults; does not establish how often a doc lists a path that exists only on another branch.
**Legibility-target:** for-author
The lookup covers the index and the history of HEAD only: `ls-files -- "$path"`, then `log -1 --full-history --format=%h -- "$path"` with no `--all` (scripts/health-check.sh:1010-1011). A file committed on another local branch is reported as never tracked. The code comment at :1004 is precise ("neither the index nor this branch's history"); the header, printed warning and guide are not. Precise version: "that is neither tracked nor in this branch's history". The header also omits that paths in parentheses are not named; the guide says so.
**Evidence:** P2, line `other.md: lists onlyother.txt, which matches nothing git tracks or ever tracked`; `scripts/health-check.sh:1010-1011`
## Claim 4: "A red set also prints how loaded the machine was when its tests failed; that is for the reader's triage and changes no verdict"
**Location:** scripts/health-check.sh:60-63, scripts/health-check.sh:514-523
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers red and green sets, FAIL and the printed wording; does not establish a failure-time reading when no `failed` line is logged (then an after-run reading is printed, and labelled so).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P3 (two readings, FAIL=1; failed `setup_file` prints "No failed test was seen in a run log"), P4 `new` (green set prints none, FAIL=0); only `fail()` sets FAIL (scripts/health-check.sh:99)
## Claim 5: "a date that is no real day (soft warning; only a directory it cannot read fails)"
**Location:** scripts/health-check.sh:70-72, scripts/health-check.sh:987
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers invalid days and FAIL staying 0; does not establish that future dates are caught (2099-01-01 reads as fresh, as the research doc says).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P2: `noday.md: 'Last verified' is not a valid date: 2021-02-30`, FAIL=0; the only `fail` reached from check 11 is in `_readable_dir` (scripts/health-check.sh:107-113) (read whole)
## Claim 6: "Where the load is read ... the share of time in which some thread waited for a CPU ... the load now, in two lines ... The state follows the last ")""
**Location:** scripts/health-check.sh:448-464
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers parsing, missing files and odd thread names here; does not establish behaviour outside a container (Claim 7).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P3 `readings`: printed 68.26/58.92 and 80.50/73.11, equal to the `some` lines of the two pressure files; P4 case 2 (`7 (a) S b) R` counts, `8 (R x) S` does not; missing files are named)
## Claim 7: "Outside a container both describe the machine"
**Location:** scripts/health-check.sh:463-464
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the code reading `/sys/fs/cgroup/cpu.pressure`; does not establish what that file holds, or whether it exists, on a host.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:450`; blocker: only this container is available. To verify: run `_load_reading` on the host and compare the two lines
## Claim 8: "adds a reading to <dir>/load when the newest run log holds more failed tests than at the last call, up to three readings. The first call only notes what is there ... whole, or not at all"
**Location:** scripts/health-check.sh:480-493
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count, new-log, first-call and cap rules, and `seen` being replaced by rename (read, not killed mid-write); does not establish the same for `load`, which is appended to.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P5 `_note_load rules`: an old failure gives no reading, five new ones give three; `scripts/health-check.sh:493` `echo ... >"$1/seen.new" && mv "$1/seen.new" "$1/seen"`
## Claim 9: "bats writes a test's line as the test ends, also under --jobs, where its output comes much later"
**Location:** scripts/health-check.sh:482-483, docs/working/research-2026-12-23-health-check-load-and-skips.md:10-11
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2 with GNU parallel and `--no-parallelize-within-files`; does not establish it for other bats versions.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P3 `trace`: log lines grew 1, 2, 3, 4, 5 from 14:35:49 to 14:36:05 while results on output stayed 0 until 14:36:05
## Claim 10: "runs them with _note_load looking on, and returns the runner's status"
**Location:** scripts/health-check.sh:496-497
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers statuses 0 and 7; does not establish anything for a runner killed by a signal.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P3 `status`: `exit 7` gives 7, `true` gives 0
## Claim 11: "Ends by itself if this script is killed. Its output, and bats' own fd 3, are closed, so a reader of either does not wait for the last sleep"
**Location:** scripts/health-check.sh:503-504
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a KILL of the script with readers on stdout and fd 3; does not establish that nothing at all remains: the loop, or its `sleep` child after a normal end, can live up to LOAD_POLL seconds more.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P3 `script killed` (reader done in the second of the kill; watcher gone at the 4.5 s look with LOAD_POLL=3) and P5 `fd 3 reader`; stdout and stderr go to /dev/null rather than being closed, same effect
## Claim 12: "TERM may be ignored, by inheritance / With the loop stopped by TERM instead of KILL, the second case is killed at its time limit and fails"
**Location:** scripts/health-check.sh:508, docs/working/research-2026-12-23-health-check-load-and-skips.md:72, docs/working/research-2026-12-23-health-check-load-and-skips.md:89
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers KILL ending the loop where TERM is ignored, and the hang with TERM; does not establish that only the second case fails (the first fails too).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P3 `TERM ignored` (KILL version returns in 1 s); P4 `term`: cases 1 and 2 `not ok`, no output after the section title; P5: TERM version still hung after 12 s
## Claim 13: "Accepts the three spellings the docs use ... Keeps a "*" in the value / the path-like words of the field on stdin ... less a closing "." or "-""
**Location:** scripts/health-check.sh:902-904, scripts/health-check.sh:923-926
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three spellings, fences and word selection; does not establish a value beginning with `*` straight after the colon with no blank, whose leading stars are dropped.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P2 `_listed_paths` (`a/ x.y _/ src/*.p? ./Makefile a.b` kept; `foo. b- */ ** fo? . / -.-` dropped, rc 0 also on empty input); `sp1.md`, `fence.md`, `star.md`
## Claim 14: "A path in neither the index nor this branch's history cannot make the doc stale, so it is named, and the doc is not called fresh. A word in (plain) parentheses ... is not named"
**Location:** scripts/health-check.sh:1004-1006
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked, staged-only, deleted, side-branch-deleted and never-tracked paths, `dir/`, globs, and git failing in either lookup under `set -e`; does not establish nested parentheses.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P2: `typo.md` named and not fresh; `quiet.md`, `side.md`, `staged.md` fresh; failing `ls-files` or `--full-history` gives "git could not look up the listed path", and the run goes on, FAIL=0
## Claim 15: "one with no tag, or with any other category, fails the run before a test starts / Any other category would run under neither --fast nor --slow"
**Location:** scripts/run-tests.sh:3-4, scripts/run-tests.sh:398
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers full runs with all three flags; does not establish anything for files outside the selection when FILE or --resume narrows it.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P5 `old/new runner on fsat`: old runs `typo.bats` only under --all, new exits 1 with no plan line for each flag; P4 `new` run-tests case ok; the untagged branch (`scripts/run-tests.sh:394-397`, `:409-415`) returns 1 the same way
## Claim 16: "Each new case fails on the old scripts (525aa083) and passes on the new"
**Location:** docs/working/research-2026-12-23-health-check-load-and-skips.md:79-86
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four cases and the "On the old code" column; does not establish the rest of either test file.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P4: `new` 4 of 4 ok; `mix` (old scripts, new tests) 4 of 4 not ok, with the output the table gives (`dir.md: missing`, `glob.md: fresh`, `typo.md: fresh`, `noday.md: STALE ... since 2021-02-30`)
## Claim 17: "with stub load files in $LOAD ... / A failed test in the log of an earlier run is not this run's / lowers the load only once the failure's reading is there / A deleted path was tracked once"
**Location:** test/scripts/health-check.bats:368-370, test/scripts/health-check.bats:384, test/scripts/health-check.bats:395, test/scripts/health-check.bats:969
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixtures as run; does not establish the "only once" if no reading appears within the runner's 200 tries (it then goes on, and the case fails).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P4 `new`; `test/scripts/health-check.bats:385` writes the earlier log, `test/scripts/health-check.bats:398` is the wait loop, `gone.sh` is committed and then removed
## Claim 18: "/proc/pressure/cpu is system-wide also inside a container ... so `fsat` matched only `--all` ... Check 11 dropped a bare `dir/`, removed every `*`"
**Location:** docs/working/research-2026-12-23-health-check-load-and-skips.md:12-14
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the two scopes differing here and the old scripts' behaviour; does not establish the figures 57 and 1435, a past moment.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P3 `readings` (container 188 threads listed, loadavg 2236 total; 68% against 80% pressure); P2 `old`; P5 `old`; base `gsub(/[*`]/, "", line)` before the value is read
## Claim 19: "change no verdict and nothing retries ... The seven docs here give the same seven lines, with the same counts, as before ... `scripts/lib/` is not edited"
**Location:** docs/working/research-2026-12-23-health-check-load-and-skips.md:18-21
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven docs at this commit; does not establish equal results for docs using `dir/`, globs or bad dates, which change on purpose.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P1 `old`/`new`: identical output (`SAME`), 7 checked, 7 stale; `git diff --stat 525aa083 fd37b562 -- scripts/lib` is empty (paraphrased — no quote available because the claim covers absence of a change)
## Claim 20a: "a background loop looks at the newest run log every 2 s ... for the first three such looks ... at most about 2 s late ... printed only when the set is red"
**Location:** docs/working/research-2026-12-23-health-check-load-and-skips.md:54
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all of the paragraph but the closing look (Claim 20b); does not establish the delay on a machine too busy to schedule the loop, which the doc excepts.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P3: second failure logged 14:35:57.0, reading 14:35:57; P5 (three readings of five); `scripts/health-check.sh:450` `LOAD_POLL=2`
## Claim 20b: "One more look follows the end of the set"
**Location:** docs/working/research-2026-12-23-health-check-load-and-skips.md:54
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers when the closing look runs; does not establish any effect on output (none: readings of a green set are never printed).
**Legibility-target:** for-author
The look follows only a red set: `(( rc == 0 )) || _note_load "$dir"   # a failure since the last look` (scripts/health-check.sh:510). Precise version: "One more look follows the end of a red set."
**Evidence:** `scripts/health-check.sh:510`
## Claim 21: "Which unknown paths are named ... Paths inside parentheses still count for staleness ... counts under "missing fields" ... the default leaves out a file that was added and deleted on a merged side branch"
**Location:** docs/working/research-2026-12-23-health-check-load-and-skips.md:58-61
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated behaviour; does not establish the design reasons.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P2: `paren.md` STALE through `(src/a.sh)`; `eg.md: lists e.g`; first line: default log finds nothing for `sidefile.txt`, `--full-history` finds a commit
## Claim 22: "With the real `run-tests.sh`, bats and load files, in a throwaway repo with two failing tests 6 s apart: two readings, 6 s apart, before the end of the run"
**Location:** docs/working/research-2026-12-23-health-check-load-and-skips.md:88
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a re-run of the same set-up; does not establish the author's own run.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P3: readings at 14:35:51 and 14:35:57, run ended 14:36:05
## Claim 23: "hermeticity-lint --root .: exit 0 / confine-tests.sh --probe: exit 3 / about 260 changed lines outside `docs/` / names two scripts that source it; `scripts/health-check.sh` is now a third"
**Location:** docs/working/research-2026-12-23-health-check-load-and-skips.md:90-91, docs/working/research-2026-12-23-health-check-load-and-skips.md:111-112
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exit codes, the quoted message, the count (264) and the sourcing scripts; does not establish hermeticity itself.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P1 `lint`, `size`, `sourcers`; `scripts/lib/run-log.sh:3-4` "sourced by it and by scripts/test-run-report.sh"
## Claim 24: "check 11 still does not see ... a `[ab]` glob"
**Location:** docs/working/research-2026-12-23-health-check-load-and-skips.md:113
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `[ab]` item; the other items of the sentence (wrapped line, `Makefile`, future date, "No doc here has one") hold; does not establish other bracket forms.
**Legibility-target:** for-author
It is not ignored but read as pieces: the word pattern `'[A-Za-z0-9_./*?-]+'` (scripts/health-check.sh:928) has no brackets, so `src/[ab].sh` becomes `src/` and `.sh`. The doc gets a warning about `.sh`, which it does not list, and its staleness follows all of `src/`. Precise version: "splits a `[ab]` glob into pieces and may warn about one".
**Evidence:** P2, lines `brack.md: lists .sh, which matches nothing git tracks or ever tracked` and `brack.md: STALE`; P1 `fields`
## Claim 25: "Load averages in `/proc/loadavg` also count threads waiting for the disk"
**Location:** docs/working/research-2026-12-23-health-check-load-and-skips.md:30
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing in this repo; does not establish the kernel's rule, which the doc itself marks as from memory.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:30`; blocker: no web access and no kernel source or manual page here. To verify: proc(5), `/proc/loadavg`
## Claim 26: "Every item of the brief is done, item 3 included / A1 to A4, C1 to C3 of the rubric / the fix-drift check's one finding"
**Location:** docs/working/research-2026-12-23-health-check-load-and-skips.md:111, commits b18bbfb4 and fd37b562
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing about the build brief or the rubric's row numbers; does not establish any mismatch.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** commit bodies; blocker: the build brief was not supplied and reading this branch's other review files was ruled out. To verify: compare the rubric rows with `git show b18bbfb4`
## Claim 27: "Commit bodies: the watcher is stopped with KILL, its state file is replaced whole, check 11 keeps a glob's closing "?" and walks history only for a path the index lacks; Size: 264 code lines; `timeout` sent TERM, which the case itself ignores"
**Location:** commits d4e152b5, b18bbfb4, fd37b562
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the code statements of the three messages; does not establish their references to the rubric (Claim 26).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** P1 `b18 diff` and `size` (264 at b18bbfb4 by step 1a's count); P5: `timeout 3` with TERM did not end the hung run, KILL did; `q.md` with `src/a.s?` is STALE in P2
## Claims Requiring Attention
### Incorrect
None.
### Stale
None.
### Mostly Accurate
- **Claim 3** (scripts/health-check.sh:70-71, scripts/health-check.sh:1015, guides/doc-freshness.md:62): "never tracked" means neither in the index nor in this branch's history; a file on another branch is warned about.
- **Claim 20b** (docs/working/research-2026-12-23-health-check-load-and-skips.md:54): the closing look runs only after a red set.
- **Claim 24** (docs/working/research-2026-12-23-health-check-load-and-skips.md:113): a `[ab]` glob is split into pieces, one of which may be warned about.
### Unverifiable
- **Claim 7** (scripts/health-check.sh:463-464): needs a run on the host.
- **Claim 25** (docs/working/research-2026-12-23-health-check-load-and-skips.md:30): needs proc(5) or the kernel source.
- **Claim 26** (docs/working/research-2026-12-23-health-check-load-and-skips.md:111, commits b18bbfb4 and fd37b562): needs the build brief and the rubric.

## Goal-Alignment Note
- **Success criterion:** a report saved to the given output path, structured per the code-fact-check skill.
- **Answered:** all seven groups of the brief, by running the code where possible, real bats with --jobs included.
- **Out of scope:** code quality, the other reviews of this branch, `scripts/lib/`, and the full health check.
- **Escalate:** nothing blocking. Claim 3 is the only one a user of the check sees, in a printed warning.
