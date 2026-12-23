# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-23-health-check-load-and-skips)
**Scope:** `git diff main...HEAD` (base 525aa083), branch fix/health-check-load-and-skips
**Checked:** 2026-12-23
**Commit:** d4e152b5
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 29
**Summary:** 21 verified, 6 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

Executed claims ran on 2026-12-23 between 14:14 and 14:20 PST. `$W` is the worktree and `$S` is `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fc1`; each output file opens with its own timestamp unless noted. Runs:

- **R1** `timeout 90 bash run1.sh "$S"`, cwd `$S`, exit 0, `$S/out1.txt`: real `run-tests.sh`, bats 1.8.2, GNU parallel and load files, `--jobs 2`, in a throwaway repo.
- **R2** `bash fresh.sh <script> $W` for the old and new script, `scripts/hermeticity-lint --root .` (cwd `$W`, exit 0), `scripts/confine-tests.sh --probe` (cwd `$W`, exit 3), `$S/out2.txt`.
- **R3** `timeout 60 bash edge.sh "$PWD" $W/scripts/health-check.sh`, cwd `$S/edge`, exit 0, `$S/out3.txt`: check 11 on 17 made-up docs.
- **R4** `timeout 60 bash units.sh $W $PWD`, cwd `$S/u`, exit 0, `$S/out4.txt`: the load functions under `set -euo pipefail`.
- **R5** `timeout 60 bash kt.sh $W $PWD/repo`, cwd `$S/u`, exit 0, `$S/out5.txt`: SIGKILL of the script, and pipes held on fds 1, 3 and 5.
- **R6** `bats -f` on the four new cases, new scripts (cwd `$W`, exit 0) and old scripts (cwd `$S/t/mix`, exit 1), `$S/out6.txt`.
- **R7** `timeout 30 bats pipe.bats`, cwd `$S/u`, one test passed, `$S/out7.txt` (no timestamp in the file; run at 14:18).

No claim matches an entry of `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "A red BATS set prints CPU pressure and running threads, read when the run log first shows the failed test. run-tests.sh refuses a mistyped category. Check 11 follows dir/ and globs, and warns about a path git never tracked or a date that is no real day."

**Location:** commit message of d4e152b5
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a red set with a failed test in its log, within one 2 s look, and the four cases of R6; does not establish the reading's time for a set whose log shows no failed test (it is read after the run, and the output says so) or for failures after the third reading.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/health-check.sh:483-512`, `$S/out1.txt`, `$S/out6.txt`

---

## Claim 2: "/proc/pressure/cpu is system-wide also inside a container; ... The lines hold no time. ... The fourth field of /proc/loadavg is running/total threads, system-wide. /proc/<pid>/task shows only the container's threads"

**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:11-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers this container, where the two pressure files differ and 59 tasks are visible against a total of 1687; does not establish the same for other kernels, cgroup v1 or a shared PID namespace.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/out1.txt`, `$S/out4.txt`

---

## Claim 3: "Check 11 dropped a bare dir/, removed every * from the field before reading it (src/*.sh became src/.sh), and tested a date by its shape only"

**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:13-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old script at 525aa083, and the old exact-match category comparison by reading; does not establish that these were the only inputs dropped.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/out6.txt`

---

## Claim 4: "Which docs check 11 reads, and what makes one stale: any commit to a listed path since the date. The seven docs here give the same seven lines, with the same counts, as before."

**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:19`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers identical output and identical path words for the seven docs, and unchanged doc-selection and `git log --since` lines; does not establish that every field gives the same result (`dir/` and globs now count, by design) or that a commit made early on the "Last verified" day itself is seen (`--since` with a bare date starts at the current time of day, before and after this branch).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/out2.txt`, `$S/out8.txt`, `scripts/health-check.sh:993-1001`

---

## Claim 5: "scripts/lib/run-log.sh already finds the newest run log, for run-tests.sh and test-run-report.sh; check 5 now uses it too"

