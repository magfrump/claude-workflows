Commit: 421bc4b7

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-scrub-test-load-flake
**Scope:** claims 36 to 39 only, submitted by two critics of branch fix/scrub-test-load-flake
**Checked:** 2026-12-22
**Total claims checked:** 4
**Summary:** 4 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

Probes ran in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/f-sub` (called `F` below), as uid 1000, with bats 1.8.2 and bash 5.2.15 on 16 CPUs. The logs stay there because this review may write only this file in the worktree; each log holds the command, directory, start and end time, load and exit code. The scratch directory does not survive a cleanup, so the deciding output is quoted here. All times are 2026-12-22, UTC-8.

The code under all four claims, in the test at `test/scripts/dev-cycle.bats:157-194` (read whole):

```bash
# test/scripts/dev-cycle.bats:173
bounded() { timeout 300 bash -c 'ulimit -t 12 || exit 99; exec bash "$1"' _ "$DC"; }
# test/scripts/dev-cycle.bats:176-177, repeated at 183-184
run --separate-stderr bounded
[ "$status" -eq 0 ] || { echo "status $status ($why)"; return 1; }
```

(excerpts; the enclosing test continues to :194 — read)

---

## Submitted Claims

## Claim 36: "`bounded` passes the script path as its own argument, and a path holding `$(…)`, `;` and spaces is not re-parsed by the shell"

**Submitted by:** security-reviewer
**Location:** `test/scripts/dev-cycle.bats:173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how `bounded` hands `$DC` to the inner bash, and the whole scrub test run from such a path; does not establish anything for a path that starts with `-` (there is no `--`; `setup` builds an absolute path, so none arises), or for other tests in the file.
**Legibility-target:** for-orchestrator-synthesis

The `bash -c` body is a single-quoted constant, and the path arrives as `$1`: `'ulimit -t 12 || exit 99; exec bash "$1"' _ "$DC"` (`test/scripts/dev-cycle.bats:173`).

1. Line 173, copied verbatim, was given a stub script at a path with `$(…)`, backquotes, `;`, both quote characters, `&`, `|` and spaces. The stub got the path unchanged and no embedded command ran (an embedded `touch` would have left a file):

   ```
   status=0
   argc=0
   0=</tmp/bats-run-2Li2w9/test/1/x y;touch P1;$(touch P2)`touch P3`'"&|z/s $(touch P4);t.sh>
   stray files:
   end
   ok 1 36 odd path
   ```

   Command `timeout 60 bats --tap plain/test/scripts/p36.bats`, cwd `F`, exit 0, 22:29:46.
2. The unchanged test and `scripts/`, copied under a directory with a similar name, passed, and no stray file appeared. Command `timeout 100 bats --tap -f '^the scrub strips C0' "$(cat odd.path)/test/scripts/dev-cycle.bats"`, cwd `F`, exit 0, 22:29:46 to 22:29:55.

**Evidence:** `test/scripts/dev-cycle.bats:173`, `test/scripts/dev-cycle.bats:7-9`, `F/p36.log`, `F/p36-real.log`

---

## Claim 37: "If the CPU limit cannot be set (for example under an inherited hard limit of 5 s), `bounded` ends with status 99 and does not go on unlimited, and the test's checks at lines 177 and 184 reject it"

**Submitted by:** security-reviewer
**Location:** `test/scripts/dev-cycle.bats:173`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `ulimit -t 12` refused because of a lower inherited hard limit, for an unprivileged user, at both checks; does not establish the result for a privileged user, who may raise a hard limit (then the limit is set and 99 does not apply), or for other causes of refusal, which were not produced.
**Legibility-target:** for-orchestrator-synthesis

A refused limit reaches `|| exit 99` before `exec bash "$1"` (`test/scripts/dev-cycle.bats:173`), so the script never starts. `timeout` passes the 99 on, and `[ "$status" -eq 0 ] ||` returns 1.

1. Line 177: the unchanged test, under a 5 s hard limit. Command `timeout 100 bash -c 'ulimit -t 5; exec bats --tap -f "$1" plain/test/scripts/dev-cycle.bats' _ '^the scrub strips C0'`, cwd `F`, exit 1, 22:29:55 to 22:29:57:

   ```
   # (in test file plain/test/scripts/dev-cycle.bats, line 177)
   # status 99 (137 = a process used 12 s of CPU, 124 = hung for 300 s, 99 = no CPU limit set)
   ```
2. Line 184: line 177 stops the test first in that case, so a copy sets `ulimit -t 5` just before line 183. That adds one line, so the copy's line 185 is line 184 here. Command `timeout 100 bats --tap -f '^the scrub strips C0' plain/test/scripts/p37b.bats`, cwd `F`, exit 1, 22:29:57 to 22:29:59:

   ```
   # (in test file plain/test/scripts/p37b.bats, line 185)
   # status 99 (137 = a process used 12 s of CPU, 124 = hung for 300 s, 99 = no CPU limit set)
   ```

