Commit: 9a63d685

# Code Fact-Check Report

**Commit:** 9a63d685
**Repository:** claude-workflows, copy of 9a63d685 (`fc/sub`)
**Scope:** 8 submitted claims, `check_shellcheck` and its gate 6 tests
**Checked:** 2026-12-23, 09:43–09:51 -08:00
**Total claims checked:** 8
**Summary:** 7 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

All claims: **Verification mode:** executed. **Legibility-target:** for-orchestrator-synthesis. **Submitted by:** not named in the brief. Bash 5.2.15, 16 cores.

R4 = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-parallel-shellcheck/fc/r4`, the cwd for every command. The scripts and logs below are in it. HC = `scripts/health-check.sh`. "Both modes" = script file and `bash -c`.

## Submitted Claims

## Claim 1: pass mark only when status reads exactly 0
**Location:** HC:547-555 · **Type:** Error-handling · **Verdict:** Verified · **Confidence:** High

`0) pass "$relpath" ;;` and `*) fail …`. Statuses 1–5, 10, 126, 255, empty, missing, `abc`, `0 0` and `00` all failed; only 0 passed. Both modes.

**Scope:** Covers the status-to-verdict mapping; `$(cat)` drops trailing newlines. Does not establish that a 0 means a good lint: status 0 with its output file deleted still passes.
**Evidence:** `./t1.sh`, exit 0, `t1.log`

## Claim 2: failed `mktemp -d` fails by name, lints nothing
**Location:** HC:528-531 · **Type:** Error-handling · **Verdict:** Verified · **Confidence:** High

Tried with an absent TMPDIR and with a stub `mktemp` exiting 1, both modes. Each printed `✗ no temporary directory for shellcheck's output, so nothing was linted` and FAIL=1. Shellcheck calls: 0 (control: 1).

**Scope:** Covers a non-zero `mktemp`; not a directory that becomes unwritable or full later.
**Evidence:** `t1.log`

## Claim 3: unusual names linted and listed
**Location:** HC:500-513, 540 · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High

Real shellcheck, both modes, with `a b.sh`, `-lead.sh`, a newline name, `st*r.sh`, `*.sh`, `-s.bats` and `-dir/--.bash`, under a root containing a space and `*`. Each bad file got SC2034 and ✗; each clean twin got ✓.

**Scope:** Covers absolute roots, where a dash never starts the argument. A newline name prints its verdict over two lines.
**Evidence:** `t1.log`

## Claim 4: failed `rm -rf` no longer ends the script
**Location:** HC:556 · **Type:** Error-handling · **Verdict:** Verified · **Confidence:** High

`rm -rf "$out" || warn "could not remove $out"`. With a stub refusing that one `rm`, the full script warned, ran all eight later sections and exited 0. With `|| warn` removed, it ended at the shellcheck section, exit 1.

**Scope:** Covers the full script with check 5 skipped and shellcheck stubbed; the directory is left behind.
**Evidence:** `./t4.sh`, `t4.log`

## Claim 5: pool averages at least 7.7 of 8
**Location:** HC:532-545 · **Type:** Performance · **Verdict:** Mostly accurate · **Confidence:** Medium

I timed each job from just before its fork to its status write, using an instrumented copy.
- **Real shellcheck, 120 files:** 7.93 in both modes.
- **Stub lints of 50 ms or more, with and without killed recorders:** 39 of 40 runs were at least 7.75. One was 7.58 (script file, uniform 200 ms, machine loaded).
- **Stub lints of 13–36 ms:** 6.53–7.53, all four below 7.7.

Never more than 8 ran. Killed recorders caused no visible loss. Precise version: "about 7.75–7.98 for lints of 50 ms or more; not a floor."

**Scope:** Covers this machine at load 7–16; does not establish a minimum for short lints or heavier load.
**Evidence:** `./pool.sh <mode> <variant> <n> <seed>`, `pool.log`, `pool2.log`

## Claim 6: pacing loop blocks, does not spin
**Location:** HC:533 · **Type:** Performance · **Verdict:** Verified · **Confidence:** High

`while (( $(jobs -rp | wc -l) >= workers )); do wait -n || true; done`. `wait -n` calls never exceeded the file count: at most 112 for 120 files and 191 for 200. With 2.5 s lints, 24 files took 3–13 waits and about 0.2 s CPU over 7.6 s, including when every recorder was killed.

**Scope:** Covers normal, killed-lint and killed-recorder runs; not stopped jobs or signals to the parent.
**Evidence:** `pool.log`, `pool2.log`

## Claim 7: completed run removes its temporary directory
**Location:** HC:556 · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High

A private TMPDIR was empty after every passing, failing and killed-recorder run.

**Scope:** Covers completed runs; not interrupted runs, nor a failed `rm` (Claim 4).
**Evidence:** `t1.log`; `left=0` in `pool.log`, `pool2.log`

## Claim 8: five tests add about 1 s, pass under load
**Location:** `test/scripts/health-check.bats:511-561` · **Type:** Performance · **Verdict:** Verified · **Confidence:** High

The five took 1.00–1.07 s in total over four runs, one of them with the unmodified file. With 24 busy loops (load reaching 25), 20 of 20 runs passed; the last took about 3.0 s.

**Scope:** Covers these five tests alone; the load runs used a copy with `setup_file` stubbed. Not the whole suite's time.
**Evidence:** `bats --timing -f …`, exit 0, `t8.log`; `./load.sh`, `t8load.log`

## Claims Requiring Attention

### Mostly Accurate
- **Claim 5** (HC:532-545): state 7.7 as typical for lints of 50 ms or more, not as a minimum.

## Goal-Alignment Note
- Success criterion (restated verbatim): One verdict per submitted claim in your final message, structured per the code-fact-check skill's submitted-claims section.
- Answered: all 8. My probes have stopped, and `fc/sub` is unedited.
- Out of scope: comments and docs not submitted.
- Escalate: none.