**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:25`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers who sources the library and that `scripts/lib/` is not in the diff; does not establish that the library's own header names its new user (Claim 26).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/run-tests.sh:288`, `scripts/test-run-report.sh:37`, `scripts/health-check.sh:96`

---

## Claim 6: "Load averages in /proc/loadavg also count threads waiting for the disk"

**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:30`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that nothing in the repo or container settles it; does not establish that it is wrong.
**Legibility-target:** for-orchestrator-synthesis

It is a claim about the kernel, and the doc itself marks it "[inferred from the kernel's documentation, from memory]" (`docs/working/research-2026-12-23-health-check-load-and-skips.md:30`). There is no `proc(5)` page here and no web access in this pass (paraphrased — no quote available because the claim covers absence of a source). It agrees with what is generally known of Linux load averages. The kernel's documentation would settle it.

**Evidence:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:30`

---

## Claim 7: "`grep -inE 'load|pressure|glob|pathspec|doc_freshness|category|health-check' docs/failure-patterns.md`; these bear on the design: FP-174 and FP-175 ... FP-129 and FP-182"

**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:35-38`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the quoted command lists the four entries; does not establish that the list of relevant entries is complete.
**Legibility-target:** for-author

The command lists FP-174, FP-175 and FP-182, but not FP-129. That entry exists and holds none of the search words:

```
- **FP-129** 2026-08-29 symptom:fail-open-else-unreachable-grep-exit-1-under-pipefail cause:fail-open fix:fail-closed ref:6edaa21
```

(`docs/failure-patterns.md:271`). The precise version says FP-129 was found another way, or adds a word such as `pipefail` to the search. Command: the quoted grep piped to `grep -oE '\*\*FP-(129|174|175|182)\*\*'`, cwd `$W`, 14:15 PST, exit 0; the output was three lines, FP-174, FP-175 and FP-182, and was not saved to a file.

**Evidence:** `docs/failure-patterns.md:271`, `docs/failure-patterns.md:316-324`

---

## Claim 8: "a background loop looks at the newest run log every 2 s ... for the first three such looks ... read at most about 2 s late ... The readings are printed only when the set is red"

**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a run with two failures (logged at 14:14:57 and about 14:15:04, read at 14:14:59 and 14:15:05); does not establish the delay on a starved machine, and the "one more look" after the end happens only for a red set.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/out1.txt`, `scripts/health-check.sh:498-512`

---

## Claim 9: "`git log --full-history`, because the default leaves out a file that was added and deleted on a merged side branch"

**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one merged side branch; does not establish anything about a branch that was never merged (Claim 24).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/out3.txt`

---

## Claim 10: "Each new case fails on the old scripts (525aa083) and passes on the new" (with the table's "On the old code" column)

**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:78-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four cases and what each prints on the old scripts; does not establish that the rest of the suite passes.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/out6.txt`

---

## Claim 11: "two failing tests 6 s apart: two readings, 6 s apart, before the end of the run"; hermeticity-lint exit 0; confine-tests --probe exit 3 with the quoted message

**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:87-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a like-for-like reproduction with `--jobs 2` and both commands in this container; does not establish confinement of the new tests.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/out1.txt`, `$S/out2.txt`

---

## Claim 12: "about 260 changed lines outside docs/"; "check 11 still does not see the second line of a list that wraps, a name with neither / nor ., a [ab] glob, or a date in the future ... No doc here has one"

**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:109-110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 241 added plus 22 removed lines, the listed gaps and the seven docs; does not establish that the list is complete (`src/[ab].sh` is not skipped in silence: it is read as `src/` and `.sh`, and `.sh` is warned about).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/out3.txt`, `$S/out8.txt`

---

## Claim 13: "Manual review process for identifying removal candidates using hypothesis logs, a count of workflow size, and usage reports"

