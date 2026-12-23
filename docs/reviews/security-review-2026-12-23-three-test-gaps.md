# Security Review — test/three-test-gaps

**Scope:** `git diff main...HEAD` (three bats files and one research doc; nothing under `devcontainer-config/` or `scripts/`)
**Date:** 2026-12-23
**Based on:** Stage 1 code-fact-check summary (`docs/reviews/code-fact-check-report-2026-12-23-three-test-gaps.md`, as summarised in shared2.md)
Commit: f08ccf43

No HALT patterns matched. The three findings are all Informational. None describes a flaw in shipped code: each is a fault the changed tests would let through.

### Trust Boundary Map

```
B1: [egress/*.txt profile text]         → [compose_domains, pinned by the new test]    → [container network allowlist]
B2: [checkout's settings and scripts]   → [cc-first-open.sh reads, bounded by fo_due]  → [host decision: settings on or off]
B3: [repo text in docs/decisions/*.md]  → [scrub in dev-cycle-read.sh]                 → [operator terminal / loop's context]
```

```
S1: egress profile files          — deploy-time (image bake)  — not attacker input, but an honest slip in one widens
                                                                 the network allowlist; UNTRUSTED for accidental content
S2: checkout config and scripts   — request-time              — UNTRUSTED (all sinks)
S3: repo markdown                 — request-time              — UNTRUSTED for terminal and agent-context sinks
S4: name lists in the test        — code-constant             — trusted; word-split unquoted, but contain no glob characters
S5: CC_EGRESS_DIR / PROFILE_FILE  — set by the test           — trusted here; per the script's header comment, sudo's
                                                                 env_reset strips them in real use (not checked)
```

The diff adds, moves and removes no boundary. It changes how well tests notice a regression in three existing guards. No untrusted text newly reaches a shell, network or privileged sink.

### Findings

#### 1. The composed result of base plus a profile is less tightly pinned in this file

**Severity:** Informational
**Location:** `test/cc-isolated-functions.bats:718-753` (new case)
**Evidence:**
```
    cp "$f" "$TEST_TMPDIR/alone/base.txt"
    got="$(CC_EGRESS_DIR="$TEST_TMPDIR/alone" CC_EGRESS_PROFILE_FILE=/dev/null \
```
Removed: `added="$(LC_ALL=C comm -13 "$TEST_TMPDIR/base.list" "$TEST_TMPDIR/android.list")"`
**Boundary:** B1
**Move:** 11 (enumerate bypasses)
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis

The new case composes one file at a time with an empty grant, so it checks profile contents but not the `base,$extra` path that decides which profiles a project gets. I changed a copy of the composer so that any non-empty grant gives every profile, which breaks per-project egress. The old android case failed on it. The new case passed, and so did every other case my name filter selected in that file.

The suite as a whole still catches the fault. In `test/init-firewall-rules.bats`, the "shipped scholar profile" and "shipped claude-config profile" cases both failed. What remains uncaught is a leak specific to one other profile, such as android. That is an unlikely honest slip, because the composer has no per-profile code.

**Recommendation:** Not a merge blocker. If the file is edited again, add one exact comparison of `base` plus one granted profile, such as android, against the union of the two pinned lists. That restores what was removed. Also correct the research doc: `init-firewall-rules.bats` tests scholar's contents as well as claude-config's (scholar by selected names and exclusions, not an exact list).

#### 2. A scrub that gives up between about 1,300 and 2,046 deletions still passes

**Severity:** Informational
**Location:** `test/scripts/dev-cycle.bats:185-190`
**Evidence:**
```
    perl -e 'print "# 004\n\n## Revisit triggers\n"; print "if ", "\xC2" x 1300, "\x9B" x 1300, ".\n" for 1 .. 1200' > docs/decisions/004-many.md
    ...
    no_csi
```
**Boundary:** B3
**Move:** 11
**Confidence:** High (executed)
**Legibility-target:** for-author

The scrub cuts lines at 4,096 bytes, so a line can hold about 2,046 two-byte sequences. The deepest test line has 1,300. On a copy, a scrub stopping after 1,201 deletions failed the test as intended, but one stopping after 1,400 passed. A line of 2,000 nests then came out with U+009B in it. The present scrub has no such limit, so nothing is exploitable today.

**Recommendation:** Optional. Deepen the single-line case (`003-z.md`, now 1,000 nests) to about 2,040, just under the cut. That covers the full range without multiplying the cost of the 1,200-line run.

#### 3. A hidden profile file is outside both the new test and the blessed manifest (pre-existing)

**Severity:** Informational
**Location:** `test/cc-isolated-functions.bats:727`; `devcontainer-config/cc-isolated.sh:162` (unchanged by this diff)
**Evidence:**
```
  for f in "$CONFIG_SRC"/egress/*.txt; do
```
```
    for f in egress/*.txt; do [ ! -e "$f" ] || echo "$f"; done | LC_ALL=C sort
```
**Boundary:** B1
**Move:** 11
**Confidence:** High that the test misses it (executed); Medium on the whole chain (read only)
**Legibility-target:** for-orchestrator-synthesis