**Evidence:** `test/scripts/dev-cycle.bats:173-177`, `test/scripts/dev-cycle.bats:183-184`, `F/p37a.log`, `F/p37b.log`

---

## Claim 38: "The CPU limit does not outlast `bounded`: later runs in the same test have the shell's own limit, also inside bats' `run`"

**Submitted by:** security-reviewer
**Location:** `test/scripts/dev-cycle.bats:173`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hard and soft CPU limits of the test's shell and of commands under `run`, after both `run … bounded` calls and after a direct call; does not establish anything about other resource limits, or about the `bounded` function and `why` variable themselves, which stay defined to the end of the test.
**Legibility-target:** for-orchestrator-synthesis

`ulimit` runs inside the child started by `timeout 300 bash -c '…'` (`test/scripts/dev-cycle.bats:173`), and a child's limit does not change its parent's.

A copy of the test prints the limits before the first bounded run, after lines 177 and 184, and after an added direct call. In the shell, in a child under `run`, and for the builtin under `run`, all four points read the same:

```
# after 184: shell H=unlimited S=unlimited; child via run: unlimited unlimited
# after 184: builtin in run: unlimited
# after direct: shell H=unlimited S=unlimited; child via run: unlimited unlimited
```

Command `timeout 100 bats --tap -f '^the scrub strips C0' plain/test/scripts/p38.bats`, cwd `F`, exit 0, 22:30:20 to 22:30:31.

The same copy, started under an inherited limit of 20 s, read `H=20 S=20` at all four points, so the shell keeps its own limit and not just "unlimited". Command `timeout 100 bash -c 'ulimit -t 20; exec bats --tap -f "$1" plain/test/scripts/p38.bats' _ '^the scrub strips C0'`, cwd `F`, exit 0, 22:30:31 to 22:30:40. In claim 36's probe the bounded script itself read `H=12 S=12` (`F/p36.log`), so the limit was in force inside.

**Evidence:** `test/scripts/dev-cycle.bats:173-190`, `F/p38.log`, `F/p38b.log`, `F/p36.log`

---

## Claim 39: "With the old quadratic scrub algorithm on a quiet machine, the whole scrub test would fail with status 137 at the 1200-line run"

**Submitted by:** performance-reviewer
**Location:** `test/scripts/dev-cycle.bats:183-184`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one run on this machine at a low load (1-minute average 3.94 at the start and 4.46 at the end, on 16 CPUs); does not establish the result on a fully idle machine, on a CPU about 4 times faster, or for a scrub slowed less than the old algorithm.
**Legibility-target:** for-orchestrator-synthesis

The slow copy's test file is identical to this commit's, and its `scripts/` differ in one line: `$i = 0;` in place of `$i = $s > 3 ? $s - 3 : 0;` (`scripts/lib/dev-cycle-read.sh:128`), which restarts each line after every deletion.

The probe waited for the 1-minute load to fall below 4, then ran the test once. Command `timeout 400 bats --tap -f '^the scrub strips C0' ../new-slow/test/scripts/dev-cycle.bats`, cwd `F`, exit 1, 22:32:13 to 22:32:31:

```
start: 2026-12-22T22:32:13-08:00 load: 3.94 14.28 24.35 4/1263 1501355
# (in test file …/new-slow/test/scripts/dev-cycle.bats, line 184)
# status 137 (137 = a process used 12 s of CPU, 124 = hung for 300 s, 99 = no CPU limit set)
… 16.28s user 0.77s system 94% cpu 17.962 total
end: 2026-12-22T22:32:31-08:00 load: 4.46 13.89 24.06 5/1296 1524532
```

(`…` marks a shortened path and command.) The failure is at line 184, so the 80 KB run at line 177 passed. The wall time, 18 s, is far below the outer 300 s. The machine was quiet but not idle: samples every few seconds showed 7 to 13 runnable tasks, this test's own included. An idle machine would have to run the old scrub in under 12 s of CPU to change the result; the research doc records 50.3 s on a quiet machine: `| old algorithm | quiet, 3 runnable | 50.3 s |` (`docs/working/research-2026-12-22-scrub-test-load-flake.md:55`; not re-measured here).

**Evidence:** `test/scripts/dev-cycle.bats:179-184`, `scripts/lib/dev-cycle-read.sh:128`, `F/p39.log`, `F/slow-samples.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
None.

The statement at `docs/working/research-2026-12-22-scrub-test-load-flake.md:77` that the whole test was not run on a quiet machine describes the build; the run under claim 39 now fills that gap.

## Goal-Alignment Note

- **Success criterion:** a markdown report saved to docs/reviews/code-fact-check-submitted-claims-2026-12-22-scrub-test-load-flake.md in the worktree, first line `Commit: 421bc4b7`, in the skill's format, with claims numbered 36 to 39.
- **Answered:** all four claims, each by execution.
- **Out of scope:** every other claim in the diff; the critics' other findings.
- **Escalate:** nothing.