**Location:** `guides/README.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three evidence sources and the retirement note of `guides/subtraction-checklist.md`; does not establish that the checklist's own commands work.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `guides/subtraction-checklist.md:3-6`, `guides/subtraction-checklist.md:20-75`

---

## Claim 14: "In a glob, `*` also matches across `/`, as in `git log -- '<glob>'`"

**Location:** `guides/doc-freshness.md:41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's default pathspecs and check 11; does not establish an unquoted glob, which the shell expands first.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/out3.txt`, `$S/out6.txt`

---

## Claim 15: "It reads the `Relevant paths:` line only, takes the words on it that hold a `/`, a `.` or a `*` (list `Makefile` as `./Makefile`), and warns about a path outside parentheses that git never tracked"

**Location:** `guides/doc-freshness.md:62`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which words are taken, the `./Makefile` advice (it works) and the single-line reading; does not establish the parentheses rule in full (Claim 25).
**Legibility-target:** for-author

The comment on `_listed_paths` (`scripts/health-check.sh:923-925`) says the same, and has the same gap. A word also needs a letter, digit or underscore, and loses a trailing `.`, `?` or `-`:

```bash
# scripts/health-check.sh:926-929
_listed_paths() {
    { grep -oE '[A-Za-z0-9_./*?-]+' || [[ $? -eq 1 ]]; } \
        | sed -E 's/[.?-]+$//; /[A-Za-z0-9_]/!d; \,[/.*],!d'
}
```

In R3 a field of `*`, `**/*`, `.` or `./`, all of which list the whole repo, gave "missing freshness fields", although each word holds one of the three characters. A field of `src/a.s?` was read as `src/a.s` and warned about as "lists src/a.s, which matches nothing git tracks or ever tracked", although the glob as written matches `src/a.sh`. The precise version adds "and a letter or digit" and says that a closing `?` is dropped.

**Evidence:** `scripts/health-check.sh:923-929`, `$S/out3.txt`

---

## Claim 16: "A red set also prints how loaded the machine was when its tests failed; that is for the reader's triage and changes no verdict"

**Location:** `scripts/health-check.sh:62-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a red set with a failed test in its log and the unchanged status in both branches; does not establish the time of the reading when the log shows no failed test (it is read after the run, and says so).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/health-check.sh:498-526`, `scripts/health-check.sh:556-573`, `$S/out1.txt`, `$S/out4.txt`

---

## Claim 17: "flag stale spikes, onboarding and thoughts docs, a listed path or glob that git never tracked, and a date that is no real day (soft warning; only a directory it cannot read fails)"

**Location:** `scripts/health-check.sh:70-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the warnings and that only `_readable_dir` calls `fail` in this check; does not establish that a path in parentheses is flagged (it is not, by design) or that a future date is.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/health-check.sh:931-1040`, `$S/out3.txt`, `$S/out6.txt`

---

## Claim 18: "the share of time in which some thread waited for a CPU" (`_cpu_pressure`); "Plain variables, so a test can point them at stub files after sourcing this"

**Location:** `scripts/health-check.sh:448-452`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the `some` line's avg10 and avg60 are printed, the fallback for an unreadable file, and the seam; does not establish the kernel's own accounting.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/health-check.sh:453-461`, `$S/out4.txt`, `$S/out6.txt`

---

## Claim 19: "the load now, in two lines. Outside a container both describe the machine. The count can include the thread that takes it." and "The state follows the last ')'"

**Location:** `scripts/health-check.sh:463-468`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the two lines, names with blanks and ")", and that the reader's own `awk` or `bash` does show up as running; does not establish the "outside a container" sentence, which rests on general knowledge of the root cgroup and needs a cgroup v2 host to run on.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/health-check.sh:465-478`, `$S/out4.txt`, `$S/out9.txt`, `$S/out6.txt`

---

## Claim 20: "adds a reading to <dir>/load when the newest run log holds more failed tests than at the last call, up to three readings. The first call only notes what is there."