This extends the fact-check's escalation (claim 27). `egress/.x.txt` passes the new case. The manifest that triggers a re-bless uses the same glob, so it does not hash the file either, although `COPY egress/` in the Dockerfile would bake it in.

Using it needs a hand-written `projects/<id>.profile` that names `.x`. That file is on the host and is itself hashed, and `--register` refuses the name. An honest slip does not plausibly get there, and a deliberate one is out of scope (constraints S1).

**Recommendation:** Nothing on this branch, since the script is out of its scope. No separate item is needed either, unless the glob is being touched anyway.

### Endorsement Claims

- **Claim:** The new egress case fails for each of eight widening or malformed lines appended to `python.txt`.
  **Location:** `test/cc-isolated-functions.bats:718-753`
  **Evidence:** executed
  **Verified:** on a copy, each of these made the case fail: an inline comment after a name, a leading space, an added port list, a case variant, a leading-dot zone, a trailing CR, a name with no final newline, and a name followed by a NUL line.
  **Not verified:** the same lines appended to the other nine profiles.
  **route: code-fact-check**
- **Claim:** Disabling any one of the three in-loop `fo_due` checks makes a deadline test fail with a "2 slow reads" message.
  **Location:** `test/cc-first-open.bats:52-59, 228-250`
  **Evidence:** executed
  **Verified:** lines 160, 277 and 312 of `cc-first-open.sh` were each disabled in a copy, and each failed on its own `stopped` label. Disabling the final check at line 317 also fails a test.
  **Not verified:** the deadline on the earlier `find` walk, which these cases do not target.
  **route: code-fact-check**
- **Claim:** The new test's call to `init-firewall.sh` exits before any firewall command.
  **Location:** `test/cc-isolated-functions.bats:746-747`; `devcontainer-config/init-firewall.sh` (`--print-domains` block)
  **Evidence:** read-static
  **Verified:** the `--print-domains` branch runs `compose_domains` and `exit 0`, ahead of the abort trap and all rule changes. The test passes that flag as a literal.
  **Not verified:** a run with `iptables` stubbed to record calls from this case.
- **Claim:** The new failure messages in the scrub test print fixed text and a count, not the raw unscrubbed output.
  **Location:** `test/scripts/dev-cycle.bats:175, 188-190`
  **Evidence:** read-static
  **Verified:** read `no_csi` and the line-count check.
  **Not verified:** what bats itself prints of `$output` under other runner flags.

The scrub assertion and the egress case's file coverage are left out here because known bypasses exist (findings 2 and 3).

### Primitive sweep

```
Primitive: process exec / shell expansion in added lines
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| cc-isolated-functions.bats:746 bash init-firewall.sh | S1, S5 | literal flag, quoted paths | cleared — early exit |
| cc-isolated-functions.bats:749 unquoted $want | S4 | literals, no glob characters | cleared — intended word splitting |
| cc-first-open.bats fo_jq / fo_cmd / fo_rec stubs | S2 (fixtures) | no execution of arguments | cleared |
| dev-cycle.bats:175, 188 grep on $output | S3 (fixtures) | here-string, fixed pattern | cleared |

Primitive: file copy / path construction
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| cc-isolated-functions.bats:745 cp "$f" | S1 | quoted, fixed destination in mktemp dir | cleared |
```

## Untested bypass candidates

- **Scrub:** the same early-stop fault using deeply nested U+202E or tag-character sequences. The long-line runs use only U+009B. All families share one regex and one loop, so I did not test them separately.
- **Scrub:** the same fault on stderr. `no_csi` reads only `$output`, and both streams go through the same `scrub` function.
- **Deadline:** a slow operation other than the stubbed reads, such as a stalled `stat` or `readlink`. The held clock does not model it.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Base-plus-profile composition less tightly pinned in this file | Informational | B1 | `test/cc-isolated-functions.bats:718-753` | High |
| 2 | Scrub stopping between about 1,300 and 2,046 deletions passes | Informational | B3 | `test/scripts/dev-cycle.bats:185-190` | High |
| 3 | Hidden profile file outside test and manifest (pre-existing) | Informational | B1 | `test/cc-isolated-functions.bats:727` | High / Medium |

### Overall Assessment

The change improves the security posture. The planted faults it targets are now detected in the egress profiles, the first-open deadline checks and the scrub, and no shipped enforcement code changes. I have no findings that should block the merge within the code paths read and run; the endorsement claims are scoped as stated above. The item most worth a follow-up is finding 1, because it is the only place where the diff removes detection that existed before, and another test file largely covers it. All findings can be fixed in place in the tests.

I ran filtered cases on a copy in the scratch directory, not whole suites. The worktree was not modified, and no probe is still running.

### Goal-Alignment Note

- **Success criterion:** A markdown security review, structured per the security-reviewer skill.
- **Answered:** yes, full diff reviewed with planted-fault probes.
- **Out of scope:** changes to `devcontainer-config/`, `scripts/` or the profiles; a deliberately hostile same-uid agent (constraints S1); full suite runs.
- **Escalate:** nothing.
