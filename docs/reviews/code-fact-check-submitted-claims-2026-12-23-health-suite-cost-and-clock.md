# Code Fact-Check Report

**Commit:** 26824820
**Repository:** /workspace/.worktrees/wt-2026-12-23-health-suite-cost-and-clock (branch fix/health-suite-cost-and-clock)
**Scope:** two submitted claims only (Stage 2.5); no claims harvested from comments or docs
**Checked:** 2026-12-23
**Total claims checked:** 2
**Summary:** 2 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Both claims were run by one script in a fresh clone at 26824820. The clone was clean before the run and again after the script was restored.

- **Command:** `timeout 580 python3 probe.py > probe.log 2>&1`
- **Working directory:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-health-suite-cost-and-clock/review/sub`
- **Exit code and time:** 0, 2026-12-23T09:56:48Z to 09:56:58Z
- **Captured output:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-health-suite-cost-and-clock/review/sub/probe.log` (a session scratch file; the results that matter are copied below)

---

## Submitted Claims

## Claim 1: "Seven changed copies of `build-loop.sh`, each weakening or shifting one takeover refusal, all fail the new `--ended` test, and the unchanged script passes it." (each at the assertion for the refusal it broke)

**Submitted by:** security-reviewer
**Location:** `test/scripts/build-loop-dispatch.bats:216-268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these seven edits, one at a time, and the intact script before and after them; does not establish that other changes are caught (the lock-reason match `LOCK_RE`, `STEAL_AGE`, a tip check that is lax by a different amount, two edits at once), nor that the test catches a script that refuses too much.

The edits were made afresh from the claim's descriptions. They touch four checks, and each target text occurs exactly once in the script:

```bash
# scripts/build-loop.sh, steal()
elif [[ "${BASH_REMATCH[3]}" != "$ENDED_LOCK" ]]; then ...
elif [[ "$t" -ge "$ENDED_AT" ]]; then ...
# scripts/build-loop.sh, --ended parsing
[[ "$ENDED_AT" -le "$(date -u +%s)" ]] || usage "--ended's ENDTIME is in the future"
[[ "$ENDED_AT" -ge "$ENDED_LOCK_AT" ]] || usage "--ended's ENDTIME is before its LOCKTIME: a loop cannot end before its dispatch"
```

(messages cut at `...`; both enclosing units read whole)

Each copy was run with `timeout 300 bats -f "steal --ended takes" test/scripts/build-loop-dispatch.bats` in the clone's root:

| Copy | Change | Exit | Failing line | The refusal the test wanted |
|---|---|---|---|---|
| intact, before | none | 0 | none | none |
| m1 | tip check `-ge` to `-gt` | 1 | 260 | tip not before ENDTIME |
| m2 | tip compared with now, not ENDTIME | 1 | 260 | tip not before ENDTIME |
| m3 | tip check 20 s too lax (`ENDED_AT + 20`) | 1 | 260 | tip not before ENDTIME |
| m4 | tip check off | 1 | 260 | tip not before ENDTIME |
| m5 | LOCKTIME comparison off | 1 | 247 | lock is from another time than LOCKTIME |
| m6 | future check off | 1 | 232 | "--ended's ENDTIME is in the future" |
| m7 | ENDTIME-before-LOCKTIME check off | 1 | 232 | "--ended's ENDTIME is before its LOCKTIME" |
| intact, after | none | 0 | none | none |

Line 232 is the shared assertion of the usage-error loop, so m6 and m7 are told apart by the wanted message the test printed. In m1 to m5 the changed script took the worktree (status 0) where the test wanted a refusal. In m6 and m7 it got past the usage check and exited 2 where the test wanted 1.

**Evidence:** `test/scripts/build-loop-dispatch.bats:216-268`, `scripts/build-loop.sh:948-955`, `scripts/build-loop.sh:2214-2234`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-health-suite-cost-and-clock/review/sub/probe.log`

---

## Claim 2: "the stub in `_run_linted_by_stub` accepts no other split of the same seven option words into seven arguments"

**Submitted by:** security-reviewer (its "Correction to a fact-check residue"), sent on by the orchestrator because fact-check replicate r3 said the opposite
**Location:** `test/scripts/health-check.bats:166`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how the seven option arguments may be split, with an existing file as the eighth; does not establish anything about the file argument beyond `-f` (such as whether it can be read), or that the real shellcheck would accept the same calls.

The stub's whole test is one line:

```sh
[ $# -eq 8 ] && [ "$1 $2 $3 $4 $5 $6 $7" = "-x -e SC1091 -s bash -S warning" ] && [ -f "$8" ] && exit 0
```

The wanted string holds exactly six spaces. Joining seven arguments puts in six spaces of its own, so on a match no argument can contain a space, and each argument must be exactly one word in order. An argument holding two words would need an empty argument elsewhere to keep the count at seven, and that leaves a seventh space in the joined string.

The run agrees. The stub body, taken from the reviewed file, was called with all 1716 ways to share the seven words, in order, among seven arguments (empty ones allowed). It accepted one: `-x`, `-e`, `SC1091`, `-s`, `bash`, `-S`, `warning`.

The statement in `docs/reviews/code-fact-check-report-r3-2026-12-23-health-suite-cost-and-clock.md:40`, "a different split of the same words into seven arguments would pass", is therefore wrong. Replicate r2 (line 38 of its report) had it right.

**Evidence:** `test/scripts/health-check.bats:161-173`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-health-suite-cost-and-clock/review/sub/probe.log`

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