**Location:** `scripts/health-check.sh:480-482`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers no log, a log that already holds failures, and five rising looks giving three readings, under `set -euo pipefail`; does not establish what a watcher killed halfway through writing `<dir>/seen` leaves, and a newly appeared log is compared with 0, not with the last call's count.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/health-check.sh:484-494`, `$S/out4.txt`

---

## Claim 21: "bats writes a test's line as the test ends, also under --jobs, where its output comes much later"

**Location:** `scripts/health-check.sh:482-483`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2 with GNU parallel (line at 14:14:57, output at 14:15:11); does not establish other bats versions, and a test in the first unfinished file's position can print sooner.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/out1.txt`, `scripts/run-tests.sh:128-132`

---

## Claim 22a: "runs them, noting the load at each failure"

**Location:** `scripts/health-check.sh:496-497`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how many failures get a reading; does not establish the runner's status (Claim 22b).
**Legibility-target:** for-author

Not each failure gets one. A reading is taken per look at which the count has gone up, so failures within one 2 s look share it, and there are none after the third:

```bash
# scripts/health-check.sh:490-492
    if (( n > ${seen:-$n} )) && [[ "$(grep -c 'system-wide' "$1/load" 2>/dev/null)" != 3 ]]; then
        printf '    %(%H:%M:%S)T, %s failed so far:\n%s\n' -1 "$n" "$(_load_reading)" >>"$1/load"
    fi
```

In R4 five rising looks gave three readings. The comment on `_note_load` and the printed heading both state the limit; "noting the load at the first failures" would agree with them.

**Evidence:** `scripts/health-check.sh:484-512`, `$S/out4.txt`

---

## Claim 22b: "and returns the runner's status"

**Location:** `scripts/health-check.sh:497`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers statuses 0, 1, 7, 143 and a SIGKILLed runner (137) under `set -euo pipefail`, and a bare call with status 0; does not establish a red bare call outside a condition, which `set -e` ends as for any command.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/health-check.sh:498-512`, `$S/out4.txt`

---

## Claim 23a: "Ends by itself if this script is killed"

**Location:** `scripts/health-check.sh:503`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers SIGKILL of the script (the watcher was gone within 1 s, at most one `LOAD_POLL`); does not establish that the runner ends too.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/health-check.sh:505`, `$S/out5.txt`

---

## Claim 23b: "Holds no output of the caller's open (3 is bats' own), so nothing waits for its last sleep"

**Location:** `scripts/health-check.sh:503-504`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fds 1, 2 and 3, which is all that a shell, a pipe or bats 1.8.2 passes; does not establish any other inherited fd.
**Legibility-target:** for-author

Only 0 to 3 are replaced or closed:

```bash
# scripts/health-check.sh:505
    while sleep "$LOAD_POLL" && kill -0 "$$"; do _note_load "$dir"; done >/dev/null 2>&1 3>&- &
```

With a 0.5 s runner the reader of a pipe on fd 1, and on fd 3, was done after 0.55 s. With the pipe also on fd 5 it waited 2.05 s, for the last sleep. The precise version names the fds: "Holds the caller's fds 1 to 3 closed".

**Evidence:** `scripts/health-check.sh:498-512`, `$S/out5.txt`, `$S/out7.txt`

---

## Claim 24: "A path that git does not track and never did cannot make the doc stale, so it is named, and the doc is not called fresh"

**Location:** `scripts/health-check.sh:1003-1004`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers untracked files, deleted files, and files added and deleted on a merged side branch; does not establish shallow clones.
**Legibility-target:** for-author

What is tested is the index and the history of the current HEAD, not everything git ever tracked:

```bash
# scripts/health-check.sh:1009-1010
            if ! found="$(git -C "$REPO_ROOT" ls-files -- "$path" 2>/dev/null \
                    && git -C "$REPO_ROOT" log -1 --full-history --format=%h -- "$path" 2>/dev/null)"; then
```

(excerpt ends :1010; enclosing `check_doc_freshness()` continues to :1040 — read). In R3 a file committed only on an unmerged branch was reported as "lists other.sh, which matches nothing git tracks or ever tracked". It cannot make the doc stale on this branch, so the conclusion holds. The precise version says "in this branch's history".

