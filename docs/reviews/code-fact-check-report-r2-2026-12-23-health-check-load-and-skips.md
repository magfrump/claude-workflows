Commit: fd37b562

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-load-and-skips
**Scope:** `git diff main...HEAD` (base 525aa083), without `docs/reviews/`
**Checked:** 2026-12-23
**Total claims checked:** 25
**Summary:** 22 verified, 1 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`, and none is added.

## Executions

Scripts and output are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr2/`. `new/` is an export of HEAD, `old/` the same with both scripts from 525aa083. Times are 2026-12-23, UTC-8.

| ID | Command | cwd | Exit | Time | Output |
|---|---|---|---|---|---|
| E1 | `bash t.sh $S/new` (bats -f, the four new cases) | new/ | 0, 0 | 14:33 | new.log |
| E2 | `bash t.sh $S/old` (same cases, old scripts) | old/ | 1, 1 | 14:35 | old.log |
| E3 | `bash e2e.sh $S` (check 5, real runner and bats --jobs, two failing tests) | e2e/ | 0 (FAIL=1) | 14:38 | e2e.log |
| E4 | `bash fresh.sh $S` (check 11 on 20 spike docs in a throwaway repo, then without git) | fr/ | 0 | 14:39 | fresh.log |
| E5 | `bash hang.sh $S`; `bash mut3.sh $S/mut3`, both load cases, then the second alone (loop stopped by TERM, setup_file's full run stubbed) | hg/, mut3/ | 0, 137 (still hung until killed by hand at 135 s), 137 (at its 8 s limit); 137 (own 105 s limit, first case had failed), 1 | 14:40-14:47 | hang.log, mut3.log, mut3b.log |
| E6 | `git diff --numstat main...b18bbfb4 -- . ':!docs'` summed | worktree | 0 | 14:37 | not captured: sum 242 + 22 = 264, rerun to check |
| E7 | `bash watch.sh $S` (statuses, pipe, KILL, readings, unreadable files); check_doc_freshness, old and new, on the worktree | wt/, worktree | 0 | 14:37-14:39 | watch.log, fresh-old.log, fresh-new.log |
| E8 | `scripts/hermeticity-lint --root .`; `scripts/confine-tests.sh --probe` | worktree | 0; 3 | 14:37 | herm.log, conf.log |

---
## Claim 1: Commit messages: "264 code lines against main"; what each fix does; "with the hang put back the case hung as well ... now sends KILL, and the case fails"
**Location:** commits d4e152b5, b18bbfb4, fd37b562
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size (242 + 22 = 264 at b18bbfb4), the KILL stop, whole-file state write, closing "?", index-first lookup, and the hang with and without the KILL limit; does not cover the references in Claim 2.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E5, E6, `scripts/health-check.sh:493`, `:508`, `:929`, `:1010-1011`

## Claim 2: Commit messages: "A1 to A4, C1 to C3 of the rubric", "A5 ... stays", "the fix-drift check's one finding"
**Location:** commits b18bbfb4, fd37b562
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that such references are made; does not establish that the fixes match the rubric rows.
**Legibility-target:** for-orchestrator-synthesis

Paraphrased — no quote available because the brief forbids reading this branch's other reviews in `docs/reviews/`, where the rows are. Needed: comparing the messages with the rubric.
**Evidence:** commits b18bbfb4, fd37b562

## Claim 3: in-progress (built and tested, review next)
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:6`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the position the status line gives; does not judge whether "in-progress" itself is right (it is: this pass is running).
**Legibility-target:** for-author

The line reads `in-progress (built and tested, review next)` (docs/working/research-2026-12-23-health-check-load-and-skips.md:6). A first review has since run and its findings were fixed: the subject of b18bbfb4 ends "and close the first review's findings". Precise: first review done and fixed, second pass and full health check next.
**Evidence:** docs/working/research-2026-12-23-health-check-load-and-skips.md:6, commits b18bbfb4, fd37b562

## Claim 4: What exists: run order and --jobs output, one log line per test without a time, container and system-wide sources, the old tag and check 11 behaviour
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:10-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet, the old behaviour on 525aa083 scripts; does not reproduce the past figures "57 against 1435" (217 threads visible against 2181 now, same direction).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E2, E3, `scripts/run-tests.sh:382-420`

## Claim 5: Invariants: no verdict changes, nothing retries; seven docs give the same seven lines and counts; bad path or date stays a warning; scripts/lib/ not edited
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:18-21`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers old and new check 11 output on this repo (identical), stub red and green sets, FAIL=0 for bad paths and dates; does not cover a full health check run.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E1, E4, E7

## Claim 6: Failure-pattern grep, FP-174, FP-175, FP-182; "`*` in a git path also matches `/`"
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:29-38`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the stated grep returns all three entries, what they record, and both globs in git log and ls-files; does not check the load-average bullet beyond its own "from memory" tag.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E4, `docs/failure-patterns.md:316-324`

## Claim 7: Choice table and "How it works": looks every 2 s, first three rises, one more look at the end, read at most about 2 s late, printed only when red
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:44-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers option 5 as built, option 1 as fallback, option 4's held-back output, and the `--full-history` reason (default log empty, full history finds the file); does not test options 2 and 3, or lateness beyond the two failures timed.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E3, E4, E7, `scripts/health-check.sh:484-512`

## Claim 8: Failure and guard table: a case or mechanism for each
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:69-73`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named guard, including a loop that ends itself after the script is KILLed; does not mean no process is left: the loop's last `sleep` (at most 2 s) outlives the KILL with its output closed.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E5, E7, `test/scripts/health-check.bats:368-411`

## Claim 9: Each new case fails on the old scripts (525aa083) and passes on the new, with the stated old output
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:79-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four cases on both script versions, and each "On the old code" cell; does not cover the other cases of the two files.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E1, E2

## Claim 10: Real runner: two readings, 6 s apart, before the end of the run; loop stopped by TERM: the second case is killed at its time limit and fails
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:88-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a rerun of both (failures 6 s apart in the log, readings 7 s apart on a loaded machine, both before the output appeared); the first load case fails under the TERM mutation too, which the line does not say.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E3, E5

## Claim 11: hermeticity-lint exit 0; confine-tests --probe exit 3 with the quoted text; no enforcement file touched
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:75-91`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both exit codes, the quote, and that the gate's `enforcement` list matches no changed path; does not cover whether a pre-mortem was needed on other grounds.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E8, `hooks/live-verify-gate.sh:116`

## Claim 12: For the dev cycle: about 260 lines; run-log.sh's header names two sourcing scripts, health-check.sh is a third; what check 11 still does not see
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:111-113`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count, the header, and the wrapped line, `Makefile`, `[ab]` and future-date inputs; does not cover "every item of the brief is done" (the build brief was not in scope).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E4, E6, `scripts/lib/run-log.sh:2-4`

## Claim 13: using hypothesis logs, a count of workflow size, and usage reports
**Location:** `guides/README.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three evidence sources against the checklist's three headings; does not cover whether the dev cycle will run a rewritten version.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `guides/subtraction-checklist.md:19-70`

## Claim 14: In a glob, `*` also matches across `/`, as in `git log -- '<glob>'`
**Location:** `guides/doc-freshness.md:41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `src/*.sh` matching `src/sub/b.sh` in git; does not cover `[ab]` globs, which check 11 splits.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E4

## Claim 15: check 11 ... runs this for spike records, onboarding docs and the shared thoughts that carry the fields. It reads the `Relevant paths:` line only, takes the words ... (list `Makefile` as `./Makefile`)
**Location:** `guides/doc-freshness.md:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which docs, the one-line reading, the word rule and `./Makefile`; a thought is picked by `Last verified` alone, and a closing "." or "-" is dropped before the rule applies. For "never tracked" see Claim 16.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E4, `scripts/health-check.sh:927-957`

## Claim 16: Check 11 on unknown paths: "which matches nothing git tracks or ever tracked"; header and guide: "git never tracked"
**Location:** `scripts/health-check.sh:1015`, `scripts/health-check.sh:70-72`, `guides/doc-freshness.md:62`, `docs/working/research-2026-12-23-health-check-load-and-skips.md:61`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers paths in the index, in HEAD's history, on a merged side branch, on another branch and untracked; does not judge the block's own comment, which is precise (Claim 23).
**Legibility-target:** for-author

The lookup is `ls-files -- "$path"`, then `log -1 --full-history --format=%h -- "$path"` (scripts/health-check.sh:1010-1011), which walks HEAD's history only. `other.sh`, committed on an unmerged branch, printed `lists other.sh, which matches nothing git tracks or ever tracked` (E4), though git does track it there. Precise: nothing in the index or this branch's history.
**Evidence:** E4, `scripts/health-check.sh:1010-1016`

## Claim 17: Header, check 5: "A red set also prints how loaded the machine was when its tests failed ... changes no verdict"
**Location:** `scripts/health-check.sh:60-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers red fast and slow sets with a logged failure, and the verdict; at most the first three rises are read, and with no failed test in the log the load is read after the run, as the output then says.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E1, E3, E7

## Claim 18: Header, check 11: "soft warning; only a directory it cannot read fails", "a date that is no real day"
**Location:** `scripts/health-check.sh:70-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers FAIL=0 for bad dates, bad paths and failing git, and `fail` reached only through `_readable_dir`; does not cover future dates, which pass. For "never tracked" see Claim 16.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E4, `scripts/health-check.sh:932-1039`, `:107-113`

## Claim 19: LOAD_*, _cpu_pressure and _load_reading comments
**Location:** `scripts/health-check.sh:448-468`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stub and real files, a thread name holding ")" and blanks, unreadable files under `set -e`, and that the figures are the kernel's; "outside a container both describe the machine" is from kernel knowledge, not run here.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E1, E7, `scripts/health-check.sh:450-478`

## Claim 20: _note_load: up to three readings, first call only notes; "bats writes a test's line as the test ends, also under --jobs, where its output comes much later"; "whole, or not at all"
**Location:** `scripts/health-check.sh:480-493`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers five rises giving three readings, an old log with nine failures ignored, and real bats 1.8.2 --jobs (line at 14:38:43, output at 14:38:53); a new log counts from 0, and the atomic replace rests on reading `mv` within one directory.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E3, E7, `/usr/libexec/bats-core/bats-exec-test:186`

## Claim 21: _run_suites: returns the runner's status; ends by itself if the script is killed; output and fd 3 closed; "TERM may be ignored, by inheritance"
**Location:** `scripts/health-check.sh:496-512`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers statuses 0, 1, 3 and 75, a KILLed script (loop gone within 3 s), a pipe on all three descriptors closing at once with a 25 s sleep pending, and an inherited ignore; does not cover other inherited descriptors.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E5, E7

## Claim 22: _say_load comment and both messages
**Location:** `scripts/health-check.sh:514-523`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both branches; "as tests failed" means within one look of the failure, and "no failed test was seen" is what the log showed, not that none failed.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E1, E3, E7

## Claim 23: _freshness_field, _listed_paths and unknown-path comments: three spellings, "*" kept, the word rule, "in neither the index nor this branch's history", parentheses, "not called fresh"
**Location:** `scripts/health-check.sh:902-930`, `scripts/health-check.sh:1004-1006`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers three spellings plus fences, `dir/`, `*`, `?`, `**`, staged, deleted, side-branch and untracked paths, and git failing under `set -e` (a warning, the run goes on); nested parentheses are not removed, hence "plain".
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E4, `scripts/health-check.sh:905-1033`

## Claim 24: one with no tag, or with any other category, fails the run before a test starts; "Any other category would run under neither --fast nor --slow"
**Location:** `scripts/run-tests.sh:3-4`, `scripts/run-tests.sh:398`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers --fast, --slow and --all with `fsat` and `fast ` (exit 1, no plan line), and the no-tag path by its existing case; only the first tag of a file is read, and with FILE only the named files are checked.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E1, `scripts/run-tests.sh:382-420`

## Claim 25: Test comments: stub load files, "A failed test in the log of an earlier run is not this run's", "lowers the load only once the failure's reading is there", "A deleted path was tracked once"
**Location:** `test/scripts/health-check.bats:368-395`, `test/scripts/health-check.bats:969`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the helper and both comments' set-ups; the runner's wait for the reading gives up after about 20 s, and then the case fails on its asserts. `test/scripts/run-tests.bats` adds no comment.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** E1, `test/scripts/health-check.bats:368-411`

## Claims Requiring Attention
### Stale
- **Claim 3** (`docs/working/research-2026-12-23-health-check-load-and-skips.md:6`): "review next", but the first review has run and its findings are fixed.

### Mostly Accurate
- **Claim 16** (`scripts/health-check.sh:1015`): "nothing git tracks or ever tracked" holds for the index and this branch's history; a path only on another branch is named too.

### Unverifiable
- **Claim 2** (commits b18bbfb4, fd37b562): references to rubric rows; needs the rubric, which this pass may not read.

## Goal-Alignment Note
- **Success criterion:** a report saved to the output path, structured per the code-fact-check skill.
- **Answered:** yes. All seven points of the brief are covered; executable claims were run.
- **Out of scope:** other reviews of this branch, code quality, a full health check, `docs/reviews/` files in the diff.
- **Escalate:** nothing blocks the merge. Claims 3 and 16 are wording.