**Evidence:** `scripts/health-check.sh:1003-1021`, `$S/out3.txt`

---

## Claim 25: "Words in parentheses are likely commentary ("e.g."), so none of them is named"

**Location:** `scripts/health-check.sh:1004-1005`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a simple pair of parentheses (none named), nested ones and one left open on the line; does not establish how often docs write the latter two (none of the seven here does).
**Legibility-target:** for-author

The parentheses are removed by one pattern that stops at the first `)`:

```bash
# scripts/health-check.sh:1017
        done <<< "$(sed 's/([^)]*)//g' <<< "$raw_paths" | _listed_paths)"
```

In R3 `src/a.sh (see (x) and foo/bar)` and `src/a.sh (see foo/bar` (a comment that wraps to the next line) both gave a warning that names `foo/bar`. The precise version adds "unless the parentheses are nested or close on a later line".

**Evidence:** `scripts/health-check.sh:1003-1021`, `$S/out3.txt`

---

## Claim 26: "sourced by it and by scripts/test-run-report.sh"

**Location:** `scripts/lib/run-log.sh:3-4`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of scripts that source the library; does not establish anything about its functions, which this branch does not change.
**Legibility-target:** for-author

This branch adds a third user:

```bash
# scripts/health-check.sh:95-96
# shellcheck source=lib/run-log.sh
source "$REPO_ROOT/scripts/lib/run-log.sh"
```

The header names two: "sourced by it and by `scripts/test-run-report.sh`" (`scripts/lib/run-log.sh:3-4`), where "it" is `scripts/run-tests.sh`. The brief keeps `scripts/lib/` out of scope, so this is a follow-up, not a fix for this branch.

**Evidence:** `scripts/lib/run-log.sh:2-4`, `scripts/health-check.sh:95-96`

---

## Claim 27: "Each .bats file must contain a "# @category fast|slow" tag comment; one with no tag, or with any other category, fails the run before a test starts"

**Location:** `scripts/run-tests.sh:3-4`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--fast`, `--slow` and `--all` with a mistyped tag and one with a trailing blank, and the missing-tag branch by reading; does not establish files outside the run's candidates (with FILE, only the named ones are looked at) or a second tag line in a file, which is ignored.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/run-tests.sh:383-420`, `$S/out6.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 26** (`scripts/lib/run-log.sh:3-4`): the header names two scripts that source it; `health-check.sh` is now a third. `scripts/lib/` is out of scope here.

### Mostly Accurate
- **Claim 7** (`docs/working/research-2026-12-23-health-check-load-and-skips.md:35-38`): the quoted grep does not list FP-129.
- **Claim 15** (`guides/doc-freshness.md:62`): a word also needs a letter or digit (`*`, `**/*`, `.` and `./` read as missing), and a closing `?` is dropped.
- **Claim 22a** (`scripts/health-check.sh:496-497`): not at each failure; one reading per look, three at most.
- **Claim 23b** (`scripts/health-check.sh:503-504`): true for fds 1 to 3; a pipe on another fd waits for the last sleep.
- **Claim 24** (`scripts/health-check.sh:1003-1004`): "never" means in the current HEAD's history.
- **Claim 25** (`scripts/health-check.sh:1004-1005`): words in nested or unclosed parentheses are named.

### Unverifiable
- **Claim 6** (`docs/working/research-2026-12-23-health-check-load-and-skips.md:30`): needs the kernel's documentation.

## Goal-Alignment Note

- **Success criterion restated:** a code fact-check report of the branch diff, structured per the skill, so the branch can be reviewed before it merges.
- **Answered:** every claim group named in the task, each run where it could be. No claim is Incorrect.
- **Out of scope:** code quality, security and performance; the full suite and the whole health check were not run, as instructed.
- **Escalate:** nothing blocks. Claim 26 needs an edit in `scripts/lib/`, which the brief excludes.
